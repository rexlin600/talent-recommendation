import { createApi, withQuery, type Page } from './client'
import type { components, operations } from './schema'

type Schema = components['schemas']
export type ResumeStatus = Schema['ResumeStatus']
export type ResumeChannel = Schema['ResumeChannel']
export type ResumeItem = Schema['ResumeItem']
export type ResumeList = Schema['ResumeList']
export type ResumeDetail = Schema['ResumeDetail']
export type ResumeProfile = Schema['ResumeProfile-Input']
type ParseAttempt = Schema['ParseAttempt']
export type ParseEvidence = Schema['ParseEvidence']
export type ParseSource = Schema['ParseSource']
export type ReparseReview = Schema['ReparseReview']
export type ReparseDecision = Schema['ResolveReparseReview']['decisions'][string]
export type TalentOption = Schema['TalentOption']
export type BatchDetail = Schema['BatchDetail']
export type BatchSummary = Schema['BatchSummary']
type IntakeMetadata = Omit<Schema['IntakeMetadata'], 'identityMatchAllowed'>
export type IntakeReceipt = Schema['IntakeReceipt']
type SaveResume = Schema['SaveResume']
type ResumeAction = Schema['ResumeAction']
export type MatchCandidate = Schema['MatchCandidate']
export type ResumeSearch = NonNullable<operations['searchResumes']['parameters']['query']>
const base = '/v1/resumes'
const segment = (value: string) => encodeURIComponent(value)

export const resumeStatusLabels: Record<ResumeStatus, string> = {
  1: '待解析',
  2: '解析中',
  3: '已入库',
  4: '解析失败',
  5: '待复核',
  6: '无效',
}
export const parseStatusLabels = {
  1: '待执行',
  2: '执行中',
  3: '成功',
  4: '失败',
  5: '已取消',
} as const satisfies Record<Schema['ParseStatus'], string>
export const resumeChannelLabels: Record<ResumeChannel, string> = {
  100: '本地导入',
  201: 'BOSS 直聘',
  202: '智联招聘',
  203: '58 同城',
  204: '鱼泡网',
  205: '拉勾网',
  206: '猎聘',
  207: '前程无忧',
  208: '赶集网',
  209: '其他招聘平台',
  300: '小红书',
  301: '快手',
  302: '抖音',
  303: '微信公众号',
  304: '微博',
  305: '知乎',
  306: '其他新媒体',
  401: 'BOSS 自动化',
  402: '58 同城自动化',
  403: '智联招聘自动化',
  500: '其他来源',
}
export const resumeChannels = Object.entries(resumeChannelLabels).map(([value, label]) => ({
  value: Number(value) as ResumeChannel,
  label,
}))
export const resumeIngestMethodLabels: Record<Schema['IngestMethod'], string> = {
  1: '手动上传',
  2: '平台下载',
  3: '自动化抓取',
  4: '新媒体线索',
  5: '其他',
}

const { get, send, upload } = createApi(base)

const resumePath = (id: string) => '/' + segment(id)
const action = (id: string, name: string, body: ResumeAction) =>
  send<ResumeDetail>(resumePath(id) + '/' + name, 'POST', body)

export const resumeApi = {
  paste: (body: Schema['PastedResume']) => send<IntakeReceipt>('/paste', 'POST', body),
  search: (filters: ResumeSearch, signal?: AbortSignal) => get<ResumeList>(withQuery('', filters), signal),
  batches: (pageNo = 1, pageSize = 10, signal?: AbortSignal) =>
    get<Page<BatchSummary>>(withQuery('/batches', { pageNo, pageSize }), signal),
  batch: (id: string, signal?: AbortSignal) => get<BatchDetail>('/batches/' + segment(id), signal),
  uploadBatch(metadata: IntakeMetadata, files: readonly File[]) {
    const form = new FormData()
    form.set('metadata', JSON.stringify(metadata))
    for (const file of files) form.append('files', file)
    return upload<BatchDetail>('/batches', form)
  },
  detail: (id: string, signal?: AbortSignal) => get<ResumeDetail>(resumePath(id), signal),
  attempts: (id: string, signal?: AbortSignal) =>
    get<ParseAttempt[]>(resumePath(id) + '/parse-tasks', signal),
  evidence: (id: string, taskId: string, signal?: AbortSignal) =>
    get<ParseEvidence>(resumePath(id) + '/parse-tasks/' + segment(taskId) + '/evidence', signal),
  source: (id: string, taskId: string, signal?: AbortSignal, maskContacts = false) =>
    get<ParseSource>(
      withQuery(resumePath(id) + '/parse-tasks/' + segment(taskId) + '/source', {
        maskContacts: maskContacts ? 'true' : undefined,
      }),
      signal,
    ),
  reparseReview: (id: string, signal?: AbortSignal, maskContacts = true) =>
    get<ReparseReview>(
      withQuery(resumePath(id) + '/reparse-review', { maskContacts: String(maskContacts) }),
      signal,
    ),
  resolveReparseReview: (id: string, body: Schema['ResolveReparseReview']) =>
    send<ResumeDetail>(resumePath(id) + '/reparse-review', 'POST', body),
  saveProfile: (id: string, body: SaveResume) => send<ResumeDetail>(resumePath(id) + '/profile', 'PUT', body),
  confirm: (id: string, body: Schema['ConfirmResume']) => action(id, 'confirm', body),
  recheckTalent: (id: string, body: ResumeAction) => action(id, 'talent-recheck', body),
  retainReview: (id: string, body: ResumeAction) => action(id, 'retain-review', body),
  invalidate: (id: string, body: ResumeAction) => action(id, 'invalidate', body),
  linkTalent: (id: string, body: Schema['LinkTalent']) =>
    send<ResumeDetail>(resumePath(id) + '/talent', 'PUT', body),
  talentOptions: (q: string, pageNo: number, signal?: AbortSignal) =>
    get<Page<TalentOption>>(withQuery('/talent-options', { q, pageNo, pageSize: 10 }), signal),
  retryParse: (id: string, body: ResumeAction) => action(id, 'parse-tasks', body),
  cancelParse: (id: string, body: ResumeAction) => action(id, 'cancel-parse', body),
  originalHref: (id: string) => base + resumePath(id) + '/original',
  originalPreviewHref: (id: string) => base + withQuery(resumePath(id) + '/original', { preview: 'true' }),
}
