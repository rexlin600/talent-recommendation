import type { components, operations } from './schema'
import { request, ResumeApiError, withQuery, type ResumeDetail } from './resumes'
import { statusTone } from '../domain/recruitment'

export type TalentSummary = components['schemas']['TalentSummary']
export type TalentDetail = components['schemas']['TalentDetail']
export type UpdateTalentDirectory = components['schemas']['UpdateTalentDirectory']
export type UpdateTalentPrimaryResume = components['schemas']['UpdateTalentPrimaryResume']
export type TalentList = components['schemas']['TalentList']
export type TalentPortrait = components['schemas']['TalentPortrait']
export type ProfileDimension = components['schemas']['ProfileDimension']
export type ProfileItem = components['schemas']['ProfileItem']
export type ProfileFacet = components['schemas']['ProfileFacet']
export type ProfileRiskSummary = components['schemas']['ProfileRiskSummary']
export type ProfileRiskCheck = components['schemas']['ProfileRiskCheck']
export type ProfileFinding = components['schemas']['ProfileFinding']
export type ProfileEvidence = components['schemas']['ProfileEvidence']
export type ProfileFeature = components['schemas']['ProfileFeature']
export type ProfileFeatureGroup = components['schemas']['ProfileFeatureGroup']
export type JobOption = components['schemas']['JobOption']
export type JobComparison = components['schemas']['JobComparison']
export type FitTarget = components['schemas']['CatalogTarget'] | components['schemas']['ManualTarget']
export type SupplementCandidate = components['schemas']['SupplementCandidate']
export type SupplementDecision = components['schemas']['SupplementDecision']
export type RebuildPortrait = components['schemas']['RebuildPortrait']
export type TalentSearch = NonNullable<operations['listTalents']['parameters']['query']>

const base = '/v1/talents'

export const talentApi = {
  search: (params: TalentSearch, signal?: AbortSignal) =>
    request<TalentList>(withQuery('', params), { signal }, base),
  detail: (id: string, signal?: AbortSignal) =>
    request<TalentDetail>('/' + encodeURIComponent(id), { signal }, base),
  updateDirectory: (id: string, body: UpdateTalentDirectory, signal?: AbortSignal) =>
    request<TalentDetail>('/' + encodeURIComponent(id), {
      method: 'PATCH', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify(body), signal,
    }, base),
  updatePrimaryResume: (id: string, resumeId: string, body: UpdateTalentPrimaryResume, signal?: AbortSignal) =>
    request<ResumeDetail>('/' + encodeURIComponent(id) + '/primary-resume/' + encodeURIComponent(resumeId) + '/profile', {
      method: 'PUT', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify(body), signal,
    }, base),
  profile: (id: string, signal?: AbortSignal) =>
    request<TalentPortrait>('/' + encodeURIComponent(id) + '/profile', { signal }, base),
  supplements: (id: string, signal?: AbortSignal) =>
    request<SupplementCandidate[]>('/' + encodeURIComponent(id) + '/profile/supplements', { signal }, base),
  decideSupplement: (id: string, body: SupplementDecision, signal?: AbortSignal) =>
    request<SupplementCandidate>('/' + encodeURIComponent(id) + '/profile/supplements', {
      method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify(body), signal,
    }, base),
  jobOptions: (id: string, search: string, signal?: AbortSignal) =>
    request<JobOption[]>(withQuery('/' + encodeURIComponent(id) + '/profile/job-options', { search }), { signal }, base),
  compareJob: (id: string, target: FitTarget, signal?: AbortSignal) =>
    request<JobComparison>('/' + encodeURIComponent(id) + '/profile/job-comparison', {
      method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify(target), signal,
    }, base),
  rebuild: (id: string, body: RebuildPortrait, signal?: AbortSignal) =>
    request<TalentPortrait>('/' + encodeURIComponent(id) + '/profile/rebuild', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify(body),
      signal,
    }, base),
}

export const talentStateLabels = { 1: '正常', 2: '停用', 3: '已归档', 4: '已合并' } as const satisfies Record<TalentSummary['state'], string>
export const talentJobSearchLabels = ['未知', '求职中', '在看机会', '暂不考虑'] as const

export const talentStateLabel = (state: TalentSummary['state']) => talentStateLabels[state] ?? '未知'
export const talentJobSearchLabel = (status: TalentSummary['jobSearchStatus']) => talentJobSearchLabels[status ?? 0] ?? '未知'

const profileStateLabels = {
  1: '待生成',
  2: '可用',
  3: '已撤下',
  4: '生成失败',
  5: '生成中',
  6: '待更新',
} satisfies Record<components['schemas']['ProfileState'], string>

export function talentProfileStatus(state: TalentSummary['profileState']) {
  const status = state == null ? '未登记' : profileStateLabels[state] ?? '未知'
  return { status, 'data-tone': state === 2 ? 'positive' : statusTone(status) }
}

export function talentErrorMessage(error: unknown, fallback: string) {
  return error instanceof ResumeApiError && error.status > 0 && error.status < 500 ? error.message : fallback
}
