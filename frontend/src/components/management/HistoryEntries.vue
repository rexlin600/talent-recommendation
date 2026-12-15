<script setup lang="ts">
import { computed } from 'vue'
import { historyEntries } from '../../domain/profile-details'

type HistoryItem = Pick<
  ReturnType<typeof historyEntries>[number],
  'period' | 'primary' | 'secondary' | 'details'
>

const props = defineProps<{
  value?: string
  items?: HistoryItem[]
  total?: number
  primary?: string
  secondary?: string
  extra?: string
  empty: string
  compact?: boolean
  education?: boolean
}>()

const entries = computed(() => props.items ?? historyEntries(props.value ?? '', props))
const preview = computed(() => (props.compact ? entries.value.slice(0, 2) : entries.value))
const remaining = computed(() => Math.max(0, (props.total ?? entries.value.length) - preview.value.length))
</script>

<template>
  <div v-if="education && !compact && entries.length" class="education-wrap">
    <table class="education-table" aria-label="教育经历明细">
      <thead>
        <tr>
          <th scope="col">时间</th>
          <th scope="col">学校</th>
          <th scope="col">学历</th>
          <th scope="col">专业</th>
        </tr>
      </thead>
      <tbody>
        <tr v-for="(entry, index) in entries" :key="index">
          <td>{{ entry.period || '—' }}</td>
          <td>
            <strong>{{ entry.primary || '—' }}</strong>
          </td>
          <td>{{ entry.secondary || '—' }}</td>
          <td>{{ entry.details.join(' / ') || '—' }}</td>
        </tr>
      </tbody>
    </table>
  </div>
  <ul v-else-if="entries.length" class="history-entries" :class="{ 'history-compact': compact }">
    <li v-for="(entry, index) in preview" :key="index">
      <time v-if="entry.period" :data-current="!education && /至今|目前/.test(entry.period)">{{
        entry.period
      }}</time>
      <strong v-if="entry.primary">{{ entry.primary }}</strong>
      <p v-if="entry.secondary">{{ entry.secondary }}</p>
      <p v-for="(detail, detailIndex) in compact && !education ? [] : entry.details" :key="detailIndex">
        {{ detail }}
      </p>
    </li>
    <li v-if="remaining" class="history-more">另 {{ remaining }} 段</li>
  </ul>
  <span v-else class="secondary">{{ empty }}</span>
</template>
