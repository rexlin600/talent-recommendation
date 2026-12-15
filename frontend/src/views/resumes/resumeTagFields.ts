import type { ResumeReadRow } from './resumePresentation'

export const resumeSkillSections = ['skills'] as const
export const resumeCredentialSections = ['certificates', 'awards', 'languages'] as const
export type ResumeTagSection =
  | (typeof resumeSkillSections)[number]
  | (typeof resumeCredentialSections)[number]

export const resumeTagFields = {
  skills: ['skillName', 'archiveProficiencyCode', 'skillType'],
  certificates: ['certificateName', 'perpetual', 'validUntil'],
  awards: ['awardName', 'perpetual', 'validUntil'],
  languages: ['languageName', 'proficiencyCode', 'validUntil'],
} as const satisfies Record<ResumeTagSection, readonly [string, string, string]>

export function isResumeTagSection(section: string): section is ResumeTagSection {
  return Object.hasOwn(resumeTagFields, section)
}

export function resumeTagValue(section: ResumeTagSection, row: ResumeReadRow) {
  const find = (key: string) => row.fields.find(field => field.key === key && field.value)
  if (section === 'skills') return find('archiveProficiencyCode')
  if (section === 'languages') {
    const level = find('proficiencyCode')
    return level?.value === '未知' ? (find('proficiencyText') ?? level) : (level ?? find('proficiencyText'))
  }
  const status = find('perpetual')
  return status?.value === '长期' ? status : find('validUntil')
}
