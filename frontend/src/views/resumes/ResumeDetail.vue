<script setup lang="ts">
import { originalFileHref } from '../../api/files'
import { parsingApi } from '../../api/parsing'
import { useOperationRecords } from '../../composables/useOperationRecords'
import { Close, Link } from '@element-plus/icons-vue'
import { computed, nextTick, onUnmounted, provide, ref, toRaw, useId, watch } from 'vue'
import { useRoute } from 'vue-router'
import { mappingApi } from '../../api/mappings'
import {
  parseStatusLabels,
  resumeApi,
  type ParseSource,
  type ResumeDetail,
  type ResumeProfile,
} from '../../api/resumes'
import { ApiError, apiErrorMessage } from '../../api/client'
import { talentOwnershipApi, type TalentOption } from '../../api/talentOwnership'
import ResumeDossier from './ResumeDossier.vue'
import ResumeIdentityConflict from './ResumeIdentityConflict.vue'
import ResumeContactVisibility from './ResumeContactVisibility.vue'
import ResumeMatchValue from './ResumeMatchValue.vue'
import ResumeTalentReview from './ResumeTalentReview.vue'
import ResumeTalentPicker from './ResumeTalentPicker.vue'
import ProfileAction from '../../components/management/ProfileAction.vue'
import DrawerActions from '../../components/management/DrawerActions.vue'
import GenderSymbol from '../../components/management/GenderSymbol.vue'
import RecordDrawer from '../../components/management/RecordDrawer.vue'
import RecordHistory from '../../components/management/RecordHistory.vue'
import { maskResumeText } from '../../domain/recruitment'
import ResumeProfileEditor from './ResumeProfileEditor.vue'
import ResumeSkillEvidence from './ResumeSkillEvidence.vue'
import { originalDisclosures, skillTags } from './resumeSkillEvidence'
import ResumeEntryDialog from './ResumeEntryDialog.vue'
import { resumeInlineEdit } from './resumeInlineEdit'
import {
  appendResumeEntry,
  canAppendResumeEntry,
  displayedResumeFields,
  ensureResumeSingleton,
  evidenceFieldLabel,
  isResumeDictionaryField,
  removeResumeEntry,
  resumeDictionaryRows,
  resumeGroup,
  resumeProfileIssue,
  summarizeResumeDictionary,
  type ResumeCollection,
  type ResumeEntry,
} from './resumeProfileFields'
import {
  focusResumeTarget,
  resumeChapterForSection,
  resumeConstructionPathLabel,
  resumeProfileChapters,
  type ResumeChapterKey,
} from './resumePresentation'
import { isResumeTagSection } from './resumeTagFields'

const props = defineProps<{
  resumeId: string
  initialAction?: 'edit' | 'source'
  recommendationProof?: string
  proofOwner?: string
}>()
const emit = defineEmits<{ close: []; changed: [id: string, status: ResumeDetail['status']] }>()
const route = useRoute()

const tabs = [
  { key: 'overview', label: '简历详情' },
  { key: 'source', label: '简历原文' },
  { key: 'evidence', label: '字段证据' },
  { key: 'logs', label: '处理日志' },
] as const
const titles = {
  edit: '修订简历档案',
  cancel: '取消解析',
  link: '更改归属',
}
const submitLabels = {
  edit: '保存修订',
  cancel: '确认取消解析',
  link: '保存归属',
}

type Tab = (typeof tabs)[number]['key']
type Mode = keyof typeof titles
type Action = Mode | 'retry' | 'recheck'
const operationReasons = {
  edit: '人工修订',
  retry: '重新解析',
  recheck: '重新匹配人才',
  cancel: '取消解析',
  link: '更改人才归属',
}
const tab = ref<Tab>('overview')
const readsParseSource = computed(() => tab.value === 'source' || tab.value === 'evidence')
const mode = ref<Mode>()
const operationMode = computed(() => (mode.value === 'edit' ? undefined : mode.value))
const confirmInDialog = computed(() => operationMode.value === 'link')
const showsDetail = computed(() => !operationMode.value || confirmInDialog.value)
const row = ref<ResumeDetail>()
const loading = ref(false)
const detailError = ref('')
const busy = ref(false)
const error = ref('')
const message = ref('')
const conflict = ref(false)
const refreshedConflict = ref(false)
const operationId = 'resume-operation'
const inlineFormId = useId()
const operationHeadingId = useId()
const operationPanel = ref<HTMLElement>()
let operationOpener: HTMLElement | undefined
const operatorForm = ref<HTMLFormElement>()
const changeOwnerButton = ref<HTMLButtonElement>()
const detailContent = ref<HTMLElement>()
const operationAlert = ref<HTMLElement>()
const conflictAlert = ref<HTMLElement>()
const form = ref<ResumeProfile>({})
const formGroup = ref<keyof ResumeProfile>('basic')
const inlineSeed = ref<ResumeProfile>({})
const draftIntentHeaders = ref<number[]>([])
const addTarget = ref<(typeof resumeProfileChapters)[number]>()
const addingTag = ref(false)
let addOpener: HTMLElement | undefined
const editingChapter = computed(() =>
  mode.value === 'edit' && !addTarget.value ? resumeChapterForSection(formGroup.value)?.key : undefined,
)
const inlineSections = computed(() =>
  editingChapter.value ? (resumeChapterForSection(formGroup.value)?.sections ?? []) : [],
)
const confirmWork = ref(false)
const linkMode = ref<'existing' | 'new'>('existing')
const targetTalent = ref<TalentOption>()
const operationRevision = ref(0)
const mainRequest = ref<AbortController>()
const panelRequest = ref<AbortController>()
const evidenceRequest = ref<AbortController>()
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

const profile = computed(() => row.value?.profile)
const evidenceTags = computed(() => (row.value && mode.value !== 'edit' ? skillTags(row.value) : []))
const evidenceCount = computed(() => evidenceTags.value.length)
const languageProofs = computed(() =>
  mode.value === 'edit'
    ? []
    : originalDisclosures(row.value ?? undefined).filter(item => item.kind === 'language'),
)
const operationName = computed(() => profile.value?.basic?.name?.trim() || row.value?.name?.trim() || '')
const operationInitial = computed(() => Array.from(operationName.value)[0] || '简')
const visibleProfile = computed(() => (editingChapter.value ? form.value : (profile.value ?? {})))
provide(resumeInlineEdit, { draft: form, sections: inlineSections, busy, formId: inlineFormId })
const dictionaryRows = computed(() => resumeDictionaryRows(profile.value || {}))
const unmatchedFields = computed(
  () => new Set(dictionaryRows.value.filter(item => !item.matched).map(item => item.sourceField)),
)
const mappingReview = computed(() => summarizeResumeDictionary(dictionaryRows.value))
const title = computed(() => (operationMode.value === 'cancel' ? titles.cancel : '简历详情'))
const hasActiveTask = computed(() => row.value?.status === 1 || row.value?.status === 2)
const canEdit = computed(
  () => row.value?.status === 3 || (row.value?.status === 4 && !row.value.invalidReason),
)
const canChangeOwner = computed(() => row.value?.status === 3)
const awaitingOwnership = computed(() => canChangeOwner.value && !row.value?.talentId)
const canRecheck = computed(() =>
  Boolean(
    awaitingOwnership.value &&
    profile.value?.basic?.name?.trim() &&
    row.value?.identityMatchAllowed &&
    !row.value.talentId &&
    row.value.talentReviewReason !== 'missing_contact',
  ),
)
const operationUnavailable = computed(() => {
  if (mode.value === 'link') {
    if (!canChangeOwner.value) return '当前简历无法更改人才归属。'
    if (linkMode.value === 'new')
      return profile.value?.basic?.name?.trim() ? '' : '请先在基本信息中补充姓名，再新建人才。'
    if (targetTalent.value && targetTalent.value.id === row.value?.talentId)
      return '所选人才已是当前归属，请选择其他人才。'
  }
  return ''
})
const canSubmit = computed(
  () =>
    !busy.value &&
    !conflict.value &&
    !operationUnavailable.value &&
    (mode.value !== 'link' || linkMode.value === 'new' || Boolean(targetTalent.value)),
)
const {
  records: operations,
  error: operationRecordsError,
  loading: operationRecordsLoading,
} = useOperationRecords(
  'resume',
  () => props.resumeId,
  () => tab.value === 'logs',
  () => row.value?.revision,
)
const history = computed(() =>
  operations.value
    .slice()
    .reverse()
    .map(item => ({
      at: item.createdAt,
      actor: item.createdBy,
      action: item.action,
      reason: item.reason || '',
    })),
)
function maskCurrentArchiveText(value: string, known?: RegExp) {
  const text = known ? value.replace(known, '****') : value
  return maskResumeText(
    text
      .replace(
        /(?<!\d)(?:[+＋]?86[ \t\u00a0()（）–—-]*)?[（(]?1[3-9]\d(?:[ \t\u00a0()（）·.–—-]*\d){8}(?!\d)/g,
        '****',
      )
      .replace(
        /((?:微信(?:号|账号|[ \t]*id)?|wechat(?:[ \t]*id)?|wxid|qq(?:号)?)[ \t]*[:：=]\s*)[\p{L}\d_.@+\-]{2,64}/giu,
        '$1****',
      ),
  )
}
const currentValues = computed(() => {
  const current = profile.value || {}
  const secrets = (current.contacts || [])
    .map(contact => contact.value.trim())
    .filter(Boolean)
    .sort((left, right) => right.length - left.length)
    .map(value => value.replace(/[.*+?^${}()|[\]\\]/g, '\\$&'))
  const contactPattern = secrets.length ? new RegExp(secrets.join('|'), 'gi') : undefined
  return new Map(
    displayedResumeFields(current).map(field => [
      field.key,
      {
        masked: field.privateContact
          ? field.value === '已隐藏'
            ? '****'
            : field.value
          : maskCurrentArchiveText(field.value, contactPattern),
        original: field.privateContact ? String(field.comparisonValue) : field.value,
      },
    ]),
  )
})
const evidenceMatchesProfile = computed(() =>
  Boolean(
    parsedEvidence.value?.attemptId && parsedEvidence.value.attemptId === row.value?.profileParseTaskId,
  ),
)
const canEditEvidence = computed(() => canEdit.value && evidenceMatchesProfile.value)
const evidencePath = (path: string) => (path.split('.').length === 2 ? path.replace('.', '.0.') : path)
const allEvidenceRows = computed(
  () =>
    parsedEvidence.value?.evidence.flatMap((item, index) => {
      const backfill = parsedEvidence.value?.backfill
      const needsReview = Boolean(backfill?.conflicts.includes(item.field))
      const field = backfill ? backfill.paths[item.field] : item.field
      if (isResumeDictionaryField(item.field) && !needsReview) return []
      const path = evidencePath(field || item.field)
      const chapter = resumeChapterForSection(item.field.split('.')[0] || '')?.key
      const current = evidenceMatchesProfile.value && field ? currentValues.value.get(path) : undefined
      const original = unmaskedSource.value?.evidence[index]
      const quote = original?.field === item.field ? original.quote : item.quote
      return [
        {
          ...item,
          quote,
          key: `${item.field}.${index}`,
          path,
          field,
          label: evidenceFieldLabel(field || item.field),
          chapter,
          current,
          needsReview,
        },
      ]
    }) || [],
)
const evidenceGroups = computed(() =>
  resumeProfileChapters
    .filter(group => allEvidenceRows.value.some(item => item.chapter === group.key))
    .map(group => ({ key: group.key, label: group.title })),
)
const evidenceRows = computed(() =>
  evidenceGroup.value
    ? allEvidenceRows.value.filter(item => item.chapter === evidenceGroup.value)
    : allEvidenceRows.value,
)
const requestedEvidenceRows = computed(() =>
  mappingFocus.value?.task
    ? allEvidenceRows.value.filter(
        item =>
          parsedEvidence.value?.attemptId === mappingFocus.value?.task &&
          item.path === mappingFocus.value?.field,
      )
    : evidenceRows.value,
)
const conflictSourceTask = computed(() =>
  tab.value === 'source' ? row.value?.identityConflict?.parseTaskId : undefined,
)
const retainedSource = computed(() => {
  const source = parsedEvidence.value
  if (conflictSourceTask.value && source?.attemptId !== conflictSourceTask.value) return
  if (source?.attemptId === attemptId.value && source.rawText?.trim()) return source
})
const retainedSourceText = computed(() => unmaskedSource.value?.rawText ?? retainedSource.value?.rawText)
const conflictLines = computed(() => {
  // Match the parser's splitlines(), including blank lines and CRLF.
  const lines = retainedSourceText.value?.split(/\r\n|[\n\r\v\f\x1c-\x1e\x85\u2028\u2029]/u) ?? []
  if (lines.at(-1) === '') lines.pop()
  return lines
})
const evidenceWarnings = computed(
  () => parsedEvidence.value?.warnings.filter(warning => warning !== row.value?.issue) ?? [],
)
const canRevealEvidenceContacts = computed(() =>
  Boolean(
    parsedEvidence.value?.contactsMaskedInEvidence ||
    requestedEvidenceRows.value.some(item => item.current && item.current.masked !== item.current.original),
  ),
)
function differences(beforeProfile: ResumeProfile, afterProfile: ResumeProfile) {
  const original = new Map(displayedResumeFields(beforeProfile).map(field => [field.key, field]))
  const current = new Map(displayedResumeFields(afterProfile).map(field => [field.key, field]))
  return [...new Set([...original.keys(), ...current.keys()])].flatMap(key => {
    const before = original.get(key)
    const after = current.get(key)
    if (before?.comparisonValue === after?.comparisonValue) return []
    return [
      {
        key,
        label: before?.label || after?.label,
        before: before?.value,
        after: after?.value,
        privateContact: before?.privateContact || after?.privateContact,
      },
    ]
  })
}
const conflictDifferences = computed(() =>
  refreshedConflict.value && mode.value === 'edit' ? differences(profile.value || {}, form.value) : [],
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

function locateSkillSource(path: string) {
  const shown = new Set(
    Array.from(
      detailContent.value?.querySelectorAll<HTMLElement>('[data-resume-field]') ?? [],
      node => node.dataset.resumeField,
    ),
  )
  if (shown.has(path)) return showMappingField(path)
  // The reader displays repeated long descriptions only once within the same record.
  const prefix = path.slice(0, path.lastIndexOf('.') + 1)
  const record = displayedResumeFields(visibleProfile.value).filter(item => item.key.startsWith(prefix))
  const normalize = (value: string) => value.trim().replace(/\s+/g, ' ')
  const original = record.find(item => item.key === path)
  const equivalent =
    original &&
    record.find(item => shown.has(item.key) && normalize(item.value) === normalize(original.value))
  if (equivalent) showMappingField(equivalent.key)
}

function openMappingEvidence() {
  if (tab.value === 'evidence') void loadPanel()
  else tab.value = 'evidence'
}

watch(
  () => [row.value?.id, route.query.mappingField, route.query.mappingTask] as const,
  async ([resumeId, field, task], _, onCleanup) => {
    leaveMappingFocus()
    if (!resumeId || resumeId !== props.resumeId || props.initialAction || typeof field !== 'string') return
    const reviewField = dictionaryRows.value.find(item => item.sourceField === field && item.original.trim())
    if (!reviewField) {
      mappingNotice.value = '当前档案没有审核链接指定的原文字段。'
      return
    }
    if (!task) {
      showMappingField(field)
      return
    }
    if (typeof task !== 'string' || !/^[1-9]\d{0,18}$/.test(task)) {
      showMappingField(field, '指定的解析任务不可用，已定位到档案。')
      return
    }
    const request = new AbortController()
    mappingJumpRequest = request
    onCleanup(() => request.abort())
    const occurrences = await mappingApi
      .occurrences(
        { resumeId, path: reviewField.key, status: 'all', pageNo: 1, pageSize: 10 },
        request.signal,
      )
      .catch(() => null)
    if (request.signal.aborted) return
    if (
      !occurrences?.list.some(
        item => item.resumeId === resumeId && item.sourceField === field && item.parseTaskId === task,
      )
    ) {
      showMappingField(field, '无法核对指定解析任务，已定位到档案。')
      return
    }
    mappingFocus.value = { field: evidencePath(field), task }
    parsedEvidence.value = undefined
    attemptId.value = ''
    openMappingEvidence()
  },
)

// Resolve only inside the current authorized edition. Row order and visible
// fields can change after a résumé correction, so a saved index is unsafe.
const proofSections: Record<string, string> = {
  resume_work_experience: 'work',
  resume_project_experience: 'projects',
  resume_education: 'education',
  resume_certificate: 'certificates',
  resume_award: 'awards',
  resume_intent: 'intents',
  resume_skill: 'skills',
  resume_language: 'languages',
  resume_self_evaluation: 'evaluation',
}
watch(
  () =>
    [
      row.value,
      props.recommendationProof ?? route.query.proof,
      props.proofOwner ?? route.query.fromTalent,
    ] as const,
  async ([detail, proof, owner], _, cleanup) => {
    if (
      !detail ||
      detail.id !== props.resumeId ||
      typeof proof !== 'string' ||
      props.initialAction ||
      route.query.mappingField
    )
      return
    leaveMappingFocus()
    const [revision, resume, table, record, column] = proof.split('/')
    const section = table && Object.hasOwn(proofSections, table) ? proofSections[table] : undefined
    if (!section || !record || !column || resume !== detail.id) return
    if (String(detail.revision) !== revision || (owner && detail.talentId && detail.talentId !== owner)) {
      mappingNotice.value = '简历版本或人才归属已变化，请重新选岗核对证据。'
      return
    }
    const index = section === 'evaluation' ? 0 : (detail.profileRecordIds?.[section]?.indexOf(record) ?? -1)
    if (index < 0) {
      mappingNotice.value = '当前档案中找不到对应的来源记录。'
      return
    }
    let abandoned = false
    cleanup(() => {
      abandoned = true
    })
    await nextTick()
    if (abandoned || tab.value !== 'overview') return
    const prefix = [section, index, ''].join('.')
    const field = column.replace(/_([a-z])/g, (_, letter: string) => letter.toUpperCase())
    const fields = Array.from(
      detailContent.value?.querySelectorAll<HTMLElement>('[data-resume-field]') ?? [],
      el => el.dataset.resumeField || '',
    ).filter(path => path.startsWith(prefix))
    const exact = fields.find(path => path === prefix + field)
    if (exact || fields[0] || section === 'intents') {
      showMappingField(
        exact || fields[0] || prefix + field,
        exact ? '已定位到本次推荐的来源字段。' : '已定位到同一条来源记录，请核对本次判断依据。',
      )
    } else {
      mappingNotice.value = '已打开对应版本，当前视图未展示该来源字段。'
    }
  },
  { flush: 'post' },
)

watch(
  () => [mappingFocus.value, tab.value, evidenceLoading.value, parsedEvidence.value?.attemptId] as const,
  async ([target, activeTab, loadingEvidence]) => {
    if (!target || (target.task && (loadingEvidence || parsedEvidence.value?.attemptId !== target.task)))
      return
    await nextTick()
    if (mappingFocus.value !== target || tab.value !== activeTab) return
    if (target.task && (evidenceLoading.value || parsedEvidence.value?.attemptId !== target.task)) return
    const attribute = activeTab === 'evidence' ? 'data-resume-evidence-field' : 'data-resume-field'
    const field = [...(detailContent.value?.querySelectorAll<HTMLElement>(`[${attribute}]`) || [])].find(
      node => node.getAttribute(attribute) === target.field,
    )
    const intentIndex = activeTab === 'overview' ? /^intents\.(\d+)\./.exec(target.field)?.[1] : undefined
    const intent =
      intentIndex === undefined
        ? undefined
        : detailContent.value?.querySelector<HTMLElement>(`[data-intent-index="${Number(intentIndex) + 1}"]`)
    const destination = field ?? intent
    if (!destination) return
    const details = destination.closest('details')
    if (details) details.open = true
    destination.scrollIntoView({ block: 'center', inline: 'nearest' })
    focusResumeTarget(destination)
  },
)

function reset() {
  leaveMappingFocus()
  mode.value = undefined
  addTarget.value = undefined
  addingTag.value = false
  tab.value = 'overview'
  row.value = undefined
  detailError.value = ''
  message.value = ''
  error.value = ''
  attemptId.value = ''
  parsedEvidence.value = undefined
  panelRequest.value?.abort()
  evidenceRequest.value?.abort()
}

async function loadDetail(quiet = false) {
  mainRequest.value?.abort()
  const request = new AbortController()
  mainRequest.value = request
  if (!quiet) {
    loading.value = true
    detailError.value = ''
  }
  try {
    const next = await resumeApi.detail(props.resumeId, request.signal)
    if (!request.signal.aborted) row.value = next
    return request.signal.aborted ? undefined : next
  } catch (cause) {
    if (!request.signal.aborted && !quiet)
      detailError.value = apiErrorMessage(cause, '无法加载简历详情，请重试。')
  } finally {
    if (!request.signal.aborted) loading.value = false
  }
}

watch(
  () => [props.resumeId, props.initialAction] as const,
  async ([id, action]) => {
    reset()
    const loaded = await loadDetail()
    if (!loaded || id !== props.resumeId) return
    if (action === 'edit' && canEdit.value) open('edit')
    if (action === 'source') changeTab('source')
  },
  { immediate: true },
)

async function loadPanel(quiet = false) {
  panelRequest.value?.abort()
  const request = new AbortController()
  panelRequest.value = request
  if (!quiet) {
    panelLoading.value = true
    panelError.value = ''
  }
  try {
    const response = await parsingApi.history('resume', props.resumeId, request.signal)
    if (request.signal.aborted) return
    const requestedId = mappingFocus.value?.task || conflictSourceTask.value
    const readable = response.filter(item => item.hasSnapshot === true)
    const related = readable.find(item => item.id === (requestedId || row.value?.profileParseTaskId))
    if (requestedId && !related) {
      attemptId.value = ''
      parsedEvidence.value = undefined
      evidenceError.value = ''
      if (conflictSourceTask.value) {
        panelError.value = '找不到身份冲突对应的解析快照，请核对原件。'
      } else {
        mappingNotice.value = response.some(item => item.id === requestedId)
          ? '指定的解析任务尚无可用快照，无法核对该字段。'
          : '找不到审核链接中指定的解析任务。'
      }
      return
    }
    const latest = readable.find(item => item.id === row.value?.latestTask?.id)
    const preferred =
      tab.value === 'source' && !requestedId ? readable[0] || related : related || latest || readable[0]
    const nextAttempt = preferred?.id || ''
    if (!nextAttempt) {
      evidenceRequest.value?.abort()
      parsedEvidence.value = undefined
      evidenceError.value = ''
      evidenceLoading.value = false
    }
    if (nextAttempt !== attemptId.value) {
      attemptId.value = nextAttempt
    } else if (
      nextAttempt &&
      (quiet || requestedId || parsedEvidence.value?.attemptId !== nextAttempt || evidenceError.value)
    ) {
      void loadEvidence(quiet)
    }
  } catch (cause) {
    if (!request.signal.aborted && !quiet)
      panelError.value = apiErrorMessage(cause, '无法加载证据对应的解析记录，请重试。')
  } finally {
    if (!request.signal.aborted) panelLoading.value = false
  }
}

async function loadEvidence(quiet = false) {
  const task = attemptId.value
  evidenceRequest.value?.abort()
  if (!task || !readsParseSource.value) {
    evidenceLoading.value = false
    return
  }
  const request = new AbortController()
  evidenceRequest.value = request
  evidenceError.value = ''
  if (!quiet) {
    parsedEvidence.value = undefined
    evidenceLoading.value = true
  }
  try {
    const response = await parsingApi.source('resume', props.resumeId, task, request.signal, true)
    if (
      response.attemptId !== task ||
      typeof response.contactsMaskedInEvidence !== 'boolean' ||
      typeof response.contactsMaskedInText !== 'boolean'
    ) {
      throw new Error('无法加载已遮盖联系方式的原文证据。')
    }
    if (!request.signal.aborted && task === attemptId.value) parsedEvidence.value = response
  } catch (cause) {
    if (!request.signal.aborted && !(cause instanceof ApiError && cause.status === 404)) {
      evidenceError.value = apiErrorMessage(cause, '无法加载原文证据，请重试。')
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
    const result = await parsingApi.source('resume', props.resumeId, task, controller.signal)
    if (controller.signal.aborted || task !== attemptId.value) return
    if (result.attemptId !== task) throw new Error('解析任务已更换，请重新核对。')
    unmaskedSource.value = result
  } catch (cause) {
    if (!controller.signal.aborted)
      sourceContactError.value = apiErrorMessage(cause, '联系方式暂时无法显示，请重试。')
  } finally {
    if (!controller.signal.aborted) sourceContactRequest.value = undefined
  }
}

watch([() => props.resumeId, attemptId, () => row.value?.revision, tab, mode], resetSourceContacts, {
  flush: 'sync',
})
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
watch(attemptId, () => {
  evidenceGroup.value = ''
  void loadEvidence()
})
watch(
  () => row.value?.profileParseTaskId,
  () => {
    if (mappingFocus.value?.task || tab.value !== 'evidence') return
    attemptId.value = ''
    void loadPanel()
  },
)
function open(next: Mode, profileSection: keyof ResumeProfile = 'basic') {
  if (!row.value || busy.value) return
  operationOpener = document.activeElement instanceof HTMLElement ? document.activeElement : undefined
  mainRequest.value?.abort()
  loading.value = false
  operationRevision.value = row.value.revision
  confirmWork.value = false
  formGroup.value = profileSection
  inlineSeed.value = next === 'edit' ? copyProfile(profile.value) : {}
  form.value = next === 'edit' ? copyProfile(profile.value) : {}
  draftIntentHeaders.value = [...(row.value.applicationHeaderIntentIndexes ?? [])]
  if (next === 'edit') {
    tab.value = 'overview'
    const chapter = resumeChapterForSection(profileSection)?.key
    if (chapter === 'basic' || chapter === 'evaluation') {
      ensureResumeSingleton(form.value, chapter)
    }
  }
  linkMode.value = 'existing'
  targetTalent.value = undefined
  conflict.value = false
  refreshedConflict.value = false
  message.value = ''
  error.value = ''
  mode.value = next
}

function addSections(chapter: (typeof resumeProfileChapters)[number]): ResumeCollection[] {
  return chapter.sections.filter(section => section !== 'basic' && section !== 'evaluation')
}

function addLabel(chapter: ResumeChapterKey) {
  return chapter === 'basic'
    ? '新增联系方式'
    : '新增' + resumeProfileChapters.find(item => item.key === chapter)!.title
}

function beginAdd(chapter: (typeof resumeProfileChapters)[number], event: MouseEvent) {
  if (
    mode.value ||
    busy.value ||
    !canEdit.value ||
    !addSections(chapter).some(section => canAppendResumeEntry(profile.value ?? {}, section))
  )
    return
  if (chapter.sections.some(isResumeTagSection)) {
    addingTag.value = true
    open('edit', chapter.sections[0])
    return
  }
  addOpener = event.currentTarget instanceof HTMLElement ? event.currentTarget : undefined
  addTarget.value = chapter
  open('edit', chapter.sections[0])
}

function addRecord(section: ResumeCollection, entry: ResumeEntry) {
  if (!addTarget.value || busy.value) return
  const next = copyProfile(form.value)
  if (!appendResumeEntry(next, section, entry)) {
    error.value = '本区块已达到记录上限。'
    return
  }
  void submit('edit', next)
}

function removeDraftRecord(section: ResumeCollection, index: number) {
  removeResumeEntry(form.value, section, index)
  if (section === 'intents')
    draftIntentHeaders.value = draftIntentHeaders.value
      .filter(position => position !== index)
      .map(position => (position > index ? position - 1 : position))
}

watch(
  mode,
  value => {
    if (!value) return
    if (value === 'edit') {
      if (!addTarget.value && !addingTag.value)
        detailContent.value
          ?.querySelector<HTMLElement>('.chapter-cancel-button')
          ?.focus({ preventScroll: true })
      return
    }
    const panel = operationPanel.value
    if (panel instanceof HTMLDialogElement && panel.isConnected && !panel.open) panel.showModal()
    operatorForm.value
      ?.querySelector<HTMLElement>('input:not([disabled]), select:not([disabled]), textarea')
      ?.focus()
  },
  { flush: 'post' },
)

watch(conflict, async value => {
  if (!value) return
  await nextTick()
  conflictAlert.value?.focus()
})

watch(error, async value => {
  if (!value || conflict.value) return
  await nextTick()
  operationAlert.value?.focus()
})

async function editEvidence(path: string) {
  const section = path.split('.')[0] as keyof ResumeProfile
  open('edit', section)
  await nextTick()
  const key = path.split('.')
  const targetPath = key.length === 2 ? key[0] + '.0.' + key[1] : path
  const target = [...(detailContent.value?.querySelectorAll<HTMLElement>('[data-inline-field]') ?? [])].find(
    item => item.dataset.inlineField === targetPath,
  )
  const heading = detailContent.value?.querySelector<HTMLElement>(
    '[data-profile-section="' + editingChapter.value + '"]',
  )
  ;(target ?? heading)?.scrollIntoView({ block: 'nearest' })
  ;(target?.querySelector<HTMLElement>('input') ?? target)?.focus({ preventScroll: true })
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
  const focusedAction = addingTag.value ? '.chapter-add-button' : '.chapter-edit-button'
  const panel = operationPanel.value
  const dialog = panel instanceof HTMLDialogElement ? panel : undefined
  const drawer = dialog?.closest('.resume-detail')
  const opener = operationOpener
  operationOpener = undefined
  dialog?.close()
  mode.value = undefined
  addTarget.value = undefined
  addingTag.value = false
  error.value = ''
  conflict.value = false
  refreshedConflict.value = false
  if (dialog)
    void nextTick(() => {
      const trigger = changeOwnerButton.value
      const destination =
        opener?.isConnected && drawer?.contains(opener)
          ? opener
          : (trigger ??
            drawer?.querySelector<HTMLButtonElement>('.drawer-tabs > button[aria-pressed="true"]'))
      destination?.focus({ preventScroll: true })
    })
  if (chapter)
    void nextTick(() => {
      const section = detailContent.value?.querySelector(`[data-profile-section="${chapter}"]`)
      const action =
        section?.querySelector<HTMLElement>(`${focusedAction}:not(:disabled)`) ??
        section?.querySelector<HTMLElement>(
          '.chapter-add-button:not(:disabled), .chapter-edit-button:not(:disabled)',
        )
      action?.focus({ preventScroll: true })
    })
}

async function reviewConflict() {
  const updated = await loadDetail()
  if (!updated) return
  if (addTarget.value) {
    form.value = copyProfile(updated.profile)
    operationRevision.value = updated.revision
    conflict.value = false
    error.value = ''
    return
  }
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
  confirmWork.value = false
  conflict.value = false
  refreshedConflict.value = false
  error.value = ''
}

async function submit(current: Action | undefined = mode.value, draft = form.value) {
  if (!current || !row.value || busy.value) return
  const direct = current === 'retry' || current === 'recheck'
  if (!direct && !canSubmit.value) return
  if (current === 'retry' && hasActiveTask.value) return
  if (current === 'recheck' && !canRecheck.value) return
  if (current === 'edit') {
    const issue = resumeProfileIssue(draft)
    if (issue) {
      error.value = issue
      return
    }
  }
  const creating = current === 'link' && linkMode.value === 'new'
  const wasUnassigned = awaitingOwnership.value
  const body = {
    reason: creating ? '从当前简历新建人才并关联' : operationReasons[current],
    expectedRevision: direct ? row.value.revision : operationRevision.value,
  }
  const id = props.resumeId
  mainRequest.value?.abort()
  busy.value = true
  error.value = ''
  message.value = ''
  try {
    let result: ResumeDetail
    if (current === 'edit')
      result = await resumeApi.saveProfile(id, {
        ...body,
        profile: draft,
        confirmWork: editingChapter.value === 'work' && confirmWork.value,
      })
    else if (current === 'retry')
      result = await parsingApi.retry<'resume'>(id, { ...body, purpose: 'resume' })
    else if (current === 'cancel') result = await parsingApi.cancelParse('resume', id, body)
    else if (current === 'recheck') result = await talentOwnershipApi.recheck(id, body)
    else if (creating) result = await talentOwnershipApi.link(id, { ...body, mode: 'new' })
    else {
      if (!targetTalent.value) return
      result = await talentOwnershipApi.link(id, { ...body, talentId: targetTalent.value.id })
    }
    if (id !== props.resumeId) return
    row.value = result
    closeOperation()
    emit('changed', id, result.status)
    const outcome = {
      edit: '简历资料已保存。',
      retry: '解析任务已提交。',
      cancel: '解析任务已取消。',
      recheck: '重新匹配人才已完成。',
      link: creating ? '已新建人才并关联当前简历。' : '人才归属已更新。',
    }
    message.value = outcome[current]
    if (wasUnassigned && (current === 'edit' || current === 'recheck') && result.talentId) {
      message.value = ownershipMessage(current === 'edit' ? '简历资料已保存' : '匹配完成', result)
    }
    if (current !== 'link') {
      const destination: Tab = current === 'retry' || current === 'cancel' ? 'source' : 'overview'
      if (destination === tab.value && destination === 'source') void loadPanel()
      tab.value = destination
    }
  } catch (cause) {
    if (id !== props.resumeId) return
    if (cause instanceof ApiError && cause.status === 409) {
      if (direct) await loadDetail(true)
      else conflict.value = true
    }
    if (id !== props.resumeId) return
    error.value = apiErrorMessage(cause, '操作失败，请重试。')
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
    const response = await fetch(originalFileHref({ purpose: 'resume', id: id }), { cache: 'no-store' })
    if (!response.ok) {
      const body = await response.json().catch(() => null)
      throw new ApiError(body?.msg || '原件暂时无法下载，请重试。', response.status)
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
    error.value = apiErrorMessage(cause, '原件暂时无法下载，请重试。')
  } finally {
    busy.value = false
  }
}

function ownershipMessage(action: string, result: ResumeDetail) {
  const label = resumeConstructionPathLabel(result.talentConstructionPath, result.talentOutcome)
  return action + '，已' + (label || '关联人才') + '。'
}

const poll = setInterval(async () => {
  if (document.hidden || mode.value || busy.value || !hasActiveTask.value) return
  const previous = row.value?.status
  const previousOwner = row.value?.talentId
  const result = await loadDetail(true)
  if (result?.status === 3 && !previousOwner && result.talentId) {
    message.value = ownershipMessage('解析完成', result)
  }
  if (result && result.status !== previous) emit('changed', result.id, result.status)
  if (readsParseSource.value && result) void loadPanel(true)
}, 3500)

onUnmounted(() => {
  clearInterval(poll)
  resetSourceContacts()
  mainRequest.value?.abort()
  panelRequest.value?.abort()
  evidenceRequest.value?.abort()
})
</script>

<template>
  <RecordDrawer class="record-detail resume-detail" open expandable :title="title" @close="closeDrawer">
    <template v-if="row && showsDetail" #tabs>
      <button
        v-for="item in tabs"
        :key="item.key"
        type="button"
        :aria-pressed="tab === item.key"
        :disabled="mode === 'edit' && tab !== item.key"
        @click="changeTab(item.key)"
      >
        {{ item.label }}
      </button>
      <DrawerActions v-if="row && mode !== 'edit'" label="档案操作">
        <button
          v-if="hasActiveTask"
          type="button"
          class="register-button"
          :disabled="busy"
          @click="open('cancel')"
        >
          {{ titles.cancel }}
        </button>
        <button
          v-else
          type="button"
          class="register-button primary"
          :disabled="busy"
          @click="submit('retry')"
        >
          重新解析
        </button>
        <button
          v-if="canChangeOwner"
          ref="changeOwnerButton"
          type="button"
          class="register-button"
          aria-haspopup="dialog"
          :disabled="busy"
          @click="open('link')"
        >
          {{ awaitingOwnership ? '关联人才' : titles.link }}
        </button>
      </DrawerActions>
    </template>

    <p v-if="loading && !row" class="detail-section secondary" role="status">正在加载简历详情…</p>
    <div v-else-if="detailError && !row" class="detail-section">
      <p class="inline-error" role="alert">{{ detailError }}</p>
      <button class="text-button" type="button" @click="loadDetail()">重试加载</button>
    </div>
    <component
      :is="confirmInDialog ? 'dialog' : 'div'"
      v-if="row && operationMode"
      ref="operationPanel"
      :class="{ 'resume-operation-dialog workbench-overlay workbench-dialog': confirmInDialog }"
      :aria-labelledby="confirmInDialog ? operationHeadingId : undefined"
      @cancel.prevent="!busy && closeOperation()"
    >
      <header v-if="confirmInDialog" class="drawer-header dialog-header">
        <div class="overlay-heading">
          <span class="overlay-heading-icon" aria-hidden="true"><Link /></span>
          <h2 :id="operationHeadingId" class="type-title">
            {{ awaitingOwnership && operationMode === 'link' ? '关联人才' : titles[operationMode] }}
          </h2>
        </div>
        <button
          type="button"
          class="overlay-icon-button"
          aria-label="关闭弹窗"
          :disabled="busy"
          @click="closeOperation"
        >
          <Close aria-hidden="true" />
        </button>
      </header>
      <form
        ref="operatorForm"
        :id="operationId"
        class="drawer-stack"
        :class="{ 'dialog-body': confirmInDialog }"
        :aria-busy="busy"
        @submit.prevent="submit()"
      >
        <p v-if="mode === 'cancel'" class="drawer-note">当前解析会停止接收结果，已有档案继续保留。</p>

        <div v-if="confirmInDialog" class="resume-operation-summary">
          <span class="resume-operation-initial" aria-hidden="true">{{ operationInitial }}</span>
          <dl>
            <div>
              <dt>当前简历</dt>
              <dd>{{ operationName || '待补录姓名' }}</dd>
            </div>
            <div>
              <dt>当前归属</dt>
              <dd>{{ row.talentId ? row.talentName?.trim() || '暂无姓名' : '未关联' }}</dd>
            </div>
          </dl>
        </div>
        <template v-if="mode === 'link'">
          <ResumeIdentityConflict v-if="row.identityConflict" :conflict="row.identityConflict" />
          <div class="ownership-options" role="group" aria-label="归属方式">
            <button
              type="button"
              :aria-pressed="linkMode === 'existing'"
              :disabled="busy"
              @click="linkMode = 'existing'"
            >
              关联已有人才
            </button>
            <button
              type="button"
              :aria-pressed="linkMode === 'new'"
              :disabled="busy"
              @click="linkMode = 'new'"
            >
              新建人才
            </button>
          </div>
          <ResumeTalentPicker
            v-if="linkMode === 'existing'"
            v-model="targetTalent"
            :current-id="row.talentId"
            :busy="busy"
          />
          <div v-else class="new-talent-note">
            <p>将以当前简历创建人才档案，并将这份简历设为主简历。</p>
            <p v-if="row.talentId" class="ownership-warning">
              这份简历将从原人才档案移出，其他简历的归属保持不变。
            </p>
            <p v-else-if="row.matchCandidates?.length" class="ownership-warning">
              已找到 {{ row.matchCandidates.length }} 位候选人才，请确认没有重复档案。
            </p>
          </div>
        </template>
        <section v-if="conflict" ref="conflictAlert" class="detail-section" role="alert" tabindex="-1">
          <h3>简历已更新</h3>
          <p v-if="error" class="inline-error">{{ error }}</p>
          <p v-if="!refreshedConflict">已保留本次输入。读取最新档案后，再决定是否继续。</p>
          <p v-else>已读取最新资料。核对后可继续提交当前输入。</p>
          <button
            v-if="!refreshedConflict"
            type="button"
            class="register-button"
            :disabled="loading"
            @click="reviewConflict"
          >
            读取最新档案
          </button>
          <button v-else type="button" class="register-button" @click="useUpdatedRevision">
            保留当前输入并继续
          </button>
          <p v-if="detailError" class="inline-error">{{ detailError }}</p>
        </section>
        <p v-if="operationUnavailable" class="inline-error" role="status">{{ operationUnavailable }}</p>
        <p v-if="error && !conflict" ref="operationAlert" class="inline-error" role="alert" tabindex="-1">
          {{ error }}
        </p>
      </form>
      <footer v-if="confirmInDialog" class="drawer-footer dialog-footer">
        <button type="button" class="register-button" :disabled="busy" @click="closeOperation">取消</button>
        <button type="submit" :form="operationId" class="register-button primary" :disabled="!canSubmit">
          {{ linkMode === 'new' ? '新建并关联' : submitLabels[operationMode] }}
        </button>
      </footer>
    </component>

    <div v-if="row && showsDetail" ref="detailContent" class="drawer-stack">
      <p
        v-if="row.issue || row.invalidReason"
        class="drawer-note"
        :class="{ 'inline-error': row.status === 4 }"
      >
        {{ row.issue || row.invalidReason }}
      </p>
      <p v-if="row.status === 3 && row.latestTask?.status === 4" class="drawer-note">
        最新一次重新解析失败。{{ row.latestTask.failureReason }}
      </p>
      <p v-if="mappingNotice" role="status" class="drawer-note">{{ mappingNotice }}</p>
      <ResumeIdentityConflict
        v-if="(tab === 'overview' || conflictSourceTask) && row.identityConflict"
        :conflict="row.identityConflict"
      >
        <span v-if="conflictSourceTask" class="secondary">对应解析任务 #{{ conflictSourceTask }}</span>
        <button v-else-if="mode !== 'edit'" type="button" class="text-button" @click="changeTab('source')">
          核对原文
        </button>
      </ResumeIdentityConflict>
      <ResumeTalentReview
        v-if="
          tab === 'overview' &&
          awaitingOwnership &&
          (row.identityReviewHint || row.talentReviewReason || row.matchCandidates?.length || canRecheck)
        "
        :row="row"
      >
        <template v-if="canRecheck && mode !== 'edit'" #actions>
          <button type="button" class="register-button" :disabled="busy" @click="submit('recheck')">
            重新匹配人才
          </button>
        </template>
      </ResumeTalentReview>
      <ResumeProfileEditor
        v-if="tab === 'overview' && (profile || canEdit || mode === 'edit')"
        :skill-evidence-count="evidenceCount"
        :language-proofs="languageProofs"
        :education-work-indexes="editingChapter === 'work' ? [] : row.educationWorkIndexes"
        :model-value="visibleProfile"
        :start-adding-tag="addingTag"
        show-all-sections
        include-archive-fields
        :application-header-intent-indexes="
          editingChapter === 'intents' ? draftIntentHeaders : row.applicationHeaderIntentIndexes
        "
        :region-paths="row.dictionaryLabels?.regionPath"
        :dictionary-labels="row.dictionaryLabels"
        :unmatched-fields="unmatchedFields"
      >
        <template #identity>
          <ResumeDossier
            :row="row"
            :archive-profile="editingChapter === 'basic' ? visibleProfile : undefined"
            :mapping-review="mappingReview"
            :unmatched-fields="unmatchedFields"
          />
        </template>
        <template #chapter-action="{ chapter }">
          <div v-if="canEdit || editingChapter === chapter.key" class="chapter-actions">
            <template v-if="editingChapter === chapter.key">
              <DrawerActions
                v-if="
                  !chapter.tagSections.length &&
                  addSections(chapter).some(section => visibleProfile[section]?.length)
                "
                label="记录操作"
                :disabled="busy"
              >
                <template #more>
                  <template v-for="section in addSections(chapter)" :key="section">
                    <button
                      v-for="(_, index) in visibleProfile[section] || []"
                      :key="index"
                      type="button"
                      :disabled="busy || (section === 'intents' && draftIntentHeaders.includes(index))"
                      @click="removeDraftRecord(section, index)"
                    >
                      移除{{ resumeGroup(section).title }} {{ index + 1 }}
                    </button>
                  </template>
                </template>
              </DrawerActions>
              <button
                type="button"
                class="register-button chapter-cancel-button"
                :disabled="busy"
                @click="closeOperation"
              >
                取消
              </button>
              <button
                type="submit"
                :form="inlineFormId"
                class="register-button primary"
                :disabled="!canSubmit || !canEdit"
              >
                保存修订
              </button>
            </template>
            <template v-else>
              <ProfileAction
                v-if="chapter.key === 'basic' || chapter.key === 'evaluation' || chapter.count"
                class="chapter-edit-button"
                :label="'编辑' + chapter.title"
                :disabled="busy || Boolean(mode)"
                @click="open('edit', chapter.sections[0])"
              />
              <ProfileAction
                v-if="addSections(chapter).length"
                add
                class="chapter-add-button"
                :aria-haspopup="chapter.tagSections.length ? undefined : 'dialog'"
                :label="addLabel(chapter.key)"
                :disabled="
                  busy ||
                  Boolean(mode) ||
                  !addSections(chapter).some(section => canAppendResumeEntry(visibleProfile, section))
                "
                @click="beginAdd(chapter, $event)"
              />
            </template>
          </div>
        </template>
        <template #chapter-footer="{ chapter }">
          <ResumeSkillEvidence
            v-if="chapter.key === 'skills' && evidenceCount"
            :tags="evidenceTags"
            @locate="locateSkillSource"
          />
          <form
            v-if="editingChapter === chapter.key"
            :id="inlineFormId"
            class="inline-profile-form"
            @submit.prevent="submit()"
          >
            <fieldset :disabled="busy" class="inline-profile-fields">
              <label
                v-if="chapter.key === 'work' && row.confirmedAt && form.work?.some(w => w.isOngoing)"
                class="drawer-note"
              >
                <input v-model="confirmWork" type="checkbox" />
                已核实仍在职，保存时将累计工龄更新至今天
              </label>
              <section v-if="conflict" ref="conflictAlert" class="detail-section" role="alert" tabindex="-1">
                <h4>简历已更新</h4>
                <p>{{ error }}</p>
                <p>已保留本节输入，请先读取最新档案再核对差异。</p>
                <dl v-if="conflictDifferences.length" class="detail-facts">
                  <div v-for="field in conflictDifferences" :key="field.key">
                    <dt>{{ field.label }}</dt>
                    <dd>
                      {{
                        field.privateContact
                          ? '联系方式有差异'
                          : (field.before || '未填写') + ' → ' + (field.after || '未填写')
                      }}
                    </dd>
                  </div>
                </dl>
                <button
                  v-if="!refreshedConflict"
                  type="button"
                  class="register-button"
                  :disabled="loading"
                  @click="reviewConflict"
                >
                  读取最新档案
                </button>
                <button v-else type="button" class="register-button" @click="useUpdatedRevision">
                  保留当前输入并继续
                </button>
              </section>
              <p
                v-if="error && !conflict"
                ref="operationAlert"
                class="inline-error"
                role="alert"
                tabindex="-1"
              >
                {{ error }}
              </p>
            </fieldset>
          </form>
        </template>
      </ResumeProfileEditor>
      <template v-else-if="tab === 'overview'">
        <section class="detail-section resume-basic-section" aria-label="基本信息">
          <h3>基本信息</h3>
          <ResumeDossier :row="row" :mapping-review="mappingReview" :unmatched-fields="unmatchedFields" />
        </section>
        <section class="detail-section">
          <h3>档案内容</h3>
          <p class="secondary">
            {{ hasActiveTask ? '解析完成后将在此显示档案。' : '暂无结构化档案，可核对原文后人工补录。' }}
            <button type="button" class="text-button" @click="changeTab('source')">查看简历原文</button>
          </p>
        </section>
      </template>
      <ResumeEntryDialog
        v-if="addTarget"
        :title="addLabel(addTarget.key)"
        :sections="addSections(addTarget)"
        :profile="form"
        :busy="busy"
        :error="error"
        :blocked="conflict || !canEdit"
        :opener="addOpener"
        @cancel="closeOperation"
        @save="addRecord"
      >
        <template #error-action>
          <button
            v-if="conflict"
            type="button"
            class="text-button"
            :disabled="loading"
            @click="reviewConflict"
          >
            读取最新档案
          </button>
        </template>
      </ResumeEntryDialog>

      <section v-if="tab === 'source'" class="detail-section">
        <div class="detail-section-heading record-original-heading">
          <div>
            <h3>简历原文</h3>
            <span v-if="row.fileName" class="secondary">{{ row.fileName }}</span>
          </div>
          <div class="resume-source-controls">
            <ResumeContactVisibility
              v-if="retainedSource?.contactsMaskedInText"
              :revealed="Boolean(unmaskedSource)"
              label="原文中的联系方式"
              :aria-disabled="sourceContactRequest ? 'true' : undefined"
              @toggle="toggleSourceContacts"
            />
            <button
              v-if="row.fileAvailable"
              type="button"
              class="register-button record-original-download"
              :disabled="busy"
              @click="downloadOriginal"
            >
              下载原件
            </button>
          </div>
        </div>
        <p v-if="sourceContactError" class="inline-error" role="alert">{{ sourceContactError }}</p>
        <template v-if="retainedSource">
          <p v-if="retainedSource.textTruncated" class="secondary">提取原文已截断，可下载原件核对。</p>
          <div class="record-original-text" role="region" aria-label="已提取的原文" tabindex="0">
            <ol v-if="conflictSourceTask" class="conflict-lines">
              <li v-for="(line, index) in conflictLines" :key="index">{{ line }}</li>
            </ol>
            <template v-else>{{ retainedSourceText }}</template>
          </div>
        </template>
        <p v-else-if="panelLoading || evidenceLoading" class="secondary" role="status">正在加载原文…</p>
        <p v-else-if="panelError" class="inline-error" role="alert">
          {{ panelError }} <button type="button" class="text-button" @click="loadPanel()">重试</button>
        </p>
        <p v-else-if="evidenceError" class="inline-error" role="alert">
          {{ evidenceError }} <button type="button" class="text-button" @click="loadEvidence()">重试</button>
        </p>
        <p v-else class="secondary">
          {{ row.fileAvailable ? '暂无提取正文，可下载原件查看。' : '暂无可查看的简历正文。' }}
        </p>
      </section>

      <template v-else-if="tab === 'evidence'">
        <section class="detail-section">
          <div class="detail-section-heading">
            <h3>字段与原文证据</h3>
            <ResumeContactVisibility
              v-if="!panelLoading && !panelError && !evidenceLoading && canRevealEvidenceContacts"
              :revealed="Boolean(unmaskedSource)"
              label="证据中的联系方式"
              :aria-disabled="sourceContactRequest ? 'true' : undefined"
              @toggle="toggleSourceContacts"
            />
          </div>
          <p v-if="sourceContactError" class="inline-error" role="alert">{{ sourceContactError }}</p>
          <p v-if="panelLoading || evidenceLoading" class="secondary" role="status">正在加载证据…</p>
          <p v-else-if="panelError" class="inline-error" role="alert">
            {{ panelError }} <button type="button" class="text-button" @click="loadPanel()">重试</button>
          </p>
          <p v-else-if="evidenceError" class="inline-error" role="alert">
            {{ evidenceError }}
            <button type="button" class="text-button" @click="loadEvidence()">重试</button>
          </p>
          <template v-else>
            <p v-if="requestedEvidenceRows.length && !evidenceMatchesProfile" class="secondary">
              本次解析的证据可供核对。档案当前值随其对应的解析尝试显示。
            </p>
            <ul v-if="evidenceWarnings.length" class="detail-list evidence-warnings">
              <li v-for="warning in evidenceWarnings" :key="warning">{{ warning }}</li>
            </ul>
            <div
              v-if="evidenceGroups.length > 1 && !mappingFocus?.task"
              class="evidence-groups"
              role="group"
              aria-label="字段证据分类"
            >
              <button type="button" :aria-pressed="!evidenceGroup" @click="evidenceGroup = ''">全部</button>
              <button
                v-for="group in evidenceGroups"
                :key="group.key"
                type="button"
                :aria-pressed="evidenceGroup === group.key"
                @click="evidenceGroup = group.key"
              >
                {{ group.label }}
              </button>
            </div>
            <div v-if="requestedEvidenceRows.length" class="detail-table-wrap">
              <table class="detail-table evidence-table" aria-label="字段原文映射">
                <thead>
                  <tr>
                    <th scope="col">字段</th>
                    <th scope="col">原文片段</th>
                    <th scope="col">位置</th>
                    <th v-if="evidenceMatchesProfile" scope="col">档案当前值</th>
                    <th v-if="canEditEvidence" scope="col">操作</th>
                  </tr>
                </thead>
                <tbody>
                  <tr
                    v-for="item in requestedEvidenceRows"
                    :key="item.key"
                    :data-resume-evidence-field="item.path"
                  >
                    <th scope="row">{{ item.label }}{{ item.needsReview ? '（冲突）' : '' }}</th>
                    <td class="preserve-lines">
                      <ResumeMatchValue
                        :unmatched="
                          evidenceMatchesProfile &&
                          !item.current &&
                          Boolean(item.quote) &&
                          unmatchedFields.has(item.path)
                        "
                      >
                        {{ item.quote ?? '原引文无法唯一定位' }}
                      </ResumeMatchValue>
                    </td>
                    <td>{{ item.location || '—' }}</td>
                    <td v-if="evidenceMatchesProfile" class="preserve-lines">
                      <GenderSymbol
                        v-if="item.path === 'basic.0.genderCode'"
                        :value="item.current?.masked"
                        empty-label="—"
                      />
                      <ResumeMatchValue
                        v-else
                        :unmatched="Boolean(item.current) && unmatchedFields.has(item.path)"
                      >
                        {{ (unmaskedSource ? item.current?.original : item.current?.masked) || '—' }}
                      </ResumeMatchValue>
                    </td>
                    <td v-if="canEditEvidence">
                      <button
                        v-if="item.field"
                        type="button"
                        class="text-button"
                        :aria-label="'修订 ' + item.label"
                        @click="editEvidence(item.field)"
                      >
                        修订
                      </button>
                    </td>
                  </tr>
                </tbody>
              </table>
            </div>
            <p v-else class="secondary">
              {{
                mappingFocus?.task
                  ? '指定的解析任务中没有该字段的可核对证据。'
                  : parsedEvidence
                    ? '未识别到可核对的字段证据。'
                    : '本次尝试暂无可用的解析快照。'
              }}
            </p>
          </template>
        </section>
      </template>

      <template v-if="tab === 'logs'">
        <p v-if="row.latestTask" class="secondary">
          最近一次解析任务 · {{ parseStatusLabels[row.latestTask.status] }}
        </p>
        <p v-if="operationRecordsLoading" class="secondary" role="status">正在加载操作记录…</p>
        <p v-else-if="operationRecordsError" class="inline-error" role="alert">{{ operationRecordsError }}</p>
        <RecordHistory v-else :history="history" />
      </template>
    </div>

    <p v-if="error && !mode" ref="operationAlert" class="inline-error" role="alert" tabindex="-1">
      {{ error }}
    </p>
    <p v-if="message" class="action-notice" role="status">{{ message }}</p>

    <template v-if="operationMode && !confirmInDialog" #footer>
      <button type="button" class="register-button" :disabled="busy" @click="closeOperation">取消</button>
      <button type="submit" :form="operationId" class="register-button primary" :disabled="!canSubmit">
        {{ submitLabels[operationMode] }}
      </button>
    </template>
  </RecordDrawer>
</template>

<style scoped>
.conflict-lines {
  margin: 0;
  padding-inline-start: 5ch;
  list-style: decimal;
}
.conflict-lines li {
  min-block-size: 1lh;
}
.conflict-lines li::marker {
  color: var(--quiet);
  font-variant-numeric: tabular-nums;
}
.ownership-options {
  display: grid;
  grid-template-columns: repeat(2, minmax(0, 1fr));
  padding: 3px;
  border: 1px solid var(--overlay-border);
  border-radius: 9px;
  background: var(--overlay-muted);
}
.ownership-options button {
  min-height: 36px;
  padding: 4px 8px;
  border: none;
  border-radius: 6px;
  color: var(--quiet);
  background: transparent;
  font-size: var(--font-size-body);
  font-weight: var(--font-weight-semibold);
}
.ownership-options button[aria-pressed='true'] {
  color: var(--accent);
  background: var(--paper);
  box-shadow: 0 1px 3px rgb(23 60 50 / 12%);
}
.new-talent-note p {
  margin: 0;
}
.new-talent-note .ownership-warning {
  margin-top: 8px;
  color: var(--candidate-orange);
}
.resume-operation-summary {
  display: grid;
  grid-template-columns: auto minmax(0, 1fr);
  align-items: center;
  gap: 10px;
  padding: 12px;
  border-radius: 10px;
  background: var(--overlay-muted);
}
.resume-operation-initial {
  display: grid;
  place-items: center;
  inline-size: 34px;
  block-size: 34px;
  border-radius: 50%;
  background: #d9ebe2;
  color: var(--accent);
  font-size: var(--font-size-emphasis);
  font-weight: var(--font-weight-bold);
}
.resume-operation-summary dl {
  display: grid;
  grid-template-columns: repeat(2, minmax(0, 1fr));
  gap: 10px;
  margin: 0;
}
.resume-operation-summary dl > div + div {
  padding-inline-start: 12px;
  border-inline-start: 1px solid var(--overlay-border);
}
.resume-operation-summary dt {
  color: var(--quiet);
  font-size: var(--font-size-meta);
}
.resume-operation-summary dd {
  margin: 2px 0 0;
  font-size: var(--font-size-emphasis);
  font-weight: var(--font-weight-strong);
  line-height: var(--line-height-compact);
  overflow-wrap: anywhere;
}
.resume-operation-dialog form > p {
  margin: 0;
}
.operation-warning {
  display: flex;
  align-items: start;
  gap: 8px;
  padding: 8px 10px;
  border-radius: 8px;
  background: #fff4ef;
}
.operation-warning svg {
  flex: none;
  inline-size: 16px;
  block-size: 16px;
}
.resume-operation-dialog .operation-danger:enabled {
  border-color: var(--candidate-red);
  background: var(--candidate-red);
}
.resume-operation-dialog .operation-danger:enabled:hover {
  border-color: #842b37;
  background: #842b37;
}
.chapter-actions {
  display: flex;
  flex-wrap: wrap;
  align-items: center;
  gap: 4px;
  margin-inline-start: auto;
}
.chapter-actions :deep(.drawer-tab-actions) {
  padding-block: 0;
}
.inline-profile-fields {
  min-width: 0;
  margin: 0;
  padding: 0;
  border: 0;
  display: grid;
  gap: 8px;
}
.resume-basic-section {
  --detail-title-color: var(--accent);
  padding: 7px 10px;
}
.resume-basic-section h3 {
  margin-bottom: 5px;
}
.resume-conflict-notice {
  display: flex;
  flex-wrap: wrap;
  align-items: center;
  gap: 4px 12px;
  background: var(--tone-surface);
  color: var(--tone-ink);
}
.resume-conflict-notice .text-button {
  margin-inline-start: auto;
  white-space: nowrap;
  text-decoration: underline;
  text-underline-offset: 3px;
}
.original-download {
  flex: none;
}
.evidence-warnings,
.evidence-groups {
  margin-block-end: 8px;
}
.resume-source-controls {
  display: flex;
  flex-wrap: wrap;
  align-items: center;
  gap: 6px;
}
.panel-message {
  margin: 0;
  padding: 8px 10px;
}
.drawer-pagination {
  display: flex;
  align-items: center;
  flex-wrap: wrap;
  gap: 6px;
  font-size: var(--font-size-meta);
}
summary {
  cursor: pointer;
  color: var(--accent);
  margin-block-start: 8px;
}
@container (max-width: 580px) {
  .resume-basic-section {
    padding: 10px;
  }
}
</style>
