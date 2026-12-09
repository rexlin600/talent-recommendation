<script setup lang="ts">
import { computed, nextTick, onUnmounted, ref, toRaw, watch } from 'vue'
import { useRoute } from 'vue-router'
import { mappingApi } from '../../api/mappings'
import {
  parseStatusLabels, ResumeApiError, resumeApi, resumeErrorMessage,
  type MatchCandidate, type ParseSource, type ResumeDetail, type ResumeProfile,
  type TalentOption,
} from '../../api/resumes'
import ResumeDossier from './ResumeDossier.vue'
import ResumeContactVisibility from './ResumeContactVisibility.vue'
import ResumeMatchValue from './ResumeMatchValue.vue'
import ResumeTalentReview from './ResumeTalentReview.vue'
import DrawerActions from '../../components/management/DrawerActions.vue'
import GenderSymbol from '../../components/management/GenderSymbol.vue'
import RecordDrawer from '../../components/management/RecordDrawer.vue'
import RecordHistory from '../../components/management/RecordHistory.vue'
import { maskResumeText } from '../../domain/recruitment'
import ResumeProfileEditor, { displayedResumeFields, evidenceFieldLabel, isResumeDictionaryField, resumeDictionaryRows, resumeProfileIssue, summarizeResumeDictionary } from './ResumeProfileEditor.vue'
import { focusResumeTarget, resumeChapterForSection, resumeProfileChapters } from './resumePresentation'

const props = defineProps<{ resumeId: string; initialAction?: 'edit' | 'review' | 'source' }>()
const emit = defineEmits<{ close: []; changed: [] }>()
const route = useRoute()

const tabs = [
  { key: 'overview', label: '简历详情' },
  { key: 'source', label: '简历原文' },
  { key: 'evidence', label: '字段证据' },
  { key: 'logs', label: '处理日志' },
] as const
const titles = {
  edit: '修订简历档案', review: '人工处理',
  retry: '重新解析', cancel: '取消解析', link: '更改人才归属',
  grant: '登记身份比对许可', revoke: '撤回身份比对许可',
  recheck: '重新查重', reject: '拒绝人才候选',
}
const submitLabels = {
  edit: '保存修订', review: '保存处理决定',
  retry: '提交重新解析', cancel: '确认取消解析', link: '保存归属',
  grant: '确认登记许可', revoke: '确认撤回许可',
  recheck: '开始重新查重', reject: '确认拒绝候选',
}

type Tab = typeof tabs[number]['key']
type Mode = keyof typeof titles
type Decision = '' | 'create' | 'link' | 'defer' | 'invalid'

const tab = ref<Tab>('overview')
const readsParseSource = computed(() => tab.value === 'source' || tab.value === 'evidence')
const mode = ref<Mode>()
const row = ref<ResumeDetail>()
const loading = ref(false)
const detailError = ref('')
const busy = ref(false)
const error = ref('')
const message = ref('')
const conflict = ref(false)
const refreshedConflict = ref(false)
const operationId = 'resume-operation'
const operatorForm = ref<HTMLFormElement>()
const detailContent = ref<HTMLElement>()
const operationAlert = ref<HTMLElement>()
const conflictAlert = ref<HTMLElement>()
const form = ref<ResumeProfile>({})
const formGroup = ref<keyof ResumeProfile>('basic')
const inlineSeed = ref<ResumeProfile>({})
const editingChapter = computed(() => mode.value === 'edit' ? resumeChapterForSection(formGroup.value)?.key : undefined)
const reason = ref('')
const reviewedTask = ref('')
watch(() => row.value?.backfillReviewTaskId, () => { reviewedTask.value = '' })
const decision = ref<Decision>('')
const operationRevision = ref(0)
const targetTalent = ref('')
const targetFromCandidate = ref(false)
const rejection = ref<MatchCandidate>()
const mainRequest = ref<AbortController>()
const panelRequest = ref<AbortController>()
const evidenceRequest = ref<AbortController>()
const talentRequest = ref<AbortController>()
const mappingFocus = ref<{ field: string; task: string }>()
const mappingNotice = ref('')
let mappingJumpRequest: AbortController | undefined

const attemptId = ref('')
const parsedEvidence = ref<ParseSource>()
const unmaskedSource = ref<ParseSource>()
const sourceContactRequest = ref<AbortController>()
const sourceContactError = ref('')
const evidenceLoading = ref(false)
const evidenceError = ref('')
const evidenceGroup = ref('')
const panelLoading = ref(false)
const panelError = ref('')
const candidates = ref<TalentOption[]>([])
const talentPage = ref(1)
const talentPages = ref(1)
const talentQuery = ref('')
const submittedTalentQuery = ref('')
const talentLoading = ref(false)
const talentError = ref('')

const profile = computed(() => row.value?.profile)
const dictionaryRows = computed(() => resumeDictionaryRows(profile.value || {}))
const unmatchedFields = computed(() => new Set(dictionaryRows.value
  .filter(item => !item.matched)
  .map(item => item.sourceField)))
const mappingReview = computed(() => summarizeResumeDictionary(dictionaryRows.value))
const title = computed(() => mode.value && mode.value !== 'edit' ? titles[mode.value] : '简历详情')
const hasActiveTask = computed(() => row.value?.status === 1 || row.value?.status === 2)
const canEdit = computed(() => row.value && row.value.status !== 6)
const hasConfirmed = computed(() => Boolean(row.value?.confirmedAt))
const canReview = computed(() => Boolean(canEdit.value && !hasActiveTask.value))
const canChangeOwner = computed(() => hasConfirmed.value && canReview.value)
const canConfirm = computed(() => Boolean(row.value?.status === 5 && !hasConfirmed.value && profile.value?.basic?.name?.trim()))
const canGrant = computed(() => Boolean(row.value && canEdit.value && row.value.status !== 2 && !row.value.identityMatchAllowed))
const canRevoke = computed(() => Boolean(canEdit.value && row.value?.identityMatchAllowed))
const canRecheck = computed(() => Boolean(canConfirm.value && row.value?.identityMatchAllowed
  && !row.value.talentId && row.value.talentReviewReason !== 'missing_contact'))
const primaryAction = computed(() => {
  if (hasActiveTask.value) return 'cancel'
  if (row.value?.status === 5 && !hasConfirmed.value) return 'review'
  return 'edit'
})
const canChooseCandidate = computed(() => canConfirm.value && !row.value?.talentId)
const selectedMatch = computed(() => targetFromCandidate.value
  ? row.value?.matchCandidates?.find(candidate => candidate.talentId === targetTalent.value) : undefined)
const chosenTalent = computed(() => candidates.value.find(candidate => candidate.id === targetTalent.value))
const operationUnavailable = computed(() => {
  if (mode.value === 'grant' && !canGrant.value) return '当前简历无法登记比对许可。'
  if (mode.value === 'revoke' && !canRevoke.value) return '当前简历没有可撤回的比对许可。'
  if (mode.value === 'recheck' && !canRecheck.value) return '当前简历无法重新查重，请核对最新资料。'
  if (mode.value === 'reject' && !row.value?.matchCandidates?.some(candidate => candidate.talentId === rejection.value?.talentId)) {
    return '这条候选已离开待审列表，请返回简历查看当前候选。'
  }
  if (mode.value === 'review') {
    if (!canReview.value) return '当前简历无法继续人工处理，请返回档案查看状态。'
    if ((decision.value === 'create' || decision.value === 'link') && !canConfirm.value) {
      return '当前档案无法按这项决定入库，请核对资料后重新选择。'
    }
    if (decision.value === 'link' && targetFromCandidate.value && !selectedMatch.value?.canConfirm) {
      return '所选候选当前无法确认，请选择其他候选或搜索活跃人才。'
    }
    if (decision.value === 'defer' && row.value?.status !== 5) return '当前简历已离开待复核列表。'
  }
  return ''
})
const canSubmit = computed(() => !busy.value && !conflict.value && !operationUnavailable.value
  && (mode.value !== 'review' || Boolean(decision.value)))
const history = computed(() => (row.value?.history || []).slice().reverse().map(item => ({
  at: item.createdAt, actor: item.createdBy, action: item.action, reason: item.reason || '',
})))
function maskCurrentArchiveText(value: string, known?: RegExp) {
  const text = known ? value.replace(known, '****') : value
  return maskResumeText(text
    .replace(/(?<!\d)(?:[+＋]?86[ \t\u00a0()（）–—-]*)?[（(]?1[3-9]\d(?:[ \t\u00a0()（）·.–—-]*\d){8}(?!\d)/g, '****')
    .replace(/((?:微信(?:号|账号|[ \t]*id)?|wechat(?:[ \t]*id)?|wxid|qq(?:号)?)[ \t]*[:：=]\s*)[\p{L}\d_.@+\-]{2,64}/giu, '$1****'))
}
const currentValues = computed(() => {
  const current = profile.value || {}
  const secrets = (current.contacts || []).map(contact => contact.value.trim()).filter(Boolean)
    .sort((left, right) => right.length - left.length)
    .map(value => value.replace(/[.*+?^${}()|[\]\\]/g, '\\$&'))
  const contactPattern = secrets.length ? new RegExp(secrets.join('|'), 'gi') : undefined
  return new Map(displayedResumeFields(current).map(field => [field.key, {
    masked: field.privateContact ? (field.value === '已隐藏' ? '****' : field.value)
      : maskCurrentArchiveText(field.value, contactPattern),
    original: field.privateContact ? String(field.comparisonValue) : field.value,
  }]))
})
const evidenceMatchesProfile = computed(() => Boolean(parsedEvidence.value?.attemptId
  && parsedEvidence.value.attemptId === row.value?.profileParseTaskId))
const canEditEvidence = computed(() => canEdit.value && evidenceMatchesProfile.value)
const evidencePath = (path: string) => path.split('.').length === 2 ? path.replace('.', '.0.') : path
const allEvidenceRows = computed(() => parsedEvidence.value?.evidence.flatMap((item, index) => {
  const backfill = parsedEvidence.value?.backfill
  const needsReview = Boolean(backfill?.conflicts.includes(item.field))
  const field = backfill ? backfill.paths[item.field] : item.field
  if (isResumeDictionaryField(item.field) && !needsReview) return []
  const path = evidencePath(field || item.field)
  const chapter = resumeChapterForSection(item.field.split('.')[0] || '')?.key
  const current = evidenceMatchesProfile.value && field ? currentValues.value.get(path) : undefined
  const original = unmaskedSource.value?.evidence[index]
  const quote = original?.field === item.field ? original.quote : item.quote
  return [{ ...item, quote, key: `${item.field}.${index}`, path, field, label: evidenceFieldLabel(field || item.field), chapter, current, needsReview }]
}) || [])
const evidenceGroups = computed(() => resumeProfileChapters
  .filter(group => allEvidenceRows.value.some(item => item.chapter === group.key))
  .map(group => ({ key: group.key, label: group.title })),
)
const evidenceRows = computed(() => evidenceGroup.value
  ? allEvidenceRows.value.filter(item => item.chapter === evidenceGroup.value)
  : allEvidenceRows.value,
)
const requestedEvidenceRows = computed(() => mappingFocus.value?.task
  ? allEvidenceRows.value.filter(item => parsedEvidence.value?.attemptId === mappingFocus.value?.task && item.path === mappingFocus.value?.field)
  : evidenceRows.value,
)
const retainedSource = computed(() => {
  const source = parsedEvidence.value
  if (source?.attemptId === attemptId.value && source.rawText?.trim()) return source
})
const retainedSourceText = computed(() => unmaskedSource.value?.rawText ?? retainedSource.value?.rawText)
const canRevealEvidenceContacts = computed(() => Boolean(parsedEvidence.value?.contactsMaskedInEvidence
  || requestedEvidenceRows.value.some(item => item.current && item.current.masked !== item.current.original)))
function differences(beforeProfile: ResumeProfile, afterProfile: ResumeProfile) {
  const original = new Map(displayedResumeFields(beforeProfile).map(field => [field.key, field]))
  const current = new Map(displayedResumeFields(afterProfile).map(field => [field.key, field]))
  return [...new Set([...original.keys(), ...current.keys()])].flatMap(key => {
    const before = original.get(key)
    const after = current.get(key)
    if (before?.comparisonValue === after?.comparisonValue) return []
    return [{ key, label: before?.label || after?.label, before: before?.value, after: after?.value,
      privateContact: before?.privateContact || after?.privateContact }]
  })
}
const conflictDifferences = computed(() => refreshedConflict.value && mode.value === 'edit'
  ? differences(profile.value || {}, form.value)
  : [],
)

function copyProfile(profile?: ResumeProfile | null): ResumeProfile {
  return profile ? structuredClone(toRaw(profile)) : {}
}

function leaveMappingFocus() {
  mappingJumpRequest?.abort()
  mappingJumpRequest = undefined
  mappingFocus.value = undefined
  mappingNotice.value = ''
}

function changeTab(next: Tab) {
  if (mode.value === 'edit' && (busy.value || next !== 'overview')) return
  if (next !== tab.value) {
    leaveMappingFocus()
    const scroller = detailContent.value?.closest('.drawer-body')
    if (scroller) scroller.scrollTop = 0
  }
  tab.value = next
}

function showMappingField(field: string, note = '') {
  mappingFocus.value = { field, task: '' }
  mappingNotice.value = note
  tab.value = 'overview'
}

function openMappingEvidence() {
  if (tab.value === 'evidence') void loadPanel()
  else tab.value = 'evidence'
}

watch(() => [row.value?.id, route.query.mappingField, route.query.mappingTask] as const,
  async ([resumeId, field, task], _, onCleanup) => {
    leaveMappingFocus()
    if (!resumeId || resumeId !== props.resumeId || props.initialAction || typeof field !== 'string') return
    const reviewField = dictionaryRows.value.find(item => item.sourceField === field && item.original.trim())
    if (!reviewField) {
      mappingNotice.value = '当前档案没有审核链接指定的原文字段。'
      return
    }
    if (!task) { showMappingField(field); return }
    if (typeof task !== 'string' || !/^[1-9]\d{0,18}$/.test(task)) {
      showMappingField(field, '指定的解析任务不可用，已定位到档案。')
      return
    }
    const request = new AbortController()
    mappingJumpRequest = request
    onCleanup(() => request.abort())
    const occurrences = await mappingApi.occurrences({ resumeId, path: reviewField.key, status: 'all', pageNo: 1, pageSize: 10 }, request.signal)
      .catch(() => null)
    if (request.signal.aborted) return
    if (!occurrences?.list.some(item => item.resumeId === resumeId && item.sourceField === field && item.parseTaskId === task)) {
      showMappingField(field, '无法核对指定解析任务，已定位到档案。')
      return
    }
    mappingFocus.value = { field: evidencePath(field), task }
    parsedEvidence.value = undefined
    attemptId.value = ''
    openMappingEvidence()
  },
)

watch(() => [mappingFocus.value, tab.value, evidenceLoading.value, parsedEvidence.value?.attemptId] as const,
  async ([target, activeTab, loadingEvidence]) => {
    if (!target || (target.task && (loadingEvidence || parsedEvidence.value?.attemptId !== target.task))) return
    await nextTick()
    if (mappingFocus.value !== target || tab.value !== activeTab) return
    if (target.task && (evidenceLoading.value || parsedEvidence.value?.attemptId !== target.task)) return
    const attribute = activeTab === 'evidence' ? 'data-resume-evidence-field' : 'data-resume-field'
    const field = [...(detailContent.value?.querySelectorAll<HTMLElement>(`[${attribute}]`) || [])]
      .find(node => node.getAttribute(attribute) === target.field)
    const intentIndex = activeTab === 'overview' ? /^intents\.(\d+)\./.exec(target.field)?.[1] : undefined
    const intent = intentIndex === undefined ? undefined : detailContent.value?.querySelector<HTMLElement>(
      `[data-intent-index="${Number(intentIndex) + 1}"]`,
    )
    const destination = field ?? intent
    if (!destination) return
    destination.scrollIntoView({ block: 'center', inline: 'nearest' })
    focusResumeTarget(destination)
  },
)

function reset() {
  leaveMappingFocus()
  mode.value = undefined
  tab.value = 'overview'
  row.value = undefined
  detailError.value = ''
  message.value = ''
  error.value = ''
  attemptId.value = ''
  parsedEvidence.value = undefined
  candidates.value = []
  targetTalent.value = ''
  targetFromCandidate.value = false
  rejection.value = undefined
  panelRequest.value?.abort()
  evidenceRequest.value?.abort()
  talentRequest.value?.abort()
}

async function loadDetail(quiet = false) {
  mainRequest.value?.abort()
  const request = new AbortController()
  mainRequest.value = request
  if (!quiet) { loading.value = true; detailError.value = '' }
  try {
    const next = await resumeApi.detail(props.resumeId, request.signal)
    if (!request.signal.aborted) row.value = next
    return request.signal.aborted ? undefined : next
  } catch (cause) {
    if (!request.signal.aborted && !quiet) detailError.value = resumeErrorMessage(cause, '无法加载简历详情，请重试。')
  } finally {
    if (!request.signal.aborted) loading.value = false
  }
}

watch(() => [props.resumeId, props.initialAction] as const, async ([id, action]) => {
  reset()
  const loaded = await loadDetail()
  if (!loaded || id !== props.resumeId) return
  if (action === 'edit' && canEdit.value) open('edit')
  if (action === 'review' && canReview.value) open('review')
  if (action === 'source') changeTab('source')
}, { immediate: true })

async function loadPanel(quiet = false) {
  panelRequest.value?.abort()
  const request = new AbortController()
  panelRequest.value = request
  if (!quiet) { panelLoading.value = true; panelError.value = '' }
  try {
    const response = await resumeApi.attempts(props.resumeId, request.signal)
    if (request.signal.aborted) return
    const requestedId = mappingFocus.value?.task
    const related = response.find(item => item.id === (requestedId || row.value?.backfillReviewTaskId || row.value?.profileParseTaskId))
    if (requestedId && !related) {
      attemptId.value = ''
      parsedEvidence.value = undefined
      mappingNotice.value = '找不到审核链接中指定的解析任务。'
      return
    }
    const latest = response.find(item => item.id === row.value?.latestTask?.id)
    const withSnapshot = response.find(item => item.hasSnapshot)
    const preferred = tab.value === 'source' && !requestedId ? withSnapshot || related : related || withSnapshot
    const nextAttempt = preferred?.id || latest?.id || response.find(item => item.status === 3)?.id
      || response.find(item => item.status === 4)?.id || response[0]?.id || ''
    if (nextAttempt !== attemptId.value) {
      attemptId.value = nextAttempt
    } else if (nextAttempt && (quiet || requestedId || parsedEvidence.value?.attemptId !== nextAttempt || evidenceError.value)) {
      void loadEvidence(quiet)
    }
  } catch (cause) {
    if (!request.signal.aborted && !quiet) panelError.value = resumeErrorMessage(cause, '无法加载证据对应的解析记录，请重试。')
  } finally {
    if (!request.signal.aborted) panelLoading.value = false
  }
}

async function loadEvidence(quiet = false) {
  evidenceRequest.value?.abort()
  const request = new AbortController()
  evidenceRequest.value = request
  evidenceError.value = ''
  if (!quiet) {
    parsedEvidence.value = undefined
    evidenceLoading.value = true
  }
  try {
    const task = attemptId.value
    if (!task) return
    const response = await resumeApi.source(props.resumeId, task, request.signal, true)
    if (response.attemptId !== task || typeof response.contactsMaskedInEvidence !== 'boolean'
      || typeof response.contactsMaskedInText !== 'boolean') {
      throw new Error('无法加载已遮盖联系方式的原文证据。')
    }
    if (!request.signal.aborted && task === attemptId.value) parsedEvidence.value = response
  } catch (cause) {
    if (!request.signal.aborted && !(cause instanceof ResumeApiError && cause.status === 404)) {
      evidenceError.value = resumeErrorMessage(cause, '无法加载原文证据，请重试。')
    }
  } finally {
    if (!request.signal.aborted) evidenceLoading.value = false
  }
}

function resetSourceContacts() {
  sourceContactRequest.value?.abort()
  sourceContactRequest.value = undefined
  unmaskedSource.value = undefined
  sourceContactError.value = ''
}

async function toggleSourceContacts() {
  sourceContactError.value = ''
  if (unmaskedSource.value) {
    unmaskedSource.value = undefined
    return
  }
  const task = attemptId.value
  if (!task || sourceContactRequest.value || parsedEvidence.value?.attemptId !== task) return
  const controller = new AbortController()
  sourceContactRequest.value = controller
  try {
    const result = await resumeApi.source(props.resumeId, task, controller.signal)
    if (controller.signal.aborted || task !== attemptId.value) return
    if (result.attemptId !== task) throw new Error('解析任务已更换，请重新核对。')
    unmaskedSource.value = result
  } catch (cause) {
    if (!controller.signal.aborted) sourceContactError.value = resumeErrorMessage(cause, '联系方式暂时无法显示，请重试。')
  } finally {
    if (!controller.signal.aborted) sourceContactRequest.value = undefined
  }
}

watch([() => props.resumeId, attemptId, () => row.value?.revision, tab, mode], resetSourceContacts, { flush: 'sync' })
watch(tab, () => {
  panelError.value = ''
  if (readsParseSource.value) {
    void loadPanel()
  } else {
    panelRequest.value?.abort()
    evidenceRequest.value?.abort()
    panelLoading.value = false
    evidenceLoading.value = false
  }
})
watch(attemptId, () => { evidenceGroup.value = ''; void loadEvidence() })
watch(() => row.value?.profileParseTaskId, () => {
  if (mappingFocus.value?.task || tab.value !== 'evidence') return
  attemptId.value = ''
  void loadPanel()
})
async function loadTalent(page = 1) {
  talentRequest.value?.abort()
  const request = new AbortController()
  talentRequest.value = request
  talentLoading.value = true
  talentError.value = ''
  try {
    const result = await resumeApi.talentOptions(submittedTalentQuery.value, page, request.signal)
    if (request.signal.aborted) return
    candidates.value = result.list
    talentPage.value = result.pageNo
    talentPages.value = Math.max(1, Math.ceil(result.total / result.pageSize))
  } catch (cause) {
    if (!request.signal.aborted) talentError.value = resumeErrorMessage(cause, '无法加载可关联人才，请重试。')
  } finally {
    if (!request.signal.aborted) talentLoading.value = false
  }
}

function searchTalent() {
  submittedTalentQuery.value = talentQuery.value.trim()
  return loadTalent()
}

function open(next: Mode, profileSection: keyof ResumeProfile = 'basic') {
  if (!row.value || busy.value) return
  mainRequest.value?.abort()
  loading.value = false
  operationRevision.value = row.value.revision
  reviewedTask.value = ''
  formGroup.value = profileSection
  inlineSeed.value = next === 'edit' ? copyProfile(profile.value) : {}
  form.value = next === 'edit' ? copyProfile(profile.value) : {}
  if (next === 'edit') tab.value = 'overview'
  reason.value = ''
  targetTalent.value = next === 'review' ? row.value.talentId || '' : ''
  targetFromCandidate.value = false
  rejection.value = undefined
  decision.value = ''
  conflict.value = false
  refreshedConflict.value = false
  message.value = ''
  error.value = ''
  talentQuery.value = ''
  submittedTalentQuery.value = ''
  candidates.value = []
  mode.value = next
  if (next === 'link') void loadTalent()
}

function chooseMatch(candidate: MatchCandidate) {
  if (!canChooseCandidate.value || !candidate.canConfirm || busy.value) return
  if (mode.value !== 'review') open('review')
  decision.value = 'link'
  targetTalent.value = candidate.talentId
  targetFromCandidate.value = true
  if (!conflict.value) void nextTick(() => operatorForm.value?.querySelector('textarea')?.focus())
}

function rejectMatch(candidate: MatchCandidate) {
  if (busy.value) return
  open('reject')
  rejection.value = candidate
}

watch(mode, async value => {
  if (!value) return
  await nextTick()
  const selector = value === 'review' && targetFromCandidate.value
    ? 'textarea' : 'input:not([disabled]), select:not([disabled]), textarea'
  operatorForm.value?.querySelector<HTMLElement>(selector)?.focus()
})

watch(conflict, async value => {
  if (!value) return
  await nextTick()
  conflictAlert.value?.focus()
})

watch(error, async value => {
  if (!value || !mode.value || conflict.value) return
  await nextTick()
  operationAlert.value?.focus()
})

watch(decision, value => {
  if (value === 'link' && mode.value === 'review' && !talentLoading.value) void loadTalent()
})

function editEvidence(path: string) {
  const section = path.split('.')[0] as keyof ResumeProfile
  open('edit', section)
}

function closeDrawer() {
  if (busy.value) return
  if (mode.value === 'edit') {
    error.value = '请先保存或取消本节修订，再关闭档案。'
    return
  }
  emit('close')
}

function closeOperation() {
  const chapter = editingChapter.value
  mode.value = undefined
  error.value = ''
  conflict.value = false
  refreshedConflict.value = false
  talentRequest.value?.abort()
  if (chapter) void nextTick(() => {
    detailContent.value?.querySelector<HTMLElement>(`[data-profile-section="${chapter}"] .chapter-edit-button`)?.focus({ preventScroll: true })
  })
}

async function reviewConflict() {
  const updated = await loadDetail()
  if (!updated) return
  refreshedConflict.value = true
}

function useUpdatedRevision() {
  if (!row.value) return
  if (mode.value === 'edit') {
    const latest = copyProfile(profile.value)
    for (const group of Object.keys(latest) as (keyof ResumeProfile)[]) {
      if (JSON.stringify(inlineSeed.value[group]) === JSON.stringify(form.value[group])) {
        Object.assign(form.value, { [group]: latest[group] })
      }
    }
    inlineSeed.value = latest
  }
  operationRevision.value = row.value.revision
  conflict.value = false
  refreshedConflict.value = false
  error.value = ''
}

async function submit() {
  const current = mode.value
  if (!current || !canSubmit.value || !row.value) return
  const description = current === 'retry' ? '重新解析' : reason.value.trim()
  if (!description) { error.value = '请填写处理说明。'; return }
  if (current === 'edit') {
    const issue = resumeProfileIssue(form.value)
    if (issue) { error.value = issue; return }
  }
  if ((current === 'link' || (current === 'review' && decision.value === 'link')) && !targetTalent.value) {
    error.value = '请选择要关联的人才。'
    return
  }
  const body = { reason: description, expectedRevision: operationRevision.value }
  const id = props.resumeId
  mainRequest.value?.abort()
  busy.value = true
  error.value = ''
  try {
    let result: ResumeDetail
    if (current === 'edit') result = await resumeApi.saveProfile(id, {
      ...body, profile: form.value, reviewedParseTaskId: reviewedTask.value || undefined,
    })
    else if (current === 'retry') result = await resumeApi.retryParse(id, body)
    else if (current === 'cancel') result = await resumeApi.cancelParse(id, body)
    else if (current === 'link') result = await resumeApi.linkTalent(id, { ...body, talentId: targetTalent.value })
    else if (current === 'grant' || current === 'revoke') {
      result = await resumeApi.setIdentityMatchPermission(id, { ...body, allowed: current === 'grant' })
    } else if (current === 'recheck') result = await resumeApi.recheckTalent(id, body)
    else if (current === 'reject' && rejection.value) result = await resumeApi.rejectMatchCandidate(id, rejection.value.talentId, body)
    else if (current === 'review' && decision.value === 'invalid') result = await resumeApi.invalidate(id, body)
    else if (current === 'review' && decision.value === 'defer') result = await resumeApi.retainReview(id, body)
    else if (current === 'review' && canConfirm.value) {
      result = await resumeApi.confirm(id, { ...body,
        talent: decision.value === 'link'
          ? { mode: 'existing', talentId: targetTalent.value, fromCandidate: targetFromCandidate.value }
          : { mode: 'new' } })
    } else {
      error.value = '请先填写简历姓名。'
      return
    }
    if (id !== props.resumeId) return
    row.value = result
    closeOperation()
    emit('changed')
    const outcome = { edit: '简历资料已保存。', review: '处理结果已保存。',
      retry: '解析任务已提交。', cancel: '解析任务已取消。', link: '人才归属已更新。',
      grant: '已登记身份比对许可。', revoke: '已撤回身份比对许可。',
      recheck: '重新查重已完成。', reject: '已拒绝此候选。' }
    message.value = outcome[current]
    const destination: Tab = current === 'retry' || current === 'cancel' ? 'source' : 'overview'
    if (destination === tab.value && destination === 'source') void loadPanel()
    tab.value = destination
  } catch (cause) {
    if (id !== props.resumeId) return
    error.value = resumeErrorMessage(cause, '操作失败，请重试。')
    if (cause instanceof ResumeApiError && cause.status === 409) conflict.value = true
  } finally {
    busy.value = false
  }
}

async function downloadOriginal() {
  if (!row.value?.fileAvailable || busy.value) return
  const id = props.resumeId
  busy.value = true
  error.value = ''
  message.value = ''
  try {
    const response = await fetch(resumeApi.originalHref(id), { cache: 'no-store' })
    if (!response.ok) {
      const body = await response.json().catch(() => null)
      throw new ResumeApiError(body?.msg || '原件暂时无法下载，请重试。', response.status)
    }
    const data = await response.blob()
    if (id !== props.resumeId) return
    const url = URL.createObjectURL(data)
    const link = document.createElement('a')
    link.href = url
    link.download = row.value?.fileName || `简历-${id}`
    link.click()
    setTimeout(() => URL.revokeObjectURL(url), 1000)
    message.value = '已开始下载原件。'
  } catch (cause) {
    error.value = resumeErrorMessage(cause, '原件暂时无法下载，请重试。')
  } finally {
    busy.value = false
  }
}

const poll = setInterval(async () => {
  if (document.hidden || mode.value || busy.value || !hasActiveTask.value) return
  const previous = row.value?.status
  const result = await loadDetail(true)
  if (result && result.status !== previous) emit('changed')
  if (readsParseSource.value && result) void loadPanel(true)
}, 3500)

onUnmounted(() => {
  clearInterval(poll)
  resetSourceContacts()
  mainRequest.value?.abort()
  panelRequest.value?.abort()
  evidenceRequest.value?.abort()
  talentRequest.value?.abort()
})
</script>

<template>
  <RecordDrawer class="record-detail resume-detail" open wide :title="title" @close="closeDrawer">
    <template v-if="row && (!mode || mode === 'edit')" #tabs>
      <button v-for="item in tabs" :key="item.key" type="button" :aria-pressed="tab === item.key" :disabled="mode === 'edit' && tab !== item.key" @click="changeTab(item.key)">{{ item.label }}</button>
      <DrawerActions v-if="canEdit && !mode" label="档案操作" :disabled="busy">
        <button type="button" class="register-button" :class="{ primary: primaryAction !== 'cancel' }"
          :disabled="busy" @click="open(primaryAction)">{{ primaryAction === 'edit' ? '修订档案' : titles[primaryAction] }}</button>
        <template #more>
            <button v-if="primaryAction !== 'edit'" type="button" :disabled="busy" @click="open('edit')">修订档案</button>
            <button v-if="canReview && primaryAction !== 'review'" type="button" :disabled="busy" @click="open('review')">人工处理</button>
            <button v-if="!hasActiveTask" type="button" :disabled="busy" @click="open('retry')">重新解析</button>
            <button v-if="canChangeOwner" type="button" :disabled="busy" @click="open('link')">更改归属</button>
            <div v-if="canGrant || canRevoke || canRecheck" class="resume-match-actions">
              <button v-if="canGrant" type="button" :disabled="busy" @click="open('grant')">登记身份比对许可</button>
              <button v-if="canRevoke" type="button" :disabled="busy" @click="open('revoke')">撤回身份比对许可</button>
              <button v-if="canRecheck" type="button" :disabled="busy" @click="open('recheck')">重新查重</button>
            </div>
        </template>
      </DrawerActions>
    </template>

    <p v-if="loading && !row" class="detail-section secondary" role="status">正在加载简历详情…</p>
    <div v-else-if="detailError && !row" class="detail-section">
      <p class="inline-error" role="alert">{{ detailError }}</p>
      <button class="text-button" type="button" @click="loadDetail()">重试加载</button>
    </div>
    <form v-else-if="row && mode && mode !== 'edit'" ref="operatorForm" :id="operationId" class="drawer-stack" @submit.prevent="submit">
      <p v-if="mode === 'retry'" class="drawer-note">重新解析会保留原件与历次解析记录。</p>
      <p v-if="mode === 'cancel'" class="drawer-note">当前解析会停止接收结果，已有档案继续保留。</p>
      <p v-if="mode === 'grant'" class="drawer-note">请确认这份简历已获准用于判断两份简历是否属于同一人。</p>
      <p v-if="mode === 'revoke'" class="drawer-note">撤回后立即停止身份比对，撤下待审候选。已确认的人才归属继续有效。</p>
      <p v-if="mode === 'recheck'" class="drawer-note">按当前已保存资料重新查重。证据充分时会自动入库，否则继续待复核。</p>
      <p v-if="mode === 'reject'" class="drawer-note">
        将拒绝候选 {{ rejection?.name || '人才' }} #{{ rejection?.talentId }}，当前简历继续待复核。
      </p>

      <ResumeTalentReview v-if="mode === 'review' && row.status !== 6" :row="row" :busy="busy"
        :can-grant="canGrant" :can-revoke="canRevoke" :can-recheck="canRecheck" :can-select="canChooseCandidate"
        :selected-id="targetFromCandidate ? targetTalent : undefined" in-review
        @grant="open('grant')" @revoke="open('revoke')" @recheck="open('recheck')" @select="chooseMatch" @reject="rejectMatch" />

      <section v-if="mode === 'review'" class="detail-section review-decision">
        <h3>复核决定</h3>
        <dl v-if="profile" class="detail-facts">
          <div><dt>候选人</dt><dd>{{ profile?.basic?.name || '待补录姓名' }}</dd></div>
          <div v-if="row.talentId"><dt>当前归属</dt><dd>人才 {{ row.talentId }}</dd></div>
        </dl>
        <p v-else class="secondary">暂无结构化资料，可先修订简历。</p>
        <label class="form-field"><span>处理决定</span>
          <select v-model="decision" required>
            <option value="" disabled>请选择处理决定</option>
            <option value="create" :disabled="!canConfirm || Boolean(row.talentId)">创建新人才并入库</option>
            <option value="link" :disabled="!canConfirm">关联现有人才并入库</option>
            <option value="defer" :disabled="row.status !== 5">保留待复核</option>
            <option value="invalid">标记无效</option>
          </select>
        </label>
        <p v-if="decision === 'invalid'" class="inline-error">标记后停止解析和后续导出，相关已生成的导出包也将停止下载。</p>
      </section>

      <section v-if="mode === 'link' || (mode === 'review' && decision === 'link')" class="detail-section drawer-stack">
        <h3>归属核对</h3>
        <p v-if="mode === 'review' && row.talentId" class="secondary">本次确认沿用当前人才归属。需要调整时可在档案页更改归属。</p>
        <div v-else class="talent-search">
          <label class="form-field"><span>搜索活跃人才</span><input v-model="talentQuery" maxlength="192" placeholder="姓名或人才编号" @keydown.enter.prevent="searchTalent" /></label>
          <button type="button" class="register-button" :disabled="talentLoading" @click="searchTalent">搜索</button>
        </div>
        <label class="form-field"><span>关联人才 *</span>
          <select v-model="targetTalent" aria-label="关联人才" required :disabled="mode === 'review' && Boolean(row.talentId)"
            @change="targetFromCandidate = false">
            <option value="">选择人才</option>
            <option v-if="targetTalent && !chosenTalent" :value="targetTalent">{{ selectedMatch?.name || '人才' }} #{{ targetTalent }}</option>
            <option v-for="person in candidates" :key="person.id" :value="person.id">{{ [person.name || '未命名人才', person.currentLocation, person.id].filter(Boolean).join(' / ') }}</option>
          </select>
        </label>
        <p v-if="talentLoading" class="secondary" role="status">正在查找人才…</p>
        <div v-else-if="talentError" class="inline-error" role="alert">{{ talentError }} <button type="button" class="text-button" @click="loadTalent(talentPage)">重试</button></div>
        <p v-else-if="!candidates.length && !targetTalent" class="secondary">暂无匹配的活跃人才。可按其他姓名或编号查找。</p>
        <div v-if="talentPages > 1" class="drawer-pagination">
          <button type="button" class="register-button" :disabled="talentPage <= 1 || talentLoading" @click="loadTalent(talentPage - 1)">上一页</button>
          <span>{{ talentPage }} / {{ talentPages }}</span>
          <button type="button" class="register-button" :disabled="talentPage >= talentPages || talentLoading" @click="loadTalent(talentPage + 1)">下一页</button>
        </div>
        <dl v-if="targetTalent" class="detail-facts">
          <div><dt>当前简历</dt><dd>{{ profile?.basic?.name || row.name || '待补录' }}</dd></div>
          <div><dt>{{ targetFromCandidate ? '选择的待审候选' : '选择的人才' }}</dt>
            <dd>{{ [selectedMatch?.name || chosenTalent?.name, chosenTalent?.currentLocation, targetTalent].filter(Boolean).join(' / ') }}</dd>
          </div>
        </dl>
      </section>

      <label v-if="mode !== 'retry'" class="form-field"><span>{{ mode === 'reject' ? '拒绝原因 *' : mode === 'review' && decision === 'invalid' ? '无效原因 *' : '处理说明 *' }}</span>
        <textarea v-model="reason" :aria-label="mode === 'reject' ? '拒绝原因' : mode === 'review' && decision === 'invalid' ? '无效原因' : '处理说明'"
          maxlength="1000" required rows="3" placeholder="填写本次操作的依据" />
      </label>
      <section v-if="conflict" ref="conflictAlert" class="detail-section" role="alert" tabindex="-1">
        <h3>简历已更新</h3>
        <p v-if="error" class="inline-error">{{ error }}</p>
        <p v-if="mode === 'retry'">{{ refreshedConflict ? '已读取最新资料，可确认重新解析。' : '读取最新档案后，再决定是否重新解析。' }}</p>
        <p v-else-if="!refreshedConflict">已保留你填写的内容。读取最新档案后，再决定是否继续。</p>
        <p v-else>已读取最新资料。核对后可继续提交当前输入。</p>
        <details v-if="conflictDifferences.length">
          <summary>查看当前输入与最新档案的差异</summary>
          <div class="detail-table-wrap">
            <table class="detail-table" aria-label="档案变更差异">
              <thead><tr><th scope="col">字段</th><th scope="col">最新档案</th><th scope="col">当前输入</th></tr></thead>
              <tbody><tr v-for="field in conflictDifferences" :key="field.key">
                <th scope="row">{{ field.label }}</th>
                <td v-if="field.privateContact" colspan="2">联系方式有差异</td>
                <template v-else-if="field.key === 'basic.0.genderCode'">
                  <td><GenderSymbol :value="field.before" empty-label="—" /></td>
                  <td><GenderSymbol :value="field.after" empty-label="—" /></td>
                </template>
                <template v-else><td class="preserve-lines">{{ field.before || '—' }}</td><td class="preserve-lines">{{ field.after || '—' }}</td></template>
              </tr></tbody>
            </table>
          </div>
        </details>
        <button v-if="!refreshedConflict" type="button" class="register-button" :disabled="loading" @click="reviewConflict">读取最新档案</button>
        <button v-else type="button" class="register-button" @click="useUpdatedRevision">保留当前输入并继续</button>
        <p v-if="detailError" class="inline-error">{{ detailError }}</p>
      </section>
      <p v-if="operationUnavailable" class="inline-error" role="status">{{ operationUnavailable }}</p>
    </form>

    <div v-else-if="row" ref="detailContent" class="drawer-stack">
      <p v-if="row.invalidReason || row.issue" class="drawer-note" :class="{ 'inline-error': row.status === 4 || row.status === 6 }">{{ row.invalidReason || row.issue }}</p>
      <p v-if="tab === 'overview' && row.backfillReviewTaskId" class="drawer-note">
        重新解析发现与已确认档案冲突的内容。
        <button type="button" class="text-button" @click="changeTab('evidence')">查看字段冲突</button>
      </p>
      <p v-if="mappingNotice" role="status" class="drawer-note">{{ mappingNotice }}</p>
      <ResumeProfileEditor v-if="tab === 'overview' && (profile || canEdit || mode === 'edit')"
        :model-value="profile ?? {}" readonly show-all-sections include-archive-fields :editing-chapter="editingChapter"
        :application-header-intent-indexes="row.applicationHeaderIntentIndexes"
        :region-paths="row.dictionaryLabels?.regionPath" :dictionary-labels="row.dictionaryLabels" :unmatched-fields="unmatchedFields">
        <template #identity>
          <ResumeDossier :row="row" :mapping-review="mappingReview" :unmatched-fields="unmatchedFields" />
        </template>
        <template #chapter-action="{ chapter }">
          <button v-if="canEdit && !mode" type="button" class="text-button chapter-edit-button"
            :aria-label="'编辑' + chapter.title" @click="open('edit', chapter.sections[0])">编辑</button>
        </template>
        <template #chapter-editor>
          <form ref="operatorForm" :id="operationId" class="inline-profile-form" @submit.prevent="submit">
            <fieldset :disabled="busy" class="inline-profile-fields">
              <ResumeProfileEditor v-model="form" :initial-group="formGroup" inline />
              <label v-if="row.status === 5 && row.backfillReviewTaskId" class="drawer-note">
                <input v-model="reviewedTask" type="checkbox" :true-value="row.backfillReviewTaskId" false-value="" />
                已核对本次解析的全部冲突，以本次保存的档案为准
              </label>
              <label class="form-field"><span>修订说明 *</span>
                <textarea v-model="reason" aria-label="处理说明" maxlength="1000" required rows="2" placeholder="填写本次修改依据" />
              </label>
              <section v-if="conflict" ref="conflictAlert" class="detail-section" role="alert" tabindex="-1">
                <h4>简历已更新</h4>
                <p>{{ error }}</p>
                <p>已保留本节输入，请先读取最新档案再核对差异。</p>
                <dl v-if="conflictDifferences.length" class="detail-facts">
                  <div v-for="field in conflictDifferences" :key="field.key">
                    <dt>{{ field.label }}</dt><dd>{{ field.privateContact ? '联系方式有差异' : (field.before || '未填写') + ' → ' + (field.after || '未填写') }}</dd>
                  </div>
                </dl>
                <button v-if="!refreshedConflict" type="button" class="register-button" :disabled="loading" @click="reviewConflict">读取最新档案</button>
                <button v-else type="button" class="register-button" @click="useUpdatedRevision">保留当前输入并继续</button>
              </section>
              <p v-if="error && !conflict" ref="operationAlert" class="inline-error" role="alert" tabindex="-1">{{ error }}</p>
              <div class="inline-profile-actions">
                <button type="button" class="register-button" @click="closeOperation">取消</button>
                <button type="submit" class="register-button primary" :disabled="!canSubmit">保存修订</button>
              </div>
            </fieldset>
          </form>
        </template>
      </ResumeProfileEditor>
      <template v-else-if="tab === 'overview' || tab === 'evidence'">
        <section class="detail-section resume-basic-section" aria-label="基本信息">
          <h3>基本信息</h3>
          <ResumeDossier :key="tab" :row="row" :mapping-review="mappingReview" :unmatched-fields="unmatchedFields" />
        </section>
        <section v-if="tab === 'overview'" class="detail-section">
          <h3>档案内容</h3>
          <p class="secondary">
            {{ hasActiveTask ? '解析完成后将在此显示档案。' : '暂无结构化档案，可核对原文后人工补录。' }}
            <button type="button" class="text-button" @click="changeTab('source')">查看简历原文</button>
          </p>
        </section>
      </template>

      <section v-if="tab === 'source'" class="detail-section">
        <div class="detail-section-heading record-original-heading">
          <div>
            <h3>简历原文</h3>
            <span v-if="row.fileName" class="secondary">{{ row.fileName }}</span>
          </div>
          <div class="resume-source-controls">
            <ResumeContactVisibility v-if="retainedSource?.contactsMaskedInText"
              :revealed="Boolean(unmaskedSource)" label="原文中的联系方式"
              :aria-disabled="sourceContactRequest ? 'true' : undefined" @toggle="toggleSourceContacts" />
            <button v-if="row.fileAvailable" type="button" class="register-button record-original-download" :disabled="busy" @click="downloadOriginal">下载原件</button>
          </div>
        </div>
        <p v-if="sourceContactError" class="inline-error" role="alert">{{ sourceContactError }}</p>
        <template v-if="retainedSource">
          <p v-if="retainedSource.textTruncated" class="secondary">提取原文已截断，可下载原件核对。</p>
          <div class="record-original-text" role="region" aria-label="已提取的原文" tabindex="0">{{ retainedSourceText }}</div>
        </template>
        <p v-else-if="panelLoading || evidenceLoading" class="secondary" role="status">正在加载原文…</p>
        <p v-else-if="panelError" class="inline-error" role="alert">{{ panelError }} <button type="button" class="text-button" @click="loadPanel()">重试</button></p>
        <p v-else-if="evidenceError" class="inline-error" role="alert">{{ evidenceError }} <button type="button" class="text-button" @click="loadEvidence()">重试</button></p>
        <p v-else class="secondary">{{ row.fileAvailable ? '暂无提取正文，可下载原件查看。' : '暂无可查看的简历正文。' }}</p>
      </section>

      <template v-else-if="tab === 'evidence'">
        <section class="detail-section">
          <div class="detail-section-heading">
            <h3>字段与原文证据</h3>
            <ResumeContactVisibility v-if="!panelLoading && !panelError && !evidenceLoading && canRevealEvidenceContacts"
              :revealed="Boolean(unmaskedSource)" label="证据中的联系方式"
              :aria-disabled="sourceContactRequest ? 'true' : undefined" @toggle="toggleSourceContacts" />
          </div>
          <p v-if="sourceContactError" class="inline-error" role="alert">{{ sourceContactError }}</p>
          <p v-if="panelLoading || evidenceLoading" class="secondary" role="status">正在加载证据…</p>
          <p v-else-if="panelError" class="inline-error" role="alert">{{ panelError }} <button type="button" class="text-button" @click="loadPanel()">重试</button></p>
          <p v-else-if="evidenceError" class="inline-error" role="alert">{{ evidenceError }} <button type="button" class="text-button" @click="loadEvidence()">重试</button></p>
          <template v-else>
            <p v-if="requestedEvidenceRows.length && !evidenceMatchesProfile" class="secondary">本次解析的证据可供核对。档案当前值随其对应的解析尝试显示。</p>
            <ul v-if="parsedEvidence?.warnings.length" class="detail-list evidence-warnings">
              <li v-for="warning in parsedEvidence.warnings" :key="warning">{{ warning }}</li>
            </ul>
            <section v-if="parsedEvidence?.backfill?.conflicts.length" class="drawer-note" aria-label="回补冲突">
              <h3>待核对字段</h3>
              <ul><li v-for="field in parsedEvidence.backfill.conflicts" :key="field">{{ evidenceFieldLabel(field) }}</li></ul>
              <button v-if="row.status === 5 && row.backfillReviewTaskId === attemptId" type="button" class="text-button" @click="open('edit')">修订档案并记录复核结果</button>
            </section>
            <div v-if="evidenceGroups.length > 1 && !mappingFocus?.task" class="evidence-groups" role="group" aria-label="字段证据分类">
              <button type="button" :aria-pressed="!evidenceGroup" @click="evidenceGroup = ''">全部</button>
              <button v-for="group in evidenceGroups" :key="group.key" type="button"
                :aria-pressed="evidenceGroup === group.key" @click="evidenceGroup = group.key">{{ group.label }}</button>
            </div>
            <div v-if="requestedEvidenceRows.length" class="detail-table-wrap">
              <table class="detail-table evidence-table" aria-label="字段原文映射">
                <thead><tr><th scope="col">字段</th><th scope="col">原文片段</th><th scope="col">位置</th><th v-if="evidenceMatchesProfile" scope="col">档案当前值</th><th v-if="canEditEvidence" scope="col">操作</th></tr></thead>
                <tbody>
                  <tr v-for="item in requestedEvidenceRows" :key="item.key" :data-resume-evidence-field="item.path">
                    <th scope="row">{{ item.label }}{{ item.needsReview ? '（冲突）' : '' }}</th>
                    <td class="preserve-lines">
                      <ResumeMatchValue :unmatched="evidenceMatchesProfile && !item.current && Boolean(item.quote) && unmatchedFields.has(item.path)">
                        {{ item.quote ?? '原引文无法唯一定位' }}
                      </ResumeMatchValue>
                    </td>
                    <td>{{ item.location || '—' }}</td>
                    <td v-if="evidenceMatchesProfile" class="preserve-lines">
                      <GenderSymbol v-if="item.path === 'basic.0.genderCode'" :value="item.current?.masked" empty-label="—" />
                      <ResumeMatchValue v-else :unmatched="Boolean(item.current) && unmatchedFields.has(item.path)">
                        {{ (unmaskedSource ? item.current?.original : item.current?.masked) || '—' }}
                      </ResumeMatchValue>
                    </td>
                    <td v-if="canEditEvidence"><button v-if="item.field" type="button" class="text-button" :aria-label="'修订 ' + item.label" @click="editEvidence(item.field)">修订</button></td>
                  </tr>
                </tbody>
              </table>
            </div>
            <p v-else class="secondary">{{ mappingFocus?.task ? '指定的解析任务中没有该字段的可核对证据。' : parsedEvidence ? '未识别到可核对的字段证据。' : '本次尝试暂无可用的解析快照。' }}</p>
          </template>
        </section>
      </template>

      <template v-if="tab === 'logs'">
        <p v-if="row.latestTask" class="secondary">最近一次解析任务 · {{ parseStatusLabels[row.latestTask.status] }}</p>
        <RecordHistory :history="history" />
      </template>
    </div>

    <p v-if="error && !conflict && mode !== 'edit'" ref="operationAlert" class="inline-error" role="alert" tabindex="-1">{{ error }}</p>
    <p v-if="message" class="action-notice" role="status">{{ message }}</p>

    <template v-if="mode && mode !== 'edit'" #footer>
      <button type="button" class="register-button" :disabled="busy" @click="closeOperation">取消</button>
      <button type="submit" :form="operationId" class="register-button primary" :disabled="!canSubmit">{{ submitLabels[mode] }}</button>
    </template>
  </RecordDrawer>
</template>

<style scoped>
.chapter-edit-button { margin-inline-start: auto; }
.inline-profile-fields { min-width: 0; margin: 0; padding: 0; border: 0; display: grid; gap: 8px; }
.inline-profile-actions { display: flex; justify-content: flex-end; flex-wrap: wrap; gap: 6px; }
.resume-match-actions { margin-block-start: 4px; padding-block-start: 4px; border-block-start: 1px solid var(--rule); }
.resume-basic-section { padding: 7px 10px; }
.resume-basic-section h3 { margin-bottom: 5px; color: var(--accent); }
.original-download { flex: none; }
.talent-search { display: grid; grid-template-columns: minmax(0, 1fr) auto; align-items: end; gap: 8px; }
.review-decision .form-field { margin-block-start: 10px; }
.evidence-warnings, .evidence-groups { margin-block-end: 8px; }
.resume-source-controls { display: flex; flex-wrap: wrap; align-items: center; gap: 6px; }
.panel-message { margin: 0; padding: 8px 10px; }
.drawer-pagination { display: flex; align-items: center; flex-wrap: wrap; gap: 6px; font-size: var(--font-size-meta); }
summary { cursor: pointer; color: var(--accent); margin-block-start: 8px; }
@container (max-width: 580px) {
  .resume-basic-section { padding: 10px; }
}
</style>
