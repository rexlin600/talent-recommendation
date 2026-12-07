<script setup lang="ts">
import { computed, useId } from 'vue'
import type { JobProfileInput, JobRecordFields, JobSection } from '../../api/jobs'
import JobInputField from './JobInputField.vue'
import { fieldLabel, profileChapters, profileGroups, sectionSpecs, type JobField } from './jobProfileFields'

const props = defineProps<{ editing?: boolean; minimumEducationLabel?: string }>()
const data = defineModel<JobProfileInput>({ required: true })
const headingPrefix = useId()
let nextKey = 0
const keys = new WeakMap<JobRecordFields, number>()

const interviewOptions = computed<JobField>(() => ({
  key: 'interviewRoundNo',
  label: '关联面试轮次',
  options: (data.value.details.interviewRounds ?? []).map(row => [Number(row.roundNo), `第 ${row.roundNo} 轮`]),
}))
const groups = computed(() => profileGroups.map(group => ({
  ...group,
  fields: group.fields.filter(field => !field.readOnly),
  facts: readFacts(group.fields, data.value.profile),
})).filter(group => props.editing || group.facts.length))
const sections = computed(() => sectionSpecs.flatMap(spec => {
  const available = data.value.details[spec.name] ?? []
  const rows = props.editing ? available : available.filter(row =>
    readFacts(fieldsFor(spec.name, row, spec.fields), row).length
    || (spec.name === 'interviewRounds' && row.roundNo != null)
    || (spec.name === 'recruitingContacts' && (row.hasPhone || row.hasWechat)))
  if (!props.editing && spec.name === 'recruitingContacts') {
    return [
      { ...spec, rows: rows.filter(row => row.contactType === 1), label: '客户负责人' },
      { ...spec, rows: rows.filter(row => row.contactType !== 1), chapter: 'interviews' as const, label: '面试与招聘联系人' },
    ]
  }
  return [{ ...spec, rows }]
}).filter(spec => props.editing || spec.rows.length))
const chapters = computed(() => profileChapters.map(chapter => ({
  ...chapter,
  groups: groups.value.filter(group => group.chapter === chapter.key),
  sections: sections.value.filter(section => section.chapter === chapter.key),
})))
const contactChannels = [
  { key: 'phone', flag: 'hasPhone', label: '电话' },
  { key: 'wechat', flag: 'hasWechat', label: '微信' },
] as const

function rowKey(row: JobRecordFields) {
  let key = keys.get(row)
  if (key === undefined) {
    key = ++nextKey
    keys.set(row, key)
  }
  return key
}

function fieldsFor(name: JobSection, row: JobRecordFields, fields: JobField[]) {
  if (name === 'recruitingContacts') return row.contactType === 2 || row.interviewRoundNo != null ? fields.concat(interviewOptions.value) : fields
  if (name === 'employmentStages' && row.stageType !== 3) return fields.filter(field => field.key !== 'offJobTraining')
  return fields
}

function readFacts(fields: JobField[], row: JobRecordFields) {
  return fields.flatMap(field => {
    const value = field.key === 'educationLevelMin' && props.minimumEducationLabel
      ? props.minimumEducationLabel : fieldLabel(row[field.key], field)
    if (!value.trim()) return []
    const displayLength = [...value].reduce((length, character) => length + (character.charCodeAt(0) > 255 ? 2 : 1), 0)
    const wide = /[\r\n]/.test(value) || displayLength > 36
    return [{
      key: field.key, label: field.label, value, wide,
      urgent: field.key === 'urgency' && Number(row[field.key]) >= 2,
    }]
  })
}

function add(section: JobSection) {
  const spec = sectionSpecs.find(item => item.name === section)
  if (!spec) return
  const rows = data.value.details[section] || []
  const row = { ...spec.defaults }
  if (spec.orderKey) {
    const orderKey = spec.orderKey
    row[orderKey] = Math.max(0, ...rows.map(item => Number(item[orderKey] || 0))) + 1
  }
  data.value.details[section] = [...rows, row]
}

function remove(section: JobSection, index: number) {
  const old = data.value.details[section] || []
  const removed = old[index]
  data.value.details[section] = old.filter((_, i) => i !== index)
  if (section === 'interviewRounds' && removed?.roundNo != null) {
    for (const contact of data.value.details.recruitingContacts ?? []) {
      if (contact.interviewRoundNo === removed.roundNo) contact.interviewRoundNo = null
    }
  }
}

function itemTitle(section: JobSection, row: JobRecordFields, index: number) {
  if (section === 'interviewRounds') return `第 ${row.roundNo} 轮`
  const identifier = row.requirementName || row.locationText || row.name
  return identifier ? String(identifier) : `第 ${index + 1} 项`
}

function updateChannel(row: JobRecordFields, key: string, value: string) {
  if (value.trim()) row[key] = value
  else delete row[key]
}
</script>

<template>
  <div class="job-profile-panel" :class="{ 'is-editing': editing }">
    <section v-for="chapter in chapters" :key="chapter.key" class="job-profile-chapter"
      :data-job-chapter="chapter.key" :aria-labelledby="headingPrefix + '-' + chapter.key">
      <h3 :id="headingPrefix + '-' + chapter.key">{{ chapter.title }}</h3>
      <div v-for="group in chapter.groups" :key="group.label" class="job-profile-subsection">
        <h4 v-if="group.label !== chapter.title && (chapter.groups.length > 1 || chapter.sections.length)">{{ group.label }}</h4>
        <div v-if="editing" class="form-grid">
          <JobInputField v-for="field in group.fields" :key="field.key" v-model="data.profile[field.key]" :field="field" />
        </div>
        <dl v-else class="read-record job-read-fields">
          <div v-for="fact in group.facts" :key="fact.key" class="read-field"
            :class="{ 'read-long': fact.wide, 'job-fact-urgent': fact.urgent }" :data-field-key="fact.key">
            <dt>{{ fact.label }}</dt><dd>{{ fact.value }}</dd>
          </div>
        </dl>
      </div>
      <div v-for="section in chapter.sections" :key="section.name" class="job-profile-subsection">
        <div class="detail-section-heading job-chapter-subheading">
          <h4>{{ section.label }}</h4>
          <button v-if="editing && (!section.singleton || !section.rows.length)" type="button" class="text-button"
            @click="add(section.name)">{{ section.add }}</button>
        </div>
        <div v-if="section.rows.length" class="job-profile-items">
          <div v-for="(row, index) in section.rows" :key="rowKey(row)" class="job-profile-item">
            <div v-if="editing || section.name === 'interviewRounds'" class="detail-section-heading">
              <h5 v-if="!section.singleton">{{ itemTitle(section.name, row, index) }}</h5>
              <button v-if="editing" type="button" class="text-button job-remove-row" :aria-label="`移除${section.label} ${index + 1}`"
                @click="remove(section.name, index)">移除</button>
            </div>
            <div v-if="editing" class="form-grid">
              <JobInputField v-for="field in fieldsFor(section.name, row, section.fields)" :key="field.key"
                v-model="row[field.key]" :field="field" />
            </div>
            <dl v-else class="read-record job-read-fields">
              <div v-for="fact in readFacts(fieldsFor(section.name, row, section.fields), row)" :key="fact.key"
                class="read-field" :class="{ 'read-long': fact.wide }" :data-field-key="fact.key">
                <dt>{{ fact.label }}</dt><dd>{{ fact.value }}</dd>
              </div>
            </dl>
            <div v-if="section.name === 'recruitingContacts' && editing" class="form-grid job-contact-fields">
              <div v-for="channel in contactChannels" :key="channel.key">
                <label class="form-field">
                  <span>{{ channel.label }}</span>
                  <input :value="typeof row[channel.key] === 'string' ? row[channel.key] as string : ''"
                    autocomplete="off" maxlength="128" :placeholder="row[channel.flag] ? '已保存，留空保留' : '选填'"
                    @input="updateChannel(row, channel.key, ($event.target as HTMLInputElement).value)">
                </label>
                <label v-if="row[channel.flag]" class="job-clear-channel">
                  <input :checked="row[channel.key] === null" type="checkbox"
                    @change="($event.target as HTMLInputElement).checked ? row[channel.key] = null : delete row[channel.key]">
                  <span>清除已保存的{{ channel.label }}</span>
                </label>
              </div>
            </div>
            <p v-else-if="section.name === 'recruitingContacts' && (row.hasPhone || row.hasWechat)" class="secondary job-contact-fields">
              {{ [row.hasPhone ? '电话已保存' : '', row.hasWechat ? '微信已保存' : ''].filter(Boolean).join(' · ') }}
            </p>
          </div>
        </div>
      </div>
      <p v-if="!chapter.groups.length && !chapter.sections.length" class="job-chapter-empty">暂无内容</p>
    </section>
  </div>
</template>

<style scoped src="../../styles/archive-record-fields.css"></style>

<style scoped>
.job-profile-panel {
  container: job-profile / inline-size;
  min-inline-size: 0;
  border: 1px solid var(--rule);
  border-radius: 12px;
  background: var(--paper);
  overflow-wrap: anywhere;
}
.job-profile-chapter { padding: 16px clamp(14px, 3%, 24px); }
.job-profile-chapter + .job-profile-chapter { border-block-start: 1px solid var(--soft-rule); }
.job-profile-chapter h3 {
  display: flex;
  align-items: center;
  gap: 9px;
  margin: 0 0 9px;
  color: var(--ink);
  font-size: var(--font-size-section);
}
.job-profile-chapter h3::before {
  content: '';
  flex: 0 0 3px;
  block-size: 1em;
  border-radius: 2px;
  background: var(--candidate-teal);
}
.job-profile-subsection + .job-profile-subsection {
  margin-block-start: 10px;
  padding-block-start: 10px;
  border-block-start: 1px solid var(--soft-rule);
}
.job-profile-subsection h4 { margin: 0 0 6px; color: var(--candidate-teal); }
.job-chapter-subheading { align-items: center; }
.job-chapter-empty {
  display: grid;
  align-content: center;
  min-block-size: 3lh;
  margin: 0;
  padding-inline: 12px;
  border-radius: 6px;
  background: var(--desk);
  color: var(--quiet);
  font-size: var(--font-size-body);
  line-height: var(--line-height-body);
}
.job-profile-items { display: grid; gap: 8px; }
.job-profile-item { min-inline-size: 0; }
.job-profile-item + .job-profile-item { padding-block-start: 8px; border-block-start: 1px solid var(--soft-rule); }
.job-profile-item h5 { margin: 0 0 5px; color: var(--candidate-blue); font-size: var(--font-size-meta); }
.is-editing .job-profile-item { padding: 8px 10px; border: 1px solid var(--soft-rule); border-radius: 6px; }
.job-remove-row { margin-inline-start: auto; }
.job-read-fields.read-record {
  --field-label-width: min(116px, 40%);
  grid-template-columns: minmax(0, 1fr);
  column-gap: 18px;
}
.job-read-fields .read-field { padding-block: 5px; }
.job-read-fields .read-long {
  grid-template-columns: min(120px, 29%) minmax(0, 1fr);
  align-items: start;
}
.job-read-fields .read-field dt { margin: 0; }
@container job-profile (min-width: 470px) {
  .job-read-fields.read-record { grid-template-columns: repeat(2, minmax(0, 1fr)); }
}
.job-read-fields .read-long dd { max-inline-size: 56em; }
.job-read-fields :is(
  [data-field-key='title'], [data-field-key='requirementName'],
  [data-field-key='educationLevelMin'], [data-field-key='workCity'],
  [data-field-key='locationText'], [data-field-key='salaryMin'], [data-field-key='salaryMax']
) dd { font-weight: var(--font-weight-semibold); }
.job-read-fields :is([data-field-key='title'], [data-field-key='requirementName']) dd { color: var(--candidate-blue); }
.job-read-fields :is([data-field-key='groupTag'], .job-fact-urgent) dd { color: var(--candidate-purple); font-weight: var(--font-weight-semibold); }
.job-read-fields [data-field-key='openHeadcount'] dd { color: var(--candidate-blue); font-weight: var(--font-weight-bold); }
.job-read-fields :is([data-field-key='educationLevelMin'], [data-field-key='workCity'], [data-field-key='locationText']) dd { color: var(--candidate-purple); }
.job-read-fields :is([data-field-key='salaryMin'], [data-field-key='salaryMax']) dd {
  color: var(--candidate-orange);
  font-variant-numeric: tabular-nums;
}
.job-contact-fields { margin-top: 10px; }
.job-clear-channel { display: flex; align-items: center; gap: 4px; margin-top: 4px; color: var(--quiet); }
</style>
