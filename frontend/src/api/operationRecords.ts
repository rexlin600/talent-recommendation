import { createApi } from './client'
import type { components } from './schema'

type Purpose = 'resume' | 'job'
export type OperationRecord = components['schemas']['OperationRecord']
const { get } = createApi('/v1/operation-records')

export const operationRecordsApi = {
  list: (purpose: Purpose, id: string, signal?: AbortSignal) =>
    get<OperationRecord[]>('/' + purpose + '/' + encodeURIComponent(id), signal),
}
