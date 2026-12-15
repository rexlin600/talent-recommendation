<script setup lang="ts">
import { computed } from 'vue'

const props = defineProps<{ unmatched?: boolean; title?: string }>()
const status = computed(() => (props.unmatched ? '未匹配' : undefined))
const tooltip = computed(() => [status.value, props.title].filter(Boolean).join(' · ') || undefined)
</script>

<template>
  <span :data-resume-unmatched="unmatched ? '' : undefined" :aria-description="status" :title="tooltip"
    ><slot
  /></span>
</template>

<style scoped>
[data-resume-unmatched] {
  color: var(--candidate-orange);
}
</style>
