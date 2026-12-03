<script setup lang="ts">
import { computed } from 'vue'
import ResumeFieldValue from './ResumeFieldValue.vue'
import type { ResumeReadRow } from './resumePresentation'

const props = defineProps<{ rows: ResumeReadRow[]; additionalFields?: boolean }>()
const coreColumns = [
  { key: 'expectedTitle', label: '期望职位' },
  { key: 'expectedCity', label: '期望城市' },
  { key: 'salaryText', label: '期望薪资' },
  { key: 'noticePeriodDays', label: '到岗时间' },
] as const
const industryColumn = { key: 'expectedIndustry', label: '期望行业' } as const
const additionalColumns = [
  { key: 'expectedFunction', label: '期望职能' },
  { key: 'expectedJobType', label: '工作性质' },
  { key: 'jobSearchStatus', label: '求职状态' },
]
const columns = computed(() => [
  ...coreColumns,
  ...[industryColumn, ...(props.additionalFields ? additionalColumns : [])]
    .filter(column => props.rows.some(row => row.fields.some(field => field.key === column.key))),
])
const intents = computed(() => props.rows.map((row, index) => ({
  number: index + 1,
  fields: new Map(row.fields.map(field => [field.key, field])),
})))
</script>

<template>
  <table class="resume-intent-table" :class="{ 'extended-intents': additionalFields && columns.length > 5 }" aria-label="求职意向列表">
    <colgroup><col class="intent-number"><col v-for="column in columns" :key="column.key" :data-intent-column="column.key"></colgroup>
    <thead><tr>
      <th scope="col">序号</th>
      <th v-for="column in columns" :key="column.key" scope="col">{{ column.label }}</th>
    </tr></thead>
    <tbody>
      <tr v-for="row in intents" :key="row.number" :data-intent-index="row.number">
        <th scope="row">{{ row.number }}</th>
        <td v-for="column in columns" :key="column.key" :data-field-key="column.key">
          <ResumeFieldValue :field="row.fields.get(column.key)" fallback="—" compact />
        </td>
      </tr>
    </tbody>
  </table>
</template>

<style scoped>
.resume-intent-table { table-layout: fixed; width: 100%; border-collapse: collapse; }
.intent-number { width: 44px; }
[data-intent-column='expectedCity'] { width: 18%; }
[data-intent-column='salaryText'] { width: 22%; }
[data-intent-column='noticePeriodDays'] { width: 15%; }
[data-intent-column='expectedIndustry'] { width: 20%; }
.resume-intent-table :is(th, td) { padding: 7px 8px; text-align: start; vertical-align: middle; }
.resume-intent-table thead { background: var(--desk); color: var(--quiet); font-weight: var(--font-weight-semibold); }
.resume-intent-table tbody tr { border-bottom: 1px solid var(--soft-rule); }
.resume-intent-table tbody tr:focus { outline: 0; background: var(--accent-soft); }
.resume-intent-table tr > th:first-child { padding-inline: 0; text-align: center; }
.resume-intent-table th[scope='row'] { color: var(--quiet); font-weight: var(--font-weight-medium); font-variant-numeric: tabular-nums; }
.resume-intent-table td[data-field-key='expectedTitle'] { color: var(--accent); font-weight: var(--font-weight-semibold); }
.resume-intent-table td[data-field-key='salaryText'] { color: var(--candidate-orange); font-weight: var(--font-weight-semibold); }
.resume-intent-table.extended-intents { min-width: 42rem; table-layout: auto; }
@container (max-width: 580px) {
  .intent-number { width: 32px; }
  [data-intent-column='noticePeriodDays'] { width: 56px; }
  .resume-intent-table :is(th, td) { padding-inline: 4px; }
}
</style>
