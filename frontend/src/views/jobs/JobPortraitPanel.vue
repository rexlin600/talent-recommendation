<script setup lang="ts">
import { Document, EditPen } from '@element-plus/icons-vue'
import { computed, nextTick, ref, useId, useTemplateRef, watch } from 'vue'
import { useRoute } from 'vue-router'
import { jobApi, jobError, jobPortraitStatuses, jobPortraitTiers, type JobPortrait, type JobPortraitCondition as Condition, type JobPortraitEdit } from '../../api/jobs'
import RecordStatus from '../../components/management/RecordStatus.vue'
import JobPortraitConditionEditor from './JobPortraitConditionEditor.vue'

const props = defineProps<{ jobId: string; archiveConfirmed: boolean; editToken: number; recruiting: boolean; canEditArchive: boolean; salaryEntered: boolean }>()
const emit = defineEmits<{ source: []; editArchive: [] }>()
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

const sectionLabels = { ...jobPortraitTiers, opportunity: '岗位供给与意向', review: '人工核实' } as const
const sectionOrder = Object.keys(sectionLabels) as (keyof typeof sectionLabels)[]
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
const visibleConditions = computed(() => conditions.value.filter(condition => (
  condition.enabled !== false && isVisibleCondition(condition)
)))
const conditionTypes = computed(() => (portrait.value?.dimensions ?? []).flatMap(dimension => dimension.types))
const typeNames = computed(() => new Map(conditionTypes.value.map(type => [type.kind, type.label])))
const typeIndex = (kind: Condition['kind']) => conditionTypes.value.findIndex(type => type.kind === kind)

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

function sectionFor(condition: Condition) {
  if (condition.use === 'opportunity') return 'opportunity'
  if (condition.use === 'review') return 'review'
  return condition.tier
}

function canEditCondition(condition: Condition) {
  return choosingCondition.value && !isDeclaredReview(condition) && condition.kind !== 'work_schedule'
}

function conditionRows(items: Condition[]) {
  const rows = new Map<string, { key: string; kind: Condition['kind']; name?: string | null; rule: Condition['rule']; items: Condition[] }>()
  for (const condition of items) {
    const { kind, rule } = condition
    const key = rule ? `rule-${condition.id}` : condition.facetCode || kind
    const row = rows.get(key)
    if (row) row.items.push(condition)
    else rows.set(key, { key, kind, name: condition.facetName, rule, items: [condition] })
  }
  return Array.from(rows.values())
}

function usages(condition: Condition) {
  return [condition.useGate && '核验', condition.useRank && '排序', condition.useRecall && '召回'].filter(Boolean).join('、')
}

const groups = computed(() => sectionOrder.map(key => ({
  key,
  label: sectionLabels[key],
  dimensions: (portrait.value?.dimensions ?? []).map(dimension => ({
    key: dimension.key,
    title: dimension.label,
    rows: conditionRows(visibleConditions.value.filter(condition => sectionFor(condition) === key && condition.dimension === dimension.key)
      .sort((a, b) => (b.priority ?? 2) - (a.priority ?? 2) || typeIndex(a.kind) - typeIndex(b.kind) || a.sortOrder - b.sortOrder)),
  })).filter(dimension => dimension.rows.length),
})).filter(group => group.dimensions.length))
const editedCondition = computed(() => conditions.value.find(condition => condition.id === editing.value))
const experienceGroups = computed(() => Array.from(new Set(
  visibleConditions.value.flatMap(condition => condition.experienceGroup ? [condition.experienceGroup] : []),
)))
const ready = computed(() => Boolean(portrait.value?.changeToken))
const salaryMissing = computed(() => ready.value && !visibleConditions.value.some(condition => condition.kind === 'salary'))
const hasUnboundTerms = computed(() => conditions.value.some(condition => condition.enabled && (
  condition.rule ? condition.rule.terms.some(term => term.catalog && !term.conceptRef) : condition.catalog && !condition.conceptRef
)))
const linkedConditionPresent = computed(() => visibleConditions.value.some(condition => condition.id === linkedRequirement.value
  || condition.rule?.terms.some(term => term.termId === linkedRequirement.value)))
watch([linkedRequirement, ready], async ([requirement, isReady]) => {
  if (!requirement || !isReady) return
  await nextTick()
  const target = Array.from(panel.value?.querySelectorAll<HTMLElement>('[data-requirement-id]') ?? [])
    .find(node => node.dataset.requirementId === requirement)
  if (!target) return
  const evidence = target.closest('li.portrait-condition')?.querySelector<HTMLDetailsElement>('.condition-evidence')
  if (evidence) evidence.open = true
  target.scrollIntoView({ block: 'nearest' })
  target.focus({ preventScroll: true })
})
const canCalibrate = computed(() => ready.value && props.recruiting)
const choosingCondition = computed(() => canCalibrate.value && calibrating.value && editing.value === null)
const canRequest = computed(() => props.recruiting && props.archiveConfirmed && !loading.value && !readError.value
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
      <p v-if="hasUnboundTerms" class="portrait-message">
        <RouterLink class="text-button" :to="{ name: 'knowledge', query: { jobId, view: 'term', subjectType: 'job' } }">查看本岗位待审词条</RouterLink>
      </p>
      <p v-if="salaryMissing" class="portrait-message">{{ salaryEntered ? '岗位已填写薪资，缺少可比较的薪资口径。' : '岗位尚未披露可核对的薪资。' }}
        <button v-if="canEditArchive" class="text-button" type="button" @click="emit('editArchive')">补录薪资</button>
      </p>
      <div v-if="editing === 'new' && canCalibrate" class="portrait-new-editor">
        <JobPortraitConditionEditor :types="conditionTypes" :saving="saving" :error="saveError" @cancel="cancelEditing" @save="saveCondition" />
      </div>
      <div v-if="groups.length" class="portrait-groups">
        <section v-for="group in groups" :key="group.key" class="portrait-tier" :data-tier="group.key"
          :aria-labelledby="id + '-' + group.key">
          <h4 :id="id + '-' + group.key">{{ group.label }}</h4>
          <div v-for="dimension in group.dimensions" :key="dimension.key" class="portrait-dimension">
            <h5>{{ dimension.title }}</h5>
            <ul class="portrait-condition-list">
              <li v-for="row in dimension.rows" :key="row.key" class="portrait-condition" :data-kind="row.kind">
                <div class="condition-value">
                  <span v-if="row.name || typeNames.has(row.kind)" class="condition-kind">{{ row.name || typeNames.get(row.kind) }}</span>
                  <template v-for="(condition, index) in row.items" :key="condition.id">
                    <span v-if="index">、</span>
                    <component :is="canEditCondition(condition) ? 'button' : 'span'" class="condition-anchor" :class="{ 'condition-select': canEditCondition(condition) }"
                      :type="canEditCondition(condition) ? 'button' : undefined" :data-condition-order="condition.sortOrder"
                      :data-requirement-id="condition.id" :tabindex="canEditCondition(condition) ? undefined : -1"
                      :aria-label="canEditCondition(condition) ? `修改 ${row.name || typeNames.get(row.kind) || ''} ${condition.label}` : undefined"
                      @click="canEditCondition(condition) && startEditing(condition.id)">
                      <span>{{ condition.label }}</span>
                      <span v-if="yearThreshold(condition)" class="condition-qualifier">{{ yearThreshold(condition) }}</span>
                      <span v-if="condition.maxSoft" class="condition-qualifier">工龄上限仅提示</span>
                      <span v-if="condition.recencyMonths" class="condition-qualifier">近 {{ condition.recencyMonths }} 个月</span>
                      <span v-if="condition.minProficiencyCode" class="condition-qualifier">最低熟练度 {{ proficiencyLevels[condition.minProficiencyCode] }}</span>
                      <span v-if="condition.experienceGroup" class="condition-qualifier">同段经历 {{ experienceGroups.indexOf(condition.experienceGroup) + 1 }}</span>
                      <span v-if="usages(condition)" class="condition-qualifier">{{ usages(condition) }}</span>
                      <EditPen v-if="canEditCondition(condition)" class="condition-edit" aria-hidden="true" />
                    </component>
                  </template>
                </div>
                <template v-if="row.rule">
                  <span class="condition-operator">{{ row.rule.operator === 'all' ? '全部满足' : '任一满足' }}{{ row.rule.sameExperience ? ' · 同段经历' : '' }}</span>
                  <ul class="condition-terms">
                    <li v-for="(term, index) in row.rule.terms" :key="term.termId || index" :data-requirement-id="term.termId" tabindex="-1" class="condition-anchor">
                      <span v-if="term.facetName" class="condition-qualifier">{{ term.facetName }}</span>{{ term.label }}
                      <span v-if="term.maxSoft" class="condition-qualifier">工龄上限仅提示</span>
                      <span v-if="term.recencyMonths" class="condition-qualifier">近 {{ term.recencyMonths }} 个月</span>
                    </li>
                  </ul>
                </template>
                <details v-if="row.items.some(item => item.evidence.length || item.reviewReason)" class="condition-evidence">
                  <summary>{{ group.key === 'review' ? '核实说明与证据' : '查看条件证据' }}</summary>
                  <div v-for="condition in row.items" :key="condition.id">
                    <p v-if="condition.reviewReason" class="secondary">{{ condition.reviewReason }}</p>
                    <ul v-if="condition.evidence.length">
                      <li v-for="(proof, index) in condition.evidence" :key="index">
                        <q>{{ proof.quote }}</q><small v-if="proof.lineNo" class="secondary">第 {{ proof.lineNo }} 行</small>
                      </li>
                    </ul>
                  </div>
                  <button type="button" class="text-button" @click="emit('source')">查看岗位原文</button>
                </details>
                <JobPortraitConditionEditor v-if="editedCondition && row.items.includes(editedCondition) && canCalibrate" :condition="editedCondition" :types="conditionTypes"
                  :saving="saving" :error="saveError" @cancel="cancelEditing" @save="saveCondition" />
              </li>
            </ul>
          </div>
        </section>
      </div>
      <p v-else class="portrait-message" role="status">暂无岗位条件。</p>
    </template>
    <p v-else-if="loading" class="portrait-message" role="status">正在读取岗位画像…</p>
    <p v-else-if="readError || requestError || portrait?.failureReason" class="portrait-message portrait-error" role="alert">
      {{ readError || requestError || portrait?.failureReason }}
    </p>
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
.portrait-dimension + .portrait-dimension { margin-block-start: 10px; }
.portrait-dimension h5 {
  margin: 0 0 4px;
  color: var(--quiet);
  font-size: var(--font-size-meta);
  font-weight: var(--font-weight-semibold);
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
.condition-value { min-inline-size: 0; font-size: var(--font-size-body); font-weight: var(--font-weight-semibold); }
.condition-kind { margin-inline-end: 5px; color: var(--quiet); font-size: var(--font-size-meta); font-weight: var(--font-weight-regular); }
.condition-select { max-inline-size: 100%; padding: 2px 5px; border: 0; border-radius: 4px; background: var(--desk); color: inherit; font: inherit; text-align: start; white-space: normal; overflow-wrap: anywhere; }
.condition-select:hover { background: var(--accent-soft); }
.condition-edit { inline-size: 13px; block-size: 13px; margin-inline-start: 3px; color: var(--accent); vertical-align: middle; }
.condition-qualifier { display: inline-block; margin-inline-start: 6px; font-weight: var(--font-weight-regular); }
.condition-qualifier, .condition-operator { font-size: var(--font-size-caption); color: var(--quiet); }
.condition-terms { margin: 0; padding-inline-start: 1.1em; }
[data-tier='hard'] { --tier-color: var(--candidate-teal); }
[data-tier='preferred'] { --tier-color: var(--candidate-green); }
[data-tier='tag'] { --tier-color: var(--candidate-blue); }
[data-tier='opportunity'] { --tier-color: var(--candidate-teal); }
[data-tier='review'] { --tier-color: var(--candidate-orange); }
.condition-evidence { margin-block-start: 4px; }
.condition-evidence summary { cursor: pointer; color: var(--accent); }
.condition-evidence ul { padding-inline-start: 1.3em; margin-block: 4px; }
.condition-evidence small { margin-inline-start: 6px; }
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
