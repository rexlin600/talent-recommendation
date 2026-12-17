<script setup lang="ts">
import DecisionBreakdown from './DecisionBreakdown.vue'
import { computed } from 'vue'
import { CircleCheckFilled } from '@element-plus/icons-vue'
import type { components } from '../../api/schema'
import { policyOrder, policyLabels } from '../../domain/jobRequirementTiers'
import { conditionSummary } from './reviewPresentation'

const props = defineProps<{
  candidate: components['schemas']['RecommendationCandidate']
  stats?: components['schemas']['RecommendationFunnel'] | null
  criteria?: components['schemas']['RecommendationCriteria'] | null
}>()
const counts = computed(() => conditionSummary(props.candidate, props.criteria))
</script>

<template>
  <DecisionBreakdown
    v-if="candidate.scoreBreakdown"
    :score="candidate.scoreBreakdown"
    :candidate="candidate"
    :stats="stats"
  />
  <dl v-else class="condition-hits" aria-label="条件命中情况">
    <div v-for="tier in policyOrder" :key="tier" :data-tier="tier" :class="{ hit: counts[tier].count > 0 }">
      <dt>
        <CircleCheckFilled v-if="tier === 'hard' && counts.hard.count" aria-hidden="true" />{{
          policyLabels[tier]
        }}
      </dt>
      <dd v-if="counts[tier].total">
        <b>{{ counts[tier].count }}</b> / {{ counts[tier].total }}
      </dd>
      <dd v-else>{{ tier === 'hard' ? '不限' : '未设置' }}</dd>
      <dd v-if="tier === 'hard' && counts.hard.unknown.length" class="unknown">
        {{ counts.hard.unknown.join('、') }}未知
      </dd>
      <dd v-if="tier === 'hard' && counts.hard.workReview" class="unknown" :title="counts.hard.workReview">
        工龄待核实
      </dd>
    </div>
  </dl>
</template>

<style scoped>
.condition-hits {
  display: flex;
  align-items: center;
  flex-wrap: wrap;
  gap: 5px 14px;
  margin: 0;
  color: var(--quiet);
  font-size: var(--font-size-meta);
}
.condition-hits > div,
dt {
  display: flex;
  align-items: center;
  gap: 4px;
}
dt svg {
  width: 13px;
  height: 13px;
}
dd {
  margin: 0;
  font-size: var(--font-size-body);
  font-variant-numeric: tabular-nums;
}
.unknown {
  color: var(--quiet);
  font-size: var(--font-size-meta);
  font-weight: var(--font-weight-regular);
}
.hit {
  color: var(--candidate-blue);
  font-weight: var(--font-weight-semibold);
}
.hit[data-tier='hard'] {
  color: var(--candidate-teal);
}
.hit[data-tier='bonus'] {
  color: var(--candidate-purple);
}
</style>
