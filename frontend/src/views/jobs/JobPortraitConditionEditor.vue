<script setup lang="ts">
import { computed, ref, useId } from 'vue'
import { jobPortraitPriorities, jobPortraitTiers, type JobPortraitCondition, type JobPortraitEdit } from '../../api/jobs'
import type { components } from '../../api/schema'
import { educationLevels } from './jobProfileFields'

type Term = components['schemas']['JobPortraitTerm-Input']
type Kind = Term['kind']
type Draft = Term & { key: number }
const props = defineProps<{
  condition?: JobPortraitCondition
  types: components['schemas']['JobPortraitType'][]
  saving: boolean
  error: string
}>()
const emit = defineEmits<{ save: [condition: JobPortraitEdit]; cancel: [] }>()
const id = useId()
const original = props.condition
const degreeOptions = educationLevels.map(([, label]) => label)
const proficiencyOptions = ['无门槛', '了解', '掌握', '熟练', '精通', '专家']
const tiers = Object.entries(jobPortraitTiers)
const opportunityKinds: Kind[] = ['work_city', 'work_mode', 'employment_type', 'availability', 'salary']
const proficiencyKinds: Kind[] = ['skill', 'tool', 'method', 'language']
const scopedKinds: Kind[] = ['role', 'function', 'responsibility_scope', 'industry', 'company', 'business_domain',
  'client_sector', 'experience', 'project', 'achievement', 'skill', 'tool', 'method']
const recencyKinds: Kind[] = ['industry', 'role', 'function', 'project', 'experience', 'skill', 'tool', 'method']
const experienceThresholdKinds: Kind[] = ['industry', 'role', 'skill', 'tool', 'method']
const reviewKinds: Kind[] = ['candidate_stage', 'work_schedule', 'risk', 'other']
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
const terms = ref(original?.rule?.terms.map(term => draft(term)) ?? [draft(), draft()])
const enabled = ref(original?.enabled ?? true)
const grouped = ref(Boolean(original?.rule))
const operator = ref(original?.rule?.operator ?? 'all')
const sameExperience = ref(original?.rule?.sameExperience ?? false)
const tier = ref<JobPortraitEdit['tier']>(original?.tier ?? 'hard')
const priority = ref<JobPortraitEdit['priority']>(original?.priority ?? 2)
const localError = ref('')
const isOpportunity = computed(() => opportunityKinds.includes(main.value.kind))
const typesFor = (term: Draft) => props.types.filter(type => type.kind === term.kind || (
  !reviewKinds.includes(type.kind) && (!grouped.value || !opportunityKinds.includes(type.kind))
  && (!original || !opportunityKinds.includes(type.kind))
))
const canGroupByExperience = computed(() => terms.value.every(term => scopedKinds.includes(term.kind)))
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

function serialize(term: Draft): Term {
  const { kind } = term
  const value: Term = { kind, label: term.label.trim(), maxSoft: false, recencyMonths: term.recencyMonths || null }
  if (kind === 'education') {
    if (!term.minValue) throw new Error('请选择最低学历。')
    return { ...value, label: `${degreeOptions[Number(term.minValue) - 1]}及以上`, minValue: term.minValue, unit: 'degree' }
  }
  const yearsThreshold = experienceThresholdKinds.includes(kind) && numberValue(term.minValue) != null
  if (kind === 'work_years' || kind === 'salary' || yearsThreshold) {
    const minValue = numberValue(term.minValue)
    const maxValue = yearsThreshold ? null : numberValue(term.maxValue)
    if (minValue == null && maxValue == null) throw new Error('请填写下限或上限。')
    if (minValue != null && maxValue != null && Number(minValue) > Number(maxValue)) throw new Error('下限不能高于上限。')
    const unit = kind === 'salary' ? `${currency.value}/${period.value}` : term.unit || 'year'
    return { ...value, label: value.label || (kind === 'salary' ? '薪资' : '累计工作时间'), minValue, maxValue, unit,
      maxSoft: kind === 'work_years' && maxValue != null && Boolean(term.maxSoft),
      minProficiencyCode: term.minProficiencyCode,
    }
  }
  if (proficiencyKinds.includes(kind) && term.minProficiencyCode) value.minProficiencyCode = term.minProficiencyCode
  if (!value.label) throw new Error('请填写条件值。')
  return value
}

function save() {
  localError.value = ''
  try {
    const fields = { conditionId: original?.id, tier: isOpportunity.value ? 'tag' as const : tier.value, priority: priority.value, enabled: enabled.value }
    if (!enabled.value && original) {
      emit('save', { ...fields, kind: original.kind, label: original.label,
        minValue: original.minValue, maxValue: original.maxValue, unit: original.unit,
        maxSoft: original.maxSoft, recencyMonths: original.recencyMonths,
        minProficiencyCode: original.minProficiencyCode, rule: original.rule })
    } else if (grouped.value) {
      emit('save', { ...fields, kind: original?.kind ?? terms.value[0].kind, label: title.value.trim(), maxSoft: false, recencyMonths: original?.recencyMonths,
        rule: { operator: operator.value, sameExperience: operator.value === 'all' && canGroupByExperience.value && sameExperience.value, terms: terms.value.map(serialize) } })
    } else {
      emit('save', { ...fields, ...serialize(main.value), rule: null })
    }
  } catch (error) {
    localError.value = error instanceof Error ? error.message : '请检查条件内容。'
  }
}
</script>

<template>
  <form class="portrait-editor" :aria-labelledby="`${id}-heading`" tabindex="-1" @submit.prevent="save">
    <h5 :id="`${id}-heading`">{{ original ? '校准条件' : '新增画像条件' }}</h5>
    <slot />
    <fieldset :disabled="saving">
      <label v-if="original" class="editor-check"><input v-model="enabled" type="checkbox" /> 启用此条件</label>
      <template v-if="enabled">
        <div class="editor-grid">
          <label v-if="!isOpportunity" class="editor-field"><span :id="`${id}-tier`">条件层级</span>
            <select v-model="tier" :aria-labelledby="`${id}-tier`"><option v-for="[value, label] in tiers" :key="value" :value="value">{{ label }}</option></select>
          </label>
          <label class="editor-field"><span :id="`${id}-priority`">优先级</span>
            <select v-model="priority" :aria-labelledby="`${id}-priority`">
              <option v-for="code in ([3, 2, 1] as const)" :key="code" :value="code">{{ jobPortraitPriorities[code] }}</option>
            </select>
          </label>
        </div>
        <button v-if="!isOpportunity && tier === 'hard'" class="text-button" type="button" @click="tier = 'preferred'">放宽为优先条件</button>
        <label v-if="!isOpportunity" class="editor-check"><input v-model="grouped" type="checkbox" /> 使用条件组</label>
        <template v-if="grouped">
          <label class="editor-field"><span>条件组名称</span><input v-model.trim="title" maxlength="192" required /></label>
          <label class="editor-field"><span :id="`${id}-operator`">组合方式</span>
            <select v-model="operator" :aria-labelledby="`${id}-operator`"><option value="all">全部满足</option><option value="any">任一满足</option></select>
          </label>
          <label v-if="canGroupByExperience && operator === 'all'" class="editor-check"><input v-model="sameExperience" type="checkbox" /> 在同一段经历中满足</label>
        </template>
        <div v-for="(term, index) in (grouped ? terms : [main])" :key="term.key" class="editor-term" :class="{ 'editor-term-grouped': grouped }">
          <div v-if="grouped" class="editor-term-heading">
            <strong>子条件 {{ index + 1 }}</strong>
            <button v-if="terms.length > 2" class="text-button" type="button" :aria-label="`删除子条件 ${index + 1}`" @click="terms.splice(index, 1)">删除</button>
          </div>
          <label class="editor-field"><span>条件名称</span>
            <select :value="term.kind" :disabled="isOpportunity && Boolean(original)" @change="setKind(term, ($event.target as HTMLSelectElement).value as Kind)">
              <option v-for="type in typesFor(term)" :key="type.kind" :value="type.kind">{{ type.facetName || type.label }}</option>
            </select>
          </label>
          <label v-if="term.kind === 'education'" class="editor-field"><span>最低学历</span>
            <select v-model="term.minValue" required><option :value="null" disabled>请选择</option><option v-for="(level, rank) in degreeOptions" :key="level" :value="rank + 1">{{ level }}及以上</option></select>
          </label>
          <template v-else-if="term.kind === 'work_years' || term.kind === 'salary'">
            <div class="editor-grid">
              <label class="editor-field"><span>下限</span><input v-model.number="term.minValue" type="number" step="0.01" min="0" max="99999999.99" /></label>
              <label class="editor-field"><span>上限</span><input v-model.number="term.maxValue" type="number" step="0.01" min="0" max="99999999.99" /></label>
            </div>
            <label v-if="term.kind === 'work_years'" class="editor-field"><span>工作时间单位</span>
              <select :value="term.unit || 'year'" @change="term.unit = ($event.target as HTMLSelectElement).value"><option value="year">年</option><option value="month">月</option></select>
            </label>
            <div v-else class="editor-grid">
              <label class="editor-field"><span>币种</span><input v-model.trim="currency" pattern="[A-Z]{3}" maxlength="3" required /></label>
              <label class="editor-field"><span>计薪周期</span><select v-model="period" required><option value="" disabled>请选择</option><option v-for="item in salaryPeriods" :key="item.value" :value="item.value">{{ item.label }}</option></select></label>
            </div>
            <label v-if="term.kind === 'work_years' && numberValue(term.maxValue) != null" class="editor-check"><input v-model="term.maxSoft" type="checkbox" /> 超过工龄上限时仅提示</label>
          </template>
          <label v-else-if="term.kind === 'work_mode' || term.kind === 'employment_type'" class="editor-field"><span>条件值</span>
            <select v-model="term.label" required><option value="" disabled>请选择</option><option v-for="value in (term.kind === 'work_mode' ? ['现场', '混合', '远程'] : ['全职', '兼职', '实习', '合同用工'])" :key="value">{{ value }}</option></select>
          </label>
          <label v-else class="editor-field"><span>{{ term.kind === 'availability' ? '最迟到岗日' : '条件值' }}</span>
            <input v-model.trim="term.label" :type="term.kind === 'availability' ? 'date' : 'text'" maxlength="192" required />
          </label>
          <label v-if="proficiencyKinds.includes(term.kind)" class="editor-field"><span>最低熟练度</span>
            <select v-model="term.minProficiencyCode"><option :value="null">不限</option><option v-for="(level, index) in proficiencyOptions.slice(1)" :key="level" :value="index + 1">{{ level }}</option></select>
          </label>
          <label v-if="experienceThresholdKinds.includes(term.kind)" class="editor-field"><span>最少相关年限（选填）</span><input v-model.number="term.minValue" type="number" step="0.01" min="0" max="99" /></label>
          <label v-if="recencyKinds.includes(term.kind)" class="editor-field"><span>近期要求（距今月数，选填）</span><input v-model.number="term.recencyMonths" type="number" step="1" min="1" max="1200" /></label>
        </div>
        <button v-if="grouped && terms.length < 8" class="text-button" type="button" @click="terms.push(draft())">添加子条件</button>
      </template>
      <p v-else class="editor-note">保存后此条件将退出筛选和推荐。</p>
      <p v-if="error || localError" class="editor-error" role="alert">{{ error || localError }}</p>
      <footer class="editor-actions">
        <button type="button" class="register-button" @click="emit('cancel')">取消</button>
        <button type="submit" class="register-button primary">{{ saving ? '正在保存…' : '保存并生效' }}</button>
      </footer>
    </fieldset>
  </form>
</template>

<style scoped>
.portrait-editor { padding: 12px; background: var(--desk); border: 1px solid var(--rule); border-radius: 8px; }
h5 { margin: 0 0 10px; color: var(--ink); font-size: var(--font-size-section); }
fieldset, .editor-term { display: grid; gap: 9px; min-inline-size: 0; }
fieldset { padding: 0; margin: 0; border: 0; }
.editor-term-grouped { padding: 9px; background: var(--paper); border: 1px solid var(--rule); border-radius: 6px; }
.editor-term-heading, .editor-actions { display: flex; align-items: center; justify-content: space-between; gap: 8px; }
.editor-actions { justify-content: flex-end; flex-wrap: wrap; margin-block-start: 4px; }
.editor-grid { display: grid; grid-template-columns: repeat(auto-fit, minmax(min(100%, 7rem), 1fr)); gap: 8px; }
.editor-field { display: grid; gap: 3px; min-inline-size: 0; }
.editor-field span, .editor-note { color: var(--quiet); font-size: var(--font-size-meta); }
.editor-field :is(input, select) { width: 100%; min-inline-size: 0; }
.editor-check { display: flex; align-items: center; gap: 6px; }
.editor-note, .editor-error { margin: 0; }
.editor-error { color: var(--candidate-orange); }
fieldset > .text-button { justify-self: start; }
</style>
