<script setup lang="ts">
defineProps<{ resumeId: string; review?: { matched: number; total: number } }>()
</script>

<template>
  <div class="resume-mapping-summary">
    <span v-if="review">已匹配 {{ review.matched }}/{{ review.total }}</span>
    <RouterLink :to="{ name: 'knowledge-mappings', query: { resumeId, status: 'pending' } }" class="text-button">
      查看词条审核
    </RouterLink>
  </div>
</template>

<style scoped>
.resume-mapping-summary {
  display: flex;
  flex: none;
  align-items: baseline;
  gap: 8px;
  font-size: var(--font-size-meta);
  color: var(--quiet);
}
</style>
