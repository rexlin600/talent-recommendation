import type { LocationQuery, RouteMeta } from 'vue-router'
import type { components } from '../../api/schema'
import { jobApi } from '../../api/jobs'
import { request, ApiError, withQuery } from '../../api/client'
import { candidatePageNumber, recommendationTarget } from './projectSelection'

export const pageSize = 20
const pending = Symbol('recommendation-entry')
const firstPage = Symbol('recommendation-list')
const initial: RouteMeta = {}
type ProjectPage = components['schemas']['Page_RecommendationProject_']

function list() {
  const controller = new AbortController()
  const response = request<ProjectPage>(
    withQuery('/desk-projects', { search: '', pageNo: 1, pageSize }),
    { signal: controller.signal },
    '/v1/recommendations',
  )
  void response.catch(() => undefined)
  return { controller, response }
}

export function takeFirstPage(meta: RouteMeta) {
  const page = meta[firstPage] as ReturnType<typeof list> | undefined
  delete meta[firstPage]
  return page
}

export function prepareDocument(url: URL, base: string) {
  if (url.pathname !== base + 'recommendations') return
  const query: LocationQuery = {}
  for (const key of ['job', 'window', 'historical', 'candidatePage']) {
    const values = url.searchParams.getAll(key)
    if (values.length > 1) return
    if (values.length === 1) query[key] = values[0]
  }
  const target = recommendationTarget(query.job, query.window, query.historical)
  if (target.type === 'project') initial[pending] = start(target.id, candidatePageNumber(query.candidatePage))
  else if (target.type === 'none') initial[firstPage] = list()
}

export function cancelDocument() {
  abortEntry(initial)
}

function select(id: string, page: number, signal: AbortSignal, expectedPortraitToken?: string) {
  return request<components['schemas']['RecommendationSelection']>(
    '/jobs/' + encodeURIComponent(id) + '/select',
    {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ pageNo: page, pageSize, expectedPortraitToken }),
      signal,
    },
    '/v1/recommendations',
  )
}

function start(id: string, page: number) {
  const controller = new AbortController()
  const response = select(id, page, controller.signal)
  // The request may fail before the lazy view finishes loading. Preserve the
  // original rejection for its error panel and handle aborted navigations.
  void response.catch(() => undefined)
  return { id, page, controller, response }
}

function pause(ms: number, signal: AbortSignal) {
  signal.throwIfAborted()
  return new Promise<void>((resolve, reject) => {
    const timer = window.setTimeout(() => {
      signal.removeEventListener('abort', cancel)
      resolve()
    }, ms)
    function cancel() {
      window.clearTimeout(timer)
      reject(signal.reason)
    }
    signal.addEventListener('abort', cancel, { once: true })
  })
}

// Only an explicit refresh or a portrait edit needs the source version.
// While the search index catches up, /select skips recall and receipt creation.
export function refreshLive(id: string, page: number, notify: (message: string) => void) {
  const controller = new AbortController()
  const { signal } = controller
  async function load() {
    let token: string | undefined
    for (let attempt = 0; attempt <= 13; attempt++) {
      if (attempt) await pause(attempt <= 2 ? 2000 : 5000, signal)
      // Recheck the saved version if another edit overtook this refresh.
      if (!token || attempt % 3 === 0) {
        const portrait = await jobApi.portrait(id, signal).catch(() => {
          throw new ApiError('无法核对最新岗位画像，请稍后重试。', 503)
        })
        signal.throwIfAborted()
        if (portrait?.refreshing || portrait?.state === 1 || portrait?.state === 2) {
          token = undefined
          notify('岗位画像生成中，完成后将自动刷新。')
          continue
        }
        if (!portrait?.changeToken || portrait.state !== 3) {
          throw new ApiError('岗位画像尚未就绪，请查看岗位画像。', 409)
        }
        token = portrait.changeToken
      }
      const selection = await select(id, page, signal, token)
      signal.throwIfAborted()
      if (!selection.syncPending && selection.portraitToken === token) return selection
      notify('新画像同步中，完成后将自动刷新。')
    }
    throw new ApiError('最新岗位画像尚未同步完成，请稍后重新读取。', 409)
  }
  return { controller, response: load() }
}

function take(meta: RouteMeta) {
  const selection = meta[pending] as ReturnType<typeof start> | undefined
  delete meta[pending]
  return selection
}

export function abortEntry(meta: RouteMeta) {
  take(meta)?.controller.abort()
  takeFirstPage(meta)?.controller.abort()
}

// Only this navigation can consume its in-flight request. Nothing is retained
// for later clicks, back navigation, refreshes or feedback replenishment.
export function startEntry(meta: RouteMeta, query: LocationQuery) {
  const target = recommendationTarget(query.job, query.window, query.historical)
  const current = take(initial)
  const projects = takeFirstPage(initial)
  if (target.type === 'none') meta[firstPage] = projects ?? list()
  else projects?.controller.abort()
  const page = candidatePageNumber(query.candidatePage)
  if (target.type === 'project' && !meta[pending]) {
    if (current?.id === target.id && current.page === page) {
      meta[pending] = current
      return
    }
    meta[pending] = start(target.id, page)
  }
  current?.controller.abort()
}

export function selectLive(meta: RouteMeta, id: string, page: number) {
  const current = take(meta)
  if (current?.id === id && current.page === page) return current
  current?.controller.abort()
  return start(id, page)
}
