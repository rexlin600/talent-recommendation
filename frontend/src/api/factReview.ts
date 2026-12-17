import { createApi, withQuery } from './client'
import type { components } from './schema'
type S = components['schemas']
const client = createApi('/v1/talent-fact-reviews')
export type Review = S['FactReviewItem']
export type Action = S['FactReviewAction']
export type ReviewPage = S['FactReviewPage']
export const factReview = {
  list(options: { state?: Review['state']; talentId?: string; cursor?: string }, signal: AbortSignal) {
    return client.get<ReviewPage>(withQuery('', options), signal)
  },
  submit(id: string, body: Action) {
    return client.send<Review>('/' + encodeURIComponent(id) + '/actions', 'POST', body)
  },
}
