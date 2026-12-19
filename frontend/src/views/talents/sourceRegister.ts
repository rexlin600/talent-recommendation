import type { ProfileEvidence } from '../../api/talents'

export const sourceTypeLabels: Record<ProfileEvidence['sourceType'], string> = {
  parse_snapshot: '简历原件补证',
  resume_basic: '基本资料',
  resume_education: '教育经历',
  resume_work_experience: '任职经历',
  resume_project_experience: '项目经历',
  resume_skill: '技能',
  resume_language: '语言',
  resume_award: '荣誉',
  resume_certificate: '证书',
  resume_intent: '求职意向',
  resume_self_evaluation: '自我评价',
}
