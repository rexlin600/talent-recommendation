import type { ProfileFeature as Feature, ProfileFeatureGroup as Group } from '../../api/talents'

export const basisLabels = {
  education_record: '教育经历', school_directory: '院校目录', resume_industry: '经历所述行业',
  company_directory: '企业目录行业', project_context: '项目业务场景', role_record: '岗位记录',
  skill_declared: '技能自述', skill_practice: '使用实践', language_record: '语言披露',
  exam_certificate: '考试证书', credential: '证书资质', award: '荣誉奖励',
  people_management: '直接带队 / 带教', project_lead: '项目统筹', collaboration: '协作经历',
  team_context: '团队背景', work_record: '任职经历', project_record: '项目经历', outcome: '实际成果',
} satisfies Record<Feature['basis'], string>

export const catalogLabels = {
  school: '院校', major: '专业', industry: '行业', company: '企业', position: '职位',
  function: '职能', skill: '技能', language: '语言', certificate: '证书',
} satisfies Record<Feature['catalogRefs'][number]['catalog'], string>

export const chapters = [
  { key: 'overview', title: '画像概览', groups: [] },
  { key: 'education', title: '教育背景', groups: ['education'] },
  { key: 'career', title: '行业与岗位', groups: ['industry', 'role'] },
  { key: 'skill', title: '技能与方法', groups: ['skill'] },
  { key: 'language', title: '语言与资质', groups: ['language'] },
  { key: 'experience', title: '管理与经历', groups: ['management', 'experience'] },
  { key: 'intent', title: '求职意向', groups: [] },
  { key: 'findings', title: '待核实与来源', groups: [] },
  { key: 'coverage', title: '七维证据覆盖', groups: [] },
] as const satisfies readonly { key: string; title: string; groups: readonly Group['key'][] }[]

export const topicLabels = { education: '教育背景', industry: '行业与场景', role: '岗位职能', skill: '专业技能', language: '语言与资质', management: '管理与协作', experience: '任职与项目' }
const preference: Partial<Record<Feature['basis'], number>> = {
  school_directory: 0, resume_industry: 0, exam_certificate: 1, people_management: 0,
  project_lead: 1, outcome: 0, skill_practice: 1,
}

export function overviewFacts(group: Group) {
  function rank(item: Feature) {
    if (item.historical) return 10
    if (['skill_declared', 'language_record'].includes(item.basis) && item.fields.some(f => f.key === 'level')) return 0
    if (item.basis === 'language_record') return 6
    if (item.basis === 'project_record' && item.label !== '项目经历') return 1
    if (item.basis === 'work_record' && item.label !== '任职经历') return 2
    return preference[item.basis] ?? 3
  }
  const sorted = [...group.items].sort((a, b) => rank(a) - rank(b))
  const first = sorted[0]
  if (!first) return []
  if (group.key !== 'language') return [first]
  const second = sorted.find(item => ['exam_certificate', 'language_record', 'credential'].includes(item.basis)
    && rank(item) < 6 && !item.label.includes(first.label) && !first.label.includes(item.label))
  return second ? [first, second] : [first]
}

const examAliases: Record<string, string> = {
  大学英语四级: 'CET-4', 大学英语六级: 'CET-6', 英语专业四级: 'TEM-4', 英语专业八级: 'TEM-8',
}

export function featureLabel(item: Feature) {
  const name = item.label.replace(/(?:考试)?(?:证书)?$/, '')
  const alias = item.basis === 'exam_certificate' && examAliases[name]
  return alias ? item.label + '（' + alias + '）' : item.label
}
