<script setup lang="ts">
import { Document, EditPen } from '@element-plus/icons-vue'
import { computed, nextTick, ref, useId, useTemplateRef, watch } from 'vue'
import { useRoute } from 'vue-router'
import { jobApi, jobError, jobPortraitStatuses, type JobPortrait, type JobPortraitCondition as Condition, type JobPortraitEdit } from '../../api/jobs'
import RecordStatus from '../../components/management/RecordStatus.vue'
import { jobPortraitDimension, portraitFieldLabel, sharedPortraitDimensions, sharedRiskDimension } from '../../domain/sharedPortrait'
import JobPortraitConditionEditor from './JobPortraitConditionEditor.vue'

const props = defineProps<{ jobId: string; archiveConfirmed: boolean; editToken: number; recruiting: boolean; canEditArchive: boolean; salaryEntered: boolean }>()
const emit = defineEmits<{ editArchive: [] }>()
const id = useId()
const route = useRoute()
const panel = useTemplateRef<HTMLElement>('panel')
const portrait = ref<JobPortrait | null>(null)
const loading = ref(false)
const submitting = ref(false)
const readError = ref('')
const requestError = ref('')
const refresh = ref(0)
const calibrating = ref(false)
const editing = ref<string | null>(null)
const saveError = ref('')
const saveStatus = ref('')
const saving = ref(false)
const linkedRequirement = computed(() => typeof route.query.requirement === 'string' ? route.query.requirement : '')

const policyLabels = {
  hard: '硬性条件', preferred: '优先条件', bonus: '加分项',
  tag: '岗位标签', opportunity: '岗位供给', review: '人工核实',
} as const
type Policy = keyof typeof policyLabels
const policyOrder = Object.keys(policyLabels) as Policy[]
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
const visibleConditions = computed(() => conditions.value.filter(condition => (
  condition.enabled !== false && isVisibleCondition(condition)
)))
const conditionTypes = computed(() => (portrait.value?.dimensions ?? []).flatMap(dimension => dimension.types))
const typeLabels = computed(() => new Map(conditionTypes.value.map(type => [type.kind, type.label])))

function fieldLabel(condition: Pick<Condition, 'kind' | 'facetName' | 'facetCode'>) {
  return portraitFieldLabel(condition) || typeLabels.value.get(condition.kind) || '条件'
}
const legacyUnmigrated = computed(() =>
  portrait.value?.state === 3 && portrait.value.facetVersion === null && !conditions.value.length,
)

function isDeclaredReview(condition: Condition) {
  if (condition.basis !== 'explicit') return false
  return condition.kind === 'risk' || (
    condition.kind === 'candidate_stage' && condition.tier === 'hard' && Boolean(condition.evidence.length)
  )
}

function isVisibleCondition(condition: Condition) {
  if (condition.use !== 'review' || isDeclaredReview(condition)) return true
  if (condition.kind === 'work_schedule') return condition.basis === 'explicit' && condition.evidence.length > 0
  return condition.tier === 'hard' && condition.basis === 'explicit' && condition.kind !== 'candidate_stage'
}

function policyFor(condition: Condition): Policy {
  if (condition.kind === 'risk' || condition.use === 'review') return 'review'
  if (condition.use === 'opportunity') return 'opportunity'
  if (condition.useGate) return 'hard'
  if (condition.useRank) return condition.tier === 'preferred' ? 'preferred' : 'bonus'
  if (condition.useRecall) return 'tag'
  return 'review'
}

function canEditCondition(condition: Condition) {
  return choosingCondition.value && !isDeclaredReview(condition) && condition.kind !== 'work_schedule'
}

const blocks = computed(() => [
  ...sharedPortraitDimensions, sharedRiskDimension, { key: 'other', title: '其他要求' } as const,
].map(dimension => ({
  ...dimension,
  conditions: visibleConditions.value
    .filter(condition => jobPortraitDimension(condition) === dimension.key)
    .sort((a, b) => policyOrder.indexOf(policyFor(a)) - policyOrder.indexOf(policyFor(b))
      || (b.priority ?? 2) - (a.priority ?? 2) || a.sortOrder - b.sortOrder),
})).filter(dimension => dimension.key !== 'other' || dimension.conditions.length))
const policyCounts = computed(() => policyOrder.map(key => ({
  key, label: policyLabels[key], total: visibleConditions.value.filter(condition => policyFor(condition) === key).length,
})).filter(item => item.total))
const editedCondition = computed(() => conditions.value.find(condition => condition.id === editing.value))
const experienceGroups = computed(() => Array.from(new Set(
  visibleConditions.value.flatMap(condition => condition.experienceGroup ? [condition.experienceGroup] : []),
)))
const ready = computed(() => Boolean(portrait.value?.changeToken) && !legacyUnmigrated.value)
const salaryMissing = computed(() => ready.value && !visibleConditions.value.some(condition => condition.kind === 'salary'))
const hasUnboundTerms = computed(() => conditions.value.some(condition => condition.enabled && (
  condition.rule ? condition.rule.terms.some(term => term.catalog && !term.conceptRef) : condition.catalog && !condition.conceptRef
)))
const linkedConditionPresent = computed(() => visibleConditions.value.some(condition => condition.id === linkedRequirement.value
  || condition.rule?.terms.some(term => term.termId === linkedRequirement.value)))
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
const choosingCondition = computed(() => canCalibrate.value && calibrating.value && editing.value === null)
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
    calibrating.value = false
    editing.value = null
    saveStatus.value = ''
    saveError.value = ''
  }
  loading.value = confirmed && !portrait.value
  if (!confirmed) return

  async function load() {
    try {
      const current = await jobApi.portrait(jobId, controller.signal)
      if (controller.signal.aborted) return
      if (!editing.value || portrait.value?.changeToken === current?.changeToken) portrait.value = current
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

function startEditing(conditionId: string) {
  if (!choosingCondition.value) return
  editing.value = conditionId
  saveError.value = ''
  saveStatus.value = ''
  void nextTick(() => panel.value?.querySelector<HTMLFormElement>('.portrait-editor')?.focus())
}

function toggleCalibration() {
  calibrating.value = !calibrating.value
  saveStatus.value = ''
}

function focusCondition(sortOrder?: number) {
  void nextTick(() => {
    const target = sortOrder == null ? null : panel.value?.querySelector<HTMLButtonElement>(
      `button[data-condition-order="${sortOrder}"]`,
    )
    if (target) target.focus({ preventScroll: true })
    else panel.value?.querySelector<HTMLButtonElement>('.portrait-add')?.focus()
  })
}

function cancelEditing() {
  const previous = conditions.value.find(condition => condition.id === editing.value)
  editing.value = null
  refresh.value++
  focusCondition(previous?.sortOrder)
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
    editing.value = null
    saveStatus.value = updated.changeToken === expectedChangeToken ? '条件未变更。' : '岗位画像已生效。'
    if (updated.changeToken !== expectedChangeToken && typeof BroadcastChannel !== 'undefined') {
      const notice = new BroadcastChannel('job-portrait-updated')
      notice.postMessage(jobId)
      notice.close()
    }
    refresh.value++
    focusCondition(previous?.sortOrder)
  } catch (cause) {
    if (jobId === props.jobId && editToken === props.editToken) saveError.value = jobError(cause, '无法保存岗位画像。')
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
          <span v-if="ready" class="portrait-kicker">七维要求与风险核实</span>
          <RecordStatus v-if="portrait && portrait.state !== 3 && !portrait.refreshing" :status="jobPortraitStatuses[portrait.state]" />
        </div>
      </div>
      <div class="portrait-actions">
        <span v-if="portrait?.refreshing" class="portrait-progress" role="status">正在重新提炼…</span>
        <button v-if="readError" class="register-button" type="button" :disabled="saving" @click="cancelEditing">重新读取</button>
        <button v-else-if="canRequest && !calibrating" class="register-button" type="button" :disabled="submitting" @click="requestPortrait">
          {{ requestLabel }}
        </button>
        <button v-if="canCalibrate && calibrating" class="register-button portrait-add" type="button" :disabled="!choosingCondition" @click="startEditing('new')">新增条件</button>
        <button v-if="canCalibrate" class="register-button" :class="{ primary: calibrating }" type="button"
          :disabled="Boolean(editing) || submitting" @click="toggleCalibration">{{ calibrating ? '完成' : '校准' }}</button>
      </div>
    </header>

    <template v-if="ready">
      <p v-if="readError || requestError || portrait?.failureReason" class="portrait-message portrait-error" role="alert">
        {{ readError || requestError || portrait?.failureReason }}
      </p>
      <p v-if="saveStatus" class="portrait-save-status" role="status">{{ saveStatus }}</p>
      <p v-if="linkedRequirement && !linkedConditionPresent" class="portrait-message" role="status">该条件未在当前版本生效。</p>
      <p v-if="hasUnboundTerms && calibrating" class="portrait-message">
        <RouterLink class="text-button" :to="{ name: 'knowledge', query: { jobId, view: 'term', subjectType: 'job' } }">查看本岗位待审词条</RouterLink>
      </p>
      <ul v-if="policyCounts.length" class="portrait-policy-summary" aria-label="画像条件概览">
        <li v-for="policy in policyCounts" :key="policy.key" class="policy-badge" :data-policy="policy.key">{{ policy.label }} <strong>{{ policy.total }}</strong></li>
      </ul>
      <div v-if="editing === 'new' && canCalibrate" class="portrait-new-editor">
        <JobPortraitConditionEditor :types="conditionTypes" :saving="saving" :error="saveError" @cancel="cancelEditing" @save="saveCondition" />
      </div>
      <div class="portrait-groups">
        <section v-for="block in blocks" :key="block.key" class="portrait-dimension" :data-dimension="block.key" :aria-labelledby="id + '-' + block.key">
          <h4 :id="id + '-' + block.key">{{ block.title }}</h4>
          <ul v-if="block.conditions.length" class="portrait-condition-list">
            <li v-for="condition in block.conditions" :key="condition.id" class="portrait-condition" :data-kind="condition.kind"
              :class="{ 'linked-condition': linkedRequirement && (condition.id === linkedRequirement || condition.rule?.terms.some(term => term.termId === linkedRequirement)) }">
              <span class="condition-kind">{{ condition.rule ? '组合条件' : fieldLabel(condition) }}</span>
              <div class="condition-main">
                <div class="condition-value">
                  <component :is="canEditCondition(condition) ? 'button' : 'span'" class="condition-anchor" :class="{ 'condition-select': canEditCondition(condition) }"
                    :type="canEditCondition(condition) ? 'button' : undefined" :data-condition-order="condition.sortOrder"
                    :data-requirement-id="condition.id" :tabindex="canEditCondition(condition) ? undefined : -1"
                    :aria-label="canEditCondition(condition) ? `修改 ${fieldLabel(condition)} ${condition.label}` : undefined"
                    @click="canEditCondition(condition) && startEditing(condition.id)">
                    {{ condition.rule ? condition.label : valueLabel(condition) }}
                    <EditPen v-if="canEditCondition(condition)" class="condition-edit" aria-hidden="true" />
                  </component>
                  <span class="policy-badge" :data-policy="policyFor(condition)">{{ policyLabels[policyFor(condition)] }}</span>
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
              <JobPortraitConditionEditor v-if="editedCondition?.id === condition.id && canCalibrate" class="condition-editor" :condition="editedCondition" :types="conditionTypes"
                :saving="saving" :error="saveError" @cancel="cancelEditing" @save="saveCondition" />
            </li>
          </ul>
          <p v-else class="dimension-empty">{{ block.key === 'risk' ? '未设置风险核实规则' : '未设置条件' }}</p>
          <p v-if="block.key === 'intent' && salaryMissing && (salaryEntered || canEditArchive)" class="dimension-empty">
            {{ salaryEntered ? '暂无可比较的薪资口径' : '未填写薪资' }}
            <button v-if="canEditArchive" class="text-button" type="button" @click="emit('editArchive')">补录薪资</button>
          </p>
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
.portrait-groups {
  display: grid;
  grid-template-columns: repeat(2, minmax(0, 1fr));
  gap: 10px;
  padding: 0 var(--portrait-gutter) 16px;
  align-items: start;
}
@container job-portrait (max-width: 680px) {
  .portrait-groups { grid-template-columns: minmax(0, 1fr); }
}
.portrait-dimension {
  min-inline-size: 0;
  padding: 10px 12px 12px;
  border: 1px solid var(--soft-rule);
  border-radius: 8px;
}
.portrait-dimension[data-dimension='risk'] {
  background: color-mix(in srgb, var(--candidate-orange) 4%, var(--paper));
}
.portrait-dimension h4 {
  margin: 0;
  padding-block-end: 7px;
  color: var(--ink);
  font-size: var(--font-size-section);
  font-weight: var(--font-weight-bold);
  line-height: var(--line-height-title);
}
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
.condition-select { max-inline-size: 100%; padding: 2px 5px; border: 0; border-radius: 4px; background: var(--desk); color: inherit; font: inherit; text-align: start; white-space: normal; overflow-wrap: anywhere; }
.condition-select:hover { background: var(--accent-soft); }
.condition-edit { inline-size: 13px; block-size: 13px; margin-inline-start: 3px; color: var(--accent); vertical-align: middle; }
.condition-editor { grid-column: 1 / -1; }
.condition-meta { display: flex; flex-wrap: wrap; gap: 3px 8px; margin-block-start: 2px; }
.condition-qualifier, .condition-operator, .term-field, .dimension-empty {
  font-size: var(--font-size-caption); color: var(--quiet); font-weight: var(--font-weight-regular);
}
.condition-operator { display: block; margin-block: 3px; }
.condition-terms { margin: 0; padding-inline-start: 1.15em; font-size: var(--font-size-body); }
.condition-terms .condition-qualifier { margin-inline-start: 5px; }
.dimension-empty { margin: 0; }
.dimension-empty > button { margin-inline-start: 5px; }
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
[data-policy='bonus'], [data-policy='tag'] { --policy-color: var(--candidate-blue); }
[data-policy='opportunity'] { --policy-color: var(--candidate-purple); }
[data-policy='review'] { --policy-color: var(--candidate-orange); }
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
