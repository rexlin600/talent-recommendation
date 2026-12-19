<script setup lang="ts">
import { computed, nextTick, onBeforeUnmount, onMounted, ref, watch } from 'vue'
import { List, Plus, StarFilled } from '@element-plus/icons-vue'
import { useRoute, useRouter } from 'vue-router'
import {
  resumeApi,
  resumeChannelLabels,
  resumeChannels,
  resumeStatusLabels,
  type BatchDetail,
  type IntakeReceipt,
  type ResumeItem,
  type ResumeList,
  type ResumeSearch,
  type ResumeStatus,
} from '../../api/resumes'
import { apiErrorMessage } from '../../api/client'
import { parsingApi } from '../../api/parsing'
import { maskPhone } from '../../domain/recruitment'
import FilterBar from '../../components/management/FilterBar.vue'
import ResumeHistoryPreview from './ResumeHistoryPreview.vue'
import ManagementPage from '../../components/management/ManagementPage.vue'
import RecordStatus from '../../components/management/RecordStatus.vue'
import RecordTable from '../../components/management/RecordTable.vue'
import RecordTime from '../../components/management/RecordTime.vue'
import {
  initialRegisterPageSize,
  registerDateRange,
  type FilterField,
} from '../../components/management/useRegister'
import ResumeImport from './ResumeImport.vue'
import ResumeConsumption from './ResumeConsumption.vue'
import ResumeListIdentity from './ResumeListIdentity.vue'
import ResumeBatchPanel from './ResumeBatchPanel.vue'
import ResumeDetail from './ResumeDetail.vue'
import {
  formatResumePeriod,
  linkedTalentLabel,
  pendingIdentityLabel,
  resumeConstructionPathLabel,
  resumeEducationLabel,
  resumeLocationLabel,
  resumeStatusLabel,
} from './resumePresentation'

const route = useRoute()
const router = useRouter()
const filter = ref<Record<string, string>>({})
const tab = ref('')
const page = ref(1)
const pageSize = ref(initialRegisterPageSize())
const result = ref<ResumeList>()
const busy = ref(true)
const error = ref('')
const importing = ref(false)
const batchReceipt = ref<BatchDetail>()
const batchButton = ref<HTMLButtonElement>()
const batchPage = ref(1)
const batchFocus = ref('')
const batchMode = computed(() => typeof route.query.batch === 'string')
const batchId = computed(() =>
  typeof route.query.batch === 'string' && route.query.batch !== 'list' ? route.query.batch : '',
)
const intakeButton = ref<HTMLButtonElement>()
const detailId = computed(() => (typeof route.query.id === 'string' ? route.query.id : ''))
const detailAction = computed(() => {
  const action = route.query.action
  return action === 'edit' || action === 'source' ? action : undefined
})
const stateOptions = [
  { value: '1', label: resumeStatusLabels[1] },
  { value: '2', label: resumeStatusLabels[2] },
  { value: '3', label: linkedTalentLabel, icon: StarFilled },
  { value: pendingIdentityLabel, label: pendingIdentityLabel },
  { value: '4', label: resumeStatusLabels[4] },
]
const legacyStatusQueries = new Map<string, ResumeStatus>([
  ['已入库', 3],
  ['已解析', 3],
  ['待复核', 3],
  ['无效', 4],
  ['标记无效', 4],
])
const education = [1, 2, 3, 4, 5, 6].map(resumeEducationLabel)

const quick: FilterField[] = [
  {
    key: 'query',
    label: '搜索简历',
    type: 'search',
    placeholder: '姓名、手机号、任职公司、任职岗位',
    formatValue: value =>
      /^[+()\d\s-]+$/.test(value) && value.replace(/\D/g, '').length >= 11 ? maskPhone(value) : value,
  },
  { key: 'source', label: '来源渠道', options: resumeChannels.map(source => source.label) },
  {
    key: 'ownership',
    label: '人才归属',
    placeholder: '全部归属',
    options: [pendingIdentityLabel, linkedTalentLabel],
    hint: '仅筛选解析成功的简历',
  },
]
const advanced: FilterField[] = [
  { key: 'city', label: '当前城市' },
  { key: 'degree', label: '学历', options: education, hint: '与院校在同一段教育经历中匹配' },
  { key: 'years', label: '最低工作年限', type: 'number' },
  { key: 'school', label: '院校' },
  { key: 'company', label: '任职公司' },
  { key: 'role', label: '任职岗位' },
]
const columns = [
  { key: 'candidate', label: '基本信息', width: 220, minWidth: 190, grow: true, required: true },
  { key: 'location', label: '所在地', width: 98, minWidth: 76 },
  { key: 'source', label: '来源渠道', width: 92, minWidth: 84 },
  { key: 'work', label: '工作经历', width: 338, minWidth: 248, grow: true },
  { key: 'status', label: '简历状态', width: 112, minWidth: 112, required: true },
  { key: 'createdAt', label: '接入时间', width: 98, minWidth: 90 },
  { key: 'completedAt', label: '解析时间', width: 98, minWidth: 90 },
  { key: 'consumption', label: '消耗', width: 224, minWidth: 210 },
  { key: 'actions', label: '操作', width: 107, minWidth: 107, required: true },
]

const options = computed(() => {
  const counts = result.value?.statusCounts ?? {}
  const pending = result.value?.identityReviewPendingCount ?? 0
  const byTab: Record<string, number> = {
    ...counts,
    3: (counts[3] ?? 0) - pending,
    [pendingIdentityLabel]: pending,
  }
  return [
    { value: '', label: '全部简历', count: Object.values(counts).reduce((total, count) => total + count, 0) },
    ...stateOptions.map(option => ({ ...option, count: byTab[option.value] ?? 0 })),
  ]
})
const requestFilters = (): ResumeSearch => {
  const value = filter.value
  const degree = education.indexOf(value.degree ?? '')
  const range = registerDateRange(value.from, value.to)
  return {
    pageNo: page.value,
    pageSize: pageSize.value,
    q: value.query,
    status: tab.value && tab.value !== pendingIdentityLabel ? (Number(tab.value) as ResumeStatus) : undefined,
    identityReviewPending: tab.value === pendingIdentityLabel ? true : tab.value === '3' ? false : undefined,
    channelCode: resumeChannels.find(channel => channel.label === value.source)?.value,
    talentLinked: value.ownership ? value.ownership === linkedTalentLabel : undefined,
    educationLevel: degree >= 0 ? degree + 1 : undefined,
    minWorkYears: value.years ? Number(value.years) : undefined,
    city: value.city,
    school: value.school,
    company: value.company,
    position: value.role,
    parsedFrom: range.from,
    parsedTo: range.to,
  }
}

let activeRequest: AbortController | undefined
const hiddenReparses = new Set<string>()
let reparseRequest: AbortController | undefined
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
      error.value = apiErrorMessage(failure, '读取简历失败，请重新查询。')
    }
  } finally {
    if (activeRequest === current) {
      activeRequest = undefined
      busy.value = false
    }
  }
}

function selectTab(value: string) {
  tab.value = value
  void router.replace({ name: 'resumes', query: { ...route.query, status: value || undefined } })
}

function applyFilters(next: Record<string, string>) {
  if ((next.ownership || '') !== (filter.value.ownership || ''))
    selectTab(next.ownership === linkedTalentLabel ? '3' : next.ownership || '')
  filter.value = next
}

watch(
  () => route.query.status,
  value => {
    const status = typeof value === 'string' ? value : ''
    tab.value =
      stateOptions.find(option => option.value === status || option.label === status)?.value ??
      legacyStatusQueries.get(status)?.toString() ??
      ''
  },
  { immediate: true },
)
watch(tab, value => {
  const owner = filter.value.ownership
  if (owner && stateOptions.find(option => option.value === value)?.label !== owner)
    filter.value = { ...filter.value, ownership: '' }
})
const hidesReparses = computed(() => tab.value === pendingIdentityLabel || Boolean(filter.value.ownership))
watch(hidesReparses, hidden => {
  if (hidden) return
  hiddenReparses.clear()
  reparseRequest?.abort()
})
watch([tab, filter, pageSize], () => {
  page.value = 1
})
watch(
  [tab, filter, page, pageSize],
  () => {
    void load()
  },
  { immediate: true, flush: 'post' },
)

function resumeChanged(id: string, status: ResumeStatus) {
  if (hidesReparses.value && (status === 1 || status === 2)) hiddenReparses.add(id)
  else hiddenReparses.delete(id)
  void load()
}

async function backgroundRefresh() {
  if (document.visibilityState !== 'visible') return
  const counts = result.value?.statusCounts
  if ((counts?.['1'] ?? 0) + (counts?.['2'] ?? 0) > 0) void load(true)
  // Ownership filters hide queued/running rows. Once the drawer closes, follow
  // their parse attempts until the records can re-enter the filtered list.
  if (reparseRequest || !hiddenReparses.size || detailId.value) return
  const request = new AbortController()
  reparseRequest = request
  try {
    const finished = await Promise.allSettled(
      [...hiddenReparses].map(async id => {
        const attempts = await parsingApi.history('resume', id, request.signal)
        if (attempts.some(task => task.status === 1 || task.status === 2)) return false
        return hiddenReparses.delete(id)
      }),
    )
    if (!request.signal.aborted && finished.some(item => item.status === 'fulfilled' && item.value))
      void load()
  } finally {
    reparseRequest = undefined
  }
}

onMounted(() => {
  poll = setInterval(backgroundRefresh, 3500)
  document.addEventListener('visibilitychange', backgroundRefresh)
})
onBeforeUnmount(() => {
  activeRequest?.abort()
  reparseRequest?.abort()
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
  const { id, action, mappingField, mappingTask, proof, fromTalent, ...query } = route.query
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

function openDetail(resumeId: string, action?: 'edit' | 'source', invoker?: EventTarget | null) {
  detailInvoker = invoker instanceof HTMLButtonElement ? invoker : undefined
  importing.value = false
  const { mappingField, mappingTask, proof, fromTalent, ...query } = route.query
  void router.replace({ name: 'resumes', query: { ...query, id: resumeId, action } })
}

function openBatches() {
  batchReceipt.value = undefined
  batchPage.value = 1
  batchFocus.value = ''
  importing.value = false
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
  void router.replace({ name: 'resumes', query: { ...query, batch: receipt.id || 'list' } }).then(() => {
    importing.value = false
  })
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

function workHistory(row: ResumeItem) {
  return (row.workPreview ?? [])
    .map(item => ({
      period: formatResumePeriod(item, 'list'),
      periodTitle: formatResumePeriod(item),
      organization: item.companyName ?? '',
      description: item.positionTitle ?? '',
    }))
    .filter(item => item.period || item.organization || item.description)
}

async function closeBatches() {
  const { batch, ...query } = route.query
  await router.replace({ name: 'resumes', query })
  await nextTick()
  if (document.activeElement === document.body) batchButton.value?.focus()
}
</script>

<template>
  <ManagementPage
    class="record-workspace resume-workspace"
    :model-value="tab"
    @update:model-value="selectTab"
    title="简历管理"
    :tabs="options"
    :show-storage-status="false"
  >
    <template #actions>
      <button ref="batchButton" type="button" class="register-button" @click="openBatches()">
        <List aria-hidden="true" /> 解析任务
      </button>
      <button ref="intakeButton" type="button" class="register-button primary" @click="importing = true">
        <Plus aria-hidden="true" /> 接入简历
      </button>
    </template>

    <div v-if="error" class="register-warning" role="alert">
      {{ error }}<button class="text-button" type="button" @click="load()">重新读取</button>
    </div>
    <FilterBar
      :model-value="filter"
      @update:model-value="applyFilters"
      :quick="quick"
      :advanced="advanced"
      quick-date-range
      :date-range="{ label: '解析时间', from: '解析时间（起）', to: '解析时间（止）' }"
    />
    <RecordTable
      v-model:page="page"
      v-model:page-size="pageSize"
      table-id="resumes"
      enforce-min-widths
      label="简历记录"
      :columns="columns"
      :rows="result?.list ?? []"
      :total="result?.total ?? 0"
      :busy="busy"
      :empty="
        error
          ? '暂时无法显示简历'
          : tab || Object.values(filter).some(Boolean)
            ? '没有符合条件的简历'
            : '暂无简历记录'
      "
    >
      <template #summary>简历记录</template>
      <template #cell="{ row, column }">
        <ResumeListIdentity
          v-if="column === 'candidate'"
          :row="row"
          @open="openDetail(row.id, undefined, $event.currentTarget)"
        />
        <span v-else-if="column === 'location'">{{ resumeLocationLabel(row.currentLocation) || '—' }}</span>
        <span v-else-if="column === 'source'" class="record-source">{{
          resumeChannelLabels[row.channelCode]
        }}</span>
        <ResumeHistoryPreview
          v-else-if="column === 'work'"
          :entries="workHistory(row)"
          :total="row.workCount"
        />
        <div v-else-if="column === 'status'" class="cell-block">
          <RecordStatus :status="resumeStatusLabel(row.status, row.identityReviewPending)" />
          <span v-if="row.identityConflict" class="identity-conflict-label">
            {{ row.identityConflict.label }}
          </span>
          <small v-else-if="row.identityReviewPending && row.identityReviewHint">
            {{ row.identityReviewHint }}
          </small>
          <span v-if="row.issue?.trim()" class="resume-list-issue" :title="row.issue.trim()">
            {{ row.issue.trim() }}
          </span>
          <small v-if="row.talentConstructionPath">
            {{ resumeConstructionPathLabel(row.talentConstructionPath, row.talentOutcome) }}
          </small>
        </div>
        <RecordTime v-else-if="column === 'createdAt'" :value="row.createdAt" />
        <RecordTime v-else-if="column === 'completedAt'" :value="row.parsedAt ?? ''" />
        <ResumeConsumption v-else-if="column === 'consumption'" :row="row" />
        <div v-else class="cell-actions">
          <button
            type="button"
            class="text-button"
            @click="openDetail(row.id, undefined, $event.currentTarget)"
          >
            详情
          </button>
          <button
            v-if="row.status === 3"
            type="button"
            class="text-button"
            @click="openDetail(row.id, 'edit', $event.currentTarget)"
          >
            编辑
          </button>
        </div>
      </template>
      <template #empty>
        <button
          v-if="!error && (tab || Object.values(filter).some(Boolean))"
          type="button"
          class="text-button"
          @click="showAllResumes"
        >
          查看全部简历
        </button>
        <button v-else-if="!error" type="button" class="text-button" @click="importing = true">
          接入第一批简历
        </button>
      </template>
    </RecordTable>
    <template #dialog>
      <ResumeImport v-if="importing" @close="importing = false" @imported="imported" @pasted="pasted" />
      <template v-else>
        <ResumeBatchPanel
          v-if="batchMode"
          v-model:page="batchPage"
          :receipt="batchReceipt"
          :batch-id="batchId"
          :focus-resume-id="detailId ? '' : batchFocus"
          @close="closeBatches"
          @select-batch="selectBatch"
          @open-resume="openDetail"
        />
        <ResumeDetail
          v-if="detailId"
          :key="detailId"
          :resume-id="detailId"
          :initial-action="detailAction"
          @close="closeDetail"
          @changed="resumeChanged"
        />
      </template>
    </template>
  </ManagementPage>
</template>

<style scoped>
.identity-conflict-label {
  padding: 2px 4px;
  border-radius: 4px;
  color: var(--candidate-orange);
  background: color-mix(in srgb, var(--candidate-orange) 12%, var(--paper));
  font-size: var(--font-size-record-note);
  font-weight: var(--font-weight-semibold);
  overflow-wrap: anywhere;
}
.resume-list-issue {
  max-inline-size: 100%;
  overflow: hidden;
  text-overflow: ellipsis;
  white-space: nowrap;
  color: var(--candidate-orange);
  font-size: var(--font-size-record-note);
}
.resume-workspace :deep(.register-table td :is(.record-source, .record-status, .cell-actions .text-button)) {
  font-weight: var(--font-weight-regular);
}
@media (width <= 520px) {
  .resume-workspace :deep(.register-table td[data-column='consumption']) {
    grid-column: 1 / -1;
  }
}
@media (width > 880px) {
  .resume-workspace
    :deep(
      .register-table
        th:is(
          [data-column='source'],
          [data-column='status'],
          [data-column='createdAt'],
          [data-column='completedAt']
        )
    ) {
    padding-inline-end: 6px;
  }
}
</style>
