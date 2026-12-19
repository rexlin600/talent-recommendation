<script setup lang="ts">
import { selectRowControl } from './selectRow'
import { computed, ref, watch } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { Check, Close, Link, Plus, Search } from '@element-plus/icons-vue'
import {
  catalogs,
  decideCandidates,
  previewCandidateAction,
  type CandidateScopeFilters,
  directoryCode,
  languageTags,
  fields,
  origins,
  positionSourceNames,
  skillKinds,
  states,
  showValue,
  query,
  type Directory,
  type Reference,
  type SkillKind,
} from '../../api/knowledge'
import type { CatalogName, StandardTerm } from '../../api/mappings'
import { apiErrorMessage } from '../../api/client'
import RecordTable from '../../components/management/RecordTable.vue'
import RecordDrawer from '../../components/management/RecordDrawer.vue'
import DuplicatePairs from './DuplicatePairs.vue'
import { certificateValidity } from './entryLayout'
import EntryEditor from './EntryEditor.vue'
import DirectoryRelations from './DirectoryRelations.vue'
import DecisionConfirmation from './DecisionConfirmation.vue'
import CandidateMergePicker from './CandidateMergePicker.vue'
import KnowledgeDetail from './KnowledgeDetail.vue'
import KnowledgePagination from './KnowledgePagination.vue'
import { catalogIcons } from './catalogIcons'
import './knowledge.css'

const route = useRoute()
const router = useRouter()
const routeText = (value: unknown) => (typeof value === 'string' ? value : '')
function routeCatalog(value: unknown): CatalogName {
  return typeof value === 'string' && Object.hasOwn(catalogs, value) ? (value as CatalogName) : 'position'
}
function routeState(value: unknown) {
  const normalized = routeText(value)
  return ['1', '2', '3'].includes(normalized) ? normalized : ''
}
const cat = ref<CatalogName>(routeCatalog(route.query.catalog))
const reference = ref(routeText(route.query.reference))
const evidence = ref('')
const skillKind = ref<SkillKind | ''>('')
const skillTabs = ref<HTMLElement>()
const languageTag = ref('')
const q = ref(routeText(route.query.q)),
  word = ref(q.value),
  origin = ref(''),
  sourceFilter = ref(''),
  state = ref(routeState(route.query.state)),
  page = ref(1),
  tick = ref(0)
const result = ref<Directory>(),
  busy = ref(false),
  error = ref(''),
  entry = ref<Reference>(),
  message = ref('')
watch(
  () => route.fullPath,
  () => {
    if (route.name !== 'knowledge-management') return
    const nextCatalog = routeCatalog(route.query.catalog)
    if (cat.value !== nextCatalog) {
      clearFilters(true)
      trail.value = []
      cat.value = nextCatalog
    }
    const nextState = routeState(route.query.state)
    const nextReference = routeText(route.query.reference)
    const nextWord = routeText(route.query.q)
    if (state.value !== nextState || reference.value !== nextReference || word.value !== nextWord) {
      state.value = nextState
      reference.value = nextReference
      q.value = word.value = nextWord
      page.value = 1
    }
  },
)
function persistView() {
  if (route.name !== 'knowledge-management') return
  void router.replace({
    name: 'knowledge-management',
    query: {
      ...route.query,
      catalog: cat.value,
      state: state.value || undefined,
      q: word.value || undefined,
      reference: reference.value || undefined,
    },
  })
}
const creating = ref<CatalogName>()
function created(v: Reference) {
  creating.value = undefined
  reset()
  tick.value++
  entry.value = v
}
const size = ref(10)
function currentFilters() {
  return {
    catalog: cat.value,
    keyword: word.value,
    state: state.value,
    origin: origin.value,
    sourceFilter: sourceFilter.value,
    kind: skillKind.value,
    languageTag: languageTag.value,
    page: page.value,
    size: size.value,
  }
}
const trail = ref<{ reference: string; label: string; previous: ReturnType<typeof currentFilters> }[]>([])
const parent = computed(() => trail.value.at(-1))
function showChildren(row: Directory['list'][number]) {
  trail.value.push({ reference: row.reference, label: row.label, previous: currentFilters() })
  cat.value = row.catalog
  clearFilters(true)
}
function goBack() {
  const previous = trail.value.pop()?.previous
  if (!previous) return
  cat.value = previous.catalog
  q.value = word.value = previous.keyword
  state.value = previous.state
  origin.value = previous.origin
  sourceFilter.value = previous.sourceFilter
  skillKind.value = previous.kind
  languageTag.value = previous.languageTag
  page.value = previous.size === size.value ? previous.page : 1
}
const stateChoices = ['', '1', '2', '3'] as const
const stateCards = computed(() => {
  const counts = busy.value || error.value ? undefined : result.value?.stateCounts
  return stateChoices.map(value => ({
    value,
    label: value ? states[Number(value)] : '全部',
    count: value
      ? counts?.[value]
      : counts && Object.values(counts).reduce((total, count) => total + count, 0),
  }))
})
function selectState(value: (typeof stateChoices)[number]) {
  if (state.value !== value) reference.value = ''
  state.value = value
  if (value !== '3') evidence.value = ''
  page.value = 1
  persistView()
}
const pages = computed(() => Math.max(1, Math.ceil((result.value?.total || 0) / size.value)))
const sidebarCounts = computed(() => (busy.value || error.value ? undefined : result.value?.catalogs))
const sidebarTotal = computed(() =>
  sidebarCounts.value
    ? Object.values(sidebarCounts.value).reduce((total, count) => total + count, 0)
    : undefined,
)
const skillFilters = computed(() => {
  const counts = result.value?.skillKindCounts
  const total = counts && Object.values(counts).reduce((sum, value) => sum + value, 0)
  return [
    { kind: '' as const, label: '全部', count: total },
    ...Object.entries(skillKinds).map(([kind, label]) => ({
      kind: kind as SkillKind,
      label,
      count: counts ? (counts[kind] ?? 0) : undefined,
    })),
  ]
})
function selectKind(kind: SkillKind | '') {
  skillKind.value = kind
  page.value = 1
}
function moveSkillTab(event: KeyboardEvent) {
  const choices = skillFilters.value
  const index = choices.findIndex(item => item.kind === skillKind.value)
  let next: number
  switch (event.key) {
    case 'ArrowLeft':
      next = (index + choices.length - 1) % choices.length
      break
    case 'ArrowRight':
      next = (index + 1) % choices.length
      break
    case 'Home':
      next = 0
      break
    case 'End':
      next = choices.length - 1
      break
    default:
      return
  }
  event.preventDefault()
  selectKind(choices[next]!.kind)
  skillTabs.value?.querySelectorAll<HTMLButtonElement>('[role=tab]')[next]?.focus()
}
function select(value: CatalogName) {
  if (cat.value === value) return
  trail.value = []
  clearFilters(true)
  cat.value = value
  persistView()
}
function search() {
  reference.value = ''
  word.value = q.value.trim()
  page.value = 1
  tick.value++
  persistView()
}
function reset() {
  trail.value = []
  clearFilters()
  persistView()
}
function clearFilters(keepState = false) {
  q.value = word.value = origin.value = sourceFilter.value = evidence.value = reference.value = ''
  if (!keepState) state.value = ''
  skillKind.value = ''
  languageTag.value = ''
  page.value = 1
}
function clearReference() {
  reference.value = ''
  page.value = 1
  persistView()
}
const attributeTitles: Partial<Record<CatalogName, string>> = { region: '行政区划级别' }
const regionLevelLabels: Record<number, string> = { 1: '省级', 2: '市级', 3: '区级' }
const catalogColumns = computed(() => {
  const kind = cat.value
  const description = kind === 'skill' || kind === 'industry' || kind === 'certificate' || kind === 'language'
  const company = kind === 'company'
  return {
    description,
    company,
    generic: !company && kind !== 'language' && kind !== 'position' && !description,
  }
})
function attributes(row: Directory['list'][number]) {
  if (row.catalog === 'skill') return [showValue('skill_kind', row.fields.skill_kind)]
  if (row.catalog === 'region') return [regionLevelLabels[Number(row.fields.level_no)] || '—']
  if (row.catalog === 'school') {
    const { country_code, province_code, city_code, qs_rank, qs_year } = row.fields
    const location = [country_code, province_code, city_code].filter(Boolean).join(' / ')
    const qs = qs_rank ? 'QS ' + (qs_year ? qs_year + ' · ' : '') + qs_rank : ''
    return [location, qs]
  }
  if (['position', 'industry', 'company', 'language'].includes(row.catalog)) return []
  return Object.entries(row.fields)
    .filter(([k]) => !['concept_code', 'school_code', 'source', 'main_business', 'school_json'].includes(k))
    .slice(0, 2)
    .map(([k, v]) => (fields[k] || k) + ' ' + showValue(k, v))
}
function displayCode(row: Directory['list'][number]) {
  if (row.catalog !== 'company') return directoryCode(row)
  const credit = row.fields.unified_code
  return typeof credit === 'string' && credit.trim() ? credit : '—'
}
function directoryDescription(row: Directory['list'][number]) {
  if (row.fields.description) return String(row.fields.description)
  if (row.catalog !== 'certificate') return '—'
  const use = row.fields.usage_scope
  return use ? '适用范围：' + showValue('usage_scope', use) : '—'
}
const rows = computed(() =>
  result.value?.list.map(row => {
    const [primary, secondary] = attributes(row)
    return { row, primary, secondary }
  }),
)
function column(key: string, label: string, width: number, minWidth: number, grow = false) {
  return { key, label, width, minWidth, grow }
}
const directoryColumns = computed(() => {
  const kind = cat.value
  if (kind === 'school')
    return [
      column('term', '标准词条 / 编码', 210, 140),
      column('aliases', '别名', 155, 100),
      column('attributes', '属性', 152, 100),
      column('school_category', '院校类别', 130, 95),
      column('school_level', '办学层次', 130, 95),
      column('is_985', '是否 985', 102, 80),
      column('is_211', '是否 211', 102, 80),
      column('is_double', '是否双一流', 110, 92),
      column('source', '词条来源', 135, 100),
      column('state', '状态', 96, 80),
    ]
  if (kind === 'major')
    return [
      column('term', '标准词条 / 编码', 210, 140),
      column('aliases', '别名', 155, 100),
      column('attributes', '属性', 152, 100),
      column('relations', '词条关系', 380, 300, true),
      column('source', '词条来源', 135, 100),
      column('state', '状态', 96, 80),
    ]
  const { description, company, generic } = catalogColumns.value
  const positions = kind === 'position'
  const region = kind === 'region'
  const standalone = positions || description
  return [
    column(
      'term',
      positions ? '标准词条' : company ? '企业名称 / 统一社会信用代码' : '标准词条 / 编码',
      company ? 260 : 210,
      company ? 175 : 140,
    ),
    ...(kind === 'certificate'
      ? [
          column('certificate_identity', '证书类型 / 颁发机构', 210, 140),
          column('certificate_validity', '有效期', 120, 90),
        ]
      : []),
    ...(generic ? [column('attributes', (kind && attributeTitles[kind]) || '属性', 152, 100)] : []),
    ...(region
      ? [
          column('province', '省', 144, 100),
          column('city', '市', 144, 100),
          column('district', '区', 144, 100),
        ]
      : []),
    column('aliases', '别名', 155, 100),
    ...(kind === 'skill' ? [column('skill_kind', '技能子类', 110, 90)] : []),
    ...(kind === 'language' ? [column('language_tag', '语种', 130, 90)] : []),
    column('relations', '词条关系', 380, 300, true),
    ...(standalone || company ? [column('source', '词条来源', 135, 100)] : []),
    column(
      'state',
      standalone || company || region ? '状态' : generic ? '状态与来源' : '词条来源 / 状态',
      positions ? 94 : 128,
      85,
    ),
    ...(standalone ? [column('description', '描述', 300, 180, true)] : []),
    ...(company ? [column('business', '主营业务', 282, 165, true)] : []),
    ...(!standalone && !company && !region ? [column('updated', '更新时间', 135, 110)] : []),
  ]
})
const tableId = computed(
  () =>
    'knowledge-' +
    (cat.value === 'school' ? 'school-v3' : cat.value === 'major' ? 'major-v2' : cat.value || 'all'),
)
const tableLabel = computed(() => (cat.value ? catalogs[cat.value] + '词条' : '全部知识库词条'))
const tableRows = computed(() =>
  (rows.value ?? [])
    .filter(
      item =>
        (!cat.value || item.row.catalog === cat.value) &&
        (!state.value || String(item.row.state) === state.value),
    )
    .map(item => ({ ...item, id: item.row.catalog + ':' + item.row.reference })),
)
type ReviewAction = 'approve' | 'reject' | 'merge' | 'enable' | 'disable'
const candidateMode = computed(() => state.value === '3')
const lifecycleAction = computed(() =>
  state.value === '1' ? 'disable' : state.value === '2' ? 'enable' : undefined,
)
const selectionMode = computed(() => candidateMode.value || !!lifecycleAction.value)
const selected = ref<string[]>([])
const allSelected = ref(false)
const selectionRows = computed(() =>
  tableRows.value.filter(item => selected.value.includes(item.row.reference)),
)
const currentRefs = computed(() => tableRows.value.map(item => item.row.reference))
const selectedPage = computed(
  () =>
    currentRefs.value.length > 0 &&
    (allSelected.value || selectionRows.value.length === currentRefs.value.length),
)
const selectedCount = computed(() =>
  allSelected.value ? (result.value?.total ?? 0) : selectionRows.value.length,
)
const canMerge = computed(() => !allSelected.value && selectionRows.value.length === 1)
type ExplicitReview = {
  catalog: CatalogName
  action: ReviewAction
  state: string
  total: number
  references: string[]
  revisions?: Record<string, number>
  kind?: string
}
type SnapshotReview = {
  catalog: CatalogName
  action: Exclude<ReviewAction, 'merge'>
  state: string
  total: number
  token: string
}
const review = ref<ExplicitReview | SnapshotReview>()
const reviewTarget = ref<StandardTerm>()
const reviewBusy = ref(false)
const previewing = ref(false)
const selectionLabel = computed(() =>
  previewing.value
    ? '核对范围中…'
    : (allSelected.value ? '已全选 ' : '已选 ') + selectedCount.value.toLocaleString('zh-CN') + ' 条',
)
const reviewIssue = ref('')
let reviewContext = 0
const reviewLabels: Record<ReviewAction, string> = {
  approve: '采纳',
  reject: '停用',
  merge: '合并到现有',
  enable: '启用',
  disable: '停用',
}
function scopeFilters(): CandidateScopeFilters {
  return {
    parentCode: parent.value?.reference,
    skillKind: skillKind.value || undefined,
    languageTag: cat.value === 'language' ? languageTag.value || undefined : undefined,
    q: word.value || undefined,
    origin:
      candidateMode.value || !['position', 'industry', 'language', 'region'].includes(cat.value)
        ? origin.value || undefined
        : undefined,
    reference: reference.value || undefined,
    evidence: candidateMode.value ? evidence.value || undefined : undefined,
    source:
      cat.value === 'position' || cat.value === 'industry' ? sourceFilter.value || undefined : undefined,
  }
}
function resetReviewSelection() {
  reviewContext++
  selected.value = []
  allSelected.value = false
  review.value = undefined
  reviewTarget.value = undefined
  reviewIssue.value = ''
  previewing.value = false
}
watch(
  [cat, parent, skillKind, languageTag, word, origin, sourceFilter, state, tick, reference, evidence],
  resetReviewSelection,
  { flush: 'sync' },
)
watch(
  [page, size],
  () => {
    if (!allSelected.value) resetReviewSelection()
  },
  { flush: 'sync' },
)
function toggleAll() {
  if (!selectionMode.value || reviewBusy.value || previewing.value) return
  if (allSelected.value) resetReviewSelection()
  else if (!busy.value && result.value?.total) {
    selected.value = []
    reviewIssue.value = ''
    allSelected.value = true
  }
}
function toggleDirectoryRow(reference: string, checked: boolean) {
  if (
    busy.value ||
    reviewBusy.value ||
    !selectionMode.value ||
    allSelected.value ||
    !currentRefs.value.includes(reference)
  )
    return
  selected.value = checked
    ? [...new Set([...selected.value, reference])]
    : selected.value.filter(value => value !== reference)
}
async function beginReview(action: ReviewAction) {
  const picked = selectionRows.value
  if (busy.value || reviewBusy.value || previewing.value || !selectedCount.value) return
  if (action === 'enable' || action === 'disable') {
    if (action !== lifecycleAction.value) return
  } else if (!candidateMode.value || (action === 'merge' && !canMerge.value)) return
  reviewIssue.value = ''
  reviewTarget.value = undefined
  if (allSelected.value) {
    if (action === 'merge') return
    const context = reviewContext
    const catalog = cat.value
    const status = state.value
    previewing.value = true
    try {
      const { origin, source, ...filters } = scopeFilters()
      const result = await previewCandidateAction({
        catalog,
        action,
        state: Number(status),
        filters: {
          ...filters,
          origin: origin ? Number(origin) : undefined,
          source: source ? Number(source) : undefined,
        },
      })
      if (context !== reviewContext) return
      if (result.total === 0) {
        resetReviewSelection()
        message.value = '当前筛选范围内没有可处理的词条。'
        return
      }
      review.value = { catalog, action, state: status, total: result.total, token: result.token }
    } catch (e) {
      if (context === reviewContext) reviewIssue.value = apiErrorMessage(e, '核对全部筛选结果失败，请重试')
    } finally {
      if (context === reviewContext) previewing.value = false
    }
    return
  }
  review.value = {
    catalog: cat.value,
    action,
    state: state.value,
    total: picked.length,
    references: picked.map(item => item.row.reference),
    revisions: Object.fromEntries(picked.map(item => [item.row.reference, item.row.revision])),
    kind: cat.value === 'skill' ? String(picked[0]?.row.fields.skill_kind || '') : undefined,
  }
}
async function confirmReview() {
  const item = review.value
  if (!item || reviewBusy.value || (item.action === 'merge' && !reviewTarget.value)) return
  reviewBusy.value = true
  reviewIssue.value = ''
  const context = reviewContext
  try {
    const receipt = await decideCandidates(
      'token' in item
        ? { catalog: item.catalog, action: item.action, token: item.token }
        : {
            catalog: item.catalog,
            action: item.action,
            references: item.references,
            revisions: item.revisions,
            targetReference: reviewTarget.value?.reference,
          },
    )
    if (context === reviewContext) {
      const unapplied = receipt.skipped ?? receipt.conflicts.length
      message.value =
        '已' +
        reviewLabels[item.action] +
        ' ' +
        receipt.applied.toLocaleString('zh-CN') +
        ' 条词条' +
        (unapplied > 0 ? '，' + unapplied.toLocaleString('zh-CN') + ' 条未处理' : '') +
        '；未改变业务来源。'
      if (unapplied > 0 && (item.action === 'enable' || item.action === 'disable')) {
        const reasons = [...new Set(receipt.conflicts.map(conflict => conflict.reason))]
        if (reasons.length) message.value += '未处理原因：' + reasons.join('；') + '。'
      }
      review.value = undefined
      selected.value = []
    }
    tick.value++
  } catch (e) {
    if (context === reviewContext) reviewIssue.value = apiErrorMessage(e, '审核操作失败，请重试')
  } finally {
    reviewBusy.value = false
  }
}
watch(
  [
    cat,
    parent,
    skillKind,
    languageTag,
    word,
    origin,
    sourceFilter,
    state,
    page,
    size,
    tick,
    reference,
    evidence,
  ],
  async (_, __, cleanup) => {
    const controller = new AbortController()
    cleanup(() => controller.abort())
    busy.value = true
    error.value = ''
    try {
      const res = await query<Directory>(
        '/directory',
        {
          catalog: cat.value,
          ...scopeFilters(),
          state: state.value,
          pageNo: page.value,
          pageSize: size.value,
        },
        controller.signal,
      )
      if (!controller.signal.aborted) {
        result.value = res
        page.value = Math.min(page.value, pages.value)
      }
    } catch (e) {
      if (!controller.signal.aborted) error.value = apiErrorMessage(e, '词库加载失败')
    } finally {
      if (!controller.signal.aborted) busy.value = false
    }
  },
  { immediate: true },
)
function closePairs() {
  void router.replace({ name: 'knowledge-management', query: { ...route.query, panel: undefined } })
}
function closeDetail() {
  entry.value = undefined
}
function saved(text: string) {
  message.value = text
  tick.value++
}
</script>

<template>
  <section class="knowledge-home">
    <header class="kb-title">
      <h1><component :is="catalogIcons.all" />知识库管理</h1>
      <RouterLink class="kb-link" :to="{ name: 'knowledge' }">前往知识库运营 →</RouterLink>
    </header>
    <div class="directory-status-cards" role="group" aria-label="按启用状态筛选">
      <button
        v-for="card in stateCards"
        :key="card.value"
        type="button"
        :aria-label="card.label"
        :aria-description="
          card.count == null ? '词条数量暂不可用' : card.count.toLocaleString('zh-CN') + ' 条词条'
        "
        :aria-pressed="state === card.value"
        @click="selectState(card.value)"
      >
        <span>{{ card.label }}</span>
        <strong>{{ card.count?.toLocaleString('zh-CN') ?? '—' }}</strong>
        <small>条</small>
      </button>
    </div>
    <p v-if="message" class="kb-ok" role="status">{{ message }}</p>
    <div class="kb-register">
      <aside class="kb-tree" aria-label="知识库分类" :aria-busy="busy">
        <div class="directory-catalog-total">
          <component :is="catalogIcons.all" aria-hidden="true" />全部知识库
          <span class="catalog-count">{{ sidebarTotal?.toLocaleString('zh-CN') ?? '—' }}</span>
        </div>
        <button
          v-for="(label, k) in catalogs"
          :key="k"
          :aria-pressed="cat === k"
          :aria-label="label"
          @click="select(k)"
        >
          <component :is="catalogIcons[k]" />{{ label }}
          <span class="catalog-count">{{ sidebarCounts?.[k]?.toLocaleString('zh-CN') ?? '—' }}</span>
        </button>
      </aside>
      <div class="kb-main directory-panel">
        <form class="kb-toolbar" :class="{ 'candidate-toolbar': selectionMode }" @submit.prevent="search">
          <div class="directory-query-controls">
            <label class="kb-search"
              ><Search /><input
                v-model="q"
                type="search"
                aria-label="搜索知识库"
                :placeholder="cat ? '搜索' + catalogs[cat] + '名称、别名或编码' : '跨库搜索名称、别名或编码'"
            /></label>
            <select
              :value="state"
              aria-label="词条状态"
              @change="
                selectState(($event.target as HTMLSelectElement).value as (typeof stateChoices)[number])
              "
            >
              <option value="">全部状态</option>
              <option v-for="n in [1, 2, 3]" :key="n" :value="String(n)">{{ states[n] }}</option>
            </select>
            <select
              v-if="cat === 'position' || cat === 'industry'"
              v-model="sourceFilter"
              :aria-label="cat === 'industry' ? '行业来源' : '职位来源'"
              @change="page = 1"
            >
              <option value="">{{ cat === 'industry' ? '全部行业来源' : '全部职位来源' }}</option>
              <option v-for="(name, code) in positionSourceNames" :key="code" :value="String(code)">
                {{ name }}
              </option>
            </select>
            <select
              v-else-if="cat === 'language'"
              v-model="languageTag"
              aria-label="语种筛选"
              @change="page = 1"
            >
              <option value="">全部语种</option>
              <option v-for="tag in languageTags" :key="tag" :value="tag">{{ tag }}</option>
            </select>
            <select
              v-if="candidateMode || !['position', 'industry', 'language', 'region'].includes(cat)"
              v-model="origin"
              aria-label="知识来源"
              @change="page = 1"
            >
              <option value="">全部来源</option>
              <option v-for="n in [1, 2, 3, 4]" :key="n" :value="String(n)">{{ origins[n] }}</option>
            </select>
            <select v-if="candidateMode" v-model="evidence" aria-label="候选原文" @change="page = 1">
              <option value="">所有原文状态</option>
              <option value="present">有业务原文</option>
              <option value="missing">暂无业务原文</option>
            </select>
            <button class="kb-primary">查询</button
            ><button type="button" class="kb-link" @click="reset">重置</button>
          </div>
          <div class="directory-toolbar-actions" v-if="selectionMode || (cat && cat !== 'region')">
            <div v-if="candidateMode" class="candidate-batch-bar" role="group" aria-label="待确认词条审核">
              <span class="candidate-pick-count" aria-live="polite">{{ selectionLabel }}</span>
              <button
                type="button"
                class="kb-link candidate-select-all"
                :aria-pressed="allSelected"
                :disabled="busy || reviewBusy || previewing || !result?.total"
                @click="toggleAll"
              >
                {{ allSelected ? '取消全选' : '全选' }}
              </button>
              <button
                type="button"
                class="candidate-action"
                :disabled="!selectedCount || busy || reviewBusy || previewing"
                @click="beginReview('approve')"
              >
                <Check aria-hidden="true" />采纳
              </button>
              <button
                type="button"
                class="candidate-action"
                :disabled="!selectedCount || busy || reviewBusy || previewing"
                @click="beginReview('reject')"
              >
                <Close aria-hidden="true" />停用
              </button>
              <button
                type="button"
                class="candidate-action"
                :disabled="!canMerge || busy || reviewBusy || previewing"
                @click="beginReview('merge')"
              >
                <Link aria-hidden="true" />合并到现有
              </button>
            </div>
            <div
              v-else-if="lifecycleAction"
              class="candidate-batch-bar"
              role="group"
              aria-label="词条状态操作"
            >
              <span class="candidate-pick-count" aria-live="polite">{{ selectionLabel }}</span>
              <button
                type="button"
                class="kb-link candidate-select-all"
                :aria-pressed="allSelected"
                :disabled="busy || reviewBusy || previewing || !result?.total"
                @click="toggleAll"
              >
                {{ allSelected ? '取消全选' : '全选' }}
              </button>
              <button
                type="button"
                class="candidate-action"
                :disabled="!selectedCount || busy || reviewBusy || previewing"
                @click="beginReview(lifecycleAction)"
              >
                <Close v-if="lifecycleAction === 'disable'" aria-hidden="true" />
                <Check v-else aria-hidden="true" />{{ reviewLabels[lifecycleAction] }}
              </button>
            </div>
            <button
              v-if="cat && cat !== 'region'"
              class="kb-primary directory-add"
              type="button"
              @click="creating = cat"
            >
              <Plus aria-hidden="true" />新增{{ catalogs[cat] }}
            </button>
          </div>
        </form>
        <div v-if="parent" class="parent-filter">
          <button type="button" class="kb-link" @click="goBack">‹ 返回上一级</button>
          <span
            >直接从属于 <strong>{{ parent.label }}</strong> 的词条</span
          >
        </div>
        <div v-if="cat === 'skill'" class="skill-filter-bar">
          <div
            ref="skillTabs"
            class="skill-filters"
            role="tablist"
            aria-label="技能类型"
            @keydown="moveSkillTab"
          >
            <button
              v-for="{ kind, label, count } in skillFilters"
              :key="kind"
              type="button"
              role="tab"
              :id="'skill-tab-' + (kind || 'all')"
              :aria-selected="skillKind === kind"
              aria-controls="skill-directory"
              :tabindex="skillKind === kind ? 0 : -1"
              @click="selectKind(kind)"
            >
              <span>{{ label }}</span>
              <small v-if="count != null" class="skill-filter-count">{{
                count.toLocaleString('zh-CN')
              }}</small>
            </button>
          </div>
        </div>
        <div v-if="reference" class="parent-filter">
          <span
            >已定位候选：<strong>{{ reference }}</strong></span
          >
          <button type="button" class="kb-link" @click="clearReference">解除定位</button>
        </div>
        <p v-if="reviewIssue && !review" class="kb-error" role="alert">{{ reviewIssue }}</p>
        <div v-if="error" role="alert" class="kb-error">
          {{ error }} <button class="kb-link" @click="tick++">重新加载</button>
        </div>
        <div
          v-else
          class="directory-records"
          :id="cat === 'skill' ? 'skill-directory' : undefined"
          :role="cat === 'skill' ? 'tabpanel' : 'region'"
          :aria-labelledby="cat === 'skill' ? 'skill-tab-' + (skillKind || 'all') : undefined"
          :aria-label="cat === 'skill' ? undefined : '知识库词条列表'"
          :aria-busy="busy"
        >
          <RecordTable
            :key="tableId"
            v-model:page="page"
            v-model:page-size="size"
            :table-id="tableId"
            :label="tableLabel"
            :columns="directoryColumns"
            :rows="tableRows"
            :row-class="
              ({ row }) => ({
                'candidate-selected': selectionMode && (allSelected || selected.includes(row.reference)),
              })
            "
            @row-click="(_, event) => selectRowControl(event)"
            leading-column
            :total="result?.total ?? 0"
            :busy="busy"
            header-only
            horizontal-table
            enforce-min-widths
            empty="没有匹配的词条，请调整筛选条件。"
          >
            <template v-if="selectionMode" #leading-header>
              <input
                type="checkbox"
                aria-label="选择当前页"
                :checked="selectedPage"
                :title="allSelected ? '已全选跨页结果，请先取消全选' : undefined"
                :indeterminate.prop="selectionRows.length > 0 && !selectedPage"
                :disabled="busy || reviewBusy || previewing || allSelected || !currentRefs.length"
                @change="selected = ($event.target as HTMLInputElement).checked ? [...currentRefs] : []"
              />
            </template>
            <template v-if="selectionMode" #leading-cell="{ row: { row } }">
              <input
                type="checkbox"
                data-row-select
                :aria-label="'选择 ' + row.label"
                :checked="allSelected || selected.includes(row.reference)"
                :disabled="busy || reviewBusy || previewing || allSelected"
                @change="toggleDirectoryRow(row.reference, ($event.target as HTMLInputElement).checked)"
              />
            </template>
            <template #cell="{ row: { row, primary, secondary }, column }">
              <template v-if="column === 'term'">
                <button
                  type="button"
                  class="kb-link kb-name"
                  :class="{ 'candidate-name': candidateMode }"
                  @click="entry = { catalog: row.catalog, reference: row.reference }"
                >
                  {{ row.label }}
                </button>
                <small class="entry-code" :title="displayCode(row)"
                  >{{ cat ? '' : catalogs[row.catalog] + ' · ' }}{{ displayCode(row) }}</small
                >
                <span
                  v-if="cat !== 'position' && !catalogColumns.description && row.fields.description"
                  class="kb-clamp"
                >
                  {{ row.fields.description }}
                </span>
              </template>
              <template v-else-if="column === 'certificate_identity'">
                <span>{{
                  row.fields.certificate_type
                    ? showValue('certificate_type', row.fields.certificate_type)
                    : '—'
                }}</span>
                <small>{{ row.fields.issuer_name || '—' }}</small>
              </template>
              <template v-else-if="column === 'certificate_validity'">{{
                certificateValidity(row)
              }}</template>
              <template v-else-if="column === 'attributes'">
                <span>{{ primary || '—' }}</span
                ><small v-if="secondary">{{ secondary }}</small>
              </template>
              <template v-else-if="column === 'province' || column === 'city' || column === 'district'">
                <span>{{ row.fields[column + '_name'] || '—' }}</span>
                <small v-if="row.fields[column + '_code']" class="entry-code">{{
                  row.fields[column + '_code']
                }}</small>
              </template>
              <template v-else-if="column === 'aliases'">
                <span class="kb-clamp" :title="row.aliases.join('、')">{{
                  row.aliases.join('、') || '—'
                }}</span>
                <small v-if="Array.isArray(row.fields.search_aliases)"
                  >检索别名：{{ row.fields.search_aliases.join('、') }}</small
                >
              </template>
              <template v-else-if="column === 'skill_kind'">{{ primary || '—' }}</template>
              <template v-else-if="column === 'language_tag'">
                <span v-if="row.fields.language_tag" class="skill-kind">{{ row.fields.language_tag }}</span>
                <span v-else>—</span>
                <small v-if="Number(row.fields.lookup_only) === 1">仅供检索</small>
              </template>
              <template v-else-if="column === 'relations'">
                <DirectoryRelations
                  :row="row"
                  :preview-size="4"
                  @open="entry = $event"
                  @children="showChildren(row)"
                />
              </template>
              <template v-else-if="column === 'source'">
                <span
                  v-if="
                    cat === 'skill' ||
                    cat === 'company' ||
                    cat === 'certificate' ||
                    cat === 'language' ||
                    cat === 'school' ||
                    cat === 'major'
                  "
                  >{{ origins[row.origin] || '—' }}</span
                >
                <span v-else-if="row.fields.source != null">
                  {{ positionSourceNames[Number(row.fields.source)] || '未知来源' }}
                </span>
                <span v-else>—</span>
              </template>
              <template v-else-if="column === 'state'">
                <template
                  v-if="
                    cat === 'position' ||
                    catalogColumns.description ||
                    catalogColumns.company ||
                    catalogColumns.generic
                  "
                >
                  <span :class="'kb-state state-' + row.state">{{ states[row.state] || '—' }}</span>
                  <small
                    v-if="
                      cat !== 'position' &&
                      cat !== 'region' &&
                      cat !== 'school' &&
                      cat !== 'major' &&
                      !catalogColumns.description &&
                      !catalogColumns.company
                    "
                    >{{ origins[row.origin] }}</small
                  >
                </template>
                <template v-else>
                  <span>{{ origins[row.origin] || '—' }}</span>
                  <small :class="'kb-state state-' + row.state">{{ states[row.state] }}</small>
                </template>
              </template>
              <template v-else-if="column === 'school_category' || column === 'school_level'">
                {{ row.fields[column] || '—' }}
              </template>
              <template v-else-if="column === 'is_985' || column === 'is_211' || column === 'is_double'">
                {{ row.fields[column] === 1 ? '是' : row.fields[column] === 0 ? '否' : '—' }}
              </template>
              <template v-else-if="column === 'description'">{{ directoryDescription(row) }}</template>
              <template v-else-if="column === 'business'">{{ row.fields.main_business || '—' }}</template>
              <template v-else-if="column === 'updated'">
                {{ row.updatedAt.slice(0, 10) }}<small>{{ row.updatedAt.slice(11) }}</small>
              </template>
            </template>
            <template #pagination>
              <KnowledgePagination
                v-model:page="page"
                v-model:size="size"
                :pages="pages"
                :total="result?.total ?? 0"
                :busy="busy"
              />
            </template>
          </RecordTable>
        </div>
      </div>
    </div>
    <DecisionConfirmation
      v-if="review"
      :title="reviewLabels[review.action] + '词条'"
      :subtitle="catalogs[review.catalog] + ' · ' + states[Number(review.state)]"
      :confirm-label="'确认' + reviewLabels[review.action]"
      :busy="reviewBusy"
      :confirm-disabled="review.action === 'merge' && !reviewTarget"
      @close="review = undefined"
      @confirm="confirmReview"
    >
      <p>
        <strong
          >{{ 'token' in review ? '当前筛选全部结果（跨页）' : '当前页所选' }} ·
          {{ review.total.toLocaleString('zh-CN') }} 条</strong
        >
      </p>
      <p v-if="'token' in review">仅处理本次核对时匹配的词条，不包含核对后新增的记录。</p>
      <p>只更新知识库词条，不改变任何业务来源的归一状态。</p>
      <template #settings>
        <CandidateMergePicker
          v-if="review.action === 'merge' && 'references' in review"
          v-model="reviewTarget"
          :catalog="review.catalog"
          :qualifier="review.kind"
          :exclude="review.references[0]"
          :busy="reviewBusy"
        />
        <p v-if="reviewIssue" class="kb-error" role="alert">{{ reviewIssue }}</p>
      </template>
    </DecisionConfirmation>
    <RecordDrawer
      v-if="route.query.panel === 'pairs'"
      open
      title="同库词条复核"
      :subtitle="catalogs[cat]"
      expandable
      @close="closePairs"
    >
      <DuplicatePairs :key="cat" :catalog="cat" @open="entry = $event" />
    </RecordDrawer>
    <EntryEditor v-if="creating" :catalog="creating" @created="created" @close="creating = undefined" />
    <KnowledgeDetail v-if="entry" :term="entry" @close="closeDetail" @saved="saved" />
  </section>
</template>

<style scoped>
.directory-query-controls,
.directory-toolbar-actions {
  display: contents;
}
.candidate-toolbar .directory-query-controls {
  display: flex;
  flex: 1 1 540px;
  flex-wrap: wrap;
  align-items: center;
  min-width: 0;
  gap: 8px;
}
.candidate-toolbar .directory-query-controls .kb-search {
  flex: 1 1 120px;
  min-width: min(120px, 100%);
}
@media (min-width: 1450px) {
  .candidate-toolbar .directory-query-controls {
    flex-wrap: nowrap;
  }
  .candidate-toolbar .directory-query-controls .kb-search {
    min-width: min(80px, 100%);
  }
  .candidate-toolbar .directory-query-controls select {
    max-width: 112px;
  }
  .candidate-toolbar .directory-query-controls button {
    flex: none;
    white-space: nowrap;
  }
}
.candidate-toolbar .directory-toolbar-actions,
.candidate-batch-bar {
  display: flex;
  flex-wrap: wrap;
  align-items: center;
  justify-content: flex-end;
  gap: 6px;
}
.candidate-toolbar .directory-toolbar-actions {
  margin-inline-start: auto;
  align-self: flex-start;
}
.candidate-pick-count,
.candidate-select-all {
  font-size: var(--font-size-caption);
  white-space: nowrap;
}
.candidate-pick-count {
  color: var(--quiet);
  font-variant-numeric: tabular-nums;
}
.candidate-select-all {
  font-weight: var(--font-weight-regular);
}
.candidate-select-all:disabled {
  text-decoration: none;
}
.candidate-action {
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
.candidate-action svg {
  width: 14px;
  height: 14px;
}
.candidate-action:not(:disabled):is(:hover, [aria-pressed='true']) {
  border-color: var(--accent);
  background: var(--accent-soft);
}
.candidate-action:disabled {
  background: var(--desk);
  border-color: var(--soft-rule);
  color: var(--quiet);
  font-weight: var(--font-weight-regular);
  opacity: 0.68;
  cursor: not-allowed;
}
.directory-records :deep(td.select-column) {
  padding-top: 5px;
  vertical-align: top;
}
:deep(tr.candidate-selected td),
:deep(tr:has(input[data-row-select]:enabled):hover td) {
  background: var(--accent-soft);
}
.candidate-name {
  max-width: 100%;
  white-space: normal;
  overflow-wrap: anywhere;
  font-weight: var(--font-weight-bold);
  line-height: var(--line-height-compact);
}

.directory-catalog-total {
  display: flex;
  align-items: center;
  gap: 8px;
  min-block-size: 40px;
  padding-inline: 10px;
  margin-block-end: 6px;
  border-block-end: 1px solid var(--soft-rule);
  color: var(--quiet);
  white-space: nowrap;
}
.directory-catalog-total svg {
  inline-size: 16px;
  block-size: 16px;
  flex: none;
}
.directory-catalog-total .catalog-count {
  margin-inline-start: auto;
  font-size: var(--font-size-meta);
  font-variant-numeric: tabular-nums;
}
@media (max-width: 880px) {
  .directory-catalog-total {
    flex: none;
    margin-block-end: 0;
    border-block-end: 0;
  }
}
.directory-status-cards {
  display: grid;
  grid-template-columns: repeat(4, minmax(0, 1fr));
  gap: 12px;
  margin-bottom: 16px;
}
@media (max-width: 600px) {
  .directory-status-cards {
    grid-template-columns: repeat(2, minmax(0, 1fr));
  }
}
.directory-status-cards button {
  display: grid;
  grid-template-columns: max-content minmax(0, 1fr);
  align-content: center;
  align-items: baseline;
  min-height: 78px;
  gap: 4px 7px;
  padding: 10px clamp(8px, 1.25vw, 16px);
  border: 1px solid var(--rule);
  border-radius: 8px;
  background: var(--paper);
  color: var(--ink);
  text-align: left;
  cursor: pointer;
}
.directory-status-cards button:hover,
.directory-status-cards button[aria-pressed='true'] {
  border-color: var(--accent);
}
.directory-status-cards button[aria-pressed='true'] {
  box-shadow: inset 3px 0 var(--accent);
  background: var(--accent-soft);
}
.directory-status-cards button > span {
  grid-column: 1 / -1;
  color: var(--quiet);
  font-weight: var(--font-weight-semibold);
}
.directory-status-cards button[aria-pressed='true'] > span {
  color: var(--accent);
}
.directory-status-cards strong {
  font-size: var(--font-size-metric);
  line-height: var(--line-height-compact);
  font-variant-numeric: tabular-nums;
}
.directory-status-cards small {
  color: var(--quiet);
}
.directory-panel {
  display: flex;
  flex-direction: column;
  min-width: 0;
  min-height: min(360px, calc(100dvh - 90px));
  max-height: max(350px, calc(100dvh - 199px));
}
.directory-add {
  display: inline-flex;
  align-items: center;
  gap: 6px;
  margin-inline-start: auto;
  white-space: nowrap;
}
.directory-panel > .kb-toolbar .kb-search {
  box-sizing: border-box;
  flex: 0 1 300px;
  min-width: 0;
  max-width: min(300px, 100%);
}
.directory-records {
  display: flex;
  flex-direction: column;
  flex: 1 1 auto;
  min-width: 0;
  min-height: 0;
}
.directory-records :deep(.register-overflow) {
  flex: 1 1 auto;
  min-height: 0;
  overflow: auto;
}
.directory-records :deep(.register-table th) {
  position: sticky;
  top: 0;
  z-index: 1;
  height: 36px;
  padding-block: 7px;
}
.directory-records :deep(td small) {
  display: block;
  color: var(--quiet);
}
.directory-records :deep(td) {
  overflow-wrap: anywhere;
}
.entry-code {
  white-space: nowrap;
  text-overflow: ellipsis;
  overflow: hidden;
}
.skill-kind {
  color: var(--candidate-purple);
  font-weight: var(--font-weight-semibold);
  font-size: var(--font-size-meta);
  white-space: nowrap;
}
.parent-filter {
  display: flex;
  gap: 16px;
  align-items: baseline;
  padding: 0 16px 8px;
  color: var(--quiet);
  overflow-wrap: anywhere;
}
.parent-filter button {
  flex: none;
}
.parent-filter strong {
  color: var(--ink);
}
.skill-filter-bar {
  display: flex;
  align-items: center;
  flex-wrap: wrap;
  justify-content: space-between;
  padding: 0 16px;
  gap: 0 16px;
}
.skill-filters {
  display: flex;
  flex-wrap: wrap;
  gap: 6px;
  padding-block: 4px 7px;
}
.skill-filters button {
  display: inline-flex;
  align-items: center;
  gap: 6px;
  min-height: 34px;
  padding: 5px 10px;
  border: 1px solid var(--rule);
  border-radius: 6px;
  background: var(--paper);
  color: var(--ink);
  font: inherit;
  cursor: pointer;
}
.skill-filters button:hover {
  border-color: var(--accent);
}
.skill-filters button[aria-selected='true'] {
  background: var(--accent-soft);
  border-color: var(--accent);
  color: var(--accent);
  font-weight: var(--font-weight-semibold);
}
.skill-filters button:focus-visible {
  outline: 2px solid var(--focus);
  outline-offset: 1px;
}
.skill-filter-count {
  padding: 1px 5px;
  background: var(--soft-rule);
  border-radius: 10px;
  color: var(--quiet);
  font-size: var(--font-size-meta);
  font-variant-numeric: tabular-nums;
}
.skill-filters button[aria-selected='true'] .skill-filter-count {
  background: var(--paper);
  color: inherit;
}
@media (max-width: 880px) {
  .directory-panel {
    max-height: max(480px, calc(100dvh - 175px));
  }
  .skill-filter-bar {
    padding-inline: 10px;
  }
  .skill-filters {
    flex-wrap: wrap;
    gap: 6px;
    margin-bottom: 5px;
  }
}
</style>
