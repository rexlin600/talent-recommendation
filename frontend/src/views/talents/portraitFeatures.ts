import type { ProfileDimension, ProfileFeature as Feature } from '../../api/talents'

export const basisLabels = {
  education_record: '教育经历', school_directory: '院校目录', resume_industry: '经历所述行业',
  archive_industry: '归档行业候选',
  talent_industry: '画像行业候选',
  company_directory: '企业目录行业', employer_distinction: '任职企业榜单', project_context: '项目业务场景', role_record: '岗位记录',
  skill_declared: '技能自述', skill_practice: '使用实践', language_record: '语言披露',
  exam_certificate: '考试证书', credential: '证书资质', award: '荣誉奖励',
  people_management: '直接带队 / 带教', project_lead: '项目统筹', collaboration: '协作经历',
  team_context: '团队背景', work_record: '任职经历', project_record: '项目经历', outcome: '实际成果',
} satisfies Record<Feature['basis'], string>

export const catalogLabels = {
  school: '院校', major: '专业', industry: '行业', company: '企业', position: '职位',
  function: '职能', skill: '技能', language: '语言', certificate: '证书',
} satisfies Record<Feature['catalogRefs'][number]['catalog'], string>

export const topicLabels = { education: '教育背景', industry: '行业与场景', role: '岗位职能', skill: '专业技能', language: '语言与资质', management: '管理与协作', experience: '任职与项目' }
const examAliases: Record<string, string> = {
  大学英语四级: 'CET-4', 大学英语六级: 'CET-6', 英语专业四级: 'TEM-4', 英语专业八级: 'TEM-8',
}

export function featureLabel(item: Feature) {
  const name = item.label.replace(/(?:考试)?(?:证书)?$/, '')
  const alias = item.basis === 'exam_certificate' && examAliases[name]
  return alias ? item.label + '（' + alias + '）' : item.label
}

export const featureDimensions = {
  education: 'education', industry: 'industry_company', role: 'position_function', management: 'position_function',
  experience: 'experience', language: 'credential_language', skill: 'skill_method',
} satisfies Record<Feature['groupKey'], ProfileDimension['key']>
