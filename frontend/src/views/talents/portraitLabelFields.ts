import type { ResumeDetail } from '../../api/resumes'
import type { ProfileItem } from '../../api/talents'
import { resumeGroup, type ResumeEntry } from '../resumes/resumeProfileFields'
import { formatResumePeriod } from '../resumes/resumePresentation'
import { primaryResumeIndex } from './talentResumeSources'

export const portraitLabelChapters = {
  industry_company: { title: '行业与企业', kinds: ['企业', '行业'] },
  position_function: { title: '岗位与职能', kinds: ['岗位', '职能'] },
} as const
export type PortraitLabelChapter = keyof typeof portraitLabelChapters
export const isPortraitLabelChapter = (key: string): key is PortraitLabelChapter =>
  Object.hasOwn(portraitLabelChapters, key)

const sourceFields = [
  { kind: '企业', key: 'companyName' },
  { kind: '行业', key: 'industryName' },
  { kind: '岗位', key: 'positionTitle' },
  { kind: '职能', key: 'functionName' },
] as const
const experienceSections = ['work', 'projects'] as const
export type PortraitLabelField = {
  kind: (typeof sourceFields)[number]['kind']
  key: (typeof sourceFields)[number]['key']
  id: string
  section: (typeof experienceSections)[number]
  index: number
  experience: string
  original: string
  label: string
  reference: string
  referenceKey: string
  maxLength?: number
}
export type PortraitLabelChange = { field: PortraitLabelField; initial: string; value: string }
export type PortraitLabelEditing = {
  chapter: PortraitLabelChapter
  resume: ResumeDetail
  changes: ReadonlyMap<string, PortraitLabelChange>
  formId: string
  disabled: boolean
}

export function portraitLabelFields(resume?: ResumeDetail): PortraitLabelField[] {
  return experienceSections.flatMap(section => {
    const group = resumeGroup(section)
    const fields = sourceFields.flatMap(({ kind, key }) => {
      const field = group.fields.find(item => item.key === key)
      const reference = group.fields.find(item => item.dictionary?.sourceKey === key)
      const catalog = reference?.dictionary?.catalog
      return field && reference && catalog
        ? [{ kind, key, maxLength: field.maxLength, referenceKey: reference.key, catalog }]
        : []
    })
    return (resume?.profile?.[section] ?? []).flatMap((row, index) => {
      const entry: ResumeEntry = row
      const project = 'projectName' in row ? row.projectName : undefined
      const description =
        project || [row.companyName, row.positionTitle || row.roleName].filter(Boolean).join(' / ')
      const experience = [group.title + ' ' + (index + 1), description, formatResumePeriod(row)]
        .filter(Boolean)
        .join(' · ')
      return fields.map(({ kind, key, maxLength, referenceKey, catalog }) => {
        const original = String(entry[key] ?? '').trim()
        const reference = String(entry[referenceKey] ?? '')
        const label = resume?.dictionaryLabels?.[catalog]?.[reference] || original
        return {
          id: `${section}.${index}.${key}`,
          kind,
          key,
          section,
          index,
          experience,
          original,
          reference,
          label,
          referenceKey,
          maxLength,
        }
      })
    })
  })
}

export function portraitLabelMatches(
  resume: ResumeDetail | undefined,
  fields: PortraitLabelField[],
  item: ProfileItem,
  kind: string,
  raw?: string,
) {
  const records = new Set(
    experienceSections.flatMap(section =>
      (item.evidence ?? []).flatMap(evidence => {
        const index = primaryResumeIndex(resume, section, [evidence])
        return index === undefined ? [] : [`${section}.${index}`]
      }),
    ),
  )
  const original = (raw || item.label).trim().toLocaleLowerCase()
  return fields.filter(
    field =>
      field.kind === kind &&
      records.has(`${field.section}.${field.index}`) &&
      ((field.reference && field.reference === item.conceptCode) ||
        (field.original && field.original.toLocaleLowerCase() === original)),
  )
}

export function isPortraitLabelChange(change: PortraitLabelChange) {
  const value = change.value.trim()
  return value !== change.initial.trim() && (value === '' || value !== change.field.original)
}
