<script setup lang="ts">
import { computed, ref, watch } from 'vue'
import type { components } from '../../api/schema'
import { sections as sectionNames } from '../recommendations/parallelPresentation'
type S = components['schemas']
type Spec = S['ConditionRuleSpec-Input']
type Section = S['FactDefinitionView']['sections'][number]
const props = defineProps<{
  kind: string
  grouped: boolean
  definitions: S['FactDefinitionView'][]
  initial?: S['ConditionRuleSpec-Output'] | null
}>()
const seed = props.initial
const enabled = ref(!!seed || props.kind === 'other')
const purpose = ref<Spec['purpose']>(seed?.purpose ?? 'score')
const recall = ref(seed?.allowRecall ?? true)
const part = ref(seed?.part ?? '')
const phrases = ref(seed?.phrases?.join('、') ?? '')
const standardValues = ref(seed?.values?.join('、') ?? '')
const record = ref(seed?.sameRecord ?? false)
const evidence = ref(seed?.evidenceRequirement ?? '')
const semantic = ref(seed?.experienceQuery ?? '')
const minimum = ref<number | ''>(seed?.minimum == null ? '' : Number(seed.minimum))
const maximum = ref<number | ''>(seed?.maximum == null ? '' : Number(seed.maximum))
const since = ref(seed?.onOrAfter ?? '')
const chosen = ref<Section[]>(seed?.sections ?? [])
const definition = computed(() => props.definitions.find(d => d.part === part.value))
const options = computed(() => definition.value?.sections ?? (Object.keys(sectionNames) as Section[]))
const useQuery = computed(() => purpose.value === 'recall' || (purpose.value === 'score' && recall.value))
const canAsk = computed(
  () =>
    (!definition.value || definition.value.semantic) &&
    [
      'role',
      'function',
      'project',
      'industry',
      'other',
      'experience',
      'business_domain',
      'achievement',
      'responsibility_scope',
      'client_sector',
    ].includes(props.kind) &&
    chosen.value.length &&
    chosen.value.every(key => key === 'work' || key === 'project'),
)
watch(part, () => {
  chosen.value = [...(definition.value?.sections ?? [])]
  minimum.value = maximum.value = ''
  since.value = standardValues.value = semantic.value = ''
})
const split = (s: string) => [
  ...new Set(
    s
      .split(/[、,，;\n；]/)
      .map(x => x.trim())
      .filter(Boolean),
  ),
]
function specification(): Spec | null {
  if (!enabled.value && props.kind !== 'other') return null
  const d = definition.value
  if (part.value && !d) throw new Error('事实属性已变更，请重新选择。')
  const values = d?.operator === 'in' ? split(standardValues.value) : []
  if (d?.operator === 'in' && !values.length) throw new Error('请填写可接受的编码值。')
  if (d?.operator === 'range' && minimum.value === '' && maximum.value === '')
    throw new Error('请填写要核实的数值范围。')
  if (minimum.value !== '' && maximum.value !== '' && maximum.value < minimum.value)
    throw new Error('范围下限不能高于上限。')
  if (props.kind === 'other' && !d && purpose.value !== 'review' && evidence.value.trim().length < 2)
    throw new Error('首次提出的条件需要填写核实依据。')
  if (useQuery.value && split(phrases.value).length > 12) throw new Error('每条条件最多 12 个词组。')
  return {
    version: 1,
    purpose: purpose.value,
    allowRecall: useQuery.value,
    sameRecord: record.value,
    evidenceRequirement: evidence.value.trim() || null,
    sections: chosen.value,
    phrases: useQuery.value ? split(phrases.value) : [],
    experienceQuery: useQuery.value && canAsk.value ? semantic.value.trim() || null : null,
    factCode: d?.code,
    part: d?.part,
    operator: d?.operator ?? 'evidence',
    unit: d?.unit,
    minimum: minimum.value === '' ? null : minimum.value,
    maximum: maximum.value === '' ? null : maximum.value,
    onOrAfter: since.value || null,
    values,
  }
}
defineExpose({ specification })
</script>

<template>
  <section class="spec" aria-label="补充检索与核实依据">
    <label v-if="kind !== 'other'" class="tick"
      ><input v-model="enabled" type="checkbox" />自定义检索与核实依据</label
    >
    <strong v-else>新增条件 · 从已采纳资料中核实</strong>
    <template v-if="enabled">
      <div class="line">
        <label
          >条件用途
          <select v-model="purpose">
            <option value="score">核实并计分</option>
            <option value="recall">仅补充召回</option>
            <option value="review">仅提示核实</option>
          </select>
        </label>
        <label v-if="!grouped"
          >事实属性
          <select v-model="part">
            <option value="">按原文核实（含首次提出的条件）</option>
            <option v-for="d in definitions" :key="d.code + d.part" :value="d.part">{{ d.title }}</option>
          </select>
        </label>
      </div>
      <label v-if="definition?.part === 'accepted'"
        >本人出差意愿
        <select v-model="standardValues" required>
          <option value="" disabled>请选择</option>
          <option value="true">接受</option>
          <option value="false">不接受</option>
        </select>
      </label>
      <label v-else-if="definition?.operator === 'in'"
        >{{ definition.title }} · 可接受的标准编码，多个用顿号分隔
        <input
          v-model.trim="standardValues"
          required
          :placeholder="part === 'license_class' ? '例如 C1、C2' : '按目录编号或标准编码填写'"
        />
      </label>
      <div v-else-if="definition?.operator === 'range'" class="line">
        <label
          >下限（{{ definition.unit === 'stores' ? '家' : '天/月' }}）
          <input v-model.number="minimum" type="number" min="0" :max="part === 'max_days' ? 31 : undefined" />
        </label>
        <label
          >上限（含）<input
            v-model.number="maximum"
            type="number"
            min="0"
            :max="part === 'max_days' ? 31 : undefined"
        /></label>
      </div>
      <label v-else-if="definition?.operator === 'on_or_after'"
        >有效期不早于<input v-model="since" type="date" required
      /></label>
      <div>
        <span>证据章节 · 留空采用该条件的默认范围</span>
        <div class="checks">
          <label v-for="key in options" :key="key" class="tick">
            <input v-model="chosen" type="checkbox" :value="key" />{{ sectionNames[key] }}
          </label>
        </div>
      </div>
      <label
        >核实依据
        <input
          v-model="evidence"
          minlength="2"
          maxlength="256"
          placeholder="哪项本人记录可以证明满足这条要求"
        />
      </label>
      <label class="tick"><input v-model="record" type="checkbox" />所有要求须在同一条来源记录中成立</label>
      <label v-if="purpose === 'score'" class="tick"
        ><input v-model="recall" type="checkbox" />允许补充召回</label
      >
      <template v-if="useQuery">
        <label
          >原文检索词 · 多个用顿号分隔
          <input v-model="phrases" placeholder="填写原文可能出现的具体词组或别名" />
        </label>
        <label v-if="canAsk"
          >相似经历检索句（可选）
          <input
            v-model="semantic"
            minlength="4"
            maxlength="192"
            placeholder="描述本人执行的工作动作和业务对象"
          />
        </label>
        <small v-else>相似经历检索仅用于本人工作行为。可选择任职或项目章节，证照和意愿按直接依据核实。</small>
      </template>
      <small>未找到本人依据时保留未知，不据此淘汰人选。</small>
    </template>
  </section>
</template>

<style scoped>
.spec {
  display: grid;
  grid-column: 1 / -1;
  gap: 10px;
  padding: 10px 0;
  border-top: 1px solid var(--rule);
  min-width: 0;
}
.line {
  display: grid;
  gap: 10px;
  grid-template-columns: repeat(auto-fit, minmax(min(100%, 12rem), 1fr));
}
label {
  display: grid;
  min-width: 0;
  gap: 5px;
}
.checks,
.tick {
  display: flex;
  align-items: center;
  flex-wrap: wrap;
  gap: 4px;
}
.checks {
  gap: 6px 14px;
  margin-top: 4px;
}
input:not([type='checkbox']),
select {
  padding: 6px 8px;
  min-width: 0;
  width: 100%;
  background: var(--paper);
  border: 1px solid var(--control-border);
  border-radius: 4px;
  color: var(--ink);
}
small {
  color: var(--quiet);
}
</style>
