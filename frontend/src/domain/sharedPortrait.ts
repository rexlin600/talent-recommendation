/** Presentation only. Backend matching and publication continue to use canonical facet codes. */
export const sharedPortraitDimensions = [
  { key: 'education', title: '基本信息' },
  { key: 'intent', title: '供需与意向' },
  { key: 'industry_company', title: '行业与企业' },
  { key: 'position_function', title: '岗位与职能' },
  { key: 'experience', title: '经历与项目' },
  { key: 'credential_language', title: '证书与语言' },
  { key: 'skill_method', title: '技能与方法' },
] as const

export const sharedRiskDimension = { key: 'risk', title: '风险与人工核实' } as const

type DimensionKey = typeof sharedPortraitDimensions[number]['key'] | 'risk' | 'other'
type PortraitField = { kind: string; facetCode?: string | null; facetName?: string | null }

const prefixDimension: Partial<Record<string, DimensionKey>> = {
  BASIC: 'education', INTENT: 'intent', INDUSTRY: 'industry_company', COMPANY: 'industry_company',
  ROLE: 'position_function', EXP: 'experience', CRED: 'credential_language', SKILL: 'skill_method',
  RISK: 'risk', COMPLIANCE: 'other', MISC: 'other',
}
const kindDimension: Partial<Record<string, DimensionKey>> = {
  education: 'education', education_mode: 'education', school_tier: 'education', current_location: 'education',
  candidate_stage: 'education', work_years: 'education', major: 'education',
  work_city: 'intent', work_mode: 'intent', work_schedule: 'intent', availability: 'intent',
  employment_type: 'intent', salary: 'intent',
  industry: 'industry_company', company: 'industry_company', business_domain: 'industry_company', client_sector: 'industry_company',
  role: 'position_function', function: 'position_function', responsibility_scope: 'position_function',
  experience: 'experience', project: 'experience', achievement: 'experience',
  certificate: 'credential_language', language: 'credential_language',
  skill: 'skill_method', tool: 'skill_method', method: 'skill_method', risk: 'risk',
}
const conciseFacetLabels: Partial<Record<string, string>> = {
  'BASIC.EDU_LEVEL': '学历', 'BASIC.WORK_MONTHS': '工作年限',
  'INTENT.CITY': '工作地点', 'INTENT.SALARY': '薪资', 'INTENT.SCHEDULE': '班次与工时',
  'INTENT.TRAVEL': '出差与驻场', 'ROLE.POSITION': '岗位', 'ROLE.FUNCTION': '职能',
  'CRED.CERTIFICATE': '证书与资质', 'CRED.LANGUAGE': '语言',
  'SKILL.USED': '技能', 'SKILL.TOOL': '工具', 'SKILL.METHOD': '方法',
}
const conciseKindLabels: Partial<Record<string, string>> = { education: '学历', major: '专业', work_years: '工作年限' }

export function jobPortraitDimension(condition: PortraitField): DimensionKey {
  const prefix = condition.facetCode?.split('.')[0]
  return (prefix && prefixDimension[prefix]) || kindDimension[condition.kind] || 'other'
}

/** Keep the requirement value untouched; only shorten the field label. */
export function portraitFieldLabel(condition: PortraitField): string {
  return (condition.facetCode && conciseFacetLabels[condition.facetCode])
    || conciseKindLabels[condition.kind] || condition.facetName?.trim() || ''
}
