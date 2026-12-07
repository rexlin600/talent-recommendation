<script setup lang="ts">
import { computed } from 'vue'
import { jobQualityStatuses, type JobSource } from '../../api/jobs'

const props = defineProps<{ snapshot: NonNullable<JobSource['attempts'][number]['snapshot']> }>()

function object(value: unknown): Record<string, unknown> {
  return value && typeof value === 'object' && !Array.isArray(value) ? value as Record<string, unknown> : {}
}

function text(value: unknown) {
  return typeof value === 'string' ? value.trim() : ''
}

function location(value: unknown) {
  const locator = object(value)
  return [
    text(locator.sheet) && `工作表 ${locator.sheet}`,
    typeof locator.page === 'number' ? `第 ${locator.page} 页` : '',
    typeof locator.row === 'number' ? `第 ${locator.row} 行` : '',
    typeof locator.line === 'number' ? `第 ${locator.line} 行` : '',
  ].filter(Boolean).join(' · ')
}

const rows = computed(() => Object.entries(object(object(props.snapshot.parsedJson).evidence)).flatMap(([field, records]) => (
  Array.isArray(records) ? records.flatMap((item, index) => {
    const evidence = object(item)
    const quote = text(evidence.quote)
    return quote ? [{ key: `${field}:${index}`, label: text(evidence.label) || field, quote, location: location(evidence.locator) }] : []
  }) : []
)))
const findings = computed(() => {
  const values = props.snapshot.qualityFindings
  if (!Array.isArray(values)) return []
  return [...new Set(values.map(value => text(value) || text(object(value).message)).filter(Boolean))]
})
</script>

<template>
  <p v-if="snapshot.qualityStatus" class="secondary">质量 · {{ jobQualityStatuses[snapshot.qualityStatus] }}</p>
  <ul v-if="findings.length" class="detail-list job-evidence-findings" aria-label="解析发现">
    <li v-for="finding in findings" :key="finding">{{ finding }}</li>
  </ul>
  <div v-if="rows.length" class="detail-table-wrap">
    <table class="detail-table" aria-label="字段原文映射">
      <thead><tr><th scope="col">字段</th><th scope="col">原文片段</th><th scope="col">位置</th></tr></thead>
      <tbody>
        <tr v-for="item in rows" :key="item.key">
          <th scope="row">{{ item.label }}</th>
          <td class="preserve-lines">{{ item.quote }}</td>
          <td>{{ item.location || '—' }}</td>
        </tr>
      </tbody>
    </table>
  </div>
  <p v-else class="secondary">未识别到可核对的字段证据。</p>
  <details v-if="snapshot.parsedJson != null"><summary>查看结构化结果</summary><pre class="source-text">{{ JSON.stringify(snapshot.parsedJson, null, 2) }}</pre></details>
  <details v-if="snapshot.fieldConfidence != null"><summary>查看字段置信度</summary><pre class="source-text">{{ JSON.stringify(snapshot.fieldConfidence, null, 2) }}</pre></details>
</template>

<style scoped>
.job-evidence-findings { margin-block: 8px; }
summary { cursor: pointer; color: var(--accent); margin-block-start: 8px; }
</style>
