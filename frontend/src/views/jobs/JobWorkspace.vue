<script setup lang="ts">
import { computed, ref, watch } from 'vue'
import { Plus } from '@element-plus/icons-vue'
import { useRoute, useRouter } from 'vue-router'
import { current, jobStates, lines, matches, type Job } from '../../domain/recruitment'
import { useRecruitment } from '../../stores/recruitment'
import FilterBar from '../../components/management/FilterBar.vue'
import ManagementPage from '../../components/management/ManagementPage.vue'
import RecordStatus from '../../components/management/RecordStatus.vue'
import RecordTable from '../../components/management/RecordTable.vue'
import RecordTime from '../../components/management/RecordTime.vue'
import { type FilterField, useRegister } from '../../components/management/useRegister'
import JobDetail from './JobDetail.vue'

const store = useRecruitment()
const route = useRoute()
const router = useRouter()
const filter = ref<Record<string, string>>({})
const creating = ref(false)
const detail = computed(() => store.ready ? store.data.jobs.find(job => job.id === route.query.id) : undefined)
const missing = computed(() => Boolean(route.query.id) && store.ready && !detail.value && !store.storageError)
const quick: FilterField[] = [
  { key: 'query', label: '搜索职位', type: 'search', placeholder: '职位名称 / 职位 ID / 公司' },
  { key: 'city', label: '工作城市' }, { key: 'owner', label: '负责人' },
]
const advanced: FilterField[] = [
  { key: 'source', label: '职位来源' }, { key: 'requirements', label: '招聘要求' },
  { key: 'draft', label: '版本进度', options: ['有待确认版本', '已有确认版本'] },
]
const columns = [
  { key: 'title', label: '职位信息', width: 174, minWidth: 132, grow: true },
  { key: 'requirements', label: '招聘要求', width: 248, minWidth: 146, grow: true },
  { key: 'city', label: '工作城市', width: 88 },
  { key: 'state', label: '招聘状态', width: 90, minWidth: 88 },
  { key: 'versions', label: '职位版本', width: 104, minWidth: 88 },
  { key: 'owner', label: '负责人', width: 78, minWidth: 76 },
  { key: 'source', label: '来源', width: 88, minWidth: 76 },
  { key: 'update', label: '最近更新', width: 96, minWidth: 88 },
  { key: 'actions', label: '操作', width: 80, minWidth: 76 },
]
const published = (job: Job) => job.versions.find(version => version.number === job.confirmed) ?? current(job)

function filtered() {
  const f = filter.value
  return store.data.jobs.filter(job => {
    const { data } = published(job)
    return matches(f.query ?? '', job.id, data.title, data.company) && matches(f.city ?? '', data.city) &&
      matches(f.owner ?? '', data.owner) && matches(f.source ?? '', data.source) &&
      matches(f.requirements ?? '', data.required, data.preferred) &&
      (f.draft !== '有待确认版本' || current(job).number !== job.confirmed) &&
      (f.draft !== '已有确认版本' || job.confirmed !== null)
  })
}

const { tab, page, pageSize, rows, count, visible } = useRegister(filtered, (job, state) => job.state === state)
const tabs = computed(() => ['', ...jobStates].map(value => ({ value, label: value || '全部职位', count: count(value) })))
watch(filter, () => { page.value = 1 })

function close() {
  creating.value = false
  void router.replace({ name: 'jobs' })
}

function open(id: string) {
  creating.value = false
  void router.replace({ name: 'jobs', query: { id } })
}

function created(id: string) {
  filter.value = {}
  tab.value = ''
  page.value = 1
  open(id)
}
</script>

<template>
  <ManagementPage v-model="tab" title="职位管理" :tabs="tabs">
    <template #actions><button type="button" class="register-button primary" @click="creating = true"><Plus /> 录入职位</button></template>
    <div v-if="missing" class="register-warning" role="alert">找不到这个职位。<button type="button" class="text-button" @click="close">关闭提示</button></div>
    <FilterBar v-model="filter" :quick="quick" :advanced="advanced" @reset="tab = ''" />
    <RecordTable v-model:page="page" v-model:page-size="pageSize" table-id="jobs" label="职位记录" :columns="columns"
      :rows="store.ready ? visible : []" :total="store.ready ? rows.length : 0" :busy="!store.ready" empty="没有符合条件的职位">
      <template #summary>职位记录</template>
      <template #cell="{ row, column }">
        <div v-if="column === 'title'" class="cell-block">
          <button type="button" class="text-button record-name" @click="open(row.id)">{{ published(row).data.title }}</button>
          <small>{{ published(row).data.company }} / {{ row.id }}</small>
        </div>
        <div v-else-if="column === 'requirements'" class="job-requirements">
          <div v-if="published(row).data.required"><span class="secondary">必要要求</span><ul><li v-for="(item, index) in lines(published(row).data.required)" :key="index">{{ item }}</li></ul></div>
          <div v-if="published(row).data.preferred"><span class="secondary">优先条件</span><ul><li v-for="(item, index) in lines(published(row).data.preferred)" :key="index">{{ item }}</li></ul></div>
          <span v-if="!published(row).data.required && !published(row).data.preferred" class="secondary">待补充招聘要求</span>
        </div>
        <span v-else-if="column === 'city'" class="record-source">{{ published(row).data.city }}</span>
        <RecordStatus v-else-if="column === 'state'" :status="row.state" />
        <div v-else-if="column === 'versions'" class="cell-block">
          <strong>{{ row.confirmed ? 'v' + row.confirmed + ' 已确认' : '待首次确认' }}</strong>
          <small v-if="row.confirmed !== current(row).number">草稿 v{{ current(row).number }}</small>
        </div>
        <span v-else-if="column === 'owner'">{{ published(row).data.owner }}</span>
        <span v-else-if="column === 'source'" class="record-source">{{ published(row).data.source || '—' }}</span>
        <RecordTime v-else-if="column === 'update'" :value="current(row).at" />
        <button v-else type="button" class="text-button" @click="open(row.id)">查看详情</button>
      </template>
      <template #empty><button type="button" class="text-button" @click="filter = {}; tab = ''">查看全部职位</button></template>
    </RecordTable>
    <template #dialog>
      <JobDetail v-if="creating" key="new" @close="close" @created="created" />
      <JobDetail v-else-if="detail" :key="detail.id" :job="detail" @close="close" />
    </template>
  </ManagementPage>
</template>
