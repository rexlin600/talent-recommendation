import type { ResumeDetail } from '../../api/resumes'
import type { ProfileEvidence } from '../../api/talents'
import { readResumeSections, type ResumeCollection } from '../resumes/resumeProfileFields'

const types: Partial<Record<ResumeCollection, ProfileEvidence['sourceType']>> = {
  education: 'resume_education',
  intents: 'resume_intent',
  work: 'resume_work_experience',
  projects: 'resume_project_experience',
  awards: 'resume_award',
  certificates: 'resume_certificate',
  skills: 'resume_skill',
  languages: 'resume_language',
}

export function primaryResumeIndex(
  resume: ResumeDetail | undefined,
  section: ResumeCollection,
  evidence?: ProfileEvidence[],
) {
  const ids = resume?.profileRecordIds?.[section]
  if (!resume || !ids) return undefined
  const indexes = new Set(
    (evidence ?? []).flatMap(source => {
      if (
        source.resumeId !== resume.id ||
        source.revision !== resume.revision ||
        source.sourceType !== types[section]
      )
        return []
      const index = ids.indexOf(source.recordId)
      return index >= 0 ? [index] : []
    }),
  )
  return indexes.size === 1 ? [...indexes][0] : undefined
}

export function primaryResumeRows(resume: ResumeDetail | undefined) {
  return readResumeSections(resume?.profile ?? {}, {
    includeArchiveFields: true,
    experienceFacts: true,
    regionPaths: resume?.dictionaryLabels?.regionPath,
    dictionaryLabels: resume?.dictionaryLabels,
    applicationHeaderIntentIndexes: resume?.applicationHeaderIntentIndexes,
    educationWorkIndexes: resume?.educationWorkIndexes,
  })
}
