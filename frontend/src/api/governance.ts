import { request } from './client'
import type { components } from './schema'

export type Overview = components['schemas']['GovernanceOverview']

export const overview = (signal: AbortSignal) =>
  request<Overview>('/overview', { signal }, '/v1/knowledge/governance')
