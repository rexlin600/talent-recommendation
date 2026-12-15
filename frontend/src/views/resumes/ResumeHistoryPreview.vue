<script setup lang="ts">
import { computed } from 'vue'

type Entry = { period: string; periodTitle: string; organization: string; description: string }
const props = defineProps<{ entries: Entry[]; total?: number }>()
const preview = computed(() =>
  props.entries.slice(0, 2).map(entry => {
    const organization = entry.organization.trim()
    const description = entry.description.trim()
    const detail = organization && description ? `（${description}）` : description
    return { ...entry, organization, detail, content: organization + detail }
  }),
)
const remaining = computed(() => Math.max(0, (props.total ?? props.entries.length) - preview.value.length))
</script>

<template>
  <div v-if="preview.length" class="resume-history-summary" data-history="work">
    <ul>
      <li v-for="(entry, index) in preview" :key="index" class="tracks">
        <span data-history-field="period" :title="entry.periodTitle || undefined">{{
          entry.period || '—'
        }}</span>
        <span data-history-field="content" :title="entry.content || undefined"
          ><span v-if="entry.organization" data-history-field="organization">{{ entry.organization }}</span
          ><span v-if="entry.detail" data-history-field="description">{{ entry.detail }}</span
          ><template v-if="!entry.content">—</template></span
        >
      </li>
    </ul>
    <small v-if="remaining" class="history-more">另 {{ remaining }} 段</small>
  </div>
  <span v-else-if="total" class="secondary">工作记录见详情</span>
  <span v-else class="secondary resume-history-empty">暂无工作经历</span>
</template>

<style scoped>
.tracks {
  display: grid;
  grid-template-columns: 8.5em minmax(0, 1fr);
  gap: 10px;
  align-items: baseline;
}
ul {
  list-style: none;
  margin: 0;
  padding: 0;
}
li + li {
  margin-top: 3px;
  border-top: 1px solid var(--soft-rule);
  padding-top: 3px;
}
li > span {
  min-width: 0;
  line-height: var(--line-height-compact);
}
[data-history-field='period'] {
  color: var(--quiet);
  font-variant-numeric: tabular-nums;
  white-space: nowrap;
}
[data-history-field='content'] {
  overflow-wrap: anywhere;
  line-break: strict;
}
[data-history-field='organization'] {
  color: var(--candidate-teal);
}
.history-more {
  display: block;
  margin-top: 2px;
  color: var(--quiet);
  font-size: inherit;
}

@media (max-width: 880px) {
  .tracks {
    grid-template-columns: minmax(0, min(40%, 8.5em)) minmax(0, 1fr);
    gap: 6px;
  }
  [data-history-field='period'] {
    white-space: normal;
  }
}
</style>
