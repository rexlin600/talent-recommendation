<script setup lang="ts">
import { computed, defineAsyncComponent, ref, useId } from 'vue'
import { DocumentChecked, Check, Filter, ArrowDown, SortDown } from '@element-plus/icons-vue'
import type { components } from '../../api/schema'
import RecommendationFeedback from '../../components/management/RecommendationFeedback.vue'
import RecommendationCandidateFit from './RecommendationCandidateFit.vue'
import RecommendationReasons from './RecommendationReasons.vue'
import RecommendationCandidateProfile from './RecommendationCandidateProfile.vue'
import FunnelDetails from './FunnelDetails.vue'
import ParallelFunnel from './ParallelFunnel.vue'
import { localTime } from './parallelPresentation'
import RecommendationFunnel from './RecommendationFunnel.vue'
import {
  conditionSummary,
  semanticRecall,
  showRecommendedCandidate,
  type OccupationalDimension,
} from './reviewPresentation'
import type { MatchWindow } from './useRecommendationDesk'

const props = defineProps<{ data: MatchWindow; busy?: boolean; canReviewFacts?: boolean }>()
const FactReviews = defineAsyncComponent(() => import('./FactReviews.vue'))
const reviewTalent = ref<string>()
function closeReviews(changed: boolean) {
  reviewTalent.value = undefined
  if (changed) emit('factsChanged')
}
const funnelId = useId()
const parallel = computed(() => props.data.funnel?.funnelVersion === 'parallel-4')
const showFunnel = ref(parallel.value)
const showDetails = ref(false)
const vectorState = computed(() => semanticRecall(props.data.funnel))
type Feedback = components['schemas']['RecommendationFeedback']
const emit = defineEmits<{
  factsChanged: []
  feedback: [record: Feedback, windowId: string, talentId: string]
}>()
const filterLabels = { position: '岗位相似', industry: '行业相关', work_content: '工作内容相似' } as const
const requirePreferredHit = ref(false)
const requireBonusHit = ref(false)
const selectedDimensions = ref<OccupationalDimension[]>([])
function resetFilters() {
  requirePreferredHit.value = false
  requireBonusHit.value = false
  selectedDimensions.value = []
}
const eligibleRows = computed(() => props.data.items.filter(row => showRecommendedCandidate(row, props.data)))
const rankingNote = computed(() => {
  if (parallel.value) return '按岗位匹配度、优先条件与加分项的总分降序'
  const { preferred, bonus } = props.data.criteria ?? {}
  if (preferred?.length && bonus?.length) return '先看经历相关度，同等时依次看优先条件和加分项'
  if (preferred?.length) return '经历相关度相同时，优先条件命中多的靠前'
  if (bonus?.length) return '经历相关度相同时，加分项命中多的靠前'
  return '职业经历越相关，排名越靠前'
})
const availableDimensions = computed(() => {
  if (parallel.value) return []
  const target = props.data.criteria?.occupationalTarget
  const keys = { position: 'positions', industry: 'industries', work_content: 'workContent' } as const
  return (Object.keys(keys) as OccupationalDimension[]).filter(
    key =>
      target?.[keys[key]]?.length ||
      eligibleRows.value.some(row => row.occupationalMatches?.some(match => match.dimension === key)),
  )
})
const narrowed = computed(
  () => requirePreferredHit.value || requireBonusHit.value || selectedDimensions.value.length > 0,
)
const rows = computed(() =>
  eligibleRows.value.filter(row => {
    if (!narrowed.value) return true
    if (row.scoreBreakdown) {
      const items = row.scoreBreakdown.items
      return (
        (!requirePreferredHit.value ||
          items.some(item => item.tier === 'preferred' && item.state === 'supported')) &&
        (!requireBonusHit.value || items.some(item => item.tier === 'tag' && item.state === 'supported'))
      )
    }
    const hits = conditionSummary(row, props.data.criteria)
    return (
      (!requirePreferredHit.value || hits.preferred.count > 0) &&
      (!requireBonusHit.value || hits.bonus.count > 0) &&
      selectedDimensions.value.every(key => row.occupationalMatches?.some(match => match.dimension === key))
    )
  }),
)
</script>

<template>
  <div class="results-sections">
    <header class="match-toolbar">
      <slot name="title" />
      <button
        v-if="data.funnel"
        type="button"
        class="text-button funnel-toggle"
        :aria-expanded="showFunnel"
        :aria-controls="funnelId"
        @click="showFunnel = !showFunnel"
      >
        推荐漏斗<ArrowDown aria-hidden="true" />
      </button>
      <button
        v-if="parallel"
        class="text-button"
        type="button"
        aria-haspopup="dialog"
        @click="showDetails = true"
      >
        漏斗明细
      </button>
      <button
        v-if="canReviewFacts"
        class="text-button"
        type="button"
        aria-haspopup="dialog"
        @click="reviewTalent = ''"
      >
        人才事实审核
      </button>
      <span v-if="eligibleRows.length" class="ranking-note" role="note" aria-label="推荐排序规则">
        <SortDown aria-hidden="true" />{{ rankingNote }}
      </span>
      <div v-if="eligibleRows.length" class="hit-filters" role="group" aria-label="筛选推荐人才">
        <span class="filter-title"><Filter aria-hidden="true" />筛选本页</span>
        <label v-for="key in availableDimensions" :key="key">
          <input v-model="selectedDimensions" type="checkbox" :value="key" />
          <Check v-if="selectedDimensions.includes(key)" aria-hidden="true" />{{ filterLabels[key] }}
        </label>
        <label
          ><input v-model="requirePreferredHit" type="checkbox" /><Check
            v-if="requirePreferredHit"
            aria-hidden="true"
          />命中优先条件</label
        >
        <label
          ><input v-model="requireBonusHit" type="checkbox" /><Check
            v-if="requireBonusHit"
            aria-hidden="true"
          />命中加分项</label
        >
        <button v-if="narrowed" class="text-button" type="button" @click="resetFilters">重置</button>
        <span v-if="narrowed" class="quiet" role="status"
          >本页筛选后 {{ rows.length }} / {{ eligibleRows.length }} 人</span
        >
      </div>
      <slot name="actions" />
    </header>
    <p v-if="parallel" class="recall-detail generation">
      <span>{{ localTime(data.generatedAt) }} 生成 · 本批 {{ data.total }} 人</span>
      <span>刷新将重新召回、判断并更新本岗位缓存。</span>
    </p>
    <p v-if="parallel && data.complete === false" class="recall-notice" role="alert">
      <strong>本次为部分推荐结果</strong> ·
      {{ data.funnel?.partialReasons?.join('，') || '有未完成的检索或判断' }}。可查看漏斗明细或刷新重试。
    </p>
    <FactReviews
      v-if="canReviewFacts && reviewTalent !== undefined"
      :talent-id="reviewTalent || undefined"
      @close="closeReviews"
    />
    <FunnelDetails
      v-if="parallel && data.funnel && showDetails"
      :key="data.runId || data.id"
      :stats="data.funnel"
      :time="localTime(data.generatedAt)"
      @close="showDetails = false"
    />
    <ParallelFunnel v-if="parallel && data.funnel && showFunnel" :id="funnelId" :stats="data.funnel" />
    <p v-if="!parallel && vectorState?.warning" class="recall-notice" role="status">
      {{ vectorState.warning }}
    </p>
    <p v-if="!parallel && showFunnel && vectorState" class="recall-detail">{{ vectorState.detail }}</p>
    <RecommendationFunnel
      v-if="!parallel && data.funnel && showFunnel"
      :id="funnelId"
      :stats="data.funnel"
      :window-count="data.total"
      :criteria="data.criteria"
    />
    <ol v-if="rows.length" class="matches" :inert="busy" :aria-busy="busy" aria-label="按推荐顺序排列的人才">
      <li v-for="candidate in rows" :key="candidate.talentId" class="match">
        <div class="match-body">
          <RecommendationFeedback
            :key="data.id + '/' + candidate.talentId"
            :window-id="data.id"
            :talent-id="candidate.talentId"
            :requirements="candidate.requirements"
            :records="candidate.feedback"
            :readonly="false"
            allow-fit
            @saved="(record, windowId, talentId) => emit('feedback', record, windowId, talentId)"
          >
            <template #heading>
              <RecommendationCandidateProfile :candidate="candidate" />
              <div class="match-context">
                <RecommendationCandidateFit
                  :stats="data.funnel"
                  :candidate="candidate"
                  :criteria="data.criteria"
                />
                <button
                  v-if="canReviewFacts"
                  type="button"
                  class="text-button review-person"
                  aria-haspopup="dialog"
                  @click="reviewTalent = candidate.talentId"
                >
                  审核此人事实
                </button>
                <RecommendationReasons v-if="!candidate.scoreBreakdown" :candidate="candidate" />
              </div>
            </template>
          </RecommendationFeedback>
        </div>
      </li>
    </ol>
    <div v-else-if="narrowed && eligibleRows.length" class="desk-empty" role="status">
      <DocumentChecked aria-hidden="true" /><strong>没有符合当前筛选的人才</strong>
      <button type="button" class="text-button" @click="resetFilters">清除筛选</button>
    </div>
    <div v-else-if="data.hasEffectiveCriteria === false" class="desk-empty" role="status">
      <DocumentChecked aria-hidden="true" /><strong>该岗位没有生效的匹配条件，暂不能推荐</strong>
      <p>请在岗位管理中确认匹配条件，再回来查看推荐。</p>
    </div>
    <div v-else class="desk-empty" role="status">
      <DocumentChecked aria-hidden="true" /><strong>暂无可推荐的人才</strong>
      <p v-if="parallel">只显示硬条件通过、岗位判断完整且有依据的人才。可展开漏斗查看各层去向。</p>
      <p v-else-if="data.hasQualificationRules">人才需有相关经历，并符合岗位设置的硬性条件。</p>
      <p v-else>仅推荐有相关岗位、行业或工作内容经历的人才。</p>
    </div>
  </div>
</template>

<style scoped>
.review-person {
  justify-self: start;
}
.generation {
  display: flex;
  justify-content: space-between;
  flex-wrap: wrap;
  gap: 6px;
}
.match-toolbar {
  display: flex;
  flex-wrap: wrap;
  align-items: center;
  gap: 10px 22px;
  padding: 12px 20px;
}
.funnel-toggle {
  display: inline-flex;
  gap: 4px;
  align-items: center;
  font-size: var(--font-size-meta);
}
.funnel-toggle svg {
  width: 1em;
  height: 1em;
}
.funnel-toggle[aria-expanded='true'] svg {
  transform: rotate(180deg);
}
.recall-notice,
.recall-detail {
  margin: 0 20px 12px;
  font-size: var(--font-size-meta);
}
.recall-notice {
  color: var(--candidate-orange);
}
.recall-detail {
  color: var(--quiet);
}
.hit-filters {
  display: flex;
  flex-wrap: wrap;
  align-items: center;
  gap: 5px 7px;
  color: var(--quiet);
  font-size: var(--font-size-meta);
}
.ranking-note,
.hit-filters label,
.filter-title {
  display: inline-flex;
  align-items: center;
  gap: 4px;
}
.ranking-note {
  color: var(--quiet);
  font-size: var(--font-size-meta);
}
.filter-title {
  margin-inline-end: 5px;
}
.ranking-note svg,
.hit-filters svg {
  width: 1em;
  height: 1em;
}
.hit-filters label {
  position: relative;
  padding: 4px 9px;
  border: 1px solid var(--soft-rule);
  border-radius: 5px;
  cursor: pointer;
}
.hit-filters input {
  position: absolute;
  inset: 0;
  opacity: 0;
}
.hit-filters label:hover {
  color: var(--accent);
  border-color: var(--accent);
}
.hit-filters label:has(:checked) {
  color: var(--accent);
  background: var(--accent-soft);
  border-color: var(--accent);
}
.hit-filters label:has(:focus-visible) {
  outline: 2px solid var(--focus);
  outline-offset: 2px;
}
.matches {
  margin: 0;
  padding: 0;
  list-style: none;
}
.match {
  padding: 18px 20px;
  border-top: 1px solid var(--soft-rule);
}
.match:hover {
  background: color-mix(in srgb, var(--desk) 33%, var(--paper));
}
.match-body,
.match-context {
  min-width: 0;
}
.match-context {
  display: grid;
  gap: 9px;
}
.match-body :deep(.feedback-heading) {
  display: grid;
  grid-template-columns: minmax(0, 1.06fr) minmax(0, 1fr) auto;
  align-items: start;
  gap: 16px;
}
.match-body :deep(.feedback-entry) {
  display: grid;
  gap: 12px;
  justify-items: end;
}
.quiet {
  color: var(--quiet);
  margin-inline-start: auto;
}
@container talent-panel (max-width: 74rem) {
  .hit-filters {
    order: 1;
    flex-basis: 100%;
  }
}
@container talent-panel (max-width: 37rem) {
  .ranking-note {
    order: 1;
    flex-basis: 100%;
  }
}
@container talent-panel (max-width: 49rem) {
  .match-body :deep(.feedback-heading) {
    grid-template-columns: minmax(0, 1fr) auto;
    gap: 12px;
  }
  .match-context {
    grid-column: 1 / -1;
    padding-inline-start: 51px;
  }
  .match-body :deep(.feedback-entry) {
    grid-area: 1 / 2;
  }
}
@container talent-panel (max-width: 34rem) {
  .recall-notice {
    margin-inline: 12px;
  }
  .match {
    padding: 16px 12px;
  }
  .generation {
    display: flex;
    justify-content: space-between;
    flex-wrap: wrap;
    gap: 6px;
  }
  .match-toolbar {
    padding: 10px 12px;
  }
  .hit-filters label {
    padding: 5px 7px;
  }
  .generation {
    display: flex;
    justify-content: space-between;
    flex-wrap: wrap;
    gap: 6px;
  }
  .match-toolbar {
    gap: 7px;
  }
  .match-body :deep(.feedback-heading) {
    grid-template-columns: minmax(0, 1fr);
  }
  .match-context {
    padding-inline-start: 0;
  }
  .match-body :deep(.feedback-entry) {
    grid-area: auto;
    display: flex;
    align-items: center;
    flex-direction: row-reverse;
    justify-content: space-between;
    margin: 0;
  }
}
</style>
