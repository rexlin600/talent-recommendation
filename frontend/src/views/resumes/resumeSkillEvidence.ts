import type { ResumeDetail } from '../../api/resumes'

type Evidence = NonNullable<ResumeDetail['skillEvidence']>[number]
type Source = Pick<ResumeDetail, 'skillEvidence' | 'profileRecordIds' | 'profile'>
type Entry = {
  key: string
  name: string
  level: string
  relation: string
  months: number | null
  positions: string[]
}
export type SkillSource = { path: string; entries: Entry[] }

const levels = ['未披露', '了解', '掌握', '熟练', '精通', '专家']

function locate(row: Source, item: Evidence) {
  const field = item.sourceField.replace(/_([a-z])/g, (_, c: string) => c.toUpperCase())
  if (item.sourceTable === 'resume_self_evaluation') {
    return { path: 'evaluation.0.' + field, record: row.profile?.evaluation, field }
  }
  const section =
    item.sourceTable === 'resume_work_experience'
      ? 'work'
      : item.sourceTable === 'resume_project_experience'
        ? 'projects'
        : undefined
  if (!section) return
  const index = row.profileRecordIds?.[section]?.indexOf(item.sourceRecordId) ?? -1
  if (index < 0) return
  return { path: [section, index, field].join('.'), record: row.profile?.[section]?.[index], field }
}

/** Preserve each disclosure and its own duration. A matching name across two roles
 * does not establish how long a particular proficiency was held. */
export function skillSources(row: Source): SkillSource[] {
  const groups = new Map<string, { text: string[]; entries: Map<string, Entry> }>()
  for (const item of row.skillEvidence ?? []) {
    const source = locate(row, item)
    if (!source?.record) continue
    const { path, field, record } = source
    let group = groups.get(path)
    if (!group) {
      const value = Reflect.get(record, field)
      if (typeof value !== 'string') continue
      // Python offsets count Unicode code points, while JS string.slice counts UTF-16 units.
      group = { text: Array.from(value), entries: new Map() }
      groups.set(path, group)
    }
    if (
      item.start < 0 ||
      item.end > group.text.length ||
      item.end <= item.start ||
      group.text.slice(item.start, item.end).join('') !== item.label
    )
      continue
    const key = JSON.stringify([item.label, item.relation, item.proficiencyCode, item.months])
    const position = `第 ${item.start + 1}–${item.end} 字`
    const existing = group.entries.get(key)
    if (existing) {
      if (!existing.positions.includes(position)) existing.positions.push(position)
    } else {
      group.entries.set(key, {
        key,
        name: item.label,
        level: levels[item.proficiencyCode ?? 0] ?? levels[0]!,
        relation: item.relation === 'practiced_skill' ? '本人实践' : '本人自述',
        months: item.months,
        positions: [position],
      })
    }
  }
  return [...groups]
    .filter(([, group]) => group.entries.size)
    .map(([path, group]) => ({ path, entries: [...group.entries.values()] }))
}
