<script setup lang="ts">
import { computed } from 'vue'
import type { components } from '../../api/schema'

type ConfidenceCandidate = components['schemas']['ExperienceConfidenceCandidate']
type ScoredCandidate = components['schemas']['ExperienceClassificationCandidate']
const props = defineProps<{
  industries: ConfidenceCandidate[]
  positions: ConfidenceCandidate[]
  functions: ScoredCandidate[]
  skills: ScoredCandidate[]
  showPendingSkill?: boolean
}>()
const relationships = {
  work_industry: '任职行业',
  employer_industry: '雇主行业',
  direct_business: '经手业务',
  customer_industry: '客户行业',
  project_context: '项目场景',
  stated_role: '原职称',
  owned_role: '负责',
  assisted_role: '协作',
  practiced_skill: '本人实践',
  team_environment: '团队环境',
  self_reported_skill: '自述',
} satisfies Record<NonNullable<ConfidenceCandidate['relationship']>, string>

function visibleScoredCandidates(items: ScoredCandidate[]) {
  return items.some(item => item.relevance != null)
    ? items
    : items.filter(item => item.weight >= 0.4).slice(0, 5)
}

const pendingSkill = computed(
  () =>
    props.showPendingSkill &&
    !props.skills.some(
      item => item.relationship === 'practiced_skill' || item.relationship === 'self_reported_skill',
    ),
)
const groups = computed(() => [
  { key: 'industryRelevance', label: '行业相关性', items: props.industries },
  { key: 'positionRelevance', label: '岗位相关性', items: props.positions },
  ...(props.functions.length
    ? [{ key: 'functionRelevance', label: '职能相关性', items: visibleScoredCandidates(props.functions) }]
    : []),
  ...(props.skills.length || pendingSkill.value
    ? [{ key: 'skillRelevance', label: '技能相关性', items: visibleScoredCandidates(props.skills) }]
    : []),
])
</script>

<template>
  <div v-for="group in groups" :key="group.key" class="read-field read-long" :data-field-key="group.key">
    <dt>{{ group.label }}</dt>
    <dd>
      <ul v-if="group.items.length" class="relevance-chips" role="list">
        <li
          v-for="item in group.items"
          :key="`${item.conceptCode ?? item.name}/${item.relationship ?? ''}`"
          :title="item.evidence.map(proof => proof.snippet).join('\n')"
          class="relevance-chip"
        >
          {{ item.name }}<template v-if="item.inferred"> · 模型推断</template
          ><template v-else-if="item.relationship"> · {{ relationships[item.relationship] }}</template>
          <template v-if="!item.conceptCode"
            ><template v-if="item.evidence.length"> · 原文待归类</template></template
          >
          <template v-else-if="!('weight' in item)"> · 置信度 {{ item.confidence.toFixed(2) }}</template>
          <template v-else-if="item.relevance != null && item.confidence != null">
            · 相关性 {{ item.relevance.toFixed(2) }} · 置信度 {{ item.confidence.toFixed(2) }}
          </template>
          <template v-else> / {{ item.weight.toFixed(2) }}</template>
        </li>
      </ul>
      <span v-if="group.key === 'skillRelevance' && pendingSkill" class="secondary">待确认技能</span>
      <span v-else-if="!group.items.length" class="secondary">—</span>
    </dd>
  </div>
</template>

<style scoped src="../../styles/archive-record-fields.css"></style>
<style scoped>
.relevance-chips {
  display: flex;
  flex-wrap: wrap;
  align-items: baseline;
  gap: 4px;
  margin: 0;
  padding: 0;
  list-style: none;
}
.relevance-chip {
  --chip-ink: var(--candidate-teal);
  max-width: 100%;
  padding: 1px 7px;
  border: 1px solid color-mix(in srgb, var(--chip-ink) 28%, var(--paper));
  border-radius: 999px;
  color: var(--chip-ink);
  background: color-mix(in srgb, var(--chip-ink) 8%, var(--paper));
  font-size: var(--font-size-caption);
  font-weight: var(--font-weight-semibold);
  font-variant-numeric: tabular-nums;
  overflow-wrap: anywhere;
}
[data-field-key='positionRelevance'] .relevance-chip {
  --chip-ink: var(--candidate-blue);
}
</style>
