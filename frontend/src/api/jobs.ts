import type { components, operations } from './schema'
import { parseStatusLabels } from './resumes'

type Schema = components['schemas']

export const jobStatuses = {
  1: '草稿',
  2: '招聘中',
  3: '暂停',
  4: '已关闭',
  5: '已满员',
} as const satisfies Record<Schema['JobStatus'], string>

export const jobParseStatuses = parseStatusLabels satisfies Record<Schema['JobParseStatus'], string>
export const jobQualityStatuses = {
  1: '通过', 2: '待复核', 3: '阻断',
} as const satisfies Record<Schema['JobQualityStatus'], string>
export const jobPortraitStatuses = {
  1: '排队', 2: '推理中', 3: '可用', 4: '失败',
} as const satisfies Record<Schema['JobPortraitState'], string>
export const jobPortraitPriorities = {
  1: '补充', 2: '常规', 3: '高',
} as const satisfies Record<NonNullable<Schema['JobPortraitCondition']['priority']>, string>
export const jobPortraitTiers = {
  hard: '硬性条件', preferred: '优先条件', tag: '岗位标签',
} as const satisfies Record<Schema['JobPortraitCondition']['tier'], string>

export type JobStatus = Schema['JobStatus']
export type JobRecordFields = Record<string, unknown>
export type JobSection = keyof Schema['JobProfileSections']
export type JobSections = Partial<Record<JobSection, JobRecordFields[]>>
export type JobProfileInput = { profile: JobRecordFields; details: JobSections }
export type JobDetail = Schema['JobDetail']
export type JobPortrait = Schema['JobPortraitView']
export type JobPortraitCondition = Schema['JobPortraitCondition']
export type JobPortraitEdit = Schema['JobPortraitEdit']
export type JobPasteReceipt = Schema['JobPasteReceipt']
export type JobSource = Schema['JobSource']
export type JobBatch = Schema['JobBatch']
export type JobList = Schema['JobPage']
export type JobPublishTarget = Schema['JobPublishTarget']
export type JobPublishResult = Schema['JobPublishResult']
export type JobActivity = Schema['JobActivity']

export function jobPublishBlocker(job: JobList['list'][number]) {
  if (job.status === 2) return '岗位已在招聘中。'
  if (job.latestParseStatus === 1 || job.latestParseStatus === 2) return '请等待岗位解析完成。'
  if (!job.hasArchive) return '暂无可用岗位档案，请检查岗位来源。'
  if (!job.title?.trim()) return '请填写岗位名称后发布。'
  return ''
}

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
function send<T>(path: string, method: 'POST' | 'PUT' | 'PATCH' | 'DELETE', body?: unknown) {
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
  publish: (id: string, editToken: number) => send<JobDetail>(jobPath(id) + '/publish', 'POST', { editToken }),
  publishMany: (jobs: JobPublishTarget[]) => send<JobPublishResult[]>('/publish', 'POST', { jobs }),
  portrait: (id: string, signal?: AbortSignal) => get<JobPortrait | null>(jobPath(id) + '/portrait', signal),
  requestPortrait: (id: string) => send<JobPortrait>(jobPath(id) + '/portrait', 'POST'),
  calibratePortrait: (id: string, body: Schema['UpdateJobPortrait']) => send<JobPortrait>(jobPath(id) + '/portrait', 'PUT', body),
  deletePortraitCondition: (id: string, conditionId: string, expectedChangeToken: string) =>
    send<JobPortrait>(query(jobPath(id) + '/portrait/conditions/' + segment(conditionId), { expectedChangeToken }), 'DELETE'),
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
