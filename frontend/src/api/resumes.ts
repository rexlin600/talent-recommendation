import { createApi, withQuery, type Page } from './client'
import { uploadFiles } from './files'
import type { components, operations } from './schema'

type Schema = components['schemas']
export type ResumeStatus = Schema['ResumeStatus']
export type ResumeChannel = Schema['ResumeChannel']
export type ResumeItem = Schema['ResumeItem']
export type ResumeList = Schema['ResumeList']
export type ResumeDetail = Schema['ResumeDetail']
export type ResumeProfile = Schema['ResumeProfile-Input']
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

const { get, send } = createApi(base)

const resumePath = (id: string) => '/' + segment(id)
const action = (id: string, name: string, body: ResumeAction) =>
  send<ResumeDetail>(resumePath(id) + '/' + name, 'POST', body)

export const resumeApi = {
  paste: (body: Schema['PastedResume']) => send<IntakeReceipt>('/paste', 'POST', body),
  search: (filters: ResumeSearch, signal?: AbortSignal) => get<ResumeList>(withQuery('', filters), signal),
  uploadBatch(metadata: IntakeMetadata, files: readonly File[]) {
    return uploadFiles<BatchDetail>('resume', files, { metadata: JSON.stringify(metadata) })
  },
  detail: (id: string, signal?: AbortSignal) => get<ResumeDetail>(resumePath(id), signal),
  saveProfile: (id: string, body: SaveResume) => send<ResumeDetail>(resumePath(id) + '/profile', 'PUT', body),
  review: (
    id: string,
    body: NonNullable<operations['reviewResume']['requestBody']>['content']['application/json'],
  ) => send<ResumeDetail>(resumePath(id) + '/review', 'POST', body),
  recheckTalent: (id: string, body: ResumeAction) => action(id, 'talent-recheck', body),
  linkTalent: (id: string, body: Schema['LinkTalent']) =>
    send<ResumeDetail>(resumePath(id) + '/talent', 'PUT', body),
  talentOptions: (q: string, pageNo: number, signal?: AbortSignal) =>
    get<Page<TalentOption>>(withQuery('/talent-options', { q, pageNo, pageSize: 10 }), signal),
}
