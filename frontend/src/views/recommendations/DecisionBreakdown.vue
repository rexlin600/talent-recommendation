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
const resultText = { supported: '满足', gap: '不满足', unknown: '证据不足', conflict: '证据冲突' }
const hard = computed(() => props.candidate.requirements.filter(c => c.required))
const coverage = computed(() => {
  const items = props.score.items.filter(item => item.tier === 'core' && item.maximum > 0)
  if (!items.length) return props.score.label
  const supported = items.filter(
    item => item.state === 'supported' && item.material === 'complete' && item.earned > 0,
  )
  return `${sharedDuty.value ? '独立计分' : '已核实'} ${supported.length} / ${items.length} 项核心职责`
})
const singleDuty = computed(() => {
  const paid = props.score.items.filter(i => i.tier === 'core' && i.earned > 0)
  return paid.length === 1 ? paid[0] : undefined
})
const sharedDuty = computed(() =>
  props.score.items.some(
    i =>
      i.tier === 'core' && i.maximum > 0 && i.state === 'supported' && i.material === 'complete' && !i.earned,
  ),
)
const routes = computed(
  () => props.stats?.routes?.filter(r => props.candidate.recallChannels?.includes(r.id)) ?? [],
)
const condition = (id: string) => props.stats?.conditionQueries?.find(q => q.requirementId === id)?.label
const proofKey = (ref: S['DecisionEvidence']) =>
  [ref.sourceRef, ref.revision, ref.passageId, ref.clauseStart, ref.clauseEnd].join('/')
const additionalProofs = computed(() => {
  const shown = new Set(props.score.items.flatMap(item => item.evidenceRefs.map(proofKey)))
  return props.score.evidenceRefs.filter(ref => !shown.has(proofKey(ref)))
})
</script>

<template>
  <section class="decision" aria-label="推荐判断与得分">
    <div class="subtotal">
      <strong>{{ score.total }} 分</strong>
      <span>岗位匹配 {{ score.matchEarned }}</span>
      <span>＋ 优先 {{ score.preferredEarned }}</span>
      <span>＋ 加分 {{ score.bonusEarned }}</span>
      <span v-if="score.pendingPoints" class="pending">待核 {{ score.pendingPoints }} 分</span>
      <span v-if="score.incompletePoints" class="pending">缺件 {{ score.incompletePoints }} 分</span>
    </div>
    <div class="found">
      <b>{{ coverage }}</b>
      <span v-if="score.supportingRecords">{{ score.supportingRecords }} 段经历有据</span>
      <span v-if="score.contraryPoints" class="pending">有反证 {{ score.contraryPoints }} 分</span>
      <span v-for="r in routes" :key="r.id" :title="routeMethods[r.id]">{{ r.id }} {{ r.name }}</span>
      <span v-if="score.qualification === 'allowed_unknown'" class="pending">硬条件待核</span>
    </div>
    <p v-if="!score.matchEarned" class="pending">
      {{ !score.total ? '仅有召回线索，尚无计分依据。' : '仅优先条件或加分项得分，核心职责尚未证实。' }}
      <template v-if="score.status === 'mismatch' || score.status === 'incomplete'">{{
        score.label
      }}</template>
    </p>
    <p v-else-if="singleDuty" class="single-duty">
      <b>{{ sharedDuty ? '仅一项独立计分' : '仅核实一项' }}</b> · {{ singleDuty.label }}（{{
        singleDuty.earned
      }}
      分）
      <span>{{ singleDuty.reason }}</span>
      <span v-if="singleDuty.evidenceRefs[0]?.excerpt">「{{ singleDuty.evidenceRefs[0].excerpt }}」</span>
      <span v-if="score.status === 'mismatch' || score.status === 'incomplete'" class="pending">{{
        score.label
      }}</span>
    </p>
    <p v-else-if="candidate.reason && candidate.reason !== score.label">{{ candidate.reason }}</p>
    <p v-if="sharedDuty" class="pending">部分职责引用同一句中的同一动作，只计较高分。展开可查看合并依据。</p>
    <details>
      <summary>判断依据与逐项得分</summary>
      <h4>为什么找到</h4>
      <p v-for="hit in candidate.routeHits" :key="hit.queryId">
        <b>{{ hit.routeId }} · 路内第 {{ hit.routeRank ?? hit.rank }} 位</b>
        <span v-if="hit.routeRank && hit.rank !== hit.routeRank">单次查询第 {{ hit.rank }} 位 · </span>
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
      <p>
        已核实职责 {{ score.matchEarned }} / {{ score.matchMaximum }} 分 · 待核 {{ score.pendingPoints }} 分 ·
        材料缺件 {{ score.incompletePoints }} 分
      </p>
      <DecisionEvidence :refs="additionalProofs" :talent="candidate.talentId" />
      <template v-for="item in score.items" :key="item.requirementId">
        <h4>
          <span v-if="item.keyGroup">重点组 {{ item.keyGroup }} · </span
          >{{ item.tier === 'core' ? '核心职责' : item.tier === 'preferred' ? '优先条件' : '加分项' }} ·
          {{ item.label }}
          <b>{{ item.earned }} / {{ item.maximum }} 分</b>
        </h4>
        <p>
          <span :class="{ pending: item.state !== 'supported' }">{{ resultText[item.state] }}</span> ·
          <template v-if="item.material !== 'complete'">材料缺件 · </template>{{ item.reason }}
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
