import type { LocationQuery, RouteMeta } from 'vue-router'
import type { components } from '../../api/schema'
import { jobApi, newJobIntakeKey } from '../../api/jobs'
import { request, ApiError, withQuery } from '../../api/client'
import { candidatePageNumber, candidatePageSize, recommendationTarget } from './projectSelection'

export const projectPageSize = 20
const pending = Symbol('recommendation-entry')
const firstPage = Symbol('recommendation-list')
const initial: RouteMeta = {}
type ProjectPage = components['schemas']['Page_RecommendationProject_']

function list() {
  const controller = new AbortController()
  const response = request<ProjectPage>(
    withQuery('/desk-projects', { search: '', pageNo: 1, pageSize: projectPageSize }),
    { signal: controller.signal },
    '/v1/recommendations',
  )
  void response.catch(() => undefined)
  return { controller, response }
}

export function takeFirstPage(meta: RouteMeta) {
  const page = meta[firstPage] as ReturnType<typeof list> | undefined
  delete meta[firstPage]
  return page
}

export function prepareDocument(url: URL, base: string) {
  if (url.pathname !== base + 'recommendations') return
  const query: LocationQuery = {}
  for (const key of ['job', 'window', 'historical', 'candidatePage']) {
    const values = url.searchParams.getAll(key)
    if (values.length > 1) return
    if (values.length === 1) query[key] = values[0]
  }
  const target = recommendationTarget(query.job, query.window, query.historical)
  if (target.type === 'project') initial[pending] = start(target.id, candidatePageNumber(query.candidatePage))
  else if (target.type === 'none') initial[firstPage] = list()
}

export function cancelDocument() {
  abortEntry(initial)
}

type Selection = components['schemas']['RecommendationSelection']
type Options = Omit<components['schemas']['RecommendationSelectionRequest'], 'pageNo' | 'pageSize'>
function select(id: string, page: number, signal: AbortSignal, options: Options = {}) {
  return request<components['schemas']['RecommendationSelection']>(
    '/jobs/' + encodeURIComponent(id) + '/select',
    {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ pageNo: page, pageSize: candidatePageSize, mode: 'auto', ...options }),
      signal,
    },
    '/v1/recommendations',
  )
}

function start(id: string, page: number) {
  const controller = new AbortController()
  const response = select(id, page, controller.signal)
  // The request may fail before the lazy view finishes loading. Preserve the
  // original rejection for its error panel and handle aborted navigations.
  void response.catch(() => undefined)
  return { id, page, controller, response }
}

function pause(ms: number, signal: AbortSignal) {
  signal.throwIfAborted()
  return new Promise<void>((resolve, reject) => {
    const timer = window.setTimeout(() => {
      signal.removeEventListener('abort', cancel)
      resolve()
    }, ms)
    function cancel() {
      window.clearTimeout(timer)
      reject(signal.reason)
    }
    signal.addEventListener('abort', cancel, { once: true })
  })
}

// Only an explicit refresh or a portrait edit needs the source version.
// While the search index catches up, /select skips recall and receipt creation.
export function refreshLive(id: string, page: number, notify: (message: string) => void, recompute = true) {
  const controller = new AbortController()
  const { signal } = controller
  async function load() {
    let token: string | undefined
    let policy: number | undefined
    const requestId = recompute ? newJobIntakeKey() : undefined
    for (let attempt = 0; attempt <= 13; attempt++) {
      if (attempt) await pause(attempt <= 2 ? 2000 : 5000, signal)
      // Recheck the saved version if another edit overtook this refresh.
      if (!token || attempt % 3 === 0) {
        const portrait = await jobApi.portrait(id, signal).catch(() => {
          throw new ApiError('无法核对最新岗位画像，请稍后重试。', 503)
        })
        signal.throwIfAborted()
        if (portrait?.refreshing || portrait?.state === 1 || portrait?.state === 2) {
          token = undefined
          notify('岗位画像生成中，完成后将自动刷新。')
          continue
        }
        if (!portrait?.changeToken || portrait.state !== 3) {
          throw new ApiError('岗位画像尚未就绪，请查看岗位画像。', 409)
        }
        token = portrait.changeToken
        policy = portrait.scorePolicy?.version
      }
      const selection = await select(id, page, signal, {
        mode: recompute ? 'recompute' : 'auto',
        requestId,
        expectedPortraitToken: token,
        expectedPolicyVersion: policy,
      })
      signal.throwIfAborted()
      if (!selection.syncPending && selection.portraitToken === token) return selection
      notify('新画像同步中，完成后将自动刷新。')
    }
    throw new ApiError('最新岗位画像尚未同步完成，请稍后重新读取。', 409)
  }
  return { controller, response: load() }
}

// Keep the immutable receipt in view while the next complete batch is being calculated.
// Polling never starts a second calculation, even if another tab picked a new job version.
export async function finishSelection(
  id: string,
  page: number,
  signal: AbortSignal,
  initial: Selection,
  progress: (state: Selection) => void,
) {
  let state = initial
  for (let attempt = 0; ; attempt++) {
    signal.throwIfAborted()
    if (state.project.id !== id || (state.page && (state.page.jobId !== id || state.page.archived))) {
      throw new ApiError('返回的推荐结果与当前招聘项目不一致。', 409)
    }
    if (state.syncPending) {
      if (attempt || state.calculation) throw new ApiError('检索版本已变化，请重新读取。', 409)
      throw new ApiError('岗位检索计划正在同步，请稍后重新读取。', 409)
    }
    const run = state.calculation
    if (!run || run.status !== 'running') return state
    progress(state)
    await pause(attempt < 3 ? 550 : 1600, signal)
    state = await select(id, page, signal, {
      mode: 'poll',
      runId: run.runId,
      expectedPortraitToken: state.portraitToken,
      expectedPolicyVersion: state.policyVersion,
    })
    if (state.calculation && state.calculation.runId !== run.runId) {
      throw new ApiError('计算批次已改变，请重新读取。', 409)
    }
  }
}

export function readLivePage(current: Selection, page: number) {
  const controller = new AbortController()
  const runId = current.page?.runId
  const response = request<components['schemas']['LiveRecommendationPage']>(
    '/jobs/' + encodeURIComponent(current.project.id) + '/live',
    {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ runId, pageNo: page, pageSize: candidatePageSize }),
      signal: controller.signal,
    },
    '/v1/recommendations',
  ).then(data => {
    if (!runId || data.runId !== runId) throw new ApiError('批次已失效，请重新读取。', 409)
    return { ...current, page: data }
  })
  return { controller, response }
}

function take(meta: RouteMeta) {
  const selection = meta[pending] as ReturnType<typeof start> | undefined
  delete meta[pending]
  return selection
}

export function abortEntry(meta: RouteMeta) {
  take(meta)?.controller.abort()
  takeFirstPage(meta)?.controller.abort()
}

// Only this navigation can consume its in-flight request. Nothing is retained
// for later clicks, back navigation, refreshes or feedback replenishment.
export function startEntry(meta: RouteMeta, query: LocationQuery) {
  const target = recommendationTarget(query.job, query.window, query.historical)
  const current = take(initial)
  const projects = takeFirstPage(initial)
  if (target.type === 'none') meta[firstPage] = projects ?? list()
  else projects?.controller.abort()
  const page = candidatePageNumber(query.candidatePage)
  if (target.type === 'project' && !meta[pending]) {
    if (current?.id === target.id && current.page === page) {
      meta[pending] = current
      return
    }
    meta[pending] = start(target.id, page)
  }
  current?.controller.abort()
}

export function selectLive(meta: RouteMeta, id: string, page: number) {
  const current = take(meta)
  if (current?.id === id && current.page === page) return current
  current?.controller.abort()
  return start(id, page)
}
