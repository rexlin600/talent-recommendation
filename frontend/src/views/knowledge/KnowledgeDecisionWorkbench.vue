<script setup lang="ts">
import { selectRowControl } from './selectRow'
import { computed, ref, useId, watch } from 'vue'
import { useRoute } from 'vue-router'
import { CircleClose, Document, Link, Plus, Search } from '@element-plus/icons-vue'
import { apiErrorMessage } from '../../api/client'
import {
  querySources,
  sourceDisplayName,
  summarizeSourceKinds,
  type Source,
  type Sources,
} from '../../api/governance'
import { catalogs, issues, newRequestKey, showValue, type EntryCreation } from '../../api/knowledge'
import {
  mappingApi,
  mappingSubjectLabels,
  type MappingDecision,
  type MappingOccurrence,
  type MappingReceipt,
} from '../../api/mappings'
import RecordDrawer from '../../components/management/RecordDrawer.vue'
import RecordTable from '../../components/management/RecordTable.vue'
import EntryEditor from './EntryEditor.vue'
import MappingDecisionPanel from './MappingDecisionPanel.vue'
import KnowledgePagination from './KnowledgePagination.vue'
import SourceTermDetails from './SourceTermDetails.vue'

const emit = defineEmits<{
  changed: []
  catalogTerm: [term: string]
  open: [term: { catalog: Source['catalog']; reference: string }]
}>()
const route = useRoute()
const mode = ref<'term' | 'source'>(route.query.subjectId || route.query.subjectType || route.query.issue || route.query.occurrenceId || route.query.candidateReference ? 'source' : 'term')
const catalog = String(route.query.catalog ?? '')
const subjectType = ref(String(route.query.subjectType ?? ''))
const reviewIssue = ref(String(route.query.issue ?? ''))
const draft = ref(String(route.query.q ?? ''))
const query = ref(draft.value)
const linkedSubjectId = ref(String(route.query.subjectId ?? ''))
const linkedOccurrence = ref(String(route.query.occurrenceId ?? ''))
const linkedCandidate = ref(String(route.query.candidateReference ?? ''))
const page = ref(1)
const size = ref(10)
const tick = ref(0)
const rows = ref<Sources>()
const decisionColumns = [
  { key: 'original', label: '原词 / 知识库', width: 260, minWidth: 150, grow: true },
  { key: 'reason', label: '待审原因', width: 250, minWidth: 130, grow: true },
  { key: 'standard', label: '标准词条', width: 310, minWidth: 160, grow: true },
  { key: 'source', label: '业务来源', width: 180, minWidth: 120, grow: true },
]
const decisionRows = computed(() => (rows.value?.list ?? []).map(item => ({ id: rowKey(item), item })))
const layoutId = computed(() => 'knowledge-operations-manual-' + mode.value)
const loading = ref(false)
const detailLoading = ref(false)
const issue = ref('')
const detailIssue = ref('')
const note = ref('')
const current = ref<Source>()
const inlineAction = ref<'bind' | 'create' | 'ignore'>()
const actions = [
  { value: 'create', label: '新增', icon: Plus },
  { value: 'bind', label: '绑定现有', icon: Link },
  { value: 'ignore', label: '忽略', icon: CircleClose },
] as const
const selection = ref<string[]>([])
const ignoreFormId = useId()
const ignoreReason = ref('')
const submitIssue = ref('')
const isMention = (row: Source) => row.path.startsWith('mention.')
const eligible = computed(() =>
  (rows.value?.list ?? []).filter(r => isMention(r)
    ? !group.value && !!r.sourceVersion
    : (!group.value || (!!r.groupToken && !!r.groupCount)),
  ),
)
const selectedRows = computed(() => eligible.value.filter(row => selection.value.includes(rowKey(row))))
const bindingCandidates = computed(() => {
  const first = selectedRows.value[0]?.suggestion?.candidates ?? []
  const otherReferences = selectedRows.value
    .slice(1)
    .map(row => new Set(row.suggestion?.candidates.map(candidate => candidate.reference) ?? []))
  return [...new Map(first.map(candidate => [candidate.reference, candidate])).values()].filter(candidate =>
    otherReferences.every(refs => refs.has(candidate.reference)),
  )
})
const selectedCatalog = computed(() => selectedRows.value[0]?.catalog)
const mentionSelected = computed(() => selectedRows.value.some(isMention))
const eligibleOnPage = computed(() =>
  eligible.value.filter(row => !isMention(row) && (!selectedCatalog.value || row.catalog === selectedCatalog.value)),
)
const mixedPage = computed(
  () => !selectedCatalog.value && new Set(eligible.value.map(row => row.catalog)).size > 1,
)
const allRowsSelected = computed(
  () => !mentionSelected.value && eligibleOnPage.value.length > 0 && selectedRows.value.length === eligibleOnPage.value.length,
)
function actionAllowed(action: NonNullable<typeof inlineAction.value>) {
  const selected = selectedRows.value
  if (
    loading.value ||
    submitting.value ||
    !selected.length ||
    selected.some(row => row.catalog !== selectedCatalog.value) ||
    (mentionSelected.value && (group.value || selected.length !== 1))
  )
    return false
  return action !== 'create' || (selected.length === 1 && selected[0]?.catalog !== 'region')
}
function isSelected(row: Source) {
  return selection.value.includes(rowKey(row))
}
function selectable(row: Source) {
  return eligible.value.some(item => rowKey(item) === rowKey(row))
}
function otherCatalog(row: Source) {
  return !!selectedCatalog.value && row.catalog !== selectedCatalog.value
}
function canSelectRow(row: Source) {
  return !loading.value && !submitting.value && selectable(row) && !otherCatalog(row) &&
    (!selectedRows.value.length || isSelected(row) || (!mentionSelected.value && !isMention(row)))
}
function changeSelection(row: Source) {
  if (!canSelectRow(row)) return
  const key = rowKey(row)
  selection.value = isSelected(row)
    ? selection.value.filter(value => value !== key)
    : [...selection.value, key]
}
function selectPage() {
  if (mixedPage.value || mentionSelected.value) return
  selection.value = allRowsSelected.value ? [] : eligibleOnPage.value.map(rowKey)
}
function openAction(action: NonNullable<typeof inlineAction.value>) {
  if (!actionAllowed(action)) return
  select(selectedRows.value[0])
  ignoreReason.value = ''
  submitIssue.value = ''
  inlineAction.value = action
}
function closeAction() {
  if (!submitting.value) select()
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
  current.value && selectable(current.value) ? current.value : undefined,
)
const count = computed(() => selectedRows.value.reduce((total, row) => total + affected(row), 0))
function affected(row: Source) {
  if (!group.value) return 1
  const removed = current.value && rowKey(current.value) === rowKey(row) ? excluded.value.length : 0
  return Math.max(0, (row.groupCount ?? 0) - removed)
}
const representative = computed(() => {
  if (selectedRows.value.length === 1 && groupEntries.value.length) {
    const sources = groupEntries.value.filter(row => !excluded.value.includes(row.id))
    if (sources.length) return sources.map(occurrence)
  }
  return selectedRows.value.map(occurrence)
})
const scopeKey = computed(() =>
  JSON.stringify([selectedRows.value.map(row => [row.id, row.revision, row.groupToken, row.sourceVersion]), excluded.value]),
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
  current.value = row
  inlineAction.value = undefined
  excluded.value = []
  expanded.value = false
  detailPage.value = 1
}
function search() {
  query.value = draft.value.trim()
  linkedSubjectId.value = linkedOccurrence.value = linkedCandidate.value = ''
  page.value = 1
  tick.value++
}
function changeMode(value: 'term' | 'source') {
  if (mode.value !== value) {
    if (value === 'term') {
      subjectType.value = reviewIssue.value = linkedSubjectId.value = linkedOccurrence.value = linkedCandidate.value = ''
    }
    select()
    page.value = 1
    mode.value = value
  }
}
watch([subjectType, reviewIssue], () => {
  if (subjectType.value || reviewIssue.value) mode.value = 'source'
  select()
  page.value = 1
})
watch(
  [mode, subjectType, reviewIssue, query, linkedSubjectId, linkedOccurrence, linkedCandidate, page, size, tick],
  async (_, __, cleanup) => {
    const controller = new AbortController()
    cleanup(() => controller.abort())
    rows.value = undefined
    selection.value = []
    closeAction()
    loading.value = true
    issue.value = ''
    try {
      const result = await querySources(
        {
          catalog: catalog || undefined,
          subjectType: group.value ? undefined : subjectType.value || undefined,
          subjectId: group.value ? undefined : linkedSubjectId.value || undefined,
          occurrenceId: group.value ? undefined : linkedOccurrence.value || undefined,
          candidateReference: group.value ? undefined : linkedCandidate.value || undefined,
          q: query.value || undefined,
          issue: reviewIssue.value || undefined,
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
function decisionItem(row: Source) {
  return { id: row.id, sense: row.sense, revision: row.revision, autoRevision: row.autoRevision || undefined,
    sourceVersion: isMention(row) ? row.sourceVersion : undefined }
}
async function submitDecision(decision: MappingDecision): Promise<MappingReceipt> {
  const chosen = selectedRows.value.filter(row => affected(row) > 0)
  if (!chosen.length || !actionAllowed(decision.action === 'defer' ? 'ignore' : decision.action)) {
    throw new Error('请先选择符合操作条件的来源。')
  }
  const isGroup = group.value
  const exclusions = [...excluded.value]
  const primaryId = current.value?.id
  if (chosen.some(row => row.catalog !== chosen[0]?.catalog)) {
    throw new Error('请在同一知识库内处理。')
  }
  const batches = isGroup ? chosen.map(row => [row]) : [chosen]
  const result: MappingReceipt = {
    requestKey: decision.requestKey,
    applied: 0,
    conflicts: [],
    resumeCount: 0,
    jobCount: 0,
  }
  submitting.value = true
  try {
    for (const [index, batch] of batches.entries()) {
      const first = batch[0]!
      const requestKey =
        index === 0
          ? decision.requestKey
          : decision.requestKey.slice(0, -4) +
            ((Number.parseInt(decision.requestKey.slice(-4), 16) + index) % 65536)
              .toString(16)
              .padStart(4, '0')
      try {
        const receipt = await mappingApi.decide({
          ...decision,
          requestKey,
          catalog: first.catalog,
          selectedOnly: true,
          items: isGroup ? [] : batch.map(decisionItem),
          group: isGroup
            ? {
                sense: first.sense,
                token: first.groupToken!,
                excludeIds: first.id === primaryId ? exclusions : [],
              }
            : undefined,
        })
        result.applied += receipt.applied
        result.conflicts.push(...receipt.conflicts)
      } catch (cause) {
        if (index === 0) throw cause
        result.conflicts.push({
          id: first.id,
          reason: apiErrorMessage(cause, '本批提交未确认；后续批次未提交，请刷新后重试。'),
        })
        break
      }
    }
    return result
  } finally {
    submitting.value = false
  }
}
async function createAndBind(creation: EntryCreation) {
  const { catalog, term, aliases, attributes = {}, relations = {}, reason, requestKey } = creation
  // Industry order and certificate validity are part of the existing review contract.
  const { validity_days, validity_months, ...extra } = attributes
  const links = { ...relations }
  const newTerm = { ...term, aliases: aliases?.length ? aliases : undefined }
  if (catalog === 'position') {
    newTerm.industryCodes = links.industry_json
    delete links.industry_json
  }
  if (catalog === 'certificate') {
    if (typeof validity_days === 'number') newTerm.validityDays = validity_days
    if (typeof validity_months === 'number') newTerm.validityMonths = validity_months
  }
  applied(
    await submitDecision({
      action: 'create',
      catalog,
      newTerm,
      attributes: extra,
      relations: links,
      requestKey,
      reason,
      items: [],
      selectedOnly: true,
      publishAlias: false,
    }),
  )
}

let ignoreAttempt: { payload: string; key: string } | undefined
async function submitIgnore() {
  const first = selectedRows.value[0]
  if (!first || !count.value || submitting.value) return
  const reason = ignoreReason.value.trim() || '人工审核'
  const payload = JSON.stringify([scopeKey.value, reason])
  if (ignoreAttempt?.payload !== payload) ignoreAttempt = { payload, key: newRequestKey() }
  try {
    applied(
      await submitDecision({
        action: 'ignore',
        catalog: first.catalog,
        items: [],
        reason,
        requestKey: ignoreAttempt.key,
        selectedOnly: true,
        publishAlias: false,
      }),
    )
  } catch (cause) {
    submitIssue.value = apiErrorMessage(cause, '提交未确认，请保留选择后重试。')
  }
}
function applied(receipt: MappingReceipt) {
  note.value =
    '已处理 ' +
    receipt.applied +
    ' 处。' +
    receipt.conflicts.map(row => '#' + row.id + ' ' + row.reason).join('；')
  closeAction()
  selection.value = []
  tick.value++
  emit('changed')
}
</script>
<template>
  <div class="kb-decision-workbench">
    <p v-if="note" class="kb-ok" role="status">{{ note }}</p>
    <div class="workbench-grid">
      <section class="kb-main ops-content-panel decision-list" :aria-busy="loading" aria-label="待决队列">
        <form class="kb-toolbar filters" @submit.prevent="search">
          <div class="ops-query">
            <div class="ops-view-switch" role="group" aria-label="列表视图">
              <button type="button" :aria-pressed="group" :disabled="submitting" @click="changeMode('term')">
                按词条
              </button>
              <button
                type="button"
                :aria-pressed="!group"
                :disabled="submitting"
                @click="changeMode('source')"
              >
                按来源
              </button>
            </div>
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
          </div>
          <select v-model="subjectType" aria-label="来源类型" :title="group ? '按来源筛选会切换到按来源' : undefined" :disabled="submitting">
            <option value="">全部来源</option>
            <option v-for="(name, key) in mappingSubjectLabels" :key="key" :value="key">{{ name }}</option>
          </select>
          <select v-model="reviewIssue" aria-label="待审原因" :title="group ? '按原因筛选会切换到按来源' : undefined" :disabled="submitting">
            <option value="">全部待审原因</option>
            <option v-for="(name, key) in issues" :key="key" :value="key">{{ name }}</option>
          </select>
          <button class="kb-primary" :disabled="loading || submitting">查询</button>
          <button v-if="linkedOccurrence || linkedCandidate" class="kb-link" type="button"
            :disabled="loading || submitting" @click="search">解除来源定位</button>
          <div class="decision-actions" role="group" aria-label="批量处理">
            <small aria-live="polite">
              <template v-if="selectedCatalog">{{ catalogs[selectedCatalog] }} · </template>
              已选 {{ selectedRows.length }} {{ group ? '组' : '处' }}
            </small>
            <button
              v-for="action in actions"
              :key="action.value"
              type="button"
              class="batch-action"
              :class="{ 'batch-action-main': action.value === 'bind' }"
              :disabled="!actionAllowed(action.value)"
              @click="openAction(action.value)"
            >
              <component :is="action.icon" aria-hidden="true" />
              {{ action.label }}
            </button>
          </div>
        </form>
        <p v-if="issue" class="kb-error" role="alert">
          {{ issue }} <button class="kb-link" @click="tick++">重试</button>
        </p>
        <RecordTable
          v-else :key="layoutId" :table-id="layoutId" label="待决词条列表"
          v-model:page="page" v-model:page-size="size" :total="rows?.total ?? 0"
          :columns="decisionColumns" :rows="decisionRows" leading-column
          :row-class="({ item }) => ({ selected: isSelected(item), 'row-selectable': canSelectRow(item) })"
          viewport-class="kb-scroll decision-rows" viewport-role="region" viewport-label="待决词条列表"
          table-class="kb-table decision-table" :busy="loading"
          empty="当前范围内没有待决词条。" header-only horizontal-table enforce-min-widths hide-empty hide-pagination
          @row-click="(_, event) => selectRowControl(event)"
        >
          <template #leading-header>
            <input
              type="checkbox" aria-label="全选当前页" :checked="allRowsSelected"
              :indeterminate.prop="selectedRows.length > 0 && !allRowsSelected"
              :disabled="loading || submitting || !eligibleOnPage.length || mixedPage || mentionSelected"
              :title="mixedPage ? '先选择一个知识库或勾选一条记录' : '全选本页同库记录'"
              @change="selectPage"
            />
          </template>
          <template #leading-cell="{ row: { item: row } }">
            <input
              v-if="selectable(row)" type="checkbox" data-row-select :aria-label="'选择 ' + row.original"
              :checked="isSelected(row)" :disabled="!canSelectRow(row)"
              :title="otherCatalog(row) ? '请按知识库分别处理' : undefined"
              @change="changeSelection(row)"
            />
          </template>
          <template #cell="{ row: { item: row }, column }">
            <template v-if="column === 'original'">
              <strong>{{ row.original }}</strong>
              <small>{{ catalogs[row.catalog] }} · {{ group ? issues[row.issue ?? ''] || '待核实' : row.field }}</small>
              <RouterLink
                v-if="row.path.startsWith('mention.')"
                class="kb-link"
                :to="{ name: 'knowledge-management', query: { catalog: row.catalog, state: '3', reference: row.path.slice(8) } }"
                @click.stop
              >审核技能候选</RouterLink>
            </template>
            <template v-else-if="column === 'reason'">{{ row.reason || issues[row.issue ?? ''] || '待核实' }}</template>
            <SourceTermDetails v-else-if="column === 'standard'" :row="row" compact />
            <template v-else-if="column === 'source'">
              {{ group ? (row.groupCount ?? row.count) + ' 处' : sourceDisplayName(row) }}
              <small v-if="group">{{ summarizeSourceKinds(row) }}</small>
            </template>
          </template>
          <template #viewport-footer>
            <p v-if="!rows?.list.length" class="kb-empty">
              {{ loading ? '加载中…' : '当前范围内没有待决词条。' }}
            </p>
          </template>
        </RecordTable>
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
    <EntryEditor
      v-if="inlineAction === 'create' && primary"
      :catalog="primary.catalog"
      :binding="{
        original: primary.original,
        count,
        qualifiers: primary.qualifiers ?? [],
        submit: createAndBind,
      }"
      @close="closeAction"
    />
    <MappingDecisionPanel
      v-else-if="inlineAction === 'bind' && primary"
      operations
      selected-only
      :items="representative"
      :scope-count="count"
      :scope-key="scopeKey"
      :binding-candidates="bindingCandidates"
      :submit-decision="submitDecision"
      @applied="applied"
      @close="closeAction"
    />
    <RecordDrawer
      v-else-if="inlineAction === 'ignore'"
      open
      class="record-detail kb-entry-drawer"
      title="确认忽略"
      :subtitle="primary && catalogs[primary.catalog] + '词库'"
      @close="closeAction"
    >
      <form
        :id="ignoreFormId"
        class="entry-form entry-sections"
        aria-label="当前词条决策"
        @submit.prevent="submitIgnore"
      >
        <section>
          <h3><Document aria-hidden="true" />处理范围</h3>
          <div class="decision-heading">
            <p class="scope-count">
              <strong>本次处理 {{ count }} 处</strong> ·
              {{ group ? '仅勾选词条组内的同词义来源' : '仅勾选的来源' }}
              <template v-if="excluded.length"> · 已排除 {{ excluded.length }} 处</template>
            </p>
            <button
              v-if="group && selectedRows.length === 1"
              class="kb-link"
              type="button"
              :aria-expanded="expanded"
              :disabled="submitting"
              @click="toggleExpansion"
            >
              {{ expanded ? '收起来源' : '核对来源' }}
            </button>
          </div>
          <ul class="selected-scopes" aria-label="将处理的词条和来源">
            <li v-for="row in selectedRows" :key="rowKey(row)">
              <span>{{ catalogs[row.catalog] }} · {{ row.original }}</span
              ><small>{{ affected(row) }} 处</small>
            </li>
          </ul>
        </section>
        <div v-if="expanded && primary && selectedRows.length === 1" class="decision-evidence-area">
          <button
            class="kb-link"
            type="button"
            :disabled="submitting"
            @click="emit('catalogTerm', primary.original)"
          >
            查看本库同名词
          </button>
          <p v-if="detailIssue" class="kb-error" role="alert">{{ detailIssue }}</p>
          <p v-else-if="detailLoading" class="selection-message" role="status">正在读取脱敏来源…</p>
          <ul v-if="visibleEvidence.length" class="workbench-evidence" aria-label="脱敏来源">
            <li v-for="row in visibleEvidence" :key="row.id">
              <label>
                <input
                  type="checkbox"
                  :checked="!excluded.includes(row.id)"
                  :disabled="submitting"
                  :aria-label="'包含来源 ' + row.id"
                  @change="toggle(row.id)"
                />
                <span
                  ><strong
                    >{{ sourceDisplayName(row)
                    }}<template v-if="row.field"> · {{ row.field }}</template></strong
                  >
                  <small>{{ row.context || row.original }}</small>
                  <small v-if="row.qualifiers?.length"
                    >适用限定：{{
                      row.qualifiers
                        .map(value => (row.catalog === 'skill' ? showValue('skill_kind', value) : value))
                        .join(' / ')
                    }}</small
                  >
                </span>
              </label>
            </li>
          </ul>
          <div v-if="detailTotal > detailSize" class="detail-pager">
            <button
              class="kb-link"
              type="button"
              :disabled="detailPage <= 1 || detailLoading || submitting"
              @click="detailPage--"
            >
              上一页来源
            </button>
            <span>{{ detailPage }} / {{ Math.ceil(detailTotal / detailSize) }}</span>
            <button
              class="kb-link"
              type="button"
              :disabled="detailPage * detailSize >= detailTotal || detailLoading || submitting"
              @click="detailPage++"
            >
              下一页来源
            </button>
          </div>
        </div>

        <label class="form-field"
          ><span>忽略理由（可选）</span>
          <textarea v-model="ignoreReason" maxlength="1000" rows="2" :disabled="submitting" />
        </label>
        <p v-if="submitIssue" class="kb-error" role="alert">{{ submitIssue }}</p>
      </form>
      <template #footer>
        <button class="register-button" type="button" :disabled="submitting" @click="closeAction">
          取消
        </button>
        <button
          class="register-button primary"
          type="submit"
          :form="ignoreFormId"
          :disabled="!count || submitting || !!detailIssue || detailLoading"
        >
          {{ submitting ? '正在提交…' : '确认忽略 · ' + count + ' 处' }}
        </button>
      </template>
    </RecordDrawer>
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
.decision-actions {
  display: flex;
  align-items: center;
  flex-wrap: wrap;
  gap: 6px;
  margin-inline-start: auto;
}
.batch-action {
  display: inline-flex;
  align-items: center;
  justify-content: center;
  gap: 5px;
  min-height: 34px;
  padding: 0 10px;
  border: 1px solid var(--control-border);
  border-radius: 6px;
  background: var(--paper);
  color: var(--accent);
  font: inherit;
  font-weight: var(--font-weight-semibold);
  white-space: nowrap;
  cursor: pointer;
}
.batch-action svg {
  width: 14px;
  height: 14px;
}
.batch-action:not(:disabled):hover {
  border-color: var(--accent);
  background: var(--accent-soft);
}
.batch-action-main:not(:disabled) {
  background: var(--accent-soft);
  border-color: var(--accent);
}
.batch-action:disabled {
  background: var(--desk);
  border-color: var(--soft-rule);
  color: var(--quiet);
  font-weight: var(--font-weight-regular);
  opacity: 0.68;
  cursor: not-allowed;
}
.decision-actions small,
.selected-scopes small {
  color: var(--quiet);
  font-variant-numeric: tabular-nums;
}
.scope-count {
  margin: 10px 0;
}
.selected-scopes {
  list-style: none;
  padding: 0;
  margin: 6px 0 0;
  max-height: 10rem;
  overflow: auto;
}
.selected-scopes li {
  display: flex;
  gap: 8px;
  padding-block: 5px;
  justify-content: space-between;
}
.selected-scopes li {
  border-top: 1px solid var(--soft-rule);
}
.selected-scopes li:last-child {
  padding-block-end: 0;
}
.select-column input,
.workbench-evidence input {
  accent-color: var(--accent);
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
.decision-list :deep(.decision-rows) {
  flex: 1;
  min-height: 0;
  overflow: auto;
}
.decision-list > .kb-error { flex: 1; }
.decision-list :deep(.decision-table) { text-align: left; }
.decision-list :deep(.decision-table th) {
  position: sticky;
  top: 0;
  z-index: 1;
  background: var(--paper);
  text-align: left;
}
.decision-list :deep(.decision-table th:nth-child(n)) { width: auto; }
.decision-list :deep(.decision-table .select-column) {
  padding-inline: 0;
  text-align: center;
  white-space: nowrap;
}
.decision-list :deep(.decision-table .select-column input) { margin: 0; }
.decision-list :deep(.decision-table td.select-column) { padding-top: 13px; }
.decision-list :deep(.decision-table td) {
  white-space: normal;
  overflow-wrap: anywhere;
  vertical-align: top;
}
.decision-list :deep(.decision-table .kb-clamp),
.decision-evidence-area :deep(.kb-clamp) {
  display: block;
  overflow: visible;
  -webkit-line-clamp: unset;
}
.decision-list :deep(.decision-table td[data-column='source']) { font-variant-numeric: tabular-nums; }
.decision-list :deep(.decision-table tbody tr) { background: var(--paper); }
.decision-list :deep(.decision-table tbody .row-selectable) { cursor: pointer; }
.decision-list :deep(.decision-table tbody .row-selectable:hover),
.decision-list :deep(.decision-table tbody tr.selected) { background: var(--soft-rule); }
.decision-list :deep(.decision-table tbody tr.selected td[data-column='check']) {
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
