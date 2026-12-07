<script setup lang="ts">
import { Document, EditPen } from '@element-plus/icons-vue'
import { computed, nextTick, ref, useId, useTemplateRef, watch } from 'vue'
import { jobApi, jobError, jobPortraitPriorities, jobPortraitStatuses, type JobPortrait, type JobPortraitCondition as Condition, type JobPortraitEdit } from '../../api/jobs'
import RecordStatus from '../../components/management/RecordStatus.vue'
import { dateLabel } from '../../domain/recruitment'
import type { JobMinimumEducation } from './jobProfileFields'
import JobPortraitConditionEditor from './JobPortraitConditionEditor.vue'

const props = defineProps<{ jobId: string; archiveConfirmed: boolean; editToken: number; recruiting: boolean; minimumEducation?: JobMinimumEducation }>()
const id = useId()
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

const headings = {
  hard: '硬性条件', required: '必要条件', preferred: '优先条件', bonus: '加分项',
  opportunity: '机会适配', recall: '召回线索', review: '待核对条件', disabled: '已停用条件',
}
type Group = keyof typeof headings
const sectionOrder = Object.keys(headings) as Group[]
const adjustmentLabels = { calibrated: '人工校准', relaxed: '已放宽', added: '人工新增', disabled: '已停用' }
const proficiencyLevels = ['', '了解', '掌握', '熟练', '精通', '专家']

function yearThreshold(condition: Condition) {
  if (condition.kind === 'work_years' || condition.unit !== 'year') return ''
  const lower = condition.minValue == null ? null : Number(condition.minValue)
  const upper = condition.maxValue == null ? null : Number(condition.maxValue)
  if (lower != null && upper != null) return lower === upper ? `${lower} 年` : `${lower}–${upper} 年`
  if (lower != null) return `至少 ${lower} 年`
  if (upper != null) return `至多 ${upper} 年`
  return ''
}

const conditions = computed(() => portrait.value?.conditions ?? [])
const conditionTypes = computed(() => (portrait.value?.dimensions ?? []).flatMap(dimension => dimension.types))
const typeNames = computed(() => new Map(conditionTypes.value.map(type => [type.kind, type.label])))
const typeIndex = (kind: Condition['kind']) => conditionTypes.value.findIndex(type => type.kind === kind)
const dimensionIndex = (key: Condition['dimension']) => portrait.value?.dimensions.findIndex(dimension => dimension.key === key) ?? -1

function conditionLabel(condition: Condition) {
  const minimum = props.minimumEducation
  if (!condition.adjustment?.originalDiffers && minimum && condition.tier === 'hard' && condition.kind === 'education' && condition.basis === 'explicit'
    && condition.unit === 'degree' && condition.maxValue == null && Number(condition.minValue) === minimum.level) {
    return minimum.label
  }
  return condition.label
}

function section(condition: Condition): Group {
  if (condition.enabled === false) return 'disabled'
  if (condition.use === 'opportunity' || condition.use === 'recall' || condition.use === 'review') return condition.use
  return condition.tier === 'requirement' ? 'recall' : condition.tier
}

const groups = computed(() => sectionOrder.map(key => ({
  key, label: headings[key], items: conditions.value.filter(condition => section(condition) === key)
    .sort((a, b) => dimensionIndex(a.dimension) - dimensionIndex(b.dimension) || (b.priority ?? 2) - (a.priority ?? 2)
      || typeIndex(a.kind) - typeIndex(b.kind) || a.sortOrder - b.sortOrder),
})).filter(group => group.items.length))
const experienceGroups = computed(() => Array.from(new Set(
  conditions.value.flatMap(condition => condition.experienceGroup ? [condition.experienceGroup] : []),
)))
const ready = computed(() => portrait.value?.state === 3)
const canCalibrate = computed(() => ready.value && props.recruiting)
const choosingCondition = computed(() => canCalibrate.value && calibrating.value && editing.value === null)
const canRequest = computed(() => props.recruiting && props.archiveConfirmed && !loading.value && !readError.value
  && !portrait.value?.refreshing
  && (!portrait.value || portrait.value.state === 4 || portrait.value.state === 5 || portrait.value.refreshAvailable))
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
      if (!editing.value || portrait.value?.id === current?.id) portrait.value = current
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
  const selector = sortOrder == null ? '.portrait-add' : `button[data-condition-order="${sortOrder}"]`
  void nextTick(() => panel.value?.querySelector<HTMLButtonElement>(selector)?.focus({ preventScroll: true }))
}

function cancelEditing() {
  const previous = conditions.value.find(condition => condition.id === editing.value)
  editing.value = null
  refresh.value++
  focusCondition(previous?.sortOrder)
}

async function saveCondition(condition: JobPortraitEdit) {
  const { jobId, editToken } = props
  const expectedPortraitId = portrait.value?.id
  if (!expectedPortraitId || saving.value) return
  const previous = conditions.value.find(item => item.id === condition.conditionId)
  saving.value = true
  saveError.value = ''
  try {
    const updated = await jobApi.calibratePortrait(jobId, { expectedPortraitId, condition })
    if (jobId !== props.jobId || editToken !== props.editToken) return
    portrait.value = updated
    editing.value = null
    saveStatus.value = updated.id === expectedPortraitId ? '条件未变更。' : '岗位画像已生效。'
    if (updated.id !== expectedPortraitId && typeof BroadcastChannel !== 'undefined') {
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
          <RecordStatus v-if="portrait && !ready" :status="jobPortraitStatuses[portrait.state]" />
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
      <p v-if="readError || requestError" class="portrait-message portrait-error" role="alert">{{ readError || requestError }}</p>
      <p v-if="saveStatus" class="portrait-save-status" role="status">{{ saveStatus }}</p>
      <div v-if="editing === 'new' && canCalibrate" class="portrait-new-editor">
        <JobPortraitConditionEditor :types="conditionTypes" :saving="saving" :error="saveError" @cancel="cancelEditing" @save="saveCondition" />
      </div>
      <div v-if="groups.length" class="portrait-groups">
        <section v-for="group in groups" :key="group.key" class="portrait-tier" :data-tier="group.key"
          :aria-labelledby="id + '-' + group.key">
          <h4 :id="id + '-' + group.key">{{ group.label }}</h4>
          <ul class="portrait-condition-list">
            <li v-for="condition in group.items" :key="condition.id" class="portrait-condition" :data-kind="condition.kind">
              <component :is="choosingCondition ? 'button' : 'div'" class="condition-heading" :class="{ 'condition-select': choosingCondition }"
                :type="choosingCondition ? 'button' : undefined" :data-condition-order="condition.sortOrder"
                :aria-label="choosingCondition ? `修改 ${typeNames.get(condition.kind) ?? ''} ${conditionLabel(condition)}` : undefined"
                @click="startEditing(condition.id)">
                <span class="condition-value">
                  <span class="condition-kind">{{ typeNames.get(condition.kind) }}</span> {{ conditionLabel(condition) }}
                  <span v-if="yearThreshold(condition)" class="condition-qualifier">{{ yearThreshold(condition) }}</span>
                  <span v-if="condition.minProficiencyCode" class="condition-qualifier">最低熟练度 {{ proficiencyLevels[condition.minProficiencyCode] }}</span>
                  <span v-if="condition.experienceGroup" class="condition-qualifier">同段经历 {{ experienceGroups.indexOf(condition.experienceGroup) + 1 }}</span>
                  <span v-if="condition.adjustment?.originalDiffers" class="condition-difference">
                    {{ condition.adjustment.baseline ? '与原文有差异' : '原文无对应条件' }}
                  </span>
                </span>
                <EditPen v-if="choosingCondition" class="condition-edit" aria-hidden="true" />
              </component>
              <template v-if="condition.rule">
                <span class="condition-target">{{ condition.rule.operator === 'all' ? '全部满足' : '任一满足' }}{{ condition.rule.sameExperience ? ' · 同段经历' : '' }}</span>
                <ul class="condition-terms">
                  <li v-for="(term, index) in condition.rule.terms" :key="index">{{ term.label }}</li>
                </ul>
              </template>
              <JobPortraitConditionEditor v-if="editing === condition.id && canCalibrate" :condition="condition" :types="conditionTypes"
                :saving="saving" :error="saveError" @cancel="cancelEditing" @save="saveCondition">
                <p v-if="condition.reviewReason && condition.enabled !== false" class="condition-review">{{ condition.reviewReason }}</p>
                <details v-if="condition.evidence.length || condition.adjustment" class="condition-evidence">
                  <summary>{{ condition.adjustment ? '变更与依据' : '原文依据' }}</summary>
                  <div v-if="condition.adjustment" class="evidence-audit">
                    <p>{{ adjustmentLabels[condition.adjustment.operation] }} · {{ condition.adjustment.editor }} · {{ dateLabel(condition.adjustment.editedAt) }}</p>
                    <p v-if="condition.adjustment.baseline">提炼时 · {{ condition.adjustment.baseline.label }}<template v-if="condition.adjustment.baselinePriority"> · 优先级 {{ jobPortraitPriorities[condition.adjustment.baselinePriority] }}</template></p>
                    <p v-if="condition.adjustment.baselineRule">{{ condition.adjustment.baselineRule.operator === 'all' ? '全部满足' : '任一满足' }} · {{ condition.adjustment.baselineRule.terms.map(term => term.label).join('、') }}</p>
                  </div>
                  <blockquote v-for="(source, index) in condition.evidence" :key="index">
                    {{ source.quote }}<cite v-if="source.lineNo">原文第 {{ source.lineNo }} 行</cite>
                  </blockquote>
                </details>
              </JobPortraitConditionEditor>
            </li>
          </ul>
        </section>
      </div>
      <p v-else class="portrait-message" role="status">暂无岗位条件。</p>
    </template>
    <p v-else-if="loading" class="portrait-message" role="status">正在读取岗位画像…</p>
    <p v-else-if="readError || requestError || portrait?.failureReason" class="portrait-message portrait-error" role="alert">
      {{ readError || requestError || portrait?.failureReason }}
    </p>
    <p v-else-if="!recruiting" class="portrait-message">发布岗位后，系统会自动生成岗位画像。</p>
    <p v-else-if="!portrait || portrait.state === 5" class="portrait-message">当前岗位暂无画像。</p>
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
.portrait-groups { padding: 0 var(--portrait-gutter) 10px; }
.portrait-tier {
  min-inline-size: 0;
  padding-block: 12px;
  border-block-start: 1px solid var(--rule);
}
.portrait-tier h4 {
  display: flex;
  align-items: center;
  gap: 7px;
  margin: 0 0 7px;
  color: var(--ink);
  font-size: var(--font-size-section);
  font-weight: var(--font-weight-bold);
  line-height: var(--line-height-title);
  text-wrap: balance;
}
.portrait-tier h4::before {
  content: '';
  flex: 0 0 6px;
  block-size: 6px;
  border-radius: 50%;
  background: var(--tier-color, var(--candidate-blue));
}
.portrait-condition-list {
  margin: 0;
  padding: 0;
  list-style: none;
}
.portrait-condition {
  display: grid;
  gap: 4px;
  min-inline-size: 0;
  color: var(--ink);
  overflow-wrap: anywhere;
}
.portrait-condition + .portrait-condition { margin-block-start: 6px; }
.condition-heading { display: flex; align-items: baseline; justify-content: space-between; gap: 8px; }
.condition-value { min-inline-size: 0; font-size: var(--font-size-body); font-weight: var(--font-weight-semibold); }
.condition-kind { margin-inline-end: 5px; color: var(--quiet); font-size: var(--font-size-meta); font-weight: var(--font-weight-regular); }
.condition-select { align-items: center; width: 100%; padding: 5px 7px; border: 0; border-radius: 4px; background: var(--desk); color: inherit; text-align: start; }
.condition-select:hover { background: var(--accent-soft); }
.condition-edit { flex: none; inline-size: 13px; block-size: 13px; color: var(--accent); }
.condition-qualifier, .condition-difference { display: inline-block; margin-inline-start: 6px; font-weight: var(--font-weight-regular); }
.condition-qualifier, .condition-difference, .condition-target, .condition-review, .condition-evidence { font-size: var(--font-size-caption); color: var(--quiet); }
.condition-difference { color: var(--candidate-orange); }
.condition-review, .condition-evidence { margin: 0 0 8px; }
.condition-review { color: var(--candidate-orange); }
.condition-terms { margin: 0; padding-inline-start: 1.1em; }
.condition-evidence summary { width: fit-content; color: var(--accent); }
.evidence-audit p { margin: 3px 0; }
.condition-evidence blockquote { margin: 4px 0; padding-inline-start: 8px; border-inline-start: 2px solid var(--rule); }
.condition-evidence cite { display: block; font-style: normal; }
[data-tier='review'] { --tier-color: var(--candidate-orange); }
[data-tier='disabled'] { --tier-color: var(--quiet); }
[data-tier='hard'] { --tier-color: var(--candidate-teal); }
[data-tier='required'] { --tier-color: var(--candidate-blue); }
[data-tier='preferred'] { --tier-color: var(--candidate-green); }
[data-tier='bonus'] { --tier-color: var(--candidate-purple); }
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
