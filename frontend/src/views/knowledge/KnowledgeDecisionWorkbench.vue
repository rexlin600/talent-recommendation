<script setup lang="ts">
import { computed, ref, watch } from 'vue'
import { useRoute } from 'vue-router'
import { Search } from '@element-plus/icons-vue'
import { apiErrorMessage } from '../../api/client'
import { querySources, summarizeSourceKinds, type Source, type Sources } from '../../api/governance'
import { catalogs, issues } from '../../api/knowledge'
import {
  mappingApi,
  mappingSubjectLabels,
  type MappingDecision,
  type MappingOccurrence,
  type MappingReceipt,
} from '../../api/mappings'
import DuplicatePairs from './DuplicatePairs.vue'
import MappingDecisionPanel from './MappingDecisionPanel.vue'
import KnowledgePagination from './KnowledgePagination.vue'
import SourceTermDetails from './SourceTermDetails.vue'
import SkillCandidates from './SkillCandidates.vue'

const emit = defineEmits<{
  changed: []
  allCatalogTerm: [term: string]
  open: [term: { catalog: Source['catalog']; reference: string }]
}>()
const route = useRoute()
const mode = ref<'term' | 'source'>(route.query.subjectId ? 'source' : 'term')
const section = ref(route.query.tab === 'skills' ? 'skills' : route.query.tab === 'pairs' ? 'pairs' : 'queue')
const skillCode = ref(String(route.query.code ?? ''))
const catalog = String(route.query.catalog ?? '')
const subjectType = ref(String(route.query.subjectType ?? ''))
const owner = ref(String(route.query.subjectId ?? ''))
const draft = ref(String(route.query.q ?? ''))
const query = ref(draft.value)
const subjectId = ref(owner.value)
const page = ref(1)
const size = ref(10)
const tick = ref(0)
const rows = ref<Sources>()
const loading = ref(false)
const detailLoading = ref(false)
const issue = ref('')
const detailIssue = ref('')
const note = ref('')
const current = ref<Source>()
const inlineAction = ref<'bind' | 'create' | 'ignore'>()
const actions = [
  { value: 'create', label: '新增' },
  { value: 'bind', label: '绑定现有' },
  { value: 'ignore', label: '忽略' },
] as const
function isOpen(row: Source) {
  return !!inlineAction.value && !!current.value && rowKey(current.value) === rowKey(row)
}
function openAction(row: Source, action: NonNullable<typeof inlineAction.value>) {
  if (isOpen(row) && inlineAction.value === action) {
    select()
    return
  }
  select(row)
  inlineAction.value = action
}
const groupEntries = ref<Source[]>([])
const detailPage = ref(1)
const detailTotal = ref(0)
const expanded = ref(false)
const excluded = ref<string[]>([])
const submitting = ref(false)
const pages = computed(() => Math.max(1, Math.ceil((rows.value?.total ?? 0) / size.value)))
const group = computed(() => mode.value === 'term')
const primary = computed(() =>
  current.value && !current.value.path.startsWith('mention.') ? current.value : undefined,
)
const scoped = computed(() => {
  const r = primary.value
  if (!r) return undefined
  return group.value
    ? r.groupToken && r.groupCount != null
      ? { token: r.groupToken, count: r.groupCount }
      : undefined
    : { token: '', count: 1 }
})
const count = computed(() => Math.max(0, (scoped.value?.count ?? 0) - excluded.value.length))
const items = computed(() => {
  const visible = group.value ? groupEntries.value : primary.value ? [primary.value] : []
  return visible.filter(r => !r.path.startsWith('mention.') && !excluded.value.includes(r.id)).map(occurrence)
})
const representative = computed(() =>
  items.value.length ? items.value : primary.value ? [occurrence(primary.value)] : [],
)
const detailSize = 12

function occurrence(row: Source): MappingOccurrence {
  return {
    id: row.id,
    sense: row.sense,
    subjectType: row.subjectType,
    jobId: row.subjectType === 'job' ? row.subjectId : undefined,
    talentId: row.subjectType === 'talent' ? row.subjectId : undefined,
    resumeId: row.subjectType === 'resume' ? row.subjectId : undefined,
    revision: row.revision,
    autoRevision: row.autoRevision,
    current: true,
    editable: true,
    confirmed: row.confirmed,
    candidateName: row.owner || mappingSubjectLabels[row.subjectType],
    catalog: row.catalog,
    path: row.path,
    sourceField: row.field,
    original: row.original,
    termKey: row.termKey,
    context: row.context,
    qualifiers: row.qualifiers || [],
    status: row.status,
    reference: row.reference,
  }
}
function rowKey(row: Source) {
  return group.value ? [row.catalog, row.sense, row.termKey].join(':') : row.id
}
function select(row?: Source) {
  if (row && current.value && rowKey(current.value) === rowKey(row)) return
  current.value = row
  inlineAction.value = undefined
  excluded.value = []
  expanded.value = false
  detailPage.value = 1
}
function search() {
  query.value = draft.value.trim()
  subjectId.value = owner.value.trim()
  page.value = 1
  tick.value++
}
function findInAllCatalogs(term: string) {
  if (!catalog && route.query.q === term && !route.query.subjectId) {
    changeMode('term')
    draft.value = term
    search()
    return
  }
  emit('allCatalogTerm', term)
}
function changeMode(value: 'term' | 'source') {
  section.value = 'queue'
  if (mode.value !== value) {
    select()
    page.value = 1
    mode.value = value
  }
}
watch([subjectType], () => {
  select()
  page.value = 1
})
watch(
  [mode, subjectType, query, subjectId, page, size, tick, section],
  async (_, __, cleanup) => {
    if (section.value !== 'queue') return
    const controller = new AbortController()
    cleanup(() => controller.abort())
    const key = current.value && rowKey(current.value)
    const action = inlineAction.value
    rows.value = undefined
    select()
    loading.value = true
    issue.value = ''
    try {
      const result = await querySources(
        {
          catalog: catalog || undefined,
          subjectType: group.value ? undefined : subjectType.value || undefined,
          subjectId: group.value ? undefined : subjectId.value || undefined,
          q: query.value || undefined,
          status: 'manual',
          grouped: group.value ? 1 : 0,
          pageNo: page.value,
          pageSize: size.value,
        },
        controller.signal,
      )
      if (controller.signal.aborted) return
      rows.value = result
      if (page.value > pages.value) {
        page.value = pages.value
        return
      }
      const matching = action && result.list.find(r => rowKey(r) === key)
      if (matching && action) openAction(matching, action)
    } catch (e) {
      if (!controller.signal.aborted) issue.value = apiErrorMessage(e, '读取待人工决策失败')
    } finally {
      if (!controller.signal.aborted) loading.value = false
    }
  },
  { immediate: true },
)
watch([current, detailPage, mode, expanded], async (_, __, cleanup) => {
  groupEntries.value = []
  detailTotal.value = 0
  detailIssue.value = ''
  detailLoading.value = false
  const row = primary.value
  if (!row || !group.value || !expanded.value) return
  const controller = new AbortController()
  cleanup(() => controller.abort())
  detailLoading.value = true
  try {
    const result = await querySources(
      {
        catalog: row.catalog,
        sense: row.sense,
        groupMembers: 1,
        status: 'manual',
        pageNo: detailPage.value,
        pageSize: detailSize,
      },
      controller.signal,
    )
    if (!controller.signal.aborted) {
      groupEntries.value = result.list
      detailTotal.value = result.total
    }
  } catch (e) {
    if (!controller.signal.aborted) detailIssue.value = apiErrorMessage(e, '读取来源失败')
  } finally {
    if (!controller.signal.aborted) detailLoading.value = false
  }
})
const visibleEvidence = computed(() =>
  group.value
    ? groupEntries.value.slice(0, expanded.value ? detailSize : 3)
    : primary.value
      ? [primary.value]
      : [],
)
function toggleExpansion() {
  expanded.value = !expanded.value
  if (!expanded.value) detailPage.value = 1
}
function toggle(id: string) {
  excluded.value = excluded.value.includes(id)
    ? excluded.value.filter(v => v !== id)
    : [...excluded.value, id]
}
async function submitDecision(decision: MappingDecision) {
  const row = primary.value
  const scope = scoped.value
  if (!row || !scope || !count.value) throw new Error('请先选择要处理的来源。')
  submitting.value = true
  try {
    return await mappingApi.decide(
      group.value
        ? {
            ...decision,
            items: [],
            selectedOnly: true,
            group: { sense: row.sense, token: scope.token, excludeIds: excluded.value },
          }
        : { ...decision, selectedOnly: true },
    )
  } finally {
    submitting.value = false
  }
}
function applied(receipt: MappingReceipt) {
  note.value =
    '已处理 ' +
    receipt.applied +
    ' 处。' +
    receipt.conflicts.map(row => '#' + row.id + ' ' + row.reason).join('；')
  select()
  tick.value++
  emit('changed')
}
function showSkills(code = '') {
  skillCode.value = code
  section.value = 'skills'
}
</script>
<template>
  <div class="kb-decision-workbench">
    <p v-if="note" class="kb-ok" role="status">{{ note }}</p>
    <div class="ops-view-switch" role="group" aria-label="列表视图" v-if="section === 'queue'">
      <button type="button" :aria-pressed="section === 'queue' && group" :disabled="submitting" @click="changeMode('term')">
        按词条
      </button>
      <button
        type="button"
        :aria-pressed="section === 'queue' && !group"
        :disabled="submitting"
        @click="changeMode('source')"
      >
        按来源
      </button>
    </div>
    <SkillCandidates v-if="section === 'skills'" :key="skillCode" :code="skillCode || undefined" />
    <DuplicatePairs v-else-if="section === 'pairs'" @open="emit('open', $event)" />
    <div v-else class="workbench-grid">
      <section class="kb-main ops-content-panel decision-list" :aria-busy="loading" aria-label="待决队列">
        <form class="kb-toolbar filters" @submit.prevent="search">
          <label class="kb-search ops-search">
            <Search aria-hidden="true" />
            <input
            v-model="draft"
            type="search"
            maxlength="256"
            aria-label="搜索原词或来源"
            placeholder="原词或来源名称"
            :disabled="submitting"
            />
          </label>
          <select v-if="!group" v-model="subjectType" aria-label="来源类型" :disabled="submitting">
            <option value="">全部来源</option>
            <option v-for="(name, key) in mappingSubjectLabels" :key="key" :value="key">{{ name }}</option>
          </select>
          <input
            v-if="!group"
            v-model="owner"
            inputmode="numeric"
            pattern="[1-9][0-9]{0,18}"
            maxlength="19"
            aria-label="来源编号"
            placeholder="来源编号"
            :disabled="submitting"
          />
          <button class="kb-primary" :disabled="loading || submitting">查询</button>
        </form>
        <p v-if="issue" class="kb-error" role="alert">
          {{ issue }} <button class="kb-link" @click="tick++">重试</button>
        </p>
        <div v-else class="kb-scroll decision-rows" role="region" aria-label="待决词条列表" tabindex="0">
          <table class="kb-table decision-table">
            <thead>
              <tr>
                <th>原词 / 知识库</th>
                <th>待审原因</th>
                <th>标准词条</th>
                <th>业务来源</th>
                <th>操作</th>
              </tr>
            </thead>
            <tbody>
              <template v-for="row in rows?.list" :key="rowKey(row)">
                <tr :class="{ selected: isOpen(row) }">
                  <td>
                    <strong>{{ row.original }}</strong>
                    <small
                      >{{ catalogs[row.catalog] }} ·
                      {{ group ? issues[row.issue ?? ''] || '待核实' : row.owner || row.field }}</small
                    >
                  </td>
                  <td>{{ row.reason || issues[row.issue ?? ''] || '待核实' }}</td>
                  <td><SourceTermDetails :row="row" compact /></td>
                  <td>
                    {{
                      group
                        ? (row.groupCount ?? row.count) + ' 处'
                        : mappingSubjectLabels[row.subjectType] + ' #' + row.subjectId
                    }}
                    <small v-if="group">{{ summarizeSourceKinds(row) }}</small>
                  </td>
                  <td>
                    <div v-if="row.path.startsWith('mention.')" class="row-actions">
                      <button class="kb-link" :disabled="submitting" @click="showSkills(row.path.slice(8))">
                        审核技能候选
                      </button>
                    </div>
                    <div v-else class="row-actions">
                      <button
                        v-for="action in actions"
                        v-show="row.catalog !== 'region' || action.value !== 'create'"
                        :key="action.value"
                        type="button"
                        class="kb-link"
                        :disabled="submitting"
                        :aria-expanded="isOpen(row) && inlineAction === action.value"
                        @click="openAction(row, action.value)"
                      >
                        {{ action.label }}
                      </button>
                    </div>
                  </td>
                </tr>
                <tr v-if="isOpen(row) && current" class="action-row">
                  <td colspan="5">
                    <section class="selection-detail" aria-label="当前词条决策">
                      <div class="decision-heading">
                        <p class="scope-count">
                          <strong>本次处理 {{ count }} 处</strong> ·
                          {{ group ? '同词义，跨全部分页' : '仅此来源' }}
                          <template v-if="excluded.length"> · 已排除 {{ excluded.length }} 处</template>
                        </p>
                        <button
                          class="kb-link"
                          :aria-expanded="expanded"
                          :disabled="submitting"
                          @click="toggleExpansion"
                        >
                          {{ expanded ? '收起来源' : '核对来源' }}
                        </button>
                        <button class="kb-link" :disabled="submitting" @click="select()">收起操作</button>
                      </div>
                      <div v-if="expanded">
                        <button
                          class="kb-link"
                          :disabled="submitting"
                          @click="findInAllCatalogs(row.original)"
                        >
                          查看各库同名词
                        </button>
                        <p v-if="detailIssue" class="kb-error" role="alert">{{ detailIssue }}</p>
                        <p v-else-if="detailLoading" class="selection-message" role="status">
                          正在读取脱敏来源…
                        </p>
                        <ul v-if="visibleEvidence.length" class="workbench-evidence" aria-label="脱敏来源">
                          <li v-for="row in visibleEvidence" :key="row.id">
                            <label>
                              <input
                                v-if="group"
                                type="checkbox"
                                :checked="!excluded.includes(row.id)"
                                :disabled="submitting"
                                :aria-label="'包含来源 ' + row.id"
                                @change="toggle(row.id)"
                              />
                              <span
                                ><strong
                                  >{{ mappingSubjectLabels[row.subjectType] }} #{{ row.subjectId }} ·
                                  {{ row.field || row.owner }}</strong
                                >
                                <small>{{ row.context || row.original }}</small>
                                <small v-if="row.qualifiers?.length"
                                  >适用限定：{{ row.qualifiers.join(' / ') }}</small
                                ></span
                              >
                            </label>
                          </li>
                        </ul>
                        <div v-if="group && detailTotal > detailSize" class="detail-pager">
                          <template v-if="expanded">
                            <button
                              class="kb-link"
                              :disabled="detailPage <= 1 || detailLoading || submitting"
                              @click="detailPage--"
                            >
                              上一页来源
                            </button>
                            <span>{{ detailPage }} / {{ Math.ceil(detailTotal / detailSize) }}</span>
                            <button
                              class="kb-link"
                              :disabled="
                                detailPage * detailSize >= detailTotal || detailLoading || submitting
                              "
                              @click="detailPage++"
                            >
                              下一页来源
                            </button>
                          </template>
                        </div>
                      </div>
                      <MappingDecisionPanel
                        v-if="primary && scoped && !detailIssue"
                        :key="rowKey(primary) + inlineAction"
                        :initial-action="inlineAction"
                        action-locked
                        inline
                        selected-only
                        :items="representative"
                        :scope-count="count"
                        :scope-key="JSON.stringify([scoped.token, excluded])"
                        :submit-decision="submitDecision"
                        @applied="applied"
                      />
                      <p v-if="detailIssue" class="kb-error">
                        请刷新来源范围后重试。<button class="kb-link" @click="tick++">刷新范围</button>
                      </p>
                      <p v-else-if="!scoped" class="kb-error">该组暂不能批量提交，可按来源逐项处理。</p>
                    </section>
                  </td>
                </tr>
              </template>
            </tbody>
          </table>
          <p v-if="!rows?.list.length" class="kb-empty">
            {{ loading ? '加载中…' : '当前范围内没有待决词条。' }}
          </p>
        </div>
        <KnowledgePagination
          v-model:page="page"
          v-model:size="size"
          label="决策列表分页"
          :pages="pages"
          :total="rows?.total ?? 0"
          :busy="loading || submitting"
          :unit="group ? '组' : '处'"
        />
      </section>
    </div>
  </div>
</template>
<style scoped>
.kb-decision-workbench,
.workbench-grid {
  flex: 1;
  display: flex;
  flex-direction: column;
  min-height: 0;
  min-width: 0;
}
.decision-list {
  flex: 1;
  min-width: 0;
  min-height: 0;
}
.row-actions {
  display: flex;
  gap: 4px 12px;
  align-items: center;
  flex-wrap: wrap;
}
.row-actions button {
  white-space: nowrap;
}
.row-actions button[aria-expanded='true'] {
  font-weight: var(--font-weight-semibold);
  text-decoration: underline;
}
.action-row > td {
  padding: 0;
  background: var(--desk);
}
.selection-detail {
  border-top: 1px solid var(--soft-rule);
  padding: 12px;
  min-width: 0;
}
.selection-catalog,
.selection-message {
  color: var(--quiet);
}
.decision-heading {
  display: flex;
  align-items: center;
  gap: 8px;
  flex-wrap: wrap;
}
.selection-detail h2 {
  margin: 3px 0 7px;
  font-size: var(--font-size-title);
}
.decision-heading button {
  margin-inline-start: auto;
}
.filters {
  flex-wrap: wrap;
  padding: 12px 14px;
  border-bottom: 1px solid var(--soft-rule);
}
.filters input,
.filters select {
  min-width: 0;
  max-width: 100%;
}
.filters > input {
  border: 1px solid var(--control-border);
  border-radius: 6px;
  padding: 7px 9px;
  min-height: 34px;
  background: var(--paper);
  color: var(--ink);
  font: inherit;
}
.decision-list {
  display: flex;
  flex-direction: column;
}
.decision-rows {
  flex: 1;
  min-height: 0;
  overflow: auto;
}
.decision-list > .kb-error {
  flex: 1;
}
.decision-table {
  min-width: 0;
}
.decision-table th {
  position: sticky;
  top: 0;
  z-index: 1;
  background: var(--paper);
}
.select-column {
  width: 58px;
  white-space: nowrap;
}
.decision-table td {
  white-space: normal;
  overflow-wrap: anywhere;
  vertical-align: top;
}
.decision-table th:last-child {
  width: 19%;
}
.decision-table :deep(.kb-clamp),
.selection-detail :deep(.kb-clamp) {
  display: block;
  overflow: visible;
  -webkit-line-clamp: unset;
}
.decision-table td:last-child {
  font-variant-numeric: tabular-nums;
}
.decision-table tbody tr {
}
.decision-table tbody tr:hover,
.decision-table tbody tr.selected {
  background: var(--soft-rule);
}
.decision-table tbody tr.selected td:first-child {
  box-shadow: inset 3px 0 var(--accent);
}
.scope-count {
  color: var(--accent);
}
.decision-reason {
  padding: 7px 10px;
  border-inline-start: 3px solid var(--accent);
  background: var(--soft-rule);
}
.refresh-scope {
  margin-inline-start: 8px;
}
.workbench-evidence {
  list-style: none;
  padding: 0;
  margin: 0 0 8px;
  display: grid;
  gap: 5px;
}
.workbench-evidence li {
  background: var(--soft-rule);
  border-radius: 5px;
  padding: 6px 8px;
}
.workbench-evidence label {
  display: flex;
  gap: 8px;
  align-items: flex-start;
}
.workbench-evidence small {
  display: block;
  color: var(--quiet);
  overflow-wrap: anywhere;
  white-space: normal;
}
.detail-pager {
  display: flex;
  gap: 8px;
  align-items: center;
  flex-wrap: wrap;
  margin-bottom: 8px;
}
@media (max-width: 850px) {
  .workbench-grid {
    grid-template-columns: 1fr;
  }
  .decision-actions {
    position: static;
  }
}
</style>
