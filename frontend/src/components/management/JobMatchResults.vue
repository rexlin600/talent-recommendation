<script setup lang="ts">
import { jobPortraitTiers } from '../../api/jobs'
import type { components } from '../../api/schema'
import { sourceTypeLabels } from '../../views/talents/sourceRegister'

type Result = components['schemas']['RequirementResult']
defineProps<{ items: Result[]; jobId?: string; talentId?: string; allowFeedback?: boolean }>()
defineEmits<{ review: [requirementId: string] }>()
const grades = {
  EXACT: '精确对应', NARROWER: '下位概念对应', IMPLIES: '定向关系支持', BROADER: '仅上位概念', RELATED: '仅相关',
} as const
const states = { supported: '满足', partial: '部分满足', gap: '明确不满足', unknown: '资料不足' } as const
function evidenceRows(item: Result) {
  return [item, ...(item.terms ?? [])].filter(row => row.evidence?.length || row.jobEvidence?.length)
}

function conditionBadge(item: Result) {
  if (item.use === 'review' || !item.use && item.tier === 'hard' && !item.required) return '人工核实'
  if (item.use === 'opportunity' || !item.use && item.tier === 'tag' && item.facetCode?.startsWith('INTENT.')) return '岗位供给与意向'
  return jobPortraitTiers[item.tier ?? (item.required ? 'hard' : 'preferred')]
}
</script>

<template>
  <p v-if="!items.length" class="secondary">没有可核对的条件。</p>
  <ul v-else class="job-match-results">
    <li v-for="(item, index) in items" :key="item.requirementId || index" :data-fit-state="item.state" class="job-match-result">
      <div class="job-match-heading">
        <span class="job-match-state">{{ states[item.state] }}</span>
        <strong>{{ item.requirement }}</strong>
        <span v-if="item.facetName" class="job-match-tier">{{ item.facetName }}</span>
        <span class="job-match-tier">{{ conditionBadge(item) }}</span>
        <span v-if="item.matchGrade" class="job-match-grade">{{ grades[item.matchGrade] }}</span>
      </div>
      <p>{{ item.observation }}</p>
      <template v-if="item.terms?.length">
        <p class="secondary">{{ item.operator === 'any' ? '任一满足' : '全部满足' }}<template v-if="item.sameExperience"> · 同段经历</template></p>
        <ul class="job-match-terms">
          <li v-for="(term, termIndex) in item.terms" :key="term.termId || termIndex" :data-fit-state="term.state">
            <span class="job-match-state">{{ states[term.state] }}</span> {{ term.requirement }}
            <span v-if="term.facetName" class="job-match-tier">{{ term.facetName }}</span>
            <span v-if="term.matchGrade" class="job-match-grade">{{ grades[term.matchGrade] }}</span>
            <p>{{ term.observation }}</p>
          </li>
        </ul>
      </template>
      <p v-if="item.reviewQuestion" class="job-match-review">待核实 · {{ item.reviewQuestion }}</p>
      <details v-if="evidenceRows(item).length" class="job-match-proof">
        <summary>来源与证据</summary>
        <div v-for="(row, rowIndex) in evidenceRows(item)" :key="row.termId || rowIndex">
          <strong v-if="row !== item">{{ row.requirement }}</strong>
          <template v-if="row.jobEvidence?.length">
            <RouterLink v-if="jobId" class="text-button" :to="{ name: 'jobs', query: { id: jobId, requirement: row.termId || item.requirementId || undefined } }">岗位依据（打开当前岗位）</RouterLink>
            <span v-else class="secondary">岗位依据</span>
            <ul class="job-match-evidence" aria-label="岗位条件证据">
              <li v-for="(source, sourceIndex) in row.jobEvidence" :key="sourceIndex">
                <q>{{ source.quote }}</q><span v-if="source.lineNo"> · 第 {{ source.lineNo }} 行</span>
              </li>
            </ul>
          </template>
          <template v-if="row.evidence?.length">
            <span class="secondary">人才依据</span>
            <ul class="job-match-evidence" aria-label="人才资料证据">
              <li v-for="(source, sourceIndex) in row.evidence" :key="sourceIndex">
                <q>{{ source.snippet }}</q>
                <span> · 简历 #{{ source.resumeId }} · 修订 {{ source.revision }} · {{ sourceTypeLabels[source.sourceType] }} #{{ source.recordId }}</span>
                <span v-if="source.supplementId"> · 补充采纳 #{{ source.supplementId }}</span>
                <RouterLink v-if="talentId" class="source-link" :to="{ name: 'resumes', query: { id: source.resumeId, fromTalent: talentId, action: 'source' } }">打开当前来源档案</RouterLink>
              </li>
            </ul>
          </template>
        </div>
      </details>
      <button v-if="allowFeedback && item.requirementId" class="text-button job-match-feedback" type="button"
        :aria-label="'反馈条件：' + item.requirement" @click="$emit('review', item.requirementId)">反馈此条件</button>
    </li>
  </ul>
</template>

<style scoped>
.job-match-results, .job-match-evidence { margin: 0; padding: 0; list-style: none; }
.job-match-result { padding-block: 8px; border-block-end: 1px solid var(--soft-rule); overflow-wrap: anywhere; }
.job-match-heading { display: flex; align-items: baseline; flex-wrap: wrap; gap: 4px 8px; }
.job-match-tier, .job-match-grade, .job-match-evidence span { color: var(--quiet); font-size: var(--font-size-caption); }
.job-match-result p { margin: 3px 0 0; color: var(--quiet); }
.job-match-state {
  padding: 2px 7px;
  border-radius: 999px;
  background: var(--desk);
  color: var(--ink);
  font-size: var(--font-size-caption);
}
[data-fit-state='supported'] > .job-match-state, [data-fit-state='supported'] > .job-match-heading .job-match-state { color: var(--candidate-teal); background: var(--accent-soft); }
[data-fit-state='gap'] > .job-match-state, [data-fit-state='gap'] > .job-match-heading .job-match-state { color: var(--candidate-orange); background: color-mix(in srgb, var(--candidate-orange) 10%, var(--paper)); }
[data-fit-state='partial'] > .job-match-state, [data-fit-state='partial'] > .job-match-heading .job-match-state { color: var(--candidate-blue); background: color-mix(in srgb, var(--candidate-blue) 10%, var(--paper)); }
.job-match-result .job-match-review { color: var(--candidate-orange); }
.job-match-proof { margin-block-start: 5px; }
.job-match-proof summary { cursor: pointer; color: var(--accent); }
.job-match-proof > div + div { margin-block-start: 6px; }
.job-match-proof strong { display: block; }
.job-match-terms { padding-inline-start: 16px; margin-block: 4px; }
.job-match-terms li { padding-block: 3px; }
.job-match-evidence { margin-block-start: 5px; padding-inline-start: 8px; border-inline-start: 2px solid var(--rule); }
.job-match-evidence li + li { margin-block-start: 4px; }
.source-link { display: block; width: fit-content; }
.job-match-feedback { margin-block-start: 4px; }
</style>
