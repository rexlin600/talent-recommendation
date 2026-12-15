import type { components, operations } from './schema'
import { request, withQuery, type Page } from './client'

type Schema = components['schemas']
export type MappingGroup = Schema['MappingGroup']
export type MappingGroups = Schema['MappingGroups']
export type MappingOccurrence = Schema['MappingOccurrence']
export type MappingDecision = Schema['MappingDecision']
export type MappingReceipt = Schema['MappingReceipt']
export type NewTerm = Schema['NewTerm']
export type StandardTerm = Schema['StandardTerm']
export type CatalogName = MappingOccurrence['catalog']
export type MappingQuery = NonNullable<operations['mappingGroups']['parameters']['query']>
type TermQuery = NonNullable<operations['mappingTerms']['parameters']['query']>

export const catalogLabels: Record<CatalogName, string> = {
  school: '院校词库',
  major: '专业词库',
  company: '企业词库',
  position: '岗位词库',
  industry: '行业词库',
  function: '职能词库',
  skill: '技能与工具词库',
  language: '语言词库',
  certificate: '证书资质词库',
  region: '地区词库',
}
export const mappingStatuses = {
  pending: '待归一',
  manual: '待人工审核',
  deferred: '暂缓',
  ignored: '忽略',
  mapped: '已映射',
} as const satisfies Record<MappingOccurrence['status'], string>
export const mappingActionLabels = {
  bind: '绑定已有词条',
  create: '新增并绑定',
  ignore: '忽略',
  defer: '暂缓',
} as const satisfies Record<MappingDecision['action'], string>
export const mappingSubjectLabels = { resume: '简历', talent: '人才画像', job: '岗位' } as const

const base = '/v1/knowledge/operations/mappings'
export const mappingApi = {
  groups: (query: MappingQuery, signal?: AbortSignal) =>
    request<MappingGroups>(withQuery('/groups', query), { signal }, base),
  occurrences: (query: MappingQuery, signal?: AbortSignal) =>
    request<Page<MappingOccurrence>>(withQuery('/occurrences', query), { signal }, base),
  terms: (query: TermQuery, signal?: AbortSignal) =>
    request<Page<StandardTerm>>(withQuery('/terms', query), { signal }, '/v1/knowledge/management'),
  decide: (body: MappingDecision) =>
    request<MappingReceipt>(
      '/decisions',
      { method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify(body) },
      base,
    ),
}
