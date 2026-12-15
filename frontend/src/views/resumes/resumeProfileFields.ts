import type { CatalogName } from '../../api/mappings'
import type { ResumeDetail, ResumeProfile } from '../../api/resumes'
import { maskEmail, maskPhone } from '../../domain/recruitment'
import {
  formatResumePeriod,
  intentPreferences,
  resumeAvailabilityOptions,
  resumeBirthMonth,
  resumeWorkYears,
  type ResumeReadSection,
} from './resumePresentation'

type Value = string | number | boolean | null | undefined
export type ResumeEntry = Record<string, Value>
type Option = readonly [string | number | boolean, string]
export type ResumeField = {
  key: string
  label: string
  kind?: 'text' | 'textarea' | 'number' | 'decimal' | 'date' | 'select' | 'association' | 'region'
  regionCodeKey?: string
  options?: readonly Option[]
  search?: true | { catalog: 'school' | 'major'; referenceKey: 'schoolId' | 'majorConceptCode' }
  maxLength?: number
  min?: number
  max?: number
  required?: boolean
  displayOnly?: boolean
  pattern?: string
  placeholder?: string
  dictionary?: { sourceKey: string; catalog: CatalogName }
}
type Group = {
  key: keyof ResumeProfile
  title: string
  fields: ResumeField[]
  defaults?: ResumeEntry
  limit?: number
}

const text = (key: string, label: string, maxLength = 192, required = false): ResumeField => ({
  key,
  label,
  maxLength,
  required,
})
const id = (key: string, label: string, sourceKey: string, catalog: CatalogName): ResumeField => ({
  ...text(key, label, 19),
  pattern: '[1-9][0-9]{0,18}',
  dictionary: { sourceKey, catalog },
})
const code = (
  key: string,
  label: string,
  sourceKey: string,
  catalog: CatalogName,
  length: number,
  pattern?: string,
): ResumeField => ({ ...text(key, label, length), dictionary: { sourceKey, catalog }, pattern })
const notes = (key: string, label: string, maxLength = 16000): ResumeField => ({
  key,
  label,
  kind: 'textarea',
  maxLength,
})
const num = (key: string, label: string, min: number, max: number): ResumeField => ({
  key,
  label,
  kind: 'number',
  min,
  max,
})
const day = (key: string, label: string): ResumeField => ({ key, label, kind: 'date' })
const select = (key: string, label: string, options: readonly Option[], required = false): ResumeField => ({
  key,
  label,
  kind: 'select',
  options,
  required,
})
const region = (key: string, label: string, regionCodeKey?: string): ResumeField => ({
  ...text(key, label, 128),
  kind: 'region',
  regionCodeKey,
})
const choice = (...labels: string[]): Option[] => labels.map((label, index) => [index + 1, label] as const)
const precision = choice('年', '月', '日')
const proficiency: Option[] = [[0, '未知'], ...choice('了解', '掌握', '熟练', '精通', '专家')]
const dates = [
  select('isOngoing', '进行状态', [
    [true, '至今'],
    [false, '已结束'],
  ]),
  day('startDate', '开始日期'),
  select('startPrecision', '开始精度', precision),
  day('endDate', '结束日期'),
  select('endPrecision', '结束精度', precision),
]
const sourceFields: Record<string, string> = {
  ethnicity: 'ethnicityRaw',
  currentLocation: 'currentLocationRaw',
  expectedCity: 'expectedCityRaw',
}
const experienceDictionary = [
  id('companyId', '标准公司编号', 'companyName', 'company'),
  code('positionConceptCode', '标准岗位编码', 'positionTitle', 'position', 12, 'ZW[A-Z0-9]{10}'),
  code('industryConceptCode', '标准行业编码', 'industryName', 'industry', 12, 'HY[A-Z0-9]{10}'),
  code('functionConceptCode', '标准职能编码', 'functionName', 'function', 12, 'FN[A-Z0-9]{10}'),
]

export const resumeProfileGroups: Group[] = [
  {
    key: 'basic',
    title: '基本信息',
    fields: [
      text('name', '姓名', 128),
      select('genderCode', '性别', choice('男', '女', '未知')),
      {
        ...text('birthDate', '出生日期', 6),
        pattern: '(19[0-9]{2}|20[0-9]{2}|2100)(0[1-9]|1[0-2])',
        placeholder: 'yyyyMM',
      },
      {
        key: 'workDurationYears',
        label: '工作年限（年）',
        kind: 'decimal',
        maxLength: 5,
        pattern: '(?:[0-9]{1,2}(?:\\.[0-9])?|100(?:\\.0)?)',
        placeholder: '例如 10.5',
      },
      num('birthYear', '出生年份', 1900, 2100),
      num('birthMonth', '出生月份', 1, 12),
      num('birthDay', '出生日期（日）', 1, 31),
      text('ethnicity', '民族', 64),
      { ...text('ethnicityCode', '民族标准编码', 2), displayOnly: true },
      text('nativePlace', '籍贯', 128),
      text('politicalStatus', '政治面貌', 64),
      region('currentLocation', '所在地', 'currentCityCode'),
      code('currentCityCode', '所在地行政区划代码', 'currentLocation', 'region', 12, '[0-9]{1,12}'),
      text('sourceLocationNote', '地点原文（用途待核对）', 128),
      num('workStartYear', '首次工作年份', 1900, 2100),
      num('workStartMonth', '首次工作月份', 1, 12),
    ],
  },
  {
    key: 'contacts',
    title: '联系方式',
    defaults: { contactType: 1, value: '' },
    limit: 30,
    fields: [
      select('contactType', '联系方式类型', choice('手机', '邮箱', '微信'), true),
      text('value', '联系方式', 320, true),
    ],
  },
  {
    key: 'education',
    title: '教育经历',
    defaults: {},
    limit: 100,
    fields: [
      { ...text('schoolName', '院校'), search: { catalog: 'school', referenceKey: 'schoolId' } },
      { ...text('majorName', '专业'), search: { catalog: 'major', referenceKey: 'majorConceptCode' } },
      {
        ...text('degreeName', '学位', 80),
        search: true,
        options: [
          ['学士', '学士'],
          ['硕士', '硕士'],
          ['博士', '博士'],
        ],
      },
      {
        ...select('educationLevel', '学历', choice('高中及以下', '大专', '本科', '硕士', '博士', '其他')),
        search: true,
      },
      {
        ...select('isFullTime', '学习方式', [
          [true, '全日制'],
          [false, '非全日制'],
        ]),
        search: true,
      },
      {
        ...select('isUnifiedAdmission', '招生方式', [
          [true, '统招'],
          [false, '非统招'],
        ]),
        search: true,
      },
      ...dates,
      id('schoolId', '标准院校编号', 'schoolName', 'school'),
      code('majorConceptCode', '标准专业编码', 'majorName', 'major', 12, 'MA[A-Z0-9]{10}'),
      notes('coursework', '主修课程'),
      notes('activityDescription', '学习与校园经历'),
    ],
  },
  {
    key: 'work',
    title: '工作经历',
    defaults: {},
    limit: 100,
    fields: [
      text('companyName', '公司'),
      text('positionTitle', '任职岗位'),
      text('roleName', '角色'),
      text('industryName', '行业', 128),
      text('functionName', '职能', 128),
      text('departmentName', '部门', 128),
      region('workCity', '工作城市'),
      select('employmentType', '雇佣类型', choice('全职', '兼职', '实习', '外包或派遣', '自由职业')),
      num('teamSize', '团队规模', 0, 4294967295),
      ...dates,
      ...experienceDictionary,
      notes('responsibilities', '工作职责'),
      notes('workContent', '工作内容'),
      notes('workAchievements', '工作成果'),
    ],
  },
  {
    key: 'projects',
    title: '项目经历',
    defaults: {},
    limit: 100,
    fields: [
      text('projectName', '项目名称'),
      { key: 'workIndex', label: '关联工作经历', kind: 'association' },
      text('companyName', '项目公司'),
      text('positionTitle', '岗位'),
      text('roleName', '角色'),
      text('industryName', '行业', 128),
      text('functionName', '职能', 128),
      ...dates,
      ...experienceDictionary,
      notes('responsibilities', '项目职责'),
      notes('projectContent', '项目内容'),
      notes('projectAchievements', '项目成果'),
      notes('techStack', '技术栈'),
    ],
  },
  {
    key: 'intents',
    title: '求职意向',
    defaults: { isPrimary: false },
    limit: 30,
    fields: [
      text('expectedTitle', '期望岗位'),
      region('expectedCity', '期望城市', 'expectedCityCode'),
      code('expectedCityCode', '期望城市行政区划代码', 'expectedCity', 'region', 6, '[0-9]{6}'),
      text('expectedIndustry', '期望行业', 128),
      text('expectedFunction', '期望职能', 128),
      code('expectedPositionConceptCode', '标准岗位编码', 'expectedTitle', 'position', 12, 'ZW[A-Z0-9]{10}'),
      code(
        'expectedIndustryConceptCode',
        '标准行业编码',
        'expectedIndustry',
        'industry',
        12,
        'HY[A-Z0-9]{10}',
      ),
      code(
        'expectedFunctionConceptCode',
        '标准职能编码',
        'expectedFunction',
        'function',
        12,
        'FN[A-Z0-9]{10}',
      ),
      select('expectedJobType', '工作性质', choice('全职', '兼职', '实习', '不限')),
      select(
        'isPrimary',
        '主要意向',
        [
          [true, '是'],
          [false, '否'],
        ],
        true,
      ),
      select('preference', '意向偏好', intentPreferences),
      text('salaryText', '期望薪资原文', 128),
      { key: 'salaryMin', label: '薪资下限', kind: 'decimal', maxLength: 13 },
      { key: 'salaryMax', label: '薪资上限', kind: 'decimal', maxLength: 13 },
      { ...text('salaryCurrency', '币种代码', 3), pattern: '[A-Z]{3}' },
      select('salaryPeriod', '周期', choice('按月', '按年', '按日', '按小时')),
      num('salaryMonths', '年薪月数', 1, 255),
      select('noticePeriodDays', '到岗时间', resumeAvailabilityOptions),
      day('availableOn', '最早到岗日期'),
      day('reportedOn', '意向披露日期'),
      select('nightShiftAcceptance', '接受夜班', [
        [true, '接受'],
        [false, '不接受'],
      ]),
      select('rotatingShiftAcceptance', '接受轮班', [
        [true, '接受'],
        [false, '不接受'],
      ]),
      select('travelAcceptance', '接受出差', [
        [true, '接受'],
        [false, '不接受'],
      ]),
      select('onSiteAssignmentAcceptance', '接受驻场', [
        [true, '接受'],
        [false, '不接受'],
      ]),
      num('maxTravelDaysPerMonth', '每月最多出差天数', 0, 31),
      text('workArrangement', '工作安排原文', 128),
      notes('preferenceNote', '限制与偏好原文', 500),
    ],
  },
  {
    key: 'skills',
    title: '技能与经验',
    defaults: { skillType: 1, skillName: '', proficiencyCode: 0, archiveProficiencyCode: 0 },
    limit: 150,
    fields: [
      text('skillName', '技能或工具名称', 192, true),
      select('skillType', '类型', choice('专业技能', '工具'), true),
      select('archiveProficiencyCode', '熟练度', [[0, '未知'], ...choice('了解', '熟悉', '精通')], true),
      { key: 'yearsOfExperience', label: '使用年限', kind: 'decimal', maxLength: 5 },
      day('lastUsedDate', '最近使用日期'),
      code('conceptCode', '标准技能编码', 'skillName', 'skill', 12, 'SK[A-Z0-9]{10}'),
    ],
  },
  {
    key: 'languages',
    title: '语言能力',
    defaults: { languageName: '', proficiencyCode: 0 },
    limit: 100,
    fields: [
      text('languageName', '语言名称', 96, true),
      text('abilityName', '语言能力', 64),
      select('proficiencyCode', '熟练度', proficiency, true),
      text('proficiencyText', '等级或成绩原文', 64),
      day('validUntil', '到期日期'),
      code('conceptCode', '标准语言编码', 'languageName', 'language', 12, 'LA[A-Z0-9]{10}'),
    ],
  },
  {
    key: 'certificates',
    title: '证书',
    defaults: { certificateName: '', perpetual: 0 },
    limit: 100,
    fields: [
      text('certificateName', '证书名称', 192, true),
      text('issuerName', '颁发机构'),
      select('perpetual', '有效期', [
        [0, '非长期'],
        [1, '长期'],
      ]),
      day('issuedOn', '获得日期'),
      day('validFrom', '有效期起始'),
      day('validUntil', '有效期截止'),
      id('certificateId', '标准证书编号', 'certificateName', 'certificate'),
      text('credentialScope', '证照范围原文', 128),
      text('validityNote', '有效期说明原文', 128),
    ],
  },
  {
    key: 'awards',
    title: '奖项',
    defaults: { awardName: '', perpetual: 0 },
    limit: 100,
    fields: [
      text('awardName', '奖项名称', 192, true),
      text('issuerName', '颁发机构'),
      select('perpetual', '有效期', [
        [0, '非长期'],
        [1, '长期'],
      ]),
      day('awardedOn', '获得日期'),
      day('validFrom', '有效期起始'),
      day('validUntil', '有效期截止'),
      notes('description', '说明', 1000),
    ],
  },
  {
    key: 'evaluation',
    title: '自我评价',
    fields: [
      notes('summary', '自我评价'),
      notes('strengths', '优点'),
      notes('weaknesses', '缺点'),
      notes('specialties', '特长'),
      notes('hobbies', '兴趣爱好'),
    ],
  },
  {
    key: 'links',
    title: '个人作品',
    defaults: { linkType: 1 },
    limit: 100,
    fields: [
      select('linkType', '作品类型', choice('个人主页', 'GitHub', '作品集', '论文或专利', '其他'), true),
      text('title', '标题'),
      text('fileId', '文件 ID', 128),
      text('fileName', '文件名称', 256),
      { ...text('url', '链接地址', 1024), pattern: 'https?://[^\\s]+' },
    ],
  },
]

// Keep source-field definitions for evidence and dictionary review. Only the
// business archive fields are offered in the résumé detail and inline editor.
const coreFields: Partial<Record<keyof ResumeProfile, readonly string[]>> = {
  basic: [
    'name',
    'genderCode',
    'ethnicity',
    'birthDate',
    'currentLocation',
    'workDurationYears',
    'nativePlace',
    'politicalStatus',
  ],
  evaluation: ['summary'],
  intents: [
    'expectedIndustry',
    'expectedTitle',
    'expectedCity',
    'salaryText',
    'salaryMin',
    'salaryMax',
    'salaryCurrency',
    'salaryPeriod',
    'salaryMonths',
    'noticePeriodDays',
  ],
  education: [
    'startDate',
    'startPrecision',
    'endDate',
    'endPrecision',
    'isOngoing',
    'schoolName',
    'majorName',
    'degreeName',
    'educationLevel',
    'isFullTime',
    'isUnifiedAdmission',
    'activityDescription',
  ],
  work: [
    'startDate',
    'startPrecision',
    'endDate',
    'endPrecision',
    'isOngoing',
    'companyName',
    'departmentName',
    'positionTitle',
    'roleName',
    'teamSize',
    'employmentType',
    'workCity',
    'responsibilities',
    'workContent',
    'workAchievements',
  ],
  projects: [
    'startDate',
    'startPrecision',
    'endDate',
    'endPrecision',
    'isOngoing',
    'projectName',
    'positionTitle',
    'roleName',
    'techStack',
    'projectContent',
    'projectAchievements',
  ],
  awards: ['awardName', 'issuerName', 'perpetual', 'awardedOn', 'validFrom', 'validUntil'],
  certificates: ['certificateName', 'issuerName', 'perpetual', 'issuedOn', 'validFrom', 'validUntil'],
  languages: ['languageName', 'abilityName', 'proficiencyCode', 'proficiencyText', 'validUntil'],
  skills: ['skillName', 'archiveProficiencyCode'],
}
function archiveFields(group: Group) {
  const keys = coreFields[group.key]
  return keys ? keys.flatMap(key => group.fields.find(field => field.key === key) ?? []) : group.fields
}

const pendingBirthInput = new WeakMap<ResumeEntry, string>()
export function fieldInput(row: ResumeEntry, field: ResumeField): Value {
  if (field.key === 'birthDate')
    return pendingBirthInput.get(row) ?? resumeBirthMonth(Number(row.birthYear), Number(row.birthMonth))
  if (field.key === 'archiveProficiencyCode') {
    return row.archiveProficiencyCode ?? [0, 1, 2, 2, 3, 3][Number(row.proficiencyCode)] ?? 0
  }
  if (field.key === 'proficiencyCode') return row.proficiencyCode ?? 0
  return row[field.key]
}

export function entries(profile: ResumeProfile, group: Group): ResumeEntry[] {
  const value = profile[group.key]
  if (Array.isArray(value)) return value as ResumeEntry[]
  return value ? [value as ResumeEntry] : []
}

export function visibleValue(value: Value) {
  return value !== null && value !== undefined && String(value).trim() !== ''
}

function workLabel(profile: ResumeProfile, index: number) {
  const work = profile.work?.[index]
  return [work?.companyName, work?.positionTitle].filter(Boolean).join(' / ') || `工作经历 ${index + 1}`
}

function fieldValue(profile: ResumeProfile, group: Group, row: ResumeEntry, field: ResumeField) {
  const value = fieldInput(row, field)
  if (field.key === 'workDurationYears')
    return resumeWorkYears(
      value as string | number,
      Number.isFinite(Number(row.totalWorkMonths)) && row.totalWorkMonths != null
        ? Number(row.totalWorkMonths)
        : null,
    )
  if (!visibleValue(value)) return ''
  if (group.key === 'contacts' && field.key === 'value') {
    if (row.contactType === 1) return maskPhone(String(value))
    if (row.contactType === 2) return maskEmail(String(value))
    return '已隐藏'
  }
  if (field.kind === 'association') return workLabel(profile, Number(value))
  if (field.kind === 'date') {
    const precision = row[field.key.replace('Date', 'Precision')]
    return String(value).slice(0, precision === 1 ? 4 : precision === 2 ? 7 : 10)
  }
  return field.options?.find(option => option[0] === value)?.[1] ?? String(value)
}

export function displayedResumeFields(profile: ResumeProfile) {
  return resumeProfileGroups.flatMap(group =>
    entries(profile, group).flatMap((row, index) =>
      group.fields.flatMap(field => {
        const source = sourceFields[field.key]
        const original = source && row[source]
        if (!visibleValue(row[field.key]) && !visibleValue(original)) return []
        return [
          {
            key: `${group.key}.${index}.${field.key}`,
            label: [
              group.title,
              group.defaults && entries(profile, group).length > 1 ? index + 1 : null,
              field.label,
            ]
              .filter(Boolean)
              .join(' / '),
            value: visibleValue(original) ? String(original) : fieldValue(profile, group, row, field),
            comparisonValue: visibleValue(original) ? original : row[field.key],
            privateContact: group.key === 'contacts' && field.key === 'value',
          },
        ]
      }),
    ),
  )
}

export function resumeDictionaryRows(profile: ResumeProfile) {
  return resumeProfileGroups.flatMap(group => {
    const fields = group.fields.filter(field => field.dictionary)
    if (!fields.length) return []
    const rows = entries(profile, group)
    return rows.flatMap((row, index) =>
      fields.flatMap(field => {
        const { sourceKey } = field.dictionary!
        const raw = sourceFields[sourceKey]
        const value = raw ? (row[raw] ?? row[sourceKey]) : row[sourceKey]
        const matched = visibleValue(row[field.key])
        if (!visibleValue(value) && !matched) return []
        const prefix = group.key === 'basic' ? group.key : `${group.key}.${index}`
        return [
          {
            key: `${prefix}.${field.key}`,
            sourceField: `${prefix}.${sourceKey}`,
            original: String(value ?? ''),
            matched,
          },
        ]
      }),
    )
  })
}

export function summarizeResumeDictionary(rows: ReturnType<typeof resumeDictionaryRows>) {
  if (rows.length) return { matched: rows.filter(item => item.matched).length, total: rows.length }
}

export function isResumeDictionaryField(path: string) {
  const [section, ...rest] = path.split('.')
  return Boolean(
    resumeProfileGroups
      .find(group => group.key === section)
      ?.fields.some(field => field.key === rest.at(-1) && field.dictionary),
  )
}

export function evidenceFieldLabel(path: string) {
  const [section, ...rest] = path.split('.')
  const group = resumeProfileGroups.find(item => item.key === section)
  const key = rest.at(-1)
  const label = group?.fields.find(item => item.key === key)?.label
  const ordinal = rest.length === 2 && /^\d+$/.test(rest[0]!) ? Number(rest[0]) + 1 : null
  return [group?.title, ordinal, label].filter(Boolean).join(' / ') || path
}

export function evidenceValueLabel(path: string, value: Value) {
  if (!visibleValue(value)) return ''
  const group = resumeProfileGroups.find(item => item.key === path.split('.')[0])
  const field = group?.fields.find(item => item.key === path.split('.').at(-1))
  return (
    field?.options?.find(option => option[0] === value)?.[1] ??
    (typeof value === 'boolean' ? (value ? '是' : '否') : String(value))
  )
}

export function resumeProfileIssue(profile: ResumeProfile) {
  for (const group of resumeProfileGroups) {
    for (const [index, row] of entries(profile, group).entries()) {
      for (const field of archiveFields(group)) {
        const value = fieldInput(row, field)
        if (field.required && !visibleValue(value))
          return `请填写${group.title}中的${field.label}（第 ${index + 1} 项）。`
        if (
          visibleValue(value) &&
          field.pattern &&
          !new RegExp(`^(?:${field.pattern})$`, 'i').test(String(value))
        ) {
          return `请核对${group.title}中的${field.label}格式。`
        }
      }
      if (group.key === 'links' && !row.fileId && !row.url) return '个人作品应填写文件 ID 或链接地址。'
      if (
        group.key === 'intents' &&
        visibleValue(row.salaryMin) &&
        visibleValue(row.salaryMax) &&
        Number(row.salaryMin) > Number(row.salaryMax)
      ) {
        return '求职意向中的薪资下限不能大于上限。'
      }
      if (group.key === 'basic' && visibleValue(row.birthDay)) {
        const [year, month, dayOfMonth] = [row.birthYear, row.birthMonth, row.birthDay].map(Number)
        const date = new Date(Date.UTC(year!, month! - 1, dayOfMonth!))
        if (
          date.getUTCFullYear() !== year ||
          date.getUTCMonth() + 1 !== month ||
          date.getUTCDate() !== dayOfMonth
        ) {
          return '请核对出生日期的年、月、日。'
        }
      }
      if (row.startDate && row.endDate) {
        const ending = String(row.endDate)
        const endingLength = row.endPrecision === 1 ? 4 : row.endPrecision === 2 ? 7 : 10
        if (String(row.startDate).slice(0, endingLength) > ending.slice(0, endingLength))
          return `请核对${group.title}的日期范围。`
      }
    }
  }
  if ((profile.intents || []).filter(item => item.isPrimary).length > 1) return '最多可设置一条主要意向。'
  return ''
}

export type ResumeCollection = Exclude<keyof ResumeProfile, 'basic' | 'evaluation'>
export const resumeGroup = (section: keyof ResumeProfile) =>
  resumeProfileGroups.find(group => group.key === section)!
const extraExperienceFields = [
  'industryName',
  'functionName',
  'companyName',
  'responsibilities',
  'coursework',
]
function displayFields(group: Group, experienceFacts?: boolean) {
  const core = archiveFields(group)
  if (!experienceFacts || !['education', 'work', 'projects'].includes(group.key)) return core
  return core.concat(
    group.fields.filter(field => extraExperienceFields.includes(field.key) && !core.includes(field)),
  )
}
export const editableResumeFields = (section: keyof ResumeProfile, experienceFacts?: boolean) =>
  displayFields(resumeGroup(section), experienceFacts).filter(field => !field.displayOnly)

export function resumeEntry(profile: ResumeProfile, section: keyof ResumeProfile, index = 0) {
  return entries(profile, resumeGroup(section))[index]
}

export function ensureResumeSingleton(profile: ResumeProfile, section: 'basic' | 'evaluation') {
  profile[section] ??= {}
}

export function canAppendResumeEntry(profile: ResumeProfile, section: ResumeCollection) {
  const group = resumeGroup(section)
  return Boolean(group.defaults) && entries(profile, group).length < (group.limit ?? 0)
}

export function appendResumeEntry(profile: ResumeProfile, section: ResumeCollection, entry: ResumeEntry) {
  if (!canAppendResumeEntry(profile, section)) return false
  if (!Array.isArray(profile[section])) Object.assign(profile, { [section]: [] })
  entries(profile, resumeGroup(section)).push({ ...entry })
  return true
}

export function removeResumeEntry(profile: ResumeProfile, section: ResumeCollection, index: number) {
  entries(profile, resumeGroup(section)).splice(index, 1)
  if (section !== 'work') return
  for (const project of profile.projects ?? []) {
    if (project.workIndex === index) project.workIndex = null
    else if (typeof project.workIndex === 'number' && project.workIndex > index) project.workIndex--
  }
}

export function resumeFieldVisible(row: ResumeEntry, field: ResumeField) {
  return (
    !(row.isOngoing && (field.key === 'endDate' || field.key === 'endPrecision')) &&
    (field.key !== 'workStartMonth' || Boolean(row.workStartYear))
  )
}

export function newResumeEntry(section: ResumeCollection) {
  return { ...resumeGroup(section).defaults }
}

export function hasResumeEntryContent(section: ResumeCollection, row: ResumeEntry) {
  const defaults = resumeGroup(section).defaults ?? {}
  return editableResumeFields(section).some(
    field => visibleValue(row[field.key]) && row[field.key] !== defaults[field.key],
  )
}

export function editableText(row: ResumeEntry, field: ResumeField) {
  const rawField = sourceFields[field.key]
  return String((rawField ? row[rawField] : null) ?? fieldInput(row, field) ?? '')
}
export const resumeFieldOptions = (profile: ResumeProfile, field: ResumeField): readonly Option[] =>
  field.kind === 'association'
    ? (profile.work || []).map((_, index) => [index, workLabel(profile, index)] as const)
    : field.options || []

export function updateResumeField(
  profile: ResumeProfile,
  row: ResumeEntry,
  field: ResumeField,
  value: string,
) {
  if (field.key === 'birthDate') {
    const normalized = value.trim()
    pendingBirthInput.set(row, normalized)
    if (!normalized || /^(?:19[0-9]{2}|20[0-9]{2}|2100)(?:0[1-9]|1[0-2])$/.test(normalized)) {
      const year = normalized ? Number(normalized.slice(0, 4)) : null
      const month = normalized ? Number(normalized.slice(4)) : null
      if (row.birthYear !== year || row.birthMonth !== month) row.birthDay = null
      row.birthYear = year
      row.birthMonth = month
    }
    return
  }
  if (field.kind === 'select' || field.kind === 'association') {
    row[field.key] =
      resumeFieldOptions(profile, field).find(option => String(option[0]) === value)?.[0] ?? null
  } else if (field.kind === 'number') {
    row[field.key] = value ? Number(value) : null
  } else {
    row[field.key] = value || null
  }
  const rawField = sourceFields[field.key]
  if (rawField) row[rawField] = null
  if (field.key === 'perpetual' && row.perpetual === 1) row.validUntil = null
  if (field.key === 'workStartYear' && !row.workStartYear) row.workStartMonth = null
  if (field.key === 'isOngoing' && row.isOngoing) {
    row.endDate = null
    row.endPrecision = null
  }
  if (['startDate', 'endDate', 'startPrecision', 'endPrecision'].includes(field.key)) {
    const start = field.key.startsWith('start')
    const dateKey = start ? 'startDate' : 'endDate'
    const precisionKey = start ? 'startPrecision' : 'endPrecision'
    const date = row[dateKey]
    if (!date && field.kind === 'date') row[precisionKey] = null
    if (typeof date === 'string') {
      const level = (row[precisionKey] ||= 3)
      row[dateKey] = level === 1 ? date.slice(0, 4) + '-01-01' : level === 2 ? date.slice(0, 7) + '-01' : date
    }
  }
}

export function readResumeSections(
  profile: ResumeProfile,
  settings: {
    includeArchiveFields?: boolean
    showAllSections?: boolean
    regionPaths?: Record<string, string>
    dictionaryLabels?: ResumeDetail['dictionaryLabels']
    unmatchedFields?: ReadonlySet<string>
    applicationHeaderIntentIndexes?: number[]
    experienceFacts?: boolean
  } = {},
): ResumeReadSection[] {
  return resumeProfileGroups.flatMap(section => {
    const dictionaryFields = section.fields.filter(field => field.dictionary)
    const recorded = entries(profile, section)
    const records = settings.includeArchiveFields && !section.defaults && !recorded.length ? [{}] : recorded
    const rows = records.flatMap((entry, index) => {
      if (section.key === 'intents' && settings.applicationHeaderIntentIndexes?.includes(index)) return []
      const standardNames = new Map(
        dictionaryFields.flatMap(field => {
          const { sourceKey, catalog } = field.dictionary!
          const reference = entry[field.key]
          const name =
            visibleValue(reference) &&
            (catalog === 'region'
              ? settings.regionPaths?.[String(reference)]
              : settings.dictionaryLabels?.[catalog]?.[String(reference)])
          return name ? [[sourceKey, name] as const] : []
        }),
      )
      const fields = displayFields(section, settings.experienceFacts).flatMap(field => {
        if (field.dictionary && !settings.includeArchiveFields) return []
        const raw = sourceFields[field.key]
        const original = String(
          (raw ? entry[raw] : null) ?? fieldValue(profile, section, entry, field),
        ).trim()
        const canonical = standardNames.get(field.key)
        const value = canonical || fieldValue(profile, section, entry, field) || original
        const path =
          section.key === 'basic' && ['currentLocation', 'ethnicity'].includes(field.key)
            ? `basic.${field.key}`
            : `${section.key}.${index}.${field.key}`
        return value || settings.includeArchiveFields
          ? [
              {
                key: field.key,
                path,
                label: field.label,
                value,
                long: field.kind === 'textarea',
                wrap: field.key === 'expectedCity' && Boolean(canonical),
                unmatched: settings.unmatchedFields?.has(path),
                original: value !== original ? original : undefined,
                mapping: Boolean(field.dictionary),
                locked: Boolean(field.displayOnly),
              },
            ]
          : []
      })
      if (!fields.length && section.key !== 'intents') return []
      return [
        {
          fields,
          recordIndex: index,
          intentIndex: section.key === 'intents' ? index : undefined,
          primaryIntent: section.key === 'intents' && entry.isPrimary === true,
          period: formatResumePeriod({
            startDate: fields.find(field => field.key === 'startDate')?.value,
            endDate: fields.find(field => field.key === 'endDate')?.value,
            isOngoing: entry.isOngoing === true,
          }),
          contact:
            section.key === 'contacts' && entry.value
              ? { contactType: Number(entry.contactType), value: String(entry.value) }
              : undefined,
          skillType: section.key === 'skills' ? Number(entry.skillType) : undefined,
        },
      ]
    })
    return rows.length || settings.showAllSections ? [{ key: section.key, title: section.title, rows }] : []
  })
}
