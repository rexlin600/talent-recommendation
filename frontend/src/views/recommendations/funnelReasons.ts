import type { MatchWindow } from './useRecommendationDesk'

type Stats = NonNullable<MatchWindow['funnel']>
type Item = { label: string; people: number }
type Breakdown = {
  grouped: Item[]
  note: string
  individual?: Item[]
  individualNote?: string
}

const experience = { position: '岗位', industry: '行业', work_content: '工作内容' }
const channels: Record<string, string> = {
  ...experience,
  industry: '行业与业务',
  lexical: '关键词',
  skill: '标准技能',
  vector: '语义',
}

// The keys describe which search-index token fields are populated. Display in the order
// 岗位、行业、工作内容, starting with the group missing all three.
const missedOrder = [
  'none',
  'work_content',
  'industry',
  'position',
  'industry+work_content',
  'position+work_content',
  'position+industry',
  'position+industry+work_content',
]
const sourceOrder = [
  'position',
  'industry',
  'work_content',
  'position+industry',
  'position+work_content',
  'industry+work_content',
  'position+industry+work_content',
  'lexical',
  'skill',
  'vector',
  'lexical+skill',
  'lexical+vector',
  'skill+vector',
  'lexical+skill+vector',
  'fallback',
]

// Map insertion order depends on which result or search shard arrived first.
export function orderedCounts(counts: Record<string, number> | undefined, order: string[]) {
  const rank = (key: string) => {
    const index = order.indexOf(key)
    return index === -1 ? order.length : index
  }
  return Object.entries(counts ?? {})
    .filter(([, n]) => n > 0)
    .sort(([a], [b]) => rank(a) - rank(b) || a.localeCompare(b, 'zh-CN'))
}

const hardDetails: Record<string, string> = {
  city_both_mismatch: '所在地和期望城市均不符',
  city_location_unknown: '所在地未知，期望城市不符',
  city_intent_unknown: '所在地不符，期望城市未知',
  city_both_unknown: '所在地和期望城市均未知',
  mismatch: '明确不符',
  unverified: '证据不足',
}

export function failedRequirements(stats: Stats, order: string[]) {
  return orderedCounts(stats.hardReasons, order).map(([requirement, people]) => {
    const counts = stats.hardReasonDetails?.[requirement]
    const groups = orderedCounts(counts, Object.keys(hardDetails))
    const city = groups.some(([key]) => key.startsWith('city_'))
    // The map key is the job's target, never a value observed on the candidate.
    const mismatches = (counts?.mismatch ?? 0) + (counts?.city_both_mismatch ?? 0)
    const complete = groups.reduce((sum, [, n]) => sum + n, 0) === people
    const state = !complete
      ? '未通过'
      : mismatches === people
        ? '不符合'
        : mismatches === 0
          ? '无法确认符合'
          : '未通过'
    const label = state + (city ? '城市要求' : '条件') + '「' + requirement + '」'
    const details =
      complete && (city || groups.length > 1)
        ? groups.map(([key, n]) => ({ label: hardDetails[key] ?? '其他原因', people: n }))
        : []
    return { label, people, city, details }
  })
}

export function prefilterReasons(stats: Stats): Breakdown {
  // The API's ordered array also defines the attribution of firstCount.
  const reasons = stats.prefilterReasons ?? []
  if (!reasons.length) return { grouped: [], note: '本次未记录各项预筛人数' }
  return {
    grouped: reasons.map(r => ({ label: r.label, people: r.firstCount })),
    individual: reasons.length > 1 ? reasons.map(r => ({ label: r.label, people: r.count })) : undefined,
    note: reasons.length > 1 ? '按上方顺序，每人只计首个未通过项' : '',
    individualNote: '同一人可计入多项，人数不能相加',
  }
}

function missingLabel(absent: string[]) {
  if (!absent.length) return '三类索引线索均有'
  if (absent.length === 3) return '三类索引线索均无'
  if (absent.length === 1) return '仅' + absent[0] + '无索引线索'
  return absent.join('、') + '均无索引线索'
}

const recallScope =
  '只统计通过硬条件预筛、但未被任何通道召回的人，尚未进入资格核验。'
const recallMeaning =
  '有无指搜索索引里是否有可检索线索，不代表简历没写，也不代表是否符合本岗。三类都有也可能未召回。'

export function recallReasons(stats: Stats): Breakdown {
  if (stats.vectorStatus === 'skipped') {
    return { grouped: [], note: '本次已跳过召回，不统计索引线索。' }
  }
  const groups = orderedCounts(stats.missedSignals, missedOrder)
  if (!groups.length) return { grouped: [], note: recallScope + '本次没有按索引线索分组的数据。' }

  // No lane picked any of these people. Missing postings describe coverage,
  // not a sequence of mandatory gates or proof of missing work experience.
  const fields = Object.entries(experience)
  const grouped = groups.map(([key, people]) => {
    const present = key.split('+')
    const absent = fields.filter(([field]) => !present.includes(field)).map(([, label]) => label)
    return { label: missingLabel(absent), people, absent }
  })
  const individual = fields.map(([, label]) => ({
    label: label + '无索引线索',
    people: grouped.reduce((n, row) => n + (row.absent.includes(label) ? row.people : 0), 0),
  }))
  const complete = grouped.find(row => !row.absent.length)
  if (complete) individual.push(complete)
  return {
    grouped,
    individual,
    note: recallScope + recallMeaning,
    individualNote: recallScope + recallMeaning + '同一人可计入多类，人数不能相加。',
  }
}

export function qualificationReasons(stats: Stats): Breakdown {
  if (!stats.occupationRejected) return { grouped: [], note: '' }
  const groups = orderedCounts(stats.occupationSources, sourceOrder)
  if (!groups.length) return { grouped: [], note: '未找到能证明岗位、行业或工作内容相关的经历。' }
  const grouped = groups.map(([key, people]) => {
    if (key === 'fallback') return { label: '兜底核验', people }
    const sources = key.split('+')
    const only = sources.length === 1 && !(key in experience)
    return { label: (only ? '仅' : '') + sources.map(k => channels[k]).join('和'), people }
  })
  const individual = Object.entries(channels).flatMap(([key, label]) => {
    const people = stats.occupationChannels?.[key]
    return people ? [{ label, people }] : []
  })
  const fallback = stats.occupationSources?.fallback
  if (fallback) individual.push({ label: '兜底核验', people: fallback })
  const primary = groups.some(([key]) => key.split('+').some(k => k in experience))
  return {
    grouped,
    individual: individual.length > 1 ? individual : undefined,
    note: primary
      ? '按召回来源分组，优先列出岗位、行业与工作内容。线索未能证实相关经历。'
      : '按召回来源分组。仅凭这些线索，无法证实做过相关工作。',
    individualNote: '同一人可能命中多条通道。命中的线索未能证实相关经历。',
  }
}
