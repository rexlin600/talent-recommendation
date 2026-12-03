import type { TalentSummary } from '../../api/talents'
import { formatResumePeriod } from '../resumes/resumePresentation'

export function talentJobPeriod(row: TalentSummary, mode: 'detail' | 'list' = 'detail') {
  return formatResumePeriod({
    startDate: row.latestJobStartDate, startPrecision: row.latestJobStartPrecision,
    endDate: row.latestJobEndDate, endPrecision: row.latestJobEndPrecision,
    isOngoing: row.latestJobIsOngoing,
  }, mode)
}

export const portraitDimensions = [
  { key: 'education', title: '基本信息' }, { key: 'intent', title: '求职意向' },
  { key: 'industry_company', title: '行业与企业' }, { key: 'position_function', title: '岗位与职能' },
  { key: 'experience', title: '经历与项目' }, { key: 'credential_language', title: '证书与语言' },
  { key: 'skill_method', title: '技能与方法' },
] as const

export function salaryLabel(row: TalentSummary) {
  if (row.salaryText) return row.salaryText
  const low = row.salaryMin, high = row.salaryMax
  if (low == null && high == null) return ''
  const range = low == null ? '至多 ' + high : high == null ? '至少 ' + low : low === high ? String(low) : low + '–' + high
  return [range, row.salaryCurrency, ['', '按月', '按年', '按日', '按小时'][row.salaryPeriod ?? 0]].filter(Boolean).join(' ')
}
