/** Presentation only. Backend matching and publication continue to use canonical facet codes. */
export const sharedPortraitDimensions = [
  { key: 'education', title: '教育经历' },
  { key: 'intent', title: '求职意向' },
  { key: 'industry_company', title: '行业与企业' },
  { key: 'position_function', title: '岗位与职能' },
  { key: 'experience', title: '经历与项目' },
  { key: 'credential_language', title: '证书与语言' },
  { key: 'skill_method', title: '技能与方法' },
] as const

export const sharedRiskDimension = { key: 'risk', title: '风险提示' } as const

type DimensionKey = (typeof sharedPortraitDimensions)[number]['key'] | 'risk' | 'other'
type PortraitField = { kind: string; facetCode?: string | null; facetName?: string | null }

const prefixDimension: Partial<Record<string, DimensionKey>> = {
  BASIC: 'education',
  INTENT: 'intent',
  INDUSTRY: 'industry_company',
  COMPANY: 'industry_company',
  ROLE: 'position_function',
  EXP: 'experience',
  CRED: 'credential_language',
  SKILL: 'skill_method',
  RISK: 'risk',
  COMPLIANCE: 'other',
  MISC: 'other',
}
const kindDimension: Partial<Record<string, DimensionKey>> = {
  education: 'education',
  education_mode: 'education',
  school_tier: 'education',
  current_location: 'intent',
  candidate_stage: 'education',
  work_years: 'experience',
  major: 'education',
  work_city: 'intent',
  expected_city: 'intent',
  work_mode: 'intent',
  work_schedule: 'intent',
  availability: 'intent',
  employment_type: 'intent',
  salary: 'intent',
  industry: 'industry_company',
  company: 'industry_company',
  business_domain: 'industry_company',
  client_sector: 'industry_company',
  role: 'position_function',
  function: 'position_function',
  responsibility_scope: 'position_function',
  experience: 'experience',
  project: 'experience',
  achievement: 'experience',
  certificate: 'credential_language',
  language: 'credential_language',
  skill: 'skill_method',
  tool: 'skill_method',
  method: 'skill_method',
  risk: 'risk',
}
const conciseKindLabels: Partial<Record<string, string>> = {
  education: '学历',
  major: '专业',
  work_years: '工作年限',
}

export function jobPortraitDimension(condition: PortraitField): DimensionKey {
  const prefix = condition.facetCode?.split('.')[0]
  if (condition.facetCode === 'BASIC.WORK_MONTHS') return 'experience'
  if (condition.facetCode === 'BASIC.LOCATION') return 'intent'
  return (prefix && prefixDimension[prefix]) || kindDimension[condition.kind] || 'other'
}

/** Keep the requirement value untouched; use the shared backend field name. */
export function portraitFieldLabel(condition: PortraitField): string {
  return condition.facetName?.trim() || conciseKindLabels[condition.kind] || ''
}
