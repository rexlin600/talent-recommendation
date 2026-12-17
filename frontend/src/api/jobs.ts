import { createApi, withQuery } from './client'
import { uploadFiles } from './files'
import type { components, operations } from './schema'
import { parseStatusLabels } from './resumes'

type Schema = components['schemas']

export const jobStatuses = {
  1: '草稿',
  2: '招聘中',
  3: '暂停',
  4: '已关闭',
  5: '已满员',
  6: '待解析',
  7: '解析中',
  8: '解析失败',
} as const satisfies Record<Schema['JobStatus'], string>

export const jobParseStatuses = parseStatusLabels satisfies Record<Schema['JobParseStatus'], string>
export const jobQualityStatuses = {
  1: '通过',
  2: '待复核',
  3: '阻断',
} as const satisfies Record<Schema['JobQualityStatus'], string>
export const jobPortraitStatuses = {
  1: '排队',
  2: '推理中',
  3: '可用',
  4: '失败',
} as const satisfies Record<Schema['JobPortraitState'], string>
export const jobPortraitPriorities = {
  1: '补充',
  2: '常规',
  3: '高',
} as const satisfies Record<NonNullable<Schema['JobPortraitCondition']['priority']>, string>
export const jobPortraitTiers = {
  hard: '硬性条件',
  preferred: '优先条件',
  tag: '加分项',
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
type JobPublishTarget = Schema['JobPublishTarget']
export type JobPublishResult = Schema['JobPublishResult']

export const jobStatusOrder = [6, 7, 1, 2, 8] as const satisfies readonly JobStatus[]

export function jobPublishBlocker(job: JobList['list'][number]) {
  if (job.publishBlocker) return job.publishBlocker
  if (job.status !== 1) return '只有草稿可以发布。'
  if (job.latestParseStatus !== 3) return '当前来源尚未解析成功。'
  if (job.latestParseQualityStatus !== 1 && job.latestParseQualityStatus !== 2)
    return '最新解析结果未通过质量校验。'
  if (!job.hasArchive) return '暂无可用岗位档案，请检查岗位来源。'
  if (!job.title?.trim()) return '请填写岗位名称后发布。'
  return ''
}

type JobSearch = NonNullable<operations['searchJobs']['parameters']['query']>
const base = '/v1/jobs'
const segment = encodeURIComponent
const jobPath = (id: string) => '/' + segment(id)
const factsPath = (id: string) => jobPath(id) + '/facts'

export const jobError = (error: unknown, fallback = '岗位操作未完成，请重试。') =>
  error instanceof Error && error.name !== 'AbortError' ? error.message : fallback

const { get, send } = createApi(base)
const portraitApi = createApi('/v1/job-portraits')

export const jobApi = {
  paste: (body: Schema['PasteJob']) => send<JobPasteReceipt>('/paste', 'POST', body),
  upload(files: File[], batchKey: string) {
    return uploadFiles<JobBatch>('job', files, { batchKey })
  },
  list: (params: JobSearch, signal?: AbortSignal) => get<JobList>(withQuery('', params), signal),
  detail: (id: string, signal?: AbortSignal) => get<JobDetail>(jobPath(id), signal),
  save: (
    id: string,
    editToken: number,
    body: Partial<JobProfileInput> & { recruiting?: NonNullable<Schema['EditJob']['recruiting']> },
  ) => send<JobDetail>(factsPath(id), 'PUT', { ...body, editToken }),
  publishMany: (jobs: JobPublishTarget[]) => send<JobPublishResult[]>('/publish', 'POST', { jobs }),
  requestPortrait: (id: string) => portraitApi.send<JobPortrait>(jobPath(id), 'POST'),
  portrait: (id: string, signal?: AbortSignal) => portraitApi.get<JobPortrait | null>(jobPath(id), signal),
  saveScorePolicy: (id: string, body: Schema['UpdateScorePolicy']) =>
    portraitApi.send<JobPortrait>(jobPath(id) + '/score-policy', 'PUT', body),
  confirmMigration: (id: string, body: Schema['ConfirmMigration']) =>
    portraitApi.send<JobPortrait>(jobPath(id), 'PUT', body),
  calibratePortrait: (id: string, body: Schema['UpdateJobPortrait']) =>
    portraitApi.send<JobPortrait>(jobPath(id), 'PUT', body),
  deletePortraitCondition: (id: string, conditionId: string, expectedChangeToken: string) =>
    portraitApi.send<JobPortrait>(
      withQuery(jobPath(id) + '/conditions/' + segment(conditionId), { expectedChangeToken }),
      'DELETE',
    ),
}

export function newJobIntakeKey() {
  return typeof crypto.randomUUID === 'function'
    ? crypto.randomUUID()
    : Array.from(crypto.getRandomValues(new Uint8Array(16)), byte => byte.toString(16).padStart(2, '0')).join(
        '',
      )
}
