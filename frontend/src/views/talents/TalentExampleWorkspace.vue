<script setup lang="ts">
import { computed, onMounted, ref, useTemplateRef, watch } from 'vue'
import { Plus } from '@element-plus/icons-vue'
import { useRoute, useRouter } from 'vue-router'
import { degrees, matches, terms, type Talent } from '../../domain/recruitment'
import { skillNames } from '../../domain/profile-details'
import { useRecruitment } from '../../stores/recruitment'
import FilterBar from '../../components/management/FilterBar.vue'
import HistoryEntries from '../../components/management/HistoryEntries.vue'
import ManagementPage from '../../components/management/ManagementPage.vue'
import ProfileAvatar from '../../components/management/ProfileAvatar.vue'
import ProfileMetadata from '../../components/management/ProfileMetadata.vue'
import RecordStatus from '../../components/management/RecordStatus.vue'
import RecordTable from '../../components/management/RecordTable.vue'
import { type FilterField, useRegister } from '../../components/management/useRegister'
import TalentDetail from './TalentDetail.vue'
import { talentExampleProfileLabel, talentExampleStateLabel } from './talentPresentation'

const store = useRecruitment()
const route = useRoute()
const router = useRouter()
const exampleScope = useTemplateRef<HTMLElement>('exampleScope')
const filter = ref<Record<string, string>>({})
const selected = ref<string[]>([])
const creating = ref(false)
const editing = ref(false)
const detail = computed(() => store.ready ? store.data.talents.find(item => item.id === route.query.id) : undefined)
const missing = computed(() => Boolean(route.query.id) && store.ready && !detail.value && !store.storageError)
const quick: FilterField[] = [
  { key: 'query', label: '搜索人才', type: 'search', placeholder: '姓名 / 人才 ID / 公司 / 技能' },
  { key: 'city', label: '当前城市' }, { key: 'degree', label: '学历', options: degrees },
]
const advanced: FilterField[] = [
  { key: 'company', label: '任职公司' }, { key: 'role', label: '任职岗位' },
  { key: 'intent', label: '期望岗位' }, { key: 'expectedCity', label: '期望城市' },
  { key: 'skill', label: '技能' }, { key: 'years', label: '最低工作年限', type: 'number' },
]
const columns = [
  { key: 'person', label: '基本信息', width: 200, minWidth: 155, grow: true, required: true },
  { key: 'role', label: '最近任职', width: 128, minWidth: 100, grow: true },
  { key: 'intent', label: '求职意向', width: 128, minWidth: 96, grow: true },
  { key: 'work', label: '工作经历', width: 210, minWidth: 150, grow: true },
  { key: 'industry', label: '行业经验', width: 92, minWidth: 88, defaultHidden: true },
  { key: 'skills', label: '技能', width: 128, minWidth: 89, grow: true },
  { key: 'state', label: '档案 / 画像', width: 96, minWidth: 88, required: true },
  { key: 'actions', label: '操作', width: 82, minWidth: 76, required: true },
]

function filtered() {
  const f = filter.value
  return store.data.talents.filter(({ id, data }) =>
    matches(f.query ?? '', data.name, id, data.role, data.company, data.skills) &&
    matches(f.city ?? '', data.city) && (!f.degree || data.degree === f.degree) &&
    matches(f.company ?? '', data.company, data.work) && matches(f.role ?? '', data.role, data.work) &&
    matches(f.intent ?? '', data.intent) && matches(f.expectedCity ?? '', data.expectedCity) &&
    matches(f.skill ?? '', data.skills) && (!f.years || (data.years !== '' && Number(data.years) >= Number(f.years))))
}

const { tab, page, pageSize, rows, count, visible } = useRegister(filtered, (person, state) =>
  person.state === state || (person.state === '活跃' && person.profile === state))
const skillPreview = computed(() => new Map(visible.value.map(({ id, data }) => {
  const skills = skillNames(data.skills)
  return [id, { shown: skills.slice(0, 4), remaining: Math.max(0, skills.length - 4) }]
})))
const tabs = computed(() => [
  ['', '全部人才'], ['活跃', talentExampleStateLabel('活跃')], ['待构建', talentExampleProfileLabel('待构建')],
  ['待更新', talentExampleProfileLabel('待更新')], ['冻结', talentExampleStateLabel('冻结')],
].map(([value, label]) => ({ value: value!, label: label!, count: count(value!) })))
watch(filter, () => { page.value = 1 })
watch([filter, tab], () => { selected.value = [] })
onMounted(() => exampleScope.value?.focus({ preventScroll: true }))

function exportSelected() {
  const people = store.data.talents.filter(person => selected.value.includes(person.id))
  const csvCell = (value: string) => '"' + (/^[\s=+@-]/.test(value) ? "'" + value : value).replaceAll('"', '""') + '"'
  const csv = [
    ['人才 ID', '姓名', '城市', '岗位', '公司', '工作年限', '学历', '技能', '档案状态', '画像状态'],
    ...people.map(({ id, data, state, profile }) => [id, data.name, data.city, data.role, data.company,
      data.years, data.degree, data.skills, talentExampleStateLabel(state), talentExampleProfileLabel(profile)]),
  ].map(row => row.map(csvCell).join(',')).join('\r\n')
  const url = URL.createObjectURL(new Blob(['\uFEFF', csv], { type: 'text/csv;charset=utf-8' }))
  const link = document.createElement('a')
  link.href = url
  link.download = '示例人才清单.csv'
  link.click()
  setTimeout(() => URL.revokeObjectURL(url), 1000)
}

function open(id: Talent['id'], edit = false) {
  creating.value = false
  editing.value = edit
  void router.replace({ name: 'talents', query: { view: 'examples', id } })
}

function close() {
  creating.value = false
  editing.value = false
  void router.replace({ name: 'talents', query: { view: 'examples' } })
}

function created(id: string) {
  filter.value = {}
  tab.value = ''
  page.value = 1
  open(id)
}
</script>

<template>
  <ManagementPage v-model="tab" title="本地人才示例" :tabs="tabs">
    <template #actions>
      <RouterLink class="register-button" :to="{ name: 'talents' }">返回人才管理</RouterLink>
      <button type="button" class="register-button primary" @click="creating = true"><Plus aria-hidden="true" /> 新建示例</button>
    </template>
    <p ref="exampleScope" tabindex="-1" class="example-scope">示例档案和编辑记录保存在当前浏览器。</p>
    <div v-if="missing" class="register-warning" role="alert">找不到这份人才档案。<button type="button" class="text-button" @click="close">关闭提示</button></div>
    <FilterBar v-model="filter" :quick="quick" :advanced="advanced" @reset="tab = ''" />
    <RecordTable v-model:page="page" v-model:page-size="pageSize" v-model:selected="selected" table-id="talents" label="人才档案"
      :columns="columns" :rows="store.ready ? visible : []" :total="store.ready ? rows.length : 0" :busy="!store.ready"
      empty="没有符合条件的人才">
      <template #summary>人才档案</template>
      <template #selection>
        <div v-if="selected.length" class="selection-bar"><span>已选择 {{ selected.length }} 位人才</span>
          <button type="button" class="text-button" @click="exportSelected">导出清单</button>
          <button type="button" class="text-button" @click="selected = []">取消选择</button>
        </div>
      </template>
      <template #cell="{ row, column }">
        <div v-if="column === 'person'" class="person-cell">
          <ProfileAvatar :profile="row.data" />
          <div class="cell-block">
            <button class="text-button record-name" type="button" :title="row.id" @click="open(row.id)">{{ row.data.name }}</button>
            <ProfileMetadata :profile="row.data" />
          </div>
        </div>
        <div v-else-if="column === 'role'" class="cell-block">
          <strong>{{ row.data.role || '—' }}</strong>
          <div v-if="row.data.company || row.data.years" class="cell-meta">
            <span v-if="row.data.company">{{ row.data.company }}</span>
            <span v-if="row.data.years">{{ row.data.years }} 年</span>
          </div>
        </div>
        <div v-else-if="column === 'intent'" class="cell-block talent-intent">
          <strong>{{ row.data.intent || '—' }}</strong>
          <div v-if="row.data.expectedCity || row.data.salary || row.data.arrival" class="cell-meta">
            <span v-if="row.data.expectedCity">{{ row.data.expectedCity }}</span>
            <span v-if="row.data.salary" class="salary">{{ row.data.salary }}</span>
            <span v-if="row.data.arrival">{{ row.data.arrival }}</span>
          </div>
          <small v-if="row.data.availability">{{ row.data.availability }}</small>
        </div>
        <HistoryEntries v-else-if="column === 'work'" :value="row.data.work" empty="暂无工作经历" compact />
        <div v-else-if="column === 'industry'" class="record-tags">
          <span v-for="(tag, index) in terms(row.data.industry)" :key="index">{{ tag }}</span><template v-if="!row.data.industry">—</template>
        </div>
        <div v-else-if="column === 'skills'" class="record-tags skill-tags">
          <span v-for="(skill, index) in skillPreview.get(row.id)?.shown" :key="index">{{ skill }}</span>
          <small v-if="skillPreview.get(row.id)?.remaining" class="skill-overflow">另 {{ skillPreview.get(row.id)?.remaining }} 项</small>
          <template v-if="!row.data.skills">—</template>
        </div>
        <div v-else-if="column === 'state'" class="cell-block">
          <RecordStatus :status="talentExampleStateLabel(row.state)" /><RecordStatus :status="talentExampleProfileLabel(row.profile)" />
        </div>
        <div v-else class="cell-actions"><button type="button" class="text-button" @click="open(row.id)">详情</button><button type="button" class="text-button" @click="open(row.id, true)">编辑</button></div>
      </template>
      <template #empty><button type="button" class="text-button" @click="filter = {}; tab = ''">查看全部人才</button></template>
    </RecordTable>
    <template #dialog>
      <TalentDetail v-if="creating" key="new" @close="close" @created="created" />
      <TalentDetail v-else-if="detail" :key="detail.id" :person="detail" :initial-edit="editing" @close="close" />
    </template>
  </ManagementPage>
</template>

<style scoped>
.example-scope { margin: 0; padding: 7px 14px; border-bottom: 1px solid var(--rule); background: var(--desk); color: var(--quiet); }
.talent-intent strong { color: var(--candidate-purple); }
.talent-intent .salary { color: var(--candidate-orange); }
.skill-overflow { align-self: center; color: var(--quiet); font-size: var(--font-size-caption); }
</style>
