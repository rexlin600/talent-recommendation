<script setup lang="ts">
import { computed, ref, watch } from 'vue'
import { talentJobSearchLabel } from '../../api/talents'
import { formatWorkDuration, resumeEducationLabel, resumeGenderLabel } from '../resumes/resumePresentation'
import { ArrowRight, CircleCheck, DocumentChecked } from '@element-plus/icons-vue'
import type { components } from '../../api/schema'
import JobMatchResults from '../../components/management/JobMatchResults.vue'
import RecommendationFeedback from '../../components/management/RecommendationFeedback.vue'
import RecommendationReviewList from './RecommendationReviewList.vue'
import { hasOccupationalCondition, hardChecks, matchedCount, rankingAdvantage, recommendationListMode, reviewShortfall, verifiedRankingUnits } from './reviewPresentation'
import type { MatchWindow } from './useRecommendationDesk'

const props = defineProps<{ data: MatchWindow; readonly: boolean }>()
type Candidate = components['schemas']['RecommendationCandidate']
type Review = components['schemas']['RecommendationReview']
type Feedback = components['schemas']['RecommendationFeedback']
const emit = defineEmits<{ feedback: [record: Feedback, windowId: string, talentId: string] }>()
const tabs = ['推荐人才', '待核验', '排除原因'] as const
const tab = ref<typeof tabs[number]>('推荐人才')
const requirePreferredHit = ref(false)
const requireBonusHit = ref(false)
const requireIndustryHit = ref(false)
const requireRoleHit = ref(false)
const mode = computed(() => recommendationListMode(props.readonly, props.data.hasEffectiveCriteria, props.data.hasQualificationRules))
const markedBaseline = computed(() => mode.value === 'browse' || mode.value === 'rank-only')
const pendingCondition = ref('')
const contactPermission = ref<Review['contactPermission'] | ''>('')
const excludedCondition = ref('')
const loadedConditions = ref<Record<string, string>>({})
watch(() => props.data.id, () => {
  tab.value = '推荐人才'
  requirePreferredHit.value = false
  requireBonusHit.value = false
  requireIndustryHit.value = false
  requireRoleHit.value = false
  pendingCondition.value = ''
  contactPermission.value = ''
  excludedCondition.value = ''
  loadedConditions.value = {}
})
function mergeConditions(rows: Review[]) {
  for (const row of rows)
    for (const item of row.requirements)
      if (reviewShortfall(item) && item.requirementId) loadedConditions.value[item.requirementId] = item.requirement
}
const pendingOptions = computed(() => {
  if (props.data.pendingConditions) return props.data.pendingConditions.map(row => [row.requirementId, row.label] as const)
  const available = { ...loadedConditions.value }
  for (const row of props.data.pending ?? [])
    for (const item of row.requirements)
      if (reviewShortfall(item) && item.requirementId) available[item.requirementId] = item.requirement
  return Object.entries(available)
})
const intents = { aligned: '意向相符', different: '意向有差异', unknown: '意向资料不足' } as const
const softTiers = [['preferred', '优先条件'], ['tag', '加分项']] as const
const eligibleRows = computed(() => props.data.items.filter(row => {
  // Older or inconsistent live payloads must not claim a hard-condition pass.
  if (props.readonly) return true
  const checks = hardChecks(row.requirements)
  return checks.qualified || (markedBaseline.value && props.data.hasQualificationRules === false && !checks.hard.length)
}))
const industryFilterAvailable = computed(() => eligibleRows.value.some(row => hasOccupationalCondition(row.requirements, 'industry')))
const roleFilterAvailable = computed(() => eligibleRows.value.some(row => hasOccupationalCondition(row.requirements, 'role')))
const narrowed = computed(() => !props.readonly && (requirePreferredHit.value || requireBonusHit.value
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
  const advantage = props.readonly ? null : rankingAdvantage(row, next)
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
    { label: '学历', value: education && summary.educationStatus === 'ongoing' ? education + '在读' : education },
    { label: summary.educationStatus === 'ongoing' ? '就读院校' : summary.educationStatus === 'ended' ? '毕业院校' : '院校', value: summary.schoolName },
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
    <div class="result-filters" role="group" aria-label="推荐结果分类">
      <button v-for="(title, index) in tabs" :key="title" type="button" :aria-pressed="tab === title"
        @click="tab = title">{{ index === 0 ? (readonly ? '历史席位' : markedBaseline ? '基础候选' : title) : title }}<span>{{ [eligibleRows.length, data.unknownCount, data.excludedCount][index] }}</span></button>
    </div>
    <template v-if="tab === '推荐人才'">
      <p v-if="mode === 'browse'" class="scope-note baseline"><strong>基础候选，仅供浏览。</strong>没有用于匹配的生效条件，请先校准岗位条件。</p>
      <p v-else-if="mode === 'rank-only'" class="scope-note baseline"><strong>未设硬性条件。</strong>名单仅按优先条件、加分项和意向提供排序线索，不代表已通过资格核验。</p>
      <p v-else-if="readonly && rows.length" class="scope-note">按当时保留的顺序查看窗口席位与核验依据。</p>
      <p v-else-if="eligibleRows.length" class="scope-note">仅展示硬性条件全部通过的人才。先按优先条件、再按加分项排序，同分参考求职意向。</p>
      <div v-if="!readonly && mode !== 'browse' && eligibleRows.length" class="hit-filters" role="group" aria-label="筛选已通过硬性条件的人才">
        <label><input v-model="requirePreferredHit" type="checkbox" /> 命中优先条件</label>
        <label><input v-model="requireBonusHit" type="checkbox" /> 命中加分项</label>
        <label v-if="industryFilterAvailable"><input v-model="requireIndustryHit" type="checkbox" /> 命中行业条件</label>
        <label v-if="roleFilterAvailable"><input v-model="requireRoleHit" type="checkbox" /> 命中岗位／职能条件</label>
        <span v-if="narrowed" class="quiet" role="status">筛选后 {{ rows.length }} / {{ eligibleRows.length }} 人</span>
      </div>
      <ol v-if="rows.length" class="matches" :aria-label="readonly ? '当时保留的窗口席位' : markedBaseline ? '按顺序排列的基础候选' : '按推荐顺序排列的人才'">
        <li v-for="(candidate, index) in rows" :key="candidate.matchId" class="match">
          <div class="position" :aria-label="(readonly ? '历史席位 ' : markedBaseline ? '候选顺序 ' : '推荐顺序 ') + (readonly ? candidate.position : index + 1)">{{ String(readonly ? candidate.position : index + 1).padStart(2, '0') }}</div>
          <div class="match-body">
            <div class="match-top">
              <h3><RouterLink class="candidate-link" :to="{ name: 'talents', query: { id: candidate.talentId } }">{{ !readonly && candidate.displayName ? candidate.displayName : '人才 #' + candidate.talentId }}</RouterLink></h3>
              <span v-if="!readonly && candidate.displayName" class="talent-number">#{{ candidate.talentId }}</span>
            </div>
            <template v-if="!readonly">
              <dl v-if="summaryFacts(candidate).length" class="profile-facts">
                <div v-for="fact in summaryFacts(candidate)" :key="fact.label"><dt>{{ fact.label }}</dt><dd>{{ fact.value }}</dd></div>
              </dl>
              <dl v-if="summaryCareer(candidate).length" class="profile-career">
                <div v-for="fact in summaryCareer(candidate)" :key="fact.label">
                  <dt>{{ fact.label }}</dt><dd :class="{ 'recent-work': fact.label === '最近任职' }">{{ fact.value }}</dd>
                </div>
              </dl>
              <p v-if="!summaryFacts(candidate).length && !summaryCareer(candidate).length" class="quiet">暂无可展示的档案摘要</p>
            </template>
            <div v-if="matchRules.get(candidate.matchId)?.advantage || !readonly" class="match-rationale">
              <p v-if="matchRules.get(candidate.matchId)?.advantage" class="leading-proof">
                <strong>排在下一位之前：</strong>{{ matchRules.get(candidate.matchId)?.advantage?.text }}<template v-if="matchRules.get(candidate.matchId)?.distinguishingRule">（{{ matchRules.get(candidate.matchId)?.distinguishingRule }}）</template>
              </p>
              <p v-if="!readonly" class="intent" :data-kind="candidate.intentStatus || 'unknown'">{{ intents[candidate.intentStatus ?? 'unknown'] }}</p>
            </div>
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
            <RecommendationFeedback :key="data.id + '/' + candidate.talentId" v-slot="{ review }" :window-id="data.id" :talent-id="candidate.talentId"
              :requirements="candidate.requirements" :records="candidate.feedback" :readonly="readonly"
              :allow-fit="mode !== 'browse'" @saved="(record, windowId, talentId) => emit('feedback', record, windowId, talentId)">
              <details class="evidence">
                <summary><ArrowRight aria-hidden="true" />查看逐项核验与证据</summary>
                <p class="quiet evidence-meta">核验时画像 v{{ candidate.profileVersion }}<template v-if="candidate.intentFields?.length"> · 意向项目：{{ candidate.intentFields.join('、') }}</template></p>
                <JobMatchResults :items="candidate.requirements" :job-id="data.jobId" :talent-id="candidate.talentId"
                  :allow-feedback="!readonly" @review="review" />
              </details>
            </RecommendationFeedback>
          </div>
        </li>
      </ol>
      <div v-else-if="narrowed && eligibleRows.length" class="desk-empty" role="status">
        <DocumentChecked aria-hidden="true" /><strong>没有符合当前筛选的候选人</strong>
        <button type="button" class="text-button" @click="requirePreferredHit = false; requireBonusHit = false; requireIndustryHit = false; requireRoleHit = false">清除筛选</button>
      </div>
      <div v-else class="desk-empty" role="status">
        <DocumentChecked aria-hidden="true" /><strong>{{ readonly ? '此窗口没有保留席位' : markedBaseline ? '暂未发现可浏览的候选人' : '暂无通过硬性条件的人才' }}</strong>
        <p>{{ data.unknownCount ? '有资料不足的人才，可切换到「待核验」查看缺少的证据。'
          : data.scanComplete === false ? '已核验的部分人才中暂未发现符合者；这不代表人才库无人符合。'
          : '本窗口未找到符合者，可查看岗位条件与排除原因。' }}</p>
      </div>
    </template>
    <template v-else-if="tab === '待核验'">
      <p class="scope-note">资料不足不是不符合。数量为窗口核验记录数，明细按当前权限展示。联系前请在人才档案核验可用范围。</p>
      <div class="review-controls">
        <label v-if="pendingOptions.length" class="review-filter">缺失条件
          <select v-model="pendingCondition">
            <option value="">全部缺失条件</option>
            <option v-for="[id, label] in pendingOptions" :key="id" :value="id">{{ label }}</option>
          </select>
        </label>
        <label class="review-filter">联系授权
          <select v-model="contactPermission">
            <option value="">全部授权状态</option>
            <option value="confirmed">已记录联系授权</option>
            <option value="unknown">联系授权待确认</option>
          </select>
        </label>
      </div>
      <RecommendationReviewList :window-id="data.id" :job-id="data.jobId" decision="pending" :requirement-id="pendingCondition"
        :readonly="readonly" :contact-permission="contactPermission" @loaded="mergeConditions" @feedback="(record, windowId, talentId) => emit('feedback', record, windowId, talentId)" />
    </template>
    <template v-else>
      <p class="scope-note">仅把明确不满足的硬性条件列作排除。一人可能涉及多项，汇总数不能相加；明细按当前权限展示。</p>
      <ul v-if="data.exclusionReasons?.length" class="review-list" aria-label="按条件归类的排除原因">
        <li v-for="reason in data.exclusionReasons" :key="reason.requirementId">
          <div class="match-top">
            <button class="text-button" type="button" :aria-expanded="excludedCondition === reason.requirementId"
              @click="excludedCondition = excludedCondition === reason.requirementId ? '' : reason.requirementId">{{ reason.label }}（{{ reason.count }} 人）</button>
            <RouterLink class="text-button" :to="{ name: 'jobs', query: { id: data.jobId, requirement: reason.requirementId } }">查看岗位条件</RouterLink>
          </div>
          <RecommendationReviewList v-if="excludedCondition === reason.requirementId" :window-id="data.id" :job-id="data.jobId"
            decision="excluded" :requirement-id="reason.requirementId" readonly />
        </li>
      </ul>
      <div v-else class="desk-empty" role="status"><strong>{{ data.excludedCount ? '暂无可展示的排除明细' : '没有因硬性条件被排除的人才' }}</strong></div>
    </template>
  </div>
</template>

<style scoped>
.result-filters { display: flex; flex-wrap: wrap; gap: 2px 16px; padding: 0 18px; border-block-end: 1px solid var(--rule); }
.result-filters button { background: transparent; color: var(--quiet); border: 0; border-block-end: 2px solid transparent; padding: 10px 1px 8px; font-size: var(--font-size-subheading); }
.result-filters button[aria-pressed='true'] { color: var(--accent); border-color: var(--accent); font-weight: var(--font-weight-bold); }
.result-filters button span { display: inline-block; margin-inline-start: 5px; min-width: 17px; padding-inline: 4px; border-radius: 4px; color: var(--quiet); background: var(--desk); font-size: var(--font-size-caption); }
.result-filters button[aria-pressed='true'] span { background: #e4f2ec; color: var(--accent); }
.scope-note { margin: 9px 18px 0; color: var(--quiet); font-size: var(--font-size-meta); }
.scope-note.baseline { margin-block-end: 8px; padding: 6px 9px; color: var(--candidate-orange); background: #fff6eb; border-radius: 4px; }
.hit-filters { display: flex; flex-wrap: wrap; align-items: center; gap: 6px 14px; margin: 9px 18px 2px; color: var(--quiet); font-size: var(--font-size-meta); }
.hit-filters label { display: inline-flex; align-items: center; gap: 4px; }
.hit-filters input { accent-color: var(--accent); margin: 0; }
.review-controls { display: flex; flex-wrap: wrap; gap: 5px 12px; padding: 8px 18px; }
.review-filter { display: flex; align-items: center; flex-wrap: wrap; gap: 6px; color: var(--quiet); }
.review-filter select { max-width: 100%; }
.matches, .review-list { margin: 0; padding: 0; list-style: none; }
.match { display: grid; grid-template-columns: 26px minmax(0, 1fr); gap: 10px; margin-inline: 18px; padding: 15px 0; }
.match + .match, .review-list li + li { border-block-start: 1px solid var(--soft-rule); }
.position { align-self: start; text-align: center; color: var(--quiet); background: var(--desk); border-radius: 4px; padding: 3px 2px; font-size: var(--font-size-meta); font-variant-numeric: tabular-nums; }
.match:first-child .position { color: var(--accent); background: #e4f2ec; }
.match-top { display: flex; align-items: baseline; flex-wrap: wrap; gap: 5px 10px; }
.match-top h3, .match p { margin: 0; }
.candidate-link { color: var(--candidate-blue); font-weight: var(--font-weight-strong); text-decoration: none; overflow-wrap: anywhere; font-size: var(--font-size-emphasis); }
.candidate-link:hover { text-decoration: underline; }
.talent-number { color: var(--quiet); font-size: var(--font-size-caption); font-variant-numeric: tabular-nums; }
.intent { color: var(--quiet); font-size: var(--font-size-meta); }
.intent[data-kind='aligned'] { color: var(--candidate-teal); }
.intent[data-kind='different'] { color: var(--candidate-orange); }
.quiet, .profile-facts, .profile-career { overflow-wrap: anywhere; }
.profile-facts, .profile-career { display: flex; flex-wrap: wrap; gap: 4px 15px; margin: 5px 0 0; }
.profile-facts > div, .profile-career > div { display: flex; min-width: 0; gap: 5px; align-items: baseline; }
.profile-career > div:first-child, .profile-career > div:last-child { width: 100%; }
.profile-facts dt, .profile-career dt { flex: none; color: var(--quiet); font-size: var(--font-size-meta); }
.profile-facts dd, .profile-career dd { margin: 0; min-width: 0; }
.recent-work { color: var(--candidate-teal); font-weight: var(--font-weight-semibold); }
.match-rules { margin-block-start: 9px; padding-block-start: 6px; border-block-start: 1px solid var(--soft-rule); }
.qualified { display: inline-flex; align-items: center; gap: 3px; color: var(--accent); font-size: var(--font-size-meta); }
.qualified svg { width: 1em; height: 1em; }
.match-rationale { margin-block-start: 5px; }
.match .leading-proof { margin-block-start: 4px; overflow-wrap: anywhere; font-size: var(--font-size-meta); }
.leading-proof span { color: var(--quiet); }
.priority-label { font-size: var(--font-size-caption); color: var(--candidate-orange); font-weight: var(--font-weight-semibold); }
.match .evidence-meta { margin-block: 5px; }
.quiet { color: var(--quiet); font-size: var(--font-size-meta); }
.criteria { display: flex; flex-wrap: wrap; gap: 4px; align-items: center; }
.soft-criteria { display: flex; flex-wrap: wrap; gap: 5px 12px; margin-block: 6px; }
.match .intent { margin-block-start: 5px; }
.criteria strong { color: var(--quiet); font-size: var(--font-size-meta); font-weight: var(--font-weight-semibold); }
.criteria.hard strong { color: var(--candidate-teal); }
.criteria.hard span { color: var(--candidate-teal); background: #eaf4ef; }
.criteria.preferred strong { color: var(--candidate-blue); }
.criteria.preferred span { color: var(--candidate-blue); background: #ebf2fb; }
.criteria.tag strong { color: var(--candidate-purple); }
.criteria span { display: inline-flex; align-items: center; gap: 3px; max-width: 100%; overflow-wrap: anywhere; padding: 2px 6px; border-radius: 4px; color: var(--candidate-purple); background: #f4f0f8; font-size: var(--font-size-meta); }
.criteria svg, .evidence summary svg { flex: none; width: 1em; height: 1em; }
.evidence { margin-block-start: 6px; }
.evidence > summary { display: flex; align-items: center; gap: 4px; width: fit-content; color: var(--accent); font-size: var(--font-size-meta); font-weight: var(--font-weight-semibold); }
.evidence > summary::-webkit-details-marker { display: none; }
.evidence[open] > summary svg { transform: rotate(90deg); }
.review-list > li { padding: 12px 18px; }
</style>
