<script setup lang="ts">
import { computed, ref, watch } from 'vue'
import { jobQualityStatuses, type JobSource } from '../../api/jobs'
import type { components } from '../../api/schema'
import { jobLocatorLabel } from './jobProfileFields'

const props = defineProps<{
  snapshot: NonNullable<JobSource['attempts'][number]['snapshot']>
  evidence?: components['schemas']['ParseEvidence']
  loading: boolean
  error: string
}>()

const view = ref<'fields' | 'parsedJson' | 'fieldConfidence'>('fields')
watch(
  () => props.snapshot.id,
  () => {
    view.value = 'fields'
  },
)

function object(value: unknown): Record<string, unknown> {
  return value && typeof value === 'object' && !Array.isArray(value) ? (value as Record<string, unknown>) : {}
}

function text(value: unknown) {
  return typeof value === 'string' ? value.trim() : ''
}

function locationLabel(value: string | null | undefined) {
  if (!value) return ''
  try { return jobLocatorLabel(JSON.parse(value)) } catch { return value }
}

const rows = computed(() => {
  const labels = object(object(props.snapshot.parsedJson).evidence)
  return (props.evidence?.evidence ?? []).map((item, index) => {
    const group = labels[item.field]
    const label = Array.isArray(group) ? text(object(group[0]).label) : ''
    return {
      key: `${item.field}:${index}`,
      label: label || item.field,
      quote: item.quote,
      location: locationLabel(item.location),
    }
  })
})
const findings = computed(() => {
  const values = props.snapshot.qualityFindings
  if (!Array.isArray(values)) return []
  return [...new Set(values.map(value => text(value) || text(object(value).message)).filter(Boolean))]
})
</script>

<template>
  <p v-if="snapshot.qualityStatus" class="secondary">
    质量 · {{ jobQualityStatuses[snapshot.qualityStatus] }}
  </p>
  <ul v-if="findings.length" class="detail-list job-evidence-findings" aria-label="解析发现">
    <li v-for="finding in findings" :key="finding">{{ finding }}</li>
  </ul>
  <div class="source-views" role="group" aria-label="字段展示方式">
    <button type="button" :aria-pressed="view === 'fields'" @click="view = 'fields'">原文映射</button>
    <button
      v-if="snapshot.parsedJson != null"
      type="button"
      :aria-pressed="view === 'parsedJson'"
      @click="view = 'parsedJson'"
    >
      结构化结果
    </button>
    <button
      v-if="snapshot.fieldConfidence != null"
      type="button"
      :aria-pressed="view === 'fieldConfidence'"
      @click="view = 'fieldConfidence'"
    >
      字段置信度
    </button>
  </div>
  <pre v-if="view !== 'fields'" class="source-text">{{ JSON.stringify(snapshot[view], null, 2) }}</pre>
  <p v-else-if="loading" class="secondary" role="status">正在读取字段证据…</p>
  <p v-else-if="error" class="secondary" role="alert">{{ error }}</p>
  <div v-else-if="rows.length" class="detail-table-wrap">
    <table class="detail-table" aria-label="字段原文映射">
      <thead>
        <tr>
          <th scope="col">字段</th>
          <th scope="col">原文片段</th>
          <th scope="col">位置</th>
        </tr>
      </thead>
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
</template>

<style scoped>
.job-evidence-findings {
  margin-block: 8px;
}
.detail-table th[scope='row'] {
  color: var(--detail-title-color, var(--ink));
}
.source-views {
  display: flex;
  flex-wrap: wrap;
  gap: 4px;
  margin-block: 12px 8px;
}
.source-views button {
  border: 0;
  background: none;
  border-radius: 5px;
  padding: 6px 10px;
  color: var(--quiet);
}
.source-views button[aria-pressed='true'] {
  background: var(--accent-soft);
  color: var(--accent);
  font-weight: var(--font-weight-semibold);
}
</style>
