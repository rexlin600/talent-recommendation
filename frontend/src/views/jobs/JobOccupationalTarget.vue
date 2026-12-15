<script setup lang="ts">
import { computed } from 'vue'
import type { JobPortrait } from '../../api/jobs'
import { occupationDimensions } from '../../domain/jobRequirementTiers'

const props = defineProps<{ target: NonNullable<JobPortrait['occupationalTarget']> }>()
const groups = computed(() =>
  occupationDimensions.flatMap(([key, label]) => {
    const labels = [...new Set(props.target[key]?.map(item => item.label).filter(Boolean))]
    return labels.length ? [{ key, label, labels }] : []
  }),
)
</script>

<template>
  <dl v-if="groups.length" class="occupation-target" aria-label="相似职业经历">
    <div v-for="group in groups" :key="group.key" :data-target="group.key">
      <dt>{{ group.label }}</dt>
      <dd>{{ group.labels.join('、') }}</dd>
    </div>
  </dl>
</template>

<style scoped>
.occupation-target {
  display: grid;
  gap: 6px;
  min-width: 0;
  margin: 0;
  color: var(--ink);
  overflow-wrap: anywhere;
}
.occupation-target > div {
  display: grid;
  grid-template-columns: var(--job-label-width, 6em) minmax(0, 1fr);
  align-items: baseline;
  gap: 10px;
}
.occupation-target dt {
  color: var(--quiet);
  font-size: var(--font-size-meta);
}
.occupation-target dd {
  margin: 0;
  font-size: var(--font-size-body);
  font-weight: var(--font-weight-semibold);
}
.occupation-target [data-target='positions'] dd {
  color: var(--candidate-blue);
}
.occupation-target [data-target='industries'] dd {
  color: var(--candidate-teal);
}
</style>
