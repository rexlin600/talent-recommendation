<script setup lang="ts">
import { computed, defineAsyncComponent, ref, useTemplateRef, watch } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { Link } from '@element-plus/icons-vue'
import { talentApi, talentErrorMessage, talentJobSearchLabel, talentJobSearchLabels, talentStateLabels, type TalentList, type TalentSearch, type TalentSummary } from '../../api/talents'
import FilterBar from '../../components/management/FilterBar.vue'
import ManagementPage from '../../components/management/ManagementPage.vue'
import RecordTable from '../../components/management/RecordTable.vue'
import RecordStatus from '../../components/management/RecordStatus.vue'
import RecordTime from '../../components/management/RecordTime.vue'
import type { FilterField } from '../../components/management/useRegister'
import { isTalentExampleView } from '../../router/workspaces'
import ResumeHistoryPreview from '../resumes/ResumeHistoryPreview.vue'
import { focusResumeTarget, resumeEducationLabel, resumeLocationLabel } from '../resumes/resumePresentation'
import TalentArchive from './TalentArchive.vue'
import TalentListIdentity from './TalentListIdentity.vue'
import { talentJobPeriod } from './talentPresentation'

const TalentExampleWorkspace = defineAsyncComponent(() => import('./TalentExampleWorkspace.vue'))
const route = useRoute()
const router = useRouter()
const talentId = computed(() => typeof route.query.id === 'string' ? route.query.id : '')
const examples = computed(() => isTalentExampleView(route.query))
const directory = useTemplateRef<InstanceType<typeof ManagementPage>>('directory')
const filter = ref<Record<string, string>>({})
const tab = ref('')
const page = ref(1)
const pageSize = ref(window.matchMedia('(width > 880px) and (min-height: 1000px)').matches ? 20 : 10)
const result = ref<TalentList>()
const busy = ref(false)
const error = ref('')
const refresh = ref(0)
const states = [1, 2, 3, 4] as const
const educationLevels = [1, 2, 3, 4, 5, 6].map(resumeEducationLabel)
const quick: FilterField[] = [
  { key: 'q', label: '搜索人才', type: 'search', placeholder: '姓名、人才 ID、任职公司、任职职位' },
  { key: 'city', label: '所在地' },
  { key: 'education', label: '学历', options: educationLevels },
]
const advanced: FilterField[] = [
  { key: 'school', label: '毕业院校' },
  { key: 'company', label: '任职公司' },
  { key: 'position', label: '任职职位' },
  { key: 'expectedCity', label: '期望城市' },
  { key: 'jobSearchStatus', label: '求职状态', options: [...talentJobSearchLabels] },
]
const columns = [
  { key: 'candidate', label: '基本信息', width: 226, minWidth: 190, grow: true, required: true },
  { key: 'location', label: '所在地', width: 106, minWidth: 76 },
  { key: 'work', label: '最近任职', width: 310, minWidth: 230, grow: true },
  { key: 'intent', label: '求职意向', width: 164, minWidth: 118, grow: true },
  { key: 'state', label: '档案状态', width: 112, minWidth: 105, required: true },
  { key: 'source', label: '主简历', width: 100, minWidth: 80 },
  { key: 'updatedAt', label: '更新时间', width: 108, minWidth: 91 },
  { key: 'actions', label: '操作', width: 77, minWidth: 76, required: true },
]
const tabs = computed(() => {
  const counts = result.value?.stateCounts
  return [
    { value: '', label: '全部人才', count: states.reduce((total, state) => total + (counts?.[state] ?? 0), 0) },
    ...states.map(state => ({ value: String(state), label: talentStateLabels[state], count: counts?.[state] ?? 0 })),
  ]
})
const filtered = computed(() => Boolean(tab.value) || Object.values(filter.value).some(Boolean))
const query = computed<TalentSearch>(() => {
  const filters = filter.value
  const degree = educationLevels.indexOf(filters.education ?? '')
  const jobSearchStatus = talentJobSearchLabels.findIndex(label => label === filters.jobSearchStatus)
  return {
    pageNo: page.value, pageSize: pageSize.value,
    q: filters.q, city: filters.city, school: filters.school, company: filters.company,
    position: filters.position, expectedCity: filters.expectedCity,
    educationLevel: degree >= 0 ? degree + 1 : undefined,
    jobSearchStatus: jobSearchStatus >= 0 ? jobSearchStatus : undefined,
    state: states.find(state => String(state) === tab.value),
    updatedFrom: filters.from ? new Date(filters.from + '+08:00').toISOString() : undefined,
    updatedTo: filters.to ? new Date(Date.parse(filters.to + '+08:00') + 60_000).toISOString() : undefined,
  }
})

function findInDirectory<T extends HTMLElement>(selector: string) {
  return (directory.value?.$el as HTMLElement | undefined)?.querySelector<T>(selector)
}

function clearSearch() {
  tab.value = ''
  filter.value = {}
  findInDirectory<HTMLInputElement>('input[aria-label="搜索人才"]')?.focus()
}

function closeArchive() {
  void router.replace({ name: 'talents' })
}

watch([examples, talentId], ([demo, id], [wasDemo, previousId]) => {
  if (!demo && !id && (wasDemo || previousId) && document.activeElement === document.body) {
    const heading = findInDirectory<HTMLElement>('h1')
    if (heading) focusResumeTarget(heading)
  }
}, { flush: 'post' })
watch([filter, tab, pageSize], () => { page.value = 1 }, { flush: 'sync' })
watch([examples, query, refresh], async ([demo, params], _, cleanup) => {
  if (demo) return
  const request = new AbortController()
  cleanup(() => request.abort())
  busy.value = true
  error.value = ''
  try {
    const data = await talentApi.search(params, request.signal)
    if (request.signal.aborted) return
    const lastPage = Math.max(1, Math.ceil(data.total / data.pageSize))
    if (page.value > lastPage) page.value = lastPage
    else result.value = data
  } catch (cause) {
    if (!request.signal.aborted) error.value = talentErrorMessage(cause, '无法读取人才档案，请重新加载。')
  } finally {
    if (!request.signal.aborted) busy.value = false
  }
}, { immediate: true })

function workHistory(row: TalentSummary) {
  const period = talentJobPeriod(row, 'list')
  const organization = row.company ?? ''
  const description = row.position ?? ''
  return period || organization || description ? [{ period, periodTitle: talentJobPeriod(row), organization, description }] : []
}
</script>

<template>
  <TalentExampleWorkspace v-if="examples" />
  <ManagementPage v-else ref="directory" v-model="tab" class="resume-workspace talent-directory" title="人才管理"
    :tabs="tabs" :show-storage-status="false" :aria-busy="busy">
    <template #actions>
      <RouterLink class="register-button" :to="{ name: 'talents', query: { view: 'examples' } }">本地示例</RouterLink>
      <RouterLink class="register-button primary" :to="{ name: 'resumes', query: { status: '待复核' } }"><Link aria-hidden="true" />处理简历归属</RouterLink>
    </template>
    <div v-if="error" class="register-warning" role="alert">
      {{ error }}<button class="text-button" type="button" @click="refresh++">重新加载</button>
    </div>
    <FilterBar v-model="filter" :quick="quick" :advanced="advanced" quick-date-range
      :date-range="{ label: '更新时间', from: '更新时间（起）', to: '更新时间（止）' }" />
    <RecordTable v-model:page="page" v-model:page-size="pageSize" table-id="talent-directory" enforce-min-widths label="人才档案"
      :columns="columns" :rows="busy || error ? [] : result?.list ?? []" :total="result?.total ?? 0" :busy="busy"
      :empty="error ? '暂时无法显示人才' : filtered ? '没有符合条件的人才' : '暂无人才档案'">
      <template #summary>人才档案</template>
      <template #cell="{ row, column }">
        <TalentListIdentity v-if="column === 'candidate'" :row="row" />
        <span v-else-if="column === 'location'">{{ resumeLocationLabel(row.currentLocation) || '—' }}</span>
        <ResumeHistoryPreview v-else-if="column === 'work'" :entries="workHistory(row)" />
        <div v-else-if="column === 'intent'" class="cell-block talent-intent">
          <strong v-if="row.expectedTitle">{{ row.expectedTitle }}</strong>
          <small v-if="row.expectedCity">{{ row.expectedCity }}</small>
          <span v-if="!row.expectedTitle && !row.expectedCity">—</span>
        </div>
        <div v-else-if="column === 'state'" class="cell-block talent-lifecycle">
          <RecordStatus :status="talentStateLabels[row.state]" />
          <small>{{ row.jobSearchStatus ? talentJobSearchLabel(row.jobSearchStatus) : '求职状态未知' }}</small>
        </div>
        <div v-else-if="column === 'source'" class="cell-block">
          <RouterLink v-if="row.primaryResumeId" class="text-button talent-record-id"
            :aria-label="'查看主简历 #' + row.primaryResumeId" :to="{ name: 'resumes', query: { id: row.primaryResumeId } }">
            #{{ row.primaryResumeId }}
          </RouterLink>
          <span v-else class="secondary">未设置</span>
        </div>
        <RecordTime v-else-if="column === 'updatedAt'" :value="row.updatedAt ?? ''" />
        <div v-else class="cell-actions">
          <RouterLink class="text-button" :to="{ name: 'talents', query: { id: row.id } }">详情</RouterLink>
        </div>
      </template>
      <template v-if="filtered && !error" #empty><button type="button" class="text-button" @click="clearSearch">查看全部人才</button></template>
    </RecordTable>
    <template #dialog>
      <TalentArchive v-if="talentId" :id="talentId" @close="closeArchive" />
    </template>
  </ManagementPage>
</template>

<style scoped>
.talent-directory :deep(.register-actions > .register-button) { text-decoration: none; }
.talent-directory :deep(:is(.record-name, .cell-actions a):not(:hover, :focus-visible)) { text-decoration: none; }
.talent-record-id { overflow-wrap: anywhere; font-variant-numeric: tabular-nums; }
.talent-intent strong { color: var(--candidate-purple); font-weight: var(--font-weight-strong); }
.talent-lifecycle small { color: var(--quiet); font-size: var(--font-size-caption); }
@media (max-width: 880px) {
  .talent-directory :deep(.resume-history-summary .tracks) { grid-template-columns: minmax(0, 1fr); }
}
@media (max-width: 530px) {
  .talent-directory :deep(.register-pagination > div) { gap: 5px; }
}
</style>
