<script setup lang="ts">
import { jobPortraitTiers } from '../../api/jobs'
import type { components } from '../../api/schema'

type Result = components['schemas']['RequirementResult']
defineProps<{ items: Result[] }>()
const grades = {
  EXACT: '精确对应',
  NARROWER: '下位概念对应',
  IMPLIES: '定向关系支持',
  BROADER: '仅上位概念',
  RELATED: '仅相关',
} as const
const states = { supported: '满足', partial: '部分满足', gap: '明确不满足', unknown: '未证实' } as const
function conditionBadge(item: Result) {
  if (item.use === 'review' || (!item.use && item.tier === 'hard' && !item.required)) return '岗位声明'
  if (
    item.use === 'opportunity' ||
    (!item.use && item.tier === 'tag' && item.facetCode?.startsWith('INTENT.'))
  )
    return '求职意向对照'
  return jobPortraitTiers[item.tier ?? (item.required ? 'hard' : 'preferred')]
}
</script>

<template>
  <p v-if="!items.length" class="secondary">没有可核对的条件。</p>
  <ul v-else class="job-match-results">
    <li
      v-for="(item, index) in items"
      :key="item.requirementId || index"
      :data-fit-state="item.state"
      class="job-match-result"
    >
      <div class="job-match-heading">
        <span class="job-match-state">{{
          item.required && item.allowUnknown && item.state === 'unknown' ? '信息未知' : states[item.state]
        }}</span>
        <strong>{{ item.requirement }}</strong>
        <span v-if="item.facetName" class="job-match-tier">{{ item.facetName }}</span>
        <span class="job-match-tier">{{ conditionBadge(item) }}</span>
        <span v-if="item.matchGrade" class="job-match-grade">{{ grades[item.matchGrade] }}</span>
      </div>
      <p>{{ item.observation }}</p>
      <template v-if="item.terms?.length">
        <p class="secondary">
          {{ item.operator === 'any' ? '任一满足' : '全部满足'
          }}<template v-if="item.sameExperience"> · 同段经历</template>
        </p>
        <ul class="job-match-terms">
          <li
            v-for="(term, termIndex) in item.terms"
            :key="term.termId || termIndex"
            :data-fit-state="term.state"
          >
            <span class="job-match-state">{{ states[term.state] }}</span> {{ term.requirement }}
            <span v-if="term.facetName" class="job-match-tier">{{ term.facetName }}</span>
            <span v-if="term.matchGrade" class="job-match-grade">{{ grades[term.matchGrade] }}</span>
            <p>{{ term.observation }}</p>
          </li>
        </ul>
      </template>
    </li>
  </ul>
</template>

<style scoped>
.job-match-results {
  margin: 0;
  padding: 0;
  list-style: none;
}
.job-match-result {
  padding-block: 8px;
  border-block-end: 1px solid var(--soft-rule);
  overflow-wrap: anywhere;
}
.job-match-heading {
  display: flex;
  align-items: baseline;
  flex-wrap: wrap;
  gap: 4px 8px;
}
.job-match-tier,
.job-match-grade {
  color: var(--quiet);
  font-size: var(--font-size-caption);
}
.job-match-tier {
  padding: 2px 5px;
  border-radius: 3px;
  background: var(--desk);
}
.job-match-grade {
  color: var(--candidate-purple);
}
.job-match-result p {
  margin: 3px 0 0;
  color: var(--quiet);
}
.job-match-state {
  padding: 2px 7px;
  border-radius: 999px;
  background: var(--desk);
  color: var(--ink);
  font-size: var(--font-size-caption);
}
[data-fit-state='supported'] > .job-match-state,
[data-fit-state='supported'] > .job-match-heading .job-match-state {
  color: var(--candidate-teal);
  background: var(--accent-soft);
}
[data-fit-state='gap'] > .job-match-state,
[data-fit-state='gap'] > .job-match-heading .job-match-state {
  color: var(--candidate-red);
  background: color-mix(in srgb, var(--candidate-red) 9%, var(--paper));
}
[data-fit-state='partial'] > .job-match-state,
[data-fit-state='partial'] > .job-match-heading .job-match-state {
  color: var(--candidate-blue);
  background: color-mix(in srgb, var(--candidate-blue) 10%, var(--paper));
}
.job-match-terms {
  padding-inline-start: 16px;
  margin-block: 4px;
}
.job-match-terms li {
  padding-block: 3px;
}
</style>
