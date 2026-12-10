<script setup lang="ts">
import { computed, ref, watch } from 'vue'
import { talentJobSearchLabel } from '../../api/talents'
import { formatWorkDuration, resumeEducationLabel, resumeGenderLabel } from '../resumes/resumePresentation'
import { ArrowRight, CircleCheck, DocumentChecked } from '@element-plus/icons-vue'
import type { components } from '../../api/schema'
import JobMatchResults from '../../components/management/JobMatchResults.vue'
import RecommendationFeedback from '../../components/management/RecommendationFeedback.vue'
import { hasOccupationalCondition, hardChecks, matchedCount, rankingAdvantage, showRecommendedCandidate, verifiedRankingUnits } from './reviewPresentation'
import type { MatchWindow } from './useRecommendationDesk'

const props = defineProps<{ data: MatchWindow }>()
type Candidate = components['schemas']['RecommendationCandidate']
type Feedback = components['schemas']['RecommendationFeedback']
const emit = defineEmits<{ feedback: [record: Feedback, windowId: string, talentId: string] }>()
const requirePreferredHit = ref(false)
const requireBonusHit = ref(false)
const requireIndustryHit = ref(false)
const requireRoleHit = ref(false)
function resetFilters() {
  requirePreferredHit.value = false
  requireBonusHit.value = false
  requireIndustryHit.value = false
  requireRoleHit.value = false
}
watch(() => props.data.id, resetFilters)
const intents = { aligned: '意向相符', different: '意向有差异', unknown: '意向资料不足' } as const
const softTiers = [['preferred', '优先条件'], ['tag', '加分项']] as const
// Apply the same safety check to the current recommendation list.
const eligibleRows = computed(() => props.data.items.filter(row =>
  showRecommendedCandidate(row.requirements, props.data)))
const industryFilterAvailable = computed(() => eligibleRows.value.some(row => hasOccupationalCondition(row.requirements, 'industry')))
const roleFilterAvailable = computed(() => eligibleRows.value.some(row => hasOccupationalCondition(row.requirements, 'role')))
const narrowed = computed(() => (requirePreferredHit.value || requireBonusHit.value
  || industryFilterAvailable.value && requireIndustryHit.value || roleFilterAvailable.value && requireRoleHit.value))
const rows = computed(() => !narrowed.value ? eligibleRows.value : eligibleRows.value.filter(row =>
  (!requirePreferredHit.value || (matchedCount(row.preferredHits) ?? 0) > 0)
  && (!requireBonusHit.value || (matchedCount(row.tagHits) ?? 0) > 0)
  && (!industryFilterAvailable.value || !requireIndustryHit.value || hasOccupationalCondition(row.requirements, 'industry', true))
  && (!roleFilterAvailable.value || !requireRoleHit.value || hasOccupationalCondition(row.requirements, 'role', true))))
const matchRules = computed(() => new Map(rows.value.map((row, index, candidates) => {
  const checks = hardChecks(row.requirements)
  const blocks = softTiers.map(([tier, heading]) => ({
    tier, heading, units: verifiedRankingUnits(row.requirements, tier),
    count: matchedCount(tier === 'preferred' ? row.preferredHits : row.tagHits),
  }))
  const next = candidates[index + 1]
  const advantage = rankingAdvantage(row, next)
  const tier = advantage?.tier
  let distinguishingRule: string | undefined
  if (next && advantage && (tier === 'preferred' || tier === 'tag')) {
    const nextHits = new Set(verifiedRankingUnits(next.requirements, tier).map(unit => unit.key))
    const examples = blocks.find(block => block.tier === tier)?.units.filter(unit =>
      (advantage.priority == null || unit.priority === advantage.priority) && !nextHits.has(unit.key))
    if (examples?.length === 1) distinguishingRule = examples[0].label
  }
  return [row.matchId, { ...checks, blocks, advantage, distinguishingRule }] as const
})))
function summaryFacts(candidate: Candidate) {
  const summary = candidate.profileSummary
  if (!summary) return []
  const education = resumeEducationLabel(summary.educationLevel)
  return [
    { label: '性别', value: summary.genderCode ? resumeGenderLabel(summary.genderCode) : '' },
    { label: '年龄', value: summary.age == null ? '' : `${summary.age} 岁${summary.ageReported ? '（简历自报）' : ''}` },
    { label: '工作年限', value: summary.totalWorkMonths == null ? '' : formatWorkDuration(summary.totalWorkMonths) },
    { label: '学历', value: education && summary.educationStatus === 'ongoing' ? education + '在读' : education, tone: 'education' },
    { label: summary.educationStatus === 'ongoing' ? '就读院校' : summary.educationStatus === 'ended' ? '毕业院校' : '院校', value: summary.schoolName, tone: 'education' },
    { label: '所在地', value: summary.currentLocation },
  ].filter(fact => fact.value)
}
function summaryCareer(candidate: Candidate) {
  const summary = candidate.profileSummary
  if (!summary) return []
  return [
    { label: '最近任职', value: [summary.recentPosition, summary.recentCompany].filter(Boolean).join(' · ') },
    { label: '从事行业', value: summary.industries?.join('、') },
    { label: '从事岗位', value: summary.positions?.join('、') },
    { label: '求职意向', value: [...new Set([
      summary.jobSearchStatus ? talentJobSearchLabel(summary.jobSearchStatus) : '',
      summary.expectedTitle, summary.expectedFunction, summary.expectedIndustry, summary.expectedCity,
    ].filter(Boolean))].join(' · ') },
  ].filter(fact => fact.value)
}

</script>

<template>
  <div class="results-sections">
    <p v-if="eligibleRows.length" class="scope-note">
      {{ data.hasQualificationRules === false ? '该岗位仅设置排序条件。' : '仅展示硬性条件全部通过的人才。' }}先按优先条件、再按加分项排序，同分参考求职意向。
    </p>
    <div v-if="eligibleRows.length" class="hit-filters" role="group" aria-label="筛选推荐人才">
      <label><input v-model="requirePreferredHit" type="checkbox" /> 命中优先条件</label>
      <label><input v-model="requireBonusHit" type="checkbox" /> 命中加分项</label>
      <label v-if="industryFilterAvailable"><input v-model="requireIndustryHit" type="checkbox" /> 命中行业条件</label>
      <label v-if="roleFilterAvailable"><input v-model="requireRoleHit" type="checkbox" /> 命中岗位／职能条件</label>
      <span v-if="narrowed" class="quiet" role="status">筛选后 {{ rows.length }} / {{ eligibleRows.length }} 人</span>
    </div>
    <ol v-if="rows.length" class="matches" aria-label="按推荐顺序排列的人才">
      <li v-for="(candidate, index) in rows" :key="candidate.matchId" class="match">
        <div class="position" :aria-label="'推荐顺序 ' + (index + 1)">{{ String(index + 1).padStart(2, '0') }}</div>
        <div class="match-body">
          <div class="match-top">
            <h3><RouterLink class="candidate-link" :to="{ name: 'talents', query: { id: candidate.talentId } }">{{ candidate.displayName ? candidate.displayName : '人才 #' + candidate.talentId }}</RouterLink></h3>
            <span v-if="candidate.displayName" class="talent-number">#{{ candidate.talentId }}</span>
            <span class="intent" :data-kind="candidate.intentStatus || 'unknown'">{{ intents[candidate.intentStatus ?? 'unknown'] }}</span>
          </div>
          <dl v-if="summaryFacts(candidate).length" class="profile-facts">
            <div v-for="fact in summaryFacts(candidate)" :key="fact.label"><dt>{{ fact.label }}</dt><dd :data-tone="fact.tone">{{ fact.value }}</dd></div>
          </dl>
          <dl v-if="summaryCareer(candidate).length" class="profile-career">
            <div v-for="fact in summaryCareer(candidate)" :key="fact.label">
              <dt>{{ fact.label }}</dt><dd :class="{ 'recent-work': fact.label === '最近任职' }">{{ fact.value }}</dd>
            </div>
          </dl>
          <p v-if="!summaryFacts(candidate).length && !summaryCareer(candidate).length" class="quiet">暂无可展示的档案摘要</p>
          <div v-if="matchRules.get(candidate.matchId)" class="match-rules" role="group" aria-label="命中的匹配规则">
            <div class="criteria hard" aria-label="硬性条件命中">
              <strong class="qualified"><CircleCheck v-if="matchRules.get(candidate.matchId)?.qualified" aria-hidden="true" />
                {{ matchRules.get(candidate.matchId)?.hard.length
                  ? `硬性条件 ${matchRules.get(candidate.matchId)?.passed.length}/${matchRules.get(candidate.matchId)?.hard.length} 通过`
                  : '未设硬性条件' }}
              </strong>
              <span v-for="(rule, ruleIndex) in matchRules.get(candidate.matchId)?.passed.slice(0, 4)" :key="rule.requirementId ?? ruleIndex">{{ rule.requirement }}</span>
              <small v-if="(matchRules.get(candidate.matchId)?.passed.length ?? 0) > 4" class="quiet">另有 {{ (matchRules.get(candidate.matchId)?.passed.length ?? 0) - 4 }} 项</small>
            </div>
            <div class="soft-criteria" aria-label="优先条件及加分项命中">
              <div v-for="{ tier, heading, units, count } in matchRules.get(candidate.matchId)?.blocks" :key="tier" class="criteria" :class="tier">
                <strong>{{ heading }} {{ count == null ? '无命中统计' : `命中 ${count} 项` }}</strong>
                <span v-for="unit in units.slice(0, 3)" :key="unit.key"><small v-if="unit.priority === 3" class="priority-label">高</small>{{ unit.label }}</span>
                <small v-if="units.length > 3" class="quiet">另有 {{ units.length - 3 }} 项</small>
              </div>
            </div>
          </div>
          <p v-if="matchRules.get(candidate.matchId)?.advantage" class="leading-proof">
            <strong>排在下一位之前</strong>{{ matchRules.get(candidate.matchId)?.advantage?.text }}<template v-if="matchRules.get(candidate.matchId)?.distinguishingRule">（{{ matchRules.get(candidate.matchId)?.distinguishingRule }}）</template>
          </p>
          <RecommendationFeedback :key="data.id + '/' + candidate.talentId" v-slot="{ review }" :window-id="data.id" :talent-id="candidate.talentId"
            :requirements="candidate.requirements" :records="candidate.feedback" :readonly="false"
            allow-fit @saved="(record, windowId, talentId) => emit('feedback', record, windowId, talentId)">
            <details class="evidence">
              <summary><ArrowRight aria-hidden="true" />查看逐项核验与证据</summary>
              <p class="quiet evidence-meta">核验时画像 v{{ candidate.profileVersion }}<template v-if="candidate.intentFields?.length"> · 意向项目：{{ candidate.intentFields.join('、') }}</template></p>
              <JobMatchResults :items="candidate.requirements" :job-id="data.jobId" :talent-id="candidate.talentId"
                allow-feedback @review="review" />
            </details>
          </RecommendationFeedback>
        </div>
      </li>
    </ol>
    <div v-else-if="narrowed && eligibleRows.length" class="desk-empty" role="status">
      <DocumentChecked aria-hidden="true" /><strong>没有符合当前筛选的推荐人才</strong>
      <button type="button" class="text-button" @click="resetFilters">清除筛选</button>
    </div>
    <div v-else-if="data.hasEffectiveCriteria === false" class="desk-empty" role="status">
      <DocumentChecked aria-hidden="true" /><strong>该岗位没有生效的匹配条件，暂不能推荐</strong>
      <p>请在岗位管理中确认匹配条件，再回来生成推荐。</p>
    </div>
    <div v-else class="desk-empty" role="status">
      <DocumentChecked aria-hidden="true" /><strong>{{ data.hasQualificationRules === true ? '暂无通过全部硬性条件的人才' : '暂无可推荐的人才' }}</strong>
      <p v-if="data.scanComplete === false">已核验的部分人才中暂未发现符合者，还可以继续核验。</p>
      <p v-else>暂未找到符合条件的人才。可以查看岗位条件，确认要求是否准确。</p>
    </div>
  </div>
</template>

<style scoped>
.scope-note { margin: 9px 18px 0; color: var(--quiet); font-size: var(--font-size-meta); }
.hit-filters { display: flex; flex-wrap: wrap; align-items: center; gap: 6px; padding: 8px 18px 12px; border-block-end: 1px solid var(--rule); color: var(--quiet); font-size: var(--font-size-meta); }
.hit-filters label { display: inline-flex; align-items: center; gap: 5px; padding: 4px 7px; border: 1px solid var(--rule); border-radius: 5px; cursor: pointer; }
.hit-filters label:has(:checked) { border-color: var(--accent); background: var(--accent-soft); color: var(--accent); }
.hit-filters input { accent-color: var(--accent); margin: 0; }
.matches { margin: 0; padding: 0; list-style: none; }
.match { display: grid; grid-template-columns: 26px minmax(0, 1fr); gap: 10px; margin-inline: 18px; padding: 15px 0; }
.match + .match { border-block-start: 1px solid var(--soft-rule); }
.position { align-self: start; text-align: center; color: var(--quiet); border-block-start: 2px solid var(--rule); padding: 3px 0; font-size: var(--font-size-emphasis); font-weight: var(--font-weight-bold); font-variant-numeric: tabular-nums; }
.match:first-child .position { color: var(--accent); border-color: currentColor; }
.match-top { display: flex; align-items: baseline; flex-wrap: wrap; gap: 5px 10px; }
.match-top h3, .match p { margin: 0; }
.candidate-link { color: var(--candidate-blue); font-weight: var(--font-weight-strong); text-decoration: none; overflow-wrap: anywhere; font-size: var(--font-size-emphasis); }
.candidate-link:hover { text-decoration: underline; }
.talent-number { color: var(--quiet); font-size: var(--font-size-caption); font-variant-numeric: tabular-nums; }
.intent { --intent-color: var(--quiet); margin-inline-start: auto; padding: 3px 7px; border-radius: 4px; color: var(--intent-color); background: color-mix(in srgb, var(--intent-color) 8%, var(--paper)); font-size: var(--font-size-caption); font-weight: var(--font-weight-semibold); }
.intent[data-kind='aligned'] { --intent-color: var(--candidate-teal); }
.intent[data-kind='different'] { --intent-color: var(--candidate-orange); }
.quiet, .profile-facts, .profile-career { overflow-wrap: anywhere; }
.profile-facts, .profile-career { display: flex; flex-wrap: wrap; gap: 4px 15px; margin: 7px 0 0; }
.profile-facts > div, .profile-career > div { display: flex; min-width: 0; gap: 5px; align-items: baseline; }
.profile-career > div:first-child, .profile-career > div:last-child { width: 100%; }
.profile-facts dt, .profile-career dt { flex: none; color: var(--quiet); font-size: var(--font-size-meta); }
.profile-facts dd, .profile-career dd { margin: 0; min-width: 0; }
.profile-facts dd { font-weight: var(--font-weight-semibold); }
.profile-facts dd[data-tone='education'] { color: var(--candidate-purple); }
.recent-work { color: var(--candidate-teal); font-weight: var(--font-weight-semibold); }
.match-rules { margin-block: 9px; border: 1px solid var(--soft-rule); border-radius: 6px; overflow: hidden; }
.qualified { display: inline-flex; align-items: center; gap: 3px; color: var(--accent); font-size: var(--font-size-meta); }
.qualified svg { width: 1em; height: 1em; }
.match .leading-proof { margin-block: 6px; overflow-wrap: anywhere; font-size: var(--font-size-meta); }
.leading-proof strong { margin-inline-end: 6px; color: var(--candidate-blue); }
.priority-label { font-size: var(--font-size-caption); color: var(--candidate-orange); font-weight: var(--font-weight-semibold); }
.match .evidence-meta { margin-block: 5px; }
.quiet { color: var(--quiet); font-size: var(--font-size-meta); }
.criteria { display: flex; flex-wrap: wrap; gap: 4px 7px; align-items: baseline; padding: 5px 9px; background: color-mix(in srgb, var(--criteria-color) 3%, var(--paper)); }
.soft-criteria > .criteria { border-block-start: 1px solid var(--soft-rule); }
.criteria.hard { --criteria-color: var(--candidate-teal); }
.criteria.preferred { --criteria-color: var(--candidate-blue); }
.criteria.tag { --criteria-color: var(--candidate-purple); }
.criteria strong { min-width: min(10em, 100%); color: var(--criteria-color); font-size: var(--font-size-meta); font-weight: var(--font-weight-semibold); font-variant-numeric: tabular-nums; }
.criteria span { display: inline-flex; align-items: center; gap: 3px; max-width: 100%; overflow-wrap: anywhere; padding: 2px 6px; border-radius: 4px; color: var(--criteria-color); background: color-mix(in srgb, var(--criteria-color) 9%, var(--paper)); font-size: var(--font-size-meta); }
.criteria svg, .evidence summary svg { flex: none; width: 1em; height: 1em; }
.evidence { margin-block-start: 6px; }
.evidence > summary { display: flex; align-items: center; gap: 4px; width: fit-content; color: var(--accent); font-size: var(--font-size-meta); font-weight: var(--font-weight-semibold); }
.evidence > summary::-webkit-details-marker { display: none; }
.evidence[open] > summary svg { transform: rotate(90deg); }
</style>
