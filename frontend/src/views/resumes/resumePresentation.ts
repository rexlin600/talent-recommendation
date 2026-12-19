import {
  resumeStatusLabels,
  type ResumeDetail,
  type ResumeItem,
  type ResumeProfile,
  type ResumeStatus,
} from '../../api/resumes'
import { resumeCredentialSections, resumeSkillSections } from './resumeTagFields'

type ResumeSection = keyof ResumeProfile

export const pendingIdentityLabel = '待核实身份'
export const linkedTalentLabel = '已关联人才'

export function resumeStatusLabel(status: ResumeStatus, pending: boolean) {
  if (status === 3) return pending ? pendingIdentityLabel : linkedTalentLabel
  return resumeStatusLabels[status]
}

export const resumeProfileChapters = [
  { key: 'basic', title: '基本信息', sections: ['basic', 'contacts'] },
  { key: 'intents', title: '求职意向', sections: ['intents'] },
  { key: 'education', title: '教育经历', sections: ['education'] },
  { key: 'work', title: '工作经历', sections: ['work'] },
  { key: 'projects', title: '项目经历', sections: ['projects'] },
  { key: 'credentials', title: '奖项与证书', sections: resumeCredentialSections },
  { key: 'skills', title: '技能与经验', sections: resumeSkillSections },
  { key: 'links', title: '个人作品', sections: ['links'] },
  { key: 'evaluation', title: '个人评价', sections: ['evaluation'] },
] as const satisfies ReadonlyArray<{ key: string; title: string; sections: readonly ResumeSection[] }>

export type ResumeChapterKey = (typeof resumeProfileChapters)[number]['key']
export const resumeChapterForSection = (section: string) =>
  resumeProfileChapters.find(chapter => chapter.sections.some(key => key === section))

export { focusReaderTarget as focusResumeTarget } from '../../components/management/useReaderDirectory'

type Period = {
  startDate?: string | null
  endDate?: string | null
  startPrecision?: number | null
  endPrecision?: number | null
  isOngoing?: boolean | null
}

export function resumeEducationLabel(code?: number | null) {
  return ['', '高中及以下', '大专', '本科', '硕士', '博士', '其他'][code ?? 0] ?? ''
}

export const resumeAvailabilityOptions = [
  [0, '随时'],
  [7, '一周内'],
  [14, '两周内'],
  [30, '一月内'],
  [60, '两月内'],
  [90, '三月内'],
  [180, '半年内'],
] as const
export function resumeNoticeLabel(days: number | string | null | undefined) {
  if (days == null || days === '') return ''
  return resumeAvailabilityOptions.find(([value]) => value === Number(days))?.[1] || `${days} 天`
}

export function resumeGenderLabel(code?: number | null) {
  return ['', '男', '女', '未知'][code ?? 3] ?? '未知'
}

export function resumeConstructionPathLabel(
  path: ResumeItem['talentConstructionPath'],
  outcome?: ResumeItem['talentOutcome'],
) {
  switch (path) {
    case 'auto_new':
      return '自动新建人才'
    case 'secondary_confirmation':
      return '自动关联人才'
    case 'manual_review':
      return outcome === 'new' ? '手动新建人才' : '手动关联人才'
    default:
      return ''
  }
}

export function resumeLocationLabel(location?: string | null) {
  return (location || '')
    .replace(
      /\s*[（(]\s*住址距工作地[^()（）]*[）)]\s*$|\s+住址距工作地\s*[\d.]+\s*(?:km|公里|米)[）)]?\s*$/i,
      '',
    )
    .trim()
}

export function resumeSummaryAge(row: Pick<ResumeDetail, 'age'>) {
  return row.age
}

export function formatResumeFileSize(bytes: number) {
  if (bytes < 1024) return bytes + ' B'
  const unit = bytes < 1024 * 1024 ? 1024 : 1024 * 1024
  return (
    new Intl.NumberFormat('zh-CN', { maximumFractionDigits: 1 }).format(bytes / unit) +
    (unit === 1024 ? ' KiB' : ' MiB')
  )
}

export function formatWorkDuration(totalMonths: number) {
  const years = Math.floor(totalMonths / 12)
  const months = totalMonths % 12
  if (!months) return `${years} 年`
  return years ? `${years} 年 ${months} 个月` : `${months} 个月`
}

export function resumeWorkYears(value?: string | number | null, months?: number | null) {
  const years = value == null ? (months == null ? undefined : months / 12) : Number(value)
  if (years === undefined || !Number.isFinite(years) || years < 0) return ''
  return (Math.round(years * 10) / 10).toFixed(1) + '年'
}

export function resumeBirthMonth(year?: number | null, month?: number | null) {
  if (!year) return ''
  // Do not fill in a month for historical resumes that only disclosed a year.
  return month ? `${year}${String(month).padStart(2, '0')}` : ''
}

export function resumeSummaryWorkDuration(
  row: Pick<ResumeDetail, 'workDurationYears' | 'workDurationMonths'>,
) {
  return resumeWorkYears(row.workDurationYears, row.workDurationMonths) || '-'
}

export function formatResumePeriod(item: Period, mode: 'detail' | 'list' = 'detail') {
  const format = (value?: string | null, precision?: number | null) => {
    const date = value?.slice(0, precision === 1 ? 4 : mode === 'list' || precision === 2 ? 7 : 10) ?? ''
    return mode === 'list' ? date.replaceAll('-', '.') : date
  }
  const start = format(item.startDate, item.startPrecision)
  const end = item.isOngoing ? '至今' : format(item.endDate, item.endPrecision)
  if (start && end) return start + (mode === 'list' ? ' - ' : ' — ') + end
  if (start) return start + ' 起'
  return end && !item.isOngoing ? '截至 ' + end : end
}

// A parser can map one paragraph to both 职责 and 工作内容. Keep both
// editable values, but show an identical paragraph just once in the reader.
export function distinctDescriptions<T extends { long: boolean; value: string }>(fields: T[]) {
  const seen = new Set<string>()
  return fields.filter(field => {
    if (!field.long) return true
    const text = field.value.trim().replace(/\s+/g, ' ')
    if (seen.has(text)) return false
    seen.add(text)
    return true
  })
}

export type ResumeReadField = {
  key: string
  path: string
  label: string
  value: string
  long: boolean
  original?: string
  wrap?: boolean
  unmatched?: boolean
  mapping?: boolean
  locked?: boolean
}
export const intentPreferences = [
  ['preferred', '优先考虑'],
  ['acceptable', '可以接受'],
  ['excluded', '明确排除'],
  ['unspecified', '尚未明确'],
] as const

export function intentPreferenceLabel(value?: string | null) {
  return intentPreferences.find(([key]) => key === value)?.[1] ?? ''
}

export type ResumeReadRow = {
  fields: ResumeReadField[]
  period: string
  recordIndex?: number
  intentIndex?: number
  primaryIntent?: boolean
  contact?: { contactType: number; value: string }
  skillType?: number
}

export type ResumeReadSection = {
  key: keyof ResumeProfile
  title: string
  rows: ResumeReadRow[]
}
