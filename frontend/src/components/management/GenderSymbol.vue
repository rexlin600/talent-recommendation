<script setup lang="ts">
import { computed } from 'vue'

const props = defineProps<{ value?: string | null; emptyLabel?: string }>()
const gender = computed(() => {
  const value = props.value?.trim()
  if (value === '男' || value === '男性') return { key: 'male', label: '男', symbol: '♂' }
  if (value === '女' || value === '女性') return { key: 'female', label: '女', symbol: '♀' }
  return null
})
</script>

<template>
  <span
    v-if="gender"
    class="gender-symbol"
    :data-gender="gender.key"
    role="img"
    :aria-label="gender.label"
    :title="gender.label"
    >{{ gender.symbol }}</span
  >
  <span v-else data-gender="unspecified">{{ value || emptyLabel || '未声明' }}</span>
</template>

<style scoped>
.gender-symbol {
  font-size: var(--font-size-emphasis);
  font-weight: var(--font-weight-bold);
  line-height: var(--line-height-symbol);
}
.gender-symbol[data-gender='male'] {
  color: var(--candidate-blue);
}
.gender-symbol[data-gender='female'] {
  color: var(--candidate-red);
}
</style>
