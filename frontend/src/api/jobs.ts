import type { components, operations } from './schema'

type Schema = components['schemas']

export const jobStatuses = {
  1: '待启动',
  2: '招聘中',
  3: '已暂停',
  4: '已关闭',
  5: '已满员',
} as const

export const jobParseStatuses = {
  1: '待解析',
  2: '解析中',
  3: '解析完成',
  4: '解析失败',
  5: '已取消',
} as const

export type JobStatus = Schema['JobStatus']
export type JobRecordFields = Record<string, unknown>
export type JobSection = keyof Schema['JobProfileSections']
export type JobSections = Partial<Record<JobSection, JobRecordFields[]>>
export type JobProfileInput = { profile: JobRecordFields; details: JobSections }
export type JobDetail = Schema['JobDetail']
export type JobPortrait = Schema['JobPortraitView']
export type JobPasteReceipt = Schema['JobPasteReceipt']
export type JobSource = Schema['JobSource']
export type JobBatch = Schema['JobBatch']
export type JobList = Schema['JobPage']
export type JobActivity = Schema['JobActivity']

type JobSearch = NonNullable<operations['searchJobs']['parameters']['query']>
type Envelope<T> = { status: 'ok' | 'error'; msg?: string; data?: T; errorCode?: number }
const base = '/v1/jobs'
const segment = encodeURIComponent
const jobPath = (id: string) => '/' + segment(id)
const sourcePath = (id: string, sourceId: string) => jobPath(id) + '/sources/' + segment(sourceId)
const factsPath = (id: string) => jobPath(id) + '/facts'

function query(path: string, values: Record<string, string | number | null | undefined>) {
  const params = new URLSearchParams()
  for (const [key, value] of Object.entries(values)) {
    if (value != null && value !== '') params.set(key, String(value))
  }
  return params.size ? `${path}?${params}` : path
}

export const jobError = (error: unknown, fallback = '岗位操作未完成，请重试。') =>
  error instanceof Error && error.name !== 'AbortError' ? error.message : fallback

async function request<T>(path: string, options?: RequestInit): Promise<T> {
  let response: Response
  try {
    response = await fetch(base + path, { ...options, cache: 'no-store' })
  } catch (error) {
    if (error instanceof DOMException && error.name === 'AbortError') throw error
    throw new Error('无法连接岗位服务，请稍后重试。')
  }
  const data: Envelope<T> | undefined = await response.json().catch(() => undefined)
  if (response.ok && data?.status === 'ok') return data.data as T
  throw new Error(data?.msg || (response.status >= 500 ? '岗位服务暂不可用，请稍后重试。' : '岗位请求未完成，请重试。'))
}

const get = <T>(path: string, signal?: AbortSignal) => request<T>(path, { signal })
function send<T>(path: string, method: 'POST' | 'PUT' | 'PATCH', body?: unknown) {
  return request<T>(path, {
    method,
    headers: body === undefined ? undefined : { 'Content-Type': 'application/json' },
    body: body === undefined ? undefined : JSON.stringify(body),
  })
}

export const jobApi = {
  paste: (body: Schema['PasteJob']) => send<JobPasteReceipt>('/paste', 'POST', body),
  list: (params: JobSearch, signal?: AbortSignal) => get<JobList>(query('', params), signal),
  create: (body: Partial<JobProfileInput> & { jdText?: string; requestKey?: string }) => send<JobDetail>('', 'POST', body),
  replaceSource: (id: string, body: Partial<JobProfileInput> & { editToken: number; jdText?: string; requestKey?: string }) =>
    send<JobDetail>(jobPath(id) + '/sources', 'POST', body),
  activity: (id: string, signal?: AbortSignal) => get<JobActivity[]>(jobPath(id) + '/history', signal),
  detail: (id: string, signal?: AbortSignal) => get<JobDetail>(jobPath(id), signal),
  save: (id: string, editToken: number, body: JobProfileInput) =>
    send<JobDetail>(factsPath(id), 'PUT', { ...body, editToken }),
  confirm: (id: string, editToken: number, reviewNote: string) =>
    send<JobDetail>(factsPath(id) + '/confirm', 'POST', { editToken, reviewNote: reviewNote || null }),
  portrait: (id: string, signal?: AbortSignal) => get<JobPortrait | null>(jobPath(id) + '/portrait', signal),
  requestPortrait: (id: string) => send<JobPortrait>(jobPath(id) + '/portrait', 'POST'),
  recruiting: (id: string, body: Schema['UpdateRecruiting']) =>
    send<JobDetail>(jobPath(id) + '/recruiting', 'PATCH', body),
  sources: (id: string, signal?: AbortSignal) => get<JobSource[]>(jobPath(id) + '/sources', signal),
  retry: (id: string, sourceId: string) => send(sourcePath(id, sourceId) + '/retry', 'POST'),
  selectSource: (id: string, sourceId: string, editToken: number) =>
    send<JobDetail>(sourcePath(id, sourceId) + '/select', 'POST', { editToken }),
  originalHref: (id: string, sourceId: string) => base + sourcePath(id, sourceId) + '/original',
  batches: (pageNo = 1, pageSize = 10, signal?: AbortSignal) =>
    get<Schema['Page_JobBatchSummary_']>(query('/batches', { pageNo, pageSize }), signal),
  batch: (id: string, signal?: AbortSignal) => get<JobBatch>('/batches/' + segment(id), signal),
  upload(files: File[], batchKey: string) {
    const form = new FormData()
    for (const file of files) form.append('files', file)
    form.set('batchKey', batchKey)
    return request<JobBatch>('/batches', { method: 'POST', body: form })
  },
}

export function newJobIntakeKey() {
  return typeof crypto.randomUUID === 'function'
    ? crypto.randomUUID()
    : Array.from(crypto.getRandomValues(new Uint8Array(16)), byte => byte.toString(16).padStart(2, '0')).join('')
}
