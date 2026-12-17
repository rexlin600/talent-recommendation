import type { components } from '../../api/schema'

type Requirement = components['schemas']['RequirementResult']
type Term = components['schemas']['RequirementTermResult']

/** Only report the current request's provider and outcomes. Older responses omit both. */
export function semanticRecall(
  stats?: components['schemas']['RecommendationFunnel'] | null,
): { detail: string; warning?: string } | undefined {
  if (!stats?.vectorStatus) return
  const source = stats.vectorBackend === 'milvus' ? 'Milvus' : ''
  const label = source ? `语义召回（${source}）` : '语义召回'
  const progress =
    stats.vectorQueries === 1 && stats.vectorSucceeded === 1
      ? '整岗查询成功'
      : stats.vectorQueries && stats.vectorSucceeded != null
        ? `${stats.vectorQueries} 个片段中 ${stats.vectorSucceeded} 个查询成功`
        : ''
  switch (stats.vectorStatus) {
    case 'ok':
      return { detail: `${label}，${progress || '查询成功'}。` }
    case 'empty':
      return { detail: `${label}，本次未召回相似经历。` }
    case 'disabled':
      return { detail: '语义召回未启用。' }
    case 'skipped':
      return { detail: '当前人才池无人满足必要条件，已跳过本次召回。' }
    case 'no_query':
      return { detail: '本岗暂无可用的语义查询。' }
    case 'partial':
      if (stats.vectorStaleCount) {
        return {
          detail: `${label}，已忽略 ${stats.vectorStaleCount} 位人才的旧版语义匹配。`,
          warning: '部分人才的语义索引正在更新，推荐结果可能不全，可稍后刷新。',
        }
      }
      if (stats.vectorExpansions && stats.vectorQueries === stats.vectorSucceeded) {
        const result = stats.vectorStop === 'deadline' ? '超时' : '未完成'
        return {
          detail: `${label}，首轮查询已完成，部分扩展查询${result}。`,
          warning: `部分语义扩展查询${result}，已保留首轮匹配结果。`,
        }
      }
      if (stats.vectorStop === 'deadline') {
        return {
          detail: `${label}，部分查询超时，已保留完成的结果。`,
          warning: '语义召回超时，推荐结果可能不全，可稍后刷新。',
        }
      }
      return {
        detail: `${label}，${progress || '部分查询未完成'}。`,
        warning: '部分语义查询未完成，推荐结果可能不全，可稍后刷新。',
      }
    case 'unavailable':
      return {
        detail: `${label}暂不可用。`,
        warning: '语义召回暂不可用，当前仅展示其他渠道的推荐结果，可稍后刷新。',
      }
  }
}

/** Priority counts are calculated by the matcher, including same-experience deduplication. */
export function matchedCount(buckets?: number[] | null) {
  if (!buckets?.length) return null
  return buckets.reduce((sum, number) => sum + number, 0)
}

const verifiedCondition = (item: Term) =>
  item.state === 'supported' && Boolean(item.evidence?.some(source => source.snippet?.trim()))

export const occupationalDimensions = {
  position: '岗位',
  industry: '行业',
  work_content: '工作内容',
} as const
export type OccupationalDimension = keyof typeof occupationalDimensions
type OccupationalMatches = NonNullable<
  components['schemas']['RecommendationCandidate']['occupationalMatches']
>

type Evidence = components['schemas']['ProfileEvidence']
export const evidenceRecordKey = (source: Evidence) =>
  [source.resumeId, source.revision, source.sourceType, source.recordId].join('/')

function occupationalExperienceRecords(matches: OccupationalMatches) {
  const records = new Map<string, { label: string; dimensions: Set<OccupationalDimension> }>()
  for (const match of matches) {
    for (const entry of [match, ...(match.additionalMatches ?? [])]) {
      const { evidence } = entry
      if (
        !evidence.snippet?.trim() ||
        (evidence.sourceType !== 'resume_work_experience' &&
          evidence.sourceType !== 'resume_project_experience')
      )
        continue
      const key = evidenceRecordKey(evidence)
      const record = records.get(key) ?? { label: '', dimensions: new Set<OccupationalDimension>() }
      record.label ||= entry.experienceLabel ?? ''
      record.dimensions.add(match.dimension)
      records.set(key, record)
    }
  }
  return records
}

export function sharedExperienceDimensions(matches: OccupationalMatches) {
  return Math.max(
    0,
    ...[...occupationalExperienceRecords(matches).values()].map(record => record.dimensions.size),
  )
}

export function hardChecks(requirements: Requirement[]) {
  const hard = requirements.filter(item => item.required)
  const passed = hard.filter(verifiedCondition)
  const allowedUnknown = hard.filter(allowsUnknownQualification)
  return {
    hard,
    passed,
    allowedUnknown,
    qualified: hard.length > 0 && passed.length + allowedUnknown.length === hard.length,
  }
}

function allowsUnknownQualification(item: Requirement) {
  return item.required && item.state === 'unknown' && item.allowUnknown === true
}

export function showRecommendedCandidate(
  {
    requirements,
    occupationalMatches,
    scoreBreakdown,
    routeHits,
  }: Pick<Candidate, 'requirements' | 'occupationalMatches' | 'scoreBreakdown' | 'routeHits'>,
  {
    hasEffectiveCriteria,
    hasQualificationRules,
    criteria,
  }: Pick<
    components['schemas']['LiveRecommendationPage'],
    'hasEffectiveCriteria' | 'hasQualificationRules' | 'criteria'
  >,
) {
  if (hasEffectiveCriteria === false) return false
  if (scoreBreakdown) {
    // V4 already has the verified decision and trace. Legacy occupational snippets
    // and per-field rank evidence cannot be used as the inclusion rule here.
    const hard = requirements.filter(r => r.required)
    return Boolean(
      routeHits?.length &&
      scoreBreakdown.evidenceRefs.length &&
      (!hasQualificationRules || hard.length) &&
      hard.every(c => c.state === 'supported' || allowsUnknownQualification(c)),
    )
  }
  if (
    !occupationalMatches?.some(
      match =>
        match.evidence?.snippet?.trim() ||
        match.additionalMatches?.some(entry => entry.evidence?.snippet?.trim()),
    )
  )
    return false
  const checks = hardChecks(requirements)
  // A missing result for one hard requirement must not be hidden by a pass on another.
  if (
    criteria?.rules?.some(
      rule =>
        rule.tier === 'hard' &&
        rule.requirementId &&
        !checks.hard.some(item => item.requirementId === rule.requirementId),
    )
  )
    return false
  if (checks.hard.length) return checks.qualified
  return hasEffectiveCriteria === true && hasQualificationRules === false
}

function rankingGroups(requirements: Requirement[], tier: 'preferred' | 'tag') {
  const inputs = requirements.filter(
    item =>
      !item.required &&
      item.tier === tier &&
      item.useRank !== false &&
      item.use !== 'opportunity' &&
      item.use !== 'review',
  )
  const grouped = new Map<string, Requirement[]>()
  for (const [index, item] of inputs.entries()) {
    const key = item.experienceGroup
      ? 'group:' + item.experienceGroup
      : item.requirementId
        ? 'rule:' + item.requirementId
        : 'index:' + index
    const group = grouped.get(key) ?? []
    group.push(item)
    grouped.set(key, group)
  }
  return [...grouped]
}

// The matcher selects the first verified alternative for an ANY. Keep that
// alternative's label and quote together, without attributing the other options.
function rankingTerm(item: Requirement): Term {
  return item.operator === 'any' ? (item.terms?.find(verifiedCondition) ?? item) : item
}

export function verifiedRankingUnits(requirements: Requirement[], tier: 'preferred' | 'tag') {
  return rankingGroups(requirements, tier)
    .filter(([, group]) => group.every(verifiedCondition))
    .map(([key, group]) => ({
      key,
      label: [...new Set(group.map(item => rankingTerm(item).requirement))].join('、'),
      requirements: group,
      priority: Math.max(...group.map(item => item.priority ?? 2)),
    }))
    .sort((left, right) => right.priority - left.priority)
}

type Candidate = components['schemas']['RecommendationCandidate']

const semanticTypes = {
  position: '岗位与职能',
  industry: '行业',
  business: '业务',
  work: '工作经历',
  project: '项目经历',
  skill: '技能',
} as const

/** A retrieval receipt is separate from a qualification or a ranking reason. */
export function semanticSources(hits: Candidate['semanticHits']) {
  const pairs = new Map<string, number>()
  for (const hit of hits ?? []) {
    const label = semanticTypes[hit.scopeType ?? hit.vectorType]
    if (typeof label !== 'string' || !hit.jobSegmentId || !hit.talentSegmentId || !Number.isFinite(hit.score))
      continue
    pairs.set(label, Math.max(pairs.get(label) ?? -Infinity, hit.score))
  }
  if (!pairs.size) return
  return {
    labels: [...pairs.keys()].join('、'),
    detail:
      '各类经历的最高余弦相似度为' +
      [...pairs].map(([label, score]) => `${label} ${score.toFixed(3)}`).join('，') +
      '。资格核验以实际经历和条件证据为准。',
  }
}
type ReasonEntry = { target: string; matched?: string; evidence: Evidence; experienceLabel?: string | null }
type Reason = {
  key: string
  kind: OccupationalDimension | 'preferred' | 'bonus'
  caption: string
  label: string
  entries: ReasonEntry[]
}
const relationLabels = {
  same_position: '同岗经历',
  role_family: '相近岗位',
  industry: '同行业',
  related_industry: '相近行业',
  experience: '相似实践',
}

/** A capsule is backed by a candidate quote. A sourced JD alone cannot justify one. */
export function candidateReasons(
  candidate: Pick<Candidate, 'occupationalMatches'> & Partial<Pick<Candidate, 'requirements'>>,
): Reason[] {
  const reasons: Reason[] = []
  const covered = new Set<string>()
  function proofKey({ target, evidence }: ReasonEntry) {
    return JSON.stringify([
      target,
      evidence.resumeId,
      evidence.revision,
      evidence.sourceType,
      evidence.recordId,
      evidence.supplementId,
      evidence.snippet,
    ])
  }
  function add(reason: Reason) {
    const entries = reason.entries.filter(({ evidence }) => evidence.snippet?.trim())
    if (!entries.length) return
    const ranking = reason.kind === 'preferred' || reason.kind === 'bonus'
    if (ranking && entries.every(entry => covered.has(proofKey(entry)))) {
      const role = reasons.find(
        item =>
          item.kind === 'position' && item.entries.some(source => proofKey(source) === proofKey(entries[0])),
      )
      if (role && reason.kind === 'preferred' && !role.caption.includes('优先')) role.caption += ' · 优先'
      return
    }

    const existing = reasons.find(item => item.kind === reason.kind && item.label === reason.label)
    const destination = existing ?? { ...reason, entries: [] }
    const seen = new Set(destination.entries.map(proofKey))
    for (const entry of entries) {
      const key = proofKey(entry)
      if (seen.has(key)) continue
      destination.entries.push(entry)
      covered.add(key)
      seen.add(key)
    }
    if (!existing) reasons.push(destination)
  }
  for (const match of candidate.occupationalMatches ?? []) {
    const entries = [match, ...(match.additionalMatches ?? [])].filter(entry =>
      entry.evidence.snippet?.trim(),
    )
    if (!entries.length) continue
    const first = entries[0]
    const practice = match.workBasis === 'role_practice'
    const caption = match.semanticOrigin
      ? '同段职责相符'
      : practice
        ? '岗位实践'
        : match.workBasis === 'job_duty'
          ? '职责相符'
          : relationLabels[match.relation]
    const label =
      match.dimension === 'work_content' && !practice
        ? [...new Set(entries.map(entry => entry.target))].join('、')
        : first.matched
    add({ key: match.relation, kind: match.dimension, caption, label, entries })
  }
  for (const tier of ['preferred', 'tag'] as const) {
    for (const unit of verifiedRankingUnits(candidate.requirements ?? [], tier)) {
      if (!unit.requirements.every(item => item.evidence?.some(source => source.snippet?.trim()))) continue
      const entries = unit.requirements
        .map(rankingTerm)
        .flatMap(item => (item.evidence ?? []).map(evidence => ({ target: item.requirement, evidence })))
      add({
        key: tier + '/' + unit.key,
        kind: tier === 'tag' ? 'bonus' : 'preferred',
        caption: (tier === 'tag' ? '加分' : '优先') + (unit.requirements.length > 1 ? ' · 同段经历' : ''),
        label: unit.label,
        entries,
      })
    }
  }
  return reasons
}

const basicFields = new Set([
  'BASIC.AGE',
  'BASIC.GENDER',
  'BASIC.EDU_LEVEL',
  'BASIC.WORK_MONTHS',
  'BASIC.LOCATION',
])

/** A field can have several bounds. Count it once and require proof for every bound. */
function hardFieldCounts(hard: Requirement[]) {
  const fields = new Map<string | number, boolean>()
  hard.forEach((rule, index) => {
    const facet = rule.facetCode === 'INTENT.CITY' ? 'BASIC.LOCATION' : rule.facetCode
    const key = facet && basicFields.has(facet) ? facet : index
    fields.set(key, fields.get(key) !== false && verifiedCondition(rule))
  })
  return { count: [...fields.values()].filter(Boolean).length, total: fields.size }
}

/** Match the ranker's units. A shared experience group counts once, including a partial group in the denominator. */
export function conditionSummary(
  candidate: Pick<Candidate, 'requirements' | 'preferredHits' | 'tagHits'>,
  criteria?: components['schemas']['RecommendationCriteria'] | null,
) {
  const hard = hardChecks(candidate.requirements)
  const workReview = hard.allowedUnknown.find(item => item.facetCode === 'BASIC.WORK_MONTHS')
  const soft = (tier: 'preferred' | 'tag') => {
    const groups = rankingGroups(candidate.requirements, tier)
    const counts = tier === 'preferred' ? candidate.preferredHits : candidate.tagHits
    const count = matchedCount(counts) ?? groups.filter(([, group]) => group.every(verifiedCondition)).length
    const fallback = tier === 'preferred' ? criteria?.preferred : criteria?.bonus
    const groupedTogether = groups.reduce((sum, [, group]) => sum + group.length - 1, 0)
    const configured = (fallback?.length ?? 0) - groupedTogether
    return { count, total: Math.max(count, groups.length, configured) }
  }
  return {
    hard: {
      ...hardFieldCounts(hard.hard),
      ...(workReview && { workReview: workReview.observation || '后续工龄待核实' }),
      unknown: [
        ...new Set(
          hard.allowedUnknown
            .filter(item => item.facetCode !== 'BASIC.WORK_MONTHS')
            .map(item =>
              item.facetCode === 'BASIC.GENDER'
                ? '性别'
                : item.facetCode === 'BASIC.AGE'
                  ? '年龄'
                  : item.facetName || item.requirement,
            ),
        ),
      ],
    },
    preferred: soft('preferred'),
    bonus: soft('tag'),
  }
}

/** Keep each excerpt with the role it came from. The most recent employer may be unrelated. */
export function reasonExcerpts(reasons: Reason[]) {
  const bySource = new Map<string, { experience: string; lines: string[]; evidence: Evidence }>()
  const labelsBySource = new Map<string, string>()
  for (const reason of reasons) {
    if (reason.kind !== 'position') continue
    for (const entry of reason.entries) {
      labelsBySource.set(evidenceRecordKey(entry.evidence), entry.experienceLabel || entry.matched || '')
    }
  }
  for (const reason of reasons) {
    for (const entry of reason.entries) {
      const { evidence } = entry
      const key = evidenceRecordKey(evidence)
      const role = entry.experienceLabel || labelsBySource.get(key) || ''
      const snippet = evidence.snippet.trim().replace(/^\d{1,2}[.、．)）]\s*(?=[\u3400-\u9fff])/u, '')
      if (!snippet || snippet === reason.label || (reason.kind === 'position' && snippet === role)) continue
      const record = bySource.get(key) ?? { experience: role, lines: [], evidence }
      if (!record.lines.includes(snippet)) record.lines.push(snippet)
      bySource.set(key, record)
    }
  }
  return [...bySource.values()]
}
