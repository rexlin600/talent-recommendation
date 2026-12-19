<script setup lang="ts">
import { computed, inject, useSlots } from 'vue'
import type { ResumeDetail } from '../../api/resumes'
import ArchiveReaderLayout from '../../components/management/ArchiveReaderLayout.vue'
import CredentialGroup, {
  credentialGroups,
  type CredentialKind,
} from '../../components/management/CredentialGroup.vue'
import GenderSymbol from '../../components/management/GenderSymbol.vue'
import ResumeContactList from './ResumeContactList.vue'
import ResumeIntentTable from './ResumeIntentTable.vue'
import ResumeFieldValue from './ResumeFieldValue.vue'
import ResumeInlineValue from './ResumeInlineValue.vue'
import ResumeTagEditor from './ResumeTagEditor.vue'
import { resumeInlineEdit } from './resumeInlineEdit'
import {
  distinctDescriptions,
  resumeNoticeLabel,
  resumeProfileChapters,
  type ResumeReadField,
  type ResumeReadRow,
  type ResumeReadSection,
} from './resumePresentation'
import { isResumeTagSection, resumeTagValue } from './resumeTagFields'

const props = defineProps<{
  sections: ResumeReadSection[]
  directory?: boolean
  allFields?: boolean
  startAddingTag?: boolean
  skillEvidenceCount?: number
  languageProofs?: ResumeDetail['originalDisclosures']
}>()
const slots = useSlots()
const edit = inject(resumeInlineEdit, undefined)
const experienceSections = new Set(['education', 'work', 'projects'])
type ReadPart = {
  key: ResumeReadSection['key']
  title: string
  viewKey: string
  rows: (ResumeReadRow & {
    interval?: ResumeReadField
    name?: ResumeReadField
    ability?: ResumeReadField
    proof?: NonNullable<ResumeDetail['originalDisclosures']>[number]
    credentialValue?: ResumeReadField
  })[]
}
function credentialRows(section: ReadPart): ReadPart['rows'] {
  if (section.key !== 'languages' || !props.languageProofs?.length) return section.rows
  return [...section.rows, ...props.languageProofs.map(proof => ({ fields: [], period: '', proof }))]
}
const chapters = computed(() =>
  resumeProfileChapters.map(chapter => {
    const experience = experienceSections.has(chapter.key)
    const sections = chapter.sections.flatMap<ReadPart>(key => {
      if (chapter.key === 'basic' && slots.identity) return []
      const section = props.sections.find(item => item.key === key)
      const nameKey = credentialGroups.find(group => group.key === key)?.nameKey
      const rows = (section?.rows || [])
        .map(row => {
          const fields = distinctDescriptions(
            readFields({ ...row, fields: row.fields.filter(field => field.value) }, key),
          )
          const interval = experience ? fields.find(field => field.key === 'period') : undefined
          const name = nameKey ? fields.find(field => field.key === nameKey) : undefined
          const credentialValue = isResumeTagSection(key) ? resumeTagValue(key, row) : undefined
          const ability =
            key === 'languages' ? fields.find(field => field.key === 'abilityName' && field.value) : undefined
          return {
            ...row,
            interval,
            name,
            ability,
            credentialValue,
            fields: fields.filter(
              field =>
                field !== interval &&
                field !== name &&
                field !== ability &&
                field !== credentialValue &&
                !(key === 'languages' && ['proficiencyCode', 'proficiencyText'].includes(field.key)) &&
                field.key !== 'perpetual',
            ),
          }
        })
        .filter(row => key === 'intents' || row.fields.length || row.interval || row.name)
      if (key === 'skills')
        return [
          { key, title: '专业技能', viewKey: 'skills', rows: rows.filter(row => row.skillType !== 2) },
          { key, title: '工具', viewKey: 'tools', rows: rows.filter(row => row.skillType === 2) },
        ]
      return [{ key, title: section?.title || chapter.title, rows, viewKey: key }]
    })
    const parts =
      chapter.key === 'credentials'
        ? credentialGroups.flatMap(({ key, title }) => {
            const part = sections.find(item => item.viewKey === key)
            return part && (key !== 'languages' || part.rows.length || props.languageProofs?.length)
              ? [{ ...part, title }]
              : []
          })
        : sections.filter(part => part.rows.length || experience)
    const count = parts.reduce((total, part) => total + part.rows.length, 0)
    // Read-only evidence is visible in the directory but never makes an empty archive editable.
    const displayCount =
      count +
      (chapter.key === 'skills' ? (props.skillEvidenceCount ?? 0) : 0) +
      (chapter.key === 'credentials' ? (props.languageProofs?.length ?? 0) : 0)
    return {
      ...chapter,
      experience,
      parts,
      tagSections: chapter.sections.filter(isResumeTagSection),
      editing: chapter.sections.some(section => edit?.sections.value.includes(section)),
      count,
      displayCount,
    }
  }),
)
const visibleChapters = computed(() =>
  chapters.value.filter(
    chapter => props.directory || chapter.displayCount || (chapter.key === 'basic' && slots.identity),
  ),
)
const directoryChapters = computed(() =>
  visibleChapters.value.map(chapter => ({
    key: chapter.key,
    title: chapter.title,
    count: ['basic', 'evaluation'].includes(chapter.key) ? undefined : chapter.displayCount,
  })),
)
const evaluationSummary = computed(() =>
  props.sections
    .find(section => section.key === 'evaluation')
    ?.rows[0]?.fields.find(field => field.key === 'summary'),
)
const emptyEvaluation = '当前档案无记录'

const hiddenBasicFields = new Set(['currentCityCode', 'workStartYear', 'workStartMonth'])
const dateFields = new Set(['startDate', 'endDate', 'startPrecision', 'endPrecision', 'isOngoing'])
const salaryFields = new Set([
  'salaryText',
  'salaryMin',
  'salaryMax',
  'salaryCurrency',
  'salaryPeriod',
  'salaryMonths',
])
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
  const match =
    /^(?:(?:人民币|美金|美元|cny|rmb|usd|[¥$])\s*)?(\d+(?:\.\d+)?)\s*([k千w万]?)(?:\s*[-~—–−至到]\s*(\d+(?:\.\d+)?)\s*([k千w万]?))?/.exec(
      quoted,
    )
  if (!match) return []
  const unknownSuffix = quoted
    .slice(match[0].length)
    .trim()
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

  const quoted = (raw?.value || '')
    .normalize('NFKC')
    .toLowerCase()
    .trim()
    .replace(/\b\d{1,3}(?:,\d{3})+(?!\d)/g, number => number.replace(/,/g, ''))
  const currencies = salaryCurrencies.filter(([, pattern]) => pattern.test(quoted))
  const hasCurrency = currencies.length === 1 && currencies[0]?.[0] === currency?.value
  const periods = salaryPeriods.filter(([, pattern]) => pattern.test(quoted))
  const hasPeriod = periods.length === 1 && periods[0]?.[0] === period?.value
  const compatibleCurrency = !currency || !currencies.length || hasCurrency
  const compatiblePeriod = !period || !periods.length || hasPeriod
  const [rawMin, rawMax] = compatibleCurrency && compatiblePeriod ? rawSalaryBounds(quoted) : []
  const min =
    lower && (rawMin === undefined || salaryCents(lower.value) !== rawMin)
      ? lower.value.replace(/\.0+$/, '')
      : undefined
  const max =
    upper && (rawMax === undefined || salaryCents(upper.value) !== rawMax)
      ? upper.value.replace(/\.0+$/, '')
      : undefined
  let amount = ''
  if (min !== undefined && max !== undefined) amount = min === max ? min : min + ' – ' + max
  else if (min !== undefined) amount = '≥ ' + min
  else if (max !== undefined) amount = '≤ ' + max
  const parts = [raw?.value, amount]
  if (
    currency &&
    !hasCurrency &&
    (currencies.length || !new RegExp('\\b' + currency.value.toLowerCase() + '\\b').test(quoted))
  ) {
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
      return [{ ...field, value: resumeNoticeLabel(field.value) }]
    }
    return [field]
  })
}

function directSections(groups: readonly ResumeReadSection['key'][]) {
  return groups.flatMap(key => {
    if ((key === 'contacts' || key === 'basic') && slots.identity) return []
    const section = props.sections.find(item => item.key === key)
    if (!section) return []
    return [{ ...section, viewKey: key }]
  })
}

function directFields(row: ResumeReadRow) {
  const available = row.fields
  const blocks = [
    {
      key: 'content',
      label: '',
      fields: available.filter(
        field => !field.mapping && !dateFields.has(field.key) && !salaryFields.has(field.key),
      ),
    },
    { key: 'period', label: '时间与精度', fields: available.filter(field => dateFields.has(field.key)) },
    { key: 'salary', label: '期望薪资', fields: available.filter(field => salaryFields.has(field.key)) },
    { key: 'mapping', label: '标准映射', fields: available.filter(field => field.mapping) },
  ]
  return blocks.filter(block => block.fields.length)
}

function readContacts(rows: ResumeReadRow[]) {
  return rows.flatMap(row =>
    row.contact
      ? [
          {
            ...row.contact,
            path: row.fields.find(field => field.key === 'value')?.path,
          },
        ]
      : [],
  )
}
</script>

<template>
  <ArchiveReaderLayout
    :directory="Boolean(directory)"
    :chapters="directoryChapters"
    chapter-group-label="档案章节"
  >
    <div class="profile-sections resume-sections" :class="{ 'with-directory': directory }">
      <p v-if="!visibleChapters.length" class="detail-section secondary">暂无结构化字段。</p>
      <section
        v-for="chapter in visibleChapters"
        :key="chapter.key"
        class="detail-section read-section"
        :class="{
          'editing-section': chapter.editing,
          'empty-section': !chapter.displayCount && !(chapter.key === 'basic' && $slots.identity),
        }"
        :data-profile-section="chapter.key"
        :data-reader-section="chapter.key"
        :aria-label="chapter.title"
      >
        <header class="read-heading">
          <h3>{{ chapter.title }}</h3>
          <small v-if="chapter.displayCount && !['basic', 'evaluation'].includes(chapter.key)"
            >{{ chapter.displayCount }} {{ chapter.experience ? '段' : '条' }}</small
          >
          <slot name="chapter-action" :chapter="chapter" />
        </header>
        <slot v-if="chapter.key === 'basic'" name="identity" />
        <div
          v-if="chapter.key === 'evaluation'"
          class="evaluation-summary preserve-lines"
          :class="{ 'secondary read-section-empty': !evaluationSummary?.value }"
          :data-resume-field="evaluationSummary?.value ? undefined : evaluationSummary?.path"
        >
          <ResumeInlineValue section="evaluation" field-key="summary" block>
            <ResumeFieldValue
              :field="evaluationSummary?.value ? evaluationSummary : undefined"
              :fallback="emptyEvaluation"
            />
          </ResumeInlineValue>
        </div>
        <template v-else-if="chapter.tagSections.length">
          <ResumeTagEditor
            v-if="chapter.editing"
            :sections="chapter.tagSections"
            :start-adding="startAddingTag"
          />
          <template v-else>
            <CredentialGroup
              v-for="section in chapter.parts"
              :key="section.viewKey"
              :kind="section.viewKey as CredentialKind"
              :items="credentialRows(section)"
            >
              <template #name="{ item }">
                <span v-if="item.proof" :title="item.proof.quote">{{
                  [item.proof.name, item.proof.ability].filter(Boolean).join(' · ')
                }}</span>
                <ResumeFieldValue
                  v-else
                  :field="item.name?.value ? item.name : undefined"
                  fallback="名称未记录"
                />
                <span v-if="item.ability" :data-resume-field="item.ability.path">
                  · {{ item.ability.value }}</span
                >
              </template>
              <template #default="{ item }">
                <span v-if="item.proof">{{ item.proof.level || '未披露' }} · 原件补证</span>
                <span v-else :data-resume-field="item.credentialValue?.path">{{
                  item.credentialValue?.value || '未知'
                }}</span>
              </template>
              <template v-if="allFields && section.key !== 'skills'" #details>
                <div
                  v-for="row in section.rows.filter(item => item.fields.length)"
                  :key="row.recordIndex"
                  class="credential-detail-record"
                >
                  <strong>{{ row.name?.value || section.title }}</strong>
                  <dl>
                    <div v-for="field in row.fields" :key="field.path" :data-field-key="field.key">
                      <dt>{{ field.label }}</dt>
                      <dd><ResumeFieldValue :field="field" /></dd>
                    </div>
                  </dl>
                </div>
              </template>
            </CredentialGroup>
            <p v-if="!chapter.parts.length && !chapter.displayCount" class="secondary read-section-empty">
              当前档案无记录
            </p>
          </template>
        </template>
        <template v-else-if="allFields && chapter.editing">
          <section
            v-for="section in directSections(chapter.sections)"
            :key="section.viewKey"
            class="read-subsection"
            :data-profile-subsection="section.viewKey"
          >
            <h4 v-if="chapter.sections.length > 1 && section.key !== 'basic'">{{ section.title }}</h4>
            <p v-if="!section.rows.length" class="secondary subsection-empty">当前档案无记录</p>
            <ResumeContactList
              v-else-if="section.key === 'contacts'"
              :contacts="readContacts(section.rows)"
            />
            <div v-else class="direct-record-list">
              <article
                v-for="(row, index) in section.rows"
                :key="index"
                class="direct-record"
                :data-intent-index="row.intentIndex"
              >
                <h5 v-if="section.rows.length > 1 || row.primaryIntent">
                  {{ section.title }} {{ index + 1 }}<small v-if="row.primaryIntent">主要意向</small>
                </h5>
                <div
                  v-for="block in directFields(row)"
                  :key="block.key"
                  :class="['direct-field-block', 'archive-field-area', 'direct-' + block.key]"
                >
                  <h6 v-if="block.label">{{ block.label }}</h6>
                  <dl class="archive-field-grid archive-edit-grid">
                    <div
                      v-for="field in block.fields"
                      :key="field.path"
                      :data-field-key="field.key"
                      :class="['direct-field', { 'direct-long': field.long }]"
                    >
                      <dt>{{ field.label }}<small v-if="field.locked">只读</small></dt>
                      <dd :data-resume-field="field.value ? undefined : field.path">
                        <ResumeInlineValue
                          :section="section.key"
                          :index="row.recordIndex"
                          :field-key="field.key"
                          block
                        >
                          <ResumeFieldValue
                            :field="field.value ? field : undefined"
                            :fallback="
                              ['endDate', 'endPrecision'].includes(field.key) &&
                              row.fields.some(item => item.key === 'isOngoing' && item.value === '至今')
                                ? '不适用'
                                : '未填写'
                            "
                          />
                        </ResumeInlineValue>
                      </dd>
                    </div>
                  </dl>
                </div>
              </article>
            </div>
          </section>
        </template>
        <template v-else>
          <p
            v-if="!chapter.count && !chapter.experience && !(chapter.key === 'basic' && $slots.identity)"
            class="secondary read-section-empty"
          >
            当前档案无记录
          </p>
          <div
            v-for="section in chapter.parts"
            :key="section.viewKey"
            class="read-subsection"
            :data-profile-subsection="section.viewKey"
          >
            <h4 v-if="chapter.sections.length > 1 && section.key !== 'basic'">{{ section.title }}</h4>
            <div v-if="chapter.experience && !section.rows.length" class="resume-experience-row">
              <div class="resume-experience-period"><span class="sr-only">时间</span>—</div>
              <p class="resume-experience-content secondary">当前档案无记录</p>
            </div>
            <p v-else-if="!section.rows.length" class="secondary subsection-empty">当前档案无记录</p>
            <ResumeContactList
              v-else-if="section.key === 'contacts'"
              :contacts="readContacts(section.rows)"
            />
            <ResumeIntentTable v-else-if="section.key === 'intents'" :rows="section.rows" />
            <div v-else class="read-records">
              <div
                v-for="(row, index) in section.rows"
                :key="index"
                :class="{ 'resume-experience-row': chapter.experience }"
              >
                <div v-if="chapter.experience" class="resume-experience-period">
                  <span class="sr-only">时间</span>
                  <ResumeFieldValue :field="row.interval" fallback="时间未提取" />
                </div>
                <dl
                  v-if="row.fields.length"
                  class="read-record"
                  :class="{ 'resume-experience-content': chapter.experience }"
                >
                  <div
                    v-for="field in row.fields"
                    :key="field.path"
                    class="read-field"
                    :data-field-key="field.key"
                    :class="{ 'read-long': field.long }"
                  >
                    <dt>{{ field.label }}</dt>
                    <dd>
                      <span v-if="field.key === 'genderCode'" :data-resume-field="field.path">
                        <GenderSymbol :value="field.value" />
                      </span>
                      <ResumeFieldValue v-else :field="field" />
                    </dd>
                  </div>
                </dl>
                <p v-else-if="chapter.experience" class="resume-experience-content secondary">
                  暂无已提取内容
                </p>
              </div>
            </div>
          </div>
        </template>
        <slot name="chapter-footer" :chapter="chapter" />
      </section>
    </div>
  </ArchiveReaderLayout>
</template>

<style scoped src="../../styles/archive-record-fields.css"></style>
<style scoped>
.resume-sections {
  grid-column: 1;
  grid-row: 1;
  gap: 12px;
}
.read-section {
  --detail-title-color: var(--accent);
  padding: 10px 12px;
}
.read-heading {
  display: flex;
  flex-wrap: wrap;
  gap: 6px 8px;
  align-items: center;
  min-block-size: 30px;
  margin-bottom: 8px;
}
.read-section .read-heading h3 {
  margin: 0;
}
.read-section.editing-section {
  border-color: color-mix(in srgb, var(--accent) 55%, var(--rule));
}
.editing-section .read-heading {
  position: sticky;
  inset-block-start: 0;
  z-index: 4;
  padding: 7px 10px;
  margin: -6px -6px 10px;
  background: var(--paper);
  border-block-end: 1px solid var(--soft-rule);
}
.read-section:is([data-profile-section='education'], [data-profile-section='credentials']) {
  --detail-title-color: var(--candidate-purple);
}
.read-section:is([data-profile-section='work'], [data-profile-section='projects']) {
  --detail-title-color: var(--candidate-teal);
}
.read-subsection + .read-subsection {
  margin-top: 7px;
}
.read-subsection h4 {
  margin: 0 0 4px;
  font-size: var(--font-size-meta);
  color: var(--quiet);
}
.read-subsection[data-profile-subsection='basic'] {
  margin-top: 5px;
}
.read-heading small,
.empty-section .secondary {
  color: var(--quiet);
  font-size: var(--font-size-caption);
}
.empty-section .read-heading {
  margin-bottom: 0;
}
.read-section .read-section-empty {
  margin: 5px 0 0;
  font-size: var(--font-size-body);
}
.read-subsection .subsection-empty {
  margin: 0;
}
.read-section-empty {
  min-height: 1lh;
}
.evaluation-summary {
  margin: 0;
}
.credential-detail-record,
.credential-detail-record dl,
.credential-detail-record dl > div {
  display: flex;
  flex-wrap: wrap;
  align-items: baseline;
  gap: 4px 12px;
}
.credential-detail-record {
  margin-block-start: 5px;
  color: var(--quiet);
  font-size: var(--font-size-meta);
}
.credential-detail-record dl,
.credential-detail-record dd {
  margin: 0;
}
.credential-detail-record dl > div {
  column-gap: 5px;
}
.credential-detail-record dd {
  color: var(--ink);
}
.direct-record-list {
  display: grid;
  gap: 8px;
}
.direct-record {
  min-width: 0;
  padding: 6px 0;
}
.direct-record + .direct-record {
  padding-block-start: 14px;
  border-block-start: 1px solid var(--rule);
}
.direct-record h5,
.direct-field-block h6 {
  margin: 0 0 4px;
  font-size: var(--font-size-meta);
  color: var(--quiet);
}
.direct-record h5 small,
.direct-field small {
  margin-inline-start: 6px;
  color: var(--quiet);
  font-size: var(--font-size-caption);
}
.direct-field-block + .direct-field-block {
  margin-block-start: 10px;
}
.direct-field-block:not(.direct-content) {
  padding-block-start: 10px;
  border-block-start: 1px solid var(--soft-rule);
}
.direct-field {
  min-width: 0;
  display: grid;
  grid-template-columns: min(44%, 88px) minmax(0, 1fr);
  align-items: baseline;
  column-gap: 8px;
  border-bottom: 1px solid var(--soft-rule);
  overflow-wrap: anywhere;
}
.direct-field dd {
  margin: 0;
  padding-block: 4px;
  min-width: 0;
  color: var(--ink);
  white-space: pre-line;
}
.direct-field.direct-long {
  grid-column: 1 / -1;
}
@container (max-width: 580px) {
  .read-section {
    padding: 10px;
  }
  .with-directory .editing-section .read-heading {
    inset-block-start: 38px;
  }
}
</style>
