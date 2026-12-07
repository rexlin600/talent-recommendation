<script setup lang="ts">
import { List, Plus, Upload } from '@element-plus/icons-vue'
import { computed, ref, watch } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { jobApi, jobError, jobPublishBlocker, jobStatuses, type JobList, type JobPasteReceipt, type JobPublishResult, type JobStatus } from '../../api/jobs'
import FilterBar from '../../components/management/FilterBar.vue'
import ManagementPage from '../../components/management/ManagementPage.vue'
import RecordStatus from '../../components/management/RecordStatus.vue'
import RecordTable from '../../components/management/RecordTable.vue'
import RecordTime from '../../components/management/RecordTime.vue'
import { initialRegisterPageSize, registerDateRange, type FilterField } from '../../components/management/useRegister'
import JobCreateDialog from './JobCreateDialog.vue'
import JobDetail from './JobDetail.vue'
import JobIntake from './JobIntake.vue'
import { educationLevels, employmentTypes, minimumEducationLabel, optionLabel, salaryPeriods, workModes } from './jobProfileFields'

const route = useRoute()
const router = useRouter()
const filter = ref<Record<string, string>>({})
const active = ref('')
const page = ref(1)
const pageSize = ref(initialRegisterPageSize())
const result = ref<JobList>()
const busy = ref(true)
const error = ref('')
const reload = ref(0)
const dialog = ref<'create' | 'upload' | 'history'>()
type PublicationIssue = { id: string; name: string; message: string }
const selected = ref<string[]>([])
const publishing = ref(false)
const publishError = ref('')
const publishOutcome = ref<{ published: number; skipped: PublicationIssue[]; failed: PublicationIssue[] }>()
const jobId = computed(() => typeof route.query.id === 'string' ? route.query.id : '')
const count = (status: JobStatus) => result.value?.statusCounts?.[status] ?? 0
const tabs = computed(() => [
  { value: '', label: '全部岗位', count: result.value?.statusCounts ? Object.values(result.value.statusCounts).reduce((total, value) => total + value, 0) : result.value?.total ?? 0 },
  ...Object.entries(jobStatuses).map(([status, label]) => ({ value: status, label, count: count(Number(status) as JobStatus) })),
])
const quick: FilterField[] = [
  { key: 'q', label: '搜索岗位', type: 'search', placeholder: '岗位名称、编号、公司、客户' },
  { key: 'employment', label: '用工类型', placeholder: '全部用工', options: employmentTypes.map(([, label]) => label) },
]
const advanced: FilterField[] = [
  { key: 'city', label: '工作城市' },
  { key: 'education', label: '最低学历', options: educationLevels.map(([, label]) => label) },
  { key: 'workMode', label: '办公方式', options: workModes.map(([, label]) => label) },
]
const hasFilters = computed(() => Boolean(active.value || Object.values(filter.value).some(Boolean)))
const columns = [
  { key: 'title', label: '岗位信息', width: 255, minWidth: 145, grow: true, required: true },
  { key: 'terms', label: '薪资与用工', width: 155, minWidth: 111, grow: true },
  { key: 'qualifications', label: '招聘门槛', width: 122, minWidth: 83 },
  { key: 'state', label: '招聘状态', width: 139, minWidth: 105, required: true },
  { key: 'source', label: '来源文件', width: 150, minWidth: 96, defaultHidden: true },
  { key: 'update', label: '最近更新', width: 95, minWidth: 84 },
  { key: 'actions', label: '操作', width: 112, minWidth: 94, required: true },
]

const displayNumber = new Intl.NumberFormat('zh-CN', { maximumFractionDigits: 2 })
const formatNumber = (value: string | number) => displayNumber.format(Number(value))

function formatSalary(row: JobList['list'][number]) {
  const { salaryMin, salaryMax, salaryCurrency, salaryPeriod } = row
  if (salaryMin == null && salaryMax == null) return ''
  const currency = salaryCurrency === 'CNY' ? '元' : salaryCurrency
  const period = optionLabel(salaryPeriod, salaryPeriods).replace('按', '/')
  const unit = (currency ? ` ${currency}` : '') + period
  if (salaryMin == null) return `最高 ${formatNumber(salaryMax!)}${unit}`
  if (salaryMax == null) return `${formatNumber(salaryMin)}${unit}起`
  const minimum = formatNumber(salaryMin)
  const maximum = formatNumber(salaryMax)
  return minimum === maximum ? minimum + unit : `${minimum}–${maximum}${unit}`
}

function formatExperience(minimum: string | null, maximum: string | null) {
  if (minimum != null && maximum != null) {
    const low = formatNumber(minimum)
    const high = formatNumber(maximum)
    return low === high ? `${low} 年经验` : `${low}–${high} 年经验`
  }
  if (minimum != null) return `${formatNumber(minimum)} 年以上经验`
  if (maximum != null) return `至多 ${formatNumber(maximum)} 年经验`
  return ''
}

const rows = computed(() => (result.value?.list ?? []).map(row => ({
  ...row,
  publishBlocker: jobPublishBlocker(row),
  employer: row.companyName || (row.customerName ? `客户 ${row.customerName}` : ''),
  salary: formatSalary(row),
  workArrangement: [optionLabel(row.employmentType, employmentTypes), optionLabel(row.workMode, workModes)].filter(Boolean).join(' · '),
  education: minimumEducationLabel(row.educationLevelMin),
  experience: formatExperience(row.workYearsMin, row.workYearsMax),
  urgencyLabel: row.urgency === 3 ? '特急' : row.urgency === 2 ? '紧急' : '',
})))
const selectedRows = computed(() => rows.value.filter(row => selected.value.includes(row.id)))
type JobRow = typeof rows.value[number]

watch([filter, active, pageSize], () => { page.value = 1 }, { flush: 'sync' })
watch([filter, active, page, pageSize], () => { selected.value = [] })
watch([filter, active, page, pageSize, reload], ([values, selected, number, size], _, onCleanup) => {
  const controller = new AbortController()
  let timer: ReturnType<typeof setTimeout> | undefined
  onCleanup(() => { controller.abort(); clearTimeout(timer) })
  busy.value = true
  error.value = ''
  async function load(polling = false) {
    try {
      const range = registerDateRange(values.from, values.to)
      const data = await jobApi.list({
        q: values.q, status: selected ? Number(selected) as JobStatus : undefined,
        city: values.city, educationLevel: educationLevels.find(([, label]) => label === values.education)?.[0],
        employmentType: employmentTypes.find(([, label]) => label === values.employment)?.[0],
        workMode: workModes.find(([, label]) => label === values.workMode)?.[0],
        updatedFrom: range.from, updatedTo: range.to, pageNo: number, pageSize: size,
      }, controller.signal)
      if (controller.signal.aborted) return
      result.value = data
      error.value = ''
      const lastPage = Math.max(1, Math.ceil(data.total / size))
      if (number > lastPage) page.value = lastPage
      else if (data.list.some(item => item.latestParseStatus === 1 || item.latestParseStatus === 2)) {
        timer = setTimeout(() => void load(true), 5000)
      }
    } catch (cause) {
      if (controller.signal.aborted) return
      if (polling) timer = setTimeout(() => void load(true), 7000)
      else {
        error.value = jobError(cause, '无法读取岗位列表。')
        result.value = undefined
      }
    } finally {
      if (!controller.signal.aborted) busy.value = false
    }
  }
  void load()
}, { immediate: true })

function close() {
  dialog.value = undefined
  if (jobId.value) void router.replace({ name: 'jobs', query: { ...route.query, id: undefined, tab: undefined } })
}

function open(id: string, tab?: 'source') {
  dialog.value = undefined
  void router.replace({ name: 'jobs', query: { ...route.query, id, tab } })
}

function created(id: string) {
  reload.value++
  open(id)
}

function pasted(receipt: JobPasteReceipt) {
  reload.value++
  open(receipt.jobId, 'source')
}

function showAllJobs() {
  filter.value = {}
  active.value = ''
}

async function publishJobs(targets: JobRow[], batch = false) {
  if (!targets.length || busy.value || publishing.value) return
  const ready: JobRow[] = []
  const skipped: PublicationIssue[] = []
  const names = new Map<string, string>()
  for (const row of targets) {
    const name = row.title || `岗位 #${row.id}`
    names.set(row.id, name)
    if (row.publishBlocker) skipped.push({ id: row.id, name, message: row.publishBlocker })
    else ready.push(row)
  }
  publishing.value = true
  publishError.value = ''
  publishOutcome.value = undefined
  try {
    const payload = ready.map(row => ({ jobId: row.id, editToken: row.editToken }))
    let outcomes: JobPublishResult[] = []
    if (payload.length && batch) {
      outcomes = await jobApi.publishMany(payload)
    } else if (payload[0]) {
      const { jobId, editToken } = payload[0]
      await jobApi.publish(jobId, editToken)
      outcomes = [{ jobId, published: true }]
    }
    const published = new Set(outcomes.filter(item => item.published).map(item => item.jobId))
    selected.value = selected.value.filter(id => !published.has(id))
    publishOutcome.value = {
      published: published.size,
      skipped,
      failed: outcomes.filter(item => !item.published).map(item => ({
        id: item.jobId,
        name: names.get(item.jobId) ?? `岗位 #${item.jobId}`,
        message: item.message || '岗位发布失败，请重试。',
      })),
    }
  } catch (cause) {
    publishError.value = jobError(cause, '无法发布岗位。')
  } finally {
    publishing.value = false
    if (ready.length) reload.value++
  }
}
</script>

<template>
  <ManagementPage v-model="active" class="record-workspace job-workspace" title="岗位管理" :tabs="tabs" :show-storage-status="false">
    <template #actions>
      <button type="button" class="register-button" @click="dialog = 'history'"><List aria-hidden="true" />导入批次</button>
      <button type="button" class="register-button" @click="dialog = 'upload'"><Upload aria-hidden="true" />导入岗位</button>
      <button type="button" class="register-button primary" @click="dialog = 'create'"><Plus aria-hidden="true" />录入岗位</button>
    </template>
    <div v-if="error" class="register-warning" role="alert">{{ error }}<button type="button" class="text-button" @click="reload++">重新读取</button></div>
    <div v-if="publishError" class="register-warning" role="alert">{{ publishError }}</div>
    <div v-if="publishOutcome" class="register-warning publish-outcome" role="status">
      <span>已发布 {{ publishOutcome.published }} 个岗位<span v-if="publishOutcome.failed.length">，{{ publishOutcome.failed.length }} 个发布失败</span><span v-if="publishOutcome.skipped.length">，{{ publishOutcome.skipped.length }} 个未提交</span>。</span>
      <ul v-if="publishOutcome.failed.length || publishOutcome.skipped.length">
        <li v-for="item in [...publishOutcome.failed, ...publishOutcome.skipped]" :key="item.id">
          <button type="button" class="text-button" @click="open(item.id)">{{ item.name }}</button> {{ item.message }}
        </li>
      </ul>
    </div>
    <FilterBar v-model="filter" :quick="quick" :advanced="advanced" quick-date-range
      :date-range="{ label: '最近更新', from: '最近更新（起）', to: '最近更新（止）' }" />
    <RecordTable v-model:page="page" v-model:page-size="pageSize" v-model:selected="selected" table-id="jobs" enforce-min-widths
      label="岗位记录" :columns="columns" :rows="rows" :total="result?.total ?? 0" :busy="busy"
      :empty="error ? '暂时无法显示岗位' : hasFilters ? '没有符合条件的岗位' : '暂无岗位记录'">
      <template #summary>岗位记录</template>
      <template #selection>
        <div class="selection-bar">
          <span>已选择 {{ selected.length }} 个岗位</span>
          <button type="button" class="register-button" :disabled="busy || publishing || !selectedRows.length"
            @click="publishJobs(selectedRows, true)">{{ publishing ? '发布中…' : '批量发布' }}</button>
          <button type="button" class="text-button" @click="selected = []">取消选择</button>
        </div>
      </template>
      <template #cell="{ row, column }">
        <div v-if="column === 'title'" class="cell-block job-row-identity">
          <button type="button" class="text-button record-name" :title="row.title ?? undefined" @click="open(row.id)">{{ row.title || `岗位 #${row.id}` }}</button>
          <span v-if="row.employer || row.workCity" class="job-row-truncate job-row-context">
            <span v-if="row.employer" class="job-row-organization" :title="row.employer">{{ row.employer }}</span>
            <span v-if="row.workCity" :title="row.workCity">{{ row.employer ? ' · ' : '' }}{{ row.workCity }}</span>
          </span>
          <small class="job-row-identifiers">
            <span v-if="row.sourceJobNo" class="job-row-truncate" :title="row.sourceJobNo">岗位编号 {{ row.sourceJobNo }}</span>
            <span :aria-label="`系统岗位 ID ${row.id}`">#{{ row.id }}</span>
          </small>
          <small v-if="row.summaryText" class="job-row-truncate job-row-summary" :title="row.summaryText">{{ row.summaryText }}</small>
        </div>
        <div v-else-if="column === 'terms'" class="cell-block">
          <strong v-if="row.salary" class="job-salary">{{ row.salary }}</strong>
          <small v-if="row.workArrangement">{{ row.workArrangement }}</small>
          <small v-if="row.scheduleText" class="job-row-truncate" :title="row.scheduleText">{{ row.scheduleText }}</small>
          <span v-if="!row.salary && !row.workArrangement && !row.scheduleText" class="secondary">—</span>
        </div>
        <div v-else-if="column === 'qualifications'" class="cell-block">
          <strong v-if="row.education" class="job-education">{{ row.education }}</strong>
          <small v-if="row.experience">{{ row.experience }}</small>
          <span v-if="!row.education && !row.experience" class="secondary">—</span>
        </div>
        <div v-else-if="column === 'state'" class="cell-block job-row-progress">
          <div class="job-statuses">
            <RecordStatus :status="jobStatuses[row.status]" />
            <span v-if="row.urgencyLabel" class="job-urgency">{{ row.urgencyLabel }}</span>
          </div>
          <small v-if="row.status !== 2 && row.publishBlocker" class="job-publish-blocker">
            {{ row.publishBlocker }}
          </small>
          <small v-if="row.openHeadcount != null || row.plannedHeadcount != null" class="job-headcounts">
            <span v-if="row.openHeadcount != null">待招 {{ formatNumber(row.openHeadcount) }} 人</span>
            <span v-if="row.plannedHeadcount != null">计划 {{ formatNumber(row.plannedHeadcount) }} 人</span>
          </small>
          <small v-if="row.expectedStartDate">预计 {{ row.expectedStartDate }} 到岗</small>
        </div>
        <span v-else-if="column === 'source'" class="job-row-truncate" :class="{ secondary: !row.sourceFileName }"
          :title="row.sourceFileName ?? undefined">{{ row.sourceFileName || '—' }}</span>
        <RecordTime v-else-if="column === 'update'" :value="row.updatedAt" />
        <div v-else-if="column === 'actions'" class="cell-actions">
          <button type="button" class="text-button" :aria-label="`查看 ${row.title || '岗位 #' + row.id}`" @click="open(row.id)">详情</button>
          <button v-if="row.status !== 2" type="button" class="text-button" :disabled="busy || publishing || Boolean(row.publishBlocker)"
            :title="row.publishBlocker || undefined" :aria-label="`发布 ${row.title || '岗位 #' + row.id}`"
            @click="publishJobs([row])">发布</button>
        </div>
      </template>
      <template #empty>
        <button v-if="!error && hasFilters" type="button" class="text-button" @click="showAllJobs">查看全部岗位</button>
        <button v-else-if="!error" type="button" class="text-button" @click="dialog = 'upload'">导入第一批岗位</button>
      </template>
    </RecordTable>
    <template #dialog>
      <JobCreateDialog v-if="dialog === 'create'" @close="close" @created="created" />
      <JobIntake v-else-if="dialog === 'history' || dialog === 'upload'" :initial-mode="dialog"
        @close="close" @open-job="open" @changed="reload++" @pasted="pasted" />
      <JobDetail v-else-if="jobId" :key="jobId" :id="jobId" :initial-tab="route.query.tab === 'source' ? 'source' : undefined"
        @close="close" @changed="reload++" />
    </template>
  </ManagementPage>
</template>

<style scoped>
.job-row-identity, .job-row-progress { gap: 3px; }
.job-row-truncate { display: block; min-width: 0; max-width: 100%; overflow: hidden; white-space: nowrap; text-overflow: ellipsis; }
.job-row-identity .record-name { text-align: start; }
.job-row-context { color: var(--quiet); font-size: var(--font-size-body); }
.job-row-organization { color: var(--candidate-teal); }
.job-row-identity .job-row-summary { color: var(--quiet); }
.job-salary, .job-urgency, .job-publish-blocker { color: var(--candidate-orange); }
.job-education { color: var(--candidate-purple); }
.job-salary, .job-headcounts { font-variant-numeric: tabular-nums; }
.job-statuses, .cell-block :is(.job-headcounts, .job-row-identifiers) { display: flex; flex-wrap: wrap; align-items: center; gap: 2px 6px; }
.job-urgency, .job-headcounts > span, .job-row-identifiers > :last-child { white-space: nowrap; }
.publish-outcome ul { margin: 4px 0 0; padding-inline-start: 1.25em; }
.job-workspace :deep(.register-table td :is(.record-status, .cell-actions .text-button)) { font-weight: var(--font-weight-regular); }
@media (width > 880px) {
  .job-workspace :deep(.register-table td[data-column='title']) { vertical-align: top; }
}
</style>
