import type { components } from '../../api/schema'

type Requirement = components['schemas']['RequirementResult']

export function reviewShortfall(item: Requirement) {
  return item.required && (item.state === 'unknown' || item.state === 'partial')
}

export function questionFor(item: Requirement) {
  return item.reviewQuestion || `请核实「${item.requirement}」并补充对应的经历或证明。`
}

/** Priority counts are calculated by the matcher, including same-experience deduplication. */
export function matchedCount(buckets?: number[] | null) {
  if (!buckets?.length) return null
  return buckets.reduce((sum, number) => sum + number, 0)
}

/** Unknown legacy configuration is not evidence that a project has no gates. */
export function recommendationListMode(archived: boolean, hasEffectiveCriteria?: boolean | null, hasQualificationRules?: boolean | null) {
  if (archived) return 'historical'
  if (hasEffectiveCriteria === false) return 'browse'
  if (hasQualificationRules === false) return 'rank-only'
  return 'recommendation'
}

type RankSignals = Pick<components['schemas']['RecommendationCandidate'], 'preferredHits' | 'tagHits' | 'intentStatus'>

/** Use the first differing server ranking dimension, never hard gates or ID, to explain relative order. */
export function rankingAdvantage(current: RankSignals, nextRow?: RankSignals) {
  if (!nextRow) return null
  const preferred = current.preferredHits
  const nextPreferred = nextRow.preferredHits
  const bonus = current.tagHits
  const nextBonus = nextRow.tagHits
  if (preferred?.length !== 3 || nextPreferred?.length !== 3 || bonus?.length !== 3 || nextBonus?.length !== 3) return null
  const delta = (matchedCount(preferred) ?? 0) - (matchedCount(nextPreferred) ?? 0)
  if (delta) return delta > 0 ? { tier: 'preferred', priority: null, text: `多命中 ${delta} 项优先条件` } as const : null
  const priorities = ['高优先级', '常规级', '补充级']
  for (const [tier, label, a, b] of [
    ['preferred', '优先条件', preferred, nextPreferred],
    ['tag', '加分项', bonus, nextBonus],
  ] as const) {
    const index = a.findIndex((count, i) => count !== b[i])
    if (index === -1) continue
    const difference = a[index] - b[index]
    return difference > 0 ? { tier, priority: 3 - index, text: `多命中 ${difference} 项${priorities[index]}${label}` } : null
  }
  const currentIntent = current.intentStatus ?? 'unknown'
  const nextIntent = nextRow.intentStatus ?? 'unknown'
  if (currentIntent === 'aligned' && nextIntent !== 'aligned')
    return { tier: 'intent', text: '已核实求职意向相符' } as const
  if (currentIntent === 'unknown' && nextIntent === 'different')
    return { tier: 'intent', text: '下一位已核实存在意向差异；本位意向待核实' } as const
  return null
}

export const verifiedCondition = (item: Requirement) => item.state === 'supported' && Boolean(item.evidence?.length)

export type OccupationalCondition = 'industry' | 'role'

const occupationalPrefixes = { industry: ['INDUSTRY.'], role: ['ROLE.'] } as const
const inOccupation = (facet: string | null | undefined, kind: OccupationalCondition) =>
  occupationalPrefixes[kind].some(prefix => facet?.startsWith(prefix))

export function hasOccupationalCondition(requirements: Requirement[], kind: OccupationalCondition, verified = false) {
  return requirements.some(item => {
    if (!(item.required || item.tier === 'preferred' && item.useRank !== false)
      || item.use === 'opportunity' || item.use === 'review' && !item.required) return false
    if (verified && !verifiedCondition(item)) return false
    if (item.terms?.length) {
      return item.terms.some(term => inOccupation(term.facetCode, kind)
        && (!verified || term.state === 'supported' && Boolean(term.evidence?.length)))
    }
    return inOccupation(item.facetCode, kind)
  })
}

export function hardChecks(requirements: Requirement[]) {
  const hard = requirements.filter(item => item.required)
  const passed = hard.filter(verifiedCondition)
  return { hard, passed, qualified: hard.length > 0 && passed.length === hard.length }
}

export function verifiedRankingUnits(requirements: Requirement[], tier: 'preferred' | 'tag') {
  const inputs = requirements.filter(item =>
    !item.required && item.tier === tier && item.useRank !== false && item.use !== 'opportunity' && item.use !== 'review')
  const grouped = new Map<string, Requirement[]>()
  for (const [index, item] of inputs.entries()) {
    const key = item.experienceGroup ? 'group:' + item.experienceGroup : item.requirementId ? 'rule:' + item.requirementId : 'index:' + index
    const group = grouped.get(key) ?? []
    group.push(item)
    grouped.set(key, group)
  }
  return [...grouped].filter(([, group]) => group.every(verifiedCondition)).map(([key, group]) => ({
    key,
    label: group.map(item => item.requirement).join(' + ') + (group.length > 1 ? '（同段经历，计 1 项）' : ''),
    priority: Math.max(...group.map(item => item.priority ?? 2)),
  })).sort((left, right) => right.priority - left.priority)
}
