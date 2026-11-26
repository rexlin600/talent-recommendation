<script setup lang="ts">
import { computed, ref, watch } from 'vue'
import { useRouter } from 'vue-router'
import { current, dateLabel, displayProfile, extractText, invalidateProfile, maskPhone, maskResumeText, newId, normalize, now, privateProfileFields, profileGroups, profileValue, type Profile, type Resume } from '../../domain/recruitment'
import { useRecruitment } from '../../stores/recruitment'
import ProfileContacts from '../../components/management/ProfileContacts.vue'
import ProfileOverview from '../../components/management/ProfileOverview.vue'
import ProfileEditor from '../../components/management/ProfileEditor.vue'
import RecordDrawer from '../../components/management/RecordDrawer.vue'
import RecordHistory from '../../components/management/RecordHistory.vue'
import ProfileAvatar from '../../components/management/ProfileAvatar.vue'
import ProfileMetadata from '../../components/management/ProfileMetadata.vue'
import RecordStatus from '../../components/management/RecordStatus.vue'
import { useAction } from '../../components/management/useAction'

const props = defineProps<{ row: Resume; initialAction?: 'edit' | 'review' }>()
const emit = defineEmits<{ close: [] }>()
const store = useRecruitment()
const router = useRouter()
const { busy, error, notice, run } = useAction()
const tab = ref('overview')
const mode = ref<'edit' | 'field' | 'review' | 'restore' | ''>('')
const form = ref<Profile>({ ...current(props.row).data })
const reason = ref('')
const editedField = ref<keyof Profile>()
const editedLabel = computed(() => displayProfile.find(field => field.key === editedField.value)?.label)
const decision = ref('create')
const target = ref('')
const shownVersion = ref<number | null>(null)
const editVersion = ref(0)
const editStatus = ref('')
const editPersonId = ref('')
const active = computed(() => current(props.row))
const canEdit = computed(() => !['解析中', '标记无效'].includes(props.row.status))
const canReview = computed(() => canEdit.value && (props.row.status !== '已入库' || props.row.confirmed !== active.value.number))
const linked = computed(() => store.data.talents.find(person => person.id === props.row.personId))
const chosenTalent = computed(() => store.data.talents.find(person => person.id === target.value))
function samePhone(a: string, b: string) {
  const left = a.replace(/\D/g, '').slice(-11)
  const right = b.replace(/\D/g, '').slice(-11)
  return left.length === 11 && left === right
}
const candidates = computed(() => {
  const profile = active.value.data
  return store.data.talents.filter(person => person.state === '活跃' && (
    person.id === props.row.personId || samePhone(profile.phone, person.data.phone) ||
    (profile.name && normalize(profile.name) === normalize(person.data.name))
  ))
})
const tabs = [
  { key: 'overview', label: '结构化档案' }, { key: 'source', label: '原文与证据' },
  { key: 'versions', label: '版本记录' }, { key: 'logs', label: '处理日志' },
]
const selectedVersion = computed(() => props.row.versions.find(version => version.number === shownVersion.value))
const differences = computed(() => displayProfile.filter(({ key }) => selectedVersion.value?.data[key] !== active.value.data[key]))
const evidenceGroup = ref(profileGroups[0]!.title)
const evidenceGroups = computed(() => profileGroups.map(group => ({
  title: group.title,
  fields: group.fields.flatMap(({ key, label }) => {
    const snippet = props.row.evidence[key]
    if (!snippet) return []
    const extracted = extractText(snippet).data[key]
    const edited = Boolean(extracted && active.value.data[key] !== extracted)
    return [{ key, label, snippet: maskResumeText(snippet),
      value: profileValue(key, active.value.data[key]), method: ['years', 'age'].includes(key) ? '格式归一' : '字段提取',
      status: edited ? '已修订' : props.row.confirmed === active.value.number ? '已确认' : '待核对' }]
  }),
})))
const evidence = computed(() => evidenceGroups.value.find(group => group.title === evidenceGroup.value)?.fields ?? [])
const rawPreview = computed(() => maskResumeText(props.row.raw))
const title = computed(() => {
  if (mode.value === 'field') return '修订' + editedLabel.value
  if (mode.value === 'edit') return '修订简历档案'
  if (mode.value === 'review') return '人工处理'
  if (mode.value === 'restore') return '恢复历史版本'
  return active.value.data.name || '简历详情'
})

watch(tab, () => { error.value = ''; shownVersion.value = null })
function open(next: typeof mode.value, field?: keyof Profile) {
  editedField.value = field
  error.value = ''
  reason.value = ''
  editVersion.value = active.value.number
  editStatus.value = props.row.status
  editPersonId.value = props.row.personId
  decision.value = props.row.personId ? 'link' : 'create'
  target.value = props.row.personId
  form.value = { ...active.value.data }
  mode.value = next
}

function restore(number: number) {
  shownVersion.value = number
  open('restore')
}

if (props.initialAction === 'edit' && canEdit.value) open('edit')
if (props.initialAction === 'review' && canReview.value) open('review')

function save() {
  const explanation = reason.value.trim()
  const field = mode.value === 'field' ? editedField.value : undefined
  const editing = mode.value === 'edit' || Boolean(field)
  const restoring = mode.value === 'restore'
  const chosen = selectedVersion.value
  return run(async () => {
    if (!explanation) throw new Error('请填写处理说明。')
    await store.save(state => {
      const row = state.resumes.find(item => item.id === props.row.id)
      if (!row || current(row).number !== editVersion.value || row.status !== editStatus.value || row.personId !== editPersonId.value) {
        throw new Error('档案已更新，请重新打开操作面板后重试。')
      }
      const at = now()
      if (editing || restoring) {
        if (restoring && !chosen) throw new Error('请选择要恢复的版本。')
        const data = restoring ? { ...chosen!.data } : { ...form.value, name: form.value.name.trim() }
        if (!data.name) throw new Error('请填写姓名。')
        row.versions.push({ number: editVersion.value + 1, data, at, reason: explanation })
        row.status = '待确认'
        row.history.push({ at, action: restoring ? '恢复为新草稿' : field ? '修订字段 / ' + editedLabel.value : '保存档案修订', reason: explanation, result: row.status })
        return
      }
      if (decision.value === 'invalid') {
        row.status = '标记无效'
        invalidateProfile(state, row.personId)
        row.history.push({ at, action: '标记无效', reason: explanation, result: row.status })
        return
      }
      if (decision.value === 'defer') {
        row.status = '待复核'
        row.history.push({ at, action: '暂缓入库', reason: explanation, result: row.status })
        return
      }
      const data = current(row).data
      if (!data.name.trim()) throw new Error('请先修订档案并填写姓名。')
      let id = target.value
      if (decision.value === 'create') {
        id = newId('T')
        state.talents.unshift({ id, data: { ...data }, state: '活跃', profile: '待构建', sourceId: row.id,
          notes: '', updatedAt: at, history: [{ at, action: '由简历创建人才', reason: row.id }] })
      } else if (!state.talents.some(person => person.id === id && person.state === '活跃')) {
        throw new Error('请选择可关联的活跃人才。')
      }
      invalidateProfile(state, row.personId)
      invalidateProfile(state, id)
      row.personId = id
      row.confirmed = editVersion.value
      row.status = '已入库'
      row.history.push({ at, action: '确认入库', reason: explanation, result: row.status })
    })
    mode.value = ''
    tab.value = field ? 'source' : editing || restoring ? 'versions' : 'logs'
  }, editing ? '档案修订已保存' : restoring ? '已恢复为新草稿' : '处理结果已保存')
}

async function download() {
  await run(async () => {
    const file = props.row.attachment ? await store.attachment(props.row.id) : new Blob([props.row.raw], { type: 'text/plain' })
    if (!file) throw new Error('没有找到这份原件。')
    const url = URL.createObjectURL(file)
    const link = document.createElement('a')
    link.href = url
    link.download = props.row.fileName
    link.click()
    setTimeout(() => URL.revokeObjectURL(url), 1000)
  }, '已开始下载')
}

function reparse() {
  const version = active.value.number
  return run(async () => {
    await store.save(state => {
      const row = state.resumes.find(item => item.id === props.row.id)
      if (!row?.raw || current(row).number !== version || ['标记无效', '解析中'].includes(row.status)) {
        throw new Error('当前档案无法重新提取，请刷新档案后重试。')
      }
      const parseStarted = performance.now()
      const { data, evidence } = extractText(row.raw)
      const parseDurationMs = performance.now() - parseStarted
      const at = now()
      const prior = current(row).data
      const updated = { ...prior }
      for (const { key } of displayProfile) if (data[key]) updated[key] = data[key]
      row.versions.push({ number: version + 1, at, reason: '从原文重新提取字段', data: updated })
      row.evidence = evidence
      row.status = updated.name ? '待确认' : '待复核'
      row.parsedAt = at
      row.parseDurationMs = parseDurationMs
      row.history.push({ at, action: '重新提取文本', reason: row.status })
    })
    tab.value = 'versions'
  }, '新版本已生成')
}
</script>

<template>
  <RecordDrawer open wide :title="title" :subtitle="[row.id, row.fileName, row.source].join(' / ')" @close="!busy && emit('close')">
    <template v-if="!mode && canEdit && row.raw" #heading-actions>
      <button type="button" class="register-button" :disabled="busy" @click="reparse">重新提取文本</button>
    </template>
    <template v-if="!mode" #tabs>
      <button v-for="item in tabs" :key="item.key" type="button" :aria-pressed="tab === item.key" @click="tab = item.key">{{ item.label }}<span v-if="item.key === 'versions'" class="drawer-tab-count">{{ row.versions.length }}</span></button>
    </template>

    <form v-if="mode" id="resume-operation" class="drawer-stack" @submit.prevent="save">
      <ProfileEditor v-if="mode === 'edit' || mode === 'field'" v-model="form" :only="editedField" />
      <p v-if="mode === 'restore'" class="drawer-note">把 v{{ selectedVersion?.number }} 恢复为新草稿，需重新确认入库。</p>
      <div v-if="mode === 'review'" class="form-grid">
        <label class="form-field"><span>处理决定</span><select v-model="decision">
          <option value="create">创建新人才并入库</option><option value="link">关联已有档案并入库</option>
          <option value="defer">暂缓入库</option><option value="invalid">标记无效</option>
        </select></label>
        <label v-if="decision === 'link'" class="form-field"><span>关联人才</span><select v-model="target" required>
          <option value="">选择人才</option><option v-for="person in store.data.talents.filter(item => item.state === '活跃')" :key="person.id" :value="person.id">
            {{ person.data.name }} / {{ person.data.company || person.id }}
          </option>
        </select></label>
      </div>
      <section v-if="mode === 'review'" class="detail-section">
        <h3>归属核对</h3>
        <p v-if="!candidates.length && !chosenTalent" class="secondary">当前人才档案中没有同名或手机号一致的记录。可核对原件后选择处理决定。</p>
        <ul v-if="candidates.length" class="drawer-list">
          <li v-for="person in candidates" :key="person.id">
            <div><strong>{{ person.data.name }}</strong><small>{{ [person.data.company, person.data.role, person.id].filter(Boolean).join(' / ') }}</small></div>
            <span class="record-tag">{{ samePhone(active.data.phone, person.data.phone) ? '手机号一致' : '核对姓名与履历' }}</span>
            <button type="button" class="text-button" @click="target = person.id; decision = 'link'">选择关联</button>
          </li>
        </ul>
        <dl v-if="decision === 'link' && chosenTalent" class="detail-facts" style="margin-top: 10px">
          <div><dt>当前简历</dt><dd>{{ [active.data.name, maskPhone(active.data.phone), active.data.company].filter(Boolean).join(' / ') || '待补录' }}</dd></div>
          <div><dt>关联人才</dt><dd>{{ [chosenTalent.data.name, maskPhone(chosenTalent.data.phone), chosenTalent.data.company].filter(Boolean).join(' / ') }}</dd></div>
        </dl>
      </section>
      <label class="form-field"><span>处理说明 *</span><textarea v-model="reason" required rows="3" placeholder="说明本次操作的依据" /></label>
    </form>

    <div v-else class="drawer-stack">
      <ProfileOverview :profile="active.data" :summary-only="tab !== 'overview'">
        <template #summary>
          <div class="dossier">
            <ProfileAvatar :profile="active.data" :fallback-label="row.fileName" detail />
            <div class="dossier-content">
              <div class="dossier-line">
                <strong>{{ active.data.name || '待补录档案' }}</strong>
                <RecordStatus :status="row.status" />
                <button v-if="linked" type="button" class="register-button dossier-link" aria-label="查看关联人才"
                  @click="router.push({ name: 'talents', query: { id: linked.id } })">关联人才 {{ linked.id }}</button>
                <span v-if="active.data.years" class="secondary">{{ active.data.years }} 年工作经验</span>
              </div>
              <ProfileMetadata :profile="active.data" inline />
              <ProfileContacts :profile="active.data" />
            </div>
          </div>
        </template>
      </ProfileOverview>
      <template v-if="tab === 'source'">
        <section class="detail-table-wrap evidence-panel">
          <div class="evidence-groups" role="group" aria-label="字段证据分类">
            <button v-for="group in evidenceGroups" :key="group.title" type="button"
              :aria-pressed="evidenceGroup === group.title" @click="evidenceGroup = group.title">{{ group.title }} <span>{{ group.fields.length }}</span></button>
          </div>
          <h3 class="table-section-heading">{{ evidenceGroup }}字段与原文</h3>
          <table v-if="evidence.length" class="detail-table evidence-table" aria-label="字段原文映射">
            <thead><tr><th scope="col">结构化字段</th><th scope="col">原文片段</th><th scope="col">转换方式</th><th scope="col">当前值</th><th scope="col">状态</th><th v-if="canEdit" scope="col">操作</th></tr></thead>
            <tbody>
              <tr v-for="field in evidence" :key="field.key">
                <th scope="row">{{ field.label }}</th><td class="preserve-lines">{{ field.snippet }}</td>
                <td><span class="record-tag">{{ field.method }}</span></td><td class="preserve-lines" :class="{ 'evidence-current-value': field.value }">{{ field.value || '—' }}</td>
                <td><RecordStatus :status="field.status" /></td>
                <td v-if="canEdit"><button class="text-button" type="button" :aria-label="'修订' + field.label" @click="open('field', field.key)">修订</button></td>
              </tr>
            </tbody>
          </table>
          <p v-else class="table-empty secondary">该分类暂无文本提取证据。</p>
        </section>
        <section class="detail-section">
          <div class="detail-section-heading"><h3>简历原件</h3><button type="button" class="text-button" :disabled="busy" @click="download">下载原件</button></div>
          <details v-if="rawPreview"><summary>查看脱敏原文</summary><pre class="source-text">{{ rawPreview }}</pre></details>
          <p v-else class="secondary">下载原件后可查看附件内容。</p>
        </section>
      </template>
      <template v-if="tab === 'versions'">
        <section class="detail-table-wrap">
          <h3 class="table-section-heading">结构化档案版本</h3>
          <table class="detail-table" aria-label="简历版本记录">
            <thead><tr><th scope="col">版本</th><th scope="col">保存时间</th><th scope="col">原因</th><th scope="col">状态</th><th scope="col">操作</th></tr></thead>
            <tbody>
              <tr v-for="version in [...row.versions].reverse()" :key="version.number">
                <th scope="row">v{{ version.number }}</th><td>{{ dateLabel(version.at) }}</td><td>{{ version.reason }}</td>
                <td><span class="record-tag">{{ version.number === row.confirmed ? '确认版' : version.number === active.number ? '工作版' : '历史版' }}</span></td>
                <td><div class="cell-actions">
                  <button type="button" class="text-button" @click="shownVersion = version.number">查看{{ version.number === active.number ? '版本' : '差异' }}</button>
                  <button v-if="canEdit && version.number !== active.number" type="button" class="text-button" @click="restore(version.number)">恢复为草稿</button>
                </div></td>
              </tr>
            </tbody>
          </table>
        </section>
        <section v-if="selectedVersion" class="detail-section">
          <h3>v{{ selectedVersion.number }}{{ selectedVersion.number !== active.number ? ' 与 v' + active.number + ' 的差异' : ' 版本内容' }}</h3>
          <ProfileOverview v-if="selectedVersion.number === active.number" :profile="selectedVersion.data" />
          <div v-else-if="differences.length" class="detail-table-wrap">
            <table class="detail-table" aria-label="简历版本差异">
              <thead><tr><th scope="col">字段</th><th scope="col">v{{ selectedVersion.number }}</th><th scope="col">v{{ active.number }}</th></tr></thead>
              <tbody><tr v-for="field in differences" :key="field.key">
                <th scope="row">{{ field.label }}</th>
                <td v-if="privateProfileFields.includes(field.key)" colspan="2">联系方式已变更</td>
                <template v-else><td class="preserve-lines">{{ selectedVersion.data[field.key] || '—' }}</td><td class="preserve-lines">{{ active.data[field.key] || '—' }}</td></template>
              </tr></tbody>
            </table>
          </div>
          <p v-else class="secondary">两个版本的字段相同。</p>
        </section>
      </template>
      <RecordHistory v-if="tab === 'logs'" :history="row.history" />
    </div>
    <p v-if="error" class="inline-error" role="alert">{{ error }}</p>
    <p v-if="notice" class="action-notice" role="status">{{ notice }}</p>

    <template #footer>
      <template v-if="mode">
        <button type="button" class="register-button" :disabled="busy" @click="mode = ''; error = ''">取消</button>
        <button type="submit" form="resume-operation" class="register-button primary" :disabled="busy">{{ mode === 'edit' || mode === 'field' ? '保存修订' : mode === 'restore' ? '恢复为草稿' : '保存处理决定' }}</button>
      </template>
      <template v-else>
        <button v-if="canEdit" type="button" class="register-button" :disabled="busy" @click="open('edit')">修订档案</button>
        <button v-if="canReview" type="button" class="register-button primary" :disabled="busy" @click="open('review')">人工处理</button>
        <button v-if="!canEdit" type="button" class="register-button" @click="emit('close')">关闭</button>
      </template>
    </template>
  </RecordDrawer>
</template>
