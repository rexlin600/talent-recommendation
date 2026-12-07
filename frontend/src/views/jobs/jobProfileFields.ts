import type { JobRecordFields, JobSection, JobSections } from '../../api/jobs'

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
  list?: 'category' | 'keywords'
  readOnly?: boolean
}
export type JobMinimumEducation = { level: number; label: string }

export const profileChapters = [
  { key: 'overview', title: '岗位基本信息' },
  { key: 'duties', title: '岗位职责' },
  { key: 'client', title: '客户基本信息' },
  { key: 'work-schedule', title: '工作时间' },
  { key: 'locations', title: '工作地址' },
  { key: 'qualifications', title: '任职资格' },
  { key: 'compensation', title: '薪资与福利' },
  { key: 'interviews', title: '面试流程' },
  { key: 'employment', title: '入职流程' },
  { key: 'stages', title: '试用、试岗与培训' },
] as const
type ChapterKey = typeof profileChapters[number]['key']
type FieldGroup = { chapter: ChapterKey; label: string; fields: JobField[] }
type JobSectionSpec = FieldGroup & {
  name: JobSection
  add: string
  singleton?: boolean
  orderKey?: 'sortOrder' | 'roundNo'
  defaults?: JobRecordFields
}

const yesNo = [[0, '否'], [1, '是']] as const
const acceptance = [...yesNo, [2, '不限']] as const
const text = (key: string, label: string, length?: number, required = false): JobField =>
  ({ key, label, length, required })
const area = (key: string, label: string, length?: number): JobField =>
  ({ key, label, input: 'textarea', length: length ?? 16000 })
const number = (key: string, label: string, max?: number, step = '1'): JobField =>
  ({ key, label, input: 'number', min: 0, max, step })
const options = (key: string, label: string, values: JobField['options'], required = false): JobField =>
  ({ key, label, options: values, required })

export const employmentTypes = [[1, '全职'], [2, '兼职'], [3, '实习'], [4, '合同用工']] as const
export const workModes = [[1, '现场'], [2, '混合'], [3, '远程']] as const
export const salaryPeriods = [[1, '按月'], [2, '按年'], [3, '按日'], [4, '按小时']] as const
export const educationLevels = [[1, '高中'], [2, '大专'], [3, '本科'], [4, '硕士'], [5, '博士']] as const

export const profileGroups: FieldGroup[] = [
  {
    chapter: 'overview',
    label: '岗位基本信息',
    fields: [
      text('title', '岗位名称', 192, true), text('companyName', '用人单位', 192),
      { ...text('jobCategoryPath', '岗位类型'), list: 'category', hint: '按层级填写，用 / 分隔' },
      options('urgency', '紧急程度', [[1, '普通'], [2, '紧急'], [3, '特急']]),
      { ...number('openHeadcount', '当前缺口'), readOnly: true },
      number('plannedHeadcount', '计划招聘人数', 4294967295),
      number('positionCoefficient', '岗位系数', 9999.9999, '0.0001'),
      number('performanceCoefficient', '绩效系数', 9999.9999, '0.0001'),
      options('recruitmentPurpose', '招聘性质', [[1, '实际需求'], [2, '人才储备']]),
      { key: 'expectedStartDate', label: '期望到岗日期', input: 'date' },
      options('employmentType', '用工类型', employmentTypes),
      options('workMode', '办公方式', workModes),
      text('sourceJobNo', '来源岗位编号', 128),
      { ...text('keywords', '岗位关键词'), list: 'keywords', hint: '多个关键词用逗号分隔' },
      { ...area('headcountChangeNote', '缺口变更备注', 2000), readOnly: true },
      area('jobNotes', '岗位备注'),
    ],
  },
  {
    chapter: 'overview',
    label: '知识库关联与有效期',
    fields: [
      text('titleConceptCode', '标准岗位编码', 8), text('companyId', '知识库公司 ID', 20),
      text('industryConceptCode', '标准行业编码', 8),
      { key: 'validUntil', label: '档案有效期截止', input: 'datetime-local' },
    ],
  },
  {
    chapter: 'duties',
    label: '岗位职责',
    fields: [area('responsibilities', '岗位职责'), area('summaryText', '岗位摘要')],
  },
  {
    chapter: 'qualifications',
    label: '招聘门槛',
    fields: [
      options('educationLevelMin', '最低学历', educationLevels),
      number('workYearsMin', '最低工作年限', 999.9, '0.1'), number('workYearsMax', '最高工作年限', 999.9, '0.1'),
    ],
  },
  {
    chapter: 'locations',
    label: '城市摘要',
    fields: [text('workCity', '工作城市摘要', 128), text('workCityCode', '工作城市区划码', 12)],
  },
  {
    chapter: 'compensation',
    label: '薪资范围',
    fields: [
      number('salaryMin', '薪资下限', 9999999999.99, '0.01'), number('salaryMax', '薪资上限', 9999999999.99, '0.01'),
      { ...text('salaryCurrency', '薪资币种', 3), hint: '例如 CNY' },
      options('salaryPeriod', '计薪周期', salaryPeriods),
      area('salaryNotes', '薪资说明'), area('benefitNotes', '福利说明'),
    ],
  },
]

export const sectionSpecs: JobSectionSpec[] = [
  {
    chapter: 'client', name: 'client', label: '客户与岗位介绍', add: '填写客户信息', singleton: true,
    fields: [
      text('projectName', '所属项目', 192), text('customerName', '客户', 192),
      text('groupTag', '集团标签', 128), text('storeInfo', '门店信息', 256),
      { ...options('publicDisplay', 'C 端是否展示', yesNo), boolean: true },
      { ...options('displayCustomerName', '展示客户公司名称', yesNo), boolean: true },
      area('introduction', '岗位介绍'),
    ],
  },
  {
    chapter: 'work-schedule', name: 'workSchedule', label: '排班与休息', add: '填写工作时间', singleton: true,
    fields: [
      { key: 'startTime', label: '上班时间', input: 'time' }, { key: 'endTime', label: '下班时间', input: 'time' },
      area('scheduleText', '工作时间说明'), area('breakText', '工间休息'), area('restText', '休息安排'),
    ],
  },
  {
    chapter: 'qualifications', name: 'requirements', label: '匹配要求', add: '添加要求',
    defaults: { requirementType: 1, evidenceOrigin: 2, isMustHave: false, weight: 1, minProficiencyCode: 0 },
    fields: [
      text('requirementName', '要求名称', 192, true),
      options('requirementType', '要求类型', [[1, '专业技能'], [2, '工具'], [3, '方法'], [4, '语言'], [5, '证书'], [6, '行业'], [7, '职能'], [8, '经验标签'], [9, '专业']], true),
      { ...options('isMustHave', '匹配口径', [[0, '优先项'], [1, '必要项']], true), boolean: true },
      number('weight', '权重', 255), text('experienceGroup', '同段经验分组', 64),
      number('minYears', '最低使用年限', 999.9, '0.1'),
      options('minProficiencyCode', '最低熟练度', [[0, '无门槛'], [1, '了解'], [2, '掌握'], [3, '熟练'], [4, '精通'], [5, '专家']]),
      text('conceptCode', '标准概念编码', 64), text('certificateId', '知识库证书 ID', 20),
      options('evidenceOrigin', '证据来源', [[1, 'JD 明示'], [2, '招聘方补充或确认'], [3, '模型建议（历史）', true]], true),
      area('evidenceText', '证据原文', 1000),
    ],
  },
  {
    chapter: 'qualifications', name: 'qualification', label: '补充资格', add: '补充资格', singleton: true,
    fields: [
      options('acceptsSelfStudy', '接受自考学历', acceptance), options('acceptsInterns', '接受实习生', acceptance),
      options('acceptsFreshGraduates', '接受应届生', acceptance), area('relatedExperience', '相关经验'),
      area('otherRequirements', '其他要求'), area('bonusNotes', '加分说明'),
    ],
  },
  {
    chapter: 'locations', name: 'workLocations', label: '具体地址', add: '添加地点', orderKey: 'sortOrder',
    fields: [
      text('locationText', '地点名称', 300, true), text('addressDetail', '详细地址', 300),
      text('provinceCode', '省级区划码', 12), text('cityCode', '市级区划码', 12),
      text('districtCode', '区县级区划码', 12),
    ],
  },
  {
    chapter: 'compensation', name: 'compensationItems', label: '待遇明细', add: '添加待遇',
    fields: [
      options('itemCode', '待遇类别', [[101, '底薪'], [102, '绩效'], [103, '提成'], [104, '全勤'], [105, '奖金'], [199, '其他薪资'], [201, '社保'], [202, '公积金'], [203, '餐食'], [204, '住宿'], [205, '带薪休假'], [206, '交通'], [207, '补充保险'], [299, '其他福利']], true),
      area('description', '适用条件或说明', 500),
    ],
  },
  {
    chapter: 'stages', name: 'employmentPlan', label: '各阶段统一说明', add: '填写统一说明', singleton: true,
    fields: [area('summaryText', '试用、试岗与培训说明')],
  },
  {
    chapter: 'stages', name: 'employmentStages', label: '用工阶段', add: '添加阶段',
    fields: [
      options('stageType', '阶段', [[1, '试用'], [2, '试岗'], [3, '培训']], true),
      { ...number('durationValue', '时长', 9999.99, '0.01'), min: 0.01 },
      options('durationUnit', '时长单位', [[1, '小时'], [2, '天'], [3, '周'], [4, '月']]),
      options('payPolicy', '阶段待遇', [[1, '无薪'], [2, '有薪'], [3, '按正式薪资']]),
      { ...options('offJobTraining', '脱产培训', yesNo), boolean: true }, text('payDescription', '待遇说明', 500),
      area('assessmentText', '考核要求'), area('notes', '阶段备注'),
    ],
  },
  {
    chapter: 'interviews', name: 'interview', label: '面试流程说明', add: '填写流程说明', singleton: true,
    fields: [area('processSummary', '适用于各轮面试的说明')],
  },
  {
    chapter: 'interviews', name: 'interviewRounds', label: '面试轮次', add: '添加轮次', orderKey: 'roundNo',
    fields: [
      options('mode', '面试方式', [[1, '现场'], [2, '视频'], [3, '电话']]), text('interviewerRole', '面试官角色', 128),
      text('locationText', '面试地点或会议入口', 300), text('scheduleText', '时间与预约说明', 300),
      { ...number('feedbackDays', '反馈天数', 65535), hint: '0 表示当天' },
      area('materials', '面试材料'), area('notes', '面试备注'),
    ],
  },
  {
    chapter: 'employment', name: 'onboarding', label: '入职安排', add: '补充安排', singleton: true,
    fields: [{ ...options('needOffer', '需发 Offer', yesNo), boolean: true }, area('materials', '入职材料'), area('notes', '入职备注')],
  },
  {
    chapter: 'client', name: 'recruitingContacts', label: '岗位联系人', add: '添加联系人', orderKey: 'sortOrder',
    defaults: { contactType: 1 },
    fields: [text('name', '姓名', 128, true), text('department', '需求部门', 128), text('roleName', '岗位/角色', 128),
      options('contactType', '联系人类型', [[1, '客户负责人'], [2, '面试联系人'], [3, '招聘对接人']]), area('notes', '备注', 500)],
  },
]

export function copyJobFacts(source: JobRecordFields | null): JobRecordFields {
  const facts = Object.fromEntries(profileGroups.flatMap(group => group.fields)
    .filter(field => !field.readOnly && source?.[field.key] !== undefined).map(field => [field.key, source?.[field.key]]))
  if (source?.workContext !== undefined) facts.workContext = source.workContext
  return facts
}

export function copyJobSections(source: JobSections): JobSections {
  const result: JobSections = {}
  for (const section of sectionSpecs) {
    const keys = section.fields.map(field => field.key)
    if (section.orderKey) keys.push(section.orderKey)
    if (section.name === 'requirements') keys.push('evidenceLocator')
    if (section.name === 'recruitingContacts') keys.push('interviewRoundNo', 'hasPhone', 'hasWechat')
    if (source[section.name]) result[section.name] = source[section.name]!
      .filter(row => section.name !== 'requirements' || row.evidenceOrigin !== 3)
      .map(row => Object.fromEntries(keys.filter(key => row[key] !== undefined).map(key => [key, row[key]])))
  }
  return result
}

export function fieldLabel(value: JobRecordFields[string], field: JobField): string {
  if (value == null || value === '') return ''
  if (field.list && Array.isArray(value)) return value.join(field.list === 'category' ? ' / ' : '、')
  if (field.options) return optionLabel(Number(value), field.options) || String(value)
  if (field.input === 'datetime-local') return String(value).slice(0, 16).replace('T', ' ')
  if (field.input === 'time') return String(value).replace(/^(\d\d:\d\d):00$/, '$1')
  return String(value)
}

export function optionLabel(value: number | null | undefined, options: NonNullable<JobField['options']>) {
  return options.find(([code]) => code === value)?.[1] ?? ''
}

export function minimumEducationLabel(level: number | null | undefined) {
  const name = optionLabel(level, educationLevels)
  return name ? `${name}及以上` : ''
}

function asRecord(value: unknown): Record<string, unknown> {
  return value && typeof value === 'object' && !Array.isArray(value) ? value as Record<string, unknown> : {}
}

export function jobMinimumEducation(level: number | null | undefined, parsedJson: unknown): JobMinimumEducation | undefined {
  if (level == null) return
  const label = minimumEducationLabel(level)
  if (!label) return

  const parsed = asRecord(parsedJson)
  const field = 'education_level_min'
  const records = asRecord(parsed.evidence)[field]
  if (asRecord(parsed.profile)[field] !== level || !Array.isArray(records)) return { level, label }

  const quotes = new Set(records.flatMap(record => {
    const quote = asRecord(record).quote
    return typeof quote === 'string' && quote.trim() ? [quote.trim()] : []
  }))
  const [quote] = quotes
  const hasReadableQuote = quotes.size === 1 && quote && !Number.isFinite(Number(quote)) && !/[\r\n]/.test(quote)
  return { level, label: hasReadableQuote ? quote : label }
}
