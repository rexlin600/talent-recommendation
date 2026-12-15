import type { JobPortrait } from '../api/jobs'

export const policyLabels = { hard: '硬性条件', preferred: '优先条件', bonus: '加分项' } as const
export type Policy = keyof typeof policyLabels
export const policyOrder: Policy[] = ['hard', 'preferred', 'bonus']

type BasicField = NonNullable<JobPortrait['basicRequirements']>[number]
type BasicEntry = NonNullable<BasicField['entries']>[number]
export const fixedLabels = {
  gender: '性别',
  education: '学历',
  age: '年龄',
  work_years: '工作年限',
  expected_city: '期望城市',
  current_location: '所在地',
  travel: '出差',
} as const satisfies Record<BasicField['kind'], string>
export type FixedKind = keyof typeof fixedLabels
const fixedKinds = Object.keys(fixedLabels) as FixedKind[]

export function sourceTier(tier: BasicEntry['tier']): Policy {
  return tier === 'tag' ? 'bonus' : tier
}

export function basicValue(entry: BasicEntry) {
  return entry.label.replace(/^(性别|年龄)要求\s*/, '') || entry.label
}

export function fixedFieldsForTier(fields: BasicField[], tier: Policy) {
  if (!fields.length) return []
  const owners = new Map<string, FixedKind>()
  const rows = fixedKinds
    .filter(kind => tier !== 'hard' || kind !== 'expected_city')
    .map(kind => {
      const city = tier === 'hard' && kind === 'current_location'
      const matching = fields.filter(item => item.kind === kind || (city && item.kind === 'expected_city'))
      const entries: BasicEntry[] = []
      const sharedWith = new Set<FixedKind>()
      for (const entry of matching.flatMap(field => field.entries ?? [])) {
        if (entry.use === 'review') continue
        if (sourceTier(entry.tier) !== tier) continue
        const owner = entry.requirementId ? owners.get(entry.requirementId) : undefined
        if (owner) {
          if (owner !== kind) sharedWith.add(owner)
        } else {
          if (entry.requirementId) owners.set(entry.requirementId, kind)
          entries.push(entry)
        }
      }
      return {
        kind,
        label: city ? '期望城市 / 所在地' : fixedLabels[kind],
        entries,
        sharedWith: [...sharedWith],
      }
    })
    .filter(row => (tier === 'hard' && row.kind !== 'travel') || row.entries.length || row.sharedWith.length)
  return rows
}

type Target = NonNullable<JobPortrait['occupationalTarget']>
export const occupationDimensions = [
  ['positions', '任职岗位'],
  ['industries', '从事行业'],
  ['workContent', '工作内容'],
] as const

function plainLabel(value: string) {
  return value
    .trim()
    .replace(/\s+/gu, '')
    .replace(/^(必须具备|必须有|要求具备|要求有|具备|有)/u, '')
    .replace(/(?:工作经验|从业经历|任职经历|工作经历|经验|经历)?(?:优先|者优先)?[。；;]?$/u, '')
}

export function relatedTarget(target: Target | undefined | null, explicitLabels: string[]) {
  if (!target) return null
  // A duration or proficiency can qualify the entire alternative. Keep its broader career directions visible.
  const explicit = new Set(
    explicitLabels
      .flatMap(label =>
        /年|个月|以内|以上|以下|熟练|精通|掌握|同段/u.test(label) ? [label] : label.split(/\s+或\s+/u),
      )
      .map(plainLabel),
  )
  const remaining: Target = {}
  for (const [key] of occupationDimensions) {
    remaining[key] = target[key]?.filter(signal => {
      const label = plainLabel(signal.label)
      const qualified = key === 'positions' ? label + '任职' : key === 'industries' ? label + '行业' : label
      return !explicit.has(label) && !explicit.has(qualified)
    })
  }
  return occupationDimensions.some(([key]) => remaining[key]?.length) ? remaining : null
}

export function targetPreview(target: Target | null) {
  if (!target) return ''
  return occupationDimensions.flatMap(([key]) => target[key]?.[0]?.label ?? []).join('、')
}
