import type { ResumeDetail, ResumeItem, ResumeProfile } from '../../api/resumes'

type ResumeSection = keyof ResumeProfile

export const resumeProfileChapters = [
  { key: 'basic', title: '基本信息', sections: ['basic', 'contacts', 'links'] },
  { key: 'intents', title: '求职意向', sections: ['intents'] },
  { key: 'education', title: '教育经历', sections: ['education'] },
  { key: 'work', title: '工作经历', sections: ['work'] },
  { key: 'projects', title: '项目经历', sections: ['projects'] },
  { key: 'credentials', title: '证书与技能', sections: ['skills', 'certificates', 'languages', 'awards'] },
  { key: 'evaluation', title: '自我评价', sections: ['evaluation'] },
] as const satisfies ReadonlyArray<{ key: string; title: string; sections: readonly ResumeSection[] }>

export type ResumeChapterKey = typeof resumeProfileChapters[number]['key']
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

export function resumeNoticeLabel(days: number | string | null | undefined) {
  if (days == null || days === '') return ''
  return String(days) === '0' ? '随时' : `${days} 天`
}

export function resumeGenderLabel(code?: number | null) {
  return ['', '男', '女', '未知'][code ?? 3] ?? '未知'
}

export function resumeConstructionPathLabel(path: ResumeItem['talentConstructionPath'], confirmed: boolean) {
  switch (path) {
    case 'auto_new': return '自动新建人才'
    case 'secondary_confirmation': return '二次确认'
    case 'manual_review': return confirmed ? '人工审核' : '待审核'
    default: return ''
  }
}

export function resumeLocationLabel(location?: string | null) {
  return (location || '').replace(/\s*[（(]\s*住址距工作地[^()（）]*[）)]\s*$|\s+住址距工作地\s*[\d.]+\s*(?:km|公里|米)[）)]?\s*$/i, '').trim()
}

export function resumeSummaryAge(row: ResumeDetail) {
  return row.age ?? row.reportedAge
}

export function formatWorkDuration(totalMonths: number) {
  const years = Math.floor(totalMonths / 12)
  const months = totalMonths % 12
  if (!months) return `${years} 年`
  return years ? `${years} 年 ${months} 个月` : `${months} 个月`
}

export function resumeSummaryWorkDuration(row: ResumeDetail) {
  const basic = row.profile?.basic
  const totalMonths = basic?.totalWorkMonths
  if (totalMonths != null) return formatWorkDuration(totalMonths)

  const today = new Date(Date.now() + 8 * 60 * 60 * 1000).toISOString().slice(0, 10)
  const currentYear = Number(today.slice(0, 4))
  const currentMonth = currentYear * 12 + Number(today.slice(5, 7))
  const startYear = basic?.workStartYear
  if (startYear != null && startYear >= 1900) {
    const startMonth = startYear * 12 + (basic?.workStartMonth ?? 1)
    if (startMonth <= currentMonth) return `${Math.floor((currentMonth - startMonth) / 12)} 年`
  }
  const starts = row.profile?.work?.flatMap(({ startDate }) =>
    startDate && startDate >= '1900-01-01' && startDate <= today
      ? [Number(startDate.slice(0, 4)) * 12 + Number(startDate.slice(5, 7))]
      : [],
  )
  return starts?.length ? `${Math.floor((currentMonth - Math.min(...starts)) / 12)} 年` : '-'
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

export type ResumeReadField = { key: string; path: string; label: string; value: string; long: boolean; original?: string; wrap?: boolean; unmatched?: boolean }
export const intentPreferences = [
  ['preferred', '优先考虑'], ['acceptable', '可以接受'], ['excluded', '明确排除'], ['unspecified', '尚未明确'],
] as const

export function intentPreferenceLabel(value?: string | null) {
  return intentPreferences.find(([key]) => key === value)?.[1] ?? ''
}

export type ResumeReadRow = {
  fields: ResumeReadField[]
  period: string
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
