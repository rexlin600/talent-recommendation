<script setup lang="ts">
import { computed, onMounted, onBeforeUnmount, ref, useSlots, watch } from 'vue'
import GenderSymbol from '../../components/management/GenderSymbol.vue'
import ResumeContactList from './ResumeContactList.vue'
import ResumeIntentTable from './ResumeIntentTable.vue'
import ResumeFieldValue from './ResumeFieldValue.vue'
import { focusResumeTarget, resumeProfileChapters, type ResumeReadField, type ResumeReadRow, type ResumeReadSection } from './resumePresentation'

const props = defineProps<{
  sections: ResumeReadSection[]; directory?: boolean
}>()
const slots = useSlots()
const root = ref<HTMLElement>()
const navigation = ref<HTMLElement>()
const active = ref('basic')
const experienceSections = new Set(['education', 'work', 'projects'])
const languageLevels = new Set(['入门', '初级', '了解', '一般', '掌握', '良好', '熟练', '精通', '专家', '母语'])
const credentialSections = [
  { key: 'skills', title: '专业技能', nameKey: 'skillName' },
  { key: 'certificates', title: '证书 / 成果', nameKey: 'certificateName' },
  { key: 'tools', title: '工具', nameKey: 'skillName' },
  { key: 'languages', title: '语言', nameKey: 'languageName' },
  { key: 'awards', title: '奖项', nameKey: 'awardName' },
] as const
type ReadPart = {
  key: ResumeReadSection['key']
  title: string
  viewKey: string
  rows: (ResumeReadRow & { interval?: ResumeReadField; name?: ResumeReadField; ability?: ResumeReadField; credentialValue?: ResumeReadField })[]
}
const chapters = computed(() => resumeProfileChapters.map(chapter => {
  const experience = experienceSections.has(chapter.key)
  const sections = chapter.sections.flatMap<ReadPart>(key => {
    if (chapter.key === 'basic' && slots.identity) return []
    const section = props.sections.find(item => item.key === key)
    const nameKey = credentialSections.find(group => group.key === key)?.nameKey
    const rows = (section?.rows || []).map(row => {
      const fields = readFields(row, key)
      const interval = experience ? fields.find(field => field.key === 'period') : undefined
      const name = nameKey ? fields.find(field => field.key === nameKey) : undefined
      const ability = key === 'languages' ? fields.find(field => field.key === 'abilityName') : undefined
      const expiry = key === 'certificates' || key === 'awards'
      const credentialValue = nameKey ? fields.find(field => field.key === (expiry ? 'validUntil' : 'proficiencyCode')) : undefined
      const reportedLevel = ability ? fields.find(field => field.key === 'proficiencyText' && languageLevels.has(field.value.trim())) : undefined
      return { ...row, interval, name, ability, credentialValue: reportedLevel ?? credentialValue,
        fields: fields.filter(field => field !== interval && field !== name) }
    }).filter(row => key === 'intents' || row.fields.length || row.interval || row.name)
    if (key === 'skills') return [
      { key, title: '专业技能', viewKey: 'skills', rows: rows.filter(row => row.skillType !== 2) },
      { key, title: '工具', viewKey: 'tools', rows: rows.filter(row => row.skillType === 2) },
    ]
    return [{ key, title: section?.title || chapter.title, rows, viewKey: key }]
  })
  const parts = chapter.key === 'credentials'
    ? credentialSections.map(({ key, title }) => ({ ...sections.find(item => item.viewKey === key)!, title }))
    : sections.filter(part => part.rows.length || experience)
  return { ...chapter, experience, parts, count: parts.reduce((total, part) => total + part.rows.length, 0) }
}))
const visibleChapters = computed(() => chapters.value.filter(chapter => props.directory || chapter.count || (chapter.key === 'basic' && slots.identity)))
const navItems = computed(() => visibleChapters.value)

let scroller: HTMLElement | null = null
let jumpTop: number | undefined
function mobileBarHeight() {
  return navigation.value && getComputedStyle(navigation.value).flexDirection === 'row'
    && getComputedStyle(navigation.value).display === 'flex' ? navigation.value.offsetHeight : 0
}

function activate(key: string) {
  active.value = key
  const nav = navigation.value
  const button = nav?.querySelector<HTMLButtonElement>(`button[data-target="${key}"]`)
  if (!nav || !button || !mobileBarHeight()) return
  const bounds = nav.getBoundingClientRect()
  const item = button.getBoundingClientRect()
  if (item.left < bounds.left || item.right > bounds.right) {
    nav.scrollLeft += item.left - bounds.left - (nav.clientWidth - button.offsetWidth) / 2
  }
}

function go(key: string) {
  const heading = root.value?.querySelector<HTMLElement>(`[data-reader-section="${key}"] h3`)
  if (!heading || !scroller) return
  const top = scroller.scrollTop + heading.getBoundingClientRect().top - scroller.getBoundingClientRect().top
  scroller.scrollTop = top - mobileBarHeight() - 10
  jumpTop = scroller.scrollTop
  focusResumeTarget(heading)
  activate(key)
}

function followScroll() {
  if (!scroller || !root.value || Math.abs(scroller.scrollTop - (jumpTop ?? -10)) < 1) return
  jumpTop = undefined
  const last = navItems.value.at(-1)
  if (last && scroller.scrollTop > 0 && scroller.scrollHeight - scroller.clientHeight - scroller.scrollTop <= 1) {
    activate(last.key)
    return
  }
  const edge = scroller.getBoundingClientRect().top + mobileBarHeight() + 20
  let current: string = navItems.value[0]?.key || 'basic'
  for (const section of root.value.querySelectorAll<HTMLElement>('[data-reader-section]')) {
    if (section.getBoundingClientRect().top > edge) break
    current = section.dataset.readerSection!
  }
  if (current !== active.value) activate(current)
}
onMounted(() => {
  if (!props.directory) return
  scroller = root.value?.closest('.drawer-body') ?? null
  scroller?.addEventListener('scroll', followScroll, { passive: true })
})
onBeforeUnmount(() => scroller?.removeEventListener('scroll', followScroll))

const hiddenBasicFields = new Set(['currentCityCode', 'workStartYear', 'workStartMonth'])
const dateFields = new Set(['startDate', 'endDate', 'startPrecision', 'endPrecision', 'isOngoing'])
const salaryFields = new Set(['salaryText', 'salaryMin', 'salaryMax', 'salaryCurrency', 'salaryPeriod', 'salaryMonths'])
const salaryUnits: Record<string, number> = { k: 3, 千: 3, w: 4, 万: 4 }
const salaryPeriods = [
  ['按月', /月薪|(?:\/|每|按)\s*月|\/m(?:onth)?\b/],
  ['按年', /年薪|(?:\/|每|按)\s*年|\/y(?:ear)?\b/],
  ['按日', /日薪|(?:\/|每|按)\s*[日天]|\/d(?:ay)?\b/],
  ['按小时', /时薪|(?:\/|每|按)\s*小时|\/(?:h|hour)\b/],
] as const
const salaryCurrencies = [
  ['CNY', /人民币|(?<![美港澳欧新日加])元|\bcny\b|\brmb\b|¥/],
  ['USD', /美元|美金|\busd\b/],
] as const

function periodField(row: ResumeReadRow, fields: Map<string, ResumeReadField>) {
  const start = fields.get('startDate')
  const end = fields.get('endDate')
  const status = fields.get('isOngoing')
  const anchor = start || end || status
  if (!anchor) return undefined
  const ended = status?.value === '已结束'
  const value = ended && !end ? [row.period, status.value].filter(Boolean).join(' · ') : row.period
  return value ? { ...anchor, key: 'period', label: '时间', value } : undefined
}

function salaryCents(value: string, unit = '') {
  if (!/^\d+(?:\.\d+)?$/.test(value)) return undefined
  const [whole, fraction = ''] = value.split('.')
  const places = (salaryUnits[unit] ?? 0) + 2
  if (/[1-9]/.test(fraction.slice(places))) return undefined
  const cents = Number(whole + fraction.slice(0, places).padEnd(places, '0'))
  return Number.isSafeInteger(cents) ? cents : undefined
}

function rawSalaryBounds(text: string) {
  const quoted = text.replace(/^(?:(?:期望)?薪资|月薪|年薪|日薪|时薪)\s*:?\s*/, '')
  const match = /^(?:(?:人民币|美金|美元|cny|rmb|usd|[¥$])\s*)?(\d+(?:\.\d+)?)\s*([k千w万]?)(?:\s*[-~—–−至到]\s*(\d+(?:\.\d+)?)\s*([k千w万]?))?/.exec(quoted)
  if (!match) return []
  const unknownSuffix = quoted.slice(match[0].length).trim()
    .replace(/^(?:美元|美金|人民币|元|cny\b|rmb\b|usd\b|¥)\s*/, '')
    .replace(/^(?:(?:\/|每|按)\s*(?:月|年|日|天|小时)|\/\s*(?:month|year|day|hour|[mydh])\b)\s*/, '')
    .replace(/^(?:(?:[·x×*]\s*)?\d{1,2}\s*薪|[·x×*]\s*\d{1,2}\s*(?:个月|月))\s*/, '')
  if (unknownSuffix) return []
  const [, lower, lowerUnit, upper, upperUnit] = match
  if (lower === undefined) return []
  const min = salaryCents(lower, lowerUnit || upperUnit)
  const max = upper === undefined ? min : salaryCents(upper, upperUnit || lowerUnit)
  return [min, max]
}

function salaryField(fields: Map<string, ResumeReadField>) {
  const raw = fields.get('salaryText')
  const lower = fields.get('salaryMin')
  const upper = fields.get('salaryMax')
  const currency = fields.get('salaryCurrency')
  const period = fields.get('salaryPeriod')
  const months = fields.get('salaryMonths')
  const anchor = raw || lower || upper || currency || period || months
  if (!anchor) return undefined

  const quoted = (raw?.value || '').normalize('NFKC').toLowerCase().trim()
    .replace(/\b\d{1,3}(?:,\d{3})+(?!\d)/g, number => number.replace(/,/g, ''))
  const currencies = salaryCurrencies.filter(([, pattern]) => pattern.test(quoted))
  const hasCurrency = currencies.length === 1 && currencies[0]?.[0] === currency?.value
  const periods = salaryPeriods.filter(([, pattern]) => pattern.test(quoted))
  const hasPeriod = periods.length === 1 && periods[0]?.[0] === period?.value
  const compatibleCurrency = !currency || !currencies.length || hasCurrency
  const compatiblePeriod = !period || !periods.length || hasPeriod
  const [rawMin, rawMax] = compatibleCurrency && compatiblePeriod ? rawSalaryBounds(quoted) : []
  const min = lower && (rawMin === undefined || salaryCents(lower.value) !== rawMin) ? lower.value.replace(/\.0+$/, '') : undefined
  const max = upper && (rawMax === undefined || salaryCents(upper.value) !== rawMax) ? upper.value.replace(/\.0+$/, '') : undefined
  let amount = ''
  if (min !== undefined && max !== undefined) amount = min === max ? min : min + ' – ' + max
  else if (min !== undefined) amount = '≥ ' + min
  else if (max !== undefined) amount = '≤ ' + max
  const parts = [raw?.value, amount]
  if (currency && !hasCurrency && (currencies.length || !new RegExp('\\b' + currency.value.toLowerCase() + '\\b').test(quoted))) {
    parts.push(currency.value)
  }
  if (period && !hasPeriod) parts.push(period.value)
  const quotedMonths = /(?:^|\D)(\d{1,2})\s*薪|[·x×*]\s*(\d{1,2})\s*(?:个月|月)/.exec(quoted)
  if (months && Number(quotedMonths?.[1] || quotedMonths?.[2]) !== Number(months.value)) {
    parts.push(months.value + ' 薪')
  }
  return { ...anchor, key: 'salaryText', label: '期望薪资', value: parts.filter(Boolean).join(' · ') }
}

function readFields(row: ResumeReadRow, section: ResumeReadSection['key']) {
  const byKey = new Map(row.fields.map(field => [field.key, field]))
  const time = periodField(row, byKey)
  const salary = section === 'intents' ? salaryField(byKey) : undefined
  const firstDate = row.fields.find(field => dateFields.has(field.key))
  const firstSalary = row.fields.find(field => salaryFields.has(field.key))
  return row.fields.flatMap(field => {
    if (section === 'basic' && hiddenBasicFields.has(field.key)) return []
    if (dateFields.has(field.key)) return field === firstDate && time ? [time] : []
    if (salaryFields.has(field.key)) return field === firstSalary && salary ? [salary] : []
    if (section === 'intents' && field.key === 'noticePeriodDays') {
      return [{ ...field, value: field.value === '0' ? '随时' : `${field.value} 天` }]
    }
    return [field]
  })
}

function readContacts(rows: ResumeReadRow[]) {
  return rows.flatMap(row => row.contact ? [{
    ...row.contact,
    path: row.fields.find(field => field.key === 'value')?.path,
  }] : [])
}

watch(navItems, items => {
  if (!items.some(item => item.key === active.value)) active.value = items[0]?.key || 'basic'
}, { immediate: true })
</script>

<template>
  <div ref="root" :class="directory ? 'profile-overview resume-overview' : 'drawer-stack'">
    <nav v-if="directory" ref="navigation" class="section-directory resume-directory" aria-label="档案明细目录">
      <span>档案目录</span>
      <div class="chapter-links" role="group" aria-label="正文七章">
        <button v-for="item in visibleChapters" :key="item.key" type="button" :data-target="item.key"
          :aria-current="active === item.key ? 'location' : undefined" @click="go(item.key)">
          {{ item.title }}<small v-if="!['basic', 'evaluation'].includes(item.key)" :aria-label="item.count + ' 条'">{{ item.count }}</small>
        </button>
      </div>
    </nav>
    <div class="profile-sections resume-sections">
      <p v-if="!visibleChapters.length" class="detail-section secondary">暂无结构化字段。</p>
      <section v-for="chapter in visibleChapters" :key="chapter.key" class="detail-section read-section"
        :class="{ 'empty-section': !chapter.count && !(chapter.key === 'basic' && $slots.identity) }"
        :data-profile-section="chapter.key" :data-reader-section="chapter.key" :aria-label="chapter.title">
        <header class="read-heading">
          <h3>{{ chapter.title }}</h3>
          <small v-if="chapter.count && !['basic', 'evaluation'].includes(chapter.key)">{{ chapter.count }} {{ chapter.experience ? '段' : '条' }}</small>
        </header>
        <slot v-if="chapter.key === 'basic'" name="identity" />
        <p v-if="!chapter.count && !chapter.experience && chapter.key !== 'credentials' && !(chapter.key === 'basic' && $slots.identity)"
          class="secondary read-section-empty">当前档案无记录</p>
        <div v-for="section in chapter.parts" :key="section.viewKey" class="read-subsection" :data-profile-subsection="section.viewKey"
          :class="{ 'read-credential-group': chapter.key === 'credentials' }"
          :data-kind="chapter.key === 'credentials' ? section.viewKey : undefined">
          <h4 v-if="chapter.sections.length > 1 && section.key !== 'basic'">{{ section.title }}</h4>
          <div v-if="chapter.experience && !section.rows.length" class="resume-experience-row">
            <div class="resume-experience-period"><span class="sr-only">时间</span>—</div>
            <p class="resume-experience-content secondary">当前档案无记录</p>
          </div>
          <p v-else-if="!section.rows.length" class="secondary subsection-empty"
            :class="{ 'resume-credential-pill credential-empty': chapter.key === 'credentials' }">当前档案无记录</p>
          <ResumeContactList v-else-if="section.key === 'contacts'" :contacts="readContacts(section.rows)" />
          <ResumeIntentTable v-else-if="section.key === 'intents'" :rows="section.rows" />
          <div v-else-if="chapter.key === 'credentials'" class="credential-records" role="list">
            <div v-for="(row, index) in section.rows" :key="index" class="resume-credential-pill" role="listitem">
              <span class="credential-title"><ResumeFieldValue :field="row.name" fallback="名称未记录" /><span v-if="row.ability" :data-resume-field="row.ability.path">·{{ row.ability.value }}</span></span>
              <span class="credential-separator" aria-hidden="true">/</span>
              <span class="credential-value">
                <span class="sr-only">{{ section.key === 'certificates' || section.key === 'awards' ? '有效期' : '熟练度' }} </span>
                <span :data-resume-field="row.credentialValue?.path">{{ row.credentialValue?.value || '未知' }}</span>
              </span>
            </div>
          </div>
          <div v-else class="read-records">
            <div v-for="(row, index) in section.rows" :key="index" :class="{ 'resume-experience-row': chapter.experience }">
              <div v-if="chapter.experience" class="resume-experience-period">
                <span class="sr-only">时间</span>
                <ResumeFieldValue :field="row.interval" fallback="时间未提取" />
              </div>
              <dl v-if="row.fields.length" class="read-record" :class="{ 'resume-experience-content': chapter.experience }">
                <div v-for="field in row.fields" :key="field.path" class="read-field"
                  :data-field-key="field.key" :class="{ 'read-long': field.long }">
                  <dt>{{ field.label }}</dt>
                  <dd>
                    <span v-if="field.key === 'genderCode'" :data-resume-field="field.path">
                      <GenderSymbol :value="field.value" />
                    </span>
                    <ResumeFieldValue v-else :field="field" />
                  </dd>
                </div>
              </dl>
              <p v-else-if="chapter.experience" class="resume-experience-content secondary">暂无已提取内容</p>
            </div>
          </div>
        </div>
      </section>
    </div>
  </div>
</template>

<style scoped>
.resume-overview { grid-template-columns: minmax(0, 1fr) 126px; }
.resume-directory { grid-column: 2; grid-row: 1; display: grid; position: sticky; top: 0; gap: 2px; max-height: calc(100dvh - 150px); overflow: auto; }
.chapter-links { display: grid; gap: 2px; }
.resume-directory button { display: flex; align-items: center; justify-content: space-between; gap: 4px; min-height: 26px; }
.resume-directory small { font-size: var(--font-size-caption); font-variant-numeric: tabular-nums; opacity: .82; }
.resume-sections { grid-column: 1; grid-row: 1; gap: 6px; }
.read-section { padding: 7px 10px; }
.read-heading { display: flex; gap: 8px; align-items: baseline; margin-bottom: 5px; }
.read-heading h3 { margin: 0; color: var(--accent); }
.read-section:is([data-profile-section='education'], [data-profile-section='credentials']) h3 { color: var(--candidate-purple); }
.read-section:is([data-profile-section='work'], [data-profile-section='projects']) h3 { color: var(--candidate-teal); }
.read-subsection + .read-subsection { margin-top: 7px; }
.read-subsection h4 { margin: 0 0 4px; font-size: var(--font-size-meta); color: var(--quiet); }
.read-subsection[data-profile-subsection='basic'] { margin-top: 5px; }
.read-heading small, .empty-section .secondary { color: var(--quiet); font-size: var(--font-size-caption); }
.empty-section .read-heading { margin-bottom: 0; }
.read-section .read-section-empty { margin: 5px 0 0; font-size: var(--font-size-body); }
.read-subsection .subsection-empty { margin: 0; }
.read-credential-group + .read-credential-group { padding-top: 7px; border-top: 1px solid var(--soft-rule); }
.read-records { display: grid; gap: 5px; min-width: 0; }
.read-record {
  --field-label-width: 118px;
  display: grid; grid-template-columns: repeat(2, minmax(0, 1fr)); column-gap: 14px;
  min-width: 0; margin: 0;
}
.read-records > div + div { padding-top: 7px; border-top: 1px solid var(--rule); }
.read-field {
  display: grid; grid-template-columns: var(--field-label-width) minmax(0, 1fr); gap: 7px;
  align-items: baseline; min-width: 0; padding-block: 3px; border-bottom: 1px solid var(--soft-rule);
}
.read-field dt { min-width: 0; color: var(--quiet); font-size: var(--font-size-meta); overflow-wrap: anywhere; }
.read-field dd { min-width: 0; margin: 0; white-space: pre-wrap; overflow-wrap: anywhere; }
.read-field:is([data-field-key='schoolName'], [data-field-key='majorName']) dd { color: var(--candidate-purple); font-weight: var(--font-weight-semibold); }
.read-field:is([data-field-key='companyName'], [data-field-key='positionTitle'], [data-field-key='projectName']) dd {
  color: var(--candidate-teal); font-weight: var(--font-weight-semibold);
}
.read-long { grid-column: 1 / -1; }
.read-long dd { max-width: 90ch; line-height: var(--line-height-body); }
.read-section-empty, .resume-experience-row { min-height: 3lh; }
.resume-experience-row {
  display: grid; grid-template-columns: clamp(92px, 20%, 145px) minmax(0, 1fr);
  gap: 12px; align-items: stretch;
}
.resume-experience-period {
  padding: 4px 10px 4px 0; border-inline-end: 1px solid var(--soft-rule);
  color: var(--quiet); font-weight: var(--font-weight-semibold); font-variant-numeric: tabular-nums; overflow-wrap: anywhere;
}
.resume-experience-content { min-width: 0; }
p.resume-experience-content { margin: 0; padding-top: 4px; }
.credential-records { display: flex; flex-wrap: wrap; align-items: start; gap: 7px 8px; }
.resume-credential-pill {
  display: inline-flex; align-items: baseline; gap: 6px;
  box-sizing: border-box; min-width: 0; max-width: 100%; padding: 4px 10px;
  border: 1px solid color-mix(in srgb, var(--candidate-purple) 22%, var(--paper));
  border-radius: 14px; background: color-mix(in srgb, var(--candidate-purple) 8%, var(--paper));
  color: var(--candidate-purple); overflow-wrap: anywhere;
}
.read-credential-group:is([data-kind='tools'], [data-kind='languages']) .resume-credential-pill {
  border-color: var(--rule); background: var(--accent-soft); color: var(--candidate-teal);
}
.read-credential-group .resume-credential-pill.credential-empty {
  border-color: var(--soft-rule); background: var(--desk); color: var(--quiet); font-size: var(--font-size-meta);
}
.credential-title { min-width: 0; font-weight: var(--font-weight-semibold); }
.credential-separator { color: var(--quiet); }
.credential-value { flex: 0 0 auto; max-width: 45%; color: var(--quiet); font-size: var(--font-size-meta); }
@container (max-width: 740px) {
  .read-record { grid-template-columns: minmax(0, 1fr); }
}
@container (width > 580px) and (width <= 1030px) {
  .resume-experience-content.read-record { --field-label-width: min(105px, 27%); grid-template-columns: minmax(0, 1fr); }
}
@container (max-width: 580px) {
  .resume-overview { grid-template-columns: minmax(0, 1fr); gap: 6px; }
  .resume-directory { grid-column: 1; grid-row: 1; display: flex; flex-wrap: nowrap; overflow-x: auto; max-height: none; z-index: 2; padding: 4px; top: 0; }
  .resume-directory > span { display: none; }
  .resume-directory button { flex: none; white-space: nowrap; gap: 5px; background: var(--paper); }
  .resume-overview > .resume-sections { grid-row: 2; }
  .read-section { padding: 10px; }
  .chapter-links { display: flex; gap: 3px; }
  .read-record { --field-label-width: min(118px, 35cqw); }
}
</style>
