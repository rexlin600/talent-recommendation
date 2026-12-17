<script setup lang="ts">
import { originalFileHref } from '../../api/files'
import { parsingApi } from '../../api/parsing'
import { useOperationRecords } from '../../composables/useOperationRecords'
import { computed, nextTick, onBeforeUnmount, onMounted, ref, watch } from 'vue'
import {
  jobApi,
  jobError,
  jobParseStatuses,
  jobPublishBlocker,
  jobQualityStatuses,
  jobStatuses,
  type JobDetail,
  type JobPortrait,
  type JobProfileInput,
  type JobRecordFields,
  type JobSections,
  type JobSource,
  type JobStatus,
} from '../../api/jobs'
import { ApiError } from '../../api/client'
import type { components } from '../../api/schema'
import RecordDrawer from '../../components/management/RecordDrawer.vue'
import RecordHistory from '../../components/management/RecordHistory.vue'
import RecordStatus from '../../components/management/RecordStatus.vue'
import RecordTime from '../../components/management/RecordTime.vue'
import { occupationDimensions } from '../../domain/jobRequirementTiers'
import { dateLabel } from '../../domain/recruitment'
import JobFieldEvidence from './JobFieldEvidence.vue'
import JobProfilePanel from './JobProfilePanel.vue'
import JobParseReviewPanel from './JobParseReviewPanel.vue'
import JobPortraitPanel from './JobPortraitPanel.vue'
import JobRecordFacts from './JobRecordFacts.vue'
import {
  copyJobFacts,
  copyJobSections,
  fieldsForJobDetail,
  jobRecordFacts,
  jobSourceFields,
  recruitingGroup,
  sectionSpecs,
  textItems,
  type JobAddition,
  type JobField,
} from './jobProfileFields'

const props = defineProps<{ id: string; initialTab?: 'source' | 'portrait'; requirementId?: string }>()
const emit = defineEmits<{ close: []; changed: [] }>()
const tabs = [
  ['profile', '岗位详情'],
  ['portrait', '岗位画像'],
  ['source', '岗位原文'],
  ['evidence', '字段证据'],
  ['logs', '处理日志'],
] as const
const tab = ref<(typeof tabs)[number][0]>(props.initialTab ?? 'profile')
watch(
  () => props.initialTab,
  value => {
    if (value) changeTab(value)
  },
)
const publishedPortrait = ref<JobPortrait>()
const portraitPanel = ref<InstanceType<typeof JobPortraitPanel>>()
const editingPortrait = ref(false)
const portraitReload = ref(0)
let portraitChannel: BroadcastChannel | undefined
const conditionEvidence = computed(
  () =>
    publishedPortrait.value?.conditions?.filter(
      row => row.enabled !== false && (row.evidence.length || row.reviewReason),
    ) ?? [],
)
const occupationEvidence = computed(() =>
  occupationDimensions.flatMap(([key, dimension]) => {
    const grouped = new Map<string, { labels: string[]; quote: string; line?: number | null }>()
    for (const { label, evidence } of publishedPortrait.value?.occupationalTarget?.[key] ?? []) {
      const { sourceTable, sourceId, field, lineNo, quote } = evidence
      const identifier = JSON.stringify([sourceTable, sourceId, field, lineNo, quote])
      const existing = grouped.get(identifier)
      if (existing) existing.labels.push(label)
      else grouped.set(identifier, { labels: [label], quote, line: lineNo })
    }
    return Array.from(grouped, ([id, row]) => ({ ...row, dimension, id: key + id }))
  }),
)
const mappingReview = computed(() => {
  const leaves = new Map<string, boolean>()
  for (const condition of publishedPortrait.value?.conditions ?? []) {
    if (condition.enabled === false) continue
    for (const term of condition.rule?.terms ?? [condition]) {
      if (!term.termId || !term.catalog) continue
      leaves.set(term.termId, Boolean(term.conceptRef) || leaves.get(term.termId) === true)
    }
  }
  return leaves.size
    ? { matched: [...leaves.values()].filter(Boolean).length, total: leaves.size }
    : undefined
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
const action = ref<'edit' | 'add' | 'recruiting'>()
const data = ref<JobDetail>()
const sources = ref<JobSource[]>([])
const selectedSourceId = ref('')
const evidenceSourceId = ref('')
const evidenceAttemptId = ref('')
const showParseReview = ref(false)
watch(
  () => props.id,
  () => {
    showParseReview.value = false
  },
)
const loading = ref(true)
const busy = ref(false)
const error = ref('')
const notice = ref('')
const reload = ref(0)
const recruitingDraft = ref<JobRecordFields>()
const editor = ref<JobProfileInput>({ profile: {}, details: {} })
let actionToken: number
let editBaseline: JobProfileInput
const actionError = ref<HTMLElement>()
const panel = ref<HTMLDivElement>()
const {
  records: activity,
  error: activityError,
  loading: activityLoading,
} = useOperationRecords(
  'job',
  () => props.id,
  () => tab.value === 'logs',
  reload,
)
const sourceLoading = ref(false)
const sourceError = ref('')
const sourcesView = computed(() =>
  tab.value === 'source' ? 'sources' : ['evidence', 'logs'].includes(tab.value) ? 'history' : undefined,
)
const showPortraitEvidence = ref(false)
watch(tab, value => {
  if (value !== 'evidence') showPortraitEvidence.value = false
})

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
const addBlock = ref<string>()
const inlineAction = computed(
  () =>
    editingPortrait.value ||
    action.value === 'edit' ||
    action.value === 'recruiting' ||
    action.value === 'add',
)
const roundsAtEdit = new WeakMap<object, number>()
const originalRound = (draft: JobRecordFields) =>
  action.value === 'edit' ? roundsAtEdit.get(draft) : undefined
const positionName = computed(() => profile.value?.title || job.value?.title)
const sourceForProfile = computed(() =>
  profile.value?.parseSnapshotId
    ? sources.value.find(source =>
        source.attempts.some(attempt => attempt.snapshot?.id === profile.value?.parseSnapshotId),
      )
    : undefined,
)
const shownSource = computed(
  () =>
    sources.value.find(source => source.id === selectedSourceId.value) ??
    sources.value.find(source => source.selected) ??
    sources.value[0],
)
const sourceFacts = computed(() =>
  shownSource.value ? jobRecordFacts(jobSourceFields, shownSource.value) : [],
)
const originalText = computed(
  () =>
    shownSource.value?.jdText ||
    shownSource.value?.attempts.find(attempt => attempt.snapshot?.rawText?.trim())?.snapshot?.rawText,
)
const evidenceSource = computed(
  () =>
    sources.value.find(source => source.id === evidenceSourceId.value) ??
    sourceForProfile.value ??
    shownSource.value,
)
const evidenceAttempt = computed(() => {
  const attempts = evidenceSource.value?.attempts ?? []
  const snapshot = profile.value?.parseSnapshotId
  return (
    attempts.find(attempt => attempt.id === evidenceAttemptId.value) ??
    (snapshot ? attempts.find(attempt => attempt.snapshot?.id === snapshot) : undefined) ??
    attempts.find(attempt => attempt.snapshot) ??
    attempts[0]
  )
})
const selectedParseEvidence = ref<components['schemas']['ParseEvidence']>()
const parseReadError = ref('')
const parseReadLoading = ref(false)

watch(
  [
    tab,
    () => props.id,
    () => {
      const attempt = tab.value === 'evidence' ? evidenceAttempt.value : undefined
      return attempt?.snapshot ? attempt.id : undefined
    },
  ],
  async ([activeTab, jobId, taskId], _previous, onCleanup) => {
    const controller = new AbortController()
    onCleanup(() => controller.abort())
    selectedParseEvidence.value = undefined
    parseReadError.value = ''
    parseReadLoading.value = false
    if (!taskId || activeTab !== 'evidence') return
    parseReadLoading.value = true
    try {
      const value = await parsingApi.evidence('job', jobId, taskId, controller.signal)
      if (!controller.signal.aborted) selectedParseEvidence.value = value
    } catch (cause) {
      if (!controller.signal.aborted) parseReadError.value = jobError(cause)
    } finally {
      if (!controller.signal.aborted) parseReadLoading.value = false
    }
  },
  { immediate: true },
)
const running = computed(() => job.value?.status === 6 || job.value?.status === 7)
const failed = computed(() => job.value?.status === 8)
const recruiting = computed(() => job.value?.status === 2)
const canEdit = computed(() => Boolean(job.value?.hasArchive) && !running.value && !recruiting.value)
const canPublish = computed(() => job.value && !jobPublishBlocker(job.value))
const canReopen = computed(
  () => (job.value?.status === 3 || job.value?.status === 4) && job.value.allowedTransitions?.includes(2),
)
const primaryAction = computed(() => {
  if (canPublish.value) return { label: '发布', run: publishProfile }
  if (canReopen.value) return { label: '重新开启', run: reopenJob }
  if (failed.value && data.value?.selectedSourceId) return { label: '重新解析', run: retryCurrent }
  return undefined
})
const stateChoices = computed(() =>
  job.value ? [job.value.status, ...(job.value.allowedTransitions ?? [])] : [],
)
const recruitingFields = computed<JobField[]>(() =>
  recruitingGroup.fields.map(field => {
    if (field.key === 'status')
      return {
        ...field,
        required: true,
        options: stateChoices.value.map(value => [value, jobStatuses[value]]),
      }
    return field.key === 'openHeadcount' ? { ...field, max: 4294967295 } : field
  }),
)
const activityLabels: Record<string, string> = {
  create: '录入岗位',
  edit_profile: '更新岗位信息',
  calibrate_portrait: '编辑岗位画像条件',
  delete_portrait_condition: '删除岗位画像条件',
  restore_portrait_condition: '恢复岗位画像条件',
  confirm_profile: '档案确认',
  publish_job: '发布岗位',
  reopen_job: '重新开启招聘',
  update_recruiting: '更新招聘状态',
  initialize_recruiting: '初始化招聘缺口',
  select_source: '选用岗位来源',
  replace_source: '补录岗位来源',
  cancel_job_parse: '取消解析',
  review_job_parse: '复核解析结果',
}
const history = computed(() => {
  const operations = activity.value.map(item => ({
    at: item.createdAt,
    actor: item.createdBy,
    action: activityLabels[item.action] || item.action,
    reason: item.reason ?? '',
  }))
  const parsing = sources.value.flatMap(source =>
    source.attempts.flatMap(attempt => {
      const at = attempt.finishedAt || attempt.startedAt
      if (!at) return []
      return [
        {
          at,
          actor: '系统',
          action: `第 ${attempt.attemptNo} 次解析`,
          reason: sourceLabel(source),
          result: [
            jobParseStatuses[attempt.status],
            attempt.qualityStatus ? '质量 ' + jobQualityStatuses[attempt.qualityStatus] : '',
            attempt.failureReason,
          ]
            .filter(Boolean)
            .join(' · '),
        },
      ]
    }),
  )
  return [...operations, ...parsing].sort((left, right) => Date.parse(left.at) - Date.parse(right.at))
})

watch(
  [() => props.id, reload],
  ([id], _, onCleanup) => {
    const controller = new AbortController()
    let timer: ReturnType<typeof setTimeout> | undefined
    onCleanup(() => {
      controller.abort()
      clearTimeout(timer)
    })
    if (data.value?.job.id !== id) data.value = undefined
    loading.value = !data.value
    async function load(polling = false) {
      try {
        const detail = await jobApi.detail(id, controller.signal)
        if (controller.signal.aborted) return
        const previous = data.value
        data.value = detail
        error.value = ''
        if (polling && previous?.job.status !== detail.job.status) emit('changed')
      } catch (cause) {
        if (!controller.signal.aborted) error.value = jobError(cause, '无法读取岗位详情。')
      } finally {
        if (!controller.signal.aborted) {
          loading.value = false
          if (running.value && tab.value === 'profile') {
            timer = setTimeout(
              () => {
                if (tab.value === 'profile') void load(true)
              },
              error.value ? 5000 : 2500,
            )
          }
        }
      }
    }
    void load()
  },
  { immediate: true },
)

watch(
  [() => props.id, reload, sourcesView],
  ([id, , view], previous, onCleanup) => {
    if (previous?.[0] !== id) {
      sources.value = []
      selectedSourceId.value = ''
      evidenceSourceId.value = ''
      evidenceAttemptId.value = ''
    }
    sourceError.value = ''
    sourceLoading.value = Boolean(view && !sources.value.length)
    if (!view) return
    const controller = new AbortController()
    let timer: ReturnType<typeof setTimeout> | undefined
    onCleanup(() => {
      controller.abort()
      clearTimeout(timer)
    })
    async function loadSources() {
      try {
        const result = await (view === 'sources'
          ? parsingApi.jobSources(id, controller.signal)
          : parsingApi.history('job', id, controller.signal))
        if (controller.signal.aborted) return
        sources.value = result
        sourceError.value = ''
        if (result.some(source => source.attempts.some(item => item.status === 1 || item.status === 2))) {
          timer = setTimeout(() => void loadSources(), 2500)
        }
      } catch (cause) {
        if (!controller.signal.aborted) sourceError.value = jobError(cause, '无法读取来源和解析记录。')
      } finally {
        if (!controller.signal.aborted) sourceLoading.value = false
      }
    }
    void loadSources()
  },
  { immediate: true },
)

watch(
  [
    () => props.id,
    reload,
    portraitReload,
    showPortraitEvidence,
    () => job.value?.archiveConfirmed,
    () => job.value?.editToken,
    tab,
  ],
  ([id, , , opened, confirmed], _, onCleanup) => {
    publishedPortrait.value = undefined
    conditionEvidenceError.value = ''
    conditionEvidenceLoading.value = opened && Boolean(confirmed) && tab.value === 'evidence'
    if (!conditionEvidenceLoading.value) return
    const controller = new AbortController()
    let timer: ReturnType<typeof setTimeout> | undefined
    onCleanup(() => {
      controller.abort()
      clearTimeout(timer)
    })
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
  },
  { immediate: true },
)

function inlineBlock(key = editBlock.value) {
  return Array.from(panel.value?.querySelectorAll<HTMLElement>('[data-job-edit-block]') ?? []).find(
    element => element.dataset.jobEditBlock === key,
  )
}

watch(editBlock, async value => {
  if (!value) return
  await nextTick()
  const block = inlineBlock(value)
  block?.scrollIntoView({ block: 'nearest' })
  const field = block?.querySelector<HTMLElement>(':is(input, textarea, select):not(:disabled)')
  const cancel = block?.querySelector<HTMLElement>('.job-inline-actions .register-button:not([disabled])')
  const target = field ?? cancel
  target?.focus({ preventScroll: true })
})

function changeTab(value: typeof tab.value) {
  if (inlineAction.value && value !== tab.value) closeAction()
  const returningToProfile = value === 'profile' && tab.value !== value
  tab.value = value
  if (returningToProfile) reload.value++
  notice.value = ''
  const scroller = panel.value?.closest('.drawer-body')
  if (scroller) scroller.scrollTop = 0
}

function parseReviewResolved() {
  showParseReview.value = false
  reload.value++
  emit('changed')
}

function closeDrawer() {
  if (busy.value) return
  if (editingPortrait.value) portraitPanel.value?.dismissEditor()
  else if (action.value) closeAction()
  else emit('close')
}

function closeAction() {
  const previous = editBlock.value
  error.value = ''
  action.value = undefined
  editBlock.value = undefined
  addBlock.value = undefined
  recruitingDraft.value = undefined
  if (previous)
    void nextTick(() =>
      inlineBlock(previous)
        ?.querySelector<HTMLButtonElement>('.job-chapter-subheading button')
        ?.focus({ preventScroll: true }),
    )
}

function captureProfile() {
  if (!job.value) return
  actionToken = job.value.editToken
  editBaseline = {
    profile: copyJobFacts(profile.value ?? null),
    details: copyJobSections(data.value?.details ?? {}),
  }
  editor.value = {
    profile: copyJobFacts(profile.value ?? null),
    details: copyJobSections(data.value?.details ?? {}),
  }
  for (const draft of editor.value.details.interview ?? []) {
    if (Number(draft.roundNo) > 0) roundsAtEdit.set(draft, Number(draft.roundNo))
  }
  error.value = ''
}

function startEditing(key = 'compensation:薪资范围') {
  if (!job.value || !canEdit.value || action.value || busy.value) return
  if (tab.value !== 'profile') changeTab('profile')
  captureProfile()
  const singleton = sectionSpecs.find(spec => {
    const display = fieldsForJobDetail(spec)
    return spec.singleton && key === display.chapter + ':' + display.label
  })
  if (singleton) {
    const rows = editor.value.details[singleton.name] ?? []
    const exists = singleton.orderKey
      ? rows.some(row => Number(row[singleton.orderKey!]) === singleton.fixedNumber)
      : rows.length > 0
    if (!exists)
      editor.value.details[singleton.name] = [
        ...rows,
        singleton.orderKey ? { [singleton.orderKey]: singleton.fixedNumber } : {},
      ]
  }
  action.value = 'edit'
  editBlock.value = key
}

function startAdding(key: string) {
  if (!job.value || !canEdit.value || action.value || busy.value) return
  captureProfile()
  action.value = 'add'
  addBlock.value = key
}

function saveAddition(addition: JobAddition) {
  if (action.value !== 'add' || !canEdit.value || busy.value) return
  editor.value = {
    profile: copyJobFacts(editBaseline.profile),
    details: copyJobSections(editBaseline.details),
  }
  if ('section' in addition) {
    editor.value.details[addition.section] = [
      ...(editor.value.details[addition.section] ?? []),
      { ...addition.row },
    ]
  } else {
    editor.value.profile[addition.field] = [...textItems(editor.value.profile[addition.field]), addition.item]
  }
  saveProfile()
}

function startRecruiting() {
  if (!job.value || action.value || busy.value || running.value || failed.value) return
  if (tab.value !== 'profile') changeTab('profile')
  actionToken = job.value.editToken
  recruitingDraft.value = {
    status: job.value.status,
    openHeadcount: job.value.openHeadcount,
    recruitingStartedOn: job.value.recruitingStartedOn,
    recruitingEndsOn: job.value.recruitingEndsOn,
  }
  action.value = 'recruiting'
  editBlock.value = 'recruiting:招聘状态与缺口'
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
  const retainedRounds = new Map(
    (editor.value.details.interview ?? []).flatMap(row => {
      const original = roundsAtEdit.get(row)
      return original == null ? [] : [[original, row.roundNo] as const]
    }),
  )
  const editingRounds = editBlock.value === 'interviews:面试轮次'
  for (const name of new Set(sectionSpecs.map(section => section.name))) {
    const values = (editor.value.details[name] ?? []).map(row => {
      if (name !== 'contacts' || !editingRounds || row.interviewRoundNo == null) return row
      return { ...row, interviewRoundNo: retainedRounds.get(Number(row.interviewRoundNo)) ?? null }
    })
    const rows = values
      .filter(row => {
        if (name === 'workPlan' && row.stageType === 0) return Boolean(String(row.summaryText ?? '').trim())
        if (name === 'interview' && row.roundNo === 0) return Boolean(String(row.processSummary ?? '').trim())
        if (name === 'workTime' || name === 'onboarding') {
          return Object.values(row).some(value =>
            Array.isArray(value) ? value.length > 0 : value != null && value !== '',
          )
        }
        return true
      })
      .map(row => {
        if (name === 'workPlan' && row.stageType !== 3 && row.offJobTraining != null) {
          return { ...row, offJobTraining: null }
        }
        return row
      })
    if (JSON.stringify(rows) !== JSON.stringify(editBaseline.details[name] ?? [])) {
      details[name] =
        name === 'contacts'
          ? rows.map(row => {
              const { hasPhone, hasWechat, hasEmail, ...fields } = row
              for (const key of ['phone', 'wechat', 'email']) {
                if (typeof fields[key] === 'string') fields[key] = fields[key].trim()
              }
              return fields
            })
          : rows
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
  void mutate(
    () => jobApi.save(props.id, actionToken, { profile: profileFields, details }),
    '已保存岗位信息。',
  )
}

function publishProfile() {
  const current = job.value
  if (!current || !canPublish.value) return
  void mutate(async () => {
    const [result] = await jobApi.publishMany([{ jobId: props.id, editToken: current.editToken }])
    if (!result?.published) throw new ApiError(result?.message || '岗位发布失败，请重试。', 409)
  }, '岗位已发布，当前为招聘中。')
}

function reopenJob() {
  const current = job.value
  if (!current || !canReopen.value) return
  void mutate(
    () => jobApi.save(current.id, current.editToken, { recruiting: { status: 2 } }),
    '已重新开启招聘。',
  )
}

function retryCurrent() {
  const sourceId = data.value?.selectedSourceId
  if (!sourceId || !failed.value) return
  void mutate(() => parsingApi.retry<'job'>(props.id, { purpose: 'job', sourceId }), '已提交重新解析。')
}

function updateRecruiting() {
  const current = recruitingDraft.value
  if (!current) return
  if (
    typeof current.recruitingStartedOn === 'string' &&
    typeof current.recruitingEndsOn === 'string' &&
    current.recruitingStartedOn > current.recruitingEndsOn
  ) {
    error.value = '招聘截止日期不能早于开始日期。'
    return
  }
  void mutate(
    () =>
      jobApi.save(props.id, actionToken, {
        recruiting: {
          status: current.status as JobStatus,
          openHeadcount: current.openHeadcount as number | null,
          recruitingStartedOn: current.recruitingStartedOn as string | null,
          recruitingEndsOn: current.recruitingEndsOn as string | null,
        },
      }),
    '已更新招聘状态。',
  )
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
  if (recruiting.value || job.value?.status === 5 || (!source.jdText && !source.originalUrl)) return false
  const latest = source.attempts[0]
  if (!latest) return source.selected
  if (latest.status === 1 || latest.status === 2) return false
  if (latest.status === 4 || latest.status === 5 || latest.qualityStatus === 3) return true
  const snapshotId = profile.value?.parseSnapshotId
  return (
    source.selected && (!snapshotId || !source.attempts.some(attempt => attempt.snapshot?.id === snapshotId))
  )
}

function discardAndReload() {
  closeAction()
  reload.value++
}
</script>

<template>
  <RecordDrawer class="record-detail job-detail" open expandable title="岗位详情" @close="closeDrawer">
    <template v-if="data" #tabs>
      <button
        v-for="[key, label] in tabs"
        :key="key"
        type="button"
        :aria-pressed="tab === key"
        :disabled="busy || inlineAction"
        @click="changeTab(key)"
      >
        {{ label }}
      </button>
      <div v-if="primaryAction" class="job-publish-actions" role="group" aria-label="岗位操作">
        <button
          type="button"
          class="register-button primary"
          :disabled="busy || loading || inlineAction"
          @click="primaryAction.run()"
        >
          {{ primaryAction.label }}
        </button>
      </div>
    </template>
    <div ref="panel" class="drawer-stack job-detail-content">
      <p v-if="error && !inlineAction" ref="actionError" class="register-warning" tabindex="-1" role="alert">
        {{ error
        }}<button v-if="!action && !busy" type="button" class="text-button" @click="reload++">
          重新读取
        </button>
      </p>
      <p v-if="notice && !action" class="drawer-note" role="status">{{ notice }}</p>
      <p v-if="loading" class="secondary" role="status">正在读取岗位详情…</p>
      <template v-else-if="job">
        <header class="job-detail-summary">
          <div class="job-summary-title">
            <h3>{{ positionName || '未命名岗位' }}</h3>
            <RecordStatus :status="jobStatuses[job.status]" />
            <span v-if="recruiting && tab === 'profile'" class="job-readonly">暂停招聘后可编辑档案</span>
            <span v-if="sourceJobNo" class="job-summary-identifier">岗位编号 {{ sourceJobNo }}</span>
          </div>
          <dl
            v-if="companyName || workCity || job.openHeadcount != null || job.recruitingStartedOn"
            class="job-summary-fields"
          >
            <div v-if="companyName">
              <dt>用人单位</dt>
              <dd class="job-summary-organization">{{ companyName }}</dd>
            </div>
            <div v-if="workCity">
              <dt>工作区域</dt>
              <dd>{{ workCity }}</dd>
            </div>
            <div v-if="job.openHeadcount != null">
              <dt>当前缺口</dt>
              <dd class="job-summary-headcount">{{ job.openHeadcount }} 人</dd>
            </div>
            <div v-if="job.recruitingStartedOn">
              <dt>本轮开始</dt>
              <dd>{{ job.recruitingStartedOn }}</dd>
            </div>
          </dl>
        </header>
        <section v-if="tab === 'profile'" class="job-overview-information" aria-label="岗位档案">
          <p v-if="failed" class="register-warning" role="status">
            {{ job.publishBlocker }} 可在处理日志中查看详情。
          </p>
          <p v-else-if="!job.hasArchive || running" class="drawer-note job-profile-notice">
            {{ running ? '解析完成前，岗位档案暂为只读。' : '暂无结构化岗位信息。' }}
          </p>
          <form
            @submit.prevent="
              action === 'recruiting' ? updateRecruiting() : action === 'edit' && saveProfile()
            "
          >
            <fieldset class="form-fieldset" :disabled="busy">
              <JobProfilePanel
                :model-value="action === 'edit' ? editor : shownFields"
                :recruiting-details="job"
                :saved-profile="shownFields.profile"
                :recruiting-draft="recruitingDraft"
                :recruiting-fields="running || failed ? undefined : recruitingFields"
                :original-round="originalRound"
                :editable="canEdit"
                :edit-block="editBlock"
                :add-block="addBlock"
                :add-error="action === 'add' ? error : undefined"
                :busy="busy"
                :saving="busy"
                @edit="startEditing"
                @add="startAdding"
                @append="saveAddition"
                @cancel="closeAction"
                @recruiting="startRecruiting"
                @reload="discardAndReload()"
              >
                <template #feedback>
                  <p v-if="action === 'edit' && job.archiveConfirmed" class="drawer-note">
                    修改已确认的档案后，需重新发布才能用于推荐。
                  </p>
                  <p v-if="error" ref="actionError" class="register-warning" tabindex="-1" role="alert">
                    {{ error }}
                    <button class="text-button" type="button" @click="discardAndReload()">
                      放弃修改并重新读取
                    </button>
                  </p>
                </template>
              </JobProfilePanel>
            </fieldset>
          </form>
        </section>
        <JobPortraitPanel
          v-else-if="tab === 'portrait'"
          ref="portraitPanel"
          :job-id="id"
          @editing="editingPortrait = $event"
          :archive-confirmed="job.archiveConfirmed"
          :edit-token="job.editToken"
          :recruiting="recruiting"
          :requirement-id="requirementId"
        />
        <template v-else-if="tab === 'source'">
          <section class="detail-section">
            <div class="detail-section-heading record-original-heading">
              <h3>岗位原文</h3>
              <div class="job-detail-states">
                <a
                  v-if="
                    shownSource?.originalUrl &&
                    /^(pdf|png|jpe?g|gif|bmp|txt)$/i.test(shownSource.fileExtension?.replace(/^\./, '') ?? '')
                  "
                  :href="originalFileHref({ purpose: 'job', id: id, sourceId: shownSource.id }, true)"
                  class="register-button"
                  target="_blank"
                  rel="noopener noreferrer"
                  >预览原件</a
                >
                <a
                  v-if="shownSource?.originalUrl"
                  :href="originalFileHref({ purpose: 'job', id: id, sourceId: shownSource.id })"
                  class="register-button record-original-download"
                  >下载原件</a
                >
              </div>
            </div>
            <label v-if="shownSource" class="form-field job-source-selector"
              ><span>原文来源</span>
              <select
                :value="shownSource.id"
                @change="selectedSourceId = ($event.target as HTMLSelectElement).value"
              >
                <option v-for="source in sources" :key="source.id" :value="source.id">
                  {{ sourceLabel(source) }}{{ source.selected ? ' · 当前来源' : '' }}
                </option>
              </select>
            </label>
            <div v-if="sourceFacts.length" class="job-source-metadata">
              <JobRecordFacts :facts="sourceFacts" />
            </div>
            <p v-if="shownSource?.extractionComplete === false" class="register-warning" role="status">
              正文尚未提取完整。已保留可读取部分，你可以下载原件核对或重新解析。
            </p>
            <p
              v-else-if="
                shownSource?.extractionMethod === 'vision' ||
                shownSource?.extractionMethod === 'cloud-document'
              "
              class="drawer-note"
            >
              正文含模型转写内容，可下载原件核对。
            </p>
            <ul v-if="shownSource?.extractionWarnings?.length" class="secondary">
              <li v-for="warning in shownSource.extractionWarnings" :key="warning">{{ warning }}</li>
            </ul>
            <p v-if="sourceLoading" class="secondary" role="status">正在读取岗位来源…</p>
            <p v-else-if="sourceError" class="secondary" role="alert">{{ sourceError }}</p>
            <p v-else-if="parseReadError" class="secondary" role="alert">{{ parseReadError }}</p>
            <div
              v-if="originalText?.trim()"
              class="record-original-text"
              role="region"
              aria-label="岗位原文"
              tabindex="0"
            >
              {{ originalText }}
            </div>
            <p v-else class="secondary">
              {{ shownSource?.originalUrl ? '暂无提取正文，可下载原件查看。' : '暂无可查看的岗位正文。' }}
            </p>
          </section>
        </template>
        <template v-else-if="tab === 'evidence'">
          <section class="detail-section">
            <div class="detail-section-heading">
              <h3>字段与原文证据</h3>
              <div v-if="job.archiveConfirmed" class="job-summary-review" aria-label="岗位词条匹配">
                <button
                  v-if="!showPortraitEvidence"
                  type="button"
                  class="text-button"
                  @click="showPortraitEvidence = true"
                >
                  查看画像依据和词条匹配
                </button>
                <span v-else-if="mappingReview"
                  >已匹配 {{ mappingReview.matched }}/{{ mappingReview.total }}</span
                >
                <span v-else-if="conditionEvidenceLoading" role="status">正在读取词条匹配…</span>
                <button
                  v-else-if="conditionEvidenceError"
                  type="button"
                  class="text-button"
                  @click="portraitReload++"
                >
                  重新读取词条匹配
                </button>
                <RouterLink
                  :to="{
                    name: 'knowledge-mappings',
                    query: { jobId: id, view: 'term', subjectType: 'job', status: 'pending' },
                  }"
                  class="text-button"
                  >查看词条审核</RouterLink
                >
              </div>
            </div>
            <div v-if="evidenceSource" class="form-grid job-evidence-selectors">
              <label class="form-field"
                ><span>原文来源</span>
                <select
                  :value="evidenceSource.id"
                  @change="selectEvidenceSource(($event.target as HTMLSelectElement).value)"
                >
                  <option v-for="source in sources" :key="source.id" :value="source.id">
                    {{ sourceLabel(source) }}{{ source.selected ? ' · 当前来源' : '' }}
                  </option>
                </select>
              </label>
              <label v-if="evidenceSource.attempts.length" class="form-field"
                ><span>解析尝试</span>
                <select
                  :value="evidenceAttempt?.id"
                  @change="evidenceAttemptId = ($event.target as HTMLSelectElement).value"
                >
                  <option v-for="attempt in evidenceSource.attempts" :key="attempt.id" :value="attempt.id">
                    第 {{ attempt.attemptNo }} 次解析 · {{ jobParseStatuses[attempt.status] }}
                  </option>
                </select>
              </label>
            </div>
            <JobFieldEvidence
              v-if="evidenceAttempt?.snapshot"
              :snapshot="evidenceAttempt.snapshot"
              :evidence="selectedParseEvidence"
              :loading="parseReadLoading"
              :error="parseReadError"
            />
            <p v-else-if="sourceLoading" class="secondary" role="status">正在读取岗位来源…</p>
            <p v-else-if="sourceError" class="secondary" role="alert">{{ sourceError }}</p>
            <p v-else class="secondary">
              {{ evidenceAttempt?.failureReason || '本次尝试暂无可用的解析快照。' }}
            </p>
          </section>
          <section
            v-if="
              conditionEvidence.length ||
              occupationEvidence.length ||
              conditionEvidenceLoading ||
              conditionEvidenceError
            "
            class="detail-section job-condition-sources"
          >
            <h3>岗位画像依据</h3>
            <p v-if="conditionEvidenceLoading" class="secondary" role="status">正在读取画像依据…</p>
            <p v-else-if="conditionEvidenceError" class="register-warning" role="alert">
              {{ conditionEvidenceError }}
            </p>
            <dl v-else class="job-proof-list">
              <div v-for="item in occupationEvidence" :key="item.id" class="occupational-source">
                <dt>{{ item.dimension }}</dt>
                <dd>
                  <strong>{{ item.labels.join('、') }}</strong>
                  <p>
                    <q>{{ item.quote }}</q
                    ><span v-if="item.line" class="secondary"> · 第 {{ item.line }} 行</span>
                  </p>
                </dd>
              </div>
              <div v-for="condition in conditionEvidence" :key="condition.id">
                <dt>{{ condition.label }}</dt>
                <dd>
                  <p v-if="condition.reviewReason">{{ condition.reviewReason }}</p>
                  <ul v-if="condition.evidence.length">
                    <li v-for="(proof, index) in condition.evidence" :key="index">
                      <q>{{ proof.quote }}</q
                      ><span v-if="proof.lineNo" class="secondary"> · 第 {{ proof.lineNo }} 行</span>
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
          <p v-if="sourceLoading" class="secondary" role="status">正在读取来源和解析记录…</p>
          <p v-else-if="sourceError" class="secondary" role="alert">{{ sourceError }}</p>
          <p v-else-if="!sources.length" class="secondary">暂无来源和解析记录。</p>
          <section v-for="source in sources" :key="source.id" class="detail-section">
            <div class="detail-section-heading job-source-heading">
              <h3>{{ sourceLabel(source) }}</h3>
              <span v-if="source.selected" class="record-tag">当前来源</span>
              <button
                v-if="!source.attempts.length && canRetry(source)"
                type="button"
                class="text-button"
                :disabled="busy"
                @click="
                  mutate(
                    () => parsingApi.retry<'job'>(id, { purpose: 'job', sourceId: source.id }),
                    '已提交重新解析。',
                  )
                "
              >
                重新解析
              </button>
            </div>
            <ul class="drawer-list">
              <li v-for="(attempt, index) in source.attempts" :key="attempt.id">
                <div>
                  <strong>第 {{ attempt.attemptNo }} 次解析</strong
                  ><small v-if="attempt.failureReason">{{ attempt.failureReason }}</small>
                  <small v-if="attempt.qualityStatus"
                    >质量 · {{ jobQualityStatuses[attempt.qualityStatus] }}</small
                  >
                </div>
                <RecordTime
                  v-if="attempt.finishedAt || attempt.startedAt"
                  :value="attempt.finishedAt || attempt.startedAt || ''"
                />
                <RecordStatus :status="jobParseStatuses[attempt.status]" />
                <button
                  v-if="attempt.snapshot"
                  type="button"
                  class="text-button"
                  @click="viewAttemptEvidence(source.id, attempt.id)"
                >
                  查看证据
                </button>
                <button
                  v-if="attempt.status === 1 || attempt.status === 2"
                  type="button"
                  class="text-button"
                  :disabled="busy"
                  @click="
                    mutate(
                      () => parsingApi.cancelParse('job', id, { taskId: attempt.id }),
                      '已取消该次解析。',
                    )
                  "
                >
                  取消解析
                </button>
                <button
                  v-if="attempt.reviewPending"
                  type="button"
                  class="text-button"
                  @click="showParseReview = true"
                >
                  查看解析冲突
                </button>
                <button
                  v-if="index === 0 && canRetry(source)"
                  type="button"
                  class="text-button"
                  :disabled="busy"
                  @click="
                    mutate(
                      () => parsingApi.retry<'job'>(id, { purpose: 'job', sourceId: source.id }),
                      '已提交重新解析。',
                    )
                  "
                >
                  重新解析
                </button>
              </li>
            </ul>
            <JobParseReviewPanel
              v-if="source.selected && showParseReview"
              :job-id="id"
              @close="showParseReview = false"
              @resolved="parseReviewResolved"
            />
          </section>
        </template>
      </template>
    </div>
  </RecordDrawer>
</template>

<style scoped>
.job-publish-actions {
  margin-inline-start: auto;
  align-self: center;
}

.job-detail-summary {
  padding: 14px clamp(14px, 2.2%, 24px);
  border-radius: 10px;
  background: var(--paper);
}
.job-summary-title {
  display: flex;
  align-items: center;
  flex-wrap: wrap;
  min-inline-size: 0;
  gap: 6px 10px;
}
.job-summary-title h3 {
  min-inline-size: 0;
  margin: 0;
  font-size: var(--font-size-title);
  line-height: var(--line-height-title);
  overflow-wrap: anywhere;
}
.job-readonly {
  color: var(--quiet);
  font-size: var(--font-size-meta);
}
.job-summary-identifier {
  margin-inline-start: auto;
  color: var(--quiet);
  font-size: var(--font-size-meta);
  overflow-wrap: anywhere;
}
.job-summary-fields {
  display: flex;
  flex-wrap: wrap;
  gap: 4px 18px;
  min-inline-size: 0;
  margin: 8px 0 0;
}
.job-summary-fields > div {
  display: flex;
  align-items: baseline;
  gap: 6px;
  min-inline-size: 0;
  max-inline-size: 100%;
}
.job-summary-fields dt {
  flex: none;
  font-size: var(--font-size-meta);
}
.job-summary-fields dd {
  min-inline-size: 0;
  margin: 0;
  overflow-wrap: anywhere;
}
.job-summary-review {
  display: flex;
  flex-wrap: wrap;
  align-items: baseline;
  gap: 4px 8px;
  margin-block-start: 5px;
  color: var(--quiet);
  font-size: var(--font-size-meta);
}
.job-summary-organization {
  color: var(--candidate-teal);
  font-weight: var(--font-weight-semibold);
}
.job-summary-headcount {
  color: var(--candidate-blue);
  font-weight: var(--font-weight-semibold);
}
.job-detail-states {
  display: flex;
  align-items: center;
  flex-wrap: wrap;
  gap: 6px;
}
.job-detail-content {
  --detail-title-color: var(--ink);
  container: job-detail-content / inline-size;
}
.job-summary-fields dt {
  color: var(--quiet);
}
@container job-detail-content (max-width: 32rem) {
  .job-summary-identifier {
    margin-inline-start: 0;
  }
  .job-summary-fields > div:first-child {
    flex-basis: 100%;
  }
}
.job-summary-title h3,
.job-detail-content .detail-section h3,
.job-proof-list dt {
  color: var(--detail-title-color);
}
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
.job-detail .job-source-selector {
  max-inline-size: 32rem;
  margin-block-end: 10px;
}
.job-source-metadata {
  margin-block-end: 10px;
}
.job-evidence-selectors {
  margin-block: 6px 10px;
}
.job-proof-list {
  margin: 0;
}
.job-proof-list > div {
  display: grid;
  grid-template-columns: minmax(8rem, 1fr) minmax(0, 4fr);
  gap: 4px 12px;
  padding-block: 8px;
  border-block-start: 1px solid var(--soft-rule);
  overflow-wrap: anywhere;
}
.job-proof-list dt {
  font-weight: var(--font-weight-semibold);
}
.job-proof-list dd,
.job-proof-list p {
  margin: 0;
}
.job-proof-list ul {
  padding-inline-start: 1.2em;
  margin-block: 0;
}
@media (width < 600px) {
  .job-proof-list > div {
    grid-template-columns: minmax(0, 1fr);
  }
}
.job-source-heading {
  justify-content: flex-start;
  flex-wrap: wrap;
}
.job-source-heading h3 {
  overflow-wrap: anywhere;
}
@media (width < 600px) {
  .drawer-list li {
    flex-wrap: wrap;
  }
}
</style>
