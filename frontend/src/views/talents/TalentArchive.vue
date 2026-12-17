<script setup lang="ts">
import { talentPortraitApi } from '../../api/talentPortrait'
import { computed, nextTick, onBeforeUnmount, provide, ref, toRaw, useId, watch } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { Refresh } from '@element-plus/icons-vue'
import { resumeApi, type ResumeDetail, type ResumeProfile } from '../../api/resumes'
import { ApiError } from '../../api/client'
import {
  talentApi,
  talentErrorMessage,
  talentProfileStatus,
  talentStateLabel,
  type TalentDetail,
  type TalentSource,
  type TalentEvidenceView,
  type TalentPortrait,
} from '../../api/talents'
import RecordDrawer from '../../components/management/RecordDrawer.vue'
import RecordStatus from '../../components/management/RecordStatus.vue'
import {
  appendResumeEntry,
  canAppendResumeEntry,
  ensureResumeSingleton,
  removeResumeEntry,
  resumeDictionaryRows,
  resumeEntry,
  resumeGroup,
  resumeProfileIssue,
  summarizeResumeDictionary,
  type ResumeCollection,
  type ResumeEntry,
} from '../resumes/resumeProfileFields'
import ResumeEntryDialog from '../resumes/ResumeEntryDialog.vue'
import ResumeDossierSummary from '../resumes/ResumeDossierSummary.vue'
import ResumeReadProfile from '../resumes/ResumeReadProfile.vue'
import { resumeInlineEdit } from '../resumes/resumeInlineEdit'
import { resumeChapterForSection, resumeSummaryWorkDuration } from '../resumes/resumePresentation'
import { isResumeTagSection, resumeCredentialSections, resumeSkillSections } from '../resumes/resumeTagFields'
import PortraitAssistance from './PortraitAssistance.vue'
import PortraitTags from './PortraitTags.vue'
import PortraitSupplements from './PortraitSupplements.vue'
import { sharedPortraitDimensions, sharedRiskDimension } from '../../domain/sharedPortrait'
import PortraitReader from './PortraitReader.vue'
import PortraitDimensionFacts from './PortraitDimensionFacts.vue'
import PortraitFindings from './PortraitFindings.vue'
import PortraitSections from './PortraitSections.vue'
import PortraitSourceRegister from './PortraitSourceRegister.vue'
import TalentBasicCard from './TalentBasicCard.vue'
import TalentDirectoryFacts from './TalentDirectoryFacts.vue'
import TalentSourceActions from './TalentSourceActions.vue'
import { primaryResumeRows } from './talentResumeSources'
import {
  isPortraitLabelChange,
  isPortraitLabelChapter,
  portraitLabelChapters,
  type PortraitLabelChange,
  type PortraitLabelChapter,
  type PortraitLabelEditing,
} from './portraitLabelFields'

const props = defineProps<{ id: string; initialTab?: 'archive' | 'portrait' }>()
const emit = defineEmits<{ close: []; changed: [] }>()
const detail = ref<TalentDetail>()
const portrait = ref<TalentPortrait>()
const linkedResumes = ref<TalentSource[]>()
const evidenceView = ref<TalentEvidenceView>()
const tabError = ref('')
provide(
  'talentEvidenceSources',
  computed(() => evidenceView.value?.sourceNames ?? {}),
)
const primaryResume = ref<{
  record: ResumeDetail
  workDuration?: string
  mappingReview: ReturnType<typeof summarizeResumeDictionary>
  unmatchedFields: ReadonlySet<string>
}>()
const primaryResumeId = computed(() => detail.value?.primaryResumeId ?? undefined)
const error = ref('')
const profileError = ref('')
const missing = ref(false)
const refresh = ref(0)
const route = useRoute()
const router = useRouter()
const panelId = useId()
type Tab = 'archive' | 'portrait' | 'resumes' | 'supplements' | 'sources'
// Embedded archives own their tab. In talent management the URL still owns it.
const localTab = ref<Tab | undefined>(props.initialTab)
const tab = computed<Tab>(() => {
  if (localTab.value) return localTab.value
  const value = route.query.tab
  if (value === 'facts' || value === 'resumes') return 'resumes'
  return value === 'sources' || value === 'portrait' || value === 'supplements' ? value : 'archive'
})
const dossier = ref<HTMLElement>()
const scrollPositions: Record<Tab, number> = {
  archive: 0,
  portrait: 0,
  resumes: 0,
  supplements: 0,
  sources: 0,
}
type SourceTarget = {
  chapter: string
  title: string
  sections: readonly (keyof ResumeProfile)[]
  additions: readonly ResumeCollection[]
  addTitle?: string
}
const sourceTargets = {
  basic: {
    chapter: 'basic',
    title: '基本信息',
    sections: ['basic', 'contacts'],
    additions: ['contacts'],
    addTitle: '新增联系方式',
  },
  education: { chapter: 'education', title: '教育经历', sections: ['education'], additions: ['education'] },
  intent: { chapter: 'intent', title: '求职意向', sections: ['intents'], additions: ['intents'] },
  work: { chapter: 'experience', title: '工作经历', sections: ['work'], additions: ['work'] },
  projects: { chapter: 'experience', title: '项目经历', sections: ['projects'], additions: ['projects'] },
  credential_language: {
    chapter: 'credential_language',
    title: '奖项与证书',
    sections: resumeCredentialSections,
    additions: resumeCredentialSections,
  },
  skill_method: {
    chapter: 'skill_method',
    title: '技能与工具',
    sections: resumeSkillSections,
    additions: resumeSkillSections,
  },
} satisfies Record<string, SourceTarget>
type SourceKey = keyof typeof sourceTargets
type SourceSelection =
  | { key: SourceKey; mode: 'edit' | 'add'; startAddingTag?: boolean }
  | { key: PortraitLabelChapter; mode: 'labels'; resume: ResumeDetail }
type SourceEdit = SourceSelection & { talentId: string; resumeId: string; version: number; revision: number }
const sourceEdit = ref<SourceEdit>()
const sourceForm = ref<ResumeProfile>({})
const sourceNotice = ref<{ text: string; chapter?: PortraitLabelChapter }>()
const sourceError = ref('')
const sourceConflict = ref(false)
const sourceBusy = ref(false)
const labelChanges = ref(new Map<string, PortraitLabelChange>())
const editedLabels = computed(() => [...labelChanges.value.values()].filter(isPortraitLabelChange))
const removed = ref(new Set<string>())
const sourceFormId = useId()
let sourceRequest: AbortController | undefined
const directoryEditing = ref(false)
const formOpen = computed(() => Boolean(sourceEdit.value) || directoryEditing.value)
const busy = ref(false)
const sourceProfile = computed(() => primaryResume.value?.record.profile)
const activeTarget = computed<SourceTarget | undefined>(() =>
  sourceEdit.value && sourceEdit.value.mode !== 'labels' ? sourceTargets[sourceEdit.value.key] : undefined,
)
const activeSourceChapter = computed(() =>
  sourceEdit.value?.mode === 'labels' ? sourceEdit.value.key : activeTarget.value?.chapter,
)
const editingSections = computed(() =>
  sourceEdit.value?.mode === 'edit' ? (activeTarget.value?.sections ?? []) : [],
)
const canEditSource = computed(
  () =>
    detail.value?.state === 1 &&
    Boolean(primaryResume.value?.record.confirmedAt) &&
    primaryResume.value?.record.status === 3,
)
const hasLabelSources = computed(() =>
  Boolean(sourceProfile.value?.work?.length || sourceProfile.value?.projects?.length),
)
const labelEditing = computed<PortraitLabelEditing | undefined>(() => {
  const active = sourceEdit.value
  if (active?.mode !== 'labels') return
  return {
    chapter: active.key,
    resume: active.resume,
    changes: labelChanges.value,
    formId: sourceFormId,
    disabled: sourceBusy.value || sourceConflict.value || !canEditSource.value,
  }
})
provide(resumeInlineEdit, {
  draft: sourceForm,
  sections: editingSections,
  busy: sourceBusy,
  formId: sourceFormId,
  experienceFacts: true,
})
const targetFor = (key: string): SourceTarget | undefined =>
  Object.hasOwn(sourceTargets, key) ? sourceTargets[key as SourceKey] : undefined
const addTitle = (target: SourceTarget) => target.addTitle ?? '新增' + target.title

const readSections = computed(() => primaryResumeRows(primaryResume.value?.record))
const basicSections = computed(() =>
  readSections.value.filter(section => resumeChapterForSection(section.key)?.key === 'basic'),
)
const summaryRecord = computed(
  () =>
    primaryResume.value?.record ?? {
      id: props.id,
      name: detail.value?.name,
      genderCode: detail.value?.genderCode,
      birthYear: detail.value?.birthYear,
      birthMonth: detail.value?.birthMonth,
      currentLocation: detail.value?.currentLocation,
      workDurationYears: detail.value?.totalWorkYears?.toString(),
    },
)

function closeArchive() {
  if (formOpen.value) {
    sourceNotice.value = { text: '请先保存或取消当前编辑。', chapter: labelEditing.value?.chapter }
    return
  }
  emit('close')
}
function sourceActions(key: string, target: SourceTarget) {
  const profile = sourceProfile.value ?? {}
  const tags = target.additions.some(isResumeTagSection)
  return {
    target: key,
    title: target.title,
    addTitle: addTitle(target),
    formId: sourceFormId,
    canEdit:
      key === 'basic' ||
      target.additions.some(section =>
        section === 'intents'
          ? (readSections.value.find(item => item.key === 'intents')?.rows.length ?? 0) > 0
          : Boolean(profile[section]?.length),
      ),
    canAdd: target.additions.some(section => canAppendResumeEntry(profile, section)),
    inlineAdd: tags,
    editing: sourceEdit.value?.mode === 'edit' && sourceEdit.value.key === key,
    locked: formOpen.value || busy.value,
    busy: sourceBusy.value,
    conflict: sourceConflict.value || !canEditSource.value,
    removals: tags
      ? []
      : target.additions.flatMap(section =>
          (sourceForm.value[section] ?? []).flatMap((_, index) => {
            if (
              section === 'intents' &&
              primaryResume.value?.record.applicationHeaderIntentIndexes?.includes(index)
            )
              return []
            const id = section + '.' + index
            return [
              {
                key: id,
                label: resumeGroup(section).title + ' ' + (index + 1),
                marked: removed.value.has(id),
              },
            ]
          }),
        ),
  }
}
function editSource(key: string, mode: 'edit' | 'add' = 'edit') {
  const target = targetFor(key)
  if (!target) return
  const startAddingTag = mode === 'add' && target.additions.some(isResumeTagSection)
  beginSourceEdit({ key: key as SourceKey, mode: startAddingTag ? 'edit' : mode, startAddingTag })
}
function editLabels(key: PortraitLabelChapter) {
  const resume = primaryResume.value?.record
  if (resume && hasLabelSources.value) beginSourceEdit({ key, mode: 'labels', resume })
}
function updateLabel(change: PortraitLabelChange) {
  if (labelEditing.value && !labelEditing.value.disabled) labelChanges.value.set(change.field.id, change)
}
function cancelLabelEditing(event: KeyboardEvent) {
  if (!labelEditing.value || event.isComposing) return
  event.preventDefault()
  if (!sourceBusy.value) closeSource()
}
const confirmWork = ref(false)
function beginSourceEdit(selection: SourceSelection) {
  const record = primaryResume.value?.record
  const owner = detail.value
  if (!record || !owner || !canEditSource.value || formOpen.value || busy.value) return
  sourceForm.value = structuredClone(toRaw(record.profile ?? {}))
  confirmWork.value = false
  if (selection.key === 'basic' && selection.mode === 'edit') {
    ensureResumeSingleton(sourceForm.value, 'basic')
  }
  sourceEdit.value = {
    ...selection,
    talentId: owner.id,
    resumeId: record.id,
    version: owner.version,
    revision: record.revision,
  }
  sourceError.value = ''
  sourceNotice.value = undefined
  sourceConflict.value = false
  removed.value = new Set()
  if (selection.mode === 'labels')
    void nextTick(() => {
      const section = dossier.value?.querySelector(`[data-portrait-section="${selection.key}"]`)
      const control =
        section?.querySelector<HTMLElement>('[data-dimension] [data-label-control]') ??
        section?.querySelector<HTMLElement>('[data-label-supplement]')
      control?.focus()
    })
  if (selection.mode === 'edit' && !selection.startAddingTag)
    void nextTick(() => {
      dossier.value?.querySelector<HTMLElement>('.talent-source-cancel')?.focus({ preventScroll: true })
    })
}
function closeSource(restoreFocus = true) {
  const active = sourceEdit.value
  sourceEdit.value = undefined
  sourceError.value = ''
  sourceConflict.value = false
  if (active?.mode === 'labels') {
    labelChanges.value.clear()
    sourceNotice.value = undefined
  }
  if (active && restoreFocus)
    void nextTick(() => {
      const action =
        active.mode === 'add' || (active.mode === 'edit' && active.startAddingTag) ? 'add' : 'edit'
      const button =
        dossier.value?.querySelector<HTMLElement>(
          `[data-source-action="${active.key}-${action}"]:not(:disabled)`,
        ) ??
        dossier.value?.querySelector<HTMLElement>(
          `[data-source-action="${active.key}-add"]:not(:disabled), [data-source-action="${active.key}-edit"]:not(:disabled)`,
        )
      button?.focus({ preventScroll: true })
    })
}
function toggleRemoval(key: string) {
  if (removed.value.has(key)) removed.value.delete(key)
  else removed.value.add(key)
}
async function saveSource(addition?: { section: ResumeCollection; entry: ResumeEntry }) {
  const active = sourceEdit.value
  if (!active || sourceBusy.value || sourceConflict.value || !canEditSource.value) return
  const inputIssue = active.mode === 'edit' && resumeProfileIssue(sourceForm.value)
  if (inputIssue) {
    sourceError.value = inputIssue
    return
  }
  const draft = structuredClone(toRaw(sourceForm.value))
  if (active.mode === 'labels') {
    if (!editedLabels.value.length) return
    for (const { field, value } of editedLabels.value) {
      const entry = resumeEntry(draft, field.section, field.index)!
      entry[field.key] = value.trim() || null
      entry[field.referenceKey] = null
    }
  } else if (addition) {
    if (!appendResumeEntry(draft, addition.section, addition.entry)) {
      sourceError.value = '本区块已达到记录上限。'
      return
    }
  } else if (active.mode === 'edit') {
    for (const section of activeTarget.value?.additions ?? []) {
      for (let index = (draft[section]?.length ?? 0) - 1; index >= 0; index--) {
        if (removed.value.has(section + '.' + index)) removeResumeEntry(draft, section, index)
      }
    }
  }
  const issue = resumeProfileIssue(draft)
  if (issue) {
    sourceError.value = issue
    return
  }
  const request = new AbortController()
  sourceRequest = request
  sourceBusy.value = true
  sourceError.value = ''
  try {
    const saved = await talentApi.save(
      active.talentId,
      {
        resumeId: active.resumeId,
        expectedTalentVersion: active.version,
        expectedRevision: active.revision,
        confirmWork: active.key === 'work' && confirmWork.value,
        reason: active.mode === 'labels' ? '修订画像标签来源' : '人工修订',
        profile: draft,
      },
      request.signal,
    )
    if (!request.signal.aborted && sourceEdit.value === active) sourceSaved(saved, active)
  } catch (cause) {
    if (request.signal.aborted) return
    sourceConflict.value = cause instanceof ApiError && cause.status === 409
    sourceError.value = talentErrorMessage(cause, '保存主简历失败，请重试。')
  } finally {
    if (sourceRequest === request) sourceBusy.value = false
  }
}
function reloadSource() {
  closeSource()
  reload()
}
function cachePrimary(resume: ResumeDetail) {
  const workDuration = resumeSummaryWorkDuration(resume)
  const dictionaryRows = resumeDictionaryRows(resume.profile ?? {})
  primaryResume.value = {
    record: resume,
    workDuration: workDuration === '-' ? undefined : workDuration,
    mappingReview: summarizeResumeDictionary(dictionaryRows),
    unmatchedFields: new Set(dictionaryRows.filter(item => !item.matched).map(item => item.sourceField)),
  }
}
function sourceSaved(updated: TalentDetail, active: SourceEdit) {
  closeSource()
  detail.value = updated
  primaryResume.value = undefined
  portrait.value = undefined
  sourceNotice.value =
    active.mode === 'labels'
      ? { text: '标签已保存到主简历。画像按新修订更新。', chapter: active.key }
      : { text: '主简历已保存。画像按新修订更新。' }
  reload()
  emit('changed')
}
function directorySaved(updated: TalentDetail) {
  detail.value = updated
  portrait.value = undefined
  reload()
  emit('changed')
}
function chooseTab(value: Tab) {
  if (value === tab.value || formOpen.value) return
  if (localTab.value) {
    localTab.value = value
    return
  }
  const query = { ...route.query }
  if (value !== 'archive') query.tab = value
  else delete query.tab
  delete query.job
  void router.replace({ name: 'talents', query })
}
watch(tab, async (next, previous) => {
  // Browser history can switch the tab without using the guarded tab buttons.
  // Do not leave an editor that no longer has a visible Cancel action.
  if (next !== previous && sourceEdit.value) {
    sourceRequest?.abort()
    closeSource(false)
  }
  const scroller = dossier.value?.closest('.drawer-body')
  if (scroller) scrollPositions[previous] = scroller.scrollTop
  await nextTick()
  if (scroller && tab.value === next) scroller.scrollTop = scrollPositions[next]
})
const actionError = ref('')
const notice = ref('')
const conflict = ref(false)
let mutation: AbortController | undefined
const canRebuild = computed(
  () =>
    tab.value === 'portrait' &&
    detail.value?.state === 1 &&
    portrait.value?.primaryResumeId &&
    [2, 4, 6].includes(portrait.value.state),
)
const published = computed(() => (portrait.value?.state === 2 ? portrait.value : undefined))
const evidenceChapters = [...sharedPortraitDimensions, sharedRiskDimension]
const riskLabels = { triggered: '已识别', not_triggered: '未命中', insufficient: '资料不足' } as const
watch(
  () => props.id,
  () => {
    mutation?.abort()
    busy.value = false
    conflict.value = false
    actionError.value = ''
    notice.value = ''
    scrollPositions.archive = 0
    scrollPositions.portrait = 0
    scrollPositions.resumes = 0
    scrollPositions.supplements = 0
    scrollPositions.sources = 0
    sourceRequest?.abort()
    sourceBusy.value = false
    closeSource(false)
    linkedResumes.value = undefined
    evidenceView.value = undefined
    directoryEditing.value = false
    sourceNotice.value = undefined
  },
)
watch(
  [() => props.id, refresh],
  async ([id], _, cleanup) => {
    const request = new AbortController()
    cleanup(() => request.abort())
    if (detail.value?.id !== id) {
      detail.value = undefined
      portrait.value = undefined
      primaryResume.value = undefined
    }
    error.value = ''
    missing.value = false
    try {
      const data = await talentApi.detail(id, request.signal)
      if (!request.signal.aborted) detail.value = data
    } catch (cause) {
      if (request.signal.aborted) return
      missing.value = cause instanceof ApiError && cause.status === 404
      if (missing.value) {
        detail.value = undefined
        portrait.value = undefined
        primaryResume.value = undefined
      } else {
        error.value = talentErrorMessage(cause, '无法读取这份人才档案，请重新加载。')
      }
    }
  },
  { immediate: true },
)

const readsPortrait = computed(() => tab.value === 'portrait')
watch(
  [() => props.id, refresh, readsPortrait, () => detail.value?.id],
  async ([id, , active, loadedId], _, cleanup) => {
    if (!active || loadedId !== id) return
    const request = new AbortController()
    cleanup(() => request.abort())
    profileError.value = ''
    try {
      const data = await talentPortraitApi.profile(id, request.signal)
      if (!request.signal.aborted) portrait.value = data
    } catch (cause) {
      if (!request.signal.aborted)
        profileError.value = talentErrorMessage(cause, '无法读取画像，请重新加载。')
    }
  },
  { immediate: true },
)

const readsPrimaryResume = readsPortrait
watch(
  [() => props.id, refresh, readsPrimaryResume, primaryResumeId, () => detail.value?.id],
  async ([id, , active, resumeId, loadedId], _, cleanup) => {
    if (loadedId !== id) return
    if (primaryResume.value?.record.id !== resumeId) primaryResume.value = undefined
    if (!active || !resumeId) return
    const request = new AbortController()
    cleanup(() => request.abort())
    const resume = await resumeApi.detail(resumeId, request.signal).catch(() => undefined)
    if (!request.signal.aborted && resume) cachePrimary(resume)
  },
  { immediate: true },
)

watch(
  [() => props.id, refresh, tab, () => detail.value?.id],
  async ([id, , active, loadedId], _, cleanup) => {
    if (active !== 'resumes' && active !== 'sources') return
    if (loadedId !== id) return
    const request = new AbortController()
    cleanup(() => request.abort())
    tabError.value = ''
    try {
      if (active === 'resumes') {
        const data = await talentApi.linkedResumes(id, request.signal)
        if (!request.signal.aborted) linkedResumes.value = data
      } else {
        const data = await talentApi.evidence(id, request.signal)
        if (!request.signal.aborted) evidenceView.value = data
      }
    } catch (cause) {
      if (!request.signal.aborted)
        tabError.value = talentErrorMessage(cause, '本页数据读取失败，请重新加载。')
    }
  },
  { immediate: true },
)
const publishedEvidence = computed(() => (evidenceView.value?.state === 2 ? evidenceView.value : undefined))
const sourceDimensions = computed(() =>
  sharedPortraitDimensions.map(dimension => ({
    ...dimension,
    facts: publishedEvidence.value?.dimensions.find(facts => facts.key === dimension.key),
  })),
)

onBeforeUnmount(() => {
  mutation?.abort()
  sourceRequest?.abort()
})

function reload() {
  if (conflict.value) portrait.value = undefined
  conflict.value = false
  actionError.value = ''
  refresh.value++
}
async function rebuild() {
  if (!portrait.value || !canRebuild.value || formOpen.value || busy.value || conflict.value) return
  const id = props.id
  const request = new AbortController()
  mutation = request
  busy.value = true
  actionError.value = ''
  notice.value = ''
  try {
    const result = await talentPortraitApi.rebuild(
      id,
      {
        expectedTalentVersion: portrait.value.talentVersion,
        expectedProfileVersion: portrait.value.profileVersion,
        reason: '重新生成',
      },
      request.signal,
    )
    if (request.signal.aborted || props.id !== id) return
    portrait.value = result
    notice.value = '重建请求已登记。'
    emit('changed')
  } catch (cause) {
    if (request.signal.aborted) return
    conflict.value = cause instanceof ApiError && cause.status === 409
    actionError.value = talentErrorMessage(cause, '重建请求失败，请稍后重试。')
  } finally {
    if (mutation === request) busy.value = false
  }
}

function refreshArchive() {
  evidenceView.value = undefined
  reload()
  emit('changed')
}
</script>

<template>
  <RecordDrawer open expandable class="talent-dossier" title="人才档案" @close="closeArchive">
    <template #heading-actions
      ><button
        class="register-button icon-button"
        type="button"
        aria-label="刷新人才画像"
        title="刷新人才画像"
        :disabled="busy || formOpen"
        @click="reload"
      >
        <Refresh /></button
    ></template>
    <template v-if="detail" #tabs>
      <button
        type="button"
        :disabled="formOpen && tab !== 'archive'"
        :aria-pressed="tab === 'archive'"
        :aria-controls="panelId + '-archive'"
        @click="chooseTab('archive')"
      >
        人才档案
      </button>
      <button
        type="button"
        :disabled="formOpen && tab !== 'portrait'"
        :aria-pressed="tab === 'portrait'"
        :aria-controls="panelId + '-portrait'"
        @click="chooseTab('portrait')"
      >
        人才画像
      </button>
      <button
        type="button"
        :disabled="formOpen && tab !== 'resumes'"
        :aria-pressed="tab === 'resumes'"
        :aria-controls="panelId + '-resumes'"
        @click="chooseTab('resumes')"
      >
        关联简历
      </button>
      <button
        type="button"
        :disabled="formOpen && tab !== 'supplements'"
        :aria-pressed="tab === 'supplements'"
        :aria-controls="panelId + '-supplements'"
        @click="chooseTab('supplements')"
      >
        补充事实
      </button>
      <button
        type="button"
        :disabled="formOpen && tab !== 'sources'"
        :aria-pressed="tab === 'sources'"
        :aria-controls="panelId + '-sources'"
        @click="chooseTab('sources')"
      >
        来源与字段证据
      </button>
    </template>
    <div v-if="detail" ref="dossier" class="dossier-body" @keydown.esc="cancelLabelEditing">
      <div :id="panelId + '-' + tab" class="dossier-panel">
        <p v-if="sourceNotice && !sourceNotice.chapter" class="profile-note" role="status">
          {{ sourceNotice.text }}
        </p>
        <template v-if="tab === 'archive'">
          <TalentBasicCard :detail="detail" :primary-resume-id="primaryResumeId" />
          <TalentDirectoryFacts
            :detail="detail"
            :locked="busy"
            @saved="directorySaved"
            @reload="reload"
            @editing="directoryEditing = $event"
          />
        </template>
        <template v-else-if="tab === 'portrait'">
          <p v-if="profileError" class="inline-error profile-note" role="alert">
            {{ profileError }} <button type="button" class="text-button" @click="reload">重新加载</button>
          </p>
          <p v-else-if="!portrait" class="profile-note" role="status">正在读取画像…</p>
          <p v-else-if="!published" class="profile-note" role="status">
            <RecordStatus :status="talentProfileStatus(portrait.state).status" />
            <span v-if="portrait.message"> {{ portrait.message }}</span>
          </p>
          <ResumeReadProfile
            class="portrait-basic-profile talent-basics"
            :sections="basicSections"
            all-fields
          >
            <template #identity>
              <ResumeDossierSummary
                :row="summaryRecord"
                :status="talentStateLabel(detail.state)"
                :unmatched-fields="primaryResume?.unmatchedFields"
              />
            </template>
            <template #chapter-action>
              <TalentSourceActions
                v-if="canEditSource"
                v-bind="sourceActions('basic', sourceTargets.basic)"
                @edit="editSource('basic')"
                @add="editSource('basic', 'add')"
                @cancel="closeSource()"
                @remove="toggleRemoval"
              />
            </template>
            <template #chapter-footer>
              <p
                v-if="sourceEdit?.mode === 'edit' && activeTarget?.chapter === 'basic' && sourceError"
                class="inline-error"
                role="alert"
              >
                {{ sourceError }}
                <button v-if="sourceConflict" class="text-button" type="button" @click="reloadSource">
                  放弃本次修改并刷新
                </button>
              </p>
            </template>
          </ResumeReadProfile>
          <section v-if="published" class="detail-section portrait-strengths" aria-label="个人优势">
            <h3>个人优势</h3>
            <ul v-if="published.strengths?.length">
              <li v-for="(item, index) in published.strengths" :key="index">{{ item.title }}</li>
            </ul>
            <p v-else class="secondary">暂无已提炼优势</p>
          </section>
          <PortraitReader
            :key="id"
            :portrait="published"
            :detail="detail"
            :resume="primaryResume?.record"
            :label-edit="labelEditing"
            :start-adding-tag="sourceEdit?.mode === 'edit' && sourceEdit.startAddingTag"
            @label-change="updateLabel"
          >
            <template #actions="{ chapter }">
              <TalentSourceActions
                v-if="canEditSource && targetFor(chapter)"
                v-bind="sourceActions(chapter, targetFor(chapter)!)"
                @edit="editSource(chapter)"
                @add="editSource(chapter, 'add')"
                @cancel="closeSource()"
                @remove="toggleRemoval"
              />
              <TalentSourceActions
                v-else-if="
                  isPortraitLabelChapter(chapter) &&
                  (labelEditing?.chapter === chapter || (canEditSource && hasLabelSources))
                "
                :target="chapter"
                :title="'标签 · ' + portraitLabelChapters[chapter].title"
                can-edit
                :editing="labelEditing?.chapter === chapter"
                :locked="formOpen || busy"
                :busy="sourceBusy"
                :form-id="sourceFormId"
                :conflict="sourceConflict || !canEditSource || !editedLabels.length"
                @edit="editLabels(chapter)"
                @cancel="closeSource()"
              />
            </template>
            <template #experience-actions="{ section }">
              <TalentSourceActions
                v-if="canEditSource"
                v-bind="sourceActions(section, sourceTargets[section as 'work' | 'projects'])"
                @edit="editSource(section)"
                @add="editSource(section, 'add')"
                @cancel="closeSource()"
                @remove="toggleRemoval"
              />
            </template>
            <template #chapter-footer="{ chapter }">
              <label
                v-if="
                  chapter === 'experience' &&
                  sourceEdit?.key === 'work' &&
                  sourceEdit.mode === 'edit' &&
                  sourceForm.work?.some(w => w.isOngoing)
                "
                class="profile-note"
              >
                <input v-model="confirmWork" type="checkbox" :disabled="sourceBusy" />
                已核实仍在职，保存时将累计工龄更新至今天
              </label>
              <p
                v-if="sourceEdit?.mode !== 'add' && activeSourceChapter === chapter && sourceError"
                class="inline-error"
                role="alert"
              >
                {{ sourceError }}
                <button v-if="sourceConflict" class="text-button" type="button" @click="reloadSource">
                  放弃本次修改并刷新
                </button>
              </p>
              <p
                v-if="sourceNotice?.chapter === chapter"
                class="profile-note label-save-notice"
                role="status"
              >
                {{ sourceNotice.text }}
              </p>
            </template>
          </PortraitReader>
          <form
            v-if="sourceEdit && sourceEdit.mode !== 'add'"
            :id="sourceFormId"
            @submit.prevent="saveSource()"
          />
          <ResumeEntryDialog
            v-if="sourceEdit?.mode === 'add' && activeTarget"
            :title="addTitle(activeTarget)"
            :sections="activeTarget.additions"
            :profile="sourceForm"
            :busy="sourceBusy"
            :error="sourceError"
            :blocked="sourceConflict || !canEditSource"
            @cancel="closeSource()"
            @save="(section, entry) => saveSource({ section, entry })"
          >
            <template #error-action>
              <button v-if="sourceConflict" class="text-button" type="button" @click="reloadSource">
                放弃本次新增并刷新
              </button>
            </template>
          </ResumeEntryDialog>
        </template>
        <template v-else-if="tab === 'resumes'">
          <p v-if="tabError" class="inline-error profile-note" role="alert">
            {{ tabError }} <button type="button" class="text-button" @click="reload">重新加载</button>
          </p>
          <PortraitSourceRegister
            v-else-if="linkedResumes"
            :talent-id="id"
            :sources="linkedResumes"
            :primary-resume-id="primaryResumeId"
          />
          <p v-else class="profile-note" role="status">正在读取关联简历…</p>
        </template>
        <template v-else-if="tab === 'supplements'">
          <PortraitSupplements
            v-if="detail.state === 1 && primaryResumeId"
            :key="id"
            :talent-id="id"
            @changed="refreshArchive"
          />
          <p v-else class="profile-note" role="status">
            {{
              detail.state !== 1
                ? '当前档案状态不支持审核补充事实。'
                : '设定主简历并确认另一份关联简历后，即可核对补充事实。'
            }}
          </p>
        </template>
        <template v-else>
          <section
            v-if="publishedEvidence && !tabError"
            class="portrait-source-evidence"
            aria-label="本版画像证据"
          >
            <p class="secondary">画像版本 {{ publishedEvidence.profileVersion }} · 证据覆盖等级 1–5 级</p>
            <PortraitSections
              :key="id + '-' + publishedEvidence.profileVersion"
              :chapters="evidenceChapters"
              directory-label="画像证据目录"
              chapter-group-label="七维事实与风险提示"
            >
              <template v-for="dimension in sourceDimensions" #[dimension.key]>
                <p class="coverage-level">
                  证据覆盖
                  {{ dimension.facts?.score == null ? '—（暂无证据）' : dimension.facts.score + ' 级' }}
                </p>
                <PortraitDimensionFacts
                  :dimension-key="dimension.key"
                  :dimension="dimension.facts"
                  :detail="detail"
                />
              </template>
              <template #risk>
                <template v-if="publishedEvidence.riskAssessment?.checks.length">
                  <p class="coverage-level">
                    评估日 {{ publishedEvidence.riskAssessment.assessedOn }} · 供人工核实
                  </p>
                  <details
                    v-for="check in publishedEvidence.riskAssessment.checks"
                    :key="check.key"
                    class="risk-check"
                  >
                    <summary>
                      {{ check.label }}<span class="secondary">{{ riskLabels[check.status] }}</span>
                    </summary>
                    <p>{{ check.basis }}</p>
                    <PortraitFindings :findings="check.items" :detail="detail" />
                    <PortraitFindings
                      v-if="check.contextItems?.length"
                      :findings="check.contextItems"
                      :detail="detail"
                      label="相关记录"
                    />
                  </details>
                </template>
                <PortraitFindings
                  v-else-if="publishedEvidence.risks?.length"
                  :findings="publishedEvidence.risks"
                  :detail="detail"
                />
                <p v-else class="coverage-level">本版暂无风险核对记录。</p>
              </template>
            </PortraitSections>
            <section
              v-if="publishedEvidence.modelAssistance?.items?.length"
              class="detail-section supplemental-review"
            >
              <h3>模型辅助复核</h3>
              <PortraitAssistance :assistance="publishedEvidence.modelAssistance" :detail="detail" />
            </section>
            <section v-if="publishedEvidence.tags?.length" class="detail-section supplemental-review">
              <h3>画像标签记录</h3>
              <PortraitTags :tags="publishedEvidence.tags" />
            </section>
          </section>
          <p v-else-if="tabError" class="inline-error profile-note" role="alert">
            {{ tabError }} <button type="button" class="text-button" @click="reload">重新加载</button>
          </p>
          <p v-else-if="evidenceView" class="profile-note">
            {{ evidenceView.message || '当前暂无已发布的画像证据。' }}
          </p>
          <p v-else class="profile-note" role="status">正在读取来源与字段证据…</p>
        </template>
      </div>
    </div>
    <p v-else-if="missing" class="empty-message" role="status">人才档案不存在或已无法访问。</p>
    <p v-else-if="error" class="inline-error" role="alert">
      {{ error }} <button type="button" class="text-button" @click="reload">重新加载</button>
    </p>
    <p v-else class="empty-message" role="status">正在读取人才档案…</p>

    <template v-if="detail && (canRebuild || actionError || notice)" #footer>
      <span v-if="actionError" class="inline-error" role="alert"
        >{{ actionError }}
        <button v-if="conflict" type="button" class="text-button" @click="reload">刷新档案</button></span
      >
      <span v-else-if="notice" class="action-notice" role="status">{{ notice }}</span>
      <button
        v-if="canRebuild"
        type="button"
        class="register-button"
        :disabled="formOpen || busy || conflict"
        @click="rebuild"
      >
        <Refresh aria-hidden="true" />{{ busy ? '正在提交…' : '重新生成画像' }}
      </button>
    </template>
  </RecordDrawer>
</template>

<style scoped>
.label-save-notice {
  margin-block: 8px 0;
}
.dossier-body {
  min-width: 0;
}
.portrait-basic-profile {
  margin-block-end: var(--section-gap);
}
.portrait-strengths {
  margin-block: 10px;
  padding: 11px 14px;
  overflow-wrap: anywhere;
}
.portrait-strengths h3,
.portrait-strengths p {
  margin: 0;
}
.portrait-strengths p {
  margin-block-start: 6px;
}
.portrait-strengths ul {
  display: grid;
  grid-template-columns: repeat(auto-fit, minmax(min(100%, 270px), 1fr));
  gap: 5px 24px;
  margin: 9px 0 0;
  padding-inline-start: 15px;
}
.portrait-strengths li::marker {
  color: var(--accent);
}
.portrait-basic-profile + .talent-directory-facts {
  margin-block-end: var(--section-gap);
}
.source-summary {
  margin-block-end: var(--section-gap);
}
.supplemental-review {
  --detail-title-color: var(--ink);
  margin-block-start: var(--section-gap);
  padding: 8px 10px;
}
.supplemental-review h3 {
  margin: 0 0 5px;
}
.related-basics {
  margin-block-end: var(--section-gap);
  padding: 7px 10px;
}
.related-basics h3 {
  margin: 0 0 5px;
  color: var(--accent);
}
@container (max-width: 580px) {
  .related-basics {
    padding: 10px;
  }
}
.dossier-panel {
  min-width: 0;
}
.profile-note {
  margin: 0 0 10px;
  padding: 7px 11px;
  border-inline-start: 2px solid var(--rule);
  color: var(--quiet);
}
.empty-message {
  color: var(--quiet);
}
.portrait-source-evidence {
  margin-top: var(--section-gap);
}
.coverage-level {
  margin: 2px 0 6px;
  color: var(--quiet);
}
.risk-check {
  padding-block: 5px;
  border-top: 1px solid var(--soft-rule);
}
.risk-check summary {
  cursor: pointer;
}
.risk-check summary span {
  margin-inline-start: 8px;
}
.risk-check p {
  margin: 5px 0;
}
</style>
