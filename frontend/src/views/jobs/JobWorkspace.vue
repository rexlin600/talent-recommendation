<script setup lang="ts">
import { List, Plus, StarFilled } from '@element-plus/icons-vue'
import { computed, ref, watch } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import {
  jobApi,
  jobError,
  jobPublishBlocker,
  jobStatusOrder,
  jobStatuses,
  type JobList,
  type JobPasteReceipt,
  type JobStatus,
} from '../../api/jobs'
import FilterBar from '../../components/management/FilterBar.vue'
import ManagementPage from '../../components/management/ManagementPage.vue'
import RecordStatus from '../../components/management/RecordStatus.vue'
import RecordTable from '../../components/management/RecordTable.vue'
import RecordTime from '../../components/management/RecordTime.vue'
import {
  initialRegisterPageSize,
  registerDateRange,
  type FilterField,
} from '../../components/management/useRegister'
import JobDetail from './JobDetail.vue'
import JobIntake from './JobIntake.vue'
import { employmentTypes, optionLabel, salaryPeriods, workModes } from './jobProfileFields'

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
const dialog = ref<'upload' | 'history'>()
type PublicationIssue = { id: string; name: string; message: string }
const selected = ref<string[]>([])
const publishing = ref(false)
const publishError = ref('')
const publishOutcome = ref<{ published: number; skipped: PublicationIssue[]; failed: PublicationIssue[] }>()
const jobId = computed(() => (typeof route.query.id === 'string' ? route.query.id : ''))
const tabs = computed(() => [
  {
    value: '',
    label: '全部岗位',
    count: result.value?.statusCounts
      ? Object.values(result.value.statusCounts).reduce((total, value) => total + value, 0)
      : (result.value?.total ?? 0),
  },
  ...jobStatusOrder.map(status => ({
    value: String(status),
    label: jobStatuses[status],
    icon: status === 2 ? StarFilled : undefined,
    count: result.value?.statusCounts?.[status] ?? 0,
  })),
  {
    value: 'ended',
    label: '暂停/已关闭/已满员',
    count: [3, 4, 5].reduce((sum, status) => sum + (result.value?.statusCounts?.[status] ?? 0), 0),
  },
])
const quick: FilterField[] = [
  { key: 'q', label: '搜索岗位', type: 'search', placeholder: '岗位名称、编号、用人单位' },
  {
    key: 'employment',
    label: '用工类型',
    placeholder: '全部用工',
    options: employmentTypes.map(([, label]) => label),
  },
]
const advanced: FilterField[] = [
  { key: 'city', label: '工作区域' },
  { key: 'workMode', label: '办公方式', options: workModes.map(([, label]) => label) },
]
const hasFilters = computed(() => Boolean(active.value || Object.values(filter.value).some(Boolean)))
const columns = [
  { key: 'title', label: '基本信息', width: 250, minWidth: 170, grow: true, required: true },
  { key: 'position', label: '岗位信息', width: 330, minWidth: 270, grow: true, required: true },
  { key: 'terms', label: '薪酬与用工', width: 225, minWidth: 175, grow: true, required: true },
  { key: 'state', label: '岗位状态', width: 122, minWidth: 100, required: true },
  { key: 'update', label: '最近更新', width: 102, minWidth: 86, required: true },
  { key: 'actions', label: '操作', width: 102, minWidth: 94, required: true },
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

function formatClock(value: string | null) {
  return value?.replace(/^(\d\d:\d\d):00$/, '$1') || ''
}

function compensationHighlights(items: string[]) {
  const categories = new Set<string>()
  for (const item of items) {
    // List view shows labels only. Keep amounts, formulas and supporting notes in the detail.
    const [prefix = '', ...rest] = item.trim().split(/[\/／:：]/)
    const category = prefix.trim()
    if (!category || /^(?:不提供|未提供|不含|无|否)(?:$|[\s。；;])/.test(rest.join(' ').trim())) continue
    const group = /^(?:无责任|有责任)?底薪$/.test(category)
      ? '底薪'
      : /^其他薪资构成$/.test(category) || [...category].length > 12
        ? '其他'
        : category
    categories.add(group)
  }
  const labels = [...categories]
  return { labels: labels.slice(0, 3).join(' · '), remaining: Math.max(0, labels.length - 3) }
}

const rows = computed(() =>
  (result.value?.list ?? []).map(row => ({
    ...row,
    displayName: row.title?.trim() || row.sourceFileName || `岗位 #${row.id}`,
    statusLabel: jobStatuses[row.status],
    payHighlights: compensationHighlights(row.benefits ?? []),
    publishBlocker: jobPublishBlocker(row),
    salary: formatSalary(row),
    employmentLabel: optionLabel(row.employmentType, employmentTypes),
    workModeLabel: optionLabel(row.workMode, workModes),
    urgencyLabel: row.urgency === 3 ? '特急' : row.urgency === 2 ? '紧急' : row.urgency === 1 ? '普通' : '',
    startTimeLabel: formatClock(row.startTime),
    endTimeLabel: formatClock(row.endTime),
  })),
)
const selectedRows = computed(() =>
  rows.value.filter(row => !row.publishBlocker && selected.value.includes(row.id)),
)
type JobRow = (typeof rows.value)[number]

// A retry or an edit can invalidate a checked draft between polls.
watch(rows, (current, previous) => {
  if (!selected.value.length) return
  const versions = new Map(previous.map(row => [row.id, row.editToken]))
  selected.value = current
    .filter(
      row => !row.publishBlocker && selected.value.includes(row.id) && versions.get(row.id) === row.editToken,
    )
    .map(row => row.id)
})

function jobSelectionLabel(row: JobRow) {
  return '选择 ' + [row.displayName, row.companyName?.trim(), row.workCity?.trim()].filter(Boolean).join('，')
}

watch(
  [filter, active, pageSize],
  () => {
    page.value = 1
  },
  { flush: 'sync' },
)
watch([filter, active, page, pageSize], () => {
  selected.value = []
})
watch(
  [filter, active, page, pageSize, reload],
  ([values, selected, number, size], _, onCleanup) => {
    const controller = new AbortController()
    let timer: ReturnType<typeof setTimeout> | undefined
    onCleanup(() => {
      controller.abort()
      clearTimeout(timer)
    })
    busy.value = true
    error.value = ''
    async function load(polling = false) {
      try {
        const range = registerDateRange(values.from, values.to)
        const data = await jobApi.list(
          {
            q: values.q,
            status: selected === 'ended' ? selected : selected ? (Number(selected) as JobStatus) : undefined,
            city: values.city,
            employmentType: employmentTypes.find(([, label]) => label === values.employment)?.[0],
            workMode: workModes.find(([, label]) => label === values.workMode)?.[0],
            updatedFrom: range.from,
            updatedTo: range.to,
            pageNo: number,
            pageSize: size,
          },
          controller.signal,
        )
        if (controller.signal.aborted) return
        result.value = data
        error.value = ''
        const lastPage = Math.max(1, Math.ceil(data.total / size))
        if (number > lastPage) page.value = lastPage
        else if (data.statusCounts?.[6] || data.statusCounts?.[7]) {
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
  },
  { immediate: true },
)

function closeJob() {
  void router.replace({
    name: 'jobs',
    query: { ...route.query, id: undefined, tab: undefined, requirement: undefined },
  })
}

function openJob(id: string, tab?: 'source') {
  void router.replace({ name: 'jobs', query: { ...route.query, id, tab, requirement: undefined } })
}

function open(id: string, tab?: 'source') {
  dialog.value = undefined
  openJob(id, tab)
}

function pasted(receipt: JobPasteReceipt) {
  reload.value++
  open(receipt.jobId, 'source')
}

function showAllJobs() {
  filter.value = {}
  active.value = ''
}

async function publishJobs(targets: JobRow[]) {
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
    const outcomes = payload.length ? await jobApi.publishMany(payload) : []
    const published = new Set(outcomes.filter(item => item.published).map(item => item.jobId))
    selected.value = selected.value.filter(id => !published.has(id))
    publishOutcome.value = {
      published: published.size,
      skipped,
      failed: outcomes
        .filter(item => !item.published)
        .map(item => ({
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
  <ManagementPage
    v-model="active"
    class="record-workspace job-workspace"
    title="岗位管理"
    :tabs="tabs"
    :show-storage-status="false"
  >
    <template #actions>
      <button type="button" class="register-button" @click="dialog = 'history'">
        <List aria-hidden="true" />导入批次
      </button>
      <button type="button" class="register-button primary" @click="dialog = 'upload'">
        <Plus aria-hidden="true" />接入岗位
      </button>
    </template>
    <div v-if="error" class="register-warning" role="alert">
      {{ error }}<button type="button" class="text-button" @click="reload++">重新读取</button>
    </div>
    <div v-if="publishError" class="register-warning" role="alert">{{ publishError }}</div>
    <div v-if="publishOutcome" class="register-warning publish-outcome" role="status">
      <span
        >已发布 {{ publishOutcome.published }} 个岗位<span v-if="publishOutcome.failed.length"
          >，{{ publishOutcome.failed.length }} 个发布失败</span
        ><span v-if="publishOutcome.skipped.length">，{{ publishOutcome.skipped.length }} 个未提交</span
        >。</span
      >
      <ul v-if="publishOutcome.failed.length || publishOutcome.skipped.length">
        <li v-for="item in [...publishOutcome.failed, ...publishOutcome.skipped]" :key="item.id">
          <button type="button" class="text-button" @click="open(item.id)">{{ item.name }}</button>
          {{ item.message }}
        </li>
      </ul>
    </div>
    <FilterBar
      v-model="filter"
      :quick="quick"
      :advanced="advanced"
      quick-date-range
      :date-range="{ label: '最近更新', from: '最近更新（起）', to: '最近更新（止）' }"
    />
    <RecordTable
      v-model:page="page"
      v-model:page-size="pageSize"
      v-model:selected="selected"
      table-id="jobs-details"
      enforce-min-widths
      label="岗位记录"
      :columns="columns"
      :rows="rows"
      :row-selection-label="jobSelectionLabel"
      :row-selectable="row => !busy && !publishing && !row.publishBlocker"
      :total="result?.total ?? 0"
      :busy="busy"
      :empty="error ? '暂时无法显示岗位' : hasFilters ? '没有符合条件的岗位' : '暂无岗位记录'"
    >
      <template #summary>岗位记录</template>
      <template #selection>
        <div class="selection-bar">
          <span>已选择 {{ selected.length }} 个岗位</span>
          <button
            type="button"
            class="register-button"
            :disabled="busy || publishing || !selectedRows.length"
            @click="publishJobs(selectedRows)"
          >
            {{ publishing ? '发布中…' : '批量发布' }}
          </button>
          <button type="button" class="text-button" @click="selected = []">取消选择</button>
        </div>
      </template>
      <template #cell="{ row, column }">
        <div v-if="column === 'title'" class="cell-block job-row-identity">
          <button
            type="button"
            class="text-button record-name"
            :title="row.displayName"
            @click="open(row.id)"
          >
            {{ row.displayName }}
          </button>
          <dl class="job-row-facts">
            <div>
              <dt>用人单位</dt>
              <dd class="job-row-truncate job-row-organization" :title="row.companyName ?? undefined">
                {{ row.companyName || '—' }}
              </dd>
            </div>
            <div>
              <dt>工作区域</dt>
              <dd class="job-row-truncate" :title="row.workCity ?? undefined">{{ row.workCity || '—' }}</dd>
            </div>
          </dl>
        </div>
        <dl v-else-if="column === 'position'" class="job-position-facts">
          <div>
            <dt>本轮招聘开始日期</dt>
            <dd>{{ row.recruitingStartedOn || '—' }}</dd>
          </div>
          <div>
            <dt>紧急程度</dt>
            <dd :data-urgency="row.urgency">{{ row.urgencyLabel || '—' }}</dd>
          </div>
          <div>
            <dt>当前缺口</dt>
            <dd :class="{ 'job-headcount': row.openHeadcount != null }">
              {{ row.openHeadcount == null ? '—' : `${formatNumber(row.openHeadcount)} 人` }}
            </dd>
          </div>
          <div>
            <dt>上班时间</dt>
            <dd>{{ row.startTimeLabel || '—' }}</dd>
          </div>
          <div>
            <dt>下班时间</dt>
            <dd>{{ row.endTimeLabel || '—' }}</dd>
          </div>
        </dl>
        <dl v-else-if="column === 'terms'" class="job-row-facts job-terms-facts">
          <dt>薪资范围</dt>
          <dd :class="{ 'job-salary': row.salary }">{{ row.salary || '—' }}</dd>
          <template v-if="row.employmentLabel || row.workModeLabel">
            <dt>用工方式</dt>
            <dd>{{ [row.employmentLabel, row.workModeLabel].filter(Boolean).join(' · ') }}</dd>
          </template>
          <template v-if="row.payHighlights.labels">
            <dt>薪酬福利</dt>
            <dd class="job-pay-highlights">
              <span class="job-row-truncate" :title="row.payHighlights.labels">{{
                row.payHighlights.labels
              }}</span>
              <small v-if="row.payHighlights.remaining">另 {{ row.payHighlights.remaining }} 项</small>
            </dd>
          </template>
        </dl>
        <div v-else-if="column === 'state'" class="cell-block job-row-progress">
          <RecordStatus :status="row.statusLabel" />
          <small
            v-if="(row.status === 1 || row.status === 8) && row.publishBlocker"
            class="job-publish-blocker"
            :title="row.publishBlocker"
          >
            {{ row.publishBlocker }}
          </small>
        </div>
        <RecordTime v-else-if="column === 'update'" :value="row.updatedAt" />
        <div v-else-if="column === 'actions'" class="cell-actions">
          <button
            type="button"
            class="text-button"
            :aria-label="`查看 ${row.displayName}`"
            @click="open(row.id)"
          >
            详情
          </button>
          <button
            type="button"
            class="text-button"
            :disabled="busy || publishing || Boolean(row.publishBlocker)"
            :title="row.publishBlocker || undefined"
            :aria-label="`发布 ${row.displayName}`"
            @click="publishJobs([row])"
          >
            发布
          </button>
        </div>
      </template>
      <template #empty>
        <button v-if="!error && hasFilters" type="button" class="text-button" @click="showAllJobs">
          查看全部岗位
        </button>
      </template>
    </RecordTable>
    <template #dialog>
      <JobIntake
        v-if="dialog"
        :initial-mode="dialog"
        @close="dialog = undefined"
        @open-job="openJob"
        @changed="reload++"
        @pasted="pasted"
      />
      <JobDetail
        v-if="jobId"
        :key="jobId"
        :id="jobId"
        :initial-tab="
          route.query.tab === 'source'
            ? 'source'
            : route.query.tab === 'portrait' || typeof route.query.requirement === 'string'
              ? 'portrait'
              : undefined
        "
        @close="closeJob"
        @changed="reload++"
      />
    </template>
  </ManagementPage>
</template>

<style scoped>
.job-row-identity,
.job-row-progress {
  gap: 3px;
}
.job-row-truncate {
  display: block;
  min-width: 0;
  max-width: 100%;
  overflow: hidden;
  white-space: nowrap;
  text-overflow: ellipsis;
}
.job-pay-highlights {
  display: flex;
  align-items: baseline;
  gap: 6px;
}
.job-pay-highlights small {
  flex: none;
  color: var(--quiet);
  font-size: var(--font-size-caption);
  white-space: nowrap;
}
.job-row-identity .record-name {
  text-align: start;
}
.job-row-organization {
  color: var(--candidate-teal);
  font-weight: var(--font-weight-medium);
}
.job-row-facts,
.job-position-facts {
  margin: 0;
  min-width: 0;
}
.job-row-facts {
  display: grid;
  gap: 3px;
}
.job-row-identity .job-row-facts > div,
.job-position-facts > div {
  display: grid;
  grid-template-columns: max-content minmax(0, 1fr);
  align-items: baseline;
  gap: 6px;
}
.job-terms-facts {
  grid-template-columns: minmax(5em, max-content) minmax(0, 1fr);
  align-items: baseline;
  column-gap: 6px;
}
.job-row-facts > div,
.job-position-facts > div {
  min-width: 0;
}
.job-row-facts dt,
.job-position-facts dt {
  color: var(--quiet);
}
.job-row-facts dd,
.job-position-facts dd {
  min-width: 0;
  margin: 1px 0 0;
  overflow-wrap: anywhere;
}
.job-position-facts {
  display: grid;
  grid-template-columns: repeat(2, minmax(0, 1fr));
  gap: 3px 12px;
}
.job-position-facts > :first-child {
  grid-column: 1 / -1;
}
.job-salary,
.job-publish-blocker {
  color: var(--candidate-orange);
}
.job-salary,
.job-headcount,
[data-urgency] {
  font-weight: var(--font-weight-semibold);
}
[data-urgency='1'] {
  color: color-mix(in srgb, var(--candidate-green) 92%, var(--paper));
}
[data-urgency='2'] {
  color: var(--candidate-orange);
}
[data-urgency='3'] {
  color: color-mix(in srgb, var(--candidate-red) 85%, var(--ink));
}
.job-headcount {
  color: var(--candidate-blue);
}
.job-salary,
.job-position-facts dd {
  font-variant-numeric: tabular-nums;
}
.job-publish-blocker {
  display: -webkit-box;
  overflow: hidden;
  -webkit-box-orient: vertical;
  -webkit-line-clamp: 2;
}
.publish-outcome ul {
  margin: 4px 0 0;
  padding-inline-start: 1.25em;
}
.job-workspace :deep(.register-table td :is(.record-status, .cell-actions .text-button)) {
  font-weight: var(--font-weight-regular);
}
@media (width > 880px) {
  .job-workspace :deep(.register-table tbody td) {
    vertical-align: top;
  }
  .job-workspace :deep(.register-table td.check-column input) {
    margin: 2px 0 0;
    vertical-align: top;
  }
}
@media (width <= 880px) {
  .job-workspace :deep(.register-table td.check-column) {
    position: absolute;
    inset: 8px 6px auto auto;
    padding: 0;
  }
  .job-workspace :deep(.register-table td.check-column label) {
    display: grid;
    place-items: center;
    inline-size: 28px;
    block-size: 28px;
  }
  .job-workspace :deep(.register-table td.check-column .mobile-cell-label) {
    display: none;
  }
  .job-workspace :deep(.register-table td[data-column='title']) {
    padding-inline-end: 36px;
  }
  .job-workspace :deep(.register-table td:is([data-column='position'], [data-column='terms'])) {
    grid-column: 1 / -1;
  }
}
</style>
