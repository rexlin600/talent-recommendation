<script setup lang="ts">
import { computed } from 'vue'
import type { JobRecordFields } from '../../api/jobs'
import InlineDetailValue from '../../components/management/InlineDetailValue.vue'
import type { JobField, JobRecordFact } from './jobProfileFields'
import JobBenefits from './JobBenefits.vue'
import JobRegionField from './JobRegionField.vue'
import JobInputField from './JobInputField.vue'

const props = defineProps<{
  facts: JobRecordFact[]
  heading?: string
  editRecord?: JobRecordFields
  editFields?: (JobField & { displayKey?: string; keepBlank?: boolean })[]
}>()
const editable = computed(
  () => new Map(props.editFields?.map(field => [field.displayKey ?? field.key, field])),
)
const summaries: Record<string, string> = {
  summaryText: 'responsibilities',
  qualificationSummary: 'qualifications',
  contentSummary: 'contentItems',
}
function compact(text: string) {
  return text.replace(/[\s；;。]/gu, '')
}
const shownFacts = computed(() =>
  props.facts.filter(fact => {
    if (props.editRecord && editable.value.has(fact.key)) return true
    if (fact.empty) return false
    // Imports may store the beginning of a numbered list again as a short summary.
    const list = summaries[fact.key] && props.facts.find(item => item.key === summaries[fact.key])
    return !list || !compact(list.value).startsWith(compact(fact.value))
  }),
)
function displayedItems(fact: JobRecordFact) {
  return fact.list === 'ordered' && fact.items.length === 1
    ? fact.items[0]
        .split(/\r?\n/)
        .map(line => line.trim())
        .filter(Boolean)
    : fact.items
}

function update(key: string, value: JobRecordFields[string]) {
  if (!props.editRecord) return
  if (value === undefined) delete props.editRecord[key]
  else props.editRecord[key] = value
}
</script>

<template>
  <dl
    v-if="shownFacts.length"
    class="read-record job-read-fields"
    :class="{ 'job-facts-editing': editRecord }"
  >
    <div
      v-for="fact in shownFacts"
      :key="fact.key"
      class="read-field"
      :class="{
        'read-long': editRecord
          ? editable.get(fact.key)?.input === 'textarea' || fact.key === 'workCity'
          : fact.wide,
        'job-fact-urgent': fact.urgent,
      }"
      :data-field-key="fact.key"
    >
      <dt :class="{ 'heading-duplicate': !editRecord && fact.label === heading }">{{ fact.label }}</dt>
      <dd :class="{ 'job-fact-empty': fact.empty }">
        <InlineDetailValue :editing="Boolean(editRecord && editable.has(fact.key))" block>
          <JobBenefits v-if="fact.items.length && fact.list === 'benefits'" :items="fact.items" />
          <component
            v-else-if="fact.items.length"
            :is="fact.list === 'ordered' ? 'ol' : 'ul'"
            class="job-fact-list"
          >
            <li v-for="(item, index) in displayedItems(fact)" :key="index">{{ item }}</li>
          </component>
          <template v-else>{{ fact.value }}</template>
          <template v-if="editRecord && editable.get(fact.key)" #control>
            <JobRegionField v-if="fact.key === 'workCity'" :row="editRecord" />
            <JobInputField
              v-else
              inline
              :field="editable.get(fact.key)!"
              :keep-blank="editable.get(fact.key)?.keepBlank"
              :model-value="editRecord[editable.get(fact.key)!.key]"
              @update:model-value="update(editable.get(fact.key)!.key, $event)"
            />
          </template>
        </InlineDetailValue>
      </dd>
    </div>
  </dl>
</template>

<style scoped src="../../styles/archive-record-fields.css"></style>

<style scoped>
.job-read-fields.read-record {
  --field-label-width: min(105px, 34%);
  grid-template-columns: minmax(0, 1fr);
  column-gap: 18px;
}
.job-read-fields .read-long {
  grid-template-columns: minmax(0, 1fr);
  align-items: start;
  row-gap: 2px;
}
.job-read-fields .read-field {
  border: 0;
}
.job-read-fields .read-field dt {
  margin: 0;
  background: none;
  padding: 5px 0;
  color: var(--quiet);
}
.job-read-fields .read-field dd {
  line-height: var(--line-height-body);
}
@container (min-width: 470px) {
  .job-read-fields.read-record {
    grid-template-columns: repeat(2, minmax(0, 1fr));
  }
  .job-read-fields .read-long {
    grid-template-columns: var(--field-label-width) minmax(0, 1fr);
  }
}
.job-read-fields .read-long dd {
  max-inline-size: 56em;
}
.job-read-fields.job-facts-editing {
  gap: 10px 14px;
}
.job-read-fields.job-facts-editing .read-field {
  grid-template-columns: minmax(0, 1fr);
  align-content: start;
  row-gap: 0;
}
.job-read-fields.job-facts-editing .read-field dd {
  max-inline-size: none;
  padding: 0;
}
.job-read-fields.job-facts-editing .read-field dt {
  padding-block: 0 4px;
}
.job-read-fields .read-field:has(.heading-duplicate) {
  grid-template-columns: minmax(0, 1fr);
  grid-column: 1 / -1;
}
.job-read-fields .read-field .heading-duplicate {
  position: absolute;
  inline-size: 1px;
  block-size: 1px;
  padding: 0;
  overflow: hidden;
  clip-path: inset(50%);
}
.job-fact-list {
  margin: 0;
  padding-inline-start: 1.35em;
}
.job-fact-list li + li {
  margin-block-start: 3px;
}
.job-read-fields
  :is(
    [data-field-key='title'],
    [data-field-key='workCity'],
    [data-field-key='locationText'],
    [data-field-key='salaryMin'],
    [data-field-key='salaryMax']
  )
  dd {
  font-weight: var(--font-weight-semibold);
}
.job-read-fields [data-field-key='title'] dd {
  color: var(--candidate-blue);
}
.job-read-fields .job-fact-urgent dd {
  color: var(--candidate-orange);
  font-weight: var(--font-weight-semibold);
}
.job-read-fields [data-field-key='openHeadcount'] dd {
  color: var(--candidate-blue);
  font-weight: var(--font-weight-bold);
}
.job-read-fields :is([data-field-key='salaryMin'], [data-field-key='salaryMax']) dd {
  color: var(--candidate-orange);
  font-variant-numeric: tabular-nums;
}
.job-read-fields .read-field > .job-fact-empty {
  color: var(--quiet);
  font-weight: var(--font-weight-regular);
}
</style>
