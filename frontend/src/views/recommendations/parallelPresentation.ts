import type { components } from '../../api/schema'
type S = components['schemas']
export type Funnel = S['RecommendationFunnel']
export type Slice = S['FunnelSlice']
export const outcomes = { completed: '完成', skipped: '未执行', failed: '失败', partial: '部分完成' }
export const routeMethods: Record<string, string> = {
  A1: 'ES · 同一任职内匹配行业和相同岗位名。明确行业优先于公司名称线索',
  A2: 'ES · 同一任职内匹配行业和近似岗位，排除同名岗位。检索线索不参与评分',
  B2: 'ES · 任职与项目原文 BM25，动作对象短语优先，场景只加一次',
  C2: 'ES · 标准技能编码精确匹配，实际使用的技能组优先',
  D1: 'ES · 逐项检索已核实属性、区间或指定章节的关键词和短语，按条件轮流取人',
  D2: 'Milvus · 岗位或附加经历向量与任职及项目按余弦相似度排序，按人取最高分',
}
export const sections: Record<string, string> = {
  work: '任职经历',
  project: '项目经历',
  education: '教育经历',
  skill: '技能与语言',
  intent: '求职意向',
  summary: '自我评价',
  credential: '证书与荣誉',
}
export const usable = (row: Slice) => row.status === 'completed' || row.status === 'partial'
export const count = (value?: number | null) => (value == null ? '—' : value.toLocaleString('zh-CN'))
export function grouped(stats: Funnel) {
  return (stats.groups ?? []).map(group => ({
    group,
    routes: (stats.routes ?? []).filter(item => (item.id === 'C2' ? 'B' : item.id[0]) === group.id),
  }))
}

export function funnelNotices(stats: Funnel) {
  const notices = new Set(stats.partialReasons ?? [])
  for (const route of stats.routes ?? []) {
    if (route.status !== 'partial' || !route.reason) continue
    // A route summary may combine more than one failed subquery.
    if (
      route.reason.split('、').every(reason => notices.has(reason) || notices.has(route.id + ' · ' + reason))
    )
      continue
    notices.add(route.id + ' · ' + route.reason)
  }
  return [...notices]
}
export function localTime(value?: string | null) {
  return value && new Date(value).toLocaleString('zh-CN', { hour12: false })
}

const notes = (items: [string, number][], fallback: string) =>
  items
    .filter(([, value]) => value > 0)
    .map(([label, value]) => label + ' ' + count(value) + ' 人')
    .join(' · ') || fallback

/** All bar lengths share the same denominator. A recall hit is not a person. */
export function funnelStages(row: Slice) {
  const scored = row.verified ?? row.recommended + (row.reserve ?? 0)
  return [
    {
      label: '召回去重',
      value: row.distinct,
      note: '各路命中 ' + count(row.hits) + ' 次 · 去除重复 ' + count(row.hits - row.distinct) + ' 次',
    },
    {
      label: '资格通过',
      value: row.qualified,
      note: notes(
        [
          ['条件冲突', row.conflict],
          ['资料不足', row.insufficient],
          ['已失效', row.invalid],
          ['待核放行', row.allowedUnknown],
        ],
        row.distinct ? '全部通过资格复核' : '没有可复核的人才',
      ),
    },
    {
      label: '完成计分',
      value: scored,
      note: notes(
        [
          ['职责有据', row.supportedCore ?? 0],
          ['职责未得分', row.unprovenCore ?? 0],
          ['核实失败', row.failed],
          ['未完成', row.unfinished],
        ],
        row.qualified ? '按已核实的项目计分' : '没有通过资格复核的人才',
      ),
    },
    {
      label: '正式推荐',
      value: row.recommended,
      note: row.reserve
        ? '另有 ' + count(row.reserve) + ' 人候补，按得分依次补位'
        : row.recommended
          ? '按综合得分排序，最多展示 200 人'
          : '本次无人入选',
    },
  ]
}
