import type { components } from '../../api/schema'
type S = components['schemas']
export type Funnel = S['RecommendationFunnel']
export type Slice = S['FunnelSlice']
export const steps = [
  ['hits', '分路命中', '次'],
  ['distinct', '合并去重', '人'],
  ['qualified', '硬条件通过', '人'],
  ['decisionPass', '模型通过', '人'],
  ['recommended', '最终推荐', '人'],
] as const
export const outcomes = { completed: '完成', skipped: '未执行', failed: '失败', partial: '部分完成' }
export const routeMethods: Record<string, string> = {
  A1: 'ES · 同一任职内，雇主行业码与岗位名称精确匹配',
  A2: 'ES · 同行业，近似岗位码或别名精确匹配，排除本段同名岗位',
  B1: 'ES · 岗位名、别名、岗位码或职能精确匹配，补充查询可组合已核实属性',
  B2: 'ES · 工作内容关键词与短语按 BM25 排序，补充属性使用精确或区间匹配',
  C1: 'ES · 同段业务场景及参与依据，精确匹配与 BM25',
  C2: 'ES · 标准技能、实践技能编码精确匹配',
  D1: 'ES · 已采纳原文短语和关键词匹配，BM25 排序',
  D2: 'Milvus · 整岗或临时语义向量与人才经历按余弦相似度检索',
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
    routes: (stats.routes ?? []).filter(item => item.id.startsWith(group.id)),
  }))
}
export function localTime(value?: string | null) {
  return value && new Date(value).toLocaleString('zh-CN', { hour12: false })
}
