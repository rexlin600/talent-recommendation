<script setup lang="ts">
import { computed, useId } from 'vue'
import type { JobDetail, JobProfileInput, JobRecordFields, JobSection } from '../../api/jobs'
import JobInputField from './JobInputField.vue'
import JobRecordEditor from './JobRecordEditor.vue'
import JobRecordFacts from './JobRecordFacts.vue'
import {
  fieldLabel, fieldsForJobDetail, jobDetailCards, jobRecordFacts, profileChapters, profileGroups,
  recruitingContactSpec, recruitingGroup, sectionSpecs, type ChapterKey, type JobField, type JobSectionSpec,
} from './jobProfileFields'

const props = defineProps<{
  editing?: boolean
  recruitingDetails?: Pick<JobDetail['job'], 'status' | 'openHeadcount' | 'headcountChangeNote' | 'recruitingStartedOn'>
}>()
const data = defineModel<JobProfileInput>({ required: true })
const headingPrefix = useId()
let nextKey = 0
const keys = new WeakMap<JobRecordFields, number>()
const interviewContactSpec = computed(() => ({
  ...(props.editing ? recruitingContactSpec : fieldsForJobDetail(recruitingContactSpec)),
  label: '本轮联系人',
}))
const rounds = computed(() => orderedRows(data.value.details.interview ?? [], 'roundNo')
  .filter(row => Number(row.roundNo) > 0))
const interviewOptions = computed<JobField>(() => ({
  key: 'interviewRoundNo',
  label: '关联面试轮次',
  options: rounds.value.map(row => [Number(row.roundNo), `第 ${row.roundNo} 轮`]),
  format: value => `第 ${value} 轮`,
}))
const contacts = computed(() => {
  const roundNumbers = new Set(rounds.value.map(row => Number(row.roundNo)))
  const unassigned: JobRecordFields[] = []
  const byRound = new Map<number, JobRecordFields[]>()
  for (const contact of orderedRows(data.value.details.contacts ?? [], 'sortOrder')) {
    const round = Number(contact.interviewRoundNo)
    if (roundNumbers.has(round)) {
      const related = byRound.get(round) ?? []
      related.push(contact)
      byRound.set(round, related)
    } else unassigned.push(contact)
  }
  return { unassigned, byRound }
})
const groups = computed(() => {
  const fieldGroups = props.editing ? profileGroups : profileGroups.map(fieldsForJobDetail)
  const sources = fieldGroups.map(group => ({ ...group, record: data.value.profile }))
  if (!props.editing) sources.push({ ...recruitingGroup, record: props.recruitingDetails ?? {} })
  const offerKeys = new Set(['employmentType', 'workMode', 'expectedStartDate'])
  const inSummary = new Set(['title', 'companyName', 'sourceJobNo', 'status', 'openHeadcount', 'recruitingStartedOn'])
  return sources.flatMap(({ record, ...group }) => {
    const offer = !props.editing && group.chapter === 'overview'
      ? group.fields.filter(field => offerKeys.has(field.key)) : []
    const fields = props.editing ? group.fields
      : group.fields.filter(field => !inSummary.has(field.key) && !(group.chapter === 'overview' && offerKeys.has(field.key)))
    const rendered = [{
      ...group, fields, kind: 'fields' as const,
      facts: props.editing ? [] : jobRecordFacts(fields, record),
    }]
    if (offer.length) rendered.push({
      ...group, chapter: 'job-offer', label: '用工与办公', fields: offer,
      kind: 'fields', facts: jobRecordFacts(offer, record),
    })
    return rendered
  })
})
const sections = computed(() => sectionSpecs.map(spec => {
  const storedRows = data.value.details[spec.name] ?? []
  const orderKey = spec.orderKey
  const filteredRows = orderKey === 'roundNo' || orderKey === 'stageType'
    ? storedRows.filter(row => spec.fixedNumber === undefined
      ? Number(row[orderKey]) > 0 : Number(row[orderKey]) === spec.fixedNumber)
    : storedRows
  const rows = spec.name === 'contacts' ? contacts.value.unassigned
    : orderKey ? orderedRows(filteredRows, orderKey) : filteredRows
  return { ...(props.editing ? spec : fieldsForJobDetail(spec)), rows, kind: 'rows' as const }
}))
const cards = computed(() => {
  if (props.editing) {
    return profileChapters.map(chapter => ({
      ...chapter,
      subsections: [{ key: chapter.key, title: undefined, blocks: blocksFor([chapter.key]) }],
    }))
  }
  return jobDetailCards.map(card => ({
    ...card,
    subsections: card.subsections.map(subsection => ({
      key: subsection.chapters[0],
      title: subsection.title,
      blocks: blocksFor(subsection.chapters).filter(block => block.kind === 'fields' ? block.facts.length
        : block.singleton ? jobRecordFacts(block.fields, block.rows[0] ?? {}).length : block.rows.length),
    })).filter(subsection => subsection.blocks.length),
  })).filter(card => card.subsections.length)
})
function blocksFor(chapters: ChapterKey[]) {
  return chapters.flatMap(chapter => [
    ...groups.value.filter(group => group.chapter === chapter),
    ...sections.value.filter(section => section.chapter === chapter),
  ])
}

function rowKey(row: JobRecordFields) {
  let key = keys.get(row)
  if (key === undefined) {
    key = ++nextKey
    keys.set(row, key)
  }
  return key
}

function orderedRows(rows: JobRecordFields[], key: string) {
  return [...rows].sort((left, right) => Number(left[key] ?? Number.MAX_SAFE_INTEGER) - Number(right[key] ?? Number.MAX_SAFE_INTEGER))
}

function isInterviewRound(section: JobSectionSpec) {
  return section.name === 'interview' && section.fixedNumber === undefined
}

function availableStages(section: JobSectionSpec, row?: JobRecordFields) {
  const used = new Set((data.value.details.employmentPlan ?? [])
    .filter(item => item !== row).map(item => Number(item.stageType)))
  return section.fields.find(field => field.key === 'stageType')?.options?.filter(([code]) => !used.has(code)) ?? []
}

function fieldsFor(section: JobSectionSpec, row: JobRecordFields) {
  if (section.name === 'contacts') {
    return props.editing || row.interviewRoundNo != null ? section.fields.concat(interviewOptions.value) : section.fields
  }
  if (section.name === 'employmentPlan' && section.fixedNumber === undefined) {
    const fields = row.stageType === 3 ? section.fields : section.fields.filter(field => field.key !== 'offJobTraining')
    return props.editing ? fields.map(field => field.key === 'stageType'
      ? { ...field, options: availableStages(section, row) } : field) : fields
  }
  return section.fields
}

function readFacts(section: JobSectionSpec, row: JobRecordFields) {
  const fields = fieldsFor(section, row).filter(field => field.key !== section.titleKey)
  return jobRecordFacts(fields, row)
}

function canAdd(section: JobSectionSpec & { rows: JobRecordFields[] }) {
  if (section.singleton) return !section.rows.length
  if (section.orderKey === 'stageType') return availableStages(section).length > 0
  return true
}

function add(section: JobSectionSpec, values: JobRecordFields = {}) {
  const rows = data.value.details[section.name] ?? []
  const row = { ...section.defaults, ...values }
  const orderKey = section.orderKey
  if (orderKey && section.fixedNumber !== undefined) row[orderKey] = section.fixedNumber
  else if (orderKey === 'stageType') {
    const stage = availableStages(section)[0]
    if (!stage) return
    row[orderKey] = stage[0]
  } else if (orderKey) row[orderKey] = Math.max(0, ...rows.map(item => Number(item[orderKey] || 0))) + 1
  data.value.details[section.name] = [...rows, row]
}

function remove(section: JobSection, row: JobRecordFields) {
  const records = data.value.details[section] ?? []
  if (!records.includes(row)) return
  data.value.details[section] = records.filter(record => record !== row)
  if (section === 'interview' && Number(row.roundNo) > 0) {
    for (const contact of data.value.details.contacts ?? []) {
      if (Number(contact.interviewRoundNo) === Number(row.roundNo)) contact.interviewRoundNo = null
    }
  }
}

function itemTitle(section: JobSectionSpec, row: JobRecordFields, index: number) {
  if (isInterviewRound(section) && row.roundNo != null) return `第 ${row.roundNo} 轮`
  const field = section.fields.find(field => field.key === section.titleKey)
  const title = field ? fieldLabel(row[field.key], field) : ''
  return title || `第 ${index + 1} 项`
}

function removeLabel(section: JobSectionSpec, row: JobRecordFields) {
  const index = data.value.details[section.name]?.indexOf(row) ?? -1
  return `移除${section.label} ${index + 1}`
}
</script>

<template>
  <div class="job-profile-panel" :class="{ 'is-editing': editing }">
    <p v-if="!cards.length" class="job-section-empty" role="status">暂无已填写的结构化岗位内容。</p>
    <section v-for="card in cards" :key="card.key" class="job-profile-card"
      :data-job-chapter="card.key" :aria-labelledby="headingPrefix + '-' + card.key">
      <h3 :id="headingPrefix + '-' + card.key">{{ card.title }}</h3>
      <div v-for="subsection in card.subsections" :key="subsection.key" class="job-profile-subsection">
        <h4 v-if="subsection.title">{{ subsection.title }}</h4>
        <div v-for="block in subsection.blocks" :key="block.label" class="job-profile-block"
          :data-job-section="block.kind === 'rows' ? block.name : undefined">
          <div v-if="block.kind === 'rows' && (editing || (block.label !== (subsection.title ?? card.title) && (!block.singleton || subsection.blocks.length > 1)))"
            class="detail-section-heading job-chapter-subheading">
            <component :is="subsection.title ? 'h5' : 'h4'">{{ block.label }}</component>
            <button v-if="editing && canAdd(block)" type="button" class="text-button" @click="add(block)">{{ block.add }}</button>
          </div>
          <component v-else-if="block.kind === 'fields' && subsection.blocks.length > 1 && block.label !== (subsection.title ?? card.title)"
            :is="subsection.title ? 'h5' : 'h4'">{{ block.label }}</component>
          <template v-if="block.kind === 'fields'">
            <div v-if="editing" class="form-grid">
              <JobInputField v-for="field in block.fields" :key="field.key" v-model="data.profile[field.key]" :field="field" />
            </div>
            <JobRecordFacts v-else :facts="block.facts" />
          </template>
          <template v-else-if="!editing">
            <JobRecordFacts v-if="block.singleton" :facts="jobRecordFacts(block.fields, block.rows[0] ?? {})" />
            <div v-else-if="block.rows.length" class="job-profile-items">
              <details v-for="(row, index) in block.rows" :key="rowKey(row)" class="job-profile-item" open>
                <summary :data-field-key="block.titleKey">{{ itemTitle(block, row, index) }}</summary>
                <JobRecordFacts :facts="readFacts(block, row)" />
                <div v-if="isInterviewRound(block) && contacts.byRound.has(Number(row.roundNo))" class="job-round-contacts">
                  <h6>本轮联系人</h6>
                  <div class="job-profile-items">
                    <details v-for="(contact, contactIndex) in contacts.byRound.get(Number(row.roundNo))" :key="rowKey(contact)"
                      class="job-profile-item" open>
                      <summary data-field-key="name">{{ itemTitle(interviewContactSpec, contact, contactIndex) }}</summary>
                      <JobRecordFacts :facts="readFacts(interviewContactSpec, contact)" />
                    </details>
                  </div>
                </div>
              </details>
            </div>
            <p v-else class="job-section-empty">暂无记录</p>
          </template>
          <div v-else-if="block.rows.length" class="job-profile-items">
            <JobRecordEditor v-for="(row, index) in block.rows" :key="rowKey(row)"
              :row="row" :fields="fieldsFor(block, row)" :title="block.singleton ? undefined : itemTitle(block, row, index)"
              :contact="block.name === 'contacts'" :data-round-number="isInterviewRound(block) ? row.roundNo : undefined"
              :remove-label="removeLabel(block, row)" @remove="remove(block.name, row)">
              <div v-if="isInterviewRound(block)" class="job-round-contacts">
                <div class="detail-section-heading job-round-contacts-heading">
                  <h6>本轮联系人</h6>
                  <button type="button" class="text-button"
                    @click="add(interviewContactSpec, { contactType: 2, interviewRoundNo: row.roundNo })">添加本轮联系人</button>
                </div>
                <div class="job-profile-items">
                  <JobRecordEditor v-for="(contact, contactIndex) in contacts.byRound.get(Number(row.roundNo))" :key="rowKey(contact)"
                    :row="contact" :fields="fieldsFor(interviewContactSpec, contact)" :title="itemTitle(interviewContactSpec, contact, contactIndex)"
                    heading="span" contact :remove-label="removeLabel(interviewContactSpec, contact)"
                    @remove="remove('contacts', contact)" />
                </div>
              </div>
            </JobRecordEditor>
          </div>
        </div>
      </div>
    </section>
  </div>
</template>

<style scoped>
.job-profile-panel {
  display: grid;
  gap: 10px;
  container-type: inline-size;
  min-inline-size: 0;
  overflow-wrap: anywhere;
}
.job-profile-panel.is-editing { display: block; }
.job-profile-panel.is-editing,
.job-profile-panel:not(.is-editing) .job-profile-card {
  border: 1px solid var(--rule);
  border-radius: 12px;
  background: var(--paper);
}
.job-profile-card { min-inline-size: 0; padding: 16px clamp(14px, 3%, 24px); }
.is-editing .job-profile-card + .job-profile-card { border-block-start: 1px solid var(--soft-rule); }
.job-profile-card h3 {
  display: flex;
  align-items: center;
  gap: 9px;
  margin: 0 0 9px;
  color: var(--ink);
  font-size: var(--font-size-section);
}
.job-profile-card h3::before {
  content: '';
  flex: 0 0 3px;
  block-size: 1em;
  border-radius: 2px;
  background: var(--candidate-teal);
}
.job-profile-subsection + .job-profile-subsection {
  margin-block-start: 12px;
  padding-block-start: 12px;
  border-block-start: 1px solid var(--rule);
}
.job-profile-subsection > h4 { margin: 0 0 6px; color: var(--ink); font-weight: var(--font-weight-bold); }
.job-profile-block + .job-profile-block {
  margin-block-start: 10px;
  padding-block-start: 10px;
  border-block-start: 1px solid var(--soft-rule);
}
.job-profile-block :is(h4, h5) { margin: 0 0 6px; color: var(--candidate-teal); }
.job-chapter-subheading, .job-round-contacts-heading { align-items: center; flex-wrap: wrap; }
.job-section-empty {
  margin: 0;
  padding: 6px 8px;
  border-radius: 6px;
  background: var(--desk);
  color: var(--quiet);
  font-size: var(--font-size-body);
  line-height: var(--line-height-body);
}
.job-profile-items { display: grid; gap: 8px; }
.job-profile-item { min-inline-size: 0; }
.job-profile-item + .job-profile-item { padding-block-start: 8px; border-block-start: 1px solid var(--soft-rule); }
.job-profile-item summary {
  padding-block: 4px;
  color: var(--candidate-blue);
  cursor: pointer;
  font-size: var(--font-size-meta);
  font-weight: var(--font-weight-semibold);
}
.job-profile-item summary:focus-visible { outline: 2px solid var(--focus); outline-offset: 2px; }
.job-round-contacts { margin-block-start: 8px; padding-inline-start: 10px; border-inline-start: 1px solid var(--rule); }
.job-round-contacts h6 { margin: 0 0 4px; color: var(--quiet); font-size: var(--font-size-meta); }
.job-round-contacts-heading { margin-block-end: 5px; }
</style>
