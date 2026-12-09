<script setup lang="ts">
import { Delete, Document, EditPen } from '@element-plus/icons-vue'
import { computed, nextTick, ref, useId, useTemplateRef, watch } from 'vue'
import { useRoute } from 'vue-router'
import { jobApi, jobError, jobPortraitStatuses, type JobPortrait, type JobPortraitCondition as Condition, type JobPortraitEdit } from '../../api/jobs'
import RecordStatus from '../../components/management/RecordStatus.vue'
import { portraitFieldLabel } from '../../domain/sharedPortrait'
import JobPortraitConditionEditor from './JobPortraitConditionEditor.vue'

const props = defineProps<{ jobId: string; archiveConfirmed: boolean; editToken: number; recruiting: boolean }>()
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
let editTrigger: HTMLElement | null = null
const linkedRequirement = computed(() => typeof route.query.requirement === 'string' ? route.query.requirement : '')

const policyLabels = {
  hard: '硬性条件', preferred: '优先条件', bonus: '加分项',
} as const
type Policy = keyof typeof policyLabels
const policyOrder: Policy[] = ['hard', 'preferred', 'bonus']
const policyDescriptions: Record<Policy, string> = {
  hard: '全部满足才能进入推荐列表。',
  preferred: '硬性条件全部通过后，优先比较这些命中项。',
  bonus: '优先条件之后，再比较这些加分项。',
}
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
const appliedConditions = computed(() => activeConditions.value.filter(
  condition => isRequired(condition) || condition.useRank,
))
const educationPolicy = computed(() => policyOrder.find(
  policy => appliedConditions.value.some(
    condition => condition.kind === 'education' && !condition.rule && policyFor(condition) === policy,
  ),
))
const visibleConditions = computed(() => activeConditions.value.filter(
  condition => isRequired(condition) || condition.useRank || (condition.educationAllowance && educationPolicy.value),
))
const conditionTypes = computed(() => (portrait.value?.dimensions ?? []).flatMap(dimension => dimension.types))
const typeLabels = computed(() => new Map(conditionTypes.value.map(type => [type.kind, type.label])))

function fieldLabel(condition: Pick<Condition, 'kind' | 'facetName' | 'facetCode'>) {
  return portraitFieldLabel(condition) || typeLabels.value.get(condition.kind) || '条件'
}
const legacyUnmigrated = computed(() =>
  portrait.value?.state === 3 && portrait.value.facetVersion === null && !conditions.value.length,
)

function isRequired(condition: Condition) {
  return condition.tier === 'hard' && condition.basis === 'explicit'
    && condition.kind !== 'risk' && !condition.educationAllowance
}

function policyFor(condition: Condition): Policy {
  if (condition.educationAllowance) return educationPolicy.value ?? 'hard'
  if (isRequired(condition)) return 'hard'
  return condition.tier === 'preferred' ? 'preferred' : 'bonus'
}

function canEditCondition(condition: Condition) {
  if (!canCalibrate.value || ['candidate_stage', 'risk', 'work_schedule'].includes(condition.kind)) return false
  return condition.educationAllowance || condition.use !== 'review' || condition.canConvert === true
}

type FieldRow = { key: string; label: string; kind: Condition['kind']; conditions: Condition[] }
function groupFields(entries: Condition[]): FieldRow[] {
  const rows = new Map<string, FieldRow>()
  for (const condition of entries) {
    // A compound or same-experience rule remains a distinct unit. Reusing the
    // field label for independent simple values does not change how they match.
    const separate = condition.rule || condition.experienceGroup
    const education = !separate && (condition.kind === 'education' || condition.educationAllowance)
    const label = education ? '学历' : condition.rule ? '组合条件' : fieldLabel(condition)
    const key = education ? 'education' : separate ? condition.id : `${condition.kind}:${condition.facetCode ?? ''}:${label}`
    const row = rows.get(key)
    if (row) row.conditions.push(condition)
    else rows.set(key, { key, label, kind: education ? 'education' : condition.kind, conditions: [condition] })
  }
  return [...rows.values()]
}
const orderedConditions = computed(() => [...visibleConditions.value]
  .sort((a, b) => Number(Boolean(a.educationAllowance)) - Number(Boolean(b.educationAllowance))
    || (b.priority ?? 2) - (a.priority ?? 2) || a.sortOrder - b.sortOrder))
const blocks = computed(() => policyOrder.map(key => {
  const entries = orderedConditions.value.filter(condition => policyFor(condition) === key)
  const counted = entries.filter(condition => key === 'hard' ? isRequired(condition) : condition.useRank)
  const total = new Set(counted.map(condition =>
    key !== 'hard' && condition.experienceGroup
      ? `experience:${condition.experienceGroup}` : `condition:${condition.id}`
  )).size
  return { key, title: policyLabels[key], total, description: policyDescriptions[key], rows: groupFields(entries) }
}))
const experienceGroups = computed(() => Array.from(new Set(
  visibleConditions.value.flatMap(condition => condition.experienceGroup ? [condition.experienceGroup] : []),
)))
const ready = computed(() => Boolean(portrait.value?.changeToken) && !legacyUnmigrated.value)
function isLinked(condition: Condition) {
  return condition.id === linkedRequirement.value || condition.rule?.terms.some(term => term.termId === linkedRequirement.value)
}
const linkedConditionPresent = computed(() => visibleConditions.value.some(isLinked))
const linkedConditionInDetails = computed(() => activeConditions.value.some(isLinked))
watch([linkedRequirement, ready, linkedConditionPresent], async ([requirement, isReady, present]) => {
  if (!requirement || !isReady || !present) return
  await nextTick()
  const target = Array.from(panel.value?.querySelectorAll<HTMLElement>('[data-requirement-id]') ?? [])
    .find(node => node.dataset.requirementId === requirement)
  if (!target) return
  target.scrollIntoView({ block: 'nearest' })
  target.focus({ preventScroll: true })
})
const canCalibrate = computed(() => ready.value && props.recruiting)
const canStartEditing = computed(() => canCalibrate.value && editing.value === null && deleting.value === null && !saving.value && !submitting.value && !portrait.value?.refreshing)
const canRequest = computed(() => props.recruiting && props.archiveConfirmed && !loading.value && !readError.value && !legacyUnmigrated.value
  && !portrait.value?.refreshing
  && (!portrait.value || portrait.value.state === 4 || portrait.value.refreshAvailable))
const requestLabel = computed(() => {
  if (submitting.value) return '正在提交…'
  if (portrait.value?.state === 4) return '重试生成'
  return ready.value ? '重新提取' : '生成岗位画像'
})

watch(() => [props.jobId, props.archiveConfirmed, props.editToken, props.recruiting, refresh.value] as const, ([jobId, confirmed, editToken, recruiting], previous, onCleanup) => {
  const controller = new AbortController()
  let timer: ReturnType<typeof setTimeout> | undefined
  onCleanup(() => { controller.abort(); clearTimeout(timer) })
  readError.value = ''
  requestError.value = ''
  if (!previous || previous[0] !== jobId || previous[1] !== confirmed || previous[2] !== editToken || previous[3] !== recruiting) {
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
      if (!(editing.value || deleting.value) || portrait.value?.changeToken === current?.changeToken) portrait.value = current
      if (current?.refreshing || current?.state === 1 || current?.state === 2) timer = setTimeout(() => void load(), 2500)
    } catch (cause) {
      if (!controller.signal.aborted) readError.value = jobError(cause, '无法读取岗位画像。')
    } finally {
      if (!controller.signal.aborted) loading.value = false
    }
  }
  void load()
}, { immediate: true })

async function requestPortrait() {
  const { jobId, editToken } = props
  submitting.value = true
  requestError.value = ''
  try {
    await jobApi.requestPortrait(jobId)
    if (jobId === props.jobId && editToken === props.editToken) refresh.value++
  } catch (cause) {
    if (jobId === props.jobId && editToken === props.editToken) requestError.value = jobError(cause, '无法提交岗位画像。')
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
    const replacement = sortOrder == null ? null : panel.value?.querySelector<HTMLButtonElement>(
      `button[data-condition-order="${sortOrder}"]`,
    )
    const target = trigger?.isConnected ? trigger : replacement ?? panel.value?.querySelector<HTMLButtonElement>('.portrait-add')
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
    saveStatus.value = updated.changeToken === expectedChangeToken ? '条件未变更。'
      : '岗位画像已生效。'
    if (updated.changeToken !== expectedChangeToken) announcePortraitChange(jobId)
    refresh.value++
  } catch (cause) {
    if (jobId === props.jobId && editToken === props.editToken) saveError.value = jobError(cause, '无法保存岗位画像。')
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
  if (!canStartEditing.value) return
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
    const adjacent = redirect == null ? null : panel.value?.querySelector<HTMLButtonElement>(
      `button[data-condition-delete-order="${redirect}"]`,
    )
    const target = trigger?.isConnected ? trigger : adjacent ?? panel.value?.querySelector<HTMLButtonElement>('.portrait-add')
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
    endDeleting(neighbor?.sortOrder)
    saveStatus.value = '条件已删除，历史记录已保留。'
    announcePortraitChange(jobId)
    refresh.value++
  } catch (cause) {
    if (jobId === props.jobId && editToken === props.editToken) deleteError.value = jobError(cause, '无法删除条件。')
  } finally {
    saving.value = false
  }
}
</script>

<template>
  <section ref="panel" class="job-portrait" :aria-labelledby="id + '-title'" :aria-busy="loading">
    <header class="portrait-header">
      <div class="portrait-identity">
        <Document class="portrait-icon" aria-hidden="true" />
        <div class="portrait-heading">
          <h3 :id="id + '-title'">岗位画像</h3>
          <span v-if="ready" class="portrait-kicker">按推荐流程查看条件</span>
          <RecordStatus v-if="portrait && portrait.state !== 3 && !portrait.refreshing" :status="jobPortraitStatuses[portrait.state]" />
        </div>
      </div>
      <div class="portrait-actions">
        <span v-if="portrait?.refreshing" class="portrait-progress" role="status">正在重新提炼…</span>
        <button v-if="readError" class="register-button" type="button" :disabled="saving" @click="deleting ? cancelDeleting() : cancelEditing()">重新读取</button>
        <button v-else-if="canRequest && !editing && !deleting" class="register-button" type="button" :disabled="submitting" @click="requestPortrait">
          {{ requestLabel }}
        </button>
        <button v-if="canCalibrate" class="register-button portrait-add" type="button" :disabled="!canStartEditing" @click="startEditing('new', $event)">新增条件</button>
      </div>
    </header>

    <template v-if="ready">
      <p v-if="readError || requestError || portrait?.failureReason" class="portrait-message portrait-error" role="alert">
        {{ readError || requestError || portrait?.failureReason }}
      </p>
      <p v-if="saveStatus" class="portrait-save-status" role="status">{{ saveStatus }}</p>
      <p v-if="linkedRequirement && !linkedConditionPresent" class="portrait-message" role="status">
        {{ linkedConditionInDetails ? '该条目不属于三层推荐条件，可在岗位详情或字段证据查看。' : '该条件未在当前版本生效。' }}
      </p>
      <ul class="portrait-policy-summary" aria-label="画像条件概览">
        <li v-for="block in blocks" :key="block.key" class="policy-badge" :data-policy="block.key">{{ block.title }} <strong>{{ block.total }}</strong></li>
      </ul>
      <div v-if="editing === 'new' && canCalibrate" class="portrait-new-editor">
        <JobPortraitConditionEditor :types="conditionTypes" :saving="saving" :error="saveError" @cancel="cancelEditing" @save="saveCondition" />
      </div>
      <div class="portrait-groups">
        <section v-for="(block, index) in blocks" :key="block.key" class="portrait-stage" :data-stage="block.key" :data-policy="block.key" :aria-labelledby="id + '-' + block.key">
          <header class="stage-header">
            <span class="stage-number" aria-hidden="true">{{ index + 1 }}</span>
            <div>
              <h4 :id="id + '-' + block.key">{{ block.title }}</h4>
              <p>{{ block.description }}</p>
            </div>
          </header>
          <div class="stage-part">
            <ul v-if="block.rows.length" class="portrait-condition-list">
              <li v-for="row in block.rows" :key="row.key" class="portrait-condition" :data-kind="row.kind">
                <span class="condition-kind">{{ row.label }}</span>
                <div class="condition-entries" :class="{ 'condition-entries-multi': row.conditions.length > 1 }">
                  <div v-for="condition in row.conditions" :key="condition.id" class="condition-entry"
                    :class="{
                      'condition-entry-active': editing === condition.id || deleting === condition.id,
                      'condition-context': condition.educationAllowance,
                      'linked-condition': linkedRequirement && (condition.id === linkedRequirement || condition.rule?.terms.some(term => term.termId === linkedRequirement)) }">
                    <JobPortraitConditionEditor v-if="editing === condition.id && canCalibrate"
                      class="condition-editor" :condition="condition" :field-label="row.label"
                      :types="conditionTypes"
                      :saving="saving" :error="saveError" @cancel="cancelEditing" @save="saveCondition" />
                    <div v-else class="condition-main">
                      <div class="condition-value">
                        <span class="condition-anchor" :data-requirement-id="condition.id" tabindex="-1">
                          {{ condition.educationAllowance ? `（${condition.label}）` : condition.rule ? condition.label : valueLabel(condition) }}
                        </span>
                        <button v-if="canEditCondition(condition)" class="condition-select" type="button"
                          :disabled="!canStartEditing" :data-condition-order="condition.sortOrder"
                          :aria-label="`编辑 ${row.label} ${condition.label}`"
                          @click="startEditing(condition.id, $event)">
                          <EditPen class="condition-edit" aria-hidden="true" /> 编辑
                        </button>
                        <button v-if="canCalibrate" class="condition-select condition-delete" type="button"
                          :disabled="!canStartEditing" :data-condition-delete-order="condition.sortOrder"
                          :aria-label="`删除 ${row.label} ${condition.label}`" @click="startDeleting(condition, $event)">
                          <Delete class="condition-edit" aria-hidden="true" /> 删除
                        </button>
                        <small v-if="isRequired(condition) && !condition.useGate" class="condition-qualifier condition-unverified">无法自动确认时不推荐</small>
                      </div>
                      <template v-if="condition.rule">
                        <span class="condition-operator">{{ condition.rule.operator === 'all' ? '全部满足' : '任一满足' }}{{ condition.rule.sameExperience ? ' · 同段经历' : '' }}</span>
                        <ul class="condition-terms">
                          <li v-for="(term, index) in condition.rule.terms" :key="term.termId || index" :data-requirement-id="term.termId" tabindex="-1" class="condition-anchor">
                            <span class="term-field">{{ fieldLabel(term) }}</span> {{ valueLabel(term) }}
                            <small v-if="yearThreshold(term)" class="condition-qualifier">{{ yearThreshold(term) }}</small>
                            <small v-if="term.maxSoft" class="condition-qualifier">工龄上限仅提示</small>
                            <small v-if="term.recencyMonths" class="condition-qualifier">近 {{ term.recencyMonths }} 个月</small>
                            <small v-if="term.minProficiencyCode" class="condition-qualifier">最低熟练度 {{ proficiencyLevels[term.minProficiencyCode] }}</small>
                          </li>
                        </ul>
                      </template>
                      <div v-else-if="yearThreshold(condition) || condition.maxSoft || condition.recencyMonths || condition.minProficiencyCode || condition.experienceGroup"
                        class="condition-meta">
                        <span v-if="yearThreshold(condition)" class="condition-qualifier">{{ yearThreshold(condition) }}</span>
                        <span v-if="condition.maxSoft" class="condition-qualifier">工龄上限仅提示</span>
                        <span v-if="condition.recencyMonths" class="condition-qualifier">近 {{ condition.recencyMonths }} 个月</span>
                        <span v-if="condition.minProficiencyCode" class="condition-qualifier">最低熟练度 {{ proficiencyLevels[condition.minProficiencyCode] }}</span>
                        <span v-if="condition.experienceGroup" class="condition-qualifier">同段经历 {{ experienceGroups.indexOf(condition.experienceGroup) + 1 }}</span>
                      </div>
                    </div>
                    <div v-if="deleting === condition.id" class="condition-confirm" role="group" :aria-label="`确认删除 ${condition.label}`"
                      @keydown.esc.stop.prevent="cancelDeleting">
                      <div class="condition-confirm-prompt">
                        <strong>删除此条件？</strong>
                        {{ isRequired(condition) ? '删除后，此项不再是推荐门槛。' : '删除后，此项不再显示在当前画像。' }}历史记录保留。
                      </div>
                      <div class="condition-confirm-actions">
                        <button class="register-button condition-confirm-cancel" type="button" :disabled="saving" @click="cancelDeleting">取消</button>
                        <button class="register-button condition-confirm-delete" type="button" :disabled="saving" @click="deleteCondition(condition)">
                          {{ saving ? '正在删除…' : '确认删除' }}
                        </button>
                      </div>
                      <p v-if="deleteError" class="condition-confirm-error" role="alert">{{ deleteError }}</p>
                    </div>
                  </div>
                </div>
              </li>
            </ul>
            <p v-else class="dimension-empty">未设置条件</p>
          </div>
        </section>
      </div>
    </template>
    <p v-else-if="loading" class="portrait-message" role="status">正在读取岗位画像…</p>
    <p v-else-if="readError || requestError || portrait?.failureReason" class="portrait-message portrait-error" role="alert">
      {{ readError || requestError || portrait?.failureReason }}
    </p>
    <p v-else-if="legacyUnmigrated" class="portrait-message" role="status">该岗位仍保留旧版画像，暂不可用于新版推荐。</p>
    <p v-else-if="!recruiting" class="portrait-message">发布岗位后，系统会自动生成岗位画像。</p>
    <p v-else-if="!portrait" class="portrait-message">当前岗位暂无画像。</p>
  </section>
</template>

<style scoped>
.job-portrait {
  --portrait-gutter: clamp(14px, 5%, 22px);
  container: job-portrait / inline-size;
  min-inline-size: 0;
  background: var(--paper);
  border: 1px solid color-mix(in srgb, var(--candidate-teal) 20%, var(--rule));
  border-radius: 12px;
}
.portrait-header, .portrait-heading, .portrait-actions {
  display: flex;
  flex-wrap: wrap;
  align-items: center;
}
.portrait-header {
  justify-content: space-between;
  gap: 8px 16px;
  padding: 14px var(--portrait-gutter);
  border-radius: 11px 11px 0 0;
  background: linear-gradient(color-mix(in srgb, var(--candidate-teal) 9%, var(--paper)), var(--paper));
}
.portrait-identity { display: flex; align-items: center; gap: 10px; min-inline-size: 0; }
.portrait-icon {
  flex: none;
  box-sizing: border-box;
  inline-size: 34px;
  block-size: 34px;
  padding: 8px;
  border-radius: 8px;
  background: color-mix(in srgb, var(--candidate-teal) 12%, var(--paper));
  color: var(--candidate-teal);
}
.portrait-heading { gap: 8px 12px; }
.portrait-heading h3 {
  margin: 0;
  color: var(--ink);
  font-size: var(--font-size-title);
  font-weight: var(--font-weight-bold);
  line-height: var(--line-height-title);
}
.portrait-actions { gap: 8px 12px; }
.portrait-progress { color: var(--accent); font-size: var(--font-size-meta); }
.portrait-save-status { margin: 4px var(--portrait-gutter) 12px; color: var(--accent); font-size: var(--font-size-meta); }
.portrait-new-editor { margin: 0 var(--portrait-gutter) 16px; }
.portrait-kicker { color: var(--quiet); font-size: var(--font-size-meta); }
.portrait-policy-summary {
  display: flex;
  flex-wrap: wrap;
  gap: 6px;
  margin: 0 var(--portrait-gutter) 14px;
  padding: 0;
  list-style: none;
}
.portrait-groups { display: grid; gap: 12px; padding: 0 var(--portrait-gutter) 16px; }
.portrait-stage {
  min-inline-size: 0;
  padding: 12px 14px;
  border: 1px solid var(--soft-rule);
  border-radius: 8px;
}
.portrait-stage[data-stage='hard'] { border-color: color-mix(in srgb, var(--candidate-teal) 35%, var(--soft-rule)); }
.stage-header { display: flex; align-items: flex-start; gap: 9px; }
.stage-number {
  flex: none;
  display: grid;
  place-items: center;
  inline-size: 23px;
  block-size: 23px;
  border-radius: 50%;
  color: var(--policy-color);
  background: color-mix(in srgb, var(--policy-color) 12%, var(--paper));
  font-size: var(--font-size-meta);
  font-weight: var(--font-weight-bold);
}
.stage-header h4 {
  margin: 0;
  color: var(--ink);
  font-size: var(--font-size-section);
  font-weight: var(--font-weight-bold);
  line-height: var(--line-height-title);
}
.stage-header p {
  margin: 3px 0 0;
  color: var(--quiet);
  font-size: var(--font-size-meta);
}
.stage-part { margin-block-start: 9px; min-inline-size: 0; }
.condition-entries { display: flex; flex-wrap: wrap; align-items: flex-start; gap: 5px 7px; min-inline-size: 0; }
.condition-entry { min-inline-size: 0; max-inline-size: 100%; }
.condition-entries-multi > .condition-entry:not(.condition-entry-active) {
  padding: 2px 6px;
  border: 1px solid var(--soft-rule);
  border-radius: 6px;
}
.condition-entries-multi > .condition-context:not(.condition-entry-active) { border: 0; }
.condition-context .condition-anchor { color: var(--quiet); font-weight: var(--font-weight-regular); }
.condition-entry-active { flex: 1 0 100%; }
.condition-confirm {
  display: flex; flex-wrap: wrap; gap: 6px 12px; align-items: center;
  margin-block-start: 5px; padding: 8px 10px;
  border: 1px solid color-mix(in srgb, var(--candidate-orange) 38%, var(--rule));
  border-radius: 6px; background: color-mix(in srgb, var(--candidate-orange) 5%, var(--paper));
}
.condition-confirm-prompt { flex: 1 1 12rem; font-size: var(--font-size-meta); color: var(--ink); }
.condition-confirm-actions { display: flex; flex-wrap: wrap; gap: 6px; }
.condition-confirm-delete, .condition-delete, .condition-confirm-error { color: var(--candidate-orange); }
.condition-confirm-error { margin: 0; flex: 1 0 100%; font-size: var(--font-size-meta); }
.portrait-condition-list { margin: 0; padding: 0; list-style: none; }
.portrait-condition {
  display: grid;
  grid-template-columns: minmax(4em, 8em) minmax(0, 1fr);
  gap: 5px 9px;
  min-inline-size: 0;
  padding-block: 7px;
  border-block-start: 1px solid var(--soft-rule);
  color: var(--ink);
  overflow-wrap: anywhere;
}
.portrait-condition:last-child { padding-block-end: 0; }
.condition-main { min-inline-size: 0; }
.condition-value { display: flex; flex-wrap: wrap; gap: 4px 8px; align-items: baseline; font-size: var(--font-size-body); font-weight: var(--font-weight-semibold); }
.condition-kind { color: var(--quiet); font-size: var(--font-size-meta); align-self: baseline; }
.condition-select {
  display: inline-flex; align-items: center; gap: 4px; padding: 2px 6px; border: 0; border-radius: 4px;
  background: transparent; color: var(--accent); font-size: var(--font-size-meta); font-weight: var(--font-weight-medium);
}
.condition-select:hover:not(:disabled) { background: var(--accent-soft); }
.condition-select:disabled { color: var(--quiet); }
.condition-select.condition-delete:hover:not(:disabled) { background: color-mix(in srgb, var(--candidate-orange) 10%, var(--paper)); }
.condition-edit { inline-size: 13px; block-size: 13px; }
@container job-portrait (max-width: 440px) {
  .portrait-condition:has(.condition-entry-active) { grid-template-columns: minmax(0, 1fr); }
}
.condition-meta { display: flex; flex-wrap: wrap; gap: 3px 8px; margin-block-start: 2px; }
.condition-qualifier, .condition-operator, .term-field, .dimension-empty {
  font-size: var(--font-size-caption); color: var(--quiet); font-weight: var(--font-weight-regular);
}
.condition-operator { display: block; margin-block: 3px; }
.condition-terms { margin: 0; padding-inline-start: 1.15em; font-size: var(--font-size-body); }
.condition-terms .condition-qualifier { margin-inline-start: 5px; }
.dimension-empty { margin: 0; }
.policy-badge {
  align-self: baseline;
  flex: none;
  padding: 1px 6px;
  border-radius: 4px;
  background: color-mix(in srgb, var(--policy-color, var(--quiet)) 10%, var(--paper));
  color: var(--policy-color, var(--quiet));
  font-size: var(--font-size-caption);
  font-weight: var(--font-weight-regular);
}
[data-policy='hard'] { --policy-color: var(--candidate-teal); }
[data-policy='preferred'] { --policy-color: var(--candidate-green); }
[data-policy='bonus'] { --policy-color: var(--candidate-blue); }
.condition-unverified { color: var(--candidate-orange); }
.linked-condition { background: var(--accent-soft); }
.condition-anchor:focus-visible { outline: 2px solid var(--focus); outline-offset: 2px; }
.portrait-message {
  margin: 0 var(--portrait-gutter);
  padding: 18px 0 24px;
  border-block-start: 1px solid var(--soft-rule);
  color: var(--quiet);
  font-size: var(--font-size-body);
  line-height: var(--line-height-body);
  overflow-wrap: anywhere;
}
.portrait-error { color: var(--candidate-orange); }

</style>
