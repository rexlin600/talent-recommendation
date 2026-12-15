import { request } from './client'
import type { components } from './schema'

export type RegionOption = components['schemas']['RegionOption']

export const fetchRegions = () => request<RegionOption[]>('/regions', undefined, '/v1/knowledge/management')
