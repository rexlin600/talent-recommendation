<script setup lang="ts">
import type { components } from '../../api/schema'
import { computed } from 'vue'
import DecisionEvidence from './DecisionEvidence.vue'
import { routeMethods, type Funnel } from './parallelPresentation'
type S = components['schemas']
const props = defineProps<{
  candidate: S['RecommendationCandidate']
  score: S['DecisionScore']
  stats?: Funnel | null
}>()
const resultText = { supported: '满足', gap: '不满足', unknown: '证据不足' }
const hard = computed(() => props.candidate.requirements.filter(c => c.required))
const routes = computed(
  () => props.stats?.routes?.filter(r => props.candidate.recallChannels?.includes(r.id)) ?? [],
)
const condition = (id: string) => props.stats?.conditionQueries?.find(q => q.requirementId === id)?.label
</script>

<template>
  <section class="decision" aria-label="推荐判断与得分">
    <div class="subtotal">
      <strong>{{ score.total }} 分</strong>
      <span>岗位匹配 {{ score.matchEarned }}</span>
      <span>＋ 优先 {{ score.preferredEarned }}</span>
      <span>＋ 加分 {{ score.bonusEarned }}</span>
    </div>
    <div class="found">
      <b>{{ score.label }}</b>
      <span v-for="r in routes" :key="r.id" :title="routeMethods[r.id]">{{ r.id }} {{ r.name }}</span>
      <span v-if="score.qualification === 'allowed_unknown'" class="pending">硬条件待核</span>
    </div>
    <p>{{ candidate.reason }}</p>
    <details>
      <summary>判断依据与逐项得分</summary>
      <h4>为什么找到</h4>
      <p v-for="hit in candidate.routeHits" :key="hit.queryId">
        <b>{{ hit.routeId }} · 第 {{ hit.rank }} 位</b>
        {{
          hit.requirementIds.length
            ? '补充查询 · ' + hit.requirementIds.map(condition).join('、')
            : '基础查询'
        }}
        <small>{{ routeMethods[hit.routeId] }}</small>
      </p>
      <h4>硬条件复核</h4>
      <p v-if="!hard.length">本岗未设置硬条件。</p>
      <p v-for="(item, i) in hard" :key="i">
        {{ item.requirement }} · {{ item.state === 'supported' ? '通过' : '待核放行' }} {{ item.observation }}
      </p>
      <h4>岗位匹配度 · {{ score.label }}</h4>
      <p>{{ score.matchMaximum }} 分 × {{ score.percent }}% = {{ score.matchEarned }} 分</p>
      <DecisionEvidence :refs="score.evidenceRefs" :talent="candidate.talentId" />
      <template v-for="item in score.items" :key="item.requirementId">
        <h4>
          {{ item.tier === 'preferred' ? '优先条件' : '加分项' }} · {{ item.label }}
          <b>{{ item.earned }} / {{ item.maximum }} 分</b>
        </h4>
        <p>
          <span :class="{ pending: item.state !== 'supported' }">{{ resultText[item.state] }}</span> ·
          {{ item.method === 'rule' ? '规则核实' : '模型判断' }} · {{ item.reason }}
        </p>
        <DecisionEvidence :refs="item.evidenceRefs" :talent="candidate.talentId" />
      </template>
    </details>
  </section>
</template>
<style scoped>
.decision {
  min-width: 0;
  overflow-wrap: anywhere;
}
.subtotal,
.found {
  display: flex;
  flex-wrap: wrap;
  gap: 4px 10px;
  align-items: baseline;
}
.subtotal {
  font-variant-numeric: tabular-nums;
  font-weight: var(--font-weight-semibold);
}
strong {
  font-size: var(--font-size-emphasis);
  color: var(--accent);
}
.found {
  color: var(--quiet);
  margin-top: 6px;
  font-size: var(--font-size-meta);
}
b {
  color: var(--candidate-blue);
}
.pending {
  color: var(--candidate-orange);
}
p {
  margin: 5px 0;
}
summary {
  width: fit-content;
  cursor: pointer;
  color: var(--accent);
  font-weight: var(--font-weight-semibold);
}
h4 {
  margin: 12px 0 3px;
  padding-top: 8px;
  border-top: 1px solid var(--soft-rule);
}
h4 b {
  margin-left: 6px;
}
small {
  display: block;
  color: var(--quiet);
}
</style>
