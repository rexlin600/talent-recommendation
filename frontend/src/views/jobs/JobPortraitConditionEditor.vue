<script setup lang="ts">
import { computed, ref, watch } from 'vue'
import { Delete, Plus } from '@element-plus/icons-vue'
import { jobPortraitPriorities, type JobPortraitCondition, type JobPortraitEdit } from '../../api/jobs'
import type { components } from '../../api/schema'
import { fixedLabels } from '../../domain/jobRequirementTiers'
import ConditionEvidenceEditor from './ConditionEvidenceEditor.vue'
import { educationLevels } from './jobProfileFields'

type Term = components['schemas']['JobPortraitTerm-Input']
type Kind = Term['kind']
type Draft = Term & { key: number }
const props = defineProps<{
  condition?: JobPortraitCondition
  definitions?: components['schemas']['FactDefinitionView'][]
  fieldLabel?: string
  types: components['schemas']['JobPortraitType'][]
  saving: boolean
  deleting?: boolean
  error: string
}>()
const emit = defineEmits<{ save: [condition: JobPortraitEdit]; cancel: []; remove: [event: MouseEvent] }>()
const evidenceEditor = ref<InstanceType<typeof ConditionEvidenceEditor>>()
const original = props.condition
const degreeOptions = educationLevels.map(([, label]) => label)
const proficiencyOptions = ['无门槛', '了解', '掌握', '熟练', '精通', '专家']
const tierOptions = [
  ['hard', '硬性条件'],
  ['preferred', '优先条件'],
  ['tag', '加分项'],
] as const
const opportunityKinds: Kind[] = ['work_city', 'work_mode', 'employment_type', 'availability', 'salary']
const proficiencyKinds: Kind[] = ['skill', 'tool', 'method', 'language']
const scopedKinds: Kind[] = [
  'role',
  'function',
  'responsibility_scope',
  'industry',
  'company',
  'business_domain',
  'client_sector',
  'experience',
  'project',
  'achievement',
  'skill',
  'tool',
  'method',
]
const recencyKinds: Kind[] = [
  'industry',
  'role',
  'function',
  'project',
  'experience',
  'skill',
  'tool',
  'method',
]
const experienceThresholdKinds: Kind[] = ['industry', 'role', 'skill', 'tool', 'method']
const nonRuleKinds: Kind[] = ['candidate_stage', 'work_schedule', 'risk', 'other', ...opportunityKinds]
let nextKey = 0

function draft(seed?: Term, kind: Kind = 'skill'): Draft {
  return {
    key: nextKey++,
    kind: seed?.kind ?? kind,
    label: seed?.label ?? '',
    unit: seed?.unit ?? null,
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
const terms = ref(
  original?.rule?.terms.map(term => {
    const entry = draft(term)
    originalTerms.set(entry.key, term)
    return entry
  }) ?? [draft(), draft()],
)
const grouped = ref(Boolean(original?.rule))
const operator = ref(original?.rule?.operator ?? 'all')
const sameExperience = ref(original?.rule?.sameExperience ?? false)
const tier = ref<JobPortraitEdit['tier']>(original?.tier ?? 'preferred')
const hardDimension = computed(() => {
  const kinds = grouped.value ? terms.value.map(term => term.kind) : [main.value.kind]
  if (grouped.value && original) kinds.push(original.kind)
  if (kinds.every(kind => kind === 'current_location' || kind === 'expected_city')) return 'city'
  return ['education', 'work_years'].find(kind => kinds.every(value => value === kind))
})
const tiers = computed(() => tierOptions.filter(([key]) => key !== 'hard' || hardDimension.value))
watch(
  hardDimension,
  value => {
    if (!value && tier.value === 'hard') tier.value = 'preferred'
  },
  { immediate: true },
)
const cityGroup = computed(() => grouped.value && tier.value === 'hard' && hardDimension.value === 'city')
watch(
  cityGroup,
  value => {
    if (value) operator.value = 'any'
  },
  { immediate: true },
)
const priority = ref<JobPortraitEdit['priority']>(original?.priority ?? 2)
const localError = ref('')
const originalTravel = original?.kind === 'work_schedule' ? original.label : ''
const initialDays = originalTravel.match(/^接受每月出差至少(\d+)天$/u)?.[1]
const travelDays = ref<number | ''>(initialDays ? Number(initialDays) : '')
const travelMode = ref<'original' | 'accept' | 'days'>(
  initialDays ? 'days' : originalTravel && originalTravel !== '接受出差' ? 'original' : 'accept',
)
const isOpportunity = computed(() => opportunityKinds.includes(main.value.kind))
const typesFor = (term: Draft) =>
  props.types.filter(
    type =>
      (type.kind === term.kind && type.kind !== 'other') ||
      (!nonRuleKinds.includes(type.kind) &&
        (type.kind !== 'school_tier' || Boolean(props.definitions?.length))) ||
      (!grouped.value && type.kind === 'work_schedule'),
  )
const typeLabel = (type: components['schemas']['JobPortraitType']) => {
  if (type.kind === 'work_schedule') return '出差'
  if (type.kind === 'expected_city' || type.kind === 'current_location') return fixedLabels[type.kind]
  return type.facetName || type.label
}
const canGroupByExperience = computed(() => terms.value.every(term => scopedKinds.includes(term.kind)))
const canSetTermExtras = (term: Draft) =>
  proficiencyKinds.includes(term.kind) ||
  experienceThresholdKinds.includes(term.kind) ||
  recencyKinds.includes(term.kind)
function enableGrouping() {
  // Seed the first subcondition with what the recruiter was already editing.
  if (!original?.rule && terms.value.every(term => !term.label)) {
    terms.value = [draft(main.value), draft(undefined, main.value.kind)]
    if (!title.value.trim()) title.value = main.value.label
  }
  grouped.value = true
}
function cancel() {
  if (!props.saving) emit('cancel')
}
function selectValues(kind: Kind) {
  const choices = kind === 'work_mode' ? ['现场', '混合', '远程'] : ['全职', '兼职', '实习', '合同用工']
  return original?.kind === kind && !choices.includes(original.label) ? [original.label, ...choices] : choices
}
const salaryPeriods = ['月', '年', '日', '小时'].map((label, index) => ({
  label,
  value: ['month', 'year', 'day', 'hour'][index],
}))
const currency = ref(main.value.unit?.match(/^[A-Z]{3}/)?.[0] || 'CNY')
const period = ref(main.value.unit?.split('/')[1] || '')

if (main.value.kind === 'availability')
  main.value.label = main.value.label.match(/\d{4}-\d{2}-\d{2}/)?.[0] ?? ''

function setKind(term: Draft, kind: Kind) {
  const { key } = term
  Object.assign(term, draft(undefined, kind), { key })
  if (term === main.value) {
    currency.value = 'CNY'
    period.value = ''
    travelMode.value = 'accept'
    travelDays.value = ''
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
  const opportunityValue =
    kind === 'availability' ? prior?.label?.match(/\d{4}-\d{2}-\d{2}/)?.[0] : prior?.label
  const sameSalaryUnit = kind !== 'salary' || prior?.unit === `${currency.value}/${period.value}`
  if (
    prior?.label &&
    prior.kind === kind &&
    opportunityValue === term.label &&
    (prior.minValue == null ? null : Number(prior.minValue)) === minValue &&
    (prior.maxValue == null ? null : Number(prior.maxValue)) === maxValue &&
    prior.unit === term.unit &&
    sameSalaryUnit &&
    (prior.recencyMonths ?? null) === recencyMonths &&
    (prior.minProficiencyCode ?? null) === (term.minProficiencyCode ?? null) &&
    Boolean(prior.maxSoft) === Boolean(term.maxSoft)
  ) {
    // Preserve the stored label and typed values for tier/priority-only updates.
    return {
      kind,
      label: prior.label,
      minValue: prior.minValue,
      maxValue: prior.maxValue,
      unit: prior.unit,
      maxSoft: Boolean(prior.maxSoft),
      recencyMonths: prior.recencyMonths,
      minProficiencyCode: prior.minProficiencyCode,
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
    if (minValue != null && upperBound != null && Number(minValue) > Number(upperBound))
      throw new Error('下限不能高于上限。')
    if (yearsThreshold && !value.label) throw new Error('请填写条件值。')
    const unit = kind === 'salary' ? `${currency.value}/${period.value}` : term.unit || 'year'
    return {
      ...value,
      label: value.label || (kind === 'salary' ? '薪资' : '累计工作时间'),
      minValue,
      maxValue: upperBound,
      unit,
      maxSoft: kind === 'work_years' && upperBound != null && Boolean(term.maxSoft),
      minProficiencyCode: term.minProficiencyCode,
    }
  }
  if (proficiencyKinds.includes(kind) && term.minProficiencyCode)
    value.minProficiencyCode = term.minProficiencyCode
  if (!value.label) throw new Error('请填写条件值。')
  return value
}

function save() {
  if (props.saving) return
  localError.value = ''
  try {
    const selectedTier = isOpportunity.value ? 'tag' : tier.value
    const fields = {
      conditionId: original?.id,
      tier: selectedTier,
      priority: priority.value,
      enabled: true,
      ruleSpec: evidenceEditor.value?.specification() ?? (original?.ruleSpec ? null : undefined),
    }
    if (grouped.value) {
      const label = title.value.trim()
      if (!label) throw new Error('请填写条件组名称。')
      emit('save', {
        ...fields,
        kind: original?.kind ?? terms.value[0].kind,
        label,
        maxSoft: false,
        recencyMonths: original?.recencyMonths,
        rule: {
          operator: operator.value,
          sameExperience: operator.value === 'all' && canGroupByExperience.value && sameExperience.value,
          terms: terms.value.map(term => serialize(term, originalTerms.get(term.key))),
        },
      })
    } else {
      if (main.value.kind === 'work_schedule') {
        const days = Number(travelDays.value)
        if (travelMode.value === 'days' && (!Number.isInteger(days) || days < 1 || days > 31)) {
          throw new Error('请填写每月 1 到 31 天之间的整数。')
        }
        main.value.label =
          travelMode.value === 'original'
            ? originalTravel
            : travelMode.value === 'days'
              ? `接受每月出差至少${days}天`
              : '接受出差'
      }
      emit('save', { ...fields, ...serialize(main.value, original), rule: null })
    }
  } catch (error) {
    localError.value = error instanceof Error ? error.message : '请检查条件内容。'
  }
}
</script>

<template>
  <form
    class="portrait-editor"
    :aria-label="original ? `编辑 ${fieldLabel || '条件'}` : '新增画像条件'"
    tabindex="-1"
    @submit.prevent="save"
    @keydown.esc.stop.prevent="cancel"
  >
    <fieldset :disabled="saving || deleting" :class="{ 'editor-single': !grouped && main.kind !== 'salary' }">
      <div v-if="grouped" class="editor-grid">
        <label class="editor-field" data-editor-primary
          ><span>条件组名称</span><input v-model.trim="title" maxlength="192" required
        /></label>
        <label class="editor-field"
          ><span>组合方式</span>
          <select v-model="operator" :disabled="cityGroup">
            <option value="all">全部满足</option>
            <option value="any">任一满足</option>
          </select>
        </label>
      </div>
      <label v-if="grouped && canGroupByExperience && operator === 'all'" class="editor-check">
        <input v-model="sameExperience" type="checkbox" /> 在同一段经历中满足
      </label>
      <div
        v-for="(term, index) in grouped ? terms : [main]"
        :key="term.key"
        class="editor-term"
        :class="{ 'editor-term-grouped': grouped }"
      >
        <div v-if="grouped" class="editor-term-heading">
          <strong>子条件 {{ index + 1 }}</strong>
          <button
            v-if="terms.length > 2"
            class="text-button"
            type="button"
            :aria-label="`删除子条件 ${index + 1}`"
            @click="terms.splice(index, 1)"
          >
            删除
          </button>
        </div>
        <label class="editor-field"
          ><span>条件类型</span>
          <select
            :value="term.kind"
            @change="setKind(term, ($event.target as HTMLSelectElement).value as Kind)"
          >
            <option v-for="type in typesFor(term)" :key="type.kind" :value="type.kind">
              {{ typeLabel(type) }}
            </option>
            <option v-if="!grouped && definitions?.length" value="other">自定义条件（含新增诉求）</option>
          </select>
        </label>
        <label
          v-if="term.kind === 'education'"
          class="editor-field editor-value editor-choice"
          :data-editor-primary="grouped ? undefined : ''"
          ><span>最低学历</span>
          <select v-model="term.minValue" required>
            <option :value="null" disabled>请选择</option>
            <option v-for="(level, rank) in degreeOptions" :key="level" :value="rank + 1">
              {{ level }}及以上
            </option>
          </select>
        </label>
        <template v-else-if="term.kind === 'work_years' || term.kind === 'salary'">
          <div class="editor-grid editor-value editor-bounds">
            <label class="editor-field" :data-editor-primary="grouped ? undefined : ''"
              ><span>下限</span
              ><input v-model.number="term.minValue" type="number" step="0.01" min="0" max="99999999.99"
            /></label>
            <label class="editor-field"
              ><span>上限</span
              ><input v-model.number="term.maxValue" type="number" step="0.01" min="0" max="99999999.99"
            /></label>
            <label v-if="term.kind === 'work_years'" class="editor-field"
              ><span>工作时间单位</span>
              <select
                :value="term.unit || 'year'"
                @change="term.unit = ($event.target as HTMLSelectElement).value"
              >
                <option value="year">年</option>
                <option value="month">月</option>
              </select>
            </label>
          </div>
          <div v-if="term.kind === 'salary'" class="editor-grid">
            <label class="editor-field"
              ><span>币种</span><input v-model.trim="currency" pattern="[A-Z]{3}" maxlength="3" required
            /></label>
            <label class="editor-field"
              ><span>计薪周期</span
              ><select v-model="period" required>
                <option value="" disabled>请选择</option>
                <option v-for="item in salaryPeriods" :key="item.value" :value="item.value">
                  {{ item.label }}
                </option>
              </select></label
            >
          </div>
        </template>
        <label
          v-else-if="term.kind === 'expected_city' || term.kind === 'current_location'"
          class="editor-field editor-value"
          :data-editor-primary="grouped ? undefined : ''"
        >
          <span>{{ fixedLabels[term.kind] }}</span>
          <input
            v-model.trim="term.label"
            type="text"
            placeholder="如 上海市、Paris, France"
            maxlength="128"
            required
          />
        </label>
        <div v-else-if="term.kind === 'work_schedule'" class="editor-grid editor-value editor-travel">
          <label class="editor-field" data-editor-primary>
            <span>出差要求</span>
            <select v-model="travelMode">
              <option v-if="originalTravel && !initialDays && originalTravel !== '接受出差'" value="original">
                {{ originalTravel }}
              </option>
              <option value="accept">接受出差</option>
              <option value="days">指定出差天数</option>
            </select>
          </label>
          <label v-if="travelMode === 'days'" class="editor-field">
            <span>每月至少（天）</span>
            <input v-model.number="travelDays" type="number" min="1" max="31" step="1" required />
          </label>
        </div>
        <label
          v-else-if="term.kind === 'work_mode' || term.kind === 'employment_type'"
          class="editor-field editor-value editor-choice"
          data-editor-primary
          ><span>条件值</span>
          <select v-model="term.label" required>
            <option value="" disabled>请选择</option>
            <option v-for="value in selectValues(term.kind)" :key="value">{{ value }}</option>
          </select>
        </label>
        <label v-else class="editor-field editor-value" :data-editor-primary="grouped ? undefined : ''"
          ><span>{{ term.kind === 'availability' ? '最迟到岗日' : '条件值' }}</span>
          <input
            v-model.trim="term.label"
            :type="term.kind === 'availability' ? 'date' : 'text'"
            maxlength="192"
            required
          />
        </label>
        <div v-if="canSetTermExtras(term)" class="editor-grid editor-term-options">
          <label v-if="proficiencyKinds.includes(term.kind)" class="editor-field"
            ><span>最低熟练度</span>
            <select v-model="term.minProficiencyCode">
              <option :value="null">不限</option>
              <option v-for="(level, index) in proficiencyOptions.slice(1)" :key="level" :value="index + 1">
                {{ level }}
              </option>
            </select>
          </label>
          <label v-if="experienceThresholdKinds.includes(term.kind)" class="editor-field"
            ><span>最少相关年限</span
            ><input v-model.number="term.minValue" type="number" step="0.01" min="0" max="99"
          /></label>
          <label v-if="recencyKinds.includes(term.kind)" class="editor-field"
            ><span>近期要求（距今月数）</span
            ><input v-model.number="term.recencyMonths" type="number" step="1" min="1" max="1200"
          /></label>
        </div>
        <label v-if="term.kind === 'work_years' && numberValue(term.maxValue) != null" class="editor-check"
          ><input v-model="term.maxSoft" type="checkbox" /> 超过工龄上限时仅提示</label
        >
        <p v-if="term.kind === 'expected_city' || term.kind === 'current_location'" class="editor-hint">
          {{
            tier === 'hard'
              ? '期望城市或所在地任一匹配即可。明确限定区县时填写区县。'
              : '只影响排序，不影响推荐资格。'
          }}
          {{ grouped ? '每项填一个地点。' : '多个地点可用条件组选择「任一满足」。' }}
        </p>
        <p v-if="term.kind === 'work_schedule'" class="editor-hint">
          按本人明确的意愿和每月可出差天数补充检索、核实计分。过往出差经历不代表当前意愿。
        </p>
      </div>
      <p
        v-if="
          grouped &&
          operator === 'all' &&
          terms.some(t => t.kind === 'school_tier') &&
          terms.some(t => t.kind === 'major') &&
          terms.every(t => t.kind === 'major' || t.kind === 'school_tier')
        "
        class="editor-hint"
      >
        院校属性与专业须在同一条教育经历中同时满足，整组只计一次分。
      </p>
      <button
        v-if="grouped && terms.length < 8"
        class="text-button add-term"
        type="button"
        @click="terms.push(draft(undefined, terms[0].kind))"
      >
        <Plus aria-hidden="true" />添加子条件
      </button>
      <div v-if="!isOpportunity" class="editor-grid editor-routing">
        <label class="editor-field"
          ><span>条件层级</span>
          <select v-model="tier" required>
            <option v-for="[value, label] in tiers" :key="value" :value="value">{{ label }}</option>
          </select>
        </label>
        <label class="editor-field"
          ><span>优先级</span>
          <select v-model="priority">
            <option v-for="code in [3, 2, 1] as const" :key="code" :value="code">
              {{ jobPortraitPriorities[code] }}
            </option>
          </select>
        </label>
      </div>
      <ConditionEvidenceEditor
        v-if="
          definitions?.length &&
          !isOpportunity &&
          tier !== 'hard' &&
          !['candidate_stage', 'risk'].includes(main.kind)
        "
        :key="main.kind + '/' + grouped"
        ref="evidenceEditor"
        :kind="main.kind"
        :definitions="definitions"
        :grouped="grouped"
        :initial="
          original?.kind === main.kind && Boolean(original?.rule) === grouped ? original?.ruleSpec : null
        "
      />
      <p v-if="error || localError" class="editor-error" role="alert">{{ error || localError }}</p>
      <footer class="editor-actions">
        <button
          v-if="original"
          type="button"
          class="text-button remove-condition"
          :aria-label="'删除 ' + fieldLabel + ' ' + original.label"
          @click="emit('remove', $event)"
        >
          <Delete aria-hidden="true" />删除条件
        </button>
        <button
          v-if="!isOpportunity && !grouped && !nonRuleKinds.includes(main.kind)"
          class="text-button"
          type="button"
          @click="enableGrouping"
        >
          改为条件组
        </button>
        <span class="editor-space" />
        <button type="button" class="register-button" @click="cancel">取消</button>
        <button type="submit" class="register-button primary">
          {{ saving && !deleting ? '正在保存…' : '保存' }}
        </button>
      </footer>
    </fieldset>
  </form>
</template>

<style scoped>
.portrait-editor {
  container: portrait-editor / inline-size;
  min-inline-size: 0;
  padding: 14px;
  background: color-mix(in srgb, var(--accent-soft) 55%, var(--paper));
  border: 1px solid color-mix(in srgb, var(--accent) 32%, var(--paper));
  border-radius: 9px;
}
fieldset,
.editor-term {
  display: grid;
  gap: 12px;
  min-inline-size: 0;
}
fieldset {
  padding: 0;
  margin: 0;
  border: 0;
}
.editor-term-grouped {
  padding-block-start: 10px;
  border-block-start: 1px solid color-mix(in srgb, var(--accent) 17%, var(--paper));
}
.editor-term-heading,
.editor-actions {
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: 10px;
}
.editor-actions {
  flex-wrap: wrap;
}
.editor-space {
  flex: 1 0 0;
}
.editor-actions .register-button {
  min-inline-size: 60px;
}
.editor-grid {
  display: grid;
  grid-template-columns: repeat(auto-fit, minmax(min(100%, 7rem), 1fr));
  gap: 10px;
}
.editor-field {
  display: grid;
  align-content: start;
  gap: 5px;
  min-width: 0;
}
.editor-field > span {
  color: var(--quiet);
  font-size: var(--font-size-meta);
}
.editor-field :is(input, select) {
  inline-size: 100%;
  min-inline-size: 0;
  min-block-size: var(--control-height);
}
.editor-field input {
  border: 1px solid var(--control-border);
  border-radius: 6px;
  padding-inline: 9px;
  background: var(--paper);
}
.editor-check {
  display: flex;
  align-items: center;
  gap: 6px;
}
.editor-check input {
  accent-color: var(--accent);
}
.editor-error {
  margin: 0;
  color: var(--candidate-red);
}
.editor-hint {
  grid-column: 1 / -1;
  margin: 0;
  color: var(--quiet);
  font-size: var(--font-size-meta);
}
.remove-condition,
.add-term {
  display: inline-flex;
  align-items: center;
  gap: 5px;
  justify-self: start;
}
.remove-condition {
  color: var(--candidate-red);
}
.editor-actions svg,
.add-term svg {
  inline-size: 14px;
  block-size: 14px;
}
@container portrait-editor (min-width: 29rem) {
  .editor-term {
    grid-template-columns: minmax(8rem, 1fr) minmax(0, 2fr);
  }
  .editor-term
    > :is(
      .editor-term-heading,
      .editor-term-options,
      .editor-check,
      .editor-grid:not(.editor-bounds, .editor-travel)
    ) {
    grid-column: 1 / -1;
  }
  .editor-bounds {
    grid-template-columns: repeat(3, minmax(0, 1fr));
  }
}
@container portrait-editor (min-width: 39rem) {
  .editor-single {
    grid-template-columns: minmax(0, 1.1fr) minmax(0, 1.6fr) minmax(12rem, 1.5fr);
  }
  .editor-single > .editor-term {
    display: contents;
  }
  .editor-single .editor-routing {
    grid-column: 3;
    grid-row: 1;
    grid-template-columns: minmax(6rem, 1.3fr) minmax(4.5rem, 1fr);
  }
  .editor-single .editor-bounds {
    grid-template-columns: repeat(3, minmax(0, 1fr));
  }
  .editor-single:has(.editor-bounds) {
    grid-template-columns: minmax(0, 1fr) minmax(0, 2.5fr) minmax(12rem, 1.6fr);
  }
  .editor-single :is(.editor-error, .editor-actions, .editor-term-options, .editor-check) {
    grid-column: 1 / -1;
  }
}
@container portrait-editor (max-width: 25rem) {
  .editor-actions {
    display: grid;
    grid-template-columns: repeat(2, minmax(0, 1fr));
    gap: 8px;
  }
  .editor-actions > .text-button {
    min-block-size: 30px;
    justify-self: start;
  }
  .editor-actions > .text-button:nth-last-child(4) {
    justify-self: end;
  }
  .editor-space {
    display: none;
  }
  .editor-actions .register-button:nth-last-child(2) {
    grid-column: 1;
  }
  .editor-actions .register-button {
    min-inline-size: 0;
  }
  .editor-routing {
    grid-template-columns: repeat(2, minmax(0, 1fr));
  }
}
</style>
