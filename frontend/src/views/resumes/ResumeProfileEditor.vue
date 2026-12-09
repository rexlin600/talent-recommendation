<script lang="ts">
import type { CatalogName } from '../../api/mappings'
import type { ResumeDetail, ResumeProfile } from '../../api/resumes'
import { maskEmail, maskPhone } from '../../domain/recruitment'
import { intentPreferences, resumeAvailabilityOptions, resumeBirthMonth, resumeWorkYears } from './resumePresentation'

type Value = string | number | boolean | null | undefined
type Entry = Record<string, Value>
type Option = readonly [string | number | boolean, string]
type Field = {
  key: string
  label: string
  kind?: 'text' | 'textarea' | 'number' | 'decimal' | 'date' | 'select' | 'association'
  options?: readonly Option[]
  maxLength?: number
  min?: number
  max?: number
  required?: boolean
  displayOnly?: boolean
  pattern?: string
  placeholder?: string
  dictionary?: { sourceKey: string; catalog: CatalogName }
}
type Group = { key: keyof ResumeProfile; title: string; fields: Field[]; defaults?: Entry; limit?: number }

const text = (key: string, label: string, maxLength = 192, required = false): Field => ({ key, label, maxLength, required })
const id = (key: string, label: string, sourceKey: string, catalog: CatalogName): Field =>
  ({ ...text(key, label, 19), pattern: '[1-9][0-9]{0,18}', dictionary: { sourceKey, catalog } })
const code = (key: string, label: string, sourceKey: string, catalog: CatalogName, length: number, pattern?: string): Field =>
  ({ ...text(key, label, length), dictionary: { sourceKey, catalog }, pattern })
const notes = (key: string, label: string, maxLength = 16000): Field => ({ key, label, kind: 'textarea', maxLength })
const num = (key: string, label: string, min: number, max: number): Field => ({ key, label, kind: 'number', min, max })
const day = (key: string, label: string): Field => ({ key, label, kind: 'date' })
const select = (key: string, label: string, options: readonly Option[], required = false): Field => ({ key, label, kind: 'select', options, required })
const choice = (...labels: string[]): Option[] => labels.map((label, index) => [index + 1, label] as const)
const precision = choice('年', '月', '日')
const proficiency: Option[] = [[0, '未知'], ...choice('了解', '掌握', '熟练', '精通', '专家')]
const dates = [
  select('isOngoing', '进行状态', [[true, '至今'], [false, '已结束']]),
  day('startDate', '开始日期'), select('startPrecision', '开始精度', precision),
  day('endDate', '结束日期'), select('endPrecision', '结束精度', precision),
]
const sourceFields: Record<string, string> = {
  ethnicity: 'ethnicityRaw',
  currentLocation: 'currentLocationRaw',
  expectedCity: 'expectedCityRaw',
}
const experienceDictionary = [
  id('companyId', '标准公司编号', 'companyName', 'company'),
  code('positionConceptCode', '标准岗位编码', 'positionTitle', 'position', 8, 'ZW[0-9]{6}'),
  code('industryConceptCode', '标准行业编码', 'industryName', 'industry', 8, 'HY[0-9]{6}'),
  code('functionConceptCode', '标准职能编码', 'functionName', 'function', 8, '[0-9A-Z]{8}'),
]

export const resumeProfileGroups: Group[] = [
  { key: 'basic', title: '基本信息', fields: [
    text('name', '姓名', 128), select('genderCode', '性别', choice('男', '女', '未知')),
    { ...text('birthDate', '出生日期', 6), pattern: '(19[0-9]{2}|20[0-9]{2}|2100)(0[1-9]|1[0-2])', placeholder: 'yyyyMM' },
    { key: 'workDurationYears', label: '工作年限（年）', kind: 'decimal', maxLength: 5, pattern: '(?:[0-9]{1,2}(?:\\.[0-9])?|100(?:\\.0)?)', placeholder: '例如 10.5' },
    num('birthYear', '出生年份', 1900, 2100), num('birthMonth', '出生月份', 1, 12), num('birthDay', '出生日期（日）', 1, 31),
    text('ethnicity', '民族', 64), { ...code('ethnicityCode', '民族标准编码', 'ethnicity', 'ethnicity', 2), displayOnly: true },
    text('nativePlace', '籍贯', 128), text('politicalStatus', '政治面貌', 64),
    { ...text('currentLocation', '所在地', 128), placeholder: '例如 四川省/成都市/双流区' },
    code('currentCityCode', '所在地行政区划代码', 'currentLocation', 'region', 12, '[0-9]{1,12}'),
    text('sourceLocationNote', '地点原文（用途待核对）', 128), num('workStartYear', '首次工作年份', 1900, 2100),
    num('workStartMonth', '首次工作月份', 1, 12),
  ] },
  { key: 'contacts', title: '联系方式', defaults: { contactType: 1, value: '' }, limit: 30, fields: [
    select('contactType', '联系方式类型', choice('手机', '邮箱', '微信'), true), text('value', '联系方式', 320, true),
  ] },
  { key: 'education', title: '教育经历', defaults: {}, limit: 100, fields: [
    text('schoolName', '院校'), text('majorName', '专业'), text('degreeName', '学位', 80),
    select('educationLevel', '学历', choice('高中及以下', '大专', '本科', '硕士', '博士', '其他')),
    select('isFullTime', '学习方式', [[true, '全日制'], [false, '非全日制']]),
    select('isUnifiedAdmission', '招生方式', [[true, '统招'], [false, '非统招']]),
    ...dates, id('schoolId', '标准院校编号', 'schoolName', 'school'), code('majorConceptCode', '标准专业编码', 'majorName', 'major', 8),
    notes('coursework', '主修课程'), notes('activityDescription', '学习与校园经历'),
  ] },
  { key: 'work', title: '工作经历', defaults: {}, limit: 100, fields: [
    text('companyName', '公司'), text('positionTitle', '任职岗位'), text('roleName', '角色'),
    text('industryName', '行业', 128), text('functionName', '职能', 128), text('departmentName', '部门', 128), text('workCity', '工作城市', 128),
    select('employmentType', '雇佣类型', choice('全职', '兼职', '实习', '外包或派遣', '自由职业')),
    num('teamSize', '团队规模', 0, 4294967295), ...dates, ...experienceDictionary,
    notes('responsibilities', '工作职责'), notes('workContent', '工作内容'), notes('workAchievements', '工作成果'),
  ] },
  { key: 'projects', title: '项目经历', defaults: {}, limit: 100, fields: [
    text('projectName', '项目名称'), { key: 'workIndex', label: '关联工作经历', kind: 'association' },
    text('companyName', '项目公司'), text('positionTitle', '岗位'), text('roleName', '角色'),
    text('industryName', '行业', 128), text('functionName', '职能', 128), ...dates, ...experienceDictionary,
    notes('responsibilities', '项目职责'), notes('projectContent', '项目内容'), notes('projectAchievements', '项目成果'), notes('techStack', '技术栈'),
  ] },
  { key: 'intents', title: '求职意向', defaults: { isPrimary: false }, limit: 30, fields: [
    text('expectedTitle', '期望岗位'), text('expectedCity', '期望城市', 128),
    code('expectedCityCode', '期望城市行政区划代码', 'expectedCity', 'region', 6, '[0-9]{6}'),
    text('expectedIndustry', '期望行业', 128), text('expectedFunction', '期望职能', 128),
    code('expectedPositionConceptCode', '标准岗位编码', 'expectedTitle', 'position', 8, 'ZW[0-9]{6}'),
    code('expectedIndustryConceptCode', '标准行业编码', 'expectedIndustry', 'industry', 8, 'HY[0-9]{6}'),
    code('expectedFunctionConceptCode', '标准职能编码', 'expectedFunction', 'function', 8, '[0-9A-Z]{8}'),
    select('expectedJobType', '工作性质', choice('全职', '兼职', '实习', '不限')),
    select('isPrimary', '主要意向', [[true, '是'], [false, '否']], true),
    select('preference', '意向偏好', intentPreferences),
    text('salaryText', '期望薪资原文', 128),
    { key: 'salaryMin', label: '薪资下限', kind: 'decimal', maxLength: 13 },
    { key: 'salaryMax', label: '薪资上限', kind: 'decimal', maxLength: 13 },
    { ...text('salaryCurrency', '币种代码', 3), pattern: '[A-Z]{3}' },
    select('salaryPeriod', '周期', choice('按月', '按年', '按日', '按小时')),
    num('salaryMonths', '年薪月数', 1, 255), select('noticePeriodDays', '到岗时间', resumeAvailabilityOptions),
    day('availableOn', '最早到岗日期'), day('reportedOn', '意向披露日期'),
    select('nightShiftAcceptance', '接受夜班', [[true, '接受'], [false, '不接受']]),
    select('rotatingShiftAcceptance', '接受轮班', [[true, '接受'], [false, '不接受']]),
    select('travelAcceptance', '接受出差', [[true, '接受'], [false, '不接受']]),
    select('onSiteAssignmentAcceptance', '接受驻场', [[true, '接受'], [false, '不接受']]),
    num('maxTravelDaysPerMonth', '每月最多出差天数', 0, 31),
    text('workArrangement', '工作安排原文', 128), notes('preferenceNote', '限制与偏好原文', 500),
  ] },
  { key: 'skills', title: '技能与经验', defaults: { skillType: 1, skillName: '', proficiencyCode: 0, archiveProficiencyCode: 0 }, limit: 150, fields: [
    text('skillName', '技能或工具名称', 192, true), select('skillType', '类型', choice('专业技能', '工具'), true),
    select('archiveProficiencyCode', '熟练度', [[0, '未知'], ...choice('了解', '熟悉', '精通')], true),
    { key: 'yearsOfExperience', label: '使用年限', kind: 'decimal', maxLength: 5 }, day('lastUsedDate', '最近使用日期'), code('conceptCode', '标准技能编码', 'skillName', 'skill', 64),
  ] },
  { key: 'languages', title: '语言能力', defaults: { languageName: '', proficiencyCode: 0 }, limit: 100, fields: [
    text('languageName', '语言名称', 96, true), text('abilityName', '语言能力', 64), select('proficiencyCode', '熟练度', proficiency, true),
    text('proficiencyText', '等级或成绩原文', 64), day('validUntil', '到期日期'), code('conceptCode', '标准语言编码', 'languageName', 'language', 64),
  ] },
  { key: 'certificates', title: '证书', defaults: { certificateName: '', perpetual: 0 }, limit: 100, fields: [
    text('certificateName', '证书名称', 192, true), text('issuerName', '颁发机构'), select('perpetual', '有效期', [[0, '非长期'], [1, '长期']], true), day('issuedOn', '获得日期'),
    day('validFrom', '有效期起始'), day('validUntil', '有效期截止'), id('certificateId', '标准证书编号', 'certificateName', 'certificate'),
    text('credentialScope', '证照范围原文', 128), text('validityNote', '有效期说明原文', 128),
  ] },
  { key: 'awards', title: '奖项', defaults: { awardName: '', perpetual: 0 }, limit: 100, fields: [
    text('awardName', '奖项名称', 192, true), text('issuerName', '颁发机构'), select('perpetual', '有效期', [[0, '非长期'], [1, '长期']], true), day('awardedOn', '获得日期'),
    day('validFrom', '有效期起始'), day('validUntil', '有效期截止'), notes('description', '说明', 1000),
  ] },
  { key: 'evaluation', title: '自我评价', fields: [notes('summary', '自我评价'), notes('strengths', '优点'), notes('weaknesses', '缺点'), notes('specialties', '特长'), notes('hobbies', '兴趣爱好')] },
  { key: 'links', title: '个人作品', defaults: { linkType: 1 }, limit: 100, fields: [
    select('linkType', '作品类型', choice('个人主页', 'GitHub', '作品集', '论文或专利', '其他'), true),
    text('title', '标题'), text('fileId', '文件 ID', 128), text('fileName', '文件名称', 256), { ...text('url', '链接地址', 1024), pattern: 'https?://[^\\s]+' },
  ] },
]

// Keep source-field definitions for evidence and dictionary review. Only the
// business archive fields are offered in the résumé detail and inline editor.
const coreFields: Partial<Record<keyof ResumeProfile, readonly string[]>> = {
  basic: ['name', 'genderCode', 'ethnicity', 'birthDate', 'currentLocation', 'workDurationYears', 'nativePlace', 'politicalStatus'],
  evaluation: ['summary'],
  intents: ['expectedIndustry', 'expectedTitle', 'expectedCity', 'salaryText', 'salaryMin', 'salaryMax', 'salaryCurrency', 'salaryPeriod', 'salaryMonths', 'noticePeriodDays'],
  education: ['startDate', 'startPrecision', 'endDate', 'endPrecision', 'isOngoing', 'schoolName', 'majorName', 'degreeName', 'educationLevel', 'isFullTime', 'isUnifiedAdmission', 'activityDescription'],
  work: ['startDate', 'startPrecision', 'endDate', 'endPrecision', 'isOngoing', 'companyName', 'departmentName', 'positionTitle', 'roleName', 'teamSize', 'employmentType', 'workCity', 'responsibilities', 'workContent', 'workAchievements'],
  projects: ['startDate', 'startPrecision', 'endDate', 'endPrecision', 'isOngoing', 'projectName', 'positionTitle', 'roleName', 'techStack', 'projectContent', 'projectAchievements'],
  awards: ['awardName', 'issuerName', 'perpetual', 'awardedOn', 'validFrom', 'validUntil'],
  certificates: ['certificateName', 'issuerName', 'perpetual', 'issuedOn', 'validFrom', 'validUntil'],
  languages: [],
  skills: ['skillName', 'archiveProficiencyCode'],
}
function archiveFields(group: Group) {
  const keys = coreFields[group.key]
  return keys ? keys.flatMap(key => group.fields.find(field => field.key === key) ?? []) : group.fields
}

const pendingBirthInput = new WeakMap<Entry, string>()
function fieldInput(row: Entry, field: Field): Value {
  if (field.key === 'birthDate') return pendingBirthInput.get(row) ?? resumeBirthMonth(Number(row.birthYear), Number(row.birthMonth))
  if (field.key === 'archiveProficiencyCode') {
    return row.archiveProficiencyCode ?? [0, 1, 2, 2, 3, 3][Number(row.proficiencyCode)] ?? 0
  }
  return row[field.key]
}

function entries(profile: ResumeProfile, group: Group): Entry[] {
  const value = profile[group.key]
  if (Array.isArray(value)) return value as Entry[]
  return value ? [value as Entry] : []
}

function visibleValue(value: Value) {
  return value !== null && value !== undefined && String(value).trim() !== ''
}

function workLabel(profile: ResumeProfile, index: number) {
  const work = profile.work?.[index]
  return [work?.companyName, work?.positionTitle].filter(Boolean).join(' / ') || `工作经历 ${index + 1}`
}

function fieldValue(profile: ResumeProfile, group: Group, row: Entry, field: Field) {
  const value = fieldInput(row, field)
  if (field.key === 'workDurationYears') return resumeWorkYears(value as string | number, Number.isFinite(Number(row.totalWorkMonths)) && row.totalWorkMonths != null ? Number(row.totalWorkMonths) : null)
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
  return resumeProfileGroups.flatMap(group => entries(profile, group).flatMap((row, index) =>
    group.fields.flatMap(field => {
      const source = sourceFields[field.key]
      const original = source && row[source]
      if (!visibleValue(row[field.key]) && !visibleValue(original)) return []
      return [{
        key: `${group.key}.${index}.${field.key}`,
        label: [group.title, group.defaults && entries(profile, group).length > 1 ? index + 1 : null, field.label].filter(Boolean).join(' / '),
        value: visibleValue(original) ? String(original) : fieldValue(profile, group, row, field),
        comparisonValue: visibleValue(original) ? original : row[field.key],
        privateContact: group.key === 'contacts' && field.key === 'value',
      }]
    }),
  ))
}

export function resumeDictionaryRows(profile: ResumeProfile) {
  return resumeProfileGroups.flatMap(group => {
    const fields = group.fields.filter(field => field.dictionary)
    if (!fields.length) return []
    const rows = entries(profile, group)
    return rows.flatMap((row, index) => fields.flatMap(field => {
      const { sourceKey, catalog } = field.dictionary!
      const raw = sourceFields[sourceKey]
      const value = raw ? row[raw] ?? row[sourceKey] : row[sourceKey]
      const matched = visibleValue(row[field.key])
      if (!visibleValue(value) && !matched) return []
      const prefix = group.key === 'basic' ? group.key : `${group.key}.${index}`
      return [{
        key: `${prefix}.${field.key}`,
        sourceField: `${prefix}.${sourceKey}`,
        original: String(value ?? ''),
        matched,
      }]
    }))
  })
}

export function summarizeResumeDictionary(rows: ReturnType<typeof resumeDictionaryRows>) {
  if (rows.length) return { matched: rows.filter(item => item.matched).length, total: rows.length }
}

export function isResumeDictionaryField(path: string) {
  const [section, ...rest] = path.split('.')
  return Boolean(resumeProfileGroups.find(group => group.key === section)?.fields
    .some(field => field.key === rest.at(-1) && field.dictionary))
}

export function evidenceFieldLabel(path: string) {
  const [section, ...rest] = path.split('.')
  const group = resumeProfileGroups.find(item => item.key === section)
  const key = rest.at(-1)
  const label = group?.fields.find(item => item.key === key)?.label
  const ordinal = rest.length === 2 && /^\d+$/.test(rest[0]!) ? Number(rest[0]) + 1 : null
  return [group?.title, ordinal, label].filter(Boolean).join(' / ') || path
}

export function resumeProfileIssue(profile: ResumeProfile) {
  for (const group of resumeProfileGroups) {
    for (const [index, row] of entries(profile, group).entries()) {
      for (const field of archiveFields(group)) {
        const value = fieldInput(row, field)
        if (field.required && !visibleValue(value)) return `请填写${group.title}中的${field.label}（第 ${index + 1} 项）。`
        if (visibleValue(value) && field.pattern && !new RegExp(`^(?:${field.pattern})$`, 'i').test(String(value))) {
          return `请核对${group.title}中的${field.label}格式。`
        }
      }
      if (group.key === 'links' && !row.fileId && !row.url) return '个人作品应填写文件 ID 或链接地址。'
      if (group.key === 'intents' && visibleValue(row.salaryMin) && visibleValue(row.salaryMax) && Number(row.salaryMin) > Number(row.salaryMax)) {
        return '求职意向中的薪资下限不能大于上限。'
      }
      if (group.key === 'basic' && visibleValue(row.birthDay)) {
        const [year, month, dayOfMonth] = [row.birthYear, row.birthMonth, row.birthDay].map(Number)
        const date = new Date(Date.UTC(year!, month! - 1, dayOfMonth!))
        if (date.getUTCFullYear() !== year || date.getUTCMonth() + 1 !== month || date.getUTCDate() !== dayOfMonth) {
          return '请核对出生日期的年、月、日。'
        }
      }
      if (row.startDate && row.endDate) {
        const ending = String(row.endDate)
        const endingLength = row.endPrecision === 1 ? 4 : row.endPrecision === 2 ? 7 : 10
        if (String(row.startDate).slice(0, endingLength) > ending.slice(0, endingLength)) return `请核对${group.title}的日期范围。`
      }
    }
  }
  if ((profile.intents || []).filter(item => item.isPrimary).length > 1) return '最多可设置一条主要意向。'
  return ''
}
</script>

<script setup lang="ts">
import { computed, ref, watch } from 'vue'
import ResumeReadProfile from './ResumeReadProfile.vue'
import { formatResumePeriod, resumeChapterForSection, resumeProfileChapters, type ResumeReadSection } from './resumePresentation'

const model = defineModel<ResumeProfile>({ required: true })
const props = defineProps<{
  readonly?: boolean; initialGroup?: keyof ResumeProfile; showAllSections?: boolean; inline?: boolean; editingChapter?: string; includeArchiveFields?: boolean
  regionPaths?: Record<string, string>
  dictionaryLabels?: ResumeDetail['dictionaryLabels']
  unmatchedFields?: ReadonlySet<string>
  applicationHeaderIntentIndexes?: number[]
}>()
const selected = ref<keyof ResumeProfile>(props.initialGroup || 'basic')
watch(() => props.initialGroup, group => { if (group) selected.value = group })

const group = computed(() => resumeProfileGroups.find(item => item.key === selected.value)!)
const chapter = computed(() => resumeChapterForSection(selected.value)!)
const editingSections = computed(() => chapter.value.sections.map(key => resumeProfileGroups.find(item => item.key === key)!))
const populated = computed<ResumeReadSection[]>(() => resumeProfileGroups.flatMap(section => {
  const dictionaryFields = section.fields.filter(field => field.dictionary)
  const recorded = entries(model.value, section)
  const records = props.includeArchiveFields && !section.defaults && !recorded.length ? [{}] : recorded
  const rows = records.flatMap((entry, index) => {
    if (section.key === 'intents' && props.applicationHeaderIntentIndexes?.includes(index)) return []
    const standardNames = new Map(dictionaryFields.flatMap(field => {
      const { sourceKey, catalog } = field.dictionary!
      const reference = entry[field.key]
      const name = visibleValue(reference) && (catalog === 'region'
        ? props.regionPaths?.[String(reference)] : props.dictionaryLabels?.[catalog]?.[String(reference)])
      return name ? [[sourceKey, name] as const] : []
    }))
    const fields = archiveFields(section).flatMap(field => {
      if (field.dictionary && !props.includeArchiveFields) return []
      const raw = sourceFields[field.key]
      const original = String((raw ? entry[raw] : null) ?? fieldValue(model.value, section, entry, field)).trim()
      const canonical = standardNames.get(field.key)
      const value = canonical || fieldValue(model.value, section, entry, field) || original
      const path = section.key === 'basic' && ['currentLocation', 'ethnicity'].includes(field.key)
        ? `basic.${field.key}` : `${section.key}.${index}.${field.key}`
      return value || props.includeArchiveFields ? [{
        key: field.key, path, label: field.label,
        value, long: field.kind === 'textarea', wrap: field.key === 'expectedCity' && Boolean(canonical),
        unmatched: props.unmatchedFields?.has(path),
        original: value !== original ? original : undefined,
        mapping: Boolean(field.dictionary), locked: Boolean(field.displayOnly),
      }] : []
    })
    if (!fields.length && section.key !== 'intents') return []
    return [{
      fields,
      intentIndex: section.key === 'intents' ? index : undefined,
      primaryIntent: section.key === 'intents' && entry.isPrimary === true,
      period: formatResumePeriod({
        startDate: fields.find(field => field.key === 'startDate')?.value,
        endDate: fields.find(field => field.key === 'endDate')?.value,
        isOngoing: entry.isOngoing === true,
      }),
      contact: section.key === 'contacts' && entry.value ? { contactType: Number(entry.contactType), value: String(entry.value) } : undefined,
      skillType: section.key === 'skills' ? Number(entry.skillType) : undefined,
    }]
  })
  return rows.length || props.showAllSections ? [{ key: section.key, title: section.title, rows }] : []
}))

const working = computed(() => entries(model.value, group.value))
function editableText(row: Entry, field: Field) {
  const rawField = sourceFields[field.key]
  return String((rawField ? row[rawField] : null) ?? fieldInput(row, field) ?? '')
}
const options = (field: Field): readonly Option[] => field.kind === 'association'
  ? (model.value.work || []).map((_, index) => [index, workLabel(model.value, index)] as const)
  : field.options || []

function update(row: Entry, field: Field, value: string) {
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
    row[field.key] = options(field).find(option => String(option[0]) === value)?.[0] ?? null
  } else if (field.kind === 'number') {
    row[field.key] = value ? Number(value) : null
  } else {
    row[field.key] = value || null
  }
  const rawField = sourceFields[field.key]
  if (rawField) row[rawField] = null
  if (field.key === 'perpetual' && row.perpetual === 1) row.validUntil = null
  if (field.key === 'currentLocation') row.currentLocation = value.trim().replace(/\s*[／/]\s*/g, '/') || null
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
      const level = row[precisionKey] ||= 3
      row[dateKey] = level === 1 ? date.slice(0, 4) + '-01-01' : level === 2 ? date.slice(0, 7) + '-01' : date
    }
  }
}

function add() {
  const section = group.value
  if (!section.defaults || working.value.length >= (section.limit || 0)) return
  if (!Array.isArray(model.value[section.key])) Object.assign(model.value, { [section.key]: [] })
  working.value.push({ ...section.defaults })
}

function remove(index: number) {
  working.value.splice(index, 1)
  if (group.value.key === 'work') {
    for (const project of model.value.projects || []) {
      if (project.workIndex === index) project.workIndex = null
      else if (typeof project.workIndex === 'number' && project.workIndex > index) project.workIndex--
    }
  }
}

watch(group, item => {
  if (!props.readonly && !item.defaults && !model.value[item.key]) Object.assign(model.value, { [item.key]: {} })
}, { immediate: true })
</script>

<template>
  <ResumeReadProfile v-if="readonly" :sections="populated" :directory="showAllSections" :editing-chapter="editingChapter" :all-fields="includeArchiveFields">
    <template v-if="$slots.identity" #identity><slot name="identity" /></template>
    <template v-if="$slots['chapter-action']" #chapter-action="{ chapter }"><slot name="chapter-action" :chapter="chapter" /></template>
    <template v-if="$slots['chapter-editor']" #chapter-editor="{ chapter }"><slot name="chapter-editor" :chapter="chapter" /></template>
  </ResumeReadProfile>
  <div v-else class="resume-editor" :class="inline ? 'resume-editor-inline' : 'profile-overview'">
    <nav v-if="!inline" class="section-directory" aria-label="档案编辑分类">
      <button v-for="item in resumeProfileChapters" :key="item.key" type="button"
        :aria-current="chapter.key === item.key ? 'location' : undefined" @click="selected = item.sections[0]">
        {{ item.title }}
      </button>
    </nav>
    <section class="profile-sections" :class="{ 'detail-section': !inline }">
      <div class="detail-section-heading"><h3>{{ group.title }}</h3>
        <button v-if="group.defaults" type="button" class="register-button" :disabled="working.length >= (group.limit || 0)" @click="add">添加{{ group.title }}</button>
      </div>
      <div v-if="editingSections.length > 1" class="edit-subsections" role="group" :aria-label="chapter.title + '小节'">
        <button v-for="item in editingSections" :key="item.key" type="button" class="register-button"
          :aria-pressed="selected === item.key" @click="selected = item.key">{{ item.title }}</button>
      </div>
      <p v-if="!working.length" class="secondary">暂无{{ group.title }}，可按原件添加。</p>
      <fieldset v-for="(row, index) in working" :key="index" class="form-fieldset profile-edit-row">
        <legend v-if="group.defaults">{{ group.title }} {{ index + 1 }}</legend>
        <div v-if="group.defaults" class="profile-row-actions">
          <button type="button" class="text-button" :aria-label="`移除${group.title} ${index + 1}`" @click="remove(index)">移除</button>
        </div>
        <div class="form-grid">
          <label v-for="field in archiveFields(group).filter(item => !item.displayOnly)" v-show="!(row.isOngoing && (field.key === 'endDate' || field.key === 'endPrecision')) && (field.key !== 'workStartMonth' || row.workStartYear)"
            :key="field.key" class="form-field" :class="{ 'full-field': field.kind === 'textarea' }">
            <span>{{ field.label }}{{ field.required ? ' *' : '' }}</span>
            <select v-if="field.kind === 'select' || field.kind === 'association'" :value="String(fieldInput(row, field) ?? '')" :required="field.required"
              @change="update(row, field, ($event.target as HTMLSelectElement).value)">
              <option v-if="!field.required" value="">{{ field.kind === 'association' ? '未关联' : '未披露' }}</option>
              <option v-if="field.key === 'noticePeriodDays' && visibleValue(row.noticePeriodDays) && !options(field).some(option => option[0] === row.noticePeriodDays)" :value="String(row.noticePeriodDays)">
                {{ row.noticePeriodDays }} 天（原有记录）
              </option>
              <option v-for="option in options(field)" :key="String(option[0])" :value="String(option[0])">{{ option[1] }}</option>
            </select>
            <textarea v-else-if="field.kind === 'textarea'" rows="3" :value="String(row[field.key] ?? '')" :maxlength="field.maxLength"
              @input="update(row, field, ($event.target as HTMLTextAreaElement).value)" />
            <input v-else :type="field.kind === 'date' ? 'date' : field.kind === 'number' ? 'number' : 'text'"
              :inputmode="field.kind === 'decimal' ? 'decimal' : undefined" :value="editableText(row, field)"
              :min="field.min" :max="field.max" :placeholder="field.placeholder" :maxlength="field.maxLength" :required="field.required" :pattern="field.pattern"
              @input="update(row, field, ($event.target as HTMLInputElement).value)">
          </label>
        </div>
      </fieldset>
    </section>
  </div>
</template>

<style scoped>
.resume-editor-inline { min-width: 0; }
.resume-editor-inline .profile-sections { display: grid; min-width: 0; gap: 6px; padding: 0; }
.profile-edit-row { border-block-start: 1px solid var(--soft-rule); padding-block-start: 6px; }
.profile-edit-row legend { font-size: var(--font-size-meta); color: var(--quiet); padding-inline: 0 6px; }
.profile-row-actions { display: flex; justify-content: end; }
.edit-subsections { display: flex; flex-wrap: wrap; gap: 4px; }
.edit-subsections button { min-height: 26px; }
.edit-subsections button[aria-pressed='true'] { color: var(--accent); background: var(--accent-soft); border-color: currentColor; }
.resume-editor .section-directory { max-height: calc(100dvh - 125px); overflow: auto; }
@container (max-width: 560px) {
  .resume-editor .section-directory {
    grid-column: 1 / -1;
    grid-row: 1;
    position: static;
    display: flex;
    flex-wrap: nowrap;
    overflow: auto;
  }
  .resume-editor .section-directory button { flex: none; }
  .resume-editor .profile-sections { grid-column: 1 / -1; grid-row: 2; }
}
</style>
