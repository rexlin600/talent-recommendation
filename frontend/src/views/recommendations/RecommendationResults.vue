<script setup lang="ts">
import { computed, ref, watch } from 'vue'
import { ArrowRight, CircleCheck, DocumentChecked } from '@element-plus/icons-vue'
import type { components } from '../../api/schema'
import JobMatchResults from '../../components/management/JobMatchResults.vue'
import RecommendationFeedback from '../../components/management/RecommendationFeedback.vue'
import RecommendationReviewList from './RecommendationReviewList.vue'
import { matchedCount, rankingAdvantage, recommendationListMode, reviewShortfall } from './reviewPresentation'
import type { MatchWindow } from './useRecommendationDesk'

const props = defineProps<{ data: MatchWindow; readonly: boolean }>()
type Candidate = components['schemas']['RecommendationCandidate']
type Review = components['schemas']['RecommendationReview']
type Feedback = components['schemas']['RecommendationFeedback']
const emit = defineEmits<{ feedback: [record: Feedback, windowId: string, talentId: string] }>()
const tabs = ['推荐人才', '待核验', '排除原因'] as const
const tab = ref<typeof tabs[number]>('推荐人才')
const mode = computed(() => recommendationListMode(props.readonly, props.data.hasEffectiveCriteria, props.data.hasQualificationRules))
const markedBaseline = computed(() => mode.value === 'browse' || mode.value === 'rank-only')
const pendingCondition = ref('')
const contactPermission = ref<Review['contactPermission'] | ''>('')
const excludedCondition = ref('')
const loadedConditions = ref<Record<string, string>>({})
watch(() => props.data.id, () => {
  tab.value = '推荐人才'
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
const educationLevels = ['高中及以下', '大专', '本科', '硕士', '博士', '其他']
const intents = { aligned: '意向相符', different: '意向有差异', unknown: '意向资料不足' } as const
const groups = [
  ['hard', '硬性条件'],
  ['preferred', '优先条件'],
  ['tag', '加分项'],
] as const
type Tier = typeof groups[number][0]
type Rule = Candidate['requirements'][number]
function criteria(row: Candidate, tier: Tier) {
  const inputs = row.requirements.filter(item => tier === 'hard' ? item.required :
    !item.required && item.tier === tier && item.useRank !== false && item.use !== 'opportunity' && item.use !== 'review')
  const verified = (item: Rule) => item.state === 'supported' && Boolean(item.evidence?.length)
  const blockedGroups = new Set(inputs.filter(item => item.experienceGroup && !verified(item)).map(item => item.experienceGroup))
  const hits = inputs.filter(item => verified(item) && !blockedGroups.has(item.experienceGroup))
    .sort((left, right) => (right.priority ?? 0) - (left.priority ?? 0))
  const shown = new Set<string>()
  return hits.filter(item => !shown.has(item.requirement) && Boolean(shown.add(item.requirement)))
}
const matchRules = computed(() => new Map(props.data.items.map((row, index, rows) => {
  const blocks = groups.map(([tier, heading]) => ({ tier, heading, rules: criteria(row, tier) }))
  const lead = blocks.flatMap(block => block.rules.map(rule => ({ ...rule, tier: block.tier })))
    .sort((a, b) => ({ preferred: 0, tag: 1, hard: 2 })[a.tier] - ({ preferred: 0, tag: 1, hard: 2 })[b.tier])
    .find(rule => rule.observation?.trim() && rule.observation.trim() !== rule.requirement.trim())
  const advantage = props.readonly ? null : rankingAdvantage(row, rows[index + 1])
  const tier = advantage?.tier
  let distinguishingRule: string | undefined
  if (advantage && (tier === 'preferred' || tier === 'tag') && rows[index + 1]) {
    const nextHits = new Set(criteria(rows[index + 1], tier).map(rule => rule.requirement))
    const examples = blocks.find(block => block.tier === tier)?.rules.filter(rule =>
      (advantage.priority == null || rule.priority === advantage.priority) && !nextHits.has(rule.requirement))
    if (examples?.length === 1) distinguishingRule = examples[0].requirement
  }
  return [row.matchId, { blocks, lead, advantage, distinguishingRule, hardCount: row.requirements.filter(rule => rule.required).length }] as const
})))
function summaryFacts(candidate: Candidate) {
  const summary = candidate.profileSummary
  if (!summary) return []
  const months = summary.totalWorkMonths
  return [
    summary.educationLevel ? educationLevels[summary.educationLevel - 1] : null,
    months == null ? null : months === 0 ? '累计工作 0 个月' :
      '累计工作 ' + [months >= 12 ? Math.floor(months / 12) + ' 年' : '', months % 12 ? months % 12 + ' 个月' : ''].filter(Boolean).join(' '),
    summary.currentLocation,
  ].filter(Boolean)
}
function preferred(candidate: Candidate) { return matchedCount(candidate.preferredHits) }
function tags(candidate: Candidate) { return matchedCount(candidate.tagHits) }

</script>

<template>
  <div class="results-sections">
    <div class="result-filters" role="group" aria-label="推荐结果分类">
      <button v-for="(title, index) in tabs" :key="title" type="button" :aria-pressed="tab === title"
        @click="tab = title">{{ index === 0 && markedBaseline ? '基础候选' : title }}<span>{{ [data.items.length, data.unknownCount, data.excludedCount][index] }}</span></button>
    </div>
    <template v-if="tab === '推荐人才'">
      <p v-if="mode === 'browse'" class="scope-note baseline"><strong>基础候选，仅供浏览。</strong>没有用于匹配的生效条件，请先校准岗位条件。</p>
      <p v-else-if="mode === 'rank-only'" class="scope-note baseline"><strong>未设硬性条件。</strong>名单仅按优先条件、加分项和意向提供排序线索，不代表已通过资格核验。</p>
      <p v-else-if="readonly && data.items.length" class="scope-note">按当时保留的顺序查看窗口席位与核验依据。</p>
      <p v-else-if="data.items.length" class="scope-note">仅展示硬性条件全部通过的人才。先按优先条件、再按加分项排序，同分参考求职意向。</p>
      <ol v-if="data.items.length" class="matches" :aria-label="markedBaseline ? '按顺序排列的基础候选' : '按推荐顺序排列的人才'">
        <li v-for="(candidate, index) in data.items" :key="candidate.matchId" class="match">
          <div class="position" :aria-label="(markedBaseline ? '候选顺序 ' : '推荐顺序 ') + (readonly ? candidate.position : index + 1)">{{ String(readonly ? candidate.position : index + 1).padStart(2, '0') }}</div>
          <div class="match-body">
            <div class="match-top">
              <h3><RouterLink class="candidate-link" :to="{ name: 'talents', query: { id: candidate.talentId } }">{{ !readonly && candidate.displayName ? candidate.displayName : '人才 #' + candidate.talentId }}</RouterLink></h3>
              <span v-if="!readonly && candidate.displayName" class="talent-number">#{{ candidate.talentId }}</span>
            </div>
            <template v-if="!readonly">
              <p v-if="candidate.profileSummary?.recentPosition || candidate.profileSummary?.recentCompany" class="recent-work">
                <span class="quiet">最近任职</span>
                <strong v-if="candidate.profileSummary?.recentPosition">{{ candidate.profileSummary.recentPosition }}</strong>
                <span v-if="candidate.profileSummary?.recentCompany" class="recent-company">{{ candidate.profileSummary.recentCompany }}</span>
              </p>
              <p v-if="summaryFacts(candidate).length" class="profile-facts">{{ summaryFacts(candidate).join(' · ') }}</p>
              <p v-if="!summaryFacts(candidate).length && !(candidate.profileSummary?.recentPosition || candidate.profileSummary?.recentCompany)" class="quiet">暂无可展示的档案摘要</p>
            </template>
            <div class="match-rules" role="group" aria-label="命中的匹配规则">
              <div class="rule-summary">
                <strong v-if="!markedBaseline && !readonly && matchRules.get(candidate.matchId)?.hardCount" class="qualified"><CircleCheck aria-hidden="true" />硬性条件 {{ matchRules.get(candidate.matchId)?.hardCount }}/{{ matchRules.get(candidate.matchId)?.hardCount }} 项通过</strong>
                <span v-if="preferred(candidate)" class="quiet">优先命中 {{ preferred(candidate) }} 项</span>
                <span v-if="tags(candidate)" class="quiet">加分命中 {{ tags(candidate) }} 项</span>
                <span class="intent" :data-kind="candidate.intentStatus || 'unknown'">{{ intents[candidate.intentStatus ?? 'unknown'] }}</span>
              </div>
              <p v-if="matchRules.get(candidate.matchId)?.advantage" class="leading-proof">
                <strong>排在下一位之前：</strong>{{ matchRules.get(candidate.matchId)?.advantage?.text }}<template v-if="matchRules.get(candidate.matchId)?.distinguishingRule">（{{ matchRules.get(candidate.matchId)?.distinguishingRule }}）</template>
              </p>
              <p v-else-if="matchRules.get(candidate.matchId)?.lead" class="leading-proof">
                <strong>{{ matchRules.get(candidate.matchId)?.lead?.tier === 'hard' ? '硬性核验' : '排序依据' }}：</strong>
                {{ matchRules.get(candidate.matchId)?.lead?.requirement }}<span> · {{ matchRules.get(candidate.matchId)?.lead?.observation }}</span>
              </p>
              <template v-for="{ tier, heading, rules } in matchRules.get(candidate.matchId)?.blocks" :key="tier">
                <div v-if="rules.length" class="criteria" :class="tier" :aria-label="'已满足的' + heading">
                  <strong>{{ heading }}</strong>
                  <span v-for="rule in rules.slice(0, 3)" :key="rule.requirement">
                    <small v-if="tier !== 'hard' && rule.priority === 3" class="priority-label">高</small>{{ rule.requirement }}
                  </span>
                  <small v-if="rules.length > 3" class="quiet">另有 {{ rules.length - 3 }} 条</small>
                </div>
              </template>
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
      <div v-else class="desk-empty" role="status">
        <DocumentChecked aria-hidden="true" /><strong>{{ markedBaseline ? '暂未发现可浏览的候选人' : '暂无通过硬性条件的人才' }}</strong>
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
.quiet, .recent-work, .profile-facts { overflow-wrap: anywhere; }
.match .recent-work { display: flex; flex-wrap: wrap; align-items: baseline; gap: 3px 8px; margin-block-start: 4px; }
.recent-company { color: var(--candidate-teal); }
.match .profile-facts { margin-block-start: 3px; }
.match-rules { margin-block-start: 9px; padding-block-start: 6px; border-block-start: 1px solid var(--soft-rule); }
.rule-summary { display: flex; gap: 5px 10px; flex-wrap: wrap; align-items: center; }
.qualified { display: inline-flex; align-items: center; gap: 3px; color: var(--accent); font-size: var(--font-size-meta); }
.qualified svg { width: 1em; height: 1em; }
.match .leading-proof { margin-block-start: 4px; overflow-wrap: anywhere; font-size: var(--font-size-meta); }
.leading-proof span { color: var(--quiet); }
.priority-label { font-size: var(--font-size-caption); color: var(--candidate-orange); font-weight: var(--font-weight-semibold); }
.match .evidence-meta { margin-block: 5px; }
.quiet { color: var(--quiet); font-size: var(--font-size-meta); }
.criteria { display: flex; flex-wrap: wrap; gap: 4px; margin-block: 6px; }
.criteria { align-items: center; }
.criteria strong { color: var(--quiet); font-size: var(--font-size-meta); font-weight: var(--font-weight-semibold); }
.criteria.preferred span { color: var(--candidate-green); background: #eaf4ef; }
.criteria span { display: inline-flex; align-items: center; gap: 3px; max-width: 100%; overflow-wrap: anywhere; padding: 2px 6px; border-radius: 4px; color: var(--candidate-purple); background: #f4f0f8; font-size: var(--font-size-meta); }
.criteria svg, .evidence summary svg { flex: none; width: 1em; height: 1em; }
.evidence { margin-block-start: 6px; }
.evidence > summary { display: flex; align-items: center; gap: 4px; width: fit-content; color: var(--accent); font-size: var(--font-size-meta); font-weight: var(--font-weight-semibold); }
.evidence > summary::-webkit-details-marker { display: none; }
.evidence[open] > summary svg { transform: rotate(90deg); }
.review-list > li { padding: 12px 18px; }
</style>
