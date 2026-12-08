<script setup lang="ts">
import type { JobRecordFact } from './jobProfileFields'
import JobBenefits from './JobBenefits.vue'

defineProps<{ facts: JobRecordFact[] }>()
</script>

<template>
  <dl v-if="facts.length" class="read-record job-read-fields">
    <div v-for="fact in facts" :key="fact.key" class="read-field"
      :class="{ 'read-long': fact.wide, 'job-fact-urgent': fact.urgent }" :data-field-key="fact.key">
      <dt>{{ fact.label }}</dt>
      <dd :class="{ 'job-fact-empty': fact.empty }">
        <JobBenefits v-if="fact.items.length && fact.list === 'benefits'" :items="fact.items" />
        <component v-else-if="fact.items.length" :is="fact.list === 'ordered' ? 'ol' : 'ul'" class="job-fact-list">
          <li v-for="(item, index) in fact.items" :key="index">{{ item }}</li>
        </component>
        <template v-else>{{ fact.value }}</template>
      </dd>
    </div>
  </dl>
</template>

<style scoped src="../../styles/archive-record-fields.css"></style>

<style scoped>
.job-read-fields.read-record {
  --field-label-width: min(116px, 40%);
  grid-template-columns: minmax(0, 1fr);
  column-gap: 18px;
}
.job-read-fields .read-field { padding-block: 5px; }
.job-read-fields .read-long {
  grid-template-columns: minmax(0, 1fr);
  align-items: start;
  row-gap: 2px;
}
.job-read-fields .read-field dt { margin: 0; }
@container (min-width: 470px) {
  .job-read-fields.read-record { grid-template-columns: repeat(2, minmax(0, 1fr)); }
  .job-read-fields .read-long { grid-template-columns: min(120px, 29%) minmax(0, 1fr); }
}
.job-read-fields .read-long dd { max-inline-size: 56em; }
.job-fact-list { margin: 0; padding-inline-start: 1.35em; }
.job-fact-list li + li { margin-block-start: 3px; }
.job-read-fields :is(
  [data-field-key='title'], [data-field-key='workCity'],
  [data-field-key='locationText'], [data-field-key='salaryMin'], [data-field-key='salaryMax']
) dd { font-weight: var(--font-weight-semibold); }
.job-read-fields [data-field-key='title'] dd { color: var(--candidate-blue); }
.job-read-fields .job-fact-urgent dd { color: var(--candidate-purple); font-weight: var(--font-weight-semibold); }
.job-read-fields [data-field-key='openHeadcount'] dd { color: var(--candidate-blue); font-weight: var(--font-weight-bold); }
.job-read-fields :is([data-field-key='workCity'], [data-field-key='locationText']) dd { color: var(--candidate-purple); }
.job-read-fields :is([data-field-key='salaryMin'], [data-field-key='salaryMax']) dd {
  color: var(--candidate-orange);
  font-variant-numeric: tabular-nums;
}
.job-read-fields .read-field > .job-fact-empty { color: var(--quiet); font-weight: var(--font-weight-regular); }
</style>
