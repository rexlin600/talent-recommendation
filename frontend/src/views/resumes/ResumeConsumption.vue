<script setup lang="ts">
import { computed } from 'vue'
import type { ResumeItem } from '../../api/resumes'

const props = defineProps<{ row: ResumeItem }>()

function phaseDuration(phase: ResumeItem['parseConsumption']) {
  if (!phase?.finishedAt) return null
  const elapsed = Date.parse(phase.finishedAt) - Date.parse(phase.startedAt)
  return Number.isFinite(elapsed) && elapsed >= 0 ? elapsed : null
}

function formatDuration(milliseconds?: number | null) {
  if (milliseconds == null) return '—'
  const seconds = milliseconds / 1000
  return `${seconds < 1 ? seconds : Math.round(seconds)}秒`
}

function formatTokens(tokens?: number | null) {
  if (tokens == null) return '—'
  if (tokens < 1000) return String(tokens)
  return `${Math.round(tokens / 100) / 10}K`
}

const metrics = computed(() => {
  const { parseConsumption, mappingConsumption } = props.row
  return [
    {
      label: '耗时',
      parsing: formatDuration(phaseDuration(parseConsumption)),
      mapping: formatDuration(phaseDuration(mappingConsumption)),
    },
    {
      label: 'Tok',
      parsing: formatTokens(parseConsumption?.totalTokens),
      mapping: formatTokens(mappingConsumption?.totalTokens),
    },
  ]
})
</script>

<template>
  <div class="resume-consumption">
    <div v-for="metric in metrics" :key="metric.label" class="consumption-line">
      <span>{{ metric.label }}</span>
      <span class="consumption-pill parsing-pill"
        >解析 <b>{{ metric.parsing }}</b></span
      >
      <span class="consumption-pill mapping-pill"
        >映射 <b>{{ metric.mapping }}</b></span
      >
    </div>
  </div>
</template>

<style scoped>
.resume-consumption {
  display: grid;
  gap: 4px;
  color: var(--quiet);
  font-size: var(--font-size-meta);
  font-variant-numeric: tabular-nums;
  line-height: var(--line-height-compact);
}
.consumption-line {
  display: grid;
  grid-template-columns: 2.4em max-content max-content;
  align-items: center;
  gap: 4px;
}
.consumption-pill {
  display: inline-flex;
  gap: 4px;
  padding: 2px 6px;
  border-radius: 999px;
  white-space: nowrap;
}
.consumption-pill b {
  font-weight: var(--font-weight-semibold);
}
.parsing-pill {
  color: var(--candidate-teal);
  background: var(--accent-soft);
}
.mapping-pill {
  color: var(--candidate-blue);
  background: color-mix(in srgb, var(--candidate-blue) 10%, var(--paper));
}
</style>
