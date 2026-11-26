<script setup lang="ts">
import { computed, ref } from 'vue'
import { useRouter } from 'vue-router'
import { blankProfile, dateLabel, lines, newId, now, publishedProfile, terms, type Profile, type Talent } from '../../domain/recruitment'
import { useRecruitment } from '../../stores/recruitment'
import { skillNames } from '../../domain/profile-details'
import ExperienceEntries from '../../components/management/ExperienceEntries.vue'
import HistoryEntries from '../../components/management/HistoryEntries.vue'
import ProfileContacts from '../../components/management/ProfileContacts.vue'
import ProfileOverview from '../../components/management/ProfileOverview.vue'
import ProfileEditor from '../../components/management/ProfileEditor.vue'
import RecordDrawer from '../../components/management/RecordDrawer.vue'
import RecordHistory from '../../components/management/RecordHistory.vue'
import ProfileAvatar from '../../components/management/ProfileAvatar.vue'
import ProfileMetadata from '../../components/management/ProfileMetadata.vue'
import RecordStatus from '../../components/management/RecordStatus.vue'
import { useAction } from '../../components/management/useAction'

const props = defineProps<{ person?: Talent; initialEdit?: boolean }>()
const emit = defineEmits<{ close: []; created: [id: string] }>()
const router = useRouter()
const store = useRecruitment()
const { busy, error, notice, run } = useAction()
const mode = ref<'edit' | 'state' | ''>(props.initialEdit || !props.person ? 'edit' : '')
const tab = ref('overview')
const profile = ref<Profile>({ ...(props.person?.data ?? blankProfile()) })
const notes = ref(props.person?.notes ?? '')
const reason = ref('')
const openedAt = ref(props.person?.updatedAt ?? '')
const tabs = [
  { key: 'overview', label: '完整档案' }, { key: 'profile', label: '人才画像' }, { key: 'sources', label: '关联简历' },
  { key: 'practice', label: '能力依据' }, { key: 'history', label: '操作记录' },
]
const linked = computed(() => store.data.resumes.filter(row => row.personId === props.person?.id && row.confirmed !== null && row.status !== '标记无效')
  .sort((a, b) => b.at.localeCompare(a.at)))
const eligible = computed(() => linked.value.filter(row => publishedProfile(row)))
const selectedSource = computed(() => eligible.value.find(row => row.id === props.person?.sourceId) ?? eligible.value[0])
const profiles = computed(() => [
  ...(props.person ? [props.person.data] : []),
  ...eligible.value.flatMap(row => publishedProfile(row) ?? []),
])
function combine(field: keyof Profile, parse: (value: string) => string[]) {
  return [...new Set(profiles.value.flatMap(item => parse(item[field])))]
}
const combinedSkills = computed(() => combine('skills', skillNames))
const combinedIndustries = computed(() => combine('industry', terms))
const combinedHistory = computed(() => [
  { kind: 'education' as const, label: '教育经历', value: combine('education', lines).join('\n') },
  { kind: 'work' as const, label: '工作经历', value: combine('work', lines).join('\n') },
  { kind: 'projects' as const, label: '项目经历', value: combine('projects', lines).join('\n') },
])

function enter(next: typeof mode.value) {
  profile.value = { ...(props.person?.data ?? blankProfile()) }
  notes.value = props.person?.notes ?? ''
  openedAt.value = props.person?.updatedAt ?? ''
  reason.value = ''
  error.value = ''
  mode.value = next
}

function changed(person: Talent | undefined) {
  if (!person || person.updatedAt !== openedAt.value) throw new Error('人才档案已更新，请重新打开操作面板。')
  return person
}

function save() {
  const editing = mode.value === 'edit'
  const personId = props.person?.id
  return run(async () => {
    const name = profile.value.name.trim()
    const explanation = reason.value.trim()
    if (editing && !name) throw new Error('请填写姓名。')
    if (!editing && !explanation) throw new Error('请填写状态变更原因。')
    const at = now()
    const id = personId ?? newId('T')
    await store.save(state => {
      if (!personId) {
        state.talents.unshift({ id, data: { ...profile.value, name }, notes: notes.value.trim(), profile: '待构建',
          state: '活跃', sourceId: '', updatedAt: at, history: [{ at, action: '新建人才', reason: '' }] })
        return
      }
      const person = changed(state.talents.find(item => item.id === id))
      if (editing) {
        person.data = { ...profile.value, name }
        person.notes = notes.value.trim()
        if (person.profile === '已就绪') person.profile = '待更新'
        person.history.push({ at, action: '更新人才档案', reason: '' })
      } else {
        person.state = person.state === '活跃' ? '冻结' : '活跃'
        person.history.push({ at, action: person.state === '活跃' ? '启用人才' : '冻结人才', reason: explanation })
      }
      person.updatedAt = at
    })
    mode.value = ''
    if (!personId) emit('created', id)
    else tab.value = editing ? 'overview' : 'history'
  }, editing ? '人才档案已保存' : '人才状态已更新')
}

function updateSources(sourceId?: string) {
  const personId = props.person?.id
  const expected = props.person?.updatedAt
  return run(async () => {
    await store.save(state => {
      const person = state.talents.find(item => item.id === personId)
      if (!person || person.updatedAt !== expected) throw new Error('人才档案已更新，请刷新后重试。')
      if (person.state === '冻结') throw new Error('请先启用该人才。')
      const sources = state.resumes.filter(row => row.personId === personId && row.status !== '标记无效' && publishedProfile(row))
      const at = now()
      if (sourceId) {
        if (!sources.some(row => row.id === sourceId)) throw new Error('这份简历的关联已经变更。')
        person.sourceId = sourceId
        if (person.profile === '已就绪') person.profile = '待更新'
        person.history.push({ at, action: '设为主要来源', reason: sourceId })
      } else {
        if (!person.data.role && !person.data.skills && !person.data.work && !sources.length) {
          throw new Error('请补充职位、技能或工作经历，再更新画像。')
        }
        person.profile = '已就绪'
        person.history.push({ at, action: '更新综合画像', reason: '依据人才档案与 ' + sources.length + ' 份确认简历汇总' })
      }
      person.updatedAt = at
    })
    if (!sourceId) tab.value = 'profile'
  }, sourceId ? '主要来源已更新' : '综合画像已更新')
}
</script>

<template>
  <RecordDrawer open wide
    :title="mode === 'edit' ? (person ? '编辑人才档案' : '新建人才') : mode === 'state' ? (person?.state === '活跃' ? '冻结人才' : '启用人才') : person?.data.name || '人才详情'"
    :subtitle="person?.id" @close="!busy && emit('close')">
    <template v-if="!mode" #tabs>
      <button v-for="item in tabs" :key="item.key" type="button" :aria-pressed="tab === item.key" @click="tab = item.key; error = ''">{{ item.label }}<span v-if="item.key === 'sources'" class="drawer-tab-count">{{ eligible.length }}</span></button>
    </template>

    <form v-if="mode" id="talent-operation" class="drawer-stack" @submit.prevent="save">
      <template v-if="mode === 'edit'">
        <ProfileEditor v-model="profile" />
        <label class="form-field"><span>档案备注</span><textarea v-model="notes" rows="3" /></label>
      </template>
      <template v-else>
        <p class="drawer-note">{{ person?.state === '活跃' ? '冻结后，人才档案和简历关联仍可查看。' : '启用后可以关联简历并更新画像。' }}</p>
        <label class="form-field"><span>变更原因 *</span><textarea v-model="reason" required rows="3" /></label>
      </template>
    </form>

    <div v-else-if="person" class="drawer-stack">
      <ProfileOverview :profile="person.data" :summary-only="tab !== 'overview'">
        <template #summary>
          <div class="dossier">
            <ProfileAvatar :profile="person.data" detail />
            <div class="dossier-content">
              <div class="dossier-line">
                <strong>{{ person.data.name }}</strong>
                <span v-if="person.data.years" class="secondary">{{ person.data.years }} 年工作经验</span>
                <RecordStatus :status="person.state" /><RecordStatus :status="person.profile" />
                <button v-if="selectedSource" type="button" class="text-button dossier-source"
                  @click="router.push({ name: 'resumes', query: { id: selectedSource.id } })">主要来源 {{ selectedSource.id }}</button>
              </div>
              <ProfileMetadata :profile="person.data" inline />
              <ProfileContacts :profile="person.data" />
              <div v-if="person.data.role || person.data.company" class="dossier-role">
                <span class="secondary">当前任职</span>
                <span v-if="person.data.company" class="employment-company">{{ person.data.company }}</span>
                <span v-if="person.data.role">{{ person.data.role }}</span>
              </div>
            </div>
          </div>
        </template>
      </ProfileOverview>
      <section v-if="tab === 'overview' && person.notes" class="detail-section"><h3>档案备注</h3><p>{{ person.notes }}</p></section>
      <section v-if="tab === 'sources'" class="detail-section">
        <h3>关联简历（{{ eligible.length }}）</h3>
        <p v-if="!eligible.length" class="secondary">可在简历管理的人工处理流程中关联这位人才。</p>
        <ul v-else class="drawer-list">
          <li v-for="source in eligible" :key="source.id">
            <div><strong>{{ source.fileName }}</strong><small>{{ source.source }} / 确认版 v{{ source.confirmed }} / {{ dateLabel(source.at) }}</small></div>
            <span v-if="selectedSource?.id === source.id" class="record-tag">主要来源</span>
            <button v-else-if="person.state === '活跃'" type="button" class="text-button" :disabled="busy" @click="updateSources(source.id)">设为主要来源</button>
            <button type="button" class="text-button" @click="router.push({ name: 'resumes', query: { id: source.id } })">查看简历</button>
          </li>
        </ul>
      </section>
      <template v-if="tab === 'profile'">
        <section class="detail-section">
          <h3>画像来源</h3>
          <dl class="detail-facts">
            <div><dt>主要简历</dt><dd>{{ selectedSource?.fileName || '人才档案' }}</dd></div>
            <div><dt>确认简历</dt><dd>{{ eligible.length }} 份</dd></div>
            <div v-if="selectedSource"><dt>最近职位</dt><dd>{{ publishedProfile(selectedSource)?.role || person.data.role || '—' }}</dd></div>
          </dl>
          <p v-if="person.profile !== '已就绪'" class="secondary">以下为当前资料的汇总预览。核对来源后可更新画像。</p>
        </section>
        <section class="detail-section">
          <h3>汇总技能</h3>
          <div v-if="combinedSkills.length" class="record-tags skill-tags"><span v-for="skill in combinedSkills" :key="skill">{{ skill }}</span></div>
          <p v-else class="secondary">暂无技能记录。</p>
        </section>
        <section class="detail-section">
          <h3>行业经验</h3>
          <div v-if="combinedIndustries.length" class="record-tags"><span v-for="item in combinedIndustries" :key="item">{{ item }}</span></div>
          <p v-else class="secondary">暂无行业记录。</p>
        </section>
        <section v-for="history in combinedHistory" :key="history.label" class="detail-section">
          <h3>{{ history.label }}</h3>
          <HistoryEntries v-if="history.kind === 'education'" :value="history.value" empty="暂无教育经历" />
          <ExperienceEntries v-else :value="history.value" :kind="history.kind" />
        </section>
      </template>
      <section v-if="tab === 'practice'" class="detail-section">
        <h3>任职与项目依据</h3>
        <p v-if="!eligible.length" class="secondary">暂无确认简历。关联简历后可在此核对技能和实践经历。</p>
        <div v-for="source in eligible" :key="source.id" class="practice-entry">
          <div class="detail-section-heading">
            <h4>{{ publishedProfile(source)?.role || source.fileName }}</h4>
            <button type="button" class="text-button" @click="router.push({ name: 'resumes', query: { id: source.id } })">{{ source.id }}</button>
          </div>
          <div class="record-tags skill-tags"><span v-for="(skill, index) in skillNames(publishedProfile(source)?.skills ?? '')" :key="index">{{ skill }}</span></div>
          <ExperienceEntries :value="publishedProfile(source)?.work ?? ''" kind="work" />
          <ExperienceEntries v-if="publishedProfile(source)?.projects" :value="publishedProfile(source)?.projects ?? ''" kind="projects" />
        </div>
      </section>
      <RecordHistory v-if="tab === 'history'" :history="person.history" />
    </div>
    <p v-if="error" class="inline-error" role="alert">{{ error }}</p>
    <p v-if="notice" class="action-notice" role="status">{{ notice }}</p>

    <template #footer>
      <template v-if="mode">
        <button type="button" class="register-button" :disabled="busy" @click="person ? enter('') : emit('close')">取消</button>
        <button type="submit" form="talent-operation" class="register-button primary" :disabled="busy">{{ mode === 'edit' ? '保存人才档案' : '确认状态变更' }}</button>
      </template>
      <template v-else-if="person">
        <button type="button" class="register-button" :disabled="busy" @click="enter('state')">{{ person.state === '活跃' ? '冻结人才' : '启用人才' }}</button>
        <button v-if="person.state === '活跃'" type="button" class="register-button" :disabled="busy" @click="updateSources()">更新画像</button>
        <button type="button" class="register-button primary" :disabled="busy" @click="enter('edit')">编辑档案</button>
      </template>
    </template>
  </RecordDrawer>
</template>
