import type { components, operations } from './schema'

type Schema = components['schemas']
export type ResumeStatus = Schema['ResumeStatus']
export type ResumeChannel = Schema['ResumeChannel']
export type ResumeItem = Schema['ResumeItem']
export type ResumeList = Schema['ResumeList']
export type ResumeDetail = Schema['ResumeDetail']
export type ResumeProfile = Schema['ResumeProfile-Input']
export type ResumeProfileResult = Schema['ResumeProfile-Output']
export type ParseAttempt = Schema['ParseAttempt']
export type ParseEvidence = Schema['ParseEvidence']
export type ParseSource = Schema['ParseSource']
export type TalentOption = Schema['TalentOption']
export type BatchDetail = Schema['BatchDetail']
export type BatchItem = Schema['BatchItem']
export type BatchSummary = Schema['BatchSummary']
export type ExportReceipt = Schema['ExportReceipt']
export type IntakeMetadata = Schema['IntakeMetadata']
export type IntakeReceipt = Schema['IntakeReceipt']
export type CreateExport = Schema['CreateExport']
export type SaveResume = Schema['SaveResume']
export type ConfirmResume = Schema['ConfirmResume']
export type ResumeAction = Schema['ResumeAction']
export type IdentityMatchPermission = Schema['IdentityMatchPermission']
export type MatchCandidate = Schema['MatchCandidate']
export type LinkTalent = Schema['LinkTalent']
export type ResumeSearch = NonNullable<operations['searchResumes']['parameters']['query']>
export interface Page<T> {
  list: T[]
  total: number
  pageNo: number
  pageSize: number
}

const base = '/v1/resumes'
const segment = (value: string) => encodeURIComponent(value)

export const resumeStatusLabels: Record<ResumeStatus, string> = {
  1: '待解析', 2: '解析中', 3: '已入库', 4: '解析失败', 5: '待复核', 6: '无效',
}
export const parseStatusLabels = {
  1: '待执行', 2: '执行中', 3: '成功', 4: '失败', 5: '已取消',
} as const satisfies Record<Schema['ParseStatus'], string>
export const resumeChannelLabels: Record<ResumeChannel, string> = {
  100: '本地导入',
  201: 'BOSS 直聘', 202: '智联招聘', 203: '58 同城', 204: '鱼泡网',
  205: '拉勾网', 206: '猎聘', 207: '前程无忧', 208: '赶集网', 209: '其他招聘平台',
  300: '小红书', 301: '快手', 302: '抖音', 303: '微信公众号',
  304: '微博', 305: '知乎', 306: '其他新媒体',
  401: 'BOSS 自动化', 402: '58 同城自动化', 403: '智联招聘自动化', 500: '其他来源',
}
export const resumeChannels = Object.entries(resumeChannelLabels).map(([value, label]) => ({
  value: Number(value) as ResumeChannel, label,
}))
export const resumeIngestMethodLabels: Record<Schema['IngestMethod'], string> = {
  1: '手动上传', 2: '平台下载', 3: '自动化抓取', 4: '新媒体线索', 5: '其他',
}

export class ResumeApiError extends Error {
  constructor(
    message: string,
    readonly status: number,
    readonly code?: number,
    readonly retryable = false,
    readonly fields: (string | number)[][] = [],
  ) {
    super(message)
    this.name = 'ResumeApiError'
  }
}

export const resumeErrorMessage = (error: unknown, fallback: string) =>
  error instanceof ResumeApiError ? error.message : fallback

type Envelope<T> = {
  status: 'ok' | 'error'
  msg: string
  data: T | { retryable?: boolean; fields?: (string | number)[][] } | null
  errorCode?: number
}

export async function request<T>(path: string, init?: RequestInit, prefix = base): Promise<T> {
  let response: Response
  try {
    response = await fetch(prefix + path, { ...init, cache: 'no-store' })
  } catch (error) {
    if (error instanceof DOMException && error.name === 'AbortError') throw error
    throw new ResumeApiError('无法连接简历服务，请稍后重试。', 0, undefined, true)
  }
  const body: Envelope<T> | undefined = await response.json().catch(() => undefined)
  if (response.ok && body?.status === 'ok' && body.data != null) return body.data as T
  const data = body?.data as { retryable?: boolean; fields?: (string | number)[][] } | undefined
  throw new ResumeApiError(
    body?.msg || (response.status >= 500 ? '简历服务暂不可用，请稍后重试。' : '请求未完成，请重试。'),
    response.status, body?.errorCode, data?.retryable ?? response.status >= 500, data?.fields,
  )
}

export function withQuery(path: string, values: Record<string, string | number | null | undefined>) {
  const query = new URLSearchParams()
  for (const [key, value] of Object.entries(values)) {
    if (value != null && value !== '') query.set(key, String(value))
  }
  const suffix = query.toString()
  return suffix ? path + '?' + suffix : path
}

const get = <T>(path: string, signal?: AbortSignal) => request<T>(path, { signal })

function send<T>(path: string, method: 'POST' | 'PUT', data?: unknown) {
  return request<T>(path, {
    method,
    headers: data === undefined ? undefined : { 'Content-Type': 'application/json' },
    body: data === undefined ? undefined : JSON.stringify(data),
  })
}

const resumePath = (id: string) => '/' + segment(id)
const exportPath = (id: string) => '/exports/' + segment(id)
const action = (id: string, name: string, body: ResumeAction) =>
  send<ResumeDetail>(resumePath(id) + '/' + name, 'POST', body)

export const resumeApi = {
  paste: (body: Schema['PastedResume']) => send<IntakeReceipt>('/paste', 'POST', body),
  search: (filters: ResumeSearch, signal?: AbortSignal) =>
    get<ResumeList>(withQuery('', filters), signal),
  batches: (pageNo = 1, pageSize = 10, signal?: AbortSignal) =>
    get<Page<BatchSummary>>(withQuery('/batches', { pageNo, pageSize }), signal),
  batch: (id: string, signal?: AbortSignal) => get<BatchDetail>('/batches/' + segment(id), signal),
  uploadBatch(metadata: IntakeMetadata, files: readonly File[]) {
    const form = new FormData()
    form.set('metadata', JSON.stringify(metadata))
    for (const file of files) form.append('files', file)
    return request<BatchDetail>('/batches', { method: 'POST', body: form })
  },
  detail: (id: string, signal?: AbortSignal) => get<ResumeDetail>(resumePath(id), signal),
  attempts: (id: string, signal?: AbortSignal) =>
    get<ParseAttempt[]>(resumePath(id) + '/parse-tasks', signal),
  evidence: (id: string, taskId: string, signal?: AbortSignal) =>
    get<ParseEvidence>(resumePath(id) + '/parse-tasks/' + segment(taskId) + '/evidence', signal),
  source: (id: string, taskId: string, signal?: AbortSignal, maskContacts = false) =>
    get<ParseSource>(withQuery(resumePath(id) + '/parse-tasks/' + segment(taskId) + '/source', {
      maskContacts: maskContacts ? 'true' : undefined,
    }), signal),
  saveProfile: (id: string, body: SaveResume) => send<ResumeDetail>(resumePath(id) + '/profile', 'PUT', body),
  confirm: (id: string, body: ConfirmResume) => action(id, 'confirm', body),
  setIdentityMatchPermission: (id: string, body: IdentityMatchPermission) =>
    send<ResumeDetail>(resumePath(id) + '/identity-match-permission', 'PUT', body),
  recheckTalent: (id: string, body: ResumeAction) => action(id, 'talent-recheck', body),
  rejectMatchCandidate: (id: string, talentId: string, body: ResumeAction) =>
    action(id, 'match-candidates/' + segment(talentId) + '/reject', body),
  retainReview: (id: string, body: ResumeAction) => action(id, 'retain-review', body),
  invalidate: (id: string, body: ResumeAction) => action(id, 'invalidate', body),
  linkTalent: (id: string, body: LinkTalent) => send<ResumeDetail>(resumePath(id) + '/talent', 'PUT', body),
  retryParse: (id: string, body: ResumeAction) => action(id, 'parse-tasks', body),
  cancelParse: (id: string, body: ResumeAction) => action(id, 'cancel-parse', body),
  talentOptions: (q = '', pageNo = 1, signal?: AbortSignal) =>
    get<Page<TalentOption>>(withQuery('/talent-options', { q, pageNo, pageSize: 10 }), signal),
  originalHref: (id: string) => base + resumePath(id) + '/original',
  originalPreviewHref: (id: string) => base + withQuery(resumePath(id) + '/original', { preview: 'true' }),
  createExport: (body: CreateExport) => send<ExportReceipt>('/exports', 'POST', body),
  exports: (pageNo = 1, pageSize = 10, signal?: AbortSignal) =>
    get<Page<ExportReceipt>>(withQuery('/exports', { pageNo, pageSize }), signal),
  export: (id: string, signal?: AbortSignal) => get<ExportReceipt>(exportPath(id), signal),
  retryExport: (id: string) => send<ExportReceipt>(exportPath(id) + '/retry', 'POST'),
  exportHref: (id: string) => base + exportPath(id) + '/download',
}
