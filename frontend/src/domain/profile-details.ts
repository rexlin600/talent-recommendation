import { lines, terms } from './recruitment'

interface EntryFallback {
  primary?: string
  secondary?: string
  extra?: string
}

export function historyEntries(value: string, fallback?: EntryFallback) {
  const entries = lines(value)
  if (!entries.length && (fallback?.primary || fallback?.secondary || fallback?.extra)) {
    return [
      {
        period: '',
        primary: fallback.primary || '',
        secondary: fallback.secondary || '',
        details: fallback.extra ? [fallback.extra] : [],
        structured: true,
      },
    ]
  }
  return entries.map(entry => {
    const parts = entry.split(/[|｜]/).map(part => part.trim())
    const first = parts[0] ?? ''
    const hasPeriod =
      parts.length > 1 && (!first || /^(?:\d{4}(?:[.\-/年–—至]|\s|$)|至今|目前|时间待确认)/.test(first))
    const [primary = '', secondary = '', ...details] = hasPeriod ? parts.slice(1) : parts
    return {
      period: hasPeriod ? first : '',
      primary,
      secondary,
      details: details.filter(Boolean),
      structured: parts.length > 1,
    }
  })
}

export type ExperienceKind = 'work' | 'projects'

const experienceLabels = {
  公司信息: 'context',
  地点: 'context',
  行业: 'context',
  地点行业: 'context',
  公司地点: 'context',
  职责: 'responsibilities',
  工作职责: 'responsibilities',
  项目职责: 'responsibilities',
  内容: 'content',
  工作内容: 'content',
  项目内容: 'content',
  成果: 'outcomes',
  工作成果: 'outcomes',
  项目成果: 'outcomes',
  业绩: 'outcomes',
} as const

export function experienceEntries(value: string, fallback?: EntryFallback) {
  const entries = historyEntries(value, fallback)
  return entries.map(entry => {
    const fields: Record<(typeof experienceLabels)[keyof typeof experienceLabels], string[]> = {
      context: [],
      responsibilities: [],
      content: [],
      outcomes: [],
    }
    const parts = entry.structured ? entry.details : [entry.primary]
    for (const part of parts) {
      const labelled = part.match(/^([^：:]{1,16})[：:]\s*(.+)$/)
      const label = labelled?.[1]?.replace(/[\s/／、]+/g, '')
      if (!labelled || !label || !Object.hasOwn(experienceLabels, label)) {
        fields.content.push(part)
        continue
      }
      const key = experienceLabels[label as keyof typeof experienceLabels]
      const text = labelled[2]!.trim()
      if (key === 'content')
        fields.content.push(
          ...text
            .split(/[；;]/)
            .map(item => item.trim())
            .filter(Boolean),
        )
      else fields[key].push(text)
    }
    const primary = entry.structured ? entry.primary : entries.length === 1 ? (fallback?.primary ?? '') : ''
    const secondary = entry.structured
      ? entry.secondary
      : entries.length === 1
        ? (fallback?.secondary ?? '')
        : ''
    return {
      period: entry.period,
      primary: primary.replace(/^(?:公司名称|公司|项目名称|项目)\s*[:：]\s*/, ''),
      secondary: secondary.replace(/^(?:职位|岗位|角色)\s*[:：]\s*/, ''),
      ...fields,
    }
  })
}

export type CredentialKind = 'skills' | 'certificates' | 'tools' | 'languages'
export type ProficiencyKind = 'skills' | 'tools'
export const proficiencyOptions = ['入门', '熟悉', '熟练', '精通', '具备项目经验', '工作熟练', '待判断']
const knownProficiencies = [...proficiencyOptions, '了解', '基础', '一般', '母语']

interface CredentialEntry {
  name: string
  badge: string
  expiry: string
  notes: string[]
}

function certificateValidity(value: string) {
  return value.match(/^(?:有效期至|有效期|有效至|到期日|到期|至)\s*[：:]?\s*(.+)$/)?.[1]?.trim() ?? ''
}

const certificateStates = ['有效', '长期有效', '已过期', '已失效', '待核验', '待确认', '已撤销', '已取得']

export function credentialEntries(value: string, kind: CredentialKind): CredentialEntry[] {
  const items = lines(value).flatMap(line => {
    if (kind === 'certificates' || /[|｜]/.test(line)) return [line]
    return terms(line)
  })
  return items.flatMap(item => {
    const [first = '', ...qualifiers] = item
      .split(/(?<!\\)[|｜]/)
      .map(part => part.trim().replace(/\\([\\|｜])/g, '$1'))
    if (!first) return []
    if (kind !== 'certificates') {
      const [explicit = '', ...notes] = qualifiers
      const badge = explicit.replace(/^(?:熟练度|水平|等级)\s*[：:]\s*/, '')
      const suffix = first.match(/^(.*?)[（(]([^()（）]+)[）)]$/)
      const proficiency = suffix?.[2]?.trim()
      const name = suffix?.[1]?.trim()
      if (!badge && name && proficiency && knownProficiencies.includes(proficiency)) {
        return [{ name, badge: proficiency, expiry: '', notes: notes.filter(Boolean) }]
      }
      return [{ name: first, badge, expiry: '', notes: notes.filter(Boolean) }]
    }
    let badge = ''
    let expiry = ''
    const notes: string[] = []
    for (const qualifier of qualifiers.filter(Boolean)) {
      const state = qualifier.replace(/^状态\s*[：:]\s*/, '')
      const validity = certificateValidity(qualifier)
      if (!badge && certificateStates.includes(state)) badge = state
      else if (!expiry && validity) expiry = validity
      else notes.push(qualifier)
    }
    return [{ name: first, badge, expiry, notes }]
  })
}

export function encodeProficiencyEntries(entries: CredentialEntry[]) {
  const escape = (text: string) => text.trim().replace(/([\\|｜])/g, '\\$1')
  return entries
    .flatMap(({ name, badge, notes }) => {
      if (!name.trim()) return []
      const escapedName = escape(name)
      if (!badge.trim() && !notes.length && !/[,，、|｜]/.test(name)) return [escapedName]
      return [[escapedName, escape(badge), ...notes.map(escape)].join(' | ').trimEnd()]
    })
    .join('\n')
}

export function skillNames(value: string) {
  return credentialEntries(value, 'skills').map(entry => entry.name)
}
