import { createApi, withQuery } from './client'
import type { components } from './schema'
import { mappingSubjectLabels } from './mappings'

export type GovernanceOverview = components['schemas']['GovernanceOverview']
export type Source = components['schemas']['DirectorySource'] & { sourceVersion?: string | null }
export type Sources = Omit<components['schemas']['DirectorySources'], 'list'> & { list: Source[] }
export type PairAction = components['schemas']['ResolvePair']
export type Pair = components['schemas']['PendingPair']
export type Pairs = components['schemas']['PendingPairs']

export const operationsBase = '/v1/knowledge/operations'
const { get, send } = createApi(operationsBase)
type Params = Record<string, string | number | undefined>

export const queryGovernanceOverview = (signal: AbortSignal) => get<GovernanceOverview>('/overview', signal)

export const querySources = (params: Params, signal: AbortSignal) =>
  get<Sources>(withQuery('/sources', params), signal)
export const queryPairs = (params: Params, signal: AbortSignal) =>
  get<Pairs>(withQuery('/pairs', params), signal)
export const decidePair = (data: PairAction) =>
  send<components['schemas']['PairReceipt']>('/pairs', 'POST', data)

export function sourceDisplayName(source: Pick<Source, 'owner' | 'subjectType'>) {
  return source.owner?.trim() || '未命名' + mappingSubjectLabels[source.subjectType]
}

export function summarizeSourceKinds(source: Source) {
  const kinds = { resume: '简历', job: '岗位', talent: '人才画像' } as const
  return Object.entries(source.sourceCounts ?? {})
    .map(([kind, count]) => kinds[kind as keyof typeof kinds] + ' ' + count + ' 处')
    .join('、')
}
