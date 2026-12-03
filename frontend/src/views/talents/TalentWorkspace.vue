<script setup lang="ts">
import { computed, defineAsyncComponent, ref, useTemplateRef, watch } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { ArrowRight, DataAnalysis, Link } from '@element-plus/icons-vue'
import { talentApi, talentErrorMessage, talentJobSearchLabel, talentJobSearchLabels, talentProfileStatus, talentStateLabels, type TalentList, type TalentSearch } from '../../api/talents'
import FilterBar from '../../components/management/FilterBar.vue'
import ManagementPage from '../../components/management/ManagementPage.vue'
import RecordTable from '../../components/management/RecordTable.vue'
import RecordStatus from '../../components/management/RecordStatus.vue'
import RecordTime from '../../components/management/RecordTime.vue'
import type { FilterField } from '../../components/management/useRegister'
import { isTalentExampleView } from '../../router/workspaces'
import { focusResumeTarget, resumeEducationLabel, resumeLocationLabel } from '../resumes/resumePresentation'
import TalentArchive from './TalentArchive.vue'
import TalentListIdentity from './TalentListIdentity.vue'
import TalentHighlights from './TalentHighlights.vue'
import { salaryLabel, talentJobPeriod } from './talentPresentation'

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
  { key: 'candidate', label: '人才档案', width: 248, minWidth: 169, grow: true, required: true },
  { key: 'work', label: '最近任职', width: 207, minWidth: 138, grow: true },
  { key: 'portrait', label: '画像摘要', width: 360, minWidth: 215, grow: true, insertBefore: 'state' },
  { key: 'state', label: '档案 / 画像', width: 108, minWidth: 91, required: true },
  { key: 'actions', label: '操作', width: 92, minWidth: 80, required: true },
  { key: 'intent', label: '求职意向', width: 148, minWidth: 118, defaultHidden: true },
  { key: 'workYears', label: '累计工龄', width: 90, minWidth: 76, defaultHidden: true },
  { key: 'location', label: '所在地', width: 90, minWidth: 76, defaultHidden: true },
  { key: 'source', label: '主简历', width: 100, minWidth: 80, defaultHidden: true },
  { key: 'updatedAt', label: '更新时间', width: 108, minWidth: 91, defaultHidden: true },
]
const tabs = computed(() => {
  const counts = result.value?.stateCounts
  return [
    { value: '', label: '全部人才', count: states.reduce((total, state) => total + (counts?.[state] ?? 0), 0) },
    ...states.map(state => ({ value: String(state), label: talentStateLabels[state], count: counts?.[state] ?? 0 })),
  ]
})
const pageOverview = computed(() => {
  const rows = result.value?.list ?? []
  const published = rows.filter(row => row.profileState === 2 && (row.profileVersion ?? 0) > 0)
  return {
    total: rows.length,
    published: published.length,
    highlights: published.filter(row => row.profileHighlights?.length).length,
    skills: published.filter(row => row.profileSkills?.length).length,
    assessments: published.filter(row => row.profileRiskSummary != null).length,
  }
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
    <section v-if="!busy && !error && pageOverview.total" class="portrait-page-overview" aria-label="本页画像概览">
      <div class="overview-title"><DataAnalysis aria-hidden="true" /><h2>本页画像</h2></div>
      <dl>
        <div><dt>已发布</dt><dd>{{ pageOverview.published }}<small> / {{ pageOverview.total }} 人</small></dd></div>
        <div><dt>有优势记录</dt><dd>{{ pageOverview.highlights }}<small> 人</small></dd></div>
        <div><dt>有技能记录</dt><dd>{{ pageOverview.skills }}<small> 人</small></dd></div>
        <div><dt>已评估风险</dt><dd>{{ pageOverview.assessments }}<small> 人</small></dd></div>
      </dl>
    </section>
    <RecordTable v-model:page="page" v-model:page-size="pageSize" table-id="talent-directory" enforce-min-widths label="人才档案"
      :columns="columns" :rows="busy || error ? [] : result?.list ?? []" :total="result?.total ?? 0" :busy="busy"
      :empty="error ? '暂时无法显示人才' : filtered ? '没有符合条件的人才' : '暂无人才档案'">
      <template #summary>人才档案</template>
      <template #cell="{ row, column }">
        <TalentListIdentity v-if="column === 'candidate'" :row="row" />
        <span v-else-if="column === 'location'">{{ resumeLocationLabel(row.currentLocation) || '—' }}</span>
        <div v-else-if="column === 'work'" class="work-facts">
          <strong v-if="row.position">{{ row.position }}</strong>
          <span v-if="row.company" class="work-company">{{ row.company }}</span>
          <small v-if="talentJobPeriod(row, 'list')" :title="talentJobPeriod(row)">{{ talentJobPeriod(row, 'list') }}</small>
          <span v-if="!row.position && !row.company && !talentJobPeriod(row, 'list')" class="secondary">暂无已确认任职记录</span>
        </div>
        <TalentHighlights v-else-if="column === 'portrait'" :row="row" />
        <div v-else-if="column === 'intent'" class="cell-block talent-intent">
          <strong v-if="row.expectedTitle">{{ row.expectedTitle }}</strong>
          <small v-if="row.expectedCity">{{ row.expectedCity }}</small>
          <small v-if="salaryLabel(row)">{{ salaryLabel(row) }}</small>
          <small v-if="row.noticePeriodDays != null">{{ row.noticePeriodDays }} 天可到岗</small>
          <small v-if="row.jobSearchStatus">{{ talentJobSearchLabel(row.jobSearchStatus) }}</small>
          <span v-if="!row.expectedTitle && !row.expectedCity && !row.jobSearchStatus && !salaryLabel(row) && row.noticePeriodDays == null">—</span>
        </div>
        <span v-else-if="column === 'workYears'">{{ row.profileState === 2 && row.totalWorkYears != null ? row.totalWorkYears + ' 年' : '—' }}</span>
        <div v-else-if="column === 'state'" class="cell-block talent-lifecycle">
          <RecordStatus :status="talentStateLabels[row.state]" />
          <span class="edition-state" :class="{ published: row.profileState === 2 }">
            <span class="edition-dot" aria-hidden="true" />
            画像{{ talentProfileStatus(row.profileState).status }}
            <small v-if="row.profileVersion && row.profileState === 2">v{{ row.profileVersion }}</small>
          </span>
        </div>
        <div v-else-if="column === 'source'" class="cell-block">
          <RouterLink v-if="row.primaryResumeId" class="text-button talent-record-id"
            :aria-label="'查看主简历 #' + row.primaryResumeId" :to="{ name: 'resumes', query: { id: row.primaryResumeId } }">
            #{{ row.primaryResumeId }}
          </RouterLink>
          <span v-else class="secondary">未设置</span>
        </div>
        <RecordTime v-else-if="column === 'updatedAt'" :value="row.updatedAt ?? ''" />
        <div v-else class="cell-actions talent-open">
          <RouterLink class="text-button" :to="{ name: 'talents', query: { id: row.id } }">查看详情<ArrowRight aria-hidden="true" /></RouterLink>
          <RouterLink v-if="row.primaryResumeId" class="talent-source-link" :aria-label="'查看主简历 #' + row.primaryResumeId"
            :to="{ name: 'resumes', query: { id: row.primaryResumeId } }">主简历</RouterLink>
        </div>
      </template>
      <template v-if="filtered && !error" #empty><button type="button" class="text-button" @click="clearSearch">查看全部人才</button></template>
    </RecordTable>
    <template #dialog>
      <TalentArchive v-if="talentId" :id="talentId" @close="closeArchive" @changed="refresh++" />
    </template>
  </ManagementPage>
</template>

<style scoped>
.portrait-page-overview { display: flex; align-items: stretch; gap: 18px; margin: 1px 12px 7px;
  border: 1px solid var(--rule); border-radius: 7px; overflow: hidden; background: color-mix(in srgb, var(--accent-soft) 35%, var(--paper)); }
.overview-title { display: flex; align-items: center; gap: 6px; padding: 7px 11px; background: var(--accent-soft); color: var(--accent); }
.overview-title svg { width: 17px; height: 17px; }
.overview-title h2 { margin: 0; font-size: var(--font-size-subheading); font-weight: var(--font-weight-bold); }
.portrait-page-overview dl, .portrait-page-overview dl > div { display: flex; gap: 8px; align-items: baseline; }
.portrait-page-overview dl { margin: 0; gap: clamp(14px, 3vw, 44px); padding: 7px 9px 7px 0; flex-wrap: wrap; }
.portrait-page-overview dt, .portrait-page-overview small { color: var(--quiet); font-size: var(--font-size-meta); }
.portrait-page-overview dd { margin: 0; font-variant-numeric: tabular-nums; color: var(--candidate-teal); font-size: var(--font-size-emphasis); font-weight: var(--font-weight-bold); }
.portrait-page-overview dl > div:nth-child(2) dd { color: var(--candidate-orange); }
.portrait-page-overview dl > div:nth-child(3) dd { color: var(--candidate-purple); }
.portrait-page-overview small { font-weight: var(--font-weight-regular); }
.talent-directory :deep(.register-actions > .register-button) { text-decoration: none; }
.talent-directory :deep(:is(.record-name, .cell-actions a):not(:hover, :focus-visible)) { text-decoration: none; }
.talent-record-id { overflow-wrap: anywhere; font-variant-numeric: tabular-nums; }
.talent-intent strong { color: var(--candidate-purple); font-weight: var(--font-weight-strong); }
.talent-lifecycle { align-items: flex-start; gap: 6px; }
.edition-state { display: inline-flex; align-items: center; flex-wrap: wrap; gap: 4px; color: var(--quiet); font-size: var(--font-size-meta); }
.edition-state.published { color: var(--candidate-teal); }
.edition-dot { flex: 0 0 5px; height: 5px; background: currentColor; border-radius: 50%; }
.edition-state small { font-size: var(--font-size-caption); font-variant-numeric: tabular-nums; }
.work-facts { display: grid; gap: 4px; line-height: var(--line-height-body); }
.work-facts strong { font-size: var(--font-size-subheading); color: var(--ink); font-weight: var(--font-weight-bold); }
.work-company { color: var(--candidate-teal); }
.work-facts small { color: var(--quiet); font-size: var(--font-size-meta); font-variant-numeric: tabular-nums; }
.talent-open { align-items: flex-start; flex-direction: column; gap: 7px; }
.talent-open .text-button { display: inline-flex; align-items: center; gap: 3px; }
.talent-open svg { width: 11px; height: 11px; }
.talent-source-link { color: var(--quiet); font-size: var(--font-size-meta); text-decoration-thickness: 1px; text-underline-offset: 2px; }
.talent-directory :deep(.register-table td[data-column='portrait']) {
  background: color-mix(in srgb, var(--accent-soft) 24%, transparent);
  border-inline: 1px solid var(--soft-rule);
}
@media (width > 880px) {
  .talent-directory :deep(.register-table th) { color: var(--ink); background: #edf4f0; }
  .talent-directory :deep(.register-table td) { padding: 12px; height: 84px; }
  .talent-directory :deep(.register-table td:is([data-column='candidate'], [data-column='work'])) { vertical-align: middle; }
  .talent-directory :deep(.register-table th[data-column='portrait']) { color: var(--accent); background: #e1eee6; }
}
@media (max-width: 880px) {
  .talent-directory :deep(.register-table tr) { gap: 8px 10px; padding: 12px; }
  .talent-directory :deep(.register-table td[data-column='portrait']) { grid-column: 1 / -1; padding: 8px 10px; border: 0; border-radius: 6px; }
  .talent-directory :deep(.register-table td[data-column='candidate']) { padding-bottom: 8px; border-bottom: 1px solid var(--soft-rule); }
  .talent-directory .talent-open { align-items: center; flex-direction: row; gap: 18px; }
}
@media (max-width: 530px) {
  .portrait-page-overview { gap: 8px; margin-inline: 4px; flex-direction: column; }
  .overview-title { padding: 5px 9px; }
  .portrait-page-overview dl { justify-content: space-between; gap: 6px; padding: 0 9px 8px; }
  .portrait-page-overview dl > div { flex-direction: column; gap: 2px; }
  .talent-directory :deep(.register-pagination > div) { gap: 5px; }
}
</style>
