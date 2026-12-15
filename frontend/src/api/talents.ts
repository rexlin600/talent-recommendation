import type { components, operations } from './schema'
import { request, ApiError, withQuery } from './client'
import { statusTone } from '../domain/recruitment'

export type TalentSummary = components['schemas']['TalentSummary']
export type TalentDetail = components['schemas']['TalentDetail']
export type TalentSource = components['schemas']['TalentSource']
export type TalentEvidenceView = components['schemas']['TalentEvidenceView']
export type UpdateTalentDirectory = components['schemas']['UpdateTalentDirectory']
type UpdateTalentPrimaryResume = components['schemas']['UpdateTalentPrimaryResume']
export type TalentList = components['schemas']['TalentList']
export type TalentPortrait = components['schemas']['TalentPortrait']
export type ProfileDimension = components['schemas']['ProfileDimension']
export type ProfileItem = components['schemas']['ProfileItem']
export type ProfileFinding = components['schemas']['ProfileFinding']
export type ProfileEvidence = components['schemas']['ProfileEvidence']
export type SupplementCandidate = components['schemas']['SupplementCandidate']
export type TalentSearch = NonNullable<operations['listTalents']['parameters']['query']>

const base = '/v1/talents'

export const talentApi = {
  search: (params: TalentSearch, signal?: AbortSignal) =>
    request<TalentList>(withQuery('', params), { signal }, base),
  detail: (id: string, signal?: AbortSignal) =>
    request<TalentDetail>('/' + encodeURIComponent(id), { signal }, base),
  linkedResumes: (id: string, signal?: AbortSignal) =>
    request<TalentSource[]>('/' + encodeURIComponent(id) + '/resumes', { signal }, base),
  evidence: (id: string, signal?: AbortSignal) =>
    request<TalentEvidenceView>('/' + encodeURIComponent(id) + '/evidence', { signal }, base),
  save: (id: string, body: UpdateTalentDirectory | UpdateTalentPrimaryResume, signal?: AbortSignal) =>
    request<TalentDetail>(
      '/' + encodeURIComponent(id),
      {
        method: 'PATCH',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify(body),
        signal,
      },
      base,
    ),

}

export const talentStateLabels = { 1: '正常', 2: '停用', 3: '已归档', 4: '已合并' } as const satisfies Record<
  TalentSummary['state'],
  string
>
export const talentJobSearchLabels = ['未知', '求职中', '在看机会', '暂不考虑'] as const

export const talentStateLabel = (state: TalentSummary['state']) => talentStateLabels[state] ?? '未知'
export const talentJobSearchLabel = (status: TalentSummary['jobSearchStatus']) =>
  talentJobSearchLabels[status ?? 0] ?? '未知'

const profileStateLabels = {
  1: '待生成',
  2: '可用',
  3: '已撤下',
  4: '生成失败',
  5: '生成中',
  6: '待更新',
} satisfies Record<components['schemas']['ProfileState'], string>

export function talentProfileStatus(state: TalentSummary['profileState']) {
  const status = state == null ? '未登记' : (profileStateLabels[state] ?? '未知')
  return { status, 'data-tone': state === 2 ? 'positive' : statusTone(status) }
}

export function talentErrorMessage(error: unknown, fallback: string) {
  return error instanceof ApiError && error.status > 0 && error.status < 500 ? error.message : fallback
}
