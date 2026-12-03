<script setup lang="ts">
import { computed, useSlots } from 'vue'
import ArchiveReaderLayout from '../../components/management/ArchiveReaderLayout.vue'
import CredentialPill from '../../components/management/CredentialPill.vue'
import GenderSymbol from '../../components/management/GenderSymbol.vue'
import ResumeContactList from './ResumeContactList.vue'
import ResumeIntentTable from './ResumeIntentTable.vue'
import ResumeFieldValue from './ResumeFieldValue.vue'
import { resumeProfileChapters, type ResumeReadField, type ResumeReadRow, type ResumeReadSection } from './resumePresentation'

const props = defineProps<{
  sections: ResumeReadSection[]; directory?: boolean
}>()
const slots = useSlots()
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
const directoryChapters = computed(() => visibleChapters.value.map(chapter => ({
  key: chapter.key, title: chapter.title,
  count: ['basic', 'evaluation'].includes(chapter.key) ? undefined : chapter.count,
})))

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

</script>

<template>
  <ArchiveReaderLayout :directory="Boolean(directory)" :chapters="directoryChapters">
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
            <CredentialPill v-for="(row, index) in section.rows" :key="index" class="resume-credential-pill" role="listitem"
              :tone="section.viewKey === 'tools' || section.key === 'languages' ? 'teal' : 'purple'"
              :value-label="section.key === 'certificates' || section.key === 'awards' ? '有效期' : '熟练度'">
              <template #name><ResumeFieldValue :field="row.name" fallback="名称未记录" /><span v-if="row.ability" :data-resume-field="row.ability.path">·{{ row.ability.value }}</span></template>
              <span :data-resume-field="row.credentialValue?.path">{{ row.credentialValue?.value || '未知' }}</span>
            </CredentialPill>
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
  </ArchiveReaderLayout>
</template>

<style scoped src="../../styles/archive-record-fields.css"></style>
<style scoped>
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
.read-section-empty { min-height: 3lh; }
.credential-records { display: flex; flex-wrap: wrap; align-items: start; gap: 7px 8px; }
.read-credential-group .credential-empty {
  display: inline-flex; align-items: baseline; gap: 6px;
  box-sizing: border-box; min-width: 0; max-width: 100%; padding: 4px 10px;
  border: 1px solid var(--soft-rule); border-radius: 14px; background: var(--desk);
  color: var(--quiet); font-size: var(--font-size-meta); overflow-wrap: anywhere;
}
@container (max-width: 580px) {
  .read-section { padding: 10px; }
}
</style>
