<script setup lang="ts">
import { computed, ref, watch } from 'vue'
import { List, Plus } from '@element-plus/icons-vue'
import { useRoute, useRouter } from 'vue-router'
import { availability, channels, current, dateLabel, degrees, matches, normalize, resumeStates, type Resume } from '../../domain/recruitment'
import { useRecruitment } from '../../stores/recruitment'
import FilterBar from '../../components/management/FilterBar.vue'
import HistoryEntries from '../../components/management/HistoryEntries.vue'
import ManagementPage from '../../components/management/ManagementPage.vue'
import RecordDrawer from '../../components/management/RecordDrawer.vue'
import ProfileAvatar from '../../components/management/ProfileAvatar.vue'
import ProfileMetadata from '../../components/management/ProfileMetadata.vue'
import RecordStatus from '../../components/management/RecordStatus.vue'
import RecordTable from '../../components/management/RecordTable.vue'
import RecordTime from '../../components/management/RecordTime.vue'
import { type FilterField, useRegister } from '../../components/management/useRegister'
import ResumeImport from './ResumeImport.vue'
import ResumeDetail from './ResumeDetail.vue'

const store = useRecruitment()
const route = useRoute()
const router = useRouter()
const filter = ref<Record<string, string>>({})
const panel = ref<'import' | 'tasks' | ''>('')
const batchId = ref('')
const tasksPage = ref(1)
const tasksPerPage = 10
const batches = computed(() => store.data.batches.slice((tasksPage.value - 1) * tasksPerPage, tasksPage.value * tasksPerPage))
const activeBatch = computed(() => store.data.batches.find(batch => batch.id === batchId.value))
const batchRows = computed(() => activeBatch.value?.resumeIds.flatMap(id => store.data.resumes.find(row => row.id === id) ?? []) ?? [])
const selected = ref<string[]>([])
const detail = computed(() => store.ready ? store.data.resumes.find(row => row.id === route.query.id) : undefined)
const missing = computed(() => Boolean(route.query.id) && store.ready && !detail.value && !store.storageError)

const quick: FilterField[] = [
  { key: 'query', label: '搜索简历', type: 'search', placeholder: '姓名、手机、ID、公司、职位' },
  { key: 'source', label: '来源', options: channels },
  { key: 'availability', label: '求职状态', placeholder: '求职状态', options: availability },
]
const advanced: FilterField[] = [
  { key: 'city', label: '当前城市' }, { key: 'degree', label: '最高学历', options: degrees },
  { key: 'years', label: '最低工作年限', type: 'number' }, { key: 'school', label: '院校' },
  { key: 'company', label: '任职公司' }, { key: 'role', label: '任职职位' },
  { key: 'intent', label: '期望职位' }, { key: 'expectedCity', label: '期望城市' },
  { key: 'salary', label: '期望薪资' }, { key: 'skills', label: '技能' },
  { key: 'projects', label: '项目经历' }, { key: 'certificates', label: '证书' },
  { key: 'major', label: '专业' },
]
const columns = [
  { key: 'candidate', label: '基本信息', width: 214, minWidth: 176, grow: true },
  { key: 'source', label: '来源', width: 152, minWidth: 108, grow: true },
  { key: 'education', label: '教育经历', width: 176, minWidth: 140, grow: true },
  { key: 'work', label: '工作经历', width: 204, minWidth: 144, grow: true },
  { key: 'status', label: '处理状态', width: 116, minWidth: 96 },
  { key: 'parsed', label: '解析时间', width: 92, minWidth: 88 },
  { key: 'duration', label: '解析耗时', width: 92, minWidth: 88 },
  { key: 'actions', label: '操作', width: 108, minWidth: 86 },
]

const secondMs = 1_000
const minuteMs = 60 * secondMs
const hourMs = 60 * minuteMs
const dayMs = 24 * hourMs
const durationUnits = [
  [dayMs, '天', hourMs, '小时'],
  [hourMs, '小时', minuteMs, '分'],
  [minuteMs, '分', secondMs, '秒'],
] as const

function durationLabel(ms: number | undefined) {
  if (ms === undefined || !Number.isFinite(ms) || ms < 0) return ''
  if (ms < 1) return '< 1 毫秒'
  if (ms < secondMs) return `${Math.floor(ms)} 毫秒`
  for (const [size, unit, remainderSize, remainderUnit] of durationUnits) {
    if (ms < size) continue
    const whole = `${Math.floor(ms / size)} ${unit}`
    const remainder = Math.floor((ms % size) / remainderSize)
    return remainder ? `${whole} ${remainder} ${remainderUnit}` : whole
  }
  return `${Math.floor(ms / 100) / 10} 秒`
}

function filtered() {
  const f = filter.value
  const hasParseRange = Boolean(f.from || f.to)
  const from = f.from ? Date.parse(f.from + '+08:00') : -Infinity
  const to = f.to ? Date.parse(f.to + '+08:00') + minuteMs : Infinity
  const lookup = normalize(f.query ?? '')
  const phoneQuery = /^[+\d\s-]+$/.test(lookup) && lookup.replace(/\D/g, '').length >= 11
    ? lookup.replace(/\D/g, '').slice(-11) : ''
  return store.data.resumes.filter(row => {
    if (hasParseRange) {
      const parsedAt = Date.parse(row.parsedAt)
      if (!(parsedAt >= from && parsedAt < to)) return false
    }
    const data = current(row).data
    return (!lookup || (phoneQuery ? data.phone.replace(/\D/g, '').slice(-11) === phoneQuery :
      matches(lookup, data.name, row.id, data.company, data.role, row.fileName))) &&
      (!f.source || row.source === f.source) && (!f.availability || data.availability === f.availability) &&
      (!f.degree || data.degree === f.degree) && (!f.years || (data.years !== '' && Number(data.years) >= Number(f.years))) &&
      matches(f.city ?? '', data.city) && matches(f.school ?? '', data.school, data.education) &&
      matches(f.company ?? '', data.company, data.work) && matches(f.role ?? '', data.role, data.work) &&
      matches(f.intent ?? '', data.intent) && matches(f.expectedCity ?? '', data.expectedCity) &&
      matches(f.salary ?? '', data.salary) && matches(f.skills ?? '', data.skills) && matches(f.major ?? '', data.major, data.education) &&
      matches(f.projects ?? '', data.projects) && matches(f.certificates ?? '', data.certificates)
  })
}

const { tab, page, pageSize, rows, count, visible } = useRegister(filtered, (row, state) => row.status === state)
const tabs = computed(() => ['', ...resumeStates].map(value => ({ value, label: value || '全部简历', count: count(value) })))
watch(() => route.query.status, value => {
  if (resumeStates.some(status => status === value)) tab.value = String(value)
}, { immediate: true })
watch(filter, () => { page.value = 1 })
watch([filter, tab], () => { selected.value = [] })

function closeDetail() {
  const { id, action, ...query } = route.query
  void router.replace({ name: 'resumes', query })
}

function actionable(row: Resume) {
  return ['待复核', '待确认', '异常'].includes(row.status)
}

function statusReason(row: Resume) {
  const last = row.history.at(-1)
  if (last?.result && last.result !== row.status) return last.result
  if (row.status === '待确认') return '待确认档案与归属'
  if (last?.reason && last.reason !== row.status) return last.reason
  return row.status === '异常' ? '需要核对原件' : '需要人工复核'
}

function openDetail(row: Resume, action?: 'edit' | 'review') {
  panel.value = ''
  void router.replace({ name: 'resumes', query: { ...route.query, id: row.id, action } })
}

function openTasks(id = '') {
  panel.value = 'tasks'
  batchId.value = id
  tasksPage.value = 1
}

function imported(id: string) {
  filter.value = {}
  tab.value = ''
  page.value = 1
  openTasks(id)
}
</script>

<template>
  <ManagementPage v-model="tab" title="简历管理" :tabs="tabs">
    <template #actions>
      <button type="button" class="register-button" @click="openTasks()"><List /> 解析任务</button>
      <button type="button" class="register-button primary" @click="panel = 'import'"><Plus /> 接入简历</button>
    </template>
    <div v-if="missing" class="register-warning" role="alert">找不到这份简历。<button class="text-button" type="button" @click="closeDetail">关闭提示</button></div>
    <FilterBar v-model="filter" :quick="quick" :advanced="advanced" :date-range="{ label: '解析时间', from: '解析开始时间', to: '解析结束时间' }" @reset="tab = ''" />
    <RecordTable v-model:page="page" v-model:page-size="pageSize" v-model:selected="selected"
      table-id="resumes" label="简历记录" :columns="columns" :rows="store.ready ? visible : []" :total="store.ready ? rows.length : 0" :busy="!store.ready"
      empty="没有符合条件的简历">
      <template #summary>简历记录</template>
      <template #selection>
        <div v-if="selected.length" class="selection-bar"><span>已选择 {{ selected.length }} 份简历</span>
          <button class="text-button" type="button" @click="selected = []">取消选择</button>
        </div>
      </template>
      <template #cell="{ row, column }">
        <div v-if="column === 'candidate'" class="person-cell">
          <ProfileAvatar :profile="current(row).data" :fallback-label="row.fileName" />
          <div class="cell-block">
            <button class="text-button record-name" type="button" @click="openDetail(row)">{{ current(row).data.name || row.fileName }}</button>
            <ProfileMetadata :profile="current(row).data" />
          </div>
        </div>
        <div v-else-if="column === 'source'" class="cell-block">
          <strong class="record-source">{{ row.source }}</strong>
          <small class="file-name">{{ row.fileName }}</small><small>{{ row.id }}</small>
        </div>
        <HistoryEntries v-else-if="column === 'education'" :value="current(row).data.education" :primary="current(row).data.school"
          :secondary="current(row).data.degree" :extra="current(row).data.major" empty="暂无教育经历" compact education />
        <HistoryEntries v-else-if="column === 'work'" :value="current(row).data.work" :primary="current(row).data.company"
          :secondary="current(row).data.role" empty="暂无工作经历" compact />
        <div v-else-if="column === 'status'" class="cell-block">
          <RecordStatus :status="row.status" />
          <button v-if="actionable(row)" class="text-button issue-link" type="button" @click="openDetail(row, 'review')">{{ statusReason(row) }}</button>
        </div>
        <RecordTime v-else-if="column === 'parsed'" :value="row.parsedAt" empty="尚未完成" />
        <span v-else-if="column === 'duration'" class="record-time" :class="{ secondary: !durationLabel(row.parseDurationMs) }">
          {{ durationLabel(row.parseDurationMs) || '—' }}
        </span>
        <div v-else class="cell-actions">
          <button type="button" class="text-button" @click="openDetail(row)">详情</button>
          <button v-if="!['解析中', '标记无效'].includes(row.status)" type="button" class="text-button" @click="openDetail(row, 'edit')">编辑</button>
          <button v-if="actionable(row)" type="button" class="text-button" @click="openDetail(row, 'review')">处理</button>
        </div>
      </template>
      <template #empty><button type="button" class="text-button" @click="filter = {}; tab = ''">查看全部简历</button></template>
    </RecordTable>
    <template #dialog>
      <ResumeImport v-if="panel === 'import'" @close="panel = ''" @imported="imported" />
      <RecordDrawer v-else-if="panel === 'tasks'" open wide :title="activeBatch ? '解析批次' : '解析任务'"
        :subtitle="activeBatch ? activeBatch.id + ' / ' + dateLabel(activeBatch.at) : '按接入批次查看文件和处理状态。'" @close="panel = ''">
        <section v-if="activeBatch" class="detail-section">
          <div class="detail-section-heading"><h3>批次文件（{{ batchRows.length }}）</h3><button type="button" class="text-button" @click="batchId = ''">返回批次列表</button></div>
          <ul class="drawer-list">
            <li v-for="row in batchRows" :key="row.id"><div><strong>{{ row.fileName }}</strong><small>{{ row.id }}</small></div>
              <RecordStatus :status="row.status" /><button type="button" class="text-button" @click="openDetail(row)">查看简历</button>
            </li>
          </ul>
        </section>
        <section v-else class="detail-section">
          <h3>接入批次</h3>
          <ul v-if="batches.length" class="drawer-list">
            <li v-for="batch in batches" :key="batch.id">
              <div><strong>{{ batch.id }}</strong><small>{{ dateLabel(batch.at) }} / {{ batch.source }}</small></div>
              <span>{{ batch.resumeIds.length }} 份</span><button type="button" class="text-button" @click="batchId = batch.id">查看批次</button>
            </li>
          </ul>
          <p v-else class="secondary">暂无接入批次。</p>
          <div class="batch-pagination" v-if="store.data.batches.length > tasksPerPage">
            <button type="button" class="register-button" :disabled="tasksPage === 1" @click="tasksPage--">上一页</button>
            <span>第 {{ tasksPage }} 页</span>
            <button type="button" class="register-button" :disabled="tasksPage * tasksPerPage >= store.data.batches.length" @click="tasksPage++">下一页</button>
          </div>
        </section>
      </RecordDrawer>
      <ResumeDetail v-else-if="detail" :key="detail.id" :row="detail"
        :initial-action="route.query.action === 'edit' || route.query.action === 'review' ? route.query.action : undefined" @close="closeDetail" />
    </template>
  </ManagementPage>
</template>
