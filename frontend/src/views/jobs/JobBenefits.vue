<script setup lang="ts">
defineProps<{ items: string[] }>()
</script>

<template>
  <ul class="job-benefit-list" aria-label="薪酬福利项">
    <li v-for="(item, index) in items" :key="index">{{ item }}</li>
  </ul>
</template>

<style scoped>
.job-benefit-list {
  display: flex;
  flex-wrap: wrap;
  gap: 4px;
  margin: 0;
  padding: 0;
  list-style: none;
}
.job-benefit-list li {
  min-inline-size: 0;
  max-inline-size: 100%;
  padding: 2px 7px;
  border-radius: 999px;
  background: var(--accent-soft);
  color: var(--accent);
  font-size: var(--font-size-caption);
  line-height: var(--line-height-compact);
  overflow-wrap: anywhere;
}
</style>
