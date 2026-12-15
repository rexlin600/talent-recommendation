<script setup lang="ts">
import { computed, nextTick, onBeforeUnmount, ref, watch } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { ArrowLeft, ArrowRight, Collection, Document, Search } from '@element-plus/icons-vue'
import {
  catalogLabels,
  mappingActionLabels,
  mappingApi,
  mappingStatuses,
  mappingSubjectLabels,
  type CatalogName,
  type MappingGroup,
  type MappingGroups,
  type MappingOccurrence,
  type MappingQuery,
  type MappingReceipt,
} from '../../api/mappings'
import { apiErrorMessage, type Page } from '../../api/client'
import { evidenceFieldLabel } from '../resumes/resumeProfileFields'
import KnowledgeHome from './KnowledgeHome.vue'
import SkillCandidates from './SkillCandidates.vue'
import MappingDecisionPanel from './MappingDecisionPanel.vue'
import MappingEvidence from './MappingEvidence.vue'

const route = useRoute()
const router = useRouter()
const queryText = (key: string) => (typeof route.query[key] === 'string' ? (route.query[key] as string) : '')
const governanceView = computed(
  () =>
    !Object.keys(route.query).length ||
    ['directory', 'sources', 'governance', 'decisions'].includes(queryText('view')),
)
const view = computed(() => (queryText('view') === 'resume' ? 'resume' : 'term'))
const status = computed(() => {
  const selected = queryText('status')
  return selected === 'all' || Object.hasOwn(mappingStatuses, selected)
    ? (selected as MappingQuery['status'])
    : queryText('resumeId') || queryText('jobId')
      ? 'pending'
      : 'manual'
})
const catalog = computed(() =>
  Object.hasOwn(catalogLabels, queryText('catalog')) ? (queryText('catalog') as CatalogName) : undefined,
)
const subjectType = computed(() =>
  Object.hasOwn(mappingSubjectLabels, queryText('subjectType'))
    ? (queryText('subjectType') as keyof typeof mappingSubjectLabels)
    : undefined,
)
const pageNo = computed(() => {
  const value = Number(queryText('page'))
  return Number.isSafeInteger(value) && value > 0 ? value : 1
})
const restoredSearch =
  typeof window.history.state?.mappingSearch === 'string'
    ? (window.history.state.mappingSearch as string)
    : ''
const searchInput = ref(restoredSearch)
const keyword = ref(restoredSearch)
const reload = ref(0)
const groups = ref<MappingGroups>()
const occurrences = ref<Page<MappingOccurrence>>()
const groupError = ref('')
const fieldError = ref('')
const fieldPage = ref(1)
const groupBusy = ref(false)
const fieldBusy = ref(false)
const selected = ref<MappingOccurrence[]>([])
const decisionItems = ref<MappingOccurrence[]>()
const receipt = ref<MappingReceipt>()
const receiptElement = ref<HTMLElement>()
const groupSize = 20
const fieldSize = 10
const statusTitle = computed(() =>
  status.value === 'all' ? '全部审核项' : mappingStatuses[status.value || 'pending'],
)
const scopedResume = computed(() => queryText('resumeId') || undefined)
const scopedJob = computed(() => queryText('jobId') || undefined)
const scopedPath = computed(() => queryText('path') || undefined)
const fromTalent = computed(() => (queryText('origin') === 'portrait' ? queryText('fromTalent') : ''))
const scope = computed(() => scopedPath.value || scopedResume.value || scopedJob.value)
const groupQuery = computed<MappingQuery>(() => ({
  view: view.value,
  catalog: catalog.value,
  status: status.value,
  q: keyword.value || undefined,
  resumeId: scopedResume.value,
  jobId: scopedJob.value,
  subjectType: subjectType.value,
  path: scopedPath.value,
  pageNo: pageNo.value,
  pageSize: groupSize,
}))
const groupId = (g: MappingGroup) =>
  g.jobId ? 'j-' + g.jobId : g.resumeId ? 'r-' + g.resumeId : g.catalog + '/' + g.termKey
function groupSource(g: MappingGroup) {
  if (g.jobId) return '岗位 #' + g.jobId
  if (g.resumeId) return '简历 #' + g.resumeId
  return [
    g.catalog && catalogLabels[g.catalog],
    g.resumeCount && `${g.resumeCount} 份简历`,
    g.jobCount && `${g.jobCount} 个岗位`,
  ]
    .filter(Boolean)
    .join(' · ')
}
const activeGroup = computed(
  () => groups.value?.list.find(g => groupId(g) === queryText('pick')) || groups.value?.list[0],
)
const selectionCatalog = computed(() => selected.value[0]?.catalog)
const selectedIds = computed(() => new Set(selected.value.map(o => o.id)))
const pageSelection = computed(() => {
  const rows = (occurrences.value?.list || []).filter(item => item.editable)
  const catalogs = new Set(rows.map(item => item.catalog))
  const target = selectionCatalog.value || (catalogs.size === 1 ? rows[0]?.catalog : undefined)
  return rows.filter(item => item.catalog === target)
})
const checkedPage = computed(
  () => pageSelection.value.length > 0 && pageSelection.value.every(item => selectedIds.value.has(item.id)),
)
let groupRequest: AbortController | undefined
let fieldRequest: AbortController | undefined

function changeQuery(changes: Record<string, string | undefined>) {
  const query = { ...route.query, ...changes }
  return router.replace({ name: 'knowledge', query })
}
function filterBy(key: string, value: string) {
  selected.value = []
  receipt.value = undefined
  const clearScope =
    key === 'subjectType'
      ? { jobId: undefined, resumeId: undefined, path: undefined, origin: undefined, fromTalent: undefined }
      : {}
  void changeQuery({ ...clearScope, [key]: value || undefined, page: undefined, pick: undefined })
}
function applySearch() {
  keyword.value = searchInput.value.trim()
  window.history.replaceState({ ...window.history.state, mappingSearch: keyword.value }, '')
  void changeQuery({ page: undefined, pick: undefined })
  selected.value = []
}
function resetFilters() {
  selected.value = []
  searchInput.value = ''
  keyword.value = ''
  window.history.replaceState({ ...window.history.state, mappingSearch: '' }, '')
  receipt.value = undefined
  void router.replace({ name: 'knowledge', query: { view: view.value } })
}
watch(
  () => route.query.view,
  () => {
    const term = window.history.state?.mappingSearch
    searchInput.value = keyword.value = typeof term === 'string' ? term : ''
    selected.value = []
    decisionItems.value = undefined
    receipt.value = undefined
  },
)
watch(
  [groupQuery, reload],
  async ([params], _, cleanup) => {
    groupRequest?.abort()
    if (governanceView.value || queryText('view') === 'skills') {
      groups.value = undefined
      return
    }
    const request = new AbortController()
    groupRequest = request
    cleanup(() => request.abort())
    groupBusy.value = true
    groupError.value = ''
    groups.value = undefined
    try {
      const result = await mappingApi.groups(params, request.signal)
      if (request.signal.aborted) return
      if (!result.list.length && result.total && pageNo.value > 1) {
        void changeQuery({ page: String(Math.ceil(result.total / groupSize)), pick: undefined })
        return
      }
      groups.value = result
    } catch (error) {
      if (!request.signal.aborted) groupError.value = apiErrorMessage(error, '无法读取审核分组。')
    } finally {
      if (!request.signal.aborted) groupBusy.value = false
    }
  },
  { immediate: true },
)
watch(activeGroup, () => {
  fieldPage.value = 1
})
watch(
  [activeGroup, fieldPage, groupQuery],
  async ([group, page, params], _, cleanup) => {
    fieldRequest?.abort()
    occurrences.value = undefined
    fieldError.value = ''
    fieldBusy.value = false
    if (!group) return
    const request = new AbortController()
    fieldRequest = request
    cleanup(() => request.abort())
    fieldBusy.value = true
    try {
      const result = await mappingApi.occurrences(
        {
          ...params,
          resumeId: group.resumeId || params.resumeId,
          jobId: group.jobId || params.jobId,
          termKey: group.termKey || undefined,
          catalog: group.catalog || params.catalog,
          pageNo: page,
          pageSize: fieldSize,
        },
        request.signal,
      )
      if (!request.signal.aborted) occurrences.value = result
    } catch (error) {
      if (!request.signal.aborted) fieldError.value = apiErrorMessage(error, '无法读取字段记录。')
    } finally {
      if (!request.signal.aborted) fieldBusy.value = false
    }
  },
  { immediate: true },
)
onBeforeUnmount(() => {
  groupRequest?.abort()
  fieldRequest?.abort()
})
function toggle(row: MappingOccurrence) {
  if (selectedIds.value.has(row.id)) selected.value = selected.value.filter(item => item.id !== row.id)
  else if (row.editable && (!selectionCatalog.value || selectionCatalog.value === row.catalog))
    selected.value = [...selected.value, row]
}
function togglePage() {
  const ids = new Set(pageSelection.value.map(item => item.id))
  if (checkedPage.value) {
    selected.value = selected.value.filter(item => !ids.has(item.id))
  } else {
    const newlySelected = pageSelection.value.filter(item => !selectedIds.value.has(item.id))
    selected.value = [...selected.value, ...newlySelected.slice(0, 200 - selected.value.length)]
  }
}
function openDecision(items: MappingOccurrence[], event: MouseEvent) {
  if (!items.length) return
  const trigger = event.currentTarget as HTMLButtonElement
  trigger.focus({ preventScroll: true })
  decisionItems.value = items
}
function applied(result: MappingReceipt) {
  decisionItems.value = undefined
  selected.value = []
  receipt.value = result
  reload.value++
  if (result.jobs?.length && typeof BroadcastChannel !== 'undefined') {
    const notice = new BroadcastChannel('job-portrait-updated')
    for (const job of result.jobs) notice.postMessage(job.jobId)
    notice.close()
  }
  nextTick(() => receiptElement.value?.focus())
}
const resumeLink = (row: MappingOccurrence) => ({
  name: 'resumes',
  query: {
    id: row.resumeId || undefined,
    mappingField: row.talentId ? undefined : row.sourceField,
    mappingTask: row.parseTaskId || undefined,
  },
})
const jobLink = (row: MappingOccurrence) => ({
  name: 'jobs',
  query: { id: row.jobId || undefined, requirement: row.requirementId || undefined },
})
function pageLabel(page: number, total: number, size: number) {
  return page + ' / ' + Math.max(1, Math.ceil(total / size))
}
</script>

<template>
  <KnowledgeHome v-if="governanceView" />
  <SkillCandidates v-else-if="queryText('view') === 'skills'" />
  <section v-else class="management-page mapping-page">
    <header class="register-heading">
      <div class="workspace-title">
        <Collection class="workspace-heading-icon" aria-hidden="true" />
        <h1>词条映射审核</h1>
      </div>
      <RouterLink class="text-button" :to="{ name: 'knowledge' }">知识库管理</RouterLink>
      <RouterLink class="text-button" :to="{ query: { view: 'skills' } }">技能候选审核</RouterLink>
      <span v-if="groups" class="summary-count">
        <span
          >{{ statusTitle }} <b>{{ groups.occurrenceCount }}</b> 处</span
        >
        <span v-if="groups.resumeCount"
          ><b>{{ groups.resumeCount }}</b> 份简历</span
        >
        <span v-if="groups.jobCount"
          ><b>{{ groups.jobCount }}</b> 个岗位</span
        >
      </span>
    </header>

    <div class="mapping-controls">
      <div class="view-switch" role="group" aria-label="审核视图">
        <button type="button" :aria-pressed="view === 'resume'" @click="filterBy('view', 'resume')">
          <Document aria-hidden="true" />按来源
        </button>
        <button type="button" :aria-pressed="view === 'term'" @click="filterBy('view', 'term')">
          <Collection aria-hidden="true" />按词条
        </button>
      </div>
      <form class="mapping-filters" @submit.prevent="applySearch">
        <label class="search-control"
          ><Search aria-hidden="true" /><input
            v-model="searchInput"
            type="search"
            aria-label="搜索原词或来源"
            placeholder="搜索原词、来源名称或编号"
        /></label>
        <select
          aria-label="来源类型"
          :value="subjectType || ''"
          @change="filterBy('subjectType', ($event.target as HTMLSelectElement).value)"
        >
          <option value="">全部来源</option>
          <option v-for="(label, code) in mappingSubjectLabels" :key="code" :value="code">{{ label }}</option>
        </select>
        <select
          aria-label="知识库分类"
          :value="catalog || ''"
          @change="filterBy('catalog', ($event.target as HTMLSelectElement).value)"
        >
          <option value="">全部词库</option>
          <option v-for="(label, code) in catalogLabels" :key="code" :value="code">{{ label }}</option>
        </select>
        <select
          aria-label="审核状态"
          :value="status"
          @change="filterBy('status', ($event.target as HTMLSelectElement).value)"
        >
          <option v-for="(label, code) in mappingStatuses" :key="code" :value="code">{{ label }}</option>
          <option value="all">全部状态</option>
        </select>
        <button type="submit" class="register-button">查询</button
        ><button type="button" class="text-button" @click="resetFilters">重置</button>
      </form>
    </div>
    <div v-if="scope" class="scope-bar">
      {{
        scopedJob
          ? '当前定位到岗位 #' + scopedJob
          : scopedResume
            ? '当前定位到简历 #' + scopedResume
            : '当前定位到指定词条'
      }}
      <span v-if="queryText('path')">
        ·
        {{
          queryText('path').startsWith('portrait.') ? '画像词条' : evidenceFieldLabel(queryText('path'))
        }}</span
      >
      <button type="button" class="text-button" @click="resetFilters">查看全部审核项</button>
    </div>
    <section
      v-if="receipt"
      ref="receiptElement"
      tabindex="-1"
      class="result-bar"
      role="status"
      aria-label="审核结果"
    >
      <strong>审核结果</strong
      ><span
        >已处理 {{ receipt.applied }} 处<template v-if="receipt.resumeCount">
          · {{ receipt.resumeCount }} 份简历</template
        ><template v-if="receipt.jobCount"> · {{ receipt.jobCount }} 个岗位</template></span
      >
      <span v-for="item in receipt.resumes" :key="item.resumeId">#{{ item.resumeId }}</span>
      <RouterLink
        v-for="item in receipt.jobs"
        :key="item.jobId"
        class="text-button"
        :to="{ name: 'jobs', query: { id: item.jobId } }"
        >岗位 #{{ item.jobId }}</RouterLink
      >
      <span v-if="receipt.conflicts.length" class="conflicts">冲突 {{ receipt.conflicts.length }} 处</span>
      <ul v-if="receipt.conflicts.length">
        <li v-for="conflict in receipt.conflicts" :key="conflict.id">
          字段 #{{ conflict.id }} · {{ conflict.reason }}
        </li>
      </ul>
      <button type="button" class="text-button" @click="receipt = undefined">收起结果</button>
    </section>

    <div class="review-columns">
      <section class="review-card group-card" :aria-label="view === 'resume' ? '来源分组' : '词条分组'">
        <header class="card-header">
          <h2>{{ view === 'resume' ? '来源' : '原词' }}</h2>
          <span v-if="groups">{{ groups.total }} 组</span>
        </header>
        <p v-if="groupError" class="board-empty" role="alert">
          {{ groupError }} <button class="text-button" @click="reload++">重试</button>
        </p>
        <p v-else-if="groupBusy" class="board-empty" role="status">正在读取审核项…</p>
        <p v-else-if="!groups?.list.length" class="board-empty">
          当前条件下没有审核项。 <button class="text-button" @click="resetFilters">重置筛选</button>
        </p>
        <div v-else class="group-list">
          <button
            v-for="group in groups.list"
            :key="groupId(group)"
            type="button"
            class="group-row"
            :aria-pressed="activeGroup && groupId(group) === groupId(activeGroup)"
            @click="changeQuery({ pick: groupId(group) })"
          >
            <span class="group-label"
              ><strong>{{ group.label }}</strong
              ><small>{{ groupSource(group) }}</small></span
            >
            <span class="row-count">{{ group.occurrenceCount }} 处</span>
          </button>
        </div>
        <nav v-if="groups && groups.total > groupSize" class="board-pager" aria-label="分组分页">
          <span>{{ pageLabel(pageNo, groups.total, groupSize) }}</span>
          <button
            type="button"
            class="register-button icon-button"
            aria-label="上一页分组"
            :disabled="pageNo <= 1"
            @click="changeQuery({ page: String(pageNo - 1), pick: undefined })"
          >
            <ArrowLeft />
          </button>
          <button
            type="button"
            class="register-button icon-button"
            aria-label="下一页分组"
            :disabled="pageNo * groupSize >= groups.total"
            @click="changeQuery({ page: String(pageNo + 1), pick: undefined })"
          >
            <ArrowRight />
          </button>
        </nav>
      </section>

      <section class="review-card field-card" aria-label="字段出现位置">
        <header class="card-header field-header">
          <div>
            <h2>{{ activeGroup?.label || '字段出现位置' }}</h2>
            <p v-if="activeGroup">
              {{ groupSource(activeGroup) }} <i>·</i> {{ activeGroup.occurrenceCount }} 处字段
            </p>
          </div>
          <div v-if="view === 'term'" class="review-action">
            <span v-if="selectionCatalog"
              >目标知识库 <strong>{{ catalogLabels[selectionCatalog] }}</strong> · 已选
              {{ selected.length }} 处</span
            >
            <button v-if="selected.length" class="text-button" @click="selected = []">清空</button>
            <button
              type="button"
              class="register-button primary"
              :disabled="!selected.length"
              @click="openDecision(selected, $event)"
            >
              审核所选
            </button>
          </div>
        </header>
        <p v-if="fieldError" class="board-empty" role="alert">
          {{ fieldError }} <button class="text-button" @click="reload++">重试</button>
        </p>
        <p v-else-if="groupBusy || fieldBusy" class="board-empty" role="status">正在读取字段…</p>
        <p v-else-if="!occurrences?.list.length" class="board-empty">没有可展示的字段。</p>
        <div v-else class="field-table-scroll">
          <table class="field-table" aria-label="字段出现位置">
            <thead>
              <tr>
                <th v-if="view === 'term'" scope="col" class="check-column">
                  <input
                    type="checkbox"
                    aria-label="选择本页同词库字段"
                    title="选择本页同词库字段；混合词库时先选一项"
                    :checked="checkedPage"
                    :disabled="!pageSelection.length"
                    @change="togglePage"
                  />
                </th>
                <th scope="col" class="original-column">字段原文</th>
                <th scope="col" class="catalog-column">目标知识库</th>
                <th scope="col">来源与上下文</th>
                <th scope="col" class="status-column">映射状态</th>
                <th scope="col" class="suggestion-column">建议</th>
                <th scope="col" class="action-column">操作</th>
              </tr>
            </thead>
            <tbody>
              <tr v-for="item in occurrences.list" :key="item.id" :data-occurrence-id="item.id">
                <td v-if="view === 'term'">
                  <input
                    type="checkbox"
                    :aria-label="'选择 ' + item.original + ' · ' + item.id"
                    :checked="selectedIds.has(item.id)"
                    :disabled="
                      !item.editable ||
                      !!(selectionCatalog && selectionCatalog !== item.catalog) ||
                      (selected.length >= 200 && !selectedIds.has(item.id))
                    "
                    :title="
                      !item.editable
                        ? '此记录仅供查看'
                        : selectionCatalog && selectionCatalog !== item.catalog
                          ? '本次审核仅处理同一词库的字段'
                          : undefined
                    "
                    @change="toggle(item)"
                  />
                </td>
                <td>
                  <strong class="original">{{ item.original }}</strong
                  ><small>{{
                    item.jobId
                      ? '岗位要求'
                      : item.talentId
                        ? '人才画像'
                        : evidenceFieldLabel(item.sourceField)
                  }}</small>
                  <small v-if="item.qualifiers.length">限定 {{ item.qualifiers.join(' / ') }}</small>
                </td>
                <td>
                  <span class="catalog-name" :data-catalog="item.catalog">{{
                    catalogLabels[item.catalog]
                  }}</span>
                </td>
                <td>
                  <template v-if="view === 'term'"
                    ><strong class="candidate">{{ item.candidateName }}</strong>
                    <span class="row-meta">
                      {{ mappingSubjectLabels[item.subjectType] }} #{{
                        item.jobId || item.talentId || item.resumeId
                      }}</span
                    ></template
                  >
                  <span v-if="item.context" class="context-text">{{ item.context }}</span>
                  <span v-else-if="!item.parseTaskId && view === 'resume'" class="row-meta">当前档案</span>
                  <RouterLink
                    v-if="!item.jobId && (item.talentId || fromTalent)"
                    class="text-button source-link"
                    :to="{ name: 'talents', query: { id: item.talentId || fromTalent } }"
                    >查看画像</RouterLink
                  >
                  <MappingEvidence :item="item" />
                </td>
                <td>
                  <span class="mapping-state" :data-status="item.status">{{
                    mappingStatuses[item.status]
                  }}</span>
                  <small v-if="item.autoRevision">自动审核</small
                  ><small v-if="item.reference">{{ item.reference }}</small
                  ><small v-if="item.decisionReason" :title="item.reviewedBy || undefined">{{
                    item.decisionReason
                  }}</small>
                </td>
                <td>
                  <template v-if="item.suggestion">
                    <strong>{{ mappingActionLabels[item.suggestion.action] }}</strong>
                    <small v-if="item.suggestion.target"
                      >{{ item.suggestion.target.label }} · {{ item.suggestion.target.reference }}</small
                    >
                    <small v-else-if="item.suggestion.action === 'create'">「{{ item.original }}」</small>
                    <small>{{ item.suggestion.reason }}</small>
                  </template>
                  <small v-else aria-label="无建议">—</small>
                </td>
                <td>
                  <div class="cell-actions">
                    <button
                      type="button"
                      class="text-button"
                      :disabled="!item.editable"
                      :title="item.editable ? undefined : '此记录仅供查看'"
                      @click="openDecision([item], $event)"
                    >
                      审核
                    </button>
                    <RouterLink v-if="item.jobId" class="text-button" :to="jobLink(item)"
                      >查看岗位条件</RouterLink
                    >
                    <RouterLink v-else-if="item.resumeId" class="text-button" :to="resumeLink(item)"
                      >查看简历</RouterLink
                    >
                  </div>
                </td>
              </tr>
            </tbody>
          </table>
        </div>
        <nav v-if="occurrences && occurrences.total > fieldSize" class="board-pager" aria-label="字段分页">
          <span>{{ pageLabel(fieldPage, occurrences.total, fieldSize) }}</span>
          <button
            type="button"
            class="register-button icon-button"
            aria-label="上一页字段"
            :disabled="fieldPage <= 1"
            @click="fieldPage--"
          >
            <ArrowLeft />
          </button>
          <button
            type="button"
            class="register-button icon-button"
            aria-label="下一页字段"
            :disabled="fieldPage * fieldSize >= occurrences.total"
            @click="fieldPage++"
          >
            <ArrowRight />
          </button>
        </nav>
      </section>
    </div>
    <MappingDecisionPanel
      v-if="decisionItems"
      :items="decisionItems"
      @close="decisionItems = undefined"
      @applied="applied"
    />
  </section>
</template>

<style scoped>
.mapping-page {
  min-width: 0;
}
.summary-count,
.row-meta {
  color: var(--quiet);
  font-size: var(--font-size-meta);
  font-variant-numeric: tabular-nums;
}
.summary-count {
  display: flex;
  flex-wrap: wrap;
  align-items: baseline;
  gap: 5px 10px;
}
.summary-count > span + span {
  border-inline-start: 1px solid var(--rule);
  padding-inline-start: 10px;
}
.summary-count b {
  color: var(--ink);
  font-size: var(--font-size-section);
}
.summary-count > span:first-child b {
  color: var(--accent);
}
.mapping-page i {
  color: var(--quiet);
  font-style: normal;
  margin-inline: 3px;
}
.mapping-controls,
.scope-bar,
.result-bar,
.review-card {
  background: var(--paper);
  border: 1px solid var(--rule);
  border-radius: 6px;
}
.mapping-controls {
  display: flex;
  align-items: center;
  flex-wrap: wrap;
  justify-content: space-between;
  gap: 8px 16px;
  padding: 10px 12px;
  margin-bottom: 10px;
}
.view-switch,
.mapping-filters,
.review-action,
.board-pager {
  display: flex;
  align-items: center;
  gap: 6px;
}
.view-switch {
  gap: 2px;
  background: var(--desk);
  padding: 2px;
  border: 1px solid var(--soft-rule);
  border-radius: 5px;
}
.view-switch button {
  display: inline-flex;
  align-items: center;
  gap: 5px;
  padding: 4px 11px;
  border: 0;
  border-radius: 3px;
  background: transparent;
  color: var(--quiet);
  cursor: pointer;
  font: inherit;
  font-size: var(--font-size-meta);
}
.view-switch button[aria-pressed='true'] {
  color: white;
  background: var(--accent);
  font-weight: var(--font-weight-strong);
}
.view-switch svg,
.search-control svg {
  width: 14px;
  height: 14px;
}
.mapping-filters {
  flex-wrap: wrap;
}
.mapping-filters select,
.search-control {
  box-sizing: border-box;
  height: 28px;
  background: var(--paper);
  border: 1px solid var(--control-border);
  border-radius: 4px;
  color: var(--ink);
  font: inherit;
  padding-inline: 7px;
}
.search-control {
  display: flex;
  align-items: center;
  gap: 5px;
  width: clamp(170px, 17vw, 310px);
}
.search-control:focus-within {
  outline: 1px solid var(--focus);
}
.search-control svg {
  flex: none;
  color: var(--quiet);
}
.search-control input {
  width: 100%;
  min-width: 0;
  padding: 0;
  border: 0;
  outline: 0;
  box-shadow: none;
  background: transparent;
  font: inherit;
}
.scope-bar,
.result-bar {
  display: flex;
  flex-wrap: wrap;
  align-items: center;
  gap: 5px 10px;
  padding: 7px 10px;
  margin-bottom: 8px;
}
.scope-bar button,
.result-bar > button {
  margin-inline-start: auto;
}
.result-bar {
  color: var(--candidate-green);
  border-inline-start: 3px solid var(--accent);
}
.result-bar .conflicts {
  color: var(--candidate-orange);
}
.result-bar ul {
  flex-basis: 100%;
  margin: 0;
  padding-inline-start: 18px;
  color: var(--candidate-orange);
}
.review-columns {
  display: grid;
  grid-template-columns: clamp(205px, 22%, 350px) minmax(0, 1fr);
  gap: 10px;
  align-items: start;
}
.review-card {
  min-width: 0;
  overflow: hidden;
}
.card-header {
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: 8px;
  min-height: 47px;
  padding: 9px 12px;
  border-bottom: 1px solid var(--rule);
  background: color-mix(in srgb, var(--desk) 55%, var(--paper));
}
.card-header h2 {
  margin: 0;
  color: var(--ink);
  font-size: var(--font-size-section);
  line-height: var(--line-height-title);
  overflow-wrap: anywhere;
}
.card-header > span,
.field-header p,
.review-action span,
.board-pager span {
  font-size: var(--font-size-meta);
  color: var(--quiet);
}
.field-header p {
  margin: 3px 0 0;
}
.field-header {
  align-items: center;
}
.review-action {
  flex-wrap: wrap;
  justify-content: flex-end;
  flex-shrink: 0;
}
.group-list {
  max-height: max(240px, calc(100dvh - 192px));
  overflow: auto;
}
.group-row {
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: 8px;
  width: 100%;
  min-height: 44px;
  padding: 5px 12px;
  border: 0;
  border-inline-start: 3px solid transparent;
  border-bottom: 1px solid var(--soft-rule);
  background: transparent;
  color: var(--ink);
  font: inherit;
  text-align: start;
  cursor: pointer;
}
.group-row:last-child {
  border-bottom: 0;
}
.group-row:hover {
  background: var(--desk);
}
.group-row[aria-pressed='true'] {
  border-inline-start-color: var(--accent);
  background: var(--accent-soft);
}
.group-row[aria-pressed='true'] strong {
  color: var(--accent);
}
.group-label {
  display: grid;
  gap: 2px;
  min-width: 0;
}
.group-label strong {
  font-weight: var(--font-weight-semibold);
  overflow-wrap: anywhere;
}
.group-label small,
.row-count,
.field-table small {
  color: var(--quiet);
  font-size: var(--font-size-caption);
}
.row-count {
  white-space: nowrap;
  font-variant-numeric: tabular-nums;
  padding: 2px 6px;
  border-radius: 4px;
  background: var(--desk);
}
.group-row[aria-pressed='true'] .row-count {
  background: var(--paper);
  color: var(--accent);
}
.board-pager {
  justify-content: flex-end;
  padding: 6px 10px;
}
.group-card .board-pager {
  border-top: 1px solid var(--soft-rule);
}
.board-pager .icon-button {
  min-height: 24px;
  height: 24px;
  width: 24px;
}
.field-table-scroll {
  overflow: auto;
}
.field-table {
  border-collapse: collapse;
  width: 100%;
  min-width: 720px;
  font-size: var(--font-size-body);
  table-layout: fixed;
}
.field-table th,
.field-table td {
  padding: 11px 10px;
  text-align: start;
  overflow-wrap: anywhere;
  vertical-align: top;
}
.field-table thead th {
  padding-block: 8px;
  color: var(--quiet);
  background: var(--desk);
  border-bottom: 1px solid var(--rule);
  font-size: var(--font-size-meta);
  font-weight: var(--font-weight-semibold);
}
.field-table .check-column {
  width: 44px;
}
.field-table .original-column {
  width: 18%;
}
.field-table .catalog-column {
  width: 108px;
}
.field-table .status-column {
  width: 78px;
}
.field-table .suggestion-column {
  width: 20%;
}
.field-table .action-column {
  width: 120px;
}
.field-table .cell-actions {
  flex-wrap: nowrap;
  align-items: baseline;
}
.field-table tbody td {
  border-bottom: 1px solid var(--soft-rule);
}
.field-table tbody tr:last-child td {
  border-bottom: 0;
}
.field-table tbody tr:has(input:checked) {
  background: var(--accent-soft);
}
.field-table input {
  margin: 2px 0;
  accent-color: var(--accent);
}
.field-table small {
  display: block;
  margin-top: 3px;
  line-height: var(--line-height-body);
}
.original,
.catalog-name {
  font-weight: var(--font-weight-semibold);
}
.original {
  color: var(--ink);
  font-size: var(--font-size-subheading);
  white-space: pre-wrap;
}
.catalog-name {
  --catalog-color: var(--candidate-blue);
  display: inline-block;
  padding: 2px 6px;
  border-radius: 4px;
  color: var(--catalog-color);
  background: color-mix(in srgb, var(--catalog-color) 8%, var(--paper));
  font-size: var(--font-size-meta);
}
.catalog-name:is(
  [data-catalog='skill'],
  [data-catalog='certificate'],
  [data-catalog='major'],
  [data-catalog='school'],
  [data-catalog='language']
) {
  --catalog-color: var(--candidate-purple);
}
.catalog-name:is(
  [data-catalog='company'],
  [data-catalog='industry'],
  [data-catalog='function'],
  [data-catalog='position']
) {
  --catalog-color: var(--candidate-teal);
}
.context-text {
  display: block;
}
.candidate {
  color: var(--candidate-blue);
  font-weight: var(--font-weight-semibold);
}
.source-link {
  white-space: nowrap;
}
.mapping-state {
  --state-color: var(--quiet);
  display: inline-flex;
  align-items: center;
  gap: 5px;
  padding: 2px 7px;
  border-radius: 20px;
  background: color-mix(in srgb, var(--state-color) 9%, var(--paper));
  color: var(--state-color);
  font-size: var(--font-size-meta);
  font-weight: var(--font-weight-semibold);
}
.mapping-state::before {
  content: '';
  flex: none;
  width: 5px;
  height: 5px;
  border-radius: 50%;
  background: currentColor;
}
.mapping-state[data-status='pending'] {
  --state-color: var(--candidate-orange);
}
.mapping-state[data-status='mapped'] {
  --state-color: var(--candidate-green);
}
.mapping-state[data-status='deferred'] {
  --state-color: var(--candidate-blue);
}
.board-empty {
  margin: 0;
  padding: 24px 12px;
  color: var(--quiet);
}
.board-empty[role='alert'] {
  color: var(--candidate-red);
  background: color-mix(in srgb, var(--candidate-red) 4%, var(--paper));
}

@media (max-width: 880px) {
  .review-columns {
    grid-template-columns: minmax(0, 1fr);
  }
  .group-list {
    max-height: 42dvh;
  }
  .field-header {
    flex-wrap: wrap;
  }
  .review-action {
    min-width: 0;
    flex-shrink: 1;
    justify-content: flex-start;
  }
  .search-control {
    max-width: 100%;
  }
}
</style>
