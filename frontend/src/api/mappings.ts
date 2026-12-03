import type { components, operations } from './schema'
import { request, withQuery, type Page } from './resumes'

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
  ethnicity: '民族', school: '院校', major: '专业', company: '企业', position: '职位', industry: '行业',
  function: '职能', skill: '技能与工具', language: '语言', certificate: '证书资质',
}
export const mappingStatuses = { pending: '待审核', deferred: '暂缓', ignored: '已忽略', mapped: '人工已绑定' } as const

const base = '/v1/knowledge/mappings'
export const mappingApi = {
  groups: (query: MappingQuery, signal?: AbortSignal) =>
    request<MappingGroups>(withQuery('/groups', query), { signal }, base),
  occurrences: (query: MappingQuery, signal?: AbortSignal) =>
    request<Page<MappingOccurrence>>(withQuery('/occurrences', query), { signal }, base),
  terms: (query: TermQuery, signal?: AbortSignal) =>
    request<Page<StandardTerm>>(withQuery('/terms', query), { signal }, base),
  decide: (body: MappingDecision) =>
    request<MappingReceipt>('/decisions', { method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify(body) }, base),
}
