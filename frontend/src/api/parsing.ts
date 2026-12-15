import { createApi, withQuery } from './client'
import type { components } from './schema'
import type { Page } from './client'

type S = components['schemas']
type Purpose = 'resume' | 'job'
type BatchRow = { resume: S['BatchSummary']; job: S['JobBatchSummary'] }
type BatchDetail = { resume: S['BatchDetail']; job: S['JobBatch'] }
type ParseHistory = { resume: S['ParseAttempt']; job: S['JobSource'] }
type ParseRetryResult = { resume: S['ResumeDetail']; job: S['JobRetry'] }
type ParseRetryRequest = { resume: S['RetryResumeRequest']; job: S['RetryJobRequest'] }
const { get, send } = createApi('/v1/parsing')
const segment = encodeURIComponent
const resumePath = (id: string) => '/resumes/' + segment(id)

export const parsingApi = {
  batches: <P extends Purpose>(purpose: P, pageNo = 1, pageSize = 10, signal?: AbortSignal) =>
    get<Page<BatchRow[P]>>(withQuery('/batches/' + purpose, { pageNo, pageSize }), signal),
  batch: <P extends Purpose>(purpose: P, id: string, signal?: AbortSignal) =>
    get<BatchDetail[P]>('/batches/' + purpose + '/' + segment(id), signal),
  history: <P extends Purpose>(purpose: P, id: string, signal?: AbortSignal) =>
    get<ParseHistory[P][]>('/records/' + purpose + '/' + segment(id) + '/history', signal),
  retry: <P extends Purpose>(id: string, body: ParseRetryRequest[P]) =>
    send<ParseRetryResult[P]>('/records/' + segment(id) + '/retry', 'POST', body),
  evidence: (id: string, taskId: string, signal?: AbortSignal) =>
    get<S['ParseEvidence']>(resumePath(id) + '/parse-tasks/' + segment(taskId) + '/evidence', signal),
  source: (id: string, taskId: string, signal?: AbortSignal, maskContacts = false) =>
    get<S['ParseSource']>(
      withQuery(resumePath(id) + '/parse-tasks/' + segment(taskId) + '/source', {
        maskContacts: maskContacts ? 'true' : undefined,
      }),
      signal,
    ),
  reparseReview: (id: string, signal?: AbortSignal, maskContacts = true) =>
    get<S['ReparseReview']>(
      withQuery(resumePath(id) + '/reparse-review', { maskContacts: String(maskContacts) }),
      signal,
    ),
  resolveReparseReview: (id: string, body: S['ResolveReparseReview']) =>
    send<S['ResumeDetail']>(resumePath(id) + '/reparse-review', 'POST', body),
  cancelParse: (id: string, body: S['ResumeAction']) =>
    send<S['ResumeDetail']>(resumePath(id) + '/cancel-parse', 'POST', body),
}
