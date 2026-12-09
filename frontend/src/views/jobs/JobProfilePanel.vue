<script setup lang="ts">
import { computed, useId } from 'vue'
import type { JobDetail, JobProfileInput, JobRecordFields, JobSection } from '../../api/jobs'
import JobInputField from './JobInputField.vue'
import JobRecordEditor from './JobRecordEditor.vue'
import JobRecordFacts from './JobRecordFacts.vue'
import {
  fieldLabel, fieldsForJobDetail, jobDetailCards, jobRecordFacts, profileGroups,
  recruitingContactSpec, recruitingGroup, sectionSpecs, type ChapterKey, type JobField, type JobSectionSpec,
} from './jobProfileFields'

const props = defineProps<{
  editBlock?: string
  editable?: boolean
  busy?: boolean
  saving?: boolean
  recruitingDetails?: Pick<JobDetail['job'], 'status' | 'openHeadcount' | 'headcountChangeNote' | 'recruitingStartedOn' | 'recruitingEndsOn'>
}>()
const emit = defineEmits<{ edit: [key: string]; cancel: []; recruiting: [] }>()
const data = defineModel<JobProfileInput>({ required: true })
const headingPrefix = useId()
let nextKey = 0
const keys = new WeakMap<JobRecordFields, number>()
const rowVariants = new WeakMap<JobRecordFields, boolean>()
const interviewContactSpec = computed(() => ({
  ...fieldsForJobDetail(recruitingContactSpec),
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
  const sources = [...profileGroups.map(group => ({
    ...fieldsForJobDetail(group), editFields: group.fields, record: data.value.profile,
  })), { ...recruitingGroup, editFields: [], record: props.recruitingDetails ?? {} }]
  const offerKeys = new Set(['employmentType', 'workMode', 'expectedStartDate'])
  return sources.flatMap(({ record, ...group }) => {
    const offer = group.chapter === 'overview' ? group.fields.filter(field => offerKeys.has(field.key)) : []
    const fields = group.fields.filter(field => !(group.chapter === 'overview' && offerKeys.has(field.key)))
    const rendered = [{
      ...group, fields, editFields: group.editFields.filter(field => !(group.chapter === 'overview' && offerKeys.has(field.key))),
      kind: 'fields' as const, facts: jobRecordFacts(fields, record, '未填写'),
    }]
    if (offer.length) rendered.push({
      ...group, chapter: 'job-offer', label: '用工与办公', fields: offer, editFields: offer,
      kind: 'fields', facts: jobRecordFacts(offer, record, '未填写'),
    })
    return rendered
  })
})
const sections = computed(() => sectionSpecs.map(spec => {
  const storedRows = data.value.details[spec.name] ?? []
  const orderKey = spec.orderKey
  const filteredRows = orderKey === 'roundNo' || orderKey === 'stageType'
    ? storedRows.filter(row => {
      const singleton = rowVariants.get(row) ?? row[orderKey] === 0
      rowVariants.set(row, singleton)
      return singleton === (spec.fixedNumber !== undefined)
    })
    : storedRows
  const readSpec = fieldsForJobDetail(spec)
  const key = blockKey(readSpec)
  const editing = props.editBlock === key
  const rows = spec.name === 'contacts' && !editing ? contacts.value.unassigned
    : orderKey ? orderedRows(filteredRows, orderKey) : filteredRows
  return { ...(editing ? spec : readSpec), rows, kind: 'rows' as const }
}))
const cards = computed(() => jobDetailCards.map(card => ({
  ...card,
  subsections: card.subsections.map(subsection => ({
    key: subsection.chapters[0],
    title: subsection.title,
    blocks: blocksFor(subsection.chapters),
  })).filter(subsection => subsection.blocks.length),
})))
function blockKey(block: { chapter: ChapterKey; label: string }) {
  return `${block.chapter}:${block.label}`
}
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
  const used = new Set((data.value.details.workPlan ?? [])
    .filter(item => item !== row).map(item => Number(item.stageType)))
  return section.fields.find(field => field.key === 'stageType')?.options?.filter(([code]) => !used.has(Number(code))) ?? []
}

function fieldsFor(section: JobSectionSpec, row: JobRecordFields, editing = false) {
  if (isInterviewRound(section)) {
    const contacts = data.value.details.contacts ?? []
    return section.fields.concat({
      key: 'contactId', label: '招聘联系人',
      options: contacts.flatMap(contact => typeof contact.contactId === 'string'
        ? [[contact.contactId, String(contact.name || contact.contactId)] as const] : []),
    })
  }
  if (section.name === 'contacts') {
    return section.fields.concat(interviewOptions.value)
  }
  if (section.name === 'workPlan' && section.fixedNumber === undefined) {
    const fields = row.stageType === 3 ? section.fields : section.fields.filter(field => field.key !== 'offJobTraining')
    return editing ? fields.map(field => field.key === 'stageType'
      ? { ...field, options: availableStages(section, row) } : field) : fields
  }
  return section.fields
}

function readFacts(section: JobSectionSpec, row: JobRecordFields) {
  const fields = fieldsFor(section, row).filter(field => field.key !== section.titleKey)
  return jobRecordFacts(fields, row, '未填写')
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
  if (orderKey === 'roundNo' || orderKey === 'stageType') {
    const inserted = [...rows, row]
    data.value.details[section.name] = inserted
    const reactiveRow = data.value.details[section.name]?.at(-1)
    if (reactiveRow) rowVariants.set(reactiveRow, section.fixedNumber !== undefined)
  } else data.value.details[section.name] = [...rows, row]
}

function remove(section: JobSection, row: JobRecordFields) {
  const records = data.value.details[section] ?? []
  if (!records.includes(row)) return
  data.value.details[section] = records.filter(record => record !== row)
  if (section === 'contacts' && row.contactId) {
    for (const interview of data.value.details.interview ?? []) {
      if (interview.contactId === row.contactId) interview.contactId = null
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
  <div class="job-profile-panel">
    <section v-for="card in cards" :key="card.key" class="job-profile-card"
      :data-job-chapter="card.key" :aria-labelledby="headingPrefix + '-' + card.key">
      <h3 :id="headingPrefix + '-' + card.key">{{ card.title }}</h3>
      <div v-for="subsection in card.subsections" :key="subsection.key" class="job-profile-subsection">
        <h4 v-if="subsection.title">{{ subsection.title }}</h4>
        <div v-for="block in subsection.blocks" :key="blockKey(block)" class="job-profile-block"
          :class="{ 'is-editing': editBlock === blockKey(block) }" :data-job-edit-block="blockKey(block)"
          :data-job-section="block.kind === 'rows' ? block.name : undefined">
          <div class="detail-section-heading job-chapter-subheading">
            <component :is="subsection.title ? 'h5' : 'h4'">{{ block.label }}</component>
            <button v-if="block.chapter === 'recruiting' && editBlock !== blockKey(block)" type="button"
              class="text-button" :disabled="busy || Boolean(editBlock)" @click="emit('recruiting')">
              <span class="sr-only">编辑{{ block.label }}</span><span aria-hidden="true">编辑</span>
            </button>
            <button v-else-if="block.chapter !== 'recruiting' && editable && editBlock !== blockKey(block)"
              class="text-button" type="button" :aria-label="'编辑' + block.label"
              :disabled="busy || Boolean(editBlock)" @click="emit('edit', blockKey(block))">编辑</button>
            <button v-if="block.kind === 'rows' && editBlock === blockKey(block) && canAdd(block)" type="button"
              class="text-button" :disabled="busy" @click="add(block)">{{ block.add }}</button>
          </div>
          <slot v-if="block.chapter === 'recruiting' && editBlock === blockKey(block)" name="recruiting" />
          <template v-else-if="block.kind === 'fields'">
            <div v-if="editBlock === blockKey(block)" class="form-grid">
              <JobInputField v-for="field in block.editFields" :key="field.key" v-model="data.profile[field.key]" :field="field" />
            </div>
            <JobRecordFacts v-else :facts="block.facts" />
          </template>
          <template v-else-if="editBlock !== blockKey(block)">
            <JobRecordFacts v-if="block.singleton" :facts="jobRecordFacts(block.fields, block.rows[0] ?? {}, '未填写')" />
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
            <p v-else class="job-section-empty">{{ block.name === 'contacts' && contacts.byRound.size ? '关联联系人显示在各轮面试下。' : '暂无记录' }}</p>
          </template>
          <div v-else-if="block.rows.length" class="job-profile-items">
            <JobRecordEditor v-for="(row, index) in block.rows" :key="rowKey(row)"
              :row="row" :fields="fieldsFor(block, row, true)" :title="block.singleton ? undefined : itemTitle(block, row, index)"
              :contact="block.name === 'contacts'" :data-round-number="isInterviewRound(block) ? row.roundNo : undefined"
              :remove-label="removeLabel(block, row)" @remove="remove(block.name, row)" />
          </div>
          <p v-else class="job-section-empty">暂无记录，可在这里新增。</p>
          <slot v-if="editBlock === blockKey(block)" name="feedback" />
          <div v-if="editBlock === blockKey(block)" class="job-inline-actions">
            <button type="button" class="register-button" :disabled="busy" @click="emit('cancel')">取消</button>
            <button type="submit" class="register-button primary" :disabled="busy">{{ saving ? '正在保存…' : '保存此处' }}</button>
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
.job-profile-card {
  border: 1px solid var(--rule);
  border-radius: 12px;
  background: var(--paper);
}
.job-profile-card { min-inline-size: 0; padding: 16px clamp(14px, 3%, 24px); }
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
.job-chapter-subheading { align-items: center; flex-wrap: wrap; margin-block-end: 4px; }
.job-chapter-subheading .text-button { margin-inline-start: auto; }
.job-profile-block.is-editing { display: grid; gap: 8px; }
.job-inline-actions { display: flex; flex-wrap: wrap; justify-content: flex-end; gap: 6px; }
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
