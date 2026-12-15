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
type Review = { resume: S['ReparseReview']; job: S['JobParseReview'] }
type ReviewRequest = { resume: S['ResolveReparseReview']; job: S['ResolveJobParseReview'] }
type ReviewResult = { resume: S['ResumeDetail']; job: S['JobParseReviewResult'] }
type CancelRequest = { resume: S['ResumeAction']; job: S['CancelJobParse'] }
type CancelResult = { resume: S['ResumeDetail']; job: S['JobParseCancelled'] }
const { get, send } = createApi('/v1/parsing')
const segment = encodeURIComponent
const recordPath = (purpose: Purpose, id: string) => '/records/' + purpose + '/' + segment(id)
const attemptPath = (purpose: Purpose, id: string, taskId: string) =>
  recordPath(purpose, id) + '/attempts/' + segment(taskId)

export const parsingApi = {
  batches: <P extends Purpose>(purpose: P, pageNo = 1, pageSize = 10, signal?: AbortSignal) =>
    get<Page<BatchRow[P]>>(withQuery('/batches/' + purpose, { pageNo, pageSize }), signal),
  batch: <P extends Purpose>(purpose: P, id: string, signal?: AbortSignal) =>
    get<BatchDetail[P]>('/batches/' + purpose + '/' + segment(id), signal),
  history: <P extends Purpose>(purpose: P, id: string, signal?: AbortSignal) =>
    get<ParseHistory[P][]>(recordPath(purpose, id) + '/history', signal),
  jobSources: (id: string, signal?: AbortSignal) =>
    get<ParseHistory['job'][]>(withQuery(recordPath('job', id) + '/history', { view: 'sources' }), signal),
  retry: <P extends Purpose>(id: string, body: ParseRetryRequest[P]) =>
    send<ParseRetryResult[P]>('/records/' + segment(id) + '/retry', 'POST', body),
  evidence: (purpose: Purpose, id: string, taskId: string, signal?: AbortSignal) =>
    get<S['ParseEvidence']>(attemptPath(purpose, id, taskId) + '/evidence', signal),
  source: (purpose: Purpose, id: string, taskId: string, signal?: AbortSignal, maskContacts = false) =>
    get<S['ParseSource']>(
      withQuery(attemptPath(purpose, id, taskId) + '/source', {
        maskContacts: maskContacts ? 'true' : undefined,
      }),
      signal,
    ),
  reparseReview: <P extends Purpose>(purpose: P, id: string, signal?: AbortSignal, maskContacts = true) =>
    get<Review[P]>(
      withQuery(recordPath(purpose, id) + '/reparse-review', { maskContacts: String(maskContacts) }),
      signal,
    ),
  resolveReparseReview: <P extends Purpose>(purpose: P, id: string, body: ReviewRequest[P]) =>
    send<ReviewResult[P]>(recordPath(purpose, id) + '/reparse-review', 'POST', body),
  cancelParse: <P extends Purpose>(purpose: P, id: string, body: CancelRequest[P]) =>
    send<CancelResult[P]>(recordPath(purpose, id) + '/cancel', 'POST', body),
}
