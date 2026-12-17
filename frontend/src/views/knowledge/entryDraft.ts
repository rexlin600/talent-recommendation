import { positionSourceNames, showValue, type Change, type Entry } from '../../api/knowledge'
import type { CatalogName, StandardTerm } from '../../api/mappings'

export type EntryLinks = Record<string, StandardTerm[]>
type Attributes = Record<string, string | number | undefined>

export function initialAttributes(catalog: CatalogName, entry?: Entry): Attributes {
  if (!entry) {
    return catalog === 'position' || catalog === 'industry' ? { source: 100, level_no: 1 } : {}
  }
  const values: Attributes = {}
  for (const [field, value] of Object.entries(entry.fields)) {
    if (!Array.isArray(value)) values[field] = value
  }
  return values
}

export function selectedTerms(entry: Entry, field: string): StandardTerm[] {
  const link = entry.relations[field]
  return (
    link?.refs.map((ref, index) => ({
      reference: String(ref),
      label: String(link.labels?.[index] ?? ref),
    })) ?? []
  )
}

export function references(terms: StandardTerm[]) {
  return terms.map(term => term.reference)
}

function sameItems(a: string[], b: string[]) {
  return a.length === b.length && a.every((item, i) => item === b[i])
}

interface Draft {
  label: string
  aliases: string[]
  values: Attributes
  languageTag?: Change['languageTag']
}

interface EditRow {
  field: string
  before: string
  after: string
}

// Derive both the review and the request from the same changes. A missing field
// keeps its value, null clears an attribute, and [] removes all links of one kind.
export function editChanges(
  entry: Entry,
  { label, aliases, values, languageTag }: Draft,
  links: EntryLinks,
  levelNames: string[],
) {
  const patch: Pick<
    Change,
    'label' | 'aliases' | 'languageTag' | 'description' | 'attributes' | 'relations'
  > = {}
  const rows: EditRow[] = []
  function display(field: string, value: string | number | null) {
    if (value == null || value === '') return ''
    if (field === 'source') return positionSourceNames[Number(value)] ?? String(value)
    if (field === 'level_no' && levelNames.length) return levelNames[Number(value) - 1] ?? String(value)
    return showValue(field, value)
  }
  if (label !== entry.label) {
    patch.label = label
    rows.push({ field: 'label', before: entry.label, after: label })
  }
  if (!sameItems(aliases, entry.aliases)) {
    patch.aliases = aliases
    rows.push({ field: 'aliases', before: entry.aliases.join('、'), after: aliases.join('、') })
  }
  if (languageTag && languageTag !== entry.fields.language_tag) {
    patch.languageTag = languageTag
    rows.push({ field: 'language_tag', before: String(entry.fields.language_tag ?? ''), after: languageTag })
  }
  for (const [field, value] of Object.entries(values)) {
    const prior = entry.fields[field] ?? null
    const next = value == null || value === '' ? null : value
    if (Array.isArray(prior) || value === prior || prior === next) continue
    if (field === 'description') patch.description = String(next ?? '')
    else {
      patch.attributes ??= {}
      patch.attributes[field] = next
    }
    rows.push({ field, before: display(field, prior), after: display(field, next) })
  }
  for (const [field, terms] of Object.entries(links)) {
    const prior = selectedTerms(entry, field)
    const refs = references(terms)
    if (sameItems(references(prior), refs)) continue
    patch.relations ??= {}
    patch.relations[field] = refs
    rows.push({
      field,
      before: prior.map(term => term.label).join('、'),
      after: terms.map(term => term.label).join('、'),
    })
  }
  return { patch, rows }
}
