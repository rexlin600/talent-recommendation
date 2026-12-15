<script setup lang="ts">
import type { ResumeReadField } from './resumePresentation'
import ResumeMatchValue from './ResumeMatchValue.vue'

defineProps<{ field?: ResumeReadField; fallback?: string; compact?: boolean }>()
</script>

<template>
  <ResumeMatchValue
    v-if="field"
    class="resume-field-value"
    :class="{ 'compact-field-value': compact, 'wrap-field-value': field.wrap }"
    :data-resume-field="field.path"
    :unmatched="field.unmatched"
    :title="field.original ? `简历原词 ${field.original}` : compact ? field.value : undefined"
  >
    {{ field.value }}
  </ResumeMatchValue>
  <template v-else>{{ fallback }}</template>
</template>

<style scoped>
.compact-field-value {
  display: block;
  min-width: 0;
  overflow: hidden;
  text-overflow: ellipsis;
  white-space: nowrap;
}
.compact-field-value.wrap-field-value {
  overflow: visible;
  text-overflow: clip;
  white-space: normal;
  overflow-wrap: anywhere;
}
</style>
