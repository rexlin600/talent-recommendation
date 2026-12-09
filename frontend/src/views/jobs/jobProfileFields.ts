import { jobStatuses, type JobRecordFields, type JobSection, type JobSections } from '../../api/jobs'
import { dateLabel } from '../../domain/recruitment'
import { sharedPortraitDimensions } from '../../domain/sharedPortrait'

export type JobField = {
  key: string
  label: string
  input?: 'text' | 'textarea' | 'number' | 'date' | 'datetime-local' | 'time'
  options?: readonly (readonly [value: number, label: string, disabled?: boolean])[]
  required?: boolean
  boolean?: boolean
  min?: number
  max?: number
  step?: string
  length?: number
  hint?: string
  list?: 'ordered' | 'bullets' | 'benefits'
  format?: (value: unknown) => string
}

export const profileChapters = [
  { key: 'overview', title: '岗位基本信息' },
  { key: 'duties', title: '岗位职责' },
  { key: 'work-schedule', title: '工作时间' },
  { key: 'locations', title: '工作地址' },
  { key: 'qualifications', title: '任职资格' },
  { key: 'compensation', title: '薪酬与福利' },
  { key: 'interviews', title: '面试流程' },
  { key: 'employment', title: '入职流程' },
  { key: 'stages', title: '试用、试岗与培训' },
] as const
export type ChapterKey = typeof profileChapters[number]['key'] | 'recruiting' | 'confirmation' | 'job-offer'
const sharedTitle = (key: typeof sharedPortraitDimensions[number]['key']) =>
  sharedPortraitDimensions.find(dimension => dimension.key === key)!.title

export const jobDetailCards: {
  key: string
  title: string
  subsections: { title?: string; chapters: ChapterKey[] }[]
}[] = [
  {
    key: 'position', title: sharedTitle('position_function'), subsections: [
      { chapters: ['duties'] },
      { title: '资格说明', chapters: ['qualifications'] },
    ],
  },
  {
    key: 'opportunity', title: sharedTitle('intent'), subsections: [
      { title: '用工与办公', chapters: ['job-offer'] },
      { title: '薪酬与福利', chapters: ['compensation'] },
      { title: '工作时间', chapters: ['work-schedule'] },
      { title: '工作地址', chapters: ['locations'] },
    ],
  },
  {
    key: 'hiring', title: '招聘流程', subsections: [
      { title: '面试安排', chapters: ['interviews'] },
      { title: '入职安排', chapters: ['employment'] },
      { title: '试用与培训', chapters: ['stages'] },
    ],
  },
  {
    key: 'archive', title: '招聘与档案信息', subsections: [
      { title: '招聘计划', chapters: ['overview', 'recruiting'] },
      { title: '档案确认', chapters: ['confirmation'] },
    ],
  },
]

type FieldGroup = {
  chapter: ChapterKey
  label: string
  fields: JobField[]
  detail?: { chapter?: ChapterKey; label?: string; keys?: readonly string[]; additionalFields?: JobField[] }
}
export type JobSectionSpec = FieldGroup & {
  name: JobSection
  add: string
  singleton?: boolean
  titleKey?: string
  orderKey?: 'sortOrder' | 'roundNo' | 'stageType'
  fixedNumber?: number
  defaults?: JobRecordFields
}

const yesNo = [[0, '否'], [1, '是']] as const
const contactPresence = [[0, '未保存'], [1, '已保存']] as const
const text = (key: string, label: string, length?: number, required = false): JobField =>
  ({ key, label, length, required })
const area = (key: string, label: string, length?: number): JobField =>
  ({ key, label, input: 'textarea', length: length ?? 16000 })
const list = (key: string, label: string, style: JobField['list'], hint = '每行填写一项'): JobField =>
  ({ ...area(key, label), list: style, hint })
const number = (key: string, label: string, max?: number, step = '1'): JobField =>
  ({ key, label, input: 'number', min: 0, max, step })
const options = (key: string, label: string, values: JobField['options'], required = false): JobField =>
  ({ key, label, options: values, required })
const dateTime = (key: string, label: string): JobField =>
  ({ key, label, format: value => dateLabel(String(value)) })
const people = (value: unknown) => `${value} 人`
const sortOrder = number('sortOrder', '展示顺序')

export const employmentTypes = [[1, '全职'], [2, '兼职'], [3, '实习'], [4, '合同用工']] as const
export const workModes = [[1, '现场'], [2, '混合'], [3, '远程']] as const
export const salaryPeriods = [[1, '按月'], [2, '按年'], [3, '按日'], [4, '按小时']] as const
export const educationLevels = [[1, '高中'], [2, '大专'], [3, '本科'], [4, '硕士'], [5, '博士']] as const
const stageTypes = [[1, '试用'], [2, '试岗'], [3, '培训']] as const

export const jobSourceFields: JobField[] = [
  text('sourceSystem', '来源系统'), text('sourceJobKey', '来源岗位键'),
  text('sourceVersion', '来源版本'), text('sourceSequence', '来源序号'),
  options('ingestMethod', '接入方式', [[1, '手工录入'], [2, '上传文件'], [3, '外部拉取'], [4, 'API 推送'], [5, '批量导入']]),
  dateTime('receivedAt', '接收时间'), dateTime('sourceUpdatedAt', '来源更新时间'),
  text('sourceUrl', '来源链接'), { key: 'sourceLocator', label: '来源定位', format: jobLocatorLabel },
  text('fileName', '原件名称'), text('fileExtension', '文件后缀'),
  text('mimeType', '原件 MIME 类型'), text('sizeBytes', '原件大小（字节）'),
]

export const profileGroups: FieldGroup[] = [
  {
    chapter: 'overview',
    label: '岗位基本信息',
    fields: [
      text('title', '岗位名称', 192, true), text('companyName', '用人单位', 192),
      text('sourceJobNo', '来源岗位编号', 128),
      text('titleConceptCode', '标准岗位编码', 8), text('industryConceptCode', '标准行业编码', 8),
      options('employmentType', '雇佣类型', employmentTypes), options('workMode', '办公方式', workModes),
      number('positionCoefficient', '岗位系数', 9999.9999, '0.0001'),
      number('performanceCoefficient', '绩效系数', 9999.9999, '0.0001'),
      { ...number('plannedHeadcount', '计划招聘人数', 4294967295), format: people },
      options('urgency', '紧急程度', [[1, '普通'], [2, '紧急'], [3, '特急']]),
      options('recruitmentPurpose', '招聘性质', [[1, '实际需求'], [2, '人才储备']]),
      { key: 'expectedStartDate', label: '计划到岗日期', input: 'date' },
      area('jobNotes', '岗位备注'),
    ],
  },
  {
    chapter: 'overview',
    label: '档案有效期',
    detail: {
      chapter: 'confirmation', label: '档案确认与有效期', keys: ['validUntil'],
      additionalFields: [text('confirmedBy', '确认人'), dateTime('confirmedAt', '确认时间'), area('reviewNote', '复核说明')],
    },
    fields: [
      { key: 'validUntil', label: '档案有效期截止', input: 'datetime-local' },
    ],
  },
  {
    chapter: 'duties',
    label: '岗位职责',
    fields: [
      area('summaryText', '岗位摘要', 100),
      list('responsibilities', '岗位职责', 'ordered'),
      list('workContext', '特殊工作场景', 'bullets', '每行填写一项，例如高空作业、夜班'),
    ],
  },
  {
    chapter: 'qualifications',
    label: '任职资格',
    fields: [area('qualificationText', '任职资格说明')],
  },
  {
    chapter: 'compensation',
    label: '薪资范围',
    fields: [
      number('salaryMin', '薪资下限', 9999999999.99, '0.01'), number('salaryMax', '薪资上限', 9999999999.99, '0.01'),
      { ...text('salaryCurrency', '薪资币种', 3), hint: '例如 CNY' },
      options('salaryPeriod', '计薪周期', salaryPeriods),
      area('salaryNotes', '薪资说明'),
      list('benefits', '薪酬福利项', 'benefits', '每行填写一项，例如 底薪/5000'),
      area('benefitNotes', '福利补充说明'),
    ],
  },
]

export const recruitingGroup: FieldGroup = {
  chapter: 'recruiting', label: '招聘状态与缺口',
  fields: [
    options('status', '招聘状态', Object.entries(jobStatuses).map(([value, label]) => [Number(value), label])),
    { ...number('openHeadcount', '当前缺口'), format: people },
    { key: 'recruitingStartedOn', label: '本轮招聘开始日期', input: 'date' },
    area('headcountChangeNote', '缺口变更备注'),
  ],
}

export const recruitingContactSpec: JobSectionSpec = {
  chapter: 'interviews', name: 'contacts', label: '招聘联系人', add: '添加联系人', orderKey: 'sortOrder',
  titleKey: 'name',
  detail: {
    additionalFields: [sortOrder, options('hasPhone', '电话', contactPresence), options('hasWechat', '微信', contactPresence)],
  },
  defaults: { contactType: 3 },
  fields: [text('name', '姓名', 128, true), text('department', '需求部门', 128), text('roleName', '岗位/角色', 128),
    options('contactType', '联系人类型', [[1, '客户负责人'], [2, '面试联系人'], [3, '招聘对接人']]), area('notes', '备注', 500)],
}

export const sectionSpecs: JobSectionSpec[] = [
  {
    chapter: 'work-schedule', name: 'workSchedule', label: '排班与休息', add: '填写工作时间', singleton: true,
    fields: [
      { key: 'startTime', label: '上班时间', input: 'time' }, { key: 'endTime', label: '下班时间', input: 'time' },
      area('scheduleText', '工作时间说明'), area('breakText', '工间休息'), area('restText', '休息安排'),
    ],
  },
  {
    chapter: 'locations', name: 'workAddresses', label: '具体地址', add: '添加地点', orderKey: 'sortOrder',
    titleKey: 'locationText',
    detail: { additionalFields: [sortOrder] },
    fields: [
      { ...text('workCity', '工作区域', 128), hint: '省/市/区，例如 北京/北京市/朝阳区' },
      text('locationText', '地点原文或名称', 300, true), text('addressDetail', '详细地址', 300),
      text('provinceCode', '省级区划码', 12), text('cityCode', '市级区划码', 12),
      text('districtCode', '区县级区划码', 12),
    ],
  },
  {
    chapter: 'stages', name: 'employmentPlan', label: '各阶段统一说明', add: '填写统一说明', singleton: true, orderKey: 'stageType', fixedNumber: 0,
    fields: [area('summaryText', '试用、试岗与培训说明')],
  },
  {
    chapter: 'stages', name: 'employmentPlan', label: '用工阶段', add: '添加阶段', orderKey: 'stageType',
    titleKey: 'stageType',
    fields: [
      options('stageType', '阶段', stageTypes, true),
      { ...number('durationValue', '时长', 9999.99, '0.01'), min: 0.01 },
      options('durationUnit', '时长单位', [[1, '小时'], [2, '天'], [3, '周'], [4, '月']]),
      options('payPolicy', '阶段待遇', [[1, '无薪'], [2, '有薪'], [3, '按正式薪资']]),
      { ...options('offJobTraining', '是否脱产', yesNo), boolean: true }, text('payDescription', '待遇说明', 500),
      area('assessmentText', '考核要求'), area('notes', '阶段备注'),
    ],
  },
  {
    chapter: 'interviews', name: 'interview', label: '面试流程说明', add: '填写流程说明', singleton: true, orderKey: 'roundNo', fixedNumber: 0,
    fields: [area('processSummary', '适用于各轮面试的说明')],
  },
  {
    chapter: 'interviews', name: 'interview', label: '面试轮次', add: '添加轮次', orderKey: 'roundNo',
    titleKey: 'roundNo',
    fields: [
      options('mode', '面试方式', [[1, '现场'], [2, '视频'], [3, '电话']]), text('interviewerRole', '面试官角色', 128),
      text('locationText', '面试地点或会议入口', 300), text('scheduleText', '时间与预约说明', 300),
      { ...number('feedbackDays', '反馈天数', 65535), hint: '0 表示当天' },
      area('materials', '面试材料'), area('notes', '面试备注'),
    ],
  },
  {
    chapter: 'employment', name: 'onboarding', label: '入职安排', add: '补充安排', singleton: true,
    fields: [{ ...options('needOffer', '是否发 Offer', yesNo), boolean: true }, list('items', '入职安排与材料', 'ordered')],
  },
  recruitingContactSpec,
]

export function fieldsForJobDetail<T extends FieldGroup>(group: T): T {
  if (!group.detail) return group
  const { keys, chapter = group.chapter, label = group.label, additionalFields = [] } = group.detail
  const fields = keys ? group.fields.filter(field => keys.includes(field.key)) : group.fields
  return { ...group, chapter, label, fields: [...fields, ...additionalFields] }
}

export function copyJobFacts(source: JobRecordFields | null): JobRecordFields {
  return Object.fromEntries(profileGroups.flatMap(group => group.fields)
    .filter(field => source?.[field.key] !== undefined).map(field => [field.key, source?.[field.key]]))
}

export function copyJobSections(source: JobSections): JobSections {
  const result: JobSections = {}
  for (const name of new Set(sectionSpecs.map(section => section.name))) {
    const specs = sectionSpecs.filter(section => section.name === name)
    const keys = specs.flatMap(section => [
      ...section.fields.map(field => field.key),
      ...(section.orderKey ? [section.orderKey] : []),
    ])
    if (name === 'contacts') keys.push('interviewRoundNo', 'hasPhone', 'hasWechat')
    const rows = source[name]
    if (rows) result[name] = rows.map(row =>
      Object.fromEntries(keys.filter(key => row[key] !== undefined).map(key => [key, row[key]])))
  }
  return result
}

export function textItems(value: unknown): string[] {
  return Array.isArray(value) ? value.filter(item => typeof item === 'string' && item.trim()) : []
}

export function fieldLabel(value: JobRecordFields[string], field: JobField): string {
  if (value == null || (typeof value === 'string' && !value.trim())) return ''
  if (typeof value === 'object' && !Object.keys(value).length) return ''
  if (field.format) return field.format(value)
  if (field.list) return textItems(value).join('\n')
  if (field.options) return optionLabel(Number(value), field.options) || String(value)
  if (field.input === 'datetime-local') return String(value).slice(0, 16).replace('T', ' ')
  if (field.input === 'time') return String(value).replace(/^(\d\d:\d\d):00$/, '$1')
  return String(value)
}

export function jobRecordFacts(fields: JobField[], record: JobRecordFields, emptyValue?: string) {
  return fields.flatMap(field => {
    const formatted = fieldLabel(record[field.key], field)
    const empty = !formatted.trim()
    if (empty && emptyValue === undefined) return []
    const value = empty ? emptyValue ?? '' : formatted
    const items = field.list ? textItems(record[field.key]) : []
    const displayLength = [...value].reduce((length, character) => length + (character.charCodeAt(0) > 255 ? 2 : 1), 0)
    return [{
      key: field.key, label: field.label, value, empty, items, list: field.list,
      wide: items.length > 0 || /[\r\n]/.test(value) || displayLength > 36,
      urgent: field.key === 'urgency' && Number(record[field.key]) >= 2,
    }]
  })
}

export type JobRecordFact = ReturnType<typeof jobRecordFacts>[number]

export function optionLabel(value: number | null | undefined, options: NonNullable<JobField['options']>) {
  return options.find(([code]) => code === value)?.[1] ?? ''
}

function asRecord(value: unknown): Record<string, unknown> {
  return value && typeof value === 'object' && !Array.isArray(value) ? value as Record<string, unknown> : {}
}

function jsonLabel(value: unknown) {
  return typeof value === 'string' ? value : JSON.stringify(value, null, 2) ?? ''
}

export function jobLocatorLabel(value: unknown) {
  if (value == null) return ''
  if (typeof value !== 'object' || Array.isArray(value)) return jsonLabel(value)
  const stored = asRecord(value)
  const locator = 'retainedFrom' in stored ? asRecord(stored.locator) : stored
  const labels: Record<string, string> = {
    sheet: '工作表', page: '页码', row: '表格行', line: '正文行', file_ordinal: '文件序号',
    unit_ordinal: '岗位序号', format: '格式', layout: '版式', extraction_method: '提取方式', vision_pages: '识别页码',
  }
  return Object.entries(locator).flatMap(([key, item]) => {
    if (item == null || item === '' || /^(?:id|.*_id|.*Id)$/.test(key)) return []
    return [`${labels[key] ?? key} ${jsonLabel(item)}`]
  }).join(' · ')
}
