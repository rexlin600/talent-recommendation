<script setup lang="ts">
import { computed, nextTick, onBeforeUnmount, onMounted, ref, watch } from 'vue'
import {
  jobApi, jobError, jobParseStatuses, jobPublishBlocker, jobQualityStatuses, jobStatuses,
  type JobActivity, type JobDetail, type JobPortrait, type JobProfileInput, type JobRecordFields,
  type JobSections, type JobSource, type JobStatus,
} from '../../api/jobs'
import DrawerActions from '../../components/management/DrawerActions.vue'
import RecordDrawer from '../../components/management/RecordDrawer.vue'
import RecordHistory from '../../components/management/RecordHistory.vue'
import RecordStatus from '../../components/management/RecordStatus.vue'
import RecordTime from '../../components/management/RecordTime.vue'
import { dateLabel } from '../../domain/recruitment'
import JobCreateDialog from './JobCreateDialog.vue'
import JobFieldEvidence from './JobFieldEvidence.vue'
import JobProfilePanel from './JobProfilePanel.vue'
import JobPortraitPanel from './JobPortraitPanel.vue'
import JobRecordFacts from './JobRecordFacts.vue'
import {
  copyJobFacts, copyJobSections, jobRecordFacts, jobSourceFields, sectionSpecs, textItems,
} from './jobProfileFields'

const props = defineProps<{ id: string; initialTab?: 'source' | 'portrait' }>()
const emit = defineEmits<{ close: []; changed: [] }>()
const tabs = [['profile', '岗位详情'], ['portrait', '岗位画像'], ['source', '岗位原文'], ['evidence', '字段证据'], ['logs', '处理日志']] as const
const tab = ref<typeof tabs[number][0]>(props.initialTab ?? 'profile')
watch(() => props.initialTab, value => { if (value) changeTab(value) })
const publishedPortrait = ref<JobPortrait>()
const portraitReload = ref(0)
let portraitChannel: BroadcastChannel | undefined
const conditionEvidence = computed(() => publishedPortrait.value?.conditions?.filter(
  row => row.enabled !== false && (row.evidence.length || row.reviewReason),
) ?? [])
const mappingReview = computed(() => {
  const leaves = new Map<string, boolean>()
  for (const condition of publishedPortrait.value?.conditions ?? []) {
    if (condition.enabled === false) continue
    for (const term of condition.rule?.terms ?? [condition]) {
      if (!term.termId || !term.catalog) continue
      leaves.set(term.termId, Boolean(term.conceptRef) || leaves.get(term.termId) === true)
    }
  }
  return leaves.size ? { matched: [...leaves.values()].filter(Boolean).length, total: leaves.size } : undefined
})
onMounted(() => {
  if (typeof BroadcastChannel === 'undefined') return
  portraitChannel = new BroadcastChannel('job-portrait-updated')
  portraitChannel.onmessage = event => {
    if (String(event.data) === props.id) portraitReload.value++
  }
})
onBeforeUnmount(() => portraitChannel?.close())
const conditionEvidenceLoading = ref(false)
const conditionEvidenceError = ref('')
const action = ref<'edit' | 'recruiting' | 'replace'>()
const data = ref<JobDetail>()
const sources = ref<JobSource[]>([])
const activity = ref<JobActivity[]>([])
const selectedSourceId = ref('')
const evidenceSourceId = ref('')
const evidenceAttemptId = ref('')
const loading = ref(true)
const busy = ref(false)
const error = ref('')
const notice = ref('')
const reload = ref(0)
const status = ref<JobStatus>(1)
const headcount = ref<number | ''>('')
const headcountNote = ref('')
const recruitingStart = ref('')
const recruitingEnd = ref('')
const editor = ref<JobProfileInput>({ profile: {}, details: {} })
const replacement = ref<{ id: string; editToken: number; profile: JobRecordFields; jdText: string }>()
let actionToken: number
let editBaseline: JobProfileInput
let recruitingBaselineNote: string | null
const actionError = ref<HTMLElement>()
const panel = ref<HTMLDivElement>()
const activityError = ref('')
const activityLoading = ref(false)

const profile = computed(() => data.value?.profile)
const job = computed(() => data.value?.job)
const companyName = computed(() => profile.value?.companyName ?? job.value?.companyName)
const sourceJobNo = computed(() => profile.value?.sourceJobNo ?? job.value?.sourceJobNo)
const workCity = computed(() => profile.value?.workCity ?? job.value?.workCity)
const shownFields = computed<JobProfileInput>(() => ({
  profile: profile.value ?? {},
  details: data.value?.details ?? {},
}))
const editBlock = ref<string>()
const inlineAction = computed(() => action.value === 'edit' || action.value === 'recruiting')
const roundsAtEdit = new WeakMap<object, number>()
const positionName = computed(() => profile.value?.title || job.value?.title)
const sourceForProfile = computed(() => profile.value?.parseSnapshotId
  ? sources.value.find(source => source.attempts.some(attempt => attempt.snapshot?.id === profile.value?.parseSnapshotId)) : undefined)
const shownSource = computed(() => sources.value.find(source => source.id === selectedSourceId.value)
  ?? sources.value.find(source => source.selected) ?? sources.value[0])
const sourceFacts = computed(() => shownSource.value ? jobRecordFacts(jobSourceFields, shownSource.value) : [])
const originalText = computed(() => shownSource.value?.jdText
  || shownSource.value?.attempts.find(attempt => attempt.snapshot?.rawText?.trim())?.snapshot?.rawText)
const evidenceSource = computed(() => sources.value.find(source => source.id === evidenceSourceId.value)
  ?? sourceForProfile.value ?? shownSource.value)
const evidenceAttempt = computed(() => {
  const attempts = evidenceSource.value?.attempts ?? []
  const snapshot = profile.value?.parseSnapshotId
  return attempts.find(attempt => attempt.id === evidenceAttemptId.value)
    ?? (snapshot ? attempts.find(attempt => attempt.snapshot?.id === snapshot) : undefined)
    ?? attempts.find(attempt => attempt.snapshot) ?? attempts[0]
})
const parseState = computed(() => job.value?.latestParseStatus)
const running = computed(() => parseState.value === 1 || parseState.value === 2)
const recruiting = computed(() => job.value?.status === 2)
const canEdit = computed(() => Boolean(job.value?.hasArchive) && !running.value && !recruiting.value)
const canPublish = computed(() => job.value && !jobPublishBlocker(job.value))
const sourceNeedsCorrection = computed(() => !recruiting.value && !running.value &&
  (parseState.value === 4 || job.value?.latestParseQualityStatus === 3))
const stateChoices = Object.entries(jobStatuses).map(([value, label]) => [Number(value) as JobStatus, label] as const)
const primaryAction = computed(() => {
  if (canPublish.value) return { label: '发布', run: publishProfile }
  return { label: '招聘状态', run: startRecruiting }
})
const hasMoreActions = computed(() => primaryAction.value.run !== startRecruiting || sourceNeedsCorrection.value)
const activityLabels: Record<string, string> = {
  create: '录入岗位',
  edit_profile: '更新岗位信息',
  calibrate_portrait: '编辑岗位画像条件',
  delete_portrait_condition: '删除岗位画像条件',
  restore_portrait_condition: '恢复岗位画像条件',
  confirm_profile: '档案确认',
  publish_job: '发布岗位',
  update_recruiting: '更新招聘状态',
  initialize_recruiting: '初始化招聘缺口',
  select_source: '选用岗位来源',
  replace_source: '补录岗位来源',
}
const history = computed(() => {
  const operations = activity.value.map(item => ({
    at: item.createdAt,
    actor: item.createdBy,
    action: activityLabels[item.action] || item.action,
    reason: item.reason ?? '',
  }))
  const parsing = sources.value.flatMap(source => source.attempts.flatMap(attempt => {
    const at = attempt.finishedAt || attempt.startedAt
    if (!at) return []
    return [{
      at,
      actor: '系统',
      action: `第 ${attempt.attemptNo} 次解析`,
      reason: sourceLabel(source),
      result: [
        jobParseStatuses[attempt.status],
        attempt.qualityStatus ? '质量 ' + jobQualityStatuses[attempt.qualityStatus] : '',
        attempt.failureReason,
      ].filter(Boolean).join(' · '),
    }]
  }))
  return [...operations, ...parsing].sort((left, right) => Date.parse(left.at) - Date.parse(right.at))
})

watch(reload, (_, __, onCleanup) => {
  const controller = new AbortController()
  let timer: ReturnType<typeof setTimeout> | undefined
  onCleanup(() => { controller.abort(); clearTimeout(timer) })
  loading.value = !data.value
  async function load(polling = false) {
    const results = await Promise.allSettled([
      jobApi.detail(props.id, controller.signal),
      jobApi.sources(props.id, controller.signal),
    ])
    if (controller.signal.aborted) return
    const [detail, sourceList] = results
    loading.value = false
    if (detail.status === 'fulfilled') {
      const previous = data.value
      data.value = detail.value
      if (polling && previous?.job.latestParseStatus !== detail.value.job.latestParseStatus) emit('changed')
    }
    if (sourceList.status === 'fulfilled') sources.value = sourceList.value
    const failed = results.find(result => result.status === 'rejected')
    error.value = failed ? jobError(failed.reason, '无法读取岗位详情。') : ''
    if (running.value) timer = setTimeout(() => void load(true), failed ? 5000 : 2500)
  }
  void load()
}, { immediate: true })

watch([() => props.id, reload, portraitReload, () => job.value?.archiveConfirmed, () => job.value?.editToken], ([id, , , confirmed], _, onCleanup) => {
  publishedPortrait.value = undefined
  conditionEvidenceError.value = ''
  conditionEvidenceLoading.value = Boolean(confirmed)
  if (!confirmed) return
  const controller = new AbortController()
  let timer: ReturnType<typeof setTimeout> | undefined
  onCleanup(() => { controller.abort(); clearTimeout(timer) })
  async function loadPortrait() {
    try {
      const result = await jobApi.portrait(id, controller.signal)
      if (controller.signal.aborted) return
      publishedPortrait.value = result ?? undefined
      conditionEvidenceError.value = ''
      if (result?.refreshing || result?.state === 1 || result?.state === 2) {
        timer = setTimeout(() => void loadPortrait(), 2500)
      }
    } catch (cause) {
      if (controller.signal.aborted) return
      publishedPortrait.value = undefined
      conditionEvidenceError.value = jobError(cause, '无法读取岗位画像依据。')
    } finally {
      if (!controller.signal.aborted) conditionEvidenceLoading.value = false
    }
  }
  void loadPortrait()
}, { immediate: true })

watch([tab, reload], ([current], _, onCleanup) => {
  if (current !== 'logs') return
  const controller = new AbortController()
  onCleanup(() => controller.abort())
  activityError.value = ''
  activityLoading.value = true
  void jobApi.activity(props.id, controller.signal)
    .then(rows => { if (!controller.signal.aborted) activity.value = rows })
    .catch(cause => { if (!controller.signal.aborted) activityError.value = jobError(cause, '无法读取操作记录。') })
    .finally(() => { if (!controller.signal.aborted) activityLoading.value = false })
})

function inlineBlock(key = editBlock.value) {
  return Array.from(panel.value?.querySelectorAll<HTMLElement>('[data-job-edit-block]') ?? [])
    .find(element => element.dataset.jobEditBlock === key)
}

watch(editBlock, async (value) => {
  if (!value) return
  await nextTick()
  const block = inlineBlock(value)
  block?.scrollIntoView({ block: 'nearest' })
  block?.querySelector<HTMLElement>('input:not([disabled]), textarea:not([disabled]), select:not([disabled]), button:not([disabled])')?.focus({ preventScroll: true })
})

function changeTab(value: typeof tab.value) {
  if (inlineAction.value && value !== tab.value) closeAction()
  tab.value = value
  notice.value = ''
  const scroller = panel.value?.closest('.drawer-body')
  if (scroller) scroller.scrollTop = 0
}

function closeAction() {
  const previous = editBlock.value
  error.value = ''
  action.value = undefined
  editBlock.value = undefined
  if (previous) void nextTick(() => inlineBlock(previous)?.querySelector<HTMLButtonElement>('.job-chapter-subheading button')?.focus({ preventScroll: true }))
}

function startEditing(key = 'compensation:薪资范围') {
  if (!job.value || !canEdit.value || action.value || busy.value) return
  changeTab('profile')
  actionToken = job.value.editToken
  editBaseline = { profile: copyJobFacts(profile.value ?? null), details: copyJobSections(data.value?.details ?? {}) }
  editor.value = { profile: copyJobFacts(profile.value ?? null), details: copyJobSections(data.value?.details ?? {}) }
  for (const draft of editor.value.details.interview ?? []) {
    if (Number(draft.roundNo) > 0) roundsAtEdit.set(draft, Number(draft.roundNo))
  }
  action.value = 'edit'
  editBlock.value = key
  error.value = ''
}

function startRecruiting() {
  if (!job.value || action.value || busy.value) return
  changeTab('profile')
  actionToken = job.value.editToken
  status.value = job.value.status
  headcount.value = job.value.openHeadcount ?? ''
  recruitingBaselineNote = job.value.headcountChangeNote
  headcountNote.value = recruitingBaselineNote ?? ''
  recruitingStart.value = job.value.recruitingStartedOn ?? ''
  recruitingEnd.value = job.value.recruitingEndsOn ?? ''
  action.value = 'recruiting'
  editBlock.value = 'recruiting:招聘状态与缺口'
  error.value = ''
}

function startReplacement() {
  const current = data.value
  if (!current || busy.value || recruiting.value) return
  const fields = copyJobFacts(current.profile)
  fields.title ||= current.job.title
  fields.companyName ||= current.job.companyName
  fields.workCity ||= current.job.workCity
  replacement.value = { id: props.id, editToken: current.job.editToken, profile: fields, jdText: originalText.value ?? '' }
  action.value = 'replace'
  error.value = ''
}

async function mutate(operation: () => Promise<unknown>, success: string) {
  if (busy.value) return
  busy.value = true
  error.value = ''
  notice.value = ''
  try {
    const result = await operation()
    if (result && typeof result === 'object' && 'job' in result) {
      data.value = result as JobDetail
    }
    closeAction()
    notice.value = success
    reload.value++
    emit('changed')
  } catch (cause) {
    error.value = jobError(cause)
    void nextTick(() => actionError.value?.focus({ preventScroll: true }))
  } finally {
    busy.value = false
  }
}

function saveProfile() {
  const profileFields: JobRecordFields = {}
  for (const [key, value] of Object.entries(editor.value.profile)) {
    if (JSON.stringify(value) !== JSON.stringify(editBaseline.profile[key])) profileFields[key] = value
  }
  const details: JobSections = {}
  const retainedRounds = new Map((editor.value.details.interview ?? []).flatMap(row => {
    const original = roundsAtEdit.get(row)
    return original == null ? [] : [[original, row.roundNo] as const]
  }))
  const editingRounds = editBlock.value === 'interviews:面试轮次'
  for (const name of new Set(sectionSpecs.map(section => section.name))) {
    const values = (editor.value.details[name] ?? []).map(row => {
      if (name !== 'contacts' || !editingRounds || row.interviewRoundNo == null) return row
      return { ...row, interviewRoundNo: retainedRounds.get(Number(row.interviewRoundNo)) ?? null }
    })
    const rows = values.filter(row => {
      if (name === 'workPlan' && row.stageType === 0) return Boolean(String(row.summaryText ?? '').trim())
      if (name === 'interview' && row.roundNo === 0) return Boolean(String(row.processSummary ?? '').trim())
      if (name === 'workTime' || name === 'onboarding') {
        return Object.values(row).some(value => Array.isArray(value) ? value.length > 0 : value != null && value !== '')
      }
      return true
    }).map(row => {
      if (name === 'workPlan' && row.stageType !== 3 && row.offJobTraining != null) {
        return { ...row, offJobTraining: null }
      }
      return row
    })
    if (JSON.stringify(rows) !== JSON.stringify(editBaseline.details[name] ?? [])) {
      details[name] = name === 'contacts' ? rows.map(row => {
        const { hasPhone, hasWechat, hasEmail, ...fields } = row
        for (const key of ['phone', 'wechat', 'email']) {
          if (typeof fields[key] === 'string') fields[key] = fields[key].trim()
        }
        return fields
      }) : rows
    }
  }
  const benefits = textItems(profileFields.benefits)
  if (benefits.length > 100 || benefits.some(item => item.length > 500)) {
    error.value = '最多填写 100 个福利标签，每项最多 500 个字符。'
    void nextTick(() => actionError.value?.focus({ preventScroll: true }))
    return
  }
  if (!Object.keys(profileFields).length && !Object.keys(details).length) {
    closeAction()
    return
  }
  void mutate(() => jobApi.save(props.id, actionToken, { profile: profileFields, details }), '已保存岗位信息。')
}

function publishProfile() {
  const current = job.value
  if (!current || !canPublish.value) return
  void mutate(() => jobApi.publish(props.id, current.editToken), '岗位已发布，当前为招聘中。')
}

function updateRecruiting() {
  const note = headcountNote.value.trim() || null
  void mutate(() => jobApi.recruiting(props.id, {
    editToken: actionToken,
    status: status.value,
    openHeadcount: headcount.value === '' ? null : Number(headcount.value),
    headcountChangeNote: note === recruitingBaselineNote ? undefined : note,
    recruitingStartedOn: recruitingStart.value || null,
    recruitingEndsOn: recruitingEnd.value || null,
  }), '已更新招聘状态。')
}

function sourceReplaced() {
  closeAction()
  selectedSourceId.value = ''
  evidenceSourceId.value = ''
  evidenceAttemptId.value = ''
  changeTab('source')
  reload.value++
  emit('changed')
}

function sourceLabel(source: JobSource) {
  return source.fileName || `录入文本 ${dateLabel(source.receivedAt)}`
}

function selectEvidenceSource(id: string) {
  evidenceSourceId.value = id
  evidenceAttemptId.value = ''
}

function viewAttemptEvidence(sourceId: string, attemptId: string) {
  evidenceSourceId.value = sourceId
  evidenceAttemptId.value = attemptId
  changeTab('evidence')
}

function canRetry(source: JobSource) {
  if (recruiting.value || (!source.jdText && !source.originalUrl)) return false
  const latest = source.attempts[0]
  if (!latest) return source.selected
  if (latest.status === 1 || latest.status === 2) return false
  if (latest.status === 4 || latest.status === 5 || latest.qualityStatus === 3) return true
  const snapshotId = profile.value?.parseSnapshotId
  return source.selected && (!snapshotId || !source.attempts.some(attempt => attempt.snapshot?.id === snapshotId))
}

</script>

<template>
  <JobCreateDialog v-if="action === 'replace' && replacement" :replacing="replacement" @close="closeAction"
    @created="sourceReplaced" />
  <RecordDrawer v-else class="record-detail job-detail" open wide title="岗位详情" @close="!busy && (action ? closeAction() : emit('close'))">
    <template v-if="data" #tabs>
      <button v-for="[key, label] in tabs" :key="key" type="button" :aria-pressed="tab === key" :disabled="busy || inlineAction" @click="changeTab(key)">{{ label }}</button>
      <DrawerActions v-if="job" label="岗位操作" :disabled="busy || loading || inlineAction">
        <button type="button" class="register-button primary" :disabled="busy || loading || inlineAction" @click="primaryAction.run()">{{ primaryAction.label }}</button>
        <template v-if="hasMoreActions" #more>
          <button v-if="primaryAction.run !== startRecruiting" type="button" :disabled="busy || loading" @click="startRecruiting">招聘状态</button>
          <button v-if="sourceNeedsCorrection" type="button" :disabled="busy || loading" @click="startReplacement">补录岗位来源</button>
        </template>
      </DrawerActions>
    </template>
    <div ref="panel" class="drawer-stack job-detail-content">
      <p v-if="error && !inlineAction" ref="actionError" class="register-warning" tabindex="-1" role="alert">
        {{ error }}<button v-if="!action && !busy" type="button" class="text-button" @click="reload++">重新读取</button>
      </p>
      <p v-if="notice && !action" class="drawer-note" role="status">{{ notice }}</p>
      <p v-if="loading" class="secondary" role="status">正在读取岗位详情…</p>
      <template v-else-if="job">
        <header class="job-detail-summary">
          <div class="job-summary-title">
            <h3>{{ positionName || '未命名岗位' }}</h3>
            <RecordStatus :status="jobStatuses[job.status]" />
            <span v-if="sourceJobNo" class="job-summary-identifier">岗位编号 {{ sourceJobNo }}</span>
          </div>
          <dl v-if="companyName || workCity || job.openHeadcount != null || job.recruitingStartedOn" class="job-summary-fields">
            <div v-if="companyName"><dt>用人单位</dt><dd class="job-summary-organization">{{ companyName }}</dd></div>
            <div v-if="workCity"><dt>工作区域</dt><dd>{{ workCity }}</dd></div>
            <div v-if="job.openHeadcount != null"><dt>当前缺口</dt><dd class="job-summary-headcount">{{ job.openHeadcount }} 人</dd></div>
            <div v-if="job.recruitingStartedOn"><dt>本轮开始</dt><dd>{{ job.recruitingStartedOn }}</dd></div>
          </dl>
          <div v-if="job.archiveConfirmed && (tab === 'profile' || tab === 'portrait')" class="job-summary-review" aria-label="岗位词条匹配">
            <span v-if="mappingReview">已匹配 {{ mappingReview.matched }}/{{ mappingReview.total }}</span>
            <span v-else-if="conditionEvidenceLoading" role="status">正在读取词条匹配…</span>
            <button v-else-if="conditionEvidenceError" type="button" class="text-button" @click="portraitReload++">重新读取词条匹配</button>
            <RouterLink :to="{ name: 'knowledge', query: { jobId: id, view: 'term', subjectType: 'job', status: 'pending' } }"
              class="text-button">查看词条审核</RouterLink>
          </div>
        </header>
        <section v-if="tab === 'profile'" class="job-overview-information" aria-label="岗位档案">
          <p v-if="!job.hasArchive || !canEdit" class="drawer-note job-profile-notice">
            {{ !job.hasArchive ? (running ? '正在解析岗位信息。' : '暂无结构化岗位信息。') : (recruiting ? '招聘中的岗位档案为只读。需要修改时，先在本页暂停招聘。' : '正在解析，档案暂为只读。') }}
          </p>
          <form @submit.prevent="action === 'recruiting' ? updateRecruiting() : action === 'edit' && saveProfile()">
            <fieldset class="form-fieldset" :disabled="busy">
              <JobProfilePanel :model-value="action === 'edit' ? editor : shownFields" :recruiting-details="job"
                :editable="canEdit" :edit-block="editBlock" :busy="busy" :saving="busy"
                @edit="startEditing" @cancel="closeAction" @recruiting="startRecruiting">
                <template #recruiting>
                  <div class="form-grid">
                    <label class="form-field"><span>招聘状态</span>
                      <select v-model="status">
                        <option v-for="[value, label] in stateChoices" :key="value" :value="value"
                          :disabled="(value === 2 && !recruiting) || (value === 1 && recruiting)">{{ label }}</option>
                      </select>
                    </label>
                    <label class="form-field"><span>当前待招人数</span><input v-model.number="headcount" type="number" min="0" max="4294967295" step="1"></label>
                    <label class="form-field"><span>招聘开始日期</span><input v-model="recruitingStart" type="date"></label>
                    <label class="form-field"><span>招聘截止日期</span><input v-model="recruitingEnd" type="date" :min="recruitingStart || undefined"></label>
                  </div>
                </template>
                <template #feedback>
                  <p v-if="action === 'edit' && job.archiveConfirmed" class="drawer-note">修改已确认的档案后，需重新发布才能用于推荐。</p>
                  <p v-if="error" ref="actionError" class="register-warning" tabindex="-1" role="alert">{{ error }}
                    <button class="text-button" type="button" @click="closeAction(); reload++">放弃修改并重新读取</button>
                  </p>
                </template>
              </JobProfilePanel>
            </fieldset>
          </form>
        </section>
        <JobPortraitPanel v-else-if="tab === 'portrait'" :job-id="id" :archive-confirmed="job.archiveConfirmed"
          :edit-token="job.editToken" :recruiting="recruiting" />
        <template v-else-if="tab === 'source'">
          <section class="detail-section">
            <div class="detail-section-heading record-original-heading">
              <h3>岗位原文</h3>
              <div class="job-detail-states">
                <a v-if="shownSource?.originalUrl" :href="jobApi.originalHref(id, shownSource.id)" class="register-button record-original-download">下载原件</a>
                <button v-if="!recruiting" type="button" class="text-button" :disabled="busy" @click="startReplacement">补录岗位来源</button>
              </div>
            </div>
            <label v-if="shownSource" class="form-field job-source-selector"><span>原文来源</span>
              <select :value="shownSource.id" @change="selectedSourceId = ($event.target as HTMLSelectElement).value">
                <option v-for="source in sources" :key="source.id" :value="source.id">{{ sourceLabel(source) }}{{ source.selected ? ' · 当前来源' : '' }}</option>
              </select>
            </label>
            <div v-if="sourceFacts.length" class="job-source-metadata">
              <JobRecordFacts :facts="sourceFacts" />
            </div>
            <p v-if="shownSource?.extractionComplete === false" class="register-warning" role="status">
              正文尚未提取完整。已保留可读取部分，你可以下载原件核对或重新解析。
            </p>
            <p v-else-if="shownSource?.extractionMethod === 'vision' || shownSource?.extractionMethod === 'cloud-document'" class="drawer-note">
              正文含模型转写内容，可下载原件核对。
            </p>
            <ul v-if="shownSource?.extractionWarnings?.length" class="secondary">
              <li v-for="warning in shownSource.extractionWarnings" :key="warning">{{ warning }}</li>
            </ul>
            <div v-if="originalText?.trim()" class="record-original-text" role="region" aria-label="岗位原文" tabindex="0">{{ originalText }}</div>
            <p v-else class="secondary">{{ shownSource?.originalUrl ? '暂无提取正文，可下载原件查看。' : '暂无可查看的岗位正文。' }}</p>
          </section>
        </template>
        <template v-else-if="tab === 'evidence'">
          <section class="detail-section">
            <h3>字段与原文证据</h3>
            <div v-if="evidenceSource" class="form-grid job-evidence-selectors">
              <label class="form-field"><span>原文来源</span>
                <select :value="evidenceSource.id" @change="selectEvidenceSource(($event.target as HTMLSelectElement).value)">
                  <option v-for="source in sources" :key="source.id" :value="source.id">{{ sourceLabel(source) }}{{ source.selected ? ' · 当前来源' : '' }}</option>
                </select>
              </label>
              <label v-if="evidenceSource.attempts.length" class="form-field"><span>解析尝试</span>
                <select :value="evidenceAttempt?.id" @change="evidenceAttemptId = ($event.target as HTMLSelectElement).value">
                  <option v-for="attempt in evidenceSource.attempts" :key="attempt.id" :value="attempt.id">第 {{ attempt.attemptNo }} 次解析 · {{ jobParseStatuses[attempt.status] }}</option>
                </select>
              </label>
            </div>
            <JobFieldEvidence v-if="evidenceAttempt?.snapshot" :snapshot="evidenceAttempt.snapshot" />
            <p v-else class="secondary">{{ evidenceAttempt?.failureReason || '本次尝试暂无可用的解析快照。' }}</p>
          </section>
          <section v-if="conditionEvidence.length || conditionEvidenceLoading || conditionEvidenceError" class="detail-section job-condition-sources">
            <h3>岗位画像依据</h3>
            <p v-if="conditionEvidenceLoading" class="secondary" role="status">正在读取画像依据…</p>
            <p v-else-if="conditionEvidenceError" class="register-warning" role="alert">{{ conditionEvidenceError }}</p>
            <dl v-else class="job-proof-list">
              <div v-for="condition in conditionEvidence" :key="condition.id">
                <dt>{{ condition.label }}</dt>
                <dd>
                  <p v-if="condition.reviewReason">{{ condition.reviewReason }}</p>
                  <ul v-if="condition.evidence.length">
                    <li v-for="(proof, index) in condition.evidence" :key="index">
                      <q>{{ proof.quote }}</q><span v-if="proof.lineNo" class="secondary"> · 第 {{ proof.lineNo }} 行</span>
                    </li>
                  </ul>
                </dd>
              </div>
            </dl>
          </section>
        </template>
        <template v-else>
          <section class="detail-section">
            <h3>操作记录</h3>
            <p v-if="activityLoading" class="secondary" role="status">正在加载操作记录…</p>
            <p v-else-if="activityError" class="register-warning" role="alert">{{ activityError }}</p>
            <RecordHistory v-else :history="history" />
          </section>
          <p v-if="!sources.length" class="secondary">暂无来源和解析记录。</p>
          <section v-for="source in sources" :key="source.id" class="detail-section">
            <div class="detail-section-heading job-source-heading">
              <h3>{{ sourceLabel(source) }}</h3>
              <span v-if="source.selected" class="record-tag">当前来源</span>
              <button v-else-if="!recruiting && (source.id === sourceForProfile?.id || source.jdText || source.originalUrl)"
                type="button" class="text-button" :disabled="busy"
                @click="mutate(() => jobApi.selectSource(id, source.id, job!.editToken),
                  source.id === sourceForProfile?.id ? '已选用该来源。' : '已选用来源，解析完成后更新岗位。')">选为当前来源</button>
              <button v-if="!source.attempts.length && canRetry(source)" type="button" class="text-button" :disabled="busy"
                @click="mutate(() => jobApi.retry(id, source.id), '已提交重新解析。')">重新解析</button>
            </div>
            <ul class="drawer-list">
              <li v-for="(attempt, index) in source.attempts" :key="attempt.id">
                <div>
                  <strong>第 {{ attempt.attemptNo }} 次解析</strong><small v-if="attempt.failureReason">{{ attempt.failureReason }}</small>
                  <small v-if="attempt.qualityStatus">质量 · {{ jobQualityStatuses[attempt.qualityStatus] }}</small>
                </div>
                <RecordTime v-if="attempt.finishedAt || attempt.startedAt" :value="attempt.finishedAt || attempt.startedAt || ''" />
                <RecordStatus :status="jobParseStatuses[attempt.status]" />
                <button v-if="attempt.snapshot" type="button" class="text-button" @click="viewAttemptEvidence(source.id, attempt.id)">查看证据</button>
                <button v-if="index === 0 && canRetry(source)" type="button" class="text-button" :disabled="busy"
                  @click="mutate(() => jobApi.retry(id, source.id), '已提交重新解析。')">重新解析</button>
              </li>
            </ul>
          </section>
        </template>
      </template>
    </div>
  </RecordDrawer>
</template>

<style scoped>
:global(.job-detail.drawer-wide:not(.drawer-full)) {
  width: min(100%, clamp(52rem, 84vw, 86rem));
}
.job-detail-summary {
  padding: 14px clamp(14px, 2.2%, 24px);
  border: 1px solid var(--rule);
  border-block-start: 3px solid var(--candidate-teal);
  border-radius: 12px;
  background: var(--paper);
}
.job-summary-title { display: flex; align-items: center; flex-wrap: wrap; min-inline-size: 0; gap: 6px 10px; }
.job-summary-title h3 {
  min-inline-size: 0;
  margin: 0;
  color: var(--ink);
  font-size: var(--font-size-title);
  line-height: var(--line-height-title);
  overflow-wrap: anywhere;
}
.job-summary-identifier { color: var(--quiet); font-size: var(--font-size-meta); overflow-wrap: anywhere; }
.job-summary-fields {
  display: flex;
  flex-wrap: wrap;
  gap: 4px 18px;
  min-inline-size: 0;
  margin: 10px 0 0;
  padding-block-start: 9px;
  border-block-start: 1px solid var(--soft-rule);
}
.job-summary-fields > div { display: flex; align-items: baseline; gap: 6px; min-inline-size: 0; max-inline-size: 100%; }
.job-summary-fields dt { flex: none; color: var(--quiet); font-size: var(--font-size-meta); }
.job-summary-fields dd { min-inline-size: 0; margin: 0; overflow-wrap: anywhere; }
.job-summary-review { display: flex; flex-wrap: wrap; align-items: baseline; gap: 4px 8px; margin-block-start: 5px; color: var(--quiet); font-size: var(--font-size-meta); }
.job-summary-organization { color: var(--candidate-green); font-weight: var(--font-weight-semibold); }
.job-summary-headcount { color: var(--candidate-blue); font-weight: var(--font-weight-semibold); }
.job-detail-states { display: flex; align-items: center; flex-wrap: wrap; gap: 6px; }
.job-detail-content { container: job-detail-content / inline-size; }
.job-overview-information {
  display: grid;
  min-inline-size: 0;
  gap: 8px;
}
.job-profile-notice {
  display: flex;
  flex-wrap: wrap;
  align-items: center;
  gap: 4px 10px;
  min-inline-size: 0;
}
.job-detail .job-source-selector { max-inline-size: 32rem; margin-block-end: 10px; }
.job-source-metadata { margin-block-end: 10px; }
.job-evidence-selectors { margin-block: 6px 10px; }
.job-proof-list { margin: 0; }
.job-proof-list > div { display: grid; grid-template-columns: minmax(8rem, 1fr) minmax(0, 4fr); gap: 4px 12px; padding-block: 8px; border-block-start: 1px solid var(--soft-rule); overflow-wrap: anywhere; }
.job-proof-list dt { font-weight: var(--font-weight-semibold); }
.job-proof-list dd, .job-proof-list p { margin: 0; }
.job-proof-list ul { padding-inline-start: 1.2em; margin-block: 0; }
@media (width < 600px) { .job-proof-list > div { grid-template-columns: minmax(0, 1fr); } }
.job-source-heading { justify-content: flex-start; flex-wrap: wrap; }
.job-source-heading h3 { overflow-wrap: anywhere; }
@media (width < 600px) { .drawer-list li { flex-wrap: wrap; } }
</style>
