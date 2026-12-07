import { talentProfileStatus, talentStateLabels, type ProfileEvidence, type ProfileItem, type TalentDetail, type TalentPortrait, type TalentSummary } from '../../api/talents'
import type { Talent } from '../../domain/recruitment'
import { formatResumePeriod, resumeEducationLabel } from '../resumes/resumePresentation'

export const talentExampleStateLabel = (state: Talent['state']) => talentStateLabels[state === '活跃' ? 1 : 2]
const exampleProfileStates = { 待构建: 1, 已就绪: 2, 待更新: 6 } as const
export const talentExampleProfileLabel = (state: Talent['profile']) => talentProfileStatus(exampleProfileStates[state]).status

export function talentJobPeriod(row: TalentSummary, mode: 'detail' | 'list' = 'detail') {
  return formatResumePeriod({
    startDate: row.latestJobStartDate, startPrecision: row.latestJobStartPrecision,
    endDate: row.latestJobEndDate, endPrecision: row.latestJobEndPrecision,
    isOngoing: row.latestJobIsOngoing,
  }, mode)
}

export const portraitExperienceSections = {
  education: { title: '教育经历', source: 'resume_education', label: '教育经历' },
  work: { title: '工作经历', source: 'resume_work_experience', label: '任职' },
  project: { title: '项目经历', source: 'resume_project_experience', label: '项目' },
} as const

export type PortraitExperienceKind = keyof typeof portraitExperienceSections

type PortraitExperienceEntry = {
  key: string; fields: Record<string, string>; item?: ProfileItem; source?: ProfileEvidence
}

export function portraitExperienceEntries(kind: PortraitExperienceKind, portrait?: TalentPortrait | null, detail?: TalentDetail | null): PortraitExperienceEntry[] {
  if (portrait?.state !== 2) {
    if (!detail || kind === 'project') return []
    const fields: Record<string, string> = kind === 'education' ? {
      school_name: detail.school || '', degree_name: detail.degree || '',
      education_level: resumeEducationLabel(detail.educationLevel),
    } : {
      company_name: detail.company || '', position_title: detail.position || '',
      period: formatResumePeriod({
        startDate: detail.latestJobStartDate, startPrecision: detail.latestJobStartPrecision ?? 1,
        endDate: detail.latestJobEndDate, endPrecision: detail.latestJobEndPrecision ?? 1,
        isOngoing: detail.latestJobIsOngoing,
      }),
    }
    return Object.values(fields).some(Boolean) ? [{ key: `${kind}-summary`, fields }] : []
  }
  const section = portraitExperienceSections[kind]
  const dimension = kind === 'education' ? 'education' : 'experience'
  return (portrait.dimensions?.find(group => group.key === dimension)?.items ?? [])
    .flatMap((item, index) => {
      const fields = Object.fromEntries((item.fields ?? []).map(field => [field.key, field.value.trim()]))
      const source = item.evidence?.find(ref => ref.sourceType === section.source)
      if (!source && dimension !== 'education' && fields.kind !== section.label) return []
      const key = source ? `${source.resumeId}/${source.sourceType}/${source.recordId}` : String(index)
      return [{ key, fields, item, source }]
    })
    .sort((a, b) => Number(a.item.historical) - Number(b.item.historical))
}

export function portraitExperienceCount(kind: PortraitExperienceKind, portrait?: TalentPortrait | null, detail?: TalentDetail | null) {
  return portraitExperienceEntries(kind, portrait, detail).length
}

export const portraitDimensions = [
  { key: 'education', title: '基本信息' }, { key: 'intent', title: '求职意向' },
  { key: 'industry_company', title: '行业与企业' }, { key: 'position_function', title: '岗位与职能' },
  { key: 'experience', title: '经历与项目' }, { key: 'credential_language', title: '证书与语言' },
  { key: 'skill_method', title: '技能与方法' },
] as const

/** 七维图形（列表小雷达、详情雷达导航）按轴顺序共用的固定色。 */
export const portraitDimensionPalette = ['#26698d', '#35766b', '#755598', '#a24e53', '#886321', '#436fa3', '#407943'] as const

export function dimensionColor(key: string) {
  return portraitDimensionPalette[portraitDimensions.findIndex(d => d.key === key) % portraitDimensionPalette.length] ?? '#526963'
}

export function salaryLabel(row: Pick<TalentSummary, 'salaryText' | 'salaryCurrency' | 'salaryPeriod'> & {
  salaryMin?: string | number | null
  salaryMax?: string | number | null
}) {
  if (row.salaryText) return row.salaryText
  const low = row.salaryMin, high = row.salaryMax
  if (low == null && high == null) return ''
  const range = low == null ? '至多 ' + high : high == null ? '至少 ' + low : low === high ? String(low) : low + '–' + high
  return [range, row.salaryCurrency, ['', '按月', '按年', '按日', '按小时'][row.salaryPeriod ?? 0]].filter(Boolean).join(' ')
}
