<script setup lang="ts">
import { computed, nextTick, onBeforeUnmount, onMounted, ref, watch } from 'vue'
import { Download, List, Plus, StarFilled } from '@element-plus/icons-vue'
import { useRoute, useRouter } from 'vue-router'
import {
  resumeApi, resumeChannelLabels, resumeChannels, resumeErrorMessage, resumeStatusLabels,
  type BatchDetail, type IntakeReceipt, type ResumeItem, type ResumeList, type ResumeSearch, type ResumeStatus,
} from '../../api/resumes'
import { maskPhone } from '../../domain/recruitment'
import FilterBar from '../../components/management/FilterBar.vue'
import ResumeHistoryPreview from './ResumeHistoryPreview.vue'
import ManagementPage from '../../components/management/ManagementPage.vue'
import RecordStatus from '../../components/management/RecordStatus.vue'
import RecordTable from '../../components/management/RecordTable.vue'
import RecordTime from '../../components/management/RecordTime.vue'
import { initialRegisterPageSize, registerDateRange, type FilterField } from '../../components/management/useRegister'
import ResumeImport from './ResumeImport.vue'
import ResumeListIdentity from './ResumeListIdentity.vue'
import ResumeBatchPanel from './ResumeBatchPanel.vue'
import ResumeDetail from './ResumeDetail.vue'
import ResumeExportPanel from './ResumeExportPanel.vue'
import { formatResumePeriod, resumeConstructionPathLabel, resumeEducationLabel, resumeLocationLabel } from './resumePresentation'

const route = useRoute()
const router = useRouter()
const filter = ref<Record<string, string>>({})
const tab = ref('')
const page = ref(1)
const pageSize = ref(initialRegisterPageSize())
const selected = ref<string[]>([])
const result = ref<ResumeList>()
const busy = ref(true)
const error = ref('')
const panel = ref<'import' | 'exports' | ''>('')
const batchReceipt = ref<BatchDetail>()
const batchButton = ref<HTMLButtonElement>()
const batchPage = ref(1)
const batchFocus = ref('')
const batchMode = computed(() => typeof route.query.batch === 'string')
const batchId = computed(() => typeof route.query.batch === 'string' && route.query.batch !== 'list' ? route.query.batch : '')
const intakeButton = ref<HTMLButtonElement>()
const exportIds = ref<string[]>([])
const detailId = computed(() => typeof route.query.id === 'string' ? route.query.id : '')
const detailAction = computed(() => {
  const action = route.query.action
  return action === 'edit' || action === 'review' || action === 'source' ? action : undefined
})
const stateOptions = [1, 2, 3, 4, 5, 6] as const
const legacyStatusQueries = new Map<string, ResumeStatus>([['已解析', 3], ['标记无效', 6]])
const education = [1, 2, 3, 4, 5, 6].map(resumeEducationLabel)

const quick: FilterField[] = [
  { key: 'query', label: '搜索简历', type: 'search', placeholder: '姓名、手机号、任职公司、任职岗位', formatValue: value => /^[+()\d\s-]+$/.test(value) && value.replace(/\D/g, '').length >= 11 ? maskPhone(value) : value },
  { key: 'source', label: '来源', options: resumeChannels.map(source => source.label) },
]
const advanced: FilterField[] = [
  { key: 'city', label: '当前城市' },
  { key: 'degree', label: '学历', options: education, hint: '与院校在同一段教育经历中匹配' },
  { key: 'years', label: '最低工作年限', type: 'number' }, { key: 'school', label: '院校' },
  { key: 'company', label: '任职公司' }, { key: 'role', label: '任职岗位' },
]
const columns = [
  { key: 'candidate', label: '基本信息', width: 220, minWidth: 190, grow: true, required: true },
  { key: 'location', label: '所在地', width: 98, minWidth: 76 },
  { key: 'source', label: '来源', width: 70, minWidth: 67 },
  { key: 'work', label: '工作经历', width: 338, minWidth: 248, grow: true },
  { key: 'status', label: '简历状态', width: 98, minWidth: 90, required: true },
  { key: 'issue', label: '说明', width: 162, minWidth: 120 },
  { key: 'createdAt', label: '接入时间', width: 98, minWidth: 90 },
  { key: 'completedAt', label: '解析结束时间', width: 116, minWidth: 112 },
  { key: 'actions', label: '操作', width: 107, minWidth: 107, required: true },
]

const options = computed(() => {
  const counts = result.value?.statusCounts ?? {}
  return [
    { value: '', label: '全部简历', count: Object.values(counts).reduce((total, count) => total + count, 0) },
    ...stateOptions.map(status => ({
      value: String(status),
      label: resumeStatusLabels[status],
      count: counts[status] ?? 0,
      icon: status === 3 ? StarFilled : undefined,
    })),
  ]
})
const requestFilters = (): ResumeSearch => {
  const value = filter.value
  const degree = education.indexOf(value.degree ?? '')
  const range = registerDateRange(value.from, value.to)
  return {
    pageNo: page.value, pageSize: pageSize.value, q: value.query,
    status: tab.value ? Number(tab.value) as ResumeStatus : undefined,
    channelCode: resumeChannels.find(channel => channel.label === value.source)?.value,
    educationLevel: degree >= 0 ? degree + 1 : undefined,
    minWorkYears: value.years ? Number(value.years) : undefined,
    city: value.city, school: value.school,
    company: value.company, position: value.role,
    parsedFrom: range.from, parsedTo: range.to,
  }
}

let activeRequest: AbortController | undefined
let poll: ReturnType<typeof setInterval> | undefined
let detailInvoker: HTMLButtonElement | undefined

async function load(quiet = false) {
  if (quiet && activeRequest) return
  activeRequest?.abort()
  const current = new AbortController()
  activeRequest = current
  if (!quiet) busy.value = true
  try {
    const data = await resumeApi.search(requestFilters(), current.signal)
    if (activeRequest !== current) return
    result.value = data
    error.value = ''
    const last = Math.max(1, Math.ceil(data.total / pageSize.value))
    if (page.value > last) page.value = last
  } catch (failure) {
    if (activeRequest === current && !current.signal.aborted) {
      error.value = resumeErrorMessage(failure, '读取简历失败，请重新查询。')
    }
  } finally {
    if (activeRequest === current) {
      activeRequest = undefined
      busy.value = false
    }
  }
}

watch(() => route.query.status, value => {
  if (typeof value !== 'string') return
  const status = stateOptions.find(option => String(option) === value
    || resumeStatusLabels[option] === value) ?? legacyStatusQueries.get(value)
  if (status) tab.value = String(status)
}, { immediate: true })
watch([tab, filter, pageSize], () => { page.value = 1 })
watch([tab, filter], () => { selected.value = [] })
watch([tab, filter, page, pageSize], () => { void load() }, { immediate: true, flush: 'post' })

function backgroundRefresh() {
  if (document.visibilityState !== 'visible') return
  const counts = result.value?.statusCounts
  if ((counts?.['1'] ?? 0) + (counts?.['2'] ?? 0) > 0) void load(true)
}

onMounted(() => {
  poll = setInterval(backgroundRefresh, 3500)
  document.addEventListener('visibilitychange', backgroundRefresh)
})
onBeforeUnmount(() => {
  activeRequest?.abort()
  clearInterval(poll)
  document.removeEventListener('visibilitychange', backgroundRefresh)
})

function showAllResumes() {
  filter.value = {}
  tab.value = ''
  const { status, ...query } = route.query
  if (status) void router.replace({ name: 'resumes', query })
}

async function closeDetail() {
  const { id, action, mappingField, mappingTask, ...query } = route.query
  if (mappingField && /^\/knowledge\/mappings(?:\?|$)/.test(window.history.state?.back || '')) {
    router.back()
    return
  }
  if (batchMode.value && typeof id === 'string') batchFocus.value = id
  await router.replace({ name: 'resumes', query })
  await nextTick()
  if (detailInvoker?.isConnected) detailInvoker.focus({ preventScroll: true })
  else if (!batchMode.value && document.activeElement === document.body) intakeButton.value?.focus()
  detailInvoker = undefined
}

function openDetail(resumeId: string, action?: 'edit' | 'review' | 'source', invoker?: EventTarget | null) {
  detailInvoker = invoker instanceof HTMLButtonElement ? invoker : undefined
  panel.value = ''
  const { mappingField, mappingTask, ...query } = route.query
  void router.replace({ name: 'resumes', query: { ...query, id: resumeId, action } })
}

function openBatches() {
  batchReceipt.value = undefined
  batchPage.value = 1
  batchFocus.value = ''
  panel.value = ''
  const { id, action, ...query } = route.query
  void router.replace({ name: 'resumes', query: { ...query, batch: 'list' } })
}

function imported(receipt: BatchDetail) {
  filter.value = {}
  tab.value = ''
  page.value = 1
  batchPage.value = 1
  batchFocus.value = ''
  batchReceipt.value = receipt
  const { id, action, status, ...query } = route.query
  void router.replace({ name: 'resumes', query: { ...query, batch: receipt.id || 'list' } }).then(() => { panel.value = '' })
  void load()
}

function pasted(receipt: IntakeReceipt) {
  openDetail(receipt.resumeId, 'source', intakeButton.value)
  void load()
}

function selectBatch(id: string) {
  batchFocus.value = ''
  if (!id) batchReceipt.value = undefined
  void router.replace({ name: 'resumes', query: { ...route.query, batch: id || 'list' } })
}

function openBatchResume(id: string, status?: number) {
  openDetail(id, status === 5 ? 'review' : undefined)
}

function openExports(ids: string[] = []) {
  exportIds.value = [...ids]
  panel.value = 'exports'
}

function workHistory(row: ResumeItem) {
  return (row.workPreview ?? []).map(item => ({
    period: formatResumePeriod(item, 'list'), periodTitle: formatResumePeriod(item),
    organization: item.companyName ?? '', description: item.positionTitle ?? '',
  })).filter(item => item.period || item.organization || item.description)
}

async function closeBatches() {
  const { batch, ...query } = route.query
  await router.replace({ name: 'resumes', query })
  await nextTick()
  if (document.activeElement === document.body) batchButton.value?.focus()
}
</script>

<template>
  <ManagementPage class="record-workspace resume-workspace" v-model="tab" title="简历管理" :tabs="options" :show-storage-status="false">
    <template #actions>
      <button ref="batchButton" type="button" class="register-button" @click="openBatches()"><List aria-hidden="true" /> 解析任务</button>
      <button type="button" class="register-button" @click="openExports()"><Download aria-hidden="true" /> 导出记录</button>
      <button ref="intakeButton" type="button" class="register-button primary" @click="panel = 'import'"><Plus aria-hidden="true" /> 接入简历</button>
    </template>

    <div v-if="error" class="register-warning" role="alert">
      {{ error }}<button class="text-button" type="button" @click="load()">重新读取</button>
    </div>
    <FilterBar v-model="filter" :quick="quick" :advanced="advanced" quick-date-range
      :date-range="{ label: '解析结束时间', from: '解析结束时间（起）', to: '解析结束时间（止）' }" />
    <RecordTable v-model:page="page" v-model:page-size="pageSize" v-model:selected="selected"
      table-id="resumes" enforce-min-widths label="简历记录" :columns="columns" :rows="result?.list ?? []"
      :total="result?.total ?? 0" :busy="busy"
      :empty="error ? '暂时无法显示简历' : tab || Object.values(filter).some(Boolean) ? '没有符合条件的简历' : '暂无简历记录'">
      <template #summary>简历记录</template>
      <template #selection>
        <div v-if="selected.length" class="selection-bar resume-selection">
          <span>已选择 {{ selected.length }} 份简历</span>
          <button class="register-button" type="button" :disabled="selected.length > 200"
            @click="openExports(selected)"><Download aria-hidden="true" /> 导出所选</button>
          <button class="text-button" type="button" @click="selected = []">取消选择</button>
          <span v-if="selected.length > 200">每次最多导出 200 份。</span>
        </div>
      </template>
      <template #cell="{ row, column }">
        <ResumeListIdentity v-if="column === 'candidate'" :row="row" @open="openDetail(row.id, undefined, $event.currentTarget)" />
        <span v-else-if="column === 'location'">{{ resumeLocationLabel(row.currentLocation) || '—' }}</span>
        <span v-else-if="column === 'source'" class="record-source">{{ resumeChannelLabels[row.channelCode] }}</span>
        <ResumeHistoryPreview v-else-if="column === 'work'" :entries="workHistory(row)" :total="row.workCount" />
        <div v-else-if="column === 'status'" class="cell-block">
          <RecordStatus :status="resumeStatusLabels[row.status]" />
          <small v-if="row.talentConstructionPath" class="resume-construction-path">
            {{ resumeConstructionPathLabel(row.talentConstructionPath, Boolean(row.confirmedAt)) }}
          </small>
        </div>
        <span v-else-if="column === 'issue'" class="resume-list-issue" :class="{ 'has-issue': row.issue?.trim() }" :title="row.issue?.trim() || undefined">{{ row.issue?.trim() || '—' }}</span>
        <RecordTime v-else-if="column === 'createdAt'" :value="row.createdAt" />
        <RecordTime v-else-if="column === 'completedAt'" :value="row.parsedAt ?? ''" />
        <div v-else class="cell-actions">
          <button type="button" class="text-button" @click="openDetail(row.id, undefined, $event.currentTarget)">详情</button>
          <button v-if="row.status === 3 || row.status === 4 || row.status === 5" type="button"
            class="text-button" @click="openDetail(row.id, 'edit', $event.currentTarget)">编辑</button>
          <button v-if="row.status === 4 || row.status === 5" type="button"
            class="text-button" @click="openDetail(row.id, 'review', $event.currentTarget)">处理</button>
        </div>
      </template>
      <template #empty>
        <button v-if="!error && (tab || Object.values(filter).some(Boolean))" type="button" class="text-button" @click="showAllResumes">查看全部简历</button>
        <button v-else-if="!error" type="button" class="text-button" @click="panel = 'import'">接入第一批简历</button>
      </template>
    </RecordTable>
    <template #dialog>
      <ResumeImport v-if="panel === 'import'" @close="panel = ''" @imported="imported" @pasted="pasted" />
      <ResumeExportPanel v-else-if="panel === 'exports'" :resume-ids="exportIds"
        @close="panel = ''" @exported="selected = []" />
      <ResumeDetail v-else-if="detailId" :key="detailId" :resume-id="detailId" :initial-action="detailAction"
        @close="closeDetail" @changed="load()" />
      <ResumeBatchPanel v-else-if="batchMode" v-model:page="batchPage" :receipt="batchReceipt" :batch-id="batchId"
        :focus-resume-id="batchFocus" @close="closeBatches" @select-batch="selectBatch" @open-resume="openBatchResume" />
    </template>
  </ManagementPage>
</template>

<style scoped>
.resume-selection { flex-wrap: wrap; }
.resume-construction-path { color: var(--quiet); font-size: var(--font-size-caption); }
.resume-list-issue {
  display: -webkit-box;
  -webkit-box-orient: vertical;
  -webkit-line-clamp: 3;
  overflow: hidden;
  white-space: pre-line;
  color: var(--quiet);
}
.resume-list-issue.has-issue {
  border-inline-start: 2px solid color-mix(in srgb, var(--candidate-orange) 48%, var(--paper));
  padding-inline-start: 7px; color: var(--candidate-orange);
}
.resume-workspace :deep(.register-table td :is(.record-source, .record-status, .cell-actions .text-button)) {
  font-weight: var(--font-weight-regular);
}
@media (width > 880px) {
  .resume-workspace :deep(.register-table th:is([data-column='status'], [data-column='createdAt'], [data-column='completedAt'])) { padding-inline-end: 6px; }
}
</style>
