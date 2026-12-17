<script setup lang="ts">
import { computed, ref, watch } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { queryGovernanceOverview, type GovernanceOverview } from '../../api/governance'
import { catalogs, type Reference } from '../../api/knowledge'
import type { CatalogName } from '../../api/mappings'
import BusinessSources from './BusinessSources.vue'
import KnowledgeDetail from './KnowledgeDetail.vue'
import KnowledgeDecisionWorkbench from './KnowledgeDecisionWorkbench.vue'
import { catalogIcons } from './catalogIcons'
import './knowledge.css'

const route = useRoute()
const router = useRouter()
const catalogKeys = Object.keys(catalogs) as CatalogName[]
const currentCatalog = computed(() => {
  const value = route.query.catalog
  return typeof value === 'string' && Object.hasOwn(catalogs, value) ? (value as CatalogName) : 'position'
})
const choices = catalogKeys.map(key => ({ key, title: catalogs[key] }))
const catalogQuery = computed(() => ({ catalog: currentCatalog.value }))
function changeCatalog(key: CatalogName) {
  void router.push({
    name: 'knowledge',
    query: {
      ...route.query,
      tab: undefined,
      code: undefined,
      occurrenceId: undefined,
      candidateReference: undefined,
      catalog: key,
      catalogs: undefined,
    },
  })
}
function findInCatalog(q: string) {
  void router.push({ name: 'knowledge-management', query: { catalog: currentCatalog.value, q } })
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
  {
    key: 'resolved',
    title: '已归一',
    count: overview.value ? (overview.value.status.mapped?.occurrences ?? 0) : undefined,
  },
  {
    key: 'ignored',
    title: '已忽略',
    count: overview.value ? (overview.value.status.ignored?.occurrences ?? 0) : undefined,
  },
])
const sourceCountKey = computed(() => {
  if (view.value === 'decisions') return 'manual'
  if (view.value === 'resolved') return 'mapped'
  return view.value
})
const sourceCounts = computed(
  () => new Map(overview.value?.catalogs?.map(row => [row.catalog, row.sourceCounts])),
)
function catalogCount(key: CatalogName | undefined) {
  if (!overview.value || overviewError.value) return undefined
  const state = sourceCountKey.value
  if (key) return sourceCounts.value.get(key)?.[state]
  if (state === 'judge') return overview.value.judgeMappedOccurrences
  if (state === 'direct') return overview.value.directMappedOccurrences
  return overview.value.status[state]?.occurrences ?? 0
}
function countDescription(key: CatalogName | undefined) {
  const count = catalogCount(key)
  return count === undefined ? '来源数暂不可用' : `${count.toLocaleString('zh-CN')} 处来源`
}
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
      <h1><component :is="catalogIcons.all" />知识库运营</h1>
      <RouterLink class="kb-link" :to="{ name: 'knowledge-management' }">知识库管理</RouterLink>
    </header>
    <nav class="governance-stats" aria-label="按处理状态查看来源">
      <RouterLink
        v-for="stat in stats"
        :key="stat.key"
        :to="{
          name: 'knowledge',
          query: { view: stat.key === 'decisions' ? undefined : stat.key, ...catalogQuery },
        }"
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
        <div class="catalog-option catalog-all">
          <component :is="catalogIcons.all" aria-hidden="true" />
          <span class="catalog-label">全部知识库</span>
          <span class="catalog-count">{{ catalogCount(undefined)?.toLocaleString('zh-CN') ?? '—' }}</span>
        </div>
        <button
          v-for="choice in choices"
          :key="choice.key"
          type="button"
          class="catalog-option"
          :class="{ selected: currentCatalog === choice.key }"
          :aria-label="choice.title"
          :aria-pressed="currentCatalog === choice.key"
          :aria-description="countDescription(choice.key)"
          @click="changeCatalog(choice.key)"
        >
          <component :is="catalogIcons[choice.key]" aria-hidden="true" />
          <span class="catalog-label">{{ choice.title }}</span>
          <span class="catalog-count">{{ catalogCount(choice.key)?.toLocaleString('zh-CN') ?? '—' }}</span>
        </button>
      </nav>
      <div id="governance-content" class="governance-content">
        <KnowledgeDecisionWorkbench
          v-if="view === 'decisions'"
          :key="route.fullPath"
          @open="entry = $event"
          @changed="statsTick++"
          @catalog-term="findInCatalog"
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
  grid-template-columns: clamp(148px, 13vw, 204px) minmax(0, 1fr);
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
.governance-catalogs .catalog-option {
  display: flex;
  align-items: center;
  gap: 8px;
  min-height: 40px;
  padding: 0 10px;
  border: 0;
  border-radius: 5px;
  background: transparent;
  color: var(--quiet);
  font: inherit;
  font-size: var(--font-size-body);
  text-align: left;
  cursor: pointer;
}
.governance-catalogs .catalog-all {
  cursor: default;
  margin-bottom: 6px;
  border-bottom: 1px solid var(--soft-rule);
}
.governance-catalogs .catalog-option svg {
  width: 16px;
  height: 16px;
  flex: none;
}
.catalog-label {
  min-width: 0;
  overflow: hidden;
  text-overflow: ellipsis;
  white-space: nowrap;
}
.catalog-count {
  flex: none;
  margin-left: auto;
  color: var(--quiet);
  font-size: var(--font-size-meta);
  font-variant-numeric: tabular-nums;
}
.governance-catalogs .catalog-option.selected .catalog-count {
  color: inherit;
}
.governance-catalogs button.catalog-option:hover {
  background: var(--desk);
}
.governance-catalogs .catalog-option.selected {
  background: var(--accent-soft);
  color: var(--accent);
}
.governance-catalogs .catalog-option.selected {
  font-weight: var(--font-weight-bold);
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
