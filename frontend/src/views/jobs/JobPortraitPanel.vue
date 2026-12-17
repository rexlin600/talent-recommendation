<script setup lang="ts">
import { Delete, EditPen, Plus } from '@element-plus/icons-vue'
import { computed, nextTick, ref, useId, useTemplateRef, watch } from 'vue'
import { useRoute } from 'vue-router'
import {
  jobApi,
  jobError,
  jobPortraitStatuses,
  type JobPortrait,
  type JobPortraitCondition as Condition,
  type JobPortraitEdit,
} from '../../api/jobs'
import RecordStatus from '../../components/management/RecordStatus.vue'
import RecordLink from '../../components/management/RecordLink.vue'
import { portraitFieldLabel } from '../../domain/sharedPortrait'
import {
  basicValue,
  fixedFieldsForTier,
  fixedLabels,
  policyLabels,
  policyOrder,
  relatedTarget,
  type FixedKind,
  type Policy,
} from '../../domain/jobRequirementTiers'
import JobOccupationalTarget from './JobOccupationalTarget.vue'
import JobScorePolicy from './JobScorePolicy.vue'
import type { components } from '../../api/schema'
import JobPortraitConditionEditor from './JobPortraitConditionEditor.vue'

const props = defineProps<{
  jobId: string
  archiveConfirmed: boolean
  editToken: number
  recruiting: boolean
  requirementId?: string
}>()
const emit = defineEmits<{ editing: [value: boolean] }>()
const id = useId()
const route = useRoute()
const panel = useTemplateRef<HTMLElement>('panel')
const portrait = ref<JobPortrait | null>(null)
const loading = ref(false)
const submitting = ref(false)
const readError = ref('')
const requestError = ref('')
const refresh = ref(0)
const editing = ref<string | null>(null)
const deleting = ref<string | null>(null)
const deleteError = ref('')
let deleteTrigger: HTMLElement | null = null
const saveError = ref('')
const saveStatus = ref('')
const saving = ref(false)
watch([editing, deleting, saving, submitting], () => {
  emit('editing', Boolean(editing.value || deleting.value || saving.value || submitting.value))
})
function dismissEditor() {
  if (deleting.value) cancelDeleting()
  else if (editing.value) cancelEditing()
}
defineExpose({ dismissEditor })
let editTrigger: HTMLElement | null = null
const linkedRequirement = computed(
  () => props.requirementId ?? (typeof route.query.requirement === 'string' ? route.query.requirement : ''),
)

const proficiencyLevels = ['', '了解', '掌握', '熟练', '精通', '专家']
type DisplayValue = Pick<Condition, 'kind' | 'label' | 'minValue' | 'maxValue' | 'unit'>

function formatBounds(condition: DisplayValue, unit: string) {
  const lower = condition.minValue == null ? null : String(Number(condition.minValue))
  const upper = condition.maxValue == null ? null : String(Number(condition.maxValue))
  if (lower && upper) return lower === upper ? `${lower} ${unit}` : `${lower}–${upper} ${unit}`
  if (lower) return `至少 ${lower} ${unit}`
  if (upper) return `至多 ${upper} ${unit}`
  return ''
}

function valueLabel(condition: DisplayValue) {
  if (condition.kind !== 'work_years') return condition.label
  const unit = condition.unit === 'month' ? '个月' : condition.unit === 'year' ? '年' : ''
  return (unit && formatBounds(condition, unit)) || condition.label
}

function yearThreshold(condition: DisplayValue) {
  return condition.kind === 'work_years' || condition.unit !== 'year' ? '' : formatBounds(condition, '年')
}

const conditions = computed(() => portrait.value?.conditions ?? [])
const activeConditions = computed(() => conditions.value.filter(condition => condition.enabled !== false))
const visibleConditions = computed(() =>
  activeConditions.value.filter(
    condition => isRequired(condition) || condition.useRank || condition.ruleSpec != null,
  ),
)
const conditionTypes = computed(() =>
  (portrait.value?.dimensions ?? []).flatMap(dimension => dimension.types),
)
const editableTypes = computed(() =>
  conditionTypes.value.filter(
    type => !['age_declaration', 'gender_declaration', 'region_declaration'].includes(type.kind),
  ),
)
const typeLabels = computed(() => new Map(conditionTypes.value.map(type => [type.kind, type.label])))

function fieldLabel(condition: Pick<Condition, 'kind' | 'facetName' | 'facetCode'>) {
  return portraitFieldLabel(condition) || typeLabels.value.get(condition.kind) || '条件'
}
const legacyUnmigrated = computed(
  () => portrait.value?.state === 3 && portrait.value.facetVersion === null && !conditions.value.length,
)

function isJobDeclaration(condition: Condition) {
  return ['age_declaration', 'gender_declaration', 'region_declaration'].includes(condition.kind)
}

function isRequired(condition: Condition) {
  return condition.requiredForRecommendation
}

function policyFor(condition: Condition): Policy {
  if (isRequired(condition)) return 'hard'
  return condition.tier === 'preferred' ? 'preferred' : 'bonus'
}

function canEditCondition(condition: Condition) {
  if (
    !canCalibrate.value ||
    isJobDeclaration(condition) ||
    ['candidate_stage', 'risk'].includes(condition.kind)
  )
    return false
  if (condition.ruleSpec) return true
  if (condition.kind === 'work_schedule') {
    return basicFields.value.some(
      field =>
        field.kind === 'travel' &&
        field.entries?.some(entry => entry.requirementId === condition.id && entry.use !== 'review'),
    )
  }
  return condition.educationAllowance || condition.use !== 'review' || condition.canConvert === true
}

const basicFields = computed(() => portrait.value?.basicRequirements ?? [])
const basicEntries = computed(
  () =>
    new Map(
      basicFields.value.flatMap(field =>
        (field.entries ?? []).flatMap(entry =>
          entry.requirementId ? [[entry.requirementId, entry] as const] : [],
        ),
      ),
    ),
)
function conditionLabel(condition: Condition) {
  const entry = basicEntries.value.get(condition.id)
  if (
    entry &&
    condition.rule?.operator === 'any' &&
    condition.rule.terms.some(t => t.kind === 'expected_city') &&
    condition.rule.terms.some(t => t.kind === 'current_location')
  )
    return basicValue(entry)
  return entry && !condition.rule
    ? basicValue(entry)
    : condition.rule
      ? condition.label
      : valueLabel(condition)
}
type FieldRow = {
  key: string
  label: string
  kind: string
  conditions: Condition[]
  sharedWith?: FixedKind[]
}
function groupFields(entries: Condition[], tier: Policy): FieldRow[] {
  const fixed = fixedFieldsForTier(basicFields.value, tier)
  const fixedById = new Map<string, FixedKind>()
  const rows = new Map<string, FieldRow>()
  for (const field of fixed) {
    rows.set(field.kind, {
      key: field.kind,
      kind: field.kind,
      label: field.label,
      conditions: [],
      sharedWith: field.sharedWith,
    })
    for (const entry of field.entries) {
      if (entry.requirementId) fixedById.set(entry.requirementId, field.kind)
    }
  }
  for (const condition of entries) {
    const separate = condition.rule || condition.experienceGroup
    const fixedKind =
      tier === 'hard' && ['expected_city', 'current_location'].includes(condition.kind)
        ? 'current_location'
        : (fixedById.get(condition.id) ??
          (!separate && (condition.educationAllowance || condition.kind === 'education')
            ? 'education'
            : undefined))
    const label = fixedKind ? fixedLabels[fixedKind] : condition.rule ? '组合条件' : fieldLabel(condition)
    const key =
      fixedKind ?? (separate ? condition.id : `${condition.kind}:${condition.facetCode ?? ''}:${label}`)
    const row = rows.get(key)
    if (row) row.conditions.push(condition)
    else rows.set(key, { key, label, kind: fixedKind ?? condition.kind, conditions: [condition] })
  }
  return [...rows.values()].filter(row => tier === 'hard' || row.conditions.length || row.sharedWith?.length)
}
const experienceTarget = computed(() =>
  relatedTarget(
    portrait.value?.occupationalTarget,
    visibleConditions.value.filter(row => policyFor(row) !== 'bonus').map(row => row.label),
  ),
)
const orderedConditions = computed(() =>
  [...visibleConditions.value].sort(
    (a, b) =>
      Number(Boolean(a.educationAllowance)) - Number(Boolean(b.educationAllowance)) ||
      (b.priority ?? 2) - (a.priority ?? 2) ||
      a.sortOrder - b.sortOrder,
  ),
)
const blocks = computed(() =>
  policyOrder.map(key => {
    const entries = orderedConditions.value.filter(condition => policyFor(condition) === key)
    const counted = entries.filter(condition => (key === 'hard' ? isRequired(condition) : condition.useRank))
    const rows = groupFields(entries, key)
    const total = key === 'hard' ? rows.filter(row => row.conditions.length).length : counted.length
    return { key, title: policyLabels[key], total, rows }
  }),
)
const experienceGroups = computed(() =>
  Array.from(
    new Set(
      visibleConditions.value.flatMap(condition =>
        condition.experienceGroup ? [condition.experienceGroup] : [],
      ),
    ),
  ),
)
const ready = computed(() => Boolean(portrait.value?.changeToken) && !legacyUnmigrated.value)
function isLinked(condition: Condition) {
  return (
    condition.id === linkedRequirement.value ||
    condition.rule?.terms.some(term => term.termId === linkedRequirement.value)
  )
}
const linkedConditionPresent = computed(() => visibleConditions.value.some(isLinked))
const linkedConditionInDetails = computed(() => activeConditions.value.some(isLinked))
watch([linkedRequirement, ready, linkedConditionPresent], async ([requirement, isReady, present]) => {
  if (!requirement || !isReady || !present) return
  await nextTick()
  const target = Array.from(panel.value?.querySelectorAll<HTMLElement>('[data-requirement-id]') ?? []).find(
    node => node.dataset.requirementId === requirement,
  )
  if (!target) return
  target.scrollIntoView({ block: 'nearest' })
  target.focus({ preventScroll: true })
})
const canCalibrate = computed(() => ready.value && props.recruiting)
const pointByCondition = computed(
  () => new Map(portrait.value?.scorePolicy?.items.map(item => [item.requirementId, item.points])),
)
const canStartEditing = computed(
  () =>
    canCalibrate.value &&
    !portrait.value?.migrationReview &&
    editing.value === null &&
    deleting.value === null &&
    !saving.value &&
    !submitting.value &&
    !portrait.value?.refreshing,
)
const canRequest = computed(
  () =>
    props.recruiting &&
    props.archiveConfirmed &&
    !loading.value &&
    !readError.value &&
    !legacyUnmigrated.value &&
    !portrait.value?.refreshing &&
    (!portrait.value || portrait.value.state === 4 || portrait.value.refreshAvailable),
)
const requestLabel = computed(() => {
  if (submitting.value) return '正在提交…'
  if (portrait.value?.state === 4) return '重试生成'
  return ready.value ? '重新提取' : '生成岗位画像'
})

watch(
  () => [props.jobId, props.archiveConfirmed, props.editToken, props.recruiting, refresh.value] as const,
  ([jobId, confirmed, editToken, recruiting], previous, onCleanup) => {
    const controller = new AbortController()
    let timer: ReturnType<typeof setTimeout> | undefined
    onCleanup(() => {
      controller.abort()
      clearTimeout(timer)
    })
    readError.value = ''
    requestError.value = ''
    if (
      !previous ||
      previous[0] !== jobId ||
      previous[1] !== confirmed ||
      previous[2] !== editToken ||
      previous[3] !== recruiting
    ) {
      portrait.value = null
      editing.value = null
      deleting.value = null
      deleteError.value = ''
      deleteTrigger = null
      editTrigger = null
      saveStatus.value = ''
      saveError.value = ''
    }
    loading.value = confirmed && !portrait.value
    if (!confirmed) return

    async function load() {
      try {
        const current = await jobApi.portrait(jobId, controller.signal)
        if (controller.signal.aborted) return
        if (
          !(editing.value || deleting.value) ||
          (portrait.value?.changeToken === current?.changeToken &&
            portrait.value?.scorePolicy?.version === current?.scorePolicy?.version)
        )
          portrait.value = current
        if (current?.refreshing || current?.state === 1 || current?.state === 2)
          timer = setTimeout(() => void load(), 2500)
      } catch (cause) {
        if (!controller.signal.aborted) readError.value = jobError(cause, '无法读取岗位画像。')
      } finally {
        if (!controller.signal.aborted) loading.value = false
      }
    }
    void load()
  },
  { immediate: true },
)

async function requestPortrait() {
  const { jobId, editToken } = props
  submitting.value = true
  requestError.value = ''
  try {
    await jobApi.requestPortrait(jobId)
    if (jobId === props.jobId && editToken === props.editToken) {
      refresh.value++
      announcePortraitChange(jobId)
    }
  } catch (cause) {
    if (jobId === props.jobId && editToken === props.editToken)
      requestError.value = jobError(cause, '无法提交岗位画像。')
  } finally {
    submitting.value = false
  }
}

function startEditing(conditionId: string, event: MouseEvent) {
  if (!canStartEditing.value) return
  editTrigger = event.currentTarget instanceof HTMLElement ? event.currentTarget : null
  editing.value = conditionId
  saveError.value = ''
  saveStatus.value = ''
  void nextTick(() => {
    const form = panel.value?.querySelector<HTMLFormElement>('.portrait-editor')
    const firstControl = form?.querySelector<HTMLElement>('[data-editor-primary] :is(input, select)')
    const target = firstControl ?? form
    target?.focus({ preventScroll: true })
    target?.scrollIntoView({ block: 'nearest' })
  })
}

function finishEditing(sortOrder?: number) {
  const trigger = editTrigger
  editTrigger = null
  editing.value = null
  void nextTick(() => {
    const replacement =
      sortOrder == null
        ? null
        : panel.value?.querySelector<HTMLButtonElement>(`button[data-condition-order="${sortOrder}"]`)
    const target = trigger?.isConnected
      ? trigger
      : (replacement ?? panel.value?.querySelector<HTMLButtonElement>('.portrait-add'))
    target?.focus({ preventScroll: true })
  })
}

function cancelEditing() {
  if (saving.value) return
  const previous = conditions.value.find(condition => condition.id === editing.value)
  finishEditing(previous?.sortOrder)
  saveError.value = ''
  refresh.value++
}

function editPolicy() {
  editing.value = 'scores'
  saveStatus.value = ''
  saveError.value = ''
}

async function savePolicy(
  body: components['schemas']['UpdateScorePolicy'] | components['schemas']['ConfirmMigration'],
) {
  const { jobId, editToken } = props
  if (saving.value || !portrait.value?.scorePolicy?.canEdit) return
  const migration = 'migrationDigest' in body
  saving.value = true
  saveError.value = ''
  try {
    const updated = await (migration
      ? jobApi.confirmMigration(jobId, body)
      : jobApi.saveScorePolicy(jobId, body))
    if (jobId !== props.jobId || editToken !== props.editToken) return
    portrait.value = updated
    editing.value = null
    saveStatus.value = migration ? '历史条件用途已确认。' : '分值已保存，推荐将在同步后按新分值排序。'
    announcePortraitChange(jobId)
    refresh.value++
  } catch (cause) {
    if (jobId === props.jobId && editToken === props.editToken)
      saveError.value = jobError(cause, '保存失败，请重新核对岗位版本。')
  } finally {
    saving.value = false
  }
}

async function saveCondition(condition: JobPortraitEdit) {
  const { jobId, editToken } = props
  const expectedChangeToken = portrait.value?.changeToken
  if (!expectedChangeToken || saving.value) return
  const previous = conditions.value.find(item => item.id === condition.conditionId)
  saving.value = true
  saveError.value = ''
  try {
    const updated = await jobApi.calibratePortrait(jobId, { expectedChangeToken, condition })
    if (jobId !== props.jobId || editToken !== props.editToken) return
    portrait.value = updated
    finishEditing(previous?.sortOrder)
    saveStatus.value =
      updated.changeToken === expectedChangeToken
        ? '条件未变更。'
        : updated.scorePolicy?.state === 'pending'
          ? '条件已保存，请核对新的分值。'
          : '条件已保存，推荐将在同步后更新。'
    if (updated.changeToken !== expectedChangeToken) announcePortraitChange(jobId)
    refresh.value++
  } catch (cause) {
    if (jobId === props.jobId && editToken === props.editToken)
      saveError.value = jobError(cause, '无法保存岗位画像。')
  } finally {
    saving.value = false
  }
}
function announcePortraitChange(jobId: string) {
  if (typeof BroadcastChannel === 'undefined') return
  const notice = new BroadcastChannel('job-portrait-updated')
  notice.postMessage(jobId)
  notice.close()
}

function startDeleting(condition: Condition, event: MouseEvent) {
  if (!canStartEditing.value && (editing.value !== condition.id || saving.value || deleting.value)) return
  deleteTrigger = event.currentTarget instanceof HTMLElement ? event.currentTarget : null
  deleteError.value = ''
  saveStatus.value = ''
  deleting.value = condition.id
  void nextTick(() => panel.value?.querySelector<HTMLButtonElement>('.condition-confirm-cancel')?.focus())
}

function endDeleting(redirect?: number) {
  const trigger = deleteTrigger
  deleteTrigger = null
  deleteError.value = ''
  deleting.value = null
  void nextTick(() => {
    const adjacent =
      redirect == null
        ? null
        : panel.value?.querySelector<HTMLButtonElement>(`[data-condition-order="${redirect}"]`)
    const target = trigger?.isConnected
      ? trigger
      : (adjacent ?? panel.value?.querySelector<HTMLButtonElement>('.portrait-add'))
    target?.focus({ preventScroll: true })
  })
}

function cancelDeleting() {
  if (saving.value) return
  endDeleting()
  refresh.value++
}

async function deleteCondition(condition: Condition) {
  const { jobId, editToken } = props
  const expectedChangeToken = portrait.value?.changeToken
  if (!expectedChangeToken || saving.value || deleting.value !== condition.id) return
  const index = orderedConditions.value.findIndex(row => row.id === condition.id)
  const neighbor = orderedConditions.value[index + 1] ?? orderedConditions.value[index - 1]
  saving.value = true
  deleteError.value = ''
  try {
    const updated = await jobApi.deletePortraitCondition(jobId, condition.id, expectedChangeToken)
    if (jobId !== props.jobId || editToken !== props.editToken) return
    portrait.value = updated
    editing.value = null
    editTrigger = null
    saveError.value = ''
    endDeleting(neighbor?.sortOrder)
    saveStatus.value = '条件已删除，历史记录已保留。'
    announcePortraitChange(jobId)
    refresh.value++
  } catch (cause) {
    if (jobId === props.jobId && editToken === props.editToken)
      deleteError.value = jobError(cause, '无法删除条件。')
  } finally {
    saving.value = false
  }
}
</script>

<template>
  <section ref="panel" class="job-portrait" :aria-labelledby="id + '-title'" :aria-busy="loading">
    <header class="portrait-header">
      <div class="portrait-heading">
        <h3 :id="id + '-title'">岗位画像</h3>
        <RecordStatus
          v-if="portrait && portrait.state !== 3 && !portrait.refreshing"
          :status="jobPortraitStatuses[portrait.state]"
        />
      </div>
      <div class="portrait-actions">
        <span v-if="portrait?.refreshing" class="portrait-progress" role="status">正在重新提炼…</span>
        <button
          v-if="readError"
          class="register-button"
          type="button"
          :disabled="saving"
          @click="deleting ? cancelDeleting() : cancelEditing()"
        >
          重新读取
        </button>
        <button
          v-else-if="canRequest && !editing && !deleting"
          class="register-button"
          type="button"
          :disabled="submitting"
          @click="requestPortrait"
        >
          {{ requestLabel }}
        </button>
        <RouterLink
          v-if="route.name !== 'recommendations' && recruiting && ready && !editing && !deleting"
          class="portrait-recommendations"
          :to="{ name: 'recommendations', query: { job: jobId } }"
          >查看人才推荐</RouterLink
        >
        <button
          v-if="canCalibrate"
          class="register-button portrait-add"
          type="button"
          :disabled="!canStartEditing"
          @click="startEditing('new', $event)"
        >
          <Plus aria-hidden="true" />新增条件
        </button>
      </div>
    </header>

    <template v-if="ready">
      <p
        v-if="readError || requestError || portrait?.failureReason"
        class="portrait-message portrait-error"
        role="alert"
      >
        {{ readError || requestError || portrait?.failureReason }}
      </p>
      <p v-if="saveStatus" class="portrait-save-status" role="status">{{ saveStatus }}</p>
      <aside v-if="portrait?.calibrationNotices?.length" class="portrait-notices" aria-label="画像校准提示">
        <strong>画像校准提示</strong>
        <ul>
          <li v-for="(notice, index) in portrait.calibrationNotices" :key="index">
            {{ notice.message }}
            <span v-if="notice.lines.length">原文第 {{ notice.lines.join('、') }} 行</span>
            <RecordLink
              v-if="notice.requirementId && !editing && !deleting"
              :to="{
                name: 'jobs',
                query: {
                  ...(route.name === 'jobs' ? route.query : {}),
                  id: jobId,
                  tab: 'portrait',
                  requirement: notice.requirementId,
                },
              }"
            >
              定位条件
            </RecordLink>
          </li>
        </ul>
      </aside>
      <p v-if="linkedRequirement && !linkedConditionPresent" class="portrait-message" role="status">
        {{
          linkedConditionInDetails
            ? '该条目不属于三层推荐条件，可在岗位详情或字段证据查看。'
            : '该条件未在当前版本生效。'
        }}
      </p>
      <JobScorePolicy
        v-if="portrait?.scorePolicy && portrait.changeToken"
        :key="portrait.changeToken + '/' + portrait.scorePolicy.version"
        :policy="portrait.scorePolicy"
        :token="portrait.changeToken"
        :migration="portrait.migrationReview"
        :available="canCalibrate && !editing && !deleting && !submitting && !portrait.refreshing"
        :busy="saving"
        :editing="editing === 'scores'"
        :error="editing === 'scores' || portrait.migrationReview ? saveError : ''"
        @edit="editPolicy"
        @save="savePolicy"
        @migrate="savePolicy"
        @cancel="cancelEditing"
      />
      <div v-if="editing === 'new' && canCalibrate" class="portrait-new-editor">
        <JobPortraitConditionEditor
          :types="editableTypes"
          :definitions="portrait?.factDefinitions"
          :saving="saving"
          :error="saveError"
          @cancel="cancelEditing"
          @save="saveCondition"
        />
      </div>
      <div class="portrait-groups">
        <section
          v-for="block in blocks"
          :key="block.key"
          class="portrait-stage"
          :data-stage="block.key"
          :data-policy="block.key"
          :aria-labelledby="id + '-' + block.key"
        >
          <header class="stage-header">
            <div class="stage-heading">
              <h4 :id="id + '-' + block.key">{{ block.title }}</h4>
              <span class="policy-badge"
                >{{ block.key === 'hard' ? '已设置' : '岗位条件' }}
                <strong>{{ block.total }}</strong> 项</span
              >
            </div>
          </header>
          <div class="stage-part">
            <JobOccupationalTarget
              v-if="block.key === 'preferred' && experienceTarget"
              :target="experienceTarget"
            />
            <ul v-if="block.rows.length" class="portrait-condition-list">
              <li v-for="row in block.rows" :key="row.key" class="portrait-condition" :data-kind="row.kind">
                <span class="condition-kind">{{ row.label }}</span>
                <div
                  class="condition-entries"
                  :class="{
                    'condition-set': row.conditions.filter(item => !item.educationAllowance).length > 1,
                  }"
                >
                  <span v-if="!row.conditions.length && !row.sharedWith?.length" class="unrestricted"
                    >不限</span
                  >
                  <span v-for="kind in row.sharedWith" :key="kind" class="condition-qualifier"
                    >见「{{ fixedLabels[kind] }}」组合条件</span
                  >
                  <div
                    v-for="condition in row.conditions"
                    :key="condition.id"
                    class="condition-entry"
                    :class="{
                      'condition-entry-active': editing === condition.id || deleting === condition.id,
                      'condition-context': condition.educationAllowance,
                      'linked-condition':
                        linkedRequirement &&
                        (condition.id === linkedRequirement ||
                          condition.rule?.terms.some(term => term.termId === linkedRequirement)),
                    }"
                  >
                    <JobPortraitConditionEditor
                      v-if="editing === condition.id && canCalibrate"
                      class="condition-editor"
                      :condition="condition"
                      :field-label="row.label"
                      :types="editableTypes"
                      :definitions="portrait?.factDefinitions"
                      :saving="saving"
                      :deleting="deleting === condition.id"
                      :error="saveError"
                      @cancel="cancelEditing"
                      @save="saveCondition"
                      @remove="startDeleting(condition, $event)"
                    />
                    <div v-else class="condition-main">
                      <div class="condition-value">
                        <button
                          v-if="canEditCondition(condition)"
                          class="condition-anchor condition-select"
                          type="button"
                          :disabled="!canStartEditing"
                          :data-condition-order="condition.sortOrder"
                          :data-requirement-id="condition.id"
                          :aria-label="`编辑 ${row.label} ${condition.label}`"
                          @click="startEditing(condition.id, $event)"
                        >
                          <span>{{
                            condition.educationAllowance
                              ? `（${condition.label}）`
                              : conditionLabel(condition)
                          }}</span>
                          <EditPen class="condition-edit" aria-hidden="true" />
                        </button>
                        <template v-else>
                          <span class="condition-anchor" :data-requirement-id="condition.id" tabindex="-1">{{
                            conditionLabel(condition)
                          }}</span>
                          <button
                            v-if="canCalibrate && !isJobDeclaration(condition)"
                            class="condition-delete"
                            type="button"
                            :disabled="!canStartEditing"
                            :data-condition-order="condition.sortOrder"
                            :aria-label="`删除 ${row.label} ${condition.label}`"
                            @click="startDeleting(condition, $event)"
                          >
                            <Delete class="condition-edit" aria-hidden="true" />
                          </button>
                        </template>
                        <b v-if="pointByCondition.has(condition.id)" class="condition-points"
                          >{{ pointByCondition.get(condition.id) }} 分</b
                        >
                        <small v-else-if="condition.ruleSpec">{{
                          condition.ruleSpec.purpose === 'recall' ? '仅召回' : '仅核实'
                        }}</small>
                        <small v-if="condition.projectRequirement" class="condition-qualifier"
                          >项目公共要求</small
                        >
                        <small v-if="condition.policy?.unknownPolicy === 'allow'" class="condition-qualifier"
                          >信息未知可通过</small
                        >
                        <small
                          v-else-if="condition.policy?.unknownPolicy === 'verify_ongoing'"
                          class="condition-qualifier"
                          >在职期间工龄可能达标时保留待核实</small
                        >
                        <small
                          v-else-if="block.key === 'hard' && row.kind === 'current_location'"
                          class="condition-qualifier"
                          >任一匹配即可</small
                        >
                      </div>
                      <details v-if="condition.recallMethods?.length" class="condition-methods">
                        <summary>
                          {{ condition.recallMethods.join(' · ') }} · {{ condition.coverageStatus }}
                        </summary>
                        <p>{{ condition.ruleSpec?.evidenceRequirement || condition.label }}</p>
                        <p v-if="condition.ruleSpec?.phrases?.length">
                          查询词组 · {{ condition.ruleSpec.phrases.join('、') }}
                        </p>
                        <p v-if="condition.ruleSpec?.experienceQuery">
                          经历语义 · {{ condition.ruleSpec.experienceQuery }}
                        </p>
                        <p v-if="condition.ruleSpec?.sameRecord">须在同一条记录核实</p>
                      </details>
                      <div v-if="condition.rule" class="condition-group">
                        <span class="condition-operator"
                          >{{ condition.rule.operator === 'all' ? '全部满足' : '任一满足'
                          }}{{ condition.rule.sameExperience ? ' · 同段经历' : '' }}</span
                        >
                        <ul class="condition-terms">
                          <li
                            v-for="(term, index) in condition.rule.terms"
                            :key="term.termId || index"
                            :data-requirement-id="term.termId"
                            tabindex="-1"
                            class="condition-anchor"
                          >
                            {{ valueLabel(term) }}
                            <small v-if="yearThreshold(term)" class="condition-qualifier">{{
                              yearThreshold(term)
                            }}</small>
                            <small v-if="term.maxSoft" class="condition-qualifier">工龄上限仅提示</small>
                            <small v-if="term.recencyMonths" class="condition-qualifier"
                              >近 {{ term.recencyMonths }} 个月</small
                            >
                            <small v-if="term.minProficiencyCode" class="condition-qualifier"
                              >最低熟练度 {{ proficiencyLevels[term.minProficiencyCode] }}</small
                            >
                          </li>
                        </ul>
                      </div>
                      <div
                        v-else-if="
                          yearThreshold(condition) ||
                          condition.maxSoft ||
                          condition.recencyMonths ||
                          condition.minProficiencyCode ||
                          condition.experienceGroup
                        "
                        class="condition-meta"
                      >
                        <span v-if="yearThreshold(condition)" class="condition-qualifier">{{
                          yearThreshold(condition)
                        }}</span>
                        <span v-if="condition.maxSoft" class="condition-qualifier">工龄上限仅提示</span>
                        <span v-if="condition.recencyMonths" class="condition-qualifier"
                          >近 {{ condition.recencyMonths }} 个月</span
                        >
                        <span v-if="condition.minProficiencyCode" class="condition-qualifier"
                          >最低熟练度 {{ proficiencyLevels[condition.minProficiencyCode] }}</span
                        >
                        <span v-if="condition.experienceGroup" class="condition-qualifier"
                          >同段经历 {{ experienceGroups.indexOf(condition.experienceGroup) + 1 }}</span
                        >
                      </div>
                    </div>
                    <div
                      v-if="deleting === condition.id"
                      class="condition-confirm"
                      role="group"
                      :aria-label="`确认删除 ${condition.label}`"
                      @keydown.esc.stop.prevent="cancelDeleting"
                    >
                      <div class="condition-confirm-prompt">
                        <strong>删除此条件？</strong>
                        {{
                          isRequired(condition)
                            ? '删除后，此项不再是推荐门槛。'
                            : '删除后，此项不再显示在当前画像。'
                        }}历史记录保留。
                      </div>
                      <div class="condition-confirm-actions">
                        <button
                          class="register-button condition-confirm-cancel"
                          type="button"
                          :disabled="saving"
                          @click="cancelDeleting"
                        >
                          取消
                        </button>
                        <button
                          class="register-button condition-confirm-delete"
                          type="button"
                          :disabled="saving"
                          @click="deleteCondition(condition)"
                        >
                          {{ saving ? '正在删除…' : '确认删除' }}
                        </button>
                      </div>
                      <p v-if="deleteError" class="condition-confirm-error" role="alert">{{ deleteError }}</p>
                    </div>
                  </div>
                </div>
              </li>
            </ul>
            <p v-else-if="block.key !== 'preferred' || !experienceTarget" class="dimension-empty">
              未设置条件
            </p>
          </div>
        </section>
      </div>
    </template>
    <p v-else-if="loading" class="portrait-message" role="status">正在读取岗位画像…</p>
    <p
      v-else-if="readError || requestError || portrait?.failureReason"
      class="portrait-message portrait-error"
      role="alert"
    >
      {{ readError || requestError || portrait?.failureReason }}
    </p>
    <p v-else-if="legacyUnmigrated" class="portrait-message" role="status">
      该岗位仍保留旧版画像，暂不可用于新版推荐。
    </p>
    <p v-else-if="!recruiting" class="portrait-message">发布岗位后，系统会自动生成岗位画像。</p>
    <p v-else-if="!portrait" class="portrait-message">当前岗位暂无画像。</p>
  </section>
</template>

<style scoped>
.condition-points {
  color: var(--accent);
  white-space: nowrap;
}
.condition-methods {
  color: var(--quiet);
  font-size: var(--font-size-meta);
  overflow-wrap: anywhere;
}
.condition-methods summary {
  cursor: pointer;
}
.condition-methods p {
  margin: 4px 0 4px 12px;
}
.job-portrait {
  --portrait-gutter: clamp(14px, 3.2%, 26px);
  --job-label-width: 8em;
  container: job-portrait / inline-size;
  min-inline-size: 0;
  padding-inline: var(--portrait-gutter);
  background: var(--paper);
  border-radius: 10px;
}
.portrait-notices {
  margin-block: 12px;
  padding: 10px 14px;
  border-inline-start: 3px solid #cd8a32;
  border-radius: 5px;
  background: #fff8ed;
  color: #774919;
  font-size: var(--font-size-meta);
  line-height: var(--line-height-body);
  overflow-wrap: anywhere;
}
.portrait-notices ul {
  margin: 3px 0 0;
  padding-inline-start: 1.35em;
}
.portrait-notices span {
  color: #795a37;
}
.portrait-notices a {
  color: var(--accent);
  margin-inline-start: 6px;
}
.portrait-header,
.portrait-heading,
.portrait-actions,
.stage-heading {
  display: flex;
  flex-wrap: wrap;
  align-items: center;
  gap: 8px 12px;
}
.portrait-header {
  justify-content: space-between;
  padding-block: 15px;
  border-block-end: 1px solid var(--soft-rule);
}
.portrait-heading h3,
.stage-heading h4 {
  margin: 0;
  color: var(--ink);
  font-size: var(--font-size-section);
  font-weight: var(--font-weight-bold);
  line-height: var(--line-height-title);
}
.portrait-heading h3 {
  font-size: var(--font-size-title);
}
.portrait-progress,
.portrait-save-status {
  color: var(--accent);
  font-size: var(--font-size-meta);
}
.portrait-save-status {
  margin: 12px 0 0;
}
.portrait-new-editor {
  margin-block-start: 16px;
}
.portrait-recommendations {
  color: var(--accent);
  font-size: var(--font-size-body);
  font-weight: var(--font-weight-semibold);
  text-decoration: none;
}
.portrait-recommendations:hover,
.portrait-recommendations:focus-visible {
  text-decoration: underline;
}
.portrait-add {
  display: inline-flex;
  align-items: center;
  gap: 4px;
  color: var(--accent);
}
.portrait-add svg,
.condition-edit {
  flex: none;
  inline-size: 14px;
  block-size: 14px;
}
.portrait-stage {
  min-inline-size: 0;
  padding-block: 18px;
}
.portrait-stage + .portrait-stage {
  border-block-start: 1px solid var(--soft-rule);
}
.stage-heading {
  gap: 9px;
}
.stage-heading h4 {
  display: inline-flex;
  align-items: center;
  gap: 8px;
}
.stage-heading h4::before {
  content: '';
  inline-size: 3px;
  block-size: 1em;
  border-radius: 2px;
  background: var(--policy-color);
}
.stage-part {
  margin-block-start: 10px;
  min-inline-size: 0;
}
.stage-part .occupation-target {
  margin-block-end: 8px;
  padding-block: 2px;
}
.policy-badge {
  padding: 2px 7px;
  border-radius: 5px;
  background: color-mix(in srgb, var(--policy-color) 9%, var(--paper));
  color: var(--policy-color);
  font-size: var(--font-size-caption);
  font-weight: var(--font-weight-regular);
}
[data-policy='hard'] {
  --policy-color: var(--candidate-teal);
}
[data-policy='preferred'] {
  --policy-color: var(--candidate-blue);
}
[data-policy='bonus'] {
  --policy-color: var(--candidate-purple);
}
.portrait-condition-list {
  display: grid;
  grid-template-columns: minmax(0, 1fr);
  gap: 4px;
  margin: 0;
  padding: 0;
  list-style: none;
}
.portrait-condition {
  display: grid;
  grid-template-columns: max(var(--job-label-width), 9em) minmax(0, 1fr);
  gap: 3px 10px;
  min-inline-size: 0;
  color: var(--ink);
  overflow-wrap: anywhere;
}
.condition-kind,
.unrestricted {
  color: var(--quiet);
}
.condition-kind {
  font-size: var(--font-size-meta);
  align-self: start;
  display: inline-flex;
  align-items: center;
  min-block-size: 25px;
}
.condition-entries {
  display: flex;
  flex-wrap: wrap;
  align-items: baseline;
  gap: 6px 8px;
  min-inline-size: 0;
}
.condition-entry {
  min-inline-size: 0;
  max-inline-size: 100%;
}
.condition-entry-active {
  flex: 1 0 100%;
}
.condition-main {
  min-inline-size: 0;
}
.condition-value {
  display: flex;
  flex-wrap: wrap;
  gap: 0 5px;
  align-items: center;
  min-block-size: 25px;
  font-size: var(--font-size-body);
  font-weight: var(--font-weight-semibold);
}
.condition-context .condition-anchor,
.unrestricted {
  color: var(--quiet);
  font-weight: var(--font-weight-regular);
}
.unrestricted {
  display: inline-flex;
  align-items: center;
  min-block-size: 25px;
}
.condition-select,
.condition-delete {
  display: inline-flex;
  align-items: center;
  gap: 5px;
  min-block-size: 25px;
  min-inline-size: 0;
  max-inline-size: 100%;
  padding: 0;
  border: 0;
  border-radius: 4px;
  background: transparent;
  color: inherit;
  font: inherit;
  text-align: start;
}
.condition-select span {
  min-inline-size: 0;
  overflow-wrap: anywhere;
}
.condition-set .condition-value > .condition-anchor {
  display: inline-flex;
  align-items: center;
  padding: 3px 9px;
  border-radius: 6px;
  background: color-mix(in srgb, var(--policy-color) 6%, var(--paper));
  color: color-mix(in srgb, var(--policy-color) 65%, var(--ink));
}
.condition-select:disabled,
.condition-delete:disabled {
  opacity: 1;
  cursor: default;
}
.condition-select:hover:not(:disabled),
.condition-select:focus-visible {
  color: var(--accent);
  box-shadow: 0 0 0 3px var(--accent-soft);
  background: var(--accent-soft);
}
.condition-edit {
  color: var(--accent);
}
.condition-delete {
  justify-content: center;
  min-inline-size: 25px;
}
.condition-delete .condition-edit {
  color: var(--candidate-red);
}
.condition-delete:hover {
  background: color-mix(in srgb, var(--candidate-red) 9%, var(--paper));
}
@media (hover: hover) {
  .condition-set .condition-select .condition-edit {
    display: none;
  }
  .condition-select:not(:hover, :focus-visible) .condition-edit,
  .condition-value:not(:hover, :focus-within) .condition-delete {
    opacity: 0;
  }
}
.condition-meta,
.condition-group,
.condition-terms {
  display: flex;
  flex-wrap: wrap;
  align-items: baseline;
  gap: 3px 8px;
}
.condition-group {
  margin-block: 3px 6px;
}
.condition-terms {
  flex: 1 1 12em;
  margin: 0;
  padding: 0;
  list-style: none;
  gap: 4px;
  color: var(--quiet);
}
.condition-terms li:not(:last-child)::after {
  content: '、';
}
.condition-terms .condition-qualifier {
  margin-inline-start: 4px;
}
.condition-qualifier,
.condition-operator,
.dimension-empty {
  font-size: var(--font-size-meta);
  color: var(--quiet);
  font-weight: var(--font-weight-regular);
}
.condition-operator {
  color: var(--policy-color);
}
.condition-unverified {
  font-size: var(--font-size-caption);
}
.dimension-empty {
  margin: 0;
}
.linked-condition {
  background: var(--accent-soft);
}
.condition-anchor:focus-visible {
  outline: 2px solid var(--focus);
  outline-offset: 2px;
}
.portrait-condition:has(.condition-entry-active) {
  grid-template-columns: minmax(0, 1fr);
}
.portrait-condition:has(.condition-entry-active) > .condition-kind {
  color: var(--accent);
  font-weight: var(--font-weight-semibold);
}
.condition-confirm {
  display: flex;
  flex-wrap: wrap;
  gap: 8px 12px;
  align-items: center;
  margin-block-start: 6px;
  padding: 10px 12px;
  border-radius: 6px;
  background: color-mix(in srgb, var(--candidate-red) 6%, var(--paper));
}
.condition-confirm-prompt {
  flex: 1 1 12rem;
  font-size: var(--font-size-body);
  color: var(--ink);
}
.condition-confirm-actions {
  display: flex;
  flex-wrap: wrap;
  gap: 6px;
}
.condition-confirm-delete,
.condition-confirm-error {
  color: var(--candidate-red);
}
.condition-confirm-error {
  margin: 0;
  flex: 1 0 100%;
}
.portrait-message {
  margin: 0;
  padding-block: 18px;
  color: var(--quiet);
  font-size: var(--font-size-body);
  overflow-wrap: anywhere;
}
.portrait-error {
  color: var(--candidate-red);
}
@container job-portrait (max-width: 40rem) {
  .stage-part {
    --job-label-width: 6.5em;
  }
  .condition-entries {
    gap: 4px 8px;
  }
  .condition-value,
  .condition-select,
  .condition-delete {
    min-block-size: 30px;
  }
  .condition-kind,
  .unrestricted {
    min-block-size: 30px;
  }
  .condition-terms {
    flex-basis: 100%;
  }
  .stage-part .occupation-target {
    margin-block-end: 6px;
  }
}
</style>
