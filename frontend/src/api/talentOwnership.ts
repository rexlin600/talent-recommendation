import { createApi, withQuery, type Page } from './client'
import type { components } from './schema'

type Schema = components['schemas']
export type TalentOption = Schema['TalentOption']
export type MatchCandidate = Schema['MatchCandidate']
type ResumeDetail = Schema['ResumeDetail']
const { send } = createApi('/v1/talents/resume-ownership')
const { get } = createApi('/v1/talents')
const resumePath = (id: string) => '/' + encodeURIComponent(id)

export const talentOwnershipApi = {
  options: (q: string, pageNo: number, signal?: AbortSignal) =>
    get<Page<TalentOption>>(
      withQuery('', { view: 'simple', linkableOnly: true, q, pageNo, pageSize: 10 }),
      signal,
    ),
  link: (id: string, body: Schema['LinkTalent'] | Schema['CreateLinkedTalent']) =>
    send<ResumeDetail>(resumePath(id) + '/link', 'PUT', body),
  recheck: (id: string, body: Schema['ResumeAction']) =>
    send<ResumeDetail>(resumePath(id) + '/recheck', 'POST', body),
}
