<script setup lang="ts">
import { computed, ref, watch } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { Collection } from '@element-plus/icons-vue'
import { queryGovernanceOverview, type GovernanceOverview } from '../../api/governance'
import { catalogs, type Reference } from '../../api/knowledge'
import type { CatalogName } from '../../api/mappings'
import BusinessSources from './BusinessSources.vue'
import KnowledgeDetail from './KnowledgeDetail.vue'
import KnowledgeDecisionWorkbench from './KnowledgeDecisionWorkbench.vue'
import './knowledge.css'

const route = useRoute()
const router = useRouter()
const catalog = computed(() => {
  const value = route.query.catalog
  return typeof value === 'string' && Object.hasOwn(catalogs, value) ? (value as CatalogName) : undefined
})
const choices = [
  { key: undefined, title: '全部知识库' },
  ...Object.entries(catalogs).map(([key, title]) => ({ key, title })),
]
function catalogLocation(key?: string) {
  return {
    name: 'knowledge',
    query: { view: view.value === 'decisions' ? undefined : view.value, catalog: key },
  }
}
function findInAllCatalogs(q: string) {
  void router.push({ name: 'knowledge', query: { q } })
}

const view = computed(() => {
  const value = route.query.view
  if (value === 'judge' || (value === 'sources' && route.query.status === 'mapped')) return 'judge'
  if (value === 'direct') return 'direct'
  if (value === 'resolved' || value === 'ignored') return value
  return value === 'pending' || value === 'sources' ? 'pending' : 'decisions'
})
const entry = ref<Reference>()
const overview = ref<GovernanceOverview>()
const statsTick = ref(0)
const overviewError = ref(false)
const stats = computed(() => [
  {
    key: 'decisions',
    title: '待人工决策',
    count: overview.value ? (overview.value.status.manual?.occurrences ?? 0) : undefined,
  },
  {
    key: 'pending',
    title: '待自动处理',
    count: overview.value ? (overview.value.status.pending?.occurrences ?? 0) : undefined,
  },
  { key: 'resolved', title: '已归一', count: overview.value ? (overview.value.status.mapped?.occurrences ?? 0) : undefined },
  { key: 'ignored', title: '已忽略', count: overview.value ? (overview.value.status.ignored?.occurrences ?? 0) : undefined },
])
watch(
  statsTick,
  async (_, __, cleanup) => {
    const controller = new AbortController()
    cleanup(() => controller.abort())
    overviewError.value = false
    try {
      const result = await queryGovernanceOverview(controller.signal)
      if (!controller.signal.aborted) overview.value = result
    } catch {
      if (!controller.signal.aborted) overviewError.value = true
    }
  },
  { immediate: true },
)
watch(
  () => route.fullPath,
  () => {
    entry.value = undefined
  },
)
</script>

<template>
  <section class="knowledge-home governance-page">
    <header class="kb-title operations-title">
      <h1><Collection />知识库运营</h1>
      <RouterLink class="kb-link" :to="{ name: 'knowledge-management' }">知识库管理</RouterLink>
    </header>
    <nav class="governance-stats" aria-label="按处理状态查看来源">
      <RouterLink
        v-for="stat in stats"
        :key="stat.key"
        :to="{ name: 'knowledge', query: { view: stat.key === 'decisions' ? undefined : stat.key, catalog } }"
        :aria-current="
          view === stat.key || (stat.key === 'resolved' && ['judge', 'direct'].includes(view))
            ? 'page'
            : undefined
        "
        :aria-label="stat.title"
      >
        <span>{{ stat.title }}</span>
        <strong>{{ stat.count?.toLocaleString('zh-CN') ?? '—' }}</strong>
        <small>处</small>
      </RouterLink>
    </nav>
    <p v-if="overviewError" class="kb-error" role="status">
      暂时无法更新来源统计。<button class="kb-link" @click="statsTick++">重试</button>
    </p>
    <div class="governance-workspace">
      <nav class="governance-catalogs" aria-label="选择知识库">
        <span class="catalog-title">知识库</span>
        <RouterLink
          v-for="choice in choices"
          :key="choice.key || 'all'"
          :to="catalogLocation(choice.key)"
          :aria-current="catalog === choice.key ? 'page' : undefined"
          >{{ choice.title }}</RouterLink
        >
      </nav>
      <div id="governance-content" class="governance-content">
        <KnowledgeDecisionWorkbench
          v-if="view === 'decisions'"
          :key="route.fullPath"
          @open="entry = $event"
          @changed="statsTick++"
          @all-catalog-term="findInAllCatalogs"
        />
        <BusinessSources v-else :key="route.fullPath" :queue="view" @open="entry = $event" />
      </div>
    </div>
    <KnowledgeDetail v-if="entry" :term="entry" show-sources read-only @close="entry = undefined" />
  </section>
</template>

<style scoped>
.governance-page {
  display: flex;
  flex-direction: column;
  height: calc(100dvh - 38px);
  min-height: 420px;
}
.governance-page > :is(header, .governance-stats, .kb-error) {
  flex: none;
}
.operations-title {
  justify-content: space-between;
}
.governance-stats {
  display: grid;
  grid-template-columns: repeat(4, minmax(0, 1fr));
  gap: 12px;
  margin-bottom: 16px;
}
.governance-stats > a {
  display: grid;
  grid-template-columns: max-content minmax(0, 1fr);
  align-content: center;
  align-items: baseline;
  gap: 4px 7px;
  min-height: 84px;
  padding: 12px 16px;
  border: 1px solid var(--rule);
  border-radius: 8px;
  background: var(--paper);
  color: var(--ink);
  text-decoration: none;
}
.governance-stats > a > span {
  grid-column: 1 / -1;
  min-width: 0;
  color: var(--quiet);
  font-weight: var(--font-weight-semibold);
}
.governance-stats > a:hover {
  border-color: var(--accent);
}
.governance-stats > a[aria-current='page'] {
  border-color: var(--accent);
  box-shadow: inset 3px 0 var(--accent);
  background: var(--accent-soft);
}
.governance-stats > a[aria-current='page'] > span {
  color: var(--accent);
}
.governance-stats strong {
  font-size: var(--font-size-metric);
  font-variant-numeric: tabular-nums;
  line-height: var(--line-height-compact);
}
.governance-stats small {
  color: var(--quiet);
}
.governance-workspace {
  display: grid;
  grid-template-columns: minmax(148px, 1fr) minmax(0, 4fr);
  align-items: stretch;
  gap: 14px;
  flex: 1;
  min-height: 0;
}
.governance-catalogs {
  display: flex;
  flex-direction: column;
  min-height: 0;
  overflow-y: auto;
  gap: 3px;
  border: 1px solid var(--rule);
  border-radius: 8px;
  background: var(--paper);
  padding: 8px;
}
.governance-catalogs > * {
  flex: none;
}
.catalog-title {
  color: var(--quiet);
  padding: 6px 10px;
}
.governance-catalogs a {
  padding: 8px 10px;
  border-radius: 5px;
  color: var(--ink);
  text-decoration: none;
}
.governance-catalogs a:hover,
.governance-catalogs a[aria-current='page'] {
  background: var(--accent-soft);
  color: var(--accent);
}
.governance-catalogs a[aria-current='page'] {
  font-weight: var(--font-weight-semibold);
}
.governance-content {
  display: flex;
  flex-direction: column;
  min-width: 0;
  min-height: 0;
  overflow: hidden;
  background: var(--paper);
  border: 1px solid var(--rule);
  border-radius: 8px;
}
.governance-content :deep(.ops-content-panel) {
  border: 0;
  border-radius: 0;
}
@media (max-width: 720px) {
  .governance-page {
    height: auto;
    min-height: calc(100dvh - 32px);
  }
  .governance-content {
    min-height: 52dvh;
  }
  .governance-stats {
    grid-template-columns: repeat(2, minmax(0, 1fr));
    gap: 8px;
  }
  .governance-workspace {
    grid-template-columns: minmax(0, 1fr);
    gap: 8px;
  }
  .governance-catalogs {
    flex-direction: row;
    overflow: auto hidden;
    align-items: center;
  }
  .governance-catalogs > * {
    flex-shrink: 0;
  }
}
</style>
