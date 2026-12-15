import type { components } from './schema'
import { request } from './client'
import type { TalentPortrait, SupplementCandidate } from './talents'

type SupplementDecision = components['schemas']['SupplementDecision']
type RebuildPortrait = components['schemas']['RebuildPortrait']
const base = '/v1/talent-portraits'

export const talentPortraitApi = {
  profile: (id: string, signal?: AbortSignal) =>
    request<TalentPortrait>('/' + encodeURIComponent(id), { signal }, base),
  supplements: (id: string, signal?: AbortSignal) =>
    request<SupplementCandidate[]>('/' + encodeURIComponent(id) + '/supplements', { signal }, base),
  decideSupplement: (id: string, body: SupplementDecision, signal?: AbortSignal) =>
    request<SupplementCandidate>(
      '/' + encodeURIComponent(id) + '/supplements',
      {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify(body),
        signal,
      },
      base,
    ),
  rebuild: (id: string, body: RebuildPortrait, signal?: AbortSignal) =>
    request<TalentPortrait>(
      '/' + encodeURIComponent(id) + '/rebuild',
      {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify(body),
        signal,
      },
      base,
    ),
}
