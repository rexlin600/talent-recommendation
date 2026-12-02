<script setup lang="ts">
import { computed, ref } from 'vue'
import { blankJob, current, dateLabel, lines, newId, now, type Job, type JobData } from '../../domain/recruitment'
import { useRecruitment } from '../../stores/recruitment'
import RecordDrawer from '../../components/management/RecordDrawer.vue'
import RecordStatus from '../../components/management/RecordStatus.vue'
import { useAction } from '../../components/management/useAction'

const props = defineProps<{ job?: Job }>()
const emit = defineEmits<{ close: []; created: [id: string] }>()
const store = useRecruitment()
const { busy, error, notice, run } = useAction()
const editing = ref(!props.job)
const tab = ref('profile')
const [profileTab, sourceTab, rulesTab, versionTab] = [
  ['profile', '岗位画像'], ['source', '职位描述'], ['rules', '招聘要求'], ['versions', '版本与差异'],
] as const
const tabs = [profileTab, sourceTab, rulesTab, versionTab]
const active = computed(() => props.job ? current(props.job) : undefined)
const confirmed = computed(() => props.job?.versions.find(version => version.number === props.job?.confirmed))
const draft = computed(() => active.value && active.value.number !== props.job?.confirmed ? active.value : undefined)
const shown = computed(() => confirmed.value ?? active.value)
const form = ref<JobData>(blankJob())
const explanation = ref('')
const revision = ref(0)
const compared = ref<number>()
const pendingState = ref<Job['state']>()
const loadedFile = ref<HTMLInputElement>()
const totalWeight = computed(() => form.value.weights.reduce((sum, weight) => sum + (Number(weight.value) || 0), 0))
const compare = computed(() => props.job?.versions.find(version => version.number === compared.value))
const jobRequirements = (data: JobData) => [
  { label: '必要要求', entries: lines(data.required) },
  { label: '优先条件', entries: lines(data.preferred) },
].filter(group => group.entries.length)
const shownRequirements = computed(() => shown.value ? jobRequirements(shown.value.data) : [])
const activeRequirements = computed(() => active.value ? jobRequirements(active.value.data) : [])

function begin() {
  if (!active.value) return
  const data = active.value.data
  form.value = { ...data, weights: data.weights.map(weight => ({ ...weight })) }
  explanation.value = ''
  revision.value = active.value.number
  error.value = ''
  editing.value = true
}

async function readJd(event: Event) {
  const input = event.target as HTMLInputElement
  const file = input.files?.[0]
  input.value = ''
  if (!file) return
  await run(async () => {
    if (!/\.(txt|md|markdown)$/i.test(file.name) || file.size > 1024 * 1024) throw new Error('请选择 1 MB 以内的 TXT 或 Markdown 文件。')
    try {
      const text = new TextDecoder('utf-8', { fatal: true }).decode(await file.arrayBuffer())
      if (!text.trim()) throw new Error()
      form.value.jd = text
      form.value.source = file.name
    } catch { throw new Error('职位文件为空或无法读取，请使用 UTF-8 文本。') }
  }, '已载入职位描述')
}

function save() {
  const id = props.job?.id
  return run(async () => {
    const data: JobData = { ...form.value, weights: form.value.weights.map(weight => ({ name: weight.name, value: Number(weight.value) })) }
    for (const key of ['title', 'company', 'city', 'owner', 'source', 'jd', 'required', 'preferred'] as const) data[key] = data[key].trim()
    if (!data.title || !data.company || !data.city || !data.owner || !data.jd) throw new Error('请完整填写职位、公司、城市、负责人和职位描述。')
    if (data.weights.some(weight => !Number.isInteger(weight.value) || weight.value < 0 || weight.value > 100) || totalWeight.value !== 100) {
      throw new Error('每项权重须为 0–100 之间的整数，合计须为 100。')
    }
    const at = now()
    if (!id) {
      const newJobId = newId('J')
      await store.save(state => {
        state.jobs.unshift({ id: newJobId, state: '待确认', confirmed: null, versions: [{ number: 1, data, at, reason: '录入职位描述' }] })
      })
      emit('created', newJobId)
      return
    }
    const reason = explanation.value.trim()
    if (!reason) throw new Error('请填写修订说明。')
    await store.save(state => {
      const job = state.jobs.find(item => item.id === id)
      if (!job || current(job).number !== revision.value) throw new Error('职位已更新，请重新打开编辑面板。')
      job.versions.push({ number: revision.value + 1, at, data, reason })
    })
    editing.value = false
    tab.value = 'versions'
  }, '职位草稿已保存')
}

function approve() {
  const id = props.job?.id
  const number = draft.value?.number
  return run(async () => {
    await store.save(state => {
      const job = state.jobs.find(item => item.id === id)
      if (!job || current(job).number !== number || job.confirmed === number) throw new Error('草稿已更新，请重新核对后确认。')
      if (!current(job).data.required.trim()) throw new Error('请先填写至少一项必要要求。')
      job.confirmed = number
      if (job.state === '待确认') job.state = '已暂停'
    })
    tab.value = 'profile'
  }, '职位版本已确认')
}

function changeState() {
  const id = props.job?.id
  const previous = props.job?.state
  const target = pendingState.value
  return run(async () => {
    await store.save(state => {
      const job = state.jobs.find(item => item.id === id)
      if (!job || job.confirmed === null || job.state !== previous || !target) throw new Error('职位状态已更新，请刷新后重试。')
      job.state = target
    })
    pendingState.value = undefined
  }, '招聘状态已更新')
}
</script>

<template>
  <RecordDrawer open wide :title="editing ? (job ? '修订职位描述' : '录入职位') : pendingState ? '变更招聘状态' : shown?.data.title || '职位详情'"
    :subtitle="job?.id" @close="!busy && emit('close')">
    <template v-if="!editing && !pendingState" #tabs>
      <button v-for="[key, label] in tabs" :key="key" type="button" :aria-pressed="tab === key" @click="tab = key; error = ''">{{ label }}</button>
    </template>

    <form v-if="editing" id="job-edit" class="drawer-stack" @submit.prevent="save">
      <section class="detail-section">
        <div class="detail-section-heading">
          <h3>职位信息</h3>
          <input ref="loadedFile" type="file" class="sr-only" tabindex="-1" aria-label="职位描述文件" accept=".txt,.md,.markdown" @change="readJd">
          <button type="button" class="text-button" :disabled="busy" @click="loadedFile?.click()">载入文本文件</button>
        </div>
        <div class="form-grid">
          <label class="form-field"><span>职位名称 *</span><input v-model="form.title" required></label>
          <label class="form-field"><span>公司 *</span><input v-model="form.company" required></label>
          <label class="form-field"><span>城市 *</span><input v-model="form.city" required></label>
          <label class="form-field"><span>负责人 *</span><input v-model="form.owner" required></label>
          <label class="form-field full-field"><span>职位描述 *</span><textarea v-model="form.jd" required rows="7" /></label>
        </div>
      </section>
      <section class="detail-section">
        <h3>招聘要求</h3>
        <label class="form-field"><span>必要要求</span><textarea v-model="form.required" rows="4" placeholder="确认版本前填写，每行一项" /></label>
      </section>
      <details class="detail-section job-extra-fields">
        <summary>职位来源与优先条件</summary>
        <div class="form-grid">
          <label class="form-field"><span>职位来源</span><input v-model="form.source"></label>
          <label class="form-field"><span>优先条件</span><textarea v-model="form.preferred" rows="4" placeholder="每行填写一项" /></label>
        </div>
      </details>
      <section class="detail-section">
        <div class="detail-section-heading"><h3>匹配权重</h3><span class="job-total-weight" :data-valid="totalWeight === 100">合计 {{ totalWeight }} / 100</span></div>
        <div class="weight-grid">
          <label v-for="weight in form.weights" :key="weight.name" class="form-field"><span>{{ weight.name }}</span>
            <input v-model.number="weight.value" type="number" min="0" max="100" required>
          </label>
        </div>
      </section>
      <label v-if="job" class="form-field"><span>修订说明 *</span><textarea v-model="explanation" required rows="2" /></label>
    </form>

    <p v-else-if="pendingState" class="drawer-note">将「{{ shown?.data.title }}」从{{ job?.state }}调整为{{ pendingState }}。</p>

    <div v-else-if="job && shown" class="drawer-stack">
      <div class="dossier job-dossier">
        <div class="job-dossier-identity">
          <strong class="job-company">{{ shown.data.company }}</strong>
          <ul class="job-dossier-facts">
            <li v-if="shown.data.city">{{ shown.data.city }}</li>
            <li v-if="shown.data.owner">负责人 {{ shown.data.owner }}</li>
            <li v-if="shown.data.source">来源 {{ shown.data.source }}</li>
          </ul>
        </div>
        <div class="job-dossier-state">
          <RecordStatus :status="job.state" />
          <span v-if="confirmed" class="record-tag job-confirmed">确认版 v{{ confirmed.number }}</span>
          <span v-if="draft" class="record-tag job-pending">待确认 v{{ draft.number }}</span>
        </div>
      </div>
      <template v-if="tab === 'profile'">
        <section class="detail-section">
          <h3>招聘要求 <small v-if="confirmed && draft" class="job-version-context">确认版 v{{ shown.number }}</small></h3>
          <div v-if="shownRequirements.length" class="comparison-grid" :class="{ 'job-single-column': shownRequirements.length === 1 }">
            <div v-for="group in shownRequirements" :key="group.label">
              <h4>{{ group.label }}</h4>
              <ul class="detail-list"><li v-for="(entry, index) in group.entries" :key="index">{{ entry }}</li></ul>
            </div>
          </div>
          <p v-if="!shown.data.required.trim()" class="job-pending-text">待补充必要要求。</p>
        </section>
      </template>
      <section v-if="tab === 'source'" class="detail-section">
        <h3>职位描述原文 <small class="job-version-context">{{ draft ? '待确认' : '确认版' }} v{{ active?.number }}</small></h3>
        <pre class="source-text jd-text">{{ active?.data.jd }}</pre>
      </section>
      <template v-if="tab === 'rules' && active">
        <section class="detail-section">
          <h3>招聘要求 <small class="job-version-context">{{ draft ? '待确认' : '确认版' }} v{{ active.number }}</small></h3>
          <div v-if="activeRequirements.length" class="comparison-grid" :class="{ 'job-single-column': activeRequirements.length === 1 }">
            <div v-for="group in activeRequirements" :key="group.label">
              <h4>{{ group.label }}</h4>
              <ul class="detail-list"><li v-for="(entry, index) in group.entries" :key="index">{{ entry }}</li></ul>
            </div>
          </div>
          <p v-if="!active.data.required.trim()" class="job-pending-text">待补充必要要求。</p>
        </section>
        <section class="detail-section">
          <h3>匹配权重</h3>
          <ul class="weight-list"><li v-for="weight in active.data.weights" :key="weight.name">
            <span>{{ weight.name }}</span><meter min="0" max="100" :value="weight.value" :aria-label="weight.name + '权重'" /><span>{{ weight.value }}%</span>
          </li></ul>
        </section>
      </template>
      <template v-if="tab === 'versions'">
        <section class="detail-section">
          <h3>职位版本</h3>
          <ul class="drawer-list"><li v-for="version in [...job.versions].reverse()" :key="version.number">
            <div><strong>v{{ version.number }}</strong><small>{{ version.reason }} / {{ dateLabel(version.at) }}</small></div>
            <span class="record-tag">{{ version.number === job.confirmed ? '当前确认版' : version.number === draft?.number ? '待确认' : '历史版' }}</span>
            <button type="button" class="text-button" @click="compared = version.number">查看版本</button>
          </li></ul>
        </section>
        <section v-if="compare" class="detail-section">
          <h3>{{ confirmed && compare.number !== confirmed.number ? '与当前确认版对照' : '版本原文' }}</h3>
          <div class="comparison-grid">
            <div v-if="confirmed && compare.number !== confirmed.number"><h4>当前确认版 v{{ confirmed.number }}</h4><pre class="source-text jd-text">{{ confirmed.data.jd }}</pre></div>
            <div><h4>版本 v{{ compare.number }}</h4><pre class="source-text jd-text">{{ compare.data.jd }}</pre></div>
          </div>
        </section>
      </template>
    </div>
    <p v-if="error" class="inline-error" role="alert">{{ error }}</p>
    <p v-if="notice" class="action-notice" role="status">{{ notice }}</p>

    <template #footer>
      <template v-if="editing">
        <button type="button" class="register-button" :disabled="busy" @click="job ? (editing = false, error = '') : emit('close')">取消</button>
        <button type="submit" form="job-edit" class="register-button primary" :disabled="busy">保存职位草稿</button>
      </template>
      <template v-else-if="pendingState">
        <button type="button" class="register-button" :disabled="busy" @click="pendingState = undefined; error = ''">取消</button>
        <button type="button" class="register-button primary" :disabled="busy" @click="changeState">确认状态变更</button>
      </template>
      <template v-else-if="job">
        <button v-if="job.confirmed !== null && job.state !== '已关闭'" type="button" class="register-button" :disabled="busy" @click="pendingState = '已关闭'; error = ''">关闭职位</button>
        <button v-if="job.confirmed !== null" type="button" class="register-button" :disabled="busy"
          @click="pendingState = job.state === '招聘中' ? '已暂停' : '招聘中'; error = ''">{{ job.state === '招聘中' ? '暂停招聘' : '开放职位' }}</button>
        <button type="button" class="register-button" :class="{ primary: !draft }" :disabled="busy" @click="begin">修订职位</button>
        <button v-if="draft" type="button" class="register-button primary" :disabled="busy" @click="approve">确认职位版本</button>
      </template>
    </template>
  </RecordDrawer>
</template>

<style scoped>
.job-extra-fields summary { cursor: pointer; font-weight: var(--font-weight-strong); }
.job-extra-fields[open] summary { margin-bottom: 9px; }
.job-dossier { justify-content: space-between; gap: 7px 14px; }
.job-dossier-identity { min-width: min(220px, 100%); }
.job-company { color: var(--accent); overflow-wrap: anywhere; }
.job-dossier-facts, .job-dossier-state { display: flex; flex-wrap: wrap; gap: 3px 10px; }
.job-dossier-facts { margin: 4px 0 0; padding: 0; list-style: none; color: var(--quiet); font-size: var(--font-size-meta); }
.job-dossier-facts li { overflow-wrap: anywhere; }
.job-dossier-state { align-items: center; }
.job-confirmed, .job-total-weight[data-valid="true"] { color: var(--candidate-green); }
.job-pending, .job-pending-text, .job-total-weight[data-valid="false"] { color: var(--candidate-orange); }
.job-pending-text { margin: 5px 0 0; }
.job-total-weight, .job-version-context { font-size: var(--font-size-meta); font-weight: var(--font-weight-strong); }
.job-version-context { color: var(--quiet); }
.job-single-column { grid-template-columns: minmax(0, 1fr); }
</style>
