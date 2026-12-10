<script setup lang="ts">
import { computed, defineAsyncComponent, nextTick, ref, useTemplateRef, watch } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { Link } from '@element-plus/icons-vue'
import { talentApi, talentErrorMessage, talentJobSearchLabel, talentJobSearchLabels, talentStateLabels, type TalentList, type TalentSearch, type TalentSummary } from '../../api/talents'
import FilterBar from '../../components/management/FilterBar.vue'
import ManagementPage from '../../components/management/ManagementPage.vue'
import RecordTable from '../../components/management/RecordTable.vue'
import type { FilterField } from '../../components/management/useRegister'
import { isTalentExampleView } from '../../router/workspaces'
import { focusResumeTarget, resumeEducationLabel } from '../resumes/resumePresentation'
import TalentArchive from './TalentArchive.vue'
import TalentListIdentity from './TalentListIdentity.vue'
import TalentRebuildDialog from './TalentRebuildDialog.vue'
import TalentRiskTags from './TalentRiskTags.vue'
import { sharedRiskDimension } from '../../domain/sharedPortrait'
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
const rebuildTarget = ref<TalentSummary>()
const rebuildNotice = ref('')
let rebuildTrigger: HTMLElement | null = null
const states = [1, 2, 3, 4] as const
const educationLevels = [1, 2, 3, 4, 5, 6].map(resumeEducationLabel)
const quick: FilterField[] = [
  { key: 'q', label: '搜索人才', type: 'search', placeholder: '姓名、人才 ID、任职公司、任职岗位' },
  { key: 'city', label: '所在地' },
  { key: 'education', label: '学历', options: educationLevels },
]
const advanced: FilterField[] = [
  { key: 'school', label: '毕业院校' },
  { key: 'company', label: '任职公司' },
  { key: 'position', label: '任职岗位' },
  { key: 'expectedCity', label: '期望城市' },
  { key: 'jobSearchStatus', label: '求职状态', options: [...talentJobSearchLabels] },
]
const columns = [
  { key: 'candidate', label: '基本信息', width: 222, minWidth: 182, grow: true, required: true },
  { key: 'intent', label: '求职意向', width: 157, minWidth: 124, grow: true },
  { key: 'work', label: '最近任职', width: 199, minWidth: 157, grow: true },
  { key: 'industry', label: '行业', width: 108, minWidth: 80, insertBefore: 'portrait' },
  { key: 'position', label: '岗位', width: 126, minWidth: 88, insertBefore: 'portrait' },
  { key: 'roleTags', label: '岗位标签', width: 168, minWidth: 126, insertBefore: 'portrait' },
  { key: 'portrait', label: '个人优势', width: 274, minWidth: 196, grow: true },
  { key: 'risk', label: sharedRiskDimension.title, width: 153, minWidth: 114 },
  { key: 'actions', label: '操作', width: 122, minWidth: 108, required: true },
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

function published(row: TalentSummary) {
  return row.profileState === 2 && (row.profileVersion ?? 0) > 0
}

function canRequestRebuild(row: TalentSummary) {
  return row.state === 1 && row.primaryResumeId && [2, 4, 6].includes(row.profileState ?? 0)
}

function intentFields(row: TalentSummary) {
  return [
    { label: '城市', value: row.expectedCity },
    { label: '薪资', value: salaryLabel(row), tone: 'salary' },
    { label: '到岗', value: row.noticePeriodDays == null ? '' : row.noticePeriodDays === 0 ? '随时' : row.noticePeriodDays + ' 天内' },
    { label: '求职状态', value: row.jobSearchStatus == null ? '' : talentJobSearchLabel(row.jobSearchStatus) },
  ].filter(field => field.value)
}

function requestRebuild(row: TalentSummary, event: MouseEvent) {
  rebuildTrigger = event.currentTarget as HTMLElement
  rebuildNotice.value = ''
  rebuildTarget.value = row
}

async function closeRebuild(reload: boolean) {
  const trigger = rebuildTrigger
  rebuildTarget.value = undefined
  rebuildTrigger = null
  if (reload) refresh.value++
  await nextTick()
  if (trigger?.isConnected) trigger.focus({ preventScroll: true })
  else {
    const heading = findInDirectory<HTMLElement>('h1')
    if (heading) focusResumeTarget(heading)
  }
}

function rebuildSubmitted() {
  rebuildNotice.value = '重建请求已登记。'
  void closeRebuild(true)
}

watch([examples, talentId], ([demo, id], [wasDemo, previousId]) => {
  if (demo || id) {
    rebuildTarget.value = undefined
    rebuildTrigger = null
  }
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
    <p v-if="rebuildNotice" class="drawer-note" role="status">{{ rebuildNotice }}</p>
    <FilterBar v-model="filter" :quick="quick" :advanced="advanced" quick-date-range
      :date-range="{ label: '更新时间', from: '更新时间（起）', to: '更新时间（止）' }" />
    <RecordTable v-model:page="page" v-model:page-size="pageSize" table-id="talent-directory" enforce-min-widths label="人才档案"
      :columns="columns" :rows="busy || error ? [] : result?.list ?? []" :total="result?.total ?? 0" :busy="busy"
      :empty="error ? '暂时无法显示人才' : filtered ? '没有符合条件的人才' : '暂无人才档案'">
      <template #summary>人才档案</template>
      <template #cell="{ row, column }">
        <TalentListIdentity v-if="column === 'candidate'" :row="row" />
        <div v-else-if="column === 'intent'" class="intent-facts">
          <strong v-if="row.expectedTitle">{{ row.expectedTitle }}</strong>
          <dl v-if="intentFields(row).length" class="intent-fields">
            <div v-for="field in intentFields(row)" :key="field.label">
              <dt>{{ field.label }}</dt><dd :data-tone="field.tone">{{ field.value }}</dd>
            </div>
          </dl>
          <span v-else-if="!row.expectedTitle" class="secondary">未填写求职意向</span>
        </div>
        <div v-else-if="column === 'work'" class="work-facts">
          <strong v-if="row.position">{{ row.position }}</strong>
          <span v-if="row.company" class="work-company">{{ row.company }}</span>
          <small v-if="talentJobPeriod(row, 'list')" :title="talentJobPeriod(row)">{{ talentJobPeriod(row, 'list') }}</small>
          <span v-if="!row.position && !row.company && !talentJobPeriod(row, 'list')" class="secondary">暂无已确认任职记录</span>
        </div>
        <template v-else-if="column === 'industry' || column === 'position'">
          <span v-if="(column === 'industry' ? row.industries : row.positions)?.length">
            {{ (column === 'industry' ? row.industries : row.positions)?.join('、') }}
          </span>
          <span v-else class="secondary">—</span>
        </template>
        <template v-else-if="column === 'roleTags'">
          <ul v-if="row.profileRoleTags?.length" class="talent-role-tags" aria-label="岗位标签" role="list">
            <li v-for="tag in row.profileRoleTags" :key="tag">{{ tag }}</li>
          </ul>
          <span v-else class="secondary">—</span>
        </template>
        <template v-else-if="column === 'portrait'">
          <ul v-if="published(row) && row.profileHighlights?.length" class="talent-advantages">
            <li v-for="title in row.profileHighlights.slice(0, 2)" :key="title">{{ title }}</li>
          </ul>
          <span v-else class="secondary">{{ published(row) ? '暂无已提炼亮点' : '画像尚未发布' }}</span>
        </template>
        <template v-else-if="column === 'risk'">
          <TalentRiskTags v-if="published(row) && row.profileRiskSummary?.labels.length" :labels="row.profileRiskSummary.labels" />
          <span v-else class="secondary">—</span>
        </template>
        <div v-else-if="column === 'actions'" class="cell-actions talent-open">
          <RouterLink class="text-button" :to="{ name: 'talents', query: { id: row.id } }">详情</RouterLink>
          <button v-if="canRequestRebuild(row)" class="text-button talent-rebuild" type="button" :aria-label="'请求重新生成 ' + (row.name || '人才') + ' 的画像'"
            aria-haspopup="dialog" @click="requestRebuild(row, $event)">重新生成</button>
        </div>
      </template>
      <template v-if="filtered && !error" #empty><button type="button" class="text-button" @click="clearSearch">查看全部人才</button></template>
    </RecordTable>
    <template #dialog>
      <TalentArchive v-if="talentId" :id="talentId" @close="closeArchive" @changed="refresh++" />
      <TalentRebuildDialog v-else-if="rebuildTarget" :row="rebuildTarget" @close="closeRebuild" @submitted="rebuildSubmitted" />
    </template>
  </ManagementPage>
</template>

<style scoped>
.talent-directory :deep(.register-actions > .register-button) { text-decoration: none; }
.talent-directory :deep(:is(.record-name, .cell-actions a):not(:hover, :focus-visible)) { text-decoration: none; }
.intent-facts { display: grid; align-content: start; justify-items: start; gap: 4px; min-width: 0; }
.intent-facts strong { color: var(--ink); font-weight: var(--font-weight-semibold); }
.intent-fields { display: grid; grid-template-columns: auto minmax(0, 1fr); gap: 3px 7px; margin: 0; }
.intent-fields div { display: grid; grid-column: 1 / -1; grid-template-columns: subgrid; align-items: baseline; }
.intent-fields dt { color: var(--quiet); font-size: var(--font-size-meta); }
.intent-fields dd { margin: 0; }
.intent-fields dd[data-tone='salary'] { color: var(--candidate-orange); font-weight: var(--font-weight-semibold); font-variant-numeric: tabular-nums; }
.talent-advantages { margin: 0; padding-inline-start: 1em; display: grid; gap: 5px; line-height: var(--line-height-body); }
.talent-advantages li::marker { color: var(--candidate-teal); }
.work-facts { display: grid; gap: 4px; line-height: var(--line-height-body); }
.work-facts strong { font-size: var(--font-size-subheading); color: var(--ink); font-weight: var(--font-weight-bold); }
.work-company { color: var(--candidate-teal); }
.work-facts small { color: var(--quiet); font-size: var(--font-size-meta); font-variant-numeric: tabular-nums; }
.talent-role-tags { display: flex; flex-wrap: wrap; gap: 4px; margin: 0; padding: 0; list-style: none; }
.talent-role-tags li {
  max-width: 100%; padding: 2px 7px; border-radius: 4px;
  background: color-mix(in srgb, var(--candidate-teal) 9%, var(--paper));
  color: var(--candidate-teal); font-size: var(--font-size-meta); line-height: var(--line-height-body);
  overflow-wrap: anywhere;
}
.talent-open { align-items: center; flex-wrap: nowrap; gap: 10px; }
.talent-rebuild { color: var(--quiet); }
.talent-rebuild:hover { color: var(--accent); }
@media (width > 880px) {
  .talent-directory :deep(.register-table td) { padding: 12px; height: 84px; }
  .talent-directory :deep(.register-table td:is([data-column='candidate'], [data-column='intent'], [data-column='work'])) { vertical-align: middle; }
}
@media (max-width: 880px) {
  .talent-directory :deep(.register-table tr) { gap: 8px 10px; padding: 12px; }
  .talent-directory :deep(.register-table tbody tr) { grid-template-columns: minmax(0, 1fr) minmax(0, 1fr); }
  .talent-directory :deep(.register-table td:is([data-column='roleTags'], [data-column='portrait'], [data-column='risk'])) { grid-column: 1 / -1; }
  .talent-directory :deep(.register-table td[data-column='actions']) { border-top: 1px solid var(--soft-rule); padding-top: 7px; }
}
@media (max-width: 530px) {
  .talent-directory :deep(.register-pagination > div) { gap: 5px; }
}
</style>
