import { computed, ref, shallowRef } from 'vue'
import { fetchRegions, type RegionOption } from '../../api/regions'

const catalog = shallowRef<{
  byCode: Map<string, RegionOption>
  byParent: Map<string | null, RegionOption[]>
}>()
export const regionStatus = ref<'loading' | 'ready' | 'error'>('loading')
let loading: Promise<void> | undefined

export function loadRegions() {
  if (catalog.value?.byParent.has(null)) return
  loading ??= fetchRegions()
    .then(rows => {
      const byCode = new Map(rows.map(row => [row.code, row]))
      const byParent = new Map<string | null, RegionOption[]>()
      for (const row of rows) {
        const children = byParent.get(row.parentCode) ?? []
        children.push(row)
        byParent.set(row.parentCode, children)
      }
      catalog.value = { byCode, byParent }
      regionStatus.value = 'ready'
    })
    .catch(() => {
      regionStatus.value = 'error'
    })
    .finally(() => {
      loading = undefined
    })
  regionStatus.value = 'loading'
  return loading
}

export function regionsUnder(parent: string | null, level: RegionOption['levelNo']) {
  return catalog.value?.byParent.get(parent)?.filter(region => region.levelNo === level) ?? []
}

export function regionPath(code?: string): RegionOption[] {
  const path: RegionOption[] = []
  let region = code ? catalog.value?.byCode.get(code) : undefined
  while (region) {
    path.unshift(region)
    region = region.parentCode ? catalog.value?.byCode.get(region.parentCode) : undefined
  }
  return path
}

const regionKey = (value: string) => value.normalize('NFKC').trim().toLowerCase()
const matchesName = (region: RegionOption, name: string) =>
  regionKey(region.name) === name || region.aliases.some(alias => regionKey(alias) === name)

export function savedRegion(code: string | undefined, value: string) {
  if (code) return regionPath(code)
  if (!value || !catalog.value) return []
  const name = regionKey(value)
    .replace(/^(?:\[(.*)\]|\((.*)\)|【(.*)】)$/u, '$1$2$3')
    .trim()
  const parts = name.split(/\s*[/–—-]\s*|\s+/u)
  if (parts.length > 3 || parts.includes('')) return []
  const last = parts.at(-1)!
  const matches: RegionOption[][] = []
  for (const region of catalog.value.byCode.values()) {
    if (!matchesName(region, last)) continue
    const path = regionPath(region.code)
    const suffix = path.slice(-parts.length)
    if (suffix.length === parts.length && parts.every((part, index) => matchesName(suffix[index]!, part))) {
      matches.push(path)
    }
  }
  return matches.length === 1 ? matches[0]! : []
}

// The parent path disambiguates identically named counties. Index once for every
// open form and refresh with the same catalog as the cascading columns.
const locations = computed(() =>
  Array.from(catalog.value?.byCode.values() ?? [], region => {
    const path = regionPath(region.code)
    return {
      code: region.code,
      name: path.map(item => item.name).join(' / '),
      terms: path.map(item => [item.name, ...item.aliases, item.code].map(regionKey)),
      fullName: regionKey(path.map(item => item.name).join('')),
      shortName: regionKey(path.map(item => item.aliases[0] ?? item.name).join('')),
    }
  }),
)

export function searchRegions(query: string) {
  const tokens = regionKey(query)
    .split(/[\s/,-]+/u)
    .filter(Boolean)
  if (!tokens.length) return []
  const leaf = tokens.at(-1)!
  return locations.value
    .filter(item =>
      tokens.every(
        token =>
          item.fullName.includes(token) ||
          item.shortName.includes(token) ||
          item.terms.some(names => names.some(name => name.includes(token))),
      ),
    )
    .sort(
      (a, b) =>
        Number(b.terms.at(-1)?.includes(leaf)) - Number(a.terms.at(-1)?.includes(leaf)) ||
        a.terms.length - b.terms.length,
    )
}
