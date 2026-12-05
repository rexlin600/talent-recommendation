<script setup lang="ts">
import { computed, nextTick, onBeforeUnmount, ref, watch } from 'vue'
import { Close, EditPen, Search, Suitcase, Warning } from '@element-plus/icons-vue'
import { ResumeApiError } from '../../api/resumes'
import { talentApi, talentErrorMessage, type FitTarget, type JobComparison, type JobOption } from '../../api/talents'

const props = defineProps<{ talentId: string; profileVersion: number }>()
const emit = defineEmits<{ refresh: [] }>()
const open = ref(false)
const mode = ref<'manual' | 'catalog'>('manual')
const title = ref('')
const required = ref('')
const preferred = ref('')
const search = ref('')
const options = ref<JobOption[]>([])
const selected = ref('')
const selectedJob = computed(() => options.value.find(job => job.id === selected.value))
const result = ref<JobComparison>()
const loading = ref(false)
const searching = ref(false)
const optionsError = ref('')
const error = ref('')
const conflict = ref(false)
const optionsRevision = ref(0)
const firstField = ref<HTMLInputElement>()
const trigger = ref<HTMLButtonElement>()
const resultHeading = ref<HTMLElement>()
let request: AbortController | undefined
const stateLabels = { supported: '支持', gap: '明确差距', unknown: '待核实' }
const tierLabels = { hard: '硬性', required: '必要', requirement: '岗位要求', preferred: '优先', bonus: '加分' }
function conditions(value: string) {
  return [...new Set(value.split(/\r?\n/).map(line => line.trim()).filter(Boolean))]
}
const requiredLines = computed(() => conditions(required.value))
const preferredLines = computed(() => conditions(preferred.value))
const invalid = computed(() => [requiredLines.value, preferredLines.value].some(lines => lines.length > 30 || lines.some(line => line.length > 192)))
const ready = computed(() => mode.value === 'catalog' ? !!selectedJob.value :
  !!title.value.trim() && !invalid.value && requiredLines.value.length + preferredLines.value.length > 0)
const conclusion = computed(() => {
  const all = result.value?.results ?? []
  const must = all.filter(row => row.required)
  if (!all.length) return '此岗位尚未登记可对照的条件'
  if (!must.length) return '本次对照用于核对岗位要求和加权条件'
  if (must.some(row => row.state === 'gap')) return '部分必要条件存在明确差距'
  if (must.some(row => row.state === 'unknown')) return '部分必要条件仍需核实'
  return '所列必要条件均有资料支持'
})
function resetResult() {
  request?.abort()
  result.value = undefined
  error.value = ''
  conflict.value = false
  loading.value = false
}
watch([mode, title, required, preferred, selected, search], resetResult, { flush: 'sync' })
watch(() => [props.talentId, props.profileVersion], () => {
  resetResult()
  open.value = false
  mode.value = 'manual'
  title.value = ''; required.value = ''; preferred.value = ''; selected.value = ''; search.value = ''
})
watch([open, mode, search, optionsRevision], ([shown, inputMode, term], _, onCleanup) => {
  optionsError.value = ''; options.value = []; selected.value = ''; searching.value = false
  if (!shown || inputMode !== 'catalog') return
  searching.value = true
  const controller = new AbortController()
  const timer = window.setTimeout(async () => {
    try {
      const jobs = await talentApi.jobOptions(props.talentId, term, controller.signal)
      if (!controller.signal.aborted) options.value = jobs
    } catch (cause) {
      if (!controller.signal.aborted) optionsError.value = talentErrorMessage(cause, '岗位读取失败，请重试。')
    } finally { if (!controller.signal.aborted) searching.value = false }
  }, term ? 180 : 0)
  onCleanup(() => { clearTimeout(timer); controller.abort() })
})
onBeforeUnmount(() => request?.abort())
async function show() {
  open.value = true
  await nextTick()
  firstField.value?.focus({ preventScroll: true })
}
async function editRequirements() {
  resetResult()
  await nextTick()
  firstField.value?.focus({ preventScroll: true })
}
async function close() {
  resetResult()
  open.value = false
  await nextTick()
  trigger.value?.focus({ preventScroll: true })
}
async function compare() {
  if (!ready.value || loading.value) return
  resetResult()
  const controller = new AbortController()
  request = controller
  const base = { expectedProfileVersion: props.profileVersion }
  const target: FitTarget = mode.value === 'catalog' && selectedJob.value
    ? { ...base, kind: 'catalog', jobId: selectedJob.value.id }
    : { ...base, kind: 'manual', title: title.value.trim(), required: requiredLines.value, preferred: preferredLines.value }
  loading.value = true
  try {
    const data = await talentApi.compareJob(props.talentId, target, controller.signal)
    if (controller.signal.aborted || data.profileVersion !== props.profileVersion) return
    result.value = data
    await nextTick()
    resultHeading.value?.focus({ preventScroll: true })
  } catch (cause) {
    if (controller.signal.aborted) return
    conflict.value = cause instanceof ResumeApiError && cause.status === 409
    error.value = talentErrorMessage(cause, '岗位对照暂时不可用，请重试。')
  } finally { if (!controller.signal.aborted) loading.value = false }
}
</script>

<template>
  <div class="job-fit" data-job-fit>
    <div v-if="!open" class="fit-intro">
      <p>选择招聘中的岗位，或输入你要核对的任职条件。</p>
      <button ref="trigger" type="button" class="register-button" @click="show"><Suitcase aria-hidden="true" />对照岗位要求</button>
    </div>
    <template v-else>
      <div class="fit-controls">
        <div v-if="!result" class="mode-switch" aria-label="岗位来源">
          <button type="button" :aria-pressed="mode === 'manual'" @click="mode = 'manual'">手填岗位</button>
          <button type="button" :aria-pressed="mode === 'catalog'" @click="mode = 'catalog'">招聘中岗位</button>
        </div>
        <button v-else class="text-button" type="button" @click="editRequirements"><EditPen aria-hidden="true" />修改岗位要求</button>
        <button type="button" class="text-button" aria-label="收起岗位对照" @click="close"><Close aria-hidden="true" />收起</button>
      </div>
      <form v-if="!result" class="fit-form" @submit.prevent="compare">
        <template v-if="mode === 'manual'">
          <label>岗位名称<input ref="firstField" v-model="title" maxlength="192" placeholder="例如 教学助理" required></label>
          <div class="requirements">
            <label>必要条件<textarea v-model="required" rows="3" placeholder="每行一项，例如&#10;熟练使用 Excel&#10;普通话二级甲等" /></label>
            <label>优先条件<textarea v-model="preferred" rows="3" placeholder="每行一项，可选" /></label>
          </div>
          <p v-if="invalid" class="inline-error" role="alert">每栏最多 30 项，每项最多 192 字。</p>
        </template>
        <template v-else>
          <label>查找招聘中岗位<input ref="firstField" v-model="search" maxlength="192" type="search" placeholder="按岗位名称或公司搜索"></label>
          <p v-if="searching" role="status">正在查找岗位…</p>
          <p v-else-if="optionsError" class="inline-error" role="alert">{{ optionsError }} <button type="button" class="text-button" @click="optionsRevision++">重新加载岗位</button></p>
          <label v-else-if="options.length">选择岗位<select v-model="selected"><option value="">请选择</option><option v-for="job in options" :key="job.id" :value="job.id">{{ job.title }}{{ job.company ? ' · ' + job.company : '' }}</option></select></label>
          <p v-else class="catalog-empty"><Search aria-hidden="true" />{{ search ? '没有符合搜索条件的招聘中岗位。' : '当前没有已确认的招聘中岗位。' }} <button type="button" class="text-button" @click="mode = 'manual'">手填岗位要求</button></p>
        </template>
        <div v-if="mode === 'manual' || selectedJob" class="submit-row"><button type="submit" class="register-button primary" :disabled="!ready || loading || conflict">{{ loading ? '正在对照…' : '开始对照' }}</button></div>
      </form>
      <p v-if="error" class="inline-error" role="alert">{{ error }} <button v-if="conflict" type="button" class="text-button" @click="emit('refresh')">刷新档案与岗位</button></p>
      <section v-if="result" class="fit-result" data-fit-result aria-live="polite">
        <div class="result-title"><component :is="result.results.some(row => row.state === 'gap' && row.required) ? Warning : Suitcase" aria-hidden="true" /><h4 ref="resultHeading" tabindex="-1">{{ result.title }}</h4></div>
        <strong class="conclusion">{{ conclusion }}</strong>
        <ul><li v-for="(item, index) in result.results" :key="index" :data-fit-state="item.state">
          <div><span class="verdict">{{ stateLabels[item.state] }}</span><strong>{{ item.requirement }}</strong><small>{{ item.tier ? tierLabels[item.tier] : item.required ? '必要' : '优先' }}</small></div>
          <p>{{ item.observation }}</p>
        </li></ul>
      </section>
    </template>
  </div>
</template>

<style scoped>
.job-fit { color: var(--ink); }
.fit-intro, .fit-controls, .submit-row, .catalog-empty, .result-title, .fit-result li div { display: flex; align-items: center; flex-wrap: wrap; gap: 6px 12px; }
.fit-intro, .fit-controls { justify-content: space-between; }
.fit-intro p, .fit-form p { margin: 0; color: var(--quiet); }
.job-fit button svg, .catalog-empty svg { width: 15px; height: 15px; vertical-align: middle; }
.fit-controls { margin-bottom: 10px; }
.mode-switch { display: inline-flex; background: var(--desk); border: 1px solid var(--rule); border-radius: 6px; padding: 2px; }
.mode-switch button { background: transparent; border: 0; border-radius: 4px; padding: 5px 10px; color: var(--quiet); }
.mode-switch button[aria-pressed=true] { background: var(--paper); color: var(--accent); box-shadow: 0 1px 3px #163d351f; }
.fit-form, .fit-form label { display: grid; gap: 6px; }
.fit-form { gap: 10px; }
.fit-form label { min-width: 0; font-size: var(--font-size-meta); font-weight: var(--font-weight-semibold); }
.fit-form input, .fit-form textarea, .fit-form select { width: 100%; min-width: 0; padding: 7px 9px; color: var(--ink); border: 1px solid var(--control-border); border-radius: 5px; background: var(--paper); font: inherit; font-weight: var(--font-weight-regular); }
.fit-form textarea { resize: vertical; }
.requirements { display: grid; grid-template-columns: 1fr 1fr; gap: 10px; }
.fit-result { border-top: 1px solid var(--rule); margin-top: 14px; padding-top: 12px; }
.result-title svg { width: 16px; color: var(--accent); }
.result-title h4 { margin: 0; font-size: var(--font-size-subheading); }
.result-title small, .fit-result li small { margin-left: 6px; color: var(--quiet); font-size: var(--font-size-caption); }
.conclusion { display: block; margin: 5px 0; }
.fit-result ul { padding: 0; margin: 0; list-style: none; }
.fit-result li { padding: 8px 0; border-bottom: 1px solid var(--soft-rule); overflow-wrap: anywhere; }
.fit-result li p { color: var(--quiet); margin: 3px 0 0; }
.verdict { display: inline-block; padding: 2px 7px; border-radius: 12px; color: #365b75; background: #ebf1f5; font-size: var(--font-size-caption); }
[data-fit-state=supported] .verdict { color: #285f50; background: #e7f3ec; }
[data-fit-state=gap] .verdict { color: #8a462d; background: #faede3; }
@container (max-width: 500px) { .requirements { grid-template-columns: 1fr; } }
</style>
