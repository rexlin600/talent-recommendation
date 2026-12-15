<script setup lang="ts">
import { ArrowLeft, ArrowRight } from '@element-plus/icons-vue'

defineProps<{ pages: number; busy?: boolean; unit?: string; total: number; label?: string }>()
const page = defineModel<number>('page', { required: true })
const size = defineModel<number>('size', { required: true })
const sizes = [5, 10, 20, 50] as const

function resize(event: Event) {
  const value = Number((event.target as HTMLSelectElement).value)
  if (value === size.value) return
  page.value = 1
  size.value = value
}
</script>

<template>
  <footer class="kb-pager directory-pager" :aria-label="label || '知识库分页'">
    <span>共 {{ total.toLocaleString('zh-CN') }} {{ unit || '条' }}</span>
    <label class="page-limit">
      <span>每页</span>
      <select :value="size" aria-label="每页条数" :disabled="busy" @change="resize">
        <option v-for="value in sizes" :key="value" :value="value">{{ value }} 条</option>
      </select>
    </label>
    <button :disabled="busy || page <= 1" aria-label="上一页" @click="page--"><ArrowLeft />上一页</button>
    <output aria-live="polite">第 {{ page }} / {{ pages }} 页</output>
    <button :disabled="busy || page >= pages" aria-label="下一页" @click="page++">
      下一页<ArrowRight />
    </button>
  </footer>
</template>
<style scoped>
.directory-pager {
  flex: none;
  flex-wrap: wrap;
  border-top: 1px solid var(--soft-rule);
}
.directory-pager button {
  display: flex;
  gap: 3px;
  width: auto;
  padding-inline: 8px;
}
.page-limit {
  display: inline-flex;
  align-items: center;
  gap: 6px;
  white-space: nowrap;
}
.page-limit select {
  min-height: 29px;
  border: 1px solid var(--rule);
  border-radius: 5px;
  background: var(--paper);
  color: var(--ink);
  padding-inline: 6px;
  font: inherit;
}
</style>
