<script setup lang="ts">
import { computed, ref, useId } from 'vue'
import { jobPortraitPriorities, type JobPortraitCondition, type JobPortraitEdit } from '../../api/jobs'
import type { components } from '../../api/schema'
import { educationLevels } from './jobProfileFields'

type Term = components['schemas']['JobPortraitTerm-Input']
type Kind = Term['kind']
type Draft = Term & { key: number }
const props = defineProps<{
  condition?: JobPortraitCondition
  fieldLabel?: string
  types: components['schemas']['JobPortraitType'][]
  saving: boolean
  error: string
}>()
const emit = defineEmits<{ save: [condition: JobPortraitEdit]; cancel: [] }>()
const id = useId()
const original = props.condition
const degreeOptions = educationLevels.map(([, label]) => label)
const proficiencyOptions = ['无门槛', '了解', '掌握', '熟练', '精通', '专家']
const tiers = [['hard', '硬性条件'], ['preferred', '优先条件'], ['tag', '加分项']] as const
const opportunityKinds: Kind[] = ['work_city', 'work_mode', 'employment_type', 'availability', 'salary']
const proficiencyKinds: Kind[] = ['skill', 'tool', 'method', 'language']
const scopedKinds: Kind[] = ['role', 'function', 'responsibility_scope', 'industry', 'company', 'business_domain',
  'client_sector', 'experience', 'project', 'achievement', 'skill', 'tool', 'method']
const recencyKinds: Kind[] = ['industry', 'role', 'function', 'project', 'experience', 'skill', 'tool', 'method']
const experienceThresholdKinds: Kind[] = ['industry', 'role', 'skill', 'tool', 'method']
const nonRuleKinds: Kind[] = ['candidate_stage', 'work_schedule', 'risk', 'other', 'school_tier', ...opportunityKinds]
let nextKey = 0

function draft(seed?: Term, kind: Kind = 'skill'): Draft {
  return {
    key: nextKey++, kind: seed?.kind ?? kind, label: seed?.label ?? '', unit: seed?.unit ?? null,
    minValue: seed?.minValue != null ? Number(seed.minValue) : null,
    maxValue: seed?.maxValue != null ? Number(seed.maxValue) : null,
    maxSoft: seed?.maxSoft ?? false,
    recencyMonths: seed?.recencyMonths ?? null,
    minProficiencyCode: seed?.minProficiencyCode ?? null,
  }
}

const main = ref(draft(original))
const title = ref(original?.label ?? '')
const originalTerms = new Map<number, Term>()
const terms = ref(original?.rule?.terms.map(term => {
  const entry = draft(term)
  originalTerms.set(entry.key, term)
  return entry
}) ?? [draft(), draft()])
const grouped = ref(Boolean(original?.rule))
const operator = ref(original?.rule?.operator ?? 'all')
const sameExperience = ref(original?.rule?.sameExperience ?? false)
const tier = ref<JobPortraitEdit['tier']>(original?.tier ?? 'hard')
const priority = ref<JobPortraitEdit['priority']>(original?.priority ?? 2)
const localError = ref('')
const isOpportunity = computed(() => opportunityKinds.includes(main.value.kind))
const typesFor = (term: Draft) => props.types.filter(type => type.kind === term.kind || (
  !nonRuleKinds.includes(type.kind)
))
const canGroupByExperience = computed(() => terms.value.every(term => scopedKinds.includes(term.kind)))
const advancedDetails = ref<HTMLDetailsElement>()
const canSetTermExtras = (term: Draft) =>
  proficiencyKinds.includes(term.kind) || experienceThresholdKinds.includes(term.kind) || recencyKinds.includes(term.kind)
const hasTermExtras = (term: Draft) => Boolean(term.minProficiencyCode || term.recencyMonths
  || experienceThresholdKinds.includes(term.kind) && numberValue(term.minValue) != null)
function showInvalid(event: Event) {
  const field = event.target instanceof HTMLElement ? event.target : null
  const details = field?.closest('details')
  if (details) details.open = true
}
function enableGrouping() {
  // Seed the first subcondition with what the recruiter was already editing.
  if (!original?.rule && terms.value.every(term => !term.label)) {
    terms.value = [draft(main.value), draft()]
    if (!title.value.trim()) title.value = main.value.label
  }
  grouped.value = true
  if (advancedDetails.value) advancedDetails.value.open = false
}
function cancel() {
  if (!props.saving) emit('cancel')
}
function selectValues(kind: Kind) {
  const choices = kind === 'work_mode' ? ['现场', '混合', '远程'] : ['全职', '兼职', '实习', '合同用工']
  return original?.kind === kind && !choices.includes(original.label) ? [original.label, ...choices] : choices
}
const salaryPeriods = ['月', '年', '日', '小时'].map((label, index) => ({ label, value: ['month', 'year', 'day', 'hour'][index] }))
const currency = ref(main.value.unit?.match(/^[A-Z]{3}/)?.[0] || 'CNY')
const period = ref(main.value.unit?.split('/')[1] || '')

if (main.value.kind === 'availability') main.value.label = main.value.label.match(/\d{4}-\d{2}-\d{2}/)?.[0] ?? ''

function setKind(term: Draft, kind: Kind) {
  const { key } = term
  Object.assign(term, draft(undefined, kind), { key })
  if (term === main.value) {
    currency.value = 'CNY'
    period.value = ''
  }
}

function numberValue(value: Term['minValue']) {
  return value == null || value === '' ? null : value
}

function serialize(term: Draft, prior?: Partial<Term>): Term {
  const { kind } = term
  const minValue = numberValue(term.minValue)
  const maxValue = numberValue(term.maxValue)
  const recencyMonths = term.recencyMonths || null
  const opportunityValue = kind === 'availability' ? prior?.label?.match(/\d{4}-\d{2}-\d{2}/)?.[0] : prior?.label
  const sameSalaryUnit = kind !== 'salary' || prior?.unit === `${currency.value}/${period.value}`
  if (prior?.label && prior.kind === kind && opportunityValue === term.label
    && (prior.minValue == null ? null : Number(prior.minValue)) === minValue
    && (prior.maxValue == null ? null : Number(prior.maxValue)) === maxValue
    && prior.unit === term.unit && sameSalaryUnit
    && (prior.recencyMonths ?? null) === recencyMonths
    && (prior.minProficiencyCode ?? null) === (term.minProficiencyCode ?? null)
    && Boolean(prior.maxSoft) === Boolean(term.maxSoft)) {
    // Preserve the stored label and typed values for tier/priority-only updates.
    return {
      kind, label: prior.label, minValue: prior.minValue, maxValue: prior.maxValue, unit: prior.unit,
      maxSoft: Boolean(prior.maxSoft), recencyMonths: prior.recencyMonths, minProficiencyCode: prior.minProficiencyCode,
    }
  }
  const value: Term = { kind, label: term.label.trim(), maxSoft: false, recencyMonths }
  if (kind === 'education') {
    const degree = degreeOptions[Number(minValue) - 1]
    if (!degree) throw new Error('请选择最低学历。')
    return { ...value, label: `${degree}及以上`, minValue, unit: 'degree' }
  }
  const yearsThreshold = experienceThresholdKinds.includes(kind) && minValue != null
  if (kind === 'work_years' || kind === 'salary' || yearsThreshold) {
    const upperBound = yearsThreshold ? null : maxValue
    if (minValue == null && upperBound == null) throw new Error('请填写下限或上限。')
    if (minValue != null && upperBound != null && Number(minValue) > Number(upperBound)) throw new Error('下限不能高于上限。')
    if (yearsThreshold && !value.label) throw new Error('请填写条件值。')
    const unit = kind === 'salary' ? `${currency.value}/${period.value}` : term.unit || 'year'
    return { ...value, label: value.label || (kind === 'salary' ? '薪资' : '累计工作时间'), minValue, maxValue: upperBound, unit,
      maxSoft: kind === 'work_years' && upperBound != null && Boolean(term.maxSoft),
      minProficiencyCode: term.minProficiencyCode,
    }
  }
  if (proficiencyKinds.includes(kind) && term.minProficiencyCode) value.minProficiencyCode = term.minProficiencyCode
  if (!value.label) throw new Error('请填写条件值。')
  return value
}

function save() {
  if (props.saving) return
  localError.value = ''
  try {
    const selectedTier = isOpportunity.value ? 'tag' : tier.value
    const fields = { conditionId: original?.id, tier: selectedTier, priority: priority.value, enabled: true }
    if (grouped.value) {
      const label = title.value.trim()
      if (!label) throw new Error('请填写条件组名称。')
      emit('save', { ...fields, kind: original?.kind ?? terms.value[0].kind, label, maxSoft: false, recencyMonths: original?.recencyMonths,
        rule: { operator: operator.value, sameExperience: operator.value === 'all' && canGroupByExperience.value && sameExperience.value,
          terms: terms.value.map(term => serialize(term, originalTerms.get(term.key))) } })
    } else {
      emit('save', { ...fields, ...serialize(main.value, original), rule: null })
    }
  } catch (error) {
    localError.value = error instanceof Error ? error.message : '请检查条件内容。'
  }
}
</script>

<template>
  <form class="portrait-editor" :aria-label="original ? `编辑 ${fieldLabel || '条件'}` : '新增画像条件'"
    tabindex="-1" @submit.prevent="save" @keydown.esc.stop.prevent="cancel" @invalid.capture="showInvalid">
    <fieldset :disabled="saving" :class="{ 'editor-inline': original && !grouped && main.kind !== 'salary' }">
      <div v-if="grouped" class="editor-grid">
        <label class="editor-field" data-editor-primary><span>条件组名称</span><input v-model.trim="title" maxlength="192" required /></label>
        <label class="editor-field"><span>组合方式</span>
          <select v-model="operator"><option value="all">全部满足</option><option value="any">任一满足</option></select>
        </label>
      </div>
      <label v-if="grouped && canGroupByExperience && operator === 'all'" class="editor-check">
        <input v-model="sameExperience" type="checkbox" /> 在同一段经历中满足
      </label>
      <div v-for="(term, index) in (grouped ? terms : [main])" :key="term.key" class="editor-term" :class="{ 'editor-term-grouped': grouped }">
        <div v-if="grouped" class="editor-term-heading">
          <strong>子条件 {{ index + 1 }}</strong>
          <button v-if="terms.length > 2" class="text-button" type="button" :aria-label="`删除子条件 ${index + 1}`" @click="terms.splice(index, 1)">删除</button>
        </div>
        <label v-if="!original || grouped" class="editor-field"><span>条件名称</span>
          <select :value="term.kind" @change="setKind(term, ($event.target as HTMLSelectElement).value as Kind)">
            <option v-for="type in typesFor(term)" :key="type.kind" :value="type.kind">{{ type.facetName || type.label }}</option>
          </select>
        </label>
        <label v-if="term.kind === 'education'" class="editor-field editor-value editor-choice" :data-editor-primary="grouped ? undefined : ''"><span>最低学历</span>
          <select v-model="term.minValue" required><option :value="null" disabled>请选择</option><option v-for="(level, rank) in degreeOptions" :key="level" :value="rank + 1">{{ level }}及以上</option></select>
        </label>
        <template v-else-if="term.kind === 'work_years' || term.kind === 'salary'">
          <div class="editor-grid editor-value editor-bounds">
            <label class="editor-field" :data-editor-primary="grouped ? undefined : ''"><span>下限</span><input v-model.number="term.minValue" type="number" step="0.01" min="0" max="99999999.99" /></label>
            <label class="editor-field"><span>上限</span><input v-model.number="term.maxValue" type="number" step="0.01" min="0" max="99999999.99" /></label>
            <label v-if="term.kind === 'work_years'" class="editor-field"><span>工作时间单位</span>
              <select :value="term.unit || 'year'" @change="term.unit = ($event.target as HTMLSelectElement).value"><option value="year">年</option><option value="month">月</option></select>
            </label>
          </div>
          <div v-if="term.kind === 'salary'" class="editor-grid">
            <label class="editor-field"><span>币种</span><input v-model.trim="currency" pattern="[A-Z]{3}" maxlength="3" required /></label>
            <label class="editor-field"><span>计薪周期</span><select v-model="period" required><option value="" disabled>请选择</option><option v-for="item in salaryPeriods" :key="item.value" :value="item.value">{{ item.label }}</option></select></label>
          </div>
        </template>
        <label v-else-if="term.kind === 'work_mode' || term.kind === 'employment_type'" class="editor-field editor-value editor-choice" data-editor-primary><span>条件值</span>
          <select v-model="term.label" required>
            <option value="" disabled>请选择</option>
            <option v-for="value in selectValues(term.kind)" :key="value">{{ value }}</option>
          </select>
        </label>
        <label v-else class="editor-field editor-value" :data-editor-primary="grouped ? undefined : ''"><span>{{ term.kind === 'availability' ? '最迟到岗日' : '条件值' }}</span>
          <input v-model.trim="term.label" :type="term.kind === 'availability' ? 'date' : 'text'" maxlength="192" required />
        </label>
        <details v-if="canSetTermExtras(term) || term.kind === 'work_years' && numberValue(term.maxValue) != null" class="editor-extra editor-term-options">
          <summary>{{ hasTermExtras(term) || term.maxSoft ? '条件限制（已设置）' : '添加条件限制' }}</summary>
          <div class="editor-grid">
            <label v-if="proficiencyKinds.includes(term.kind)" class="editor-field"><span>最低熟练度</span>
              <select v-model="term.minProficiencyCode"><option :value="null">不限</option><option v-for="(level, index) in proficiencyOptions.slice(1)" :key="level" :value="index + 1">{{ level }}</option></select>
            </label>
            <label v-if="experienceThresholdKinds.includes(term.kind)" class="editor-field"><span>最少相关年限</span><input v-model.number="term.minValue" type="number" step="0.01" min="0" max="99" /></label>
            <label v-if="recencyKinds.includes(term.kind)" class="editor-field"><span>近期要求（距今月数）</span><input v-model.number="term.recencyMonths" type="number" step="1" min="1" max="1200" /></label>
          </div>
          <label v-if="term.kind === 'work_years' && numberValue(term.maxValue) != null" class="editor-check"><input v-model="term.maxSoft" type="checkbox" /> 超过工龄上限时仅提示</label>
        </details>
      </div>
      <button v-if="grouped && terms.length < 8" class="text-button" type="button" @click="terms.push(draft())">添加子条件</button>
      <div v-if="!isOpportunity" class="editor-grid editor-routing">
        <label class="editor-field"><span>条件层级</span>
          <select v-model="tier" required>
            <option v-for="[value, label] in tiers" :key="value" :value="value">{{ label }}</option>
          </select>
        </label>
        <label class="editor-field"><span>优先级</span>
          <select v-model="priority"><option v-for="code in ([3, 2, 1] as const)" :key="code" :value="code">{{ jobPortraitPriorities[code] }}</option></select>
        </label>
      </div>
      <details v-if="!isOpportunity && !grouped" ref="advancedDetails" class="editor-extra editor-more">
        <summary>更多设置</summary>
        <div class="editor-settings">
          <label v-if="original" class="editor-field"><span>改变条件类型</span>
            <select :value="main.kind" @change="setKind(main, ($event.target as HTMLSelectElement).value as Kind)">
              <option v-for="type in typesFor(main)" :key="type.kind" :value="type.kind">{{ type.facetName || type.label }}</option>
            </select>
          </label>
          <button class="text-button" type="button" @click="enableGrouping">改为条件组</button>
        </div>
      </details>
      <p v-if="error || localError" class="editor-error" role="alert">{{ error || localError }}</p>
      <footer class="editor-actions">
        <button type="button" class="register-button" @click="cancel">取消</button>
        <button type="submit" class="register-button primary">{{ saving ? '正在保存…' : '保存' }}</button>
      </footer>
    </fieldset>
  </form>
</template>

<style scoped>
.portrait-editor { container-type: inline-size; box-sizing: border-box; padding: 8px; background: var(--desk); border: 1px solid var(--rule); border-radius: 8px; }
.portrait-editor:has(.editor-inline) { max-inline-size: min(100%, 43rem); }
.portrait-editor:has(.editor-inline .editor-choice) { max-inline-size: min(100%, 32rem); }
fieldset, .editor-term { display: grid; gap: 8px; min-inline-size: 0; }
fieldset { padding: 0; margin: 0; border: 0; }
.editor-term-grouped { padding: 8px; background: var(--paper); border: 1px solid var(--rule); border-radius: 6px; }
.editor-term-heading, .editor-actions { display: flex; align-items: center; justify-content: space-between; gap: 8px; }
.editor-actions { justify-content: flex-end; flex-wrap: wrap; }
.editor-actions .register-button { min-block-size: 28px; padding: 3px 8px; }
.editor-grid { display: grid; grid-template-columns: repeat(auto-fit, minmax(min(100%, 7rem), 1fr)); gap: 8px; }
.editor-field { display: grid; gap: 3px; min-inline-size: 0; }
.editor-field span, .editor-note { color: var(--quiet); font-size: var(--font-size-meta); }
.editor-field :is(input, select) { box-sizing: border-box; width: 100%; min-inline-size: 0; min-block-size: 28px; }
.editor-check { display: flex; align-items: center; gap: 6px; }
.editor-note, .editor-error { margin: 0; }
.editor-error { color: var(--candidate-orange); }
.editor-extra summary { width: fit-content; cursor: pointer; color: var(--accent); font-size: var(--font-size-meta); }
.editor-extra[open] > summary { margin-block-end: 6px; }
.editor-settings { display: grid; gap: 6px; }
@container (min-width: 480px) {
  .editor-inline {
    grid-template-columns: minmax(0, 1fr) max-content max-content;
    grid-template-rows: auto auto;
    align-items: end;
  }
  .editor-inline > .editor-term { display: contents; }
  .editor-inline .editor-value { grid-column: 1; grid-row: 1; }
  .editor-inline .editor-routing {
    grid-column: 2; grid-row: 1;
    grid-template-columns: minmax(5.25rem, auto) minmax(4rem, auto);
  }
  .editor-inline .editor-actions { grid-column: 3; grid-row: 1; }
  .editor-inline > :is(.editor-extra, .editor-error), .editor-inline .editor-term-options { grid-column: 1 / -1; }
  .editor-inline .editor-bounds { grid-template-columns: repeat(3, minmax(0, 1fr)); }
}
fieldset > .text-button, .editor-settings > .text-button { justify-self: start; }
</style>
