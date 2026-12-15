/**
 * Run against an isolated local ASGI server with its own ES receipts/feedback.
 * NODE_PATH should include a directory containing playwright-core with Chromium.
 * RECOMMENDATION_BENCH_KEY must be the same across compared versions.
 * node scripts/benchmark-recommendation-ui.mjs before 230 196 14 231 245
 * First number = fresh navigation job (0 = no job), others = real button clicks.
 * A final click on the same job measures a repeat. No raw talent data is emitted.
 */
import { createRequire } from 'node:module'
import { readFileSync } from 'node:fs'
import { createHmac } from 'node:crypto'
import assert from 'node:assert/strict'

const { chromium } = createRequire(import.meta.url)('playwright-core')
const [mode, first, ...jobs] = process.argv.slice(2)
const key = process.env.RECOMMENDATION_BENCH_KEY
assert(key && ['before', 'after', 'paired', 'series'].includes(mode))
const audit = process.env.RECOMMENDATION_AUDIT
  ? JSON.parse(readFileSync(process.env.RECOMMENDATION_AUDIT, 'utf8')).jobs
  : null
const digest = id => createHmac('sha256', key).update(String(id)).digest('hex').slice(0, 24)
const viewport = { width: 1440, height: 1000 }
const browser = await chromium.launch({ headless: true })

// Install the observer before the app runs on both builds. Include every row in
// the 20-person page and allow a paint between two requestAnimationFrame callbacks.
function installProbe() {
  performance.setResourceTimingBufferSize(1000)
  let active
  const watch = (job, start) => {
    active = { job, start }
    window.deskTimings = undefined
  }
  watch(new URL(location.href).searchParams.get('job'), 0)
  document.addEventListener(
    'click',
    event => {
      const button = event.target.closest('.project-row')
      if (button) watch(button.dataset.projectId, event.timeStamp)
    },
    true,
  )
  const observe = () => {
    const token = active
    if (!token || token.found) return
    const panel = document.querySelector('.candidate-panel[aria-busy="false"]')
    const project = document.querySelector('.project-row.selected')?.dataset.projectId
    if (!panel || !project || (token.job && project !== token.job)) return
    const calls = performance
      .getEntriesByType('resource')
      .filter(row => row.startTime >= token.start && row.name.includes('/v1/recommendations/'))
    const live = calls.find(
      row => row.name.endsWith('/' + project + '/live') || row.name.endsWith('/' + project + '/select'),
    )
    if (!live) return
    const total = Number.parseInt(panel.querySelector('.candidate-count')?.textContent, 10)
    const rows = [...panel.querySelectorAll('ol.matches > li.match')]
    if (rows.length !== Math.min(total, 20)) return
    const ordered = rows.map(row => {
      const link = row.querySelector('.candidate-link')
      const target = row.querySelector('.compare-link')
      if (
        !link?.textContent ||
        !target ||
        !row.querySelector('.match-context') ||
        !row.querySelector('.feedback-options') ||
        !row.getClientRects().length
      )
        return null
      const id = new URL(link.href).searchParams.get('id')
      const comparison = new URL(target.href).searchParams
      return comparison.get('job') === project && comparison.get('id') === id ? id : null
    })
    if (ordered.some(id => !id)) return
    token.found = true
    const dom = performance.now()
    const detail = calls.find(row => row.name.endsWith('/projects/' + project))
    const list = calls.find(row => /\/(desk-)?projects\?/.test(row.name))
    document.fonts.ready.then(() =>
      requestAnimationFrame(() =>
        requestAnimationFrame(() => {
          if (active !== token || !panel.isConnected || panel.getAttribute('aria-busy') !== 'false') return
          const end = performance.now()
          window.deskTimings = {
            job: project,
            total,
            ordered,
            list: list?.duration || 0,
            detail: detail?.duration || 0,
            navigation:
              token.start === 0 ? performance.getEntriesByType('navigation')[0]?.responseEnd : undefined,
            beforeDom: dom - live.responseEnd,
            download: live.responseEnd - live.responseStart,
            live: live.duration,
            liveStart: live.startTime - token.start,
            ttfb: live.responseStart - live.startTime,
            response: live.responseEnd - token.start,
            dom: dom - token.start,
            draw: end - dom,
            elapsed: end - token.start,
            bodyBytes: live.encodedBodySize,
            calls: calls.length,
          }
        }),
      ),
    )
  }
  new MutationObserver(observe).observe(document, {
    subtree: true,
    childList: true,
    attributes: true,
    attributeFilter: ['aria-busy', 'aria-pressed'],
  })
}

async function sample(version, entry, requested, round) {
  assert(/^[0-9]+$/.test(entry) && requested.every(id => /^[1-9][0-9]*$/.test(id)))
  const origin = 'http://127.0.0.1:' + (version === 'before' ? '18961' : '18962')
  const root = origin + '/v1/recommendations/'
  const page = await browser.newPage({ viewport, locale: 'zh-CN' })
  page.setDefaultTimeout(10000)
  await page.addInitScript(installProbe)
  const results = []
  let errors = 0
  page.on('pageerror', () => errors++)
  const measure = async (type, job, action) => {
    const reply = page.waitForResponse(
      r => r.url().startsWith(root) && /\/jobs\/\d+\/(live|select)$/.test(r.url()),
    )
    await action()
    const response = await reply
    assert.equal(response.status(), 200)
    await page.waitForFunction(() => Boolean(window.deskTimings))
    const { ordered, ...timings } = await page.evaluate(() => window.deskTimings)
    const data = (await response.json()).data
    const payload = data.page ?? data
    if (job !== '0') assert.equal(timings.job, job)
    assert.equal(payload.jobId, timings.job)
    assert.equal(payload.pageNo, 1)
    assert.equal(payload.total, timings.total)
    assert.equal(payload.items.length, ordered.length)
    assert(
      payload.items.every((item, index) => item.talentId === ordered[index]),
      'Visible order differs from API',
    )
    const orderHmac = createHmac('sha256', key).update(JSON.stringify(ordered)).digest('hex')
    const expected = audit?.[timings.job]?.ranking
    if (audit) assert(expected, 'Job absent from reference')
    const actual = ordered.map(digest)
    const reference = expected?.slice(0, 20)
    const missing = reference?.filter(id => !actual.includes(id)).length
    const extra = reference && actual.filter(id => !reference.includes(id)).length
    const same =
      reference && payload.total === expected.length && JSON.stringify(actual) === JSON.stringify(reference)
    const trace = await response.headerValue('x-recommendation-trace')
    results.push({
      type,
      ...timings,
      count: ordered.length,
      orderHmac,
      missing,
      extra,
      same,
      trace,
      total: payload.total,
      expected: expected?.length,
      vectorBackend: payload.funnel.vectorBackend,
      vectorStatus: payload.funnel.vectorStatus,
      vectorQueries: payload.funnel.vectorQueries,
      vectorSucceeded: payload.funnel.vectorSucceeded,
      vectorCount: payload.funnel.vectorCount,
      vectorQualified: payload.funnel.eligibleChannels.vector || 0,
      vectorMs: payload.funnel.searchMs?.milvus,
      bitmap: payload.funnel.bitmapCount,
      facts: payload.funnel.factHitCount,
      reused: payload.funnel.reusedCount,
      checked: payload.funnel.checkedCount,
      phases: payload.funnel.phaseMs,
    })
  }

  await measure('entry', entry, () =>
    page.goto(origin + '/recommendations' + (entry === '0' ? '' : '?job=' + entry)),
  )
  const terms = {
    43: '仓管',
    94: '客诉客服专员',
    112: '店员',
    228: '酒馆',
    230: '银行客诉',
    196: '综合维修',
    14: 'Java',
    231: '销售',
    232: '销售',
    236: '销售',
    245: '销售',
  }
  for (const job of [...requested, ...(requested.length ? requested.slice(-1) : [])]) {
    const button = page.locator('.project-row[data-project-id="' + job + '"]')
    if (!(await button.count())) {
      const input = page.locator('#recommendation-search')
      await input.fill(terms[job] ?? '')
      await input.press('Enter')
      await page.locator('.project-list').waitFor()
      while (!(await button.count())) {
        const next = page.getByRole('button', { name: '下一页项目' })
        assert(await next.isEnabled(), 'Project missing from list')
        await next.click()
        await page.locator('.project-list').waitFor()
      }
    }
    const kind = results.at(-1).job === job ? 'repeat' : results.length === 1 ? 'switch' : 'click'
    await measure(kind, job, () => button.click())
  }
  assert.equal(errors, 0)
  const selections = await page.evaluate(
    () =>
      performance
        .getEntriesByType('resource')
        .filter(r => /\/v1\/recommendations\/jobs\/\d+\/(live|select)$/.test(r.name)).length,
  )
  assert.equal(selections, results.length, 'Unexpected duplicate or missing live selection')
  const rail = await page.evaluate(() =>
    performance
      .getEntriesByType('resource')
      .filter(r => /\/v1\/recommendations\/(desk-)?projects\?/.test(r.name))
      .map(r => {
        const search = new URL(r.name).searchParams
        return {
          filtered: Boolean(search.get('search')),
          page: Number(search.get('pageNo')),
          elapsed: r.duration,
        }
      }),
  )
  console.log(JSON.stringify({ version, round, viewport, chromium: browser.version(), results, rail }))
  await page.close()
}

// Every sample uses a new browser context. Alternate the two versions to
// avoid attributing a change of remote load to whichever build ran last.
try {
  if (mode === 'paired' || mode === 'series') {
    const [width, ...cycle] = jobs
    assert(
      Number.isInteger(+first) &&
        +first > 0 &&
        Number.isInteger(+width) &&
        +width > 0 &&
        +width <= cycle.length,
    )
    for (let i = 0; i < +first; i++) {
      const sequence = Array.from({ length: +width }, (_, j) => cycle[(i + j) % cycle.length])
      const versions = mode === 'series' ? ['after'] : i % 2 ? ['after', 'before'] : ['before', 'after']
      for (const version of versions) await sample(version, sequence[0], sequence.slice(1), i + 1)
    }
  } else {
    await sample(mode, first, jobs)
  }
} finally {
  await browser.close()
}
