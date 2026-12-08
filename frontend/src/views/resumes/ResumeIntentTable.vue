<script setup lang="ts">
import { computed } from 'vue'
import ResumeFieldValue from './ResumeFieldValue.vue'
import type { ResumeReadRow } from './resumePresentation'

const props = defineProps<{ rows: ResumeReadRow[] }>()
const noticeColumn = { key: 'noticePeriodDays', label: '到岗时间' }
const groups = [
  {
    className: 'talent-intent-primary', columns: [
      { key: 'expectedCity', label: '期望城市' },
      { key: 'salaryText', label: '期望薪资' },
      noticeColumn,
    ],
  },
  {
    className: 'talent-intent-secondary', columns: [
      { key: 'expectedIndustry', label: '期望行业' },
      { key: 'expectedTitle', label: '期望岗位' },
    ],
  },
]
const intents = computed(() => props.rows.map((row, index) => ({
  number: index + 1,
  sourceNumber: (row.intentIndex ?? index) + 1,
  primary: row.primaryIntent,
  fields: new Map(row.fields.map(field => [field.key, field])),
})))
</script>

<template>
  <ol class="talent-intents" role="list" aria-label="求职意向列表">
    <li v-for="row in intents" :key="row.sourceNumber" class="talent-intent" :data-intent-index="row.sourceNumber">
      <span class="talent-intent-number" aria-hidden="true">{{ row.number }}</span>
      <div class="talent-intent-fields">
        <div v-if="row.primary || row.fields.has('preference')" class="intent-markers">
          <strong v-if="row.primary">主意向</strong>
          <span v-if="row.fields.has('preference')">意向偏好 <ResumeFieldValue :field="row.fields.get('preference')" /></span>
        </div>
        <dl v-for="group in groups" :key="group.className" :class="group.className">
          <div v-for="column in group.columns" :key="column.key" :data-field-key="column.key">
            <dt>{{ column.label }}</dt>
            <dd>
              <template v-if="column.key === noticeColumn.key && row.fields.has('availableOn')">
                <template v-if="row.fields.has(noticeColumn.key)"><ResumeFieldValue :field="row.fields.get(noticeColumn.key)" /> · </template>
                <ResumeFieldValue :field="row.fields.get('availableOn')" />
              </template>
              <ResumeFieldValue v-else :field="row.fields.get(column.key)" fallback="—" />
            </dd>
          </div>
        </dl>
      </div>
    </li>
  </ol>
</template>

<style scoped>
.talent-intents { container: talent-intents / inline-size; margin: 0; padding: 0; list-style: none; }
.talent-intent {
  display: grid; grid-template-columns: 2em minmax(0, 1fr); gap: 8px; padding-block: 10px;
}
.talent-intent + .talent-intent { border-top: 1px solid var(--soft-rule); }
.talent-intent:focus { outline: 2px solid var(--accent); outline-offset: -2px; }
.talent-intent-number {
  text-align: center; color: var(--quiet); font-size: var(--font-size-meta);
  font-weight: var(--font-weight-semibold); font-variant-numeric: tabular-nums; line-height: var(--line-height-compact);
}
.talent-intent-fields { display: grid; gap: 8px; }
.intent-markers { display: flex; flex-wrap: wrap; align-items: baseline; gap: 4px 10px; color: var(--quiet); }
.intent-markers strong { color: var(--accent); font-weight: var(--font-weight-semibold); }
.talent-intent-fields dl {
  display: grid; grid-template-columns: repeat(3, minmax(0, 1fr)); gap: 6px 16px; margin: 0;
}
.talent-intent-fields dl > div {
  display: grid; grid-template-columns: max-content minmax(0, 1fr); align-items: baseline;
  align-content: start; column-gap: 6px; text-align: start;
}
.talent-intent-fields dt {
  color: var(--quiet); font-size: var(--font-size-meta); line-height: var(--line-height-compact); white-space: nowrap;
}
.talent-intent-fields dd {
  min-width: 0; margin: 0; font-size: var(--font-size-body); line-height: var(--line-height-body); overflow-wrap: anywhere;
}
.talent-intent-secondary [data-field-key='expectedTitle'] { grid-column: 2 / -1; }
.talent-intent-secondary [data-field-key='expectedTitle'] dd { color: var(--accent); font-weight: var(--font-weight-semibold); }
.talent-intent-primary [data-field-key='salaryText'] dd { color: var(--candidate-orange); font-weight: var(--font-weight-semibold); }

@container talent-intents (max-width: 540px) {
  .talent-intent-fields dl { grid-template-columns: repeat(2, minmax(0, 1fr)); column-gap: 10px; }
  .talent-intent-primary [data-field-key='noticePeriodDays'] { grid-column: 1 / -1; }
  .talent-intent-secondary [data-field-key='expectedTitle'] { grid-column: auto; }
}

@container talent-intents (max-width: 350px) {
  .talent-intent-fields dl { grid-template-columns: minmax(0, 1fr); }
}
</style>
