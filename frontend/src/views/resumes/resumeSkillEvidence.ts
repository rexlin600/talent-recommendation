import type { ResumeDetail } from '../../api/resumes'

type Evidence = NonNullable<ResumeDetail['skillEvidence']>[number]
type Source = Pick<
  ResumeDetail,
  'skillEvidence' | 'profileRecordIds' | 'profile' | 'profileParseTaskId' | 'originalDisclosures'
>
type Entry = {
  key: string
  name: string
  kind: '技能' | '方法' | '工具'
  restored: boolean
  quote: string
  context?: string
  level: string
  relation: string
  months: number | null
  positions: string[]
}
export type SkillSource = { path: string; entries: Entry[] }

const levels = ['未披露', '了解', '掌握', '熟练', '精通', '专家']

function joinHan(text: string) {
  return text.replace(/(?<=[\u3400-\u9fff])[ \t\u3000]+(?=[\u3400-\u9fff])/gu, '')
}

export function originalDisclosures(row?: Source) {
  return (row?.originalDisclosures ?? []).filter(
    item =>
      item.snapshotId &&
      item.snapshotId === row?.profileParseTaskId &&
      item.name &&
      (item.quote.includes(item.name) || joinHan(item.quote).includes(item.name)),
  )
}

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
    const restored = item.sourceExcerpt != null || item.sourceSnapshotId != null
    if (
      restored &&
      (!item.sourceExcerpt ||
        !item.sourceSnapshotId ||
        item.sourceSnapshotId !== row.profileParseTaskId ||
        item.sourceTable !== 'resume_work_experience' ||
        field !== 'responsibilities' ||
        ['responsibilities', 'workContent', 'workAchievements'].some(key => !!Reflect.get(record, key)))
    )
      continue
    let group = groups.get(path)
    if (!group) {
      const value = Reflect.get(record, field)
      if (!restored && typeof value !== 'string') continue
      // Python offsets count Unicode code points, while JS string.slice counts UTF-16 units.
      group = { text: restored ? [] : Array.from(value), entries: new Map() }
      groups.set(path, group)
    }
    const text = item.sourceExcerpt ? Array.from(item.sourceExcerpt) : group.text
    if (
      item.start < 0 ||
      item.end > text.length ||
      item.end <= item.start ||
      (text.slice(item.start, item.end).join('') !== item.label &&
        joinHan(text.slice(item.start, item.end).join('')) !== item.label)
    )
      continue
    const kind = item.kind === 'tool' ? '工具' : item.kind === 'method' ? '方法' : '技能'
    const key = JSON.stringify([
      kind,
      item.label,
      item.relation,
      item.proficiencyCode,
      item.months,
      item.sourceExcerpt,
    ])
    const position = `第 ${item.start + 1}–${item.end} 字`
    const existing = group.entries.get(key)
    if (existing) {
      if (!existing.positions.includes(position)) existing.positions.push(position)
    } else {
      group.entries.set(key, {
        key,
        name: item.label,
        kind,
        restored,
        context: Reflect.get(record, 'companyName') || Reflect.get(record, 'projectName'),
        quote:
          item.sourceExcerpt ||
          text
            .slice(Math.max(0, item.start - 36), item.end + 36)
            .join('')
            .trim(),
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

export type SkillTag = Pick<Entry, 'name' | 'kind'> & {
  key: string
  proofs: (Entry & { path: string })[]
}

/** Group visual tags only. Confidence, duration and links stay with each source. */
export function skillTags(row: Source): SkillTag[] {
  const tags = new Map<string, SkillTag>()
  for (const { path, entries } of skillSources(row)) {
    for (const entry of entries) {
      const { kind, name } = entry
      const key = kind + ':' + name.toLocaleLowerCase()
      const tag = tags.get(key) ?? { key, name, kind, proofs: [] as SkillTag['proofs'] }
      tag.proofs.push({ ...entry, path })
      tags.set(key, tag)
    }
  }
  for (const item of originalDisclosures(row)) {
    if (item.kind === 'language') continue
    const kind = item.kind === 'tool' ? '工具' : '技能'
    const key = kind + ':' + item.name.toLocaleLowerCase()
    const tag: SkillTag = tags.get(key) ??
      [...tags.values()].find(entry => entry.name === item.name) ?? {
        key,
        name: item.name,
        kind,
        proofs: [],
      }
    tag.proofs.push({
      key,
      path: 'parse_snapshot.' + item.snapshotId,
      context: '技能自述',
      restored: true,
      quote: item.quote,
      kind,
      name: item.name,
      level: '未披露',
      relation: '本人自述',
      months: null,
      positions: [],
    })
    tags.set(tag.key, tag)
  }
  return [...tags.values()]
}
