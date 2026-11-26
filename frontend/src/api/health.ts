import type { paths } from './schema'

type HealthResponse = paths['/v1/health']['get']['responses'][200]['content']['application/json']

export async function fetchHealth(): Promise<void> {
  const response = await fetch('/v1/health', {
    cache: 'no-store',
    signal: AbortSignal.timeout(5_000),
  })
  if (!response.ok) {
    throw new Error(`Health check failed (${response.status})`)
  }

  const result: HealthResponse = await response.json()
  if (result?.status !== 'ok') {
    throw new Error('Unexpected health response')
  }
}
