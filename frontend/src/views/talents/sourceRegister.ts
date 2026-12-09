import type { ProfileDimension, ProfileEvidence, ProfileFeature, TalentPortrait } from '../../api/talents'
import { sharedPortraitDimensions, sharedRiskDimension } from '../../domain/sharedPortrait'
import { basisLabels, catalogLabels, featureLabel, topicLabels } from './portraitFeatures'

export const sourceTypeLabels: Record<ProfileEvidence['sourceType'], string> = {
  resume_basic: '基本资料', resume_education: '教育经历', resume_work_experience: '任职经历',
  resume_project_experience: '项目经历', resume_skill: '技能', resume_language: '语言',
  resume_award: '荣誉', resume_certificate: '证书', resume_intent: '求职意向', resume_self_evaluation: '自我评价',
}
export const categories = {
  ...topicLabels, intent: '求职意向', strength: '优势', risk: sharedRiskDimension.title, historical: '历史补充', catalog: '知识库与榜单', tag: '画像标签',
}
export type Category = keyof typeof categories
const dimensionTopics: Record<ProfileDimension['key'], Category> = {
  position_function: 'role', industry_company: 'industry', skill_method: 'skill', experience: 'experience',
  education: 'education', credential_language: 'language', intent: 'intent',
}

type Field = { label: string; value: string; href?: string }
type Catalog = { key: string; label: string }
type Fact = {
  key: string; title: string; description: string; origin: string; topics: Category[]
  fields: Field[]; catalogs: Catalog[]
}
type Snippet = { text: string; related: string[] }
export type SourceRecord = {
  key: string; ref?: ProfileEvidence; title: string; facts: Fact[]; topics: Category[]
  snippets: Snippet[]; catalogs: (Catalog & { related: string[] })[]; searchable: string
}

export function externalListing(field: ProfileFeature['fields'][number]): Field {
  const { label, value, key } = field
  if (key === 'qsSource' || key === 'listingSource') {
    try {
      const url = new URL(value)
      const hosts = key === 'qsSource' ? ['topuniversities.com'] : ['fortunechina.com', 'fortune.com']
      if (url.protocol === 'https:' && !url.username && !url.password
        && hosts.some(host => url.hostname === host || url.hostname === 'www.' + host)) {
        return { label, value: key === 'qsSource' ? 'QS 世界大学排名' : '《财富》企业榜单', href: url.href }
      }
    } catch { /* Retain malformed historical source text as plain text. */ }
  }
  return { label, value }
}

function fact(title: string, description: string, origin: string, topics: Category[], fields: Field[] = [], catalogs: Catalog[] = []): Fact {
  return { key: JSON.stringify([title, description, origin, topics, fields, catalogs]), title, description, origin, topics, fields, catalogs }
}

function searchText(value: string) {
  return value.normalize('NFKC').toLowerCase()
    .replace(/(?:大学英语(?:四|4)级|cet[\s-]*4)/g, 'cet4')
    .replace(/(?:大学英语(?:六|6)级|cet[\s-]*6)/g, 'cet6')
    .replace(/(?:英语专业(?:四|4)级|tem[\s-]*4)/g, 'tem4')
    .replace(/(?:英语专业(?:八|8)级|tem[\s-]*8)/g, 'tem8')
    .replace(/qs\s*(?:世界(?:大学)?(?:排名)?)?\s*(?:top\s*|前\s*)?(?:100|一百|百)/g, 'qs100')
    .replace(/\s/g, '')
}

export function matchesRecord(record: SourceRecord, query: string, filename: string) {
  const text = record.searchable + searchText(filename)
  return query.trim().split(/\s+/).every(term => text.includes(searchText(term)))
}

export function buildSourceRegister(portrait: TalentPortrait | undefined): SourceRecord[] {
  if (portrait?.state !== 2) return []
  const records = new Map<string, SourceRecord>()

  function add(item: Fact, evidence: ProfileEvidence[]) {
    const refs = evidence.length ? evidence : [undefined]
    for (const ref of refs) {
      const key = ref ? JSON.stringify([ref.resumeId, ref.revision, ref.sourceType, ref.recordId]) : item.key
      let row = records.get(key)
      if (!row) {
        row = { key, ref, title: item.title, facts: [], snippets: [], catalogs: [], topics: [], searchable: '' }
        records.set(key, row)
      }
      if (!row.facts.some(f => f.key === item.key)) row.facts.push(item)
      for (const topic of item.topics) if (!row.topics.includes(topic)) row.topics.push(topic)
      for (const catalog of item.catalogs) {
        let link = row.catalogs.find(entry => entry.key === catalog.key)
        if (!link) {
          link = { ...catalog, related: [] }
          row.catalogs.push(link)
        }
        if (!link.related.includes(item.origin)) link.related.push(item.origin)
      }
      if (ref?.snippet.trim()) {
        const text = ref.snippet.trim()
        let snippet = row.snippets.find(quote => quote.text === text)
        if (!snippet) {
          snippet = { text, related: [] }
          row.snippets.push(snippet)
        }
        if (!snippet.related.includes(item.title)) snippet.related.push(item.title)
      }
    }
  }

  const features = [...(portrait.featureGroups ?? []).flatMap(group => group.items), ...(portrait.featuredFeatures ?? [])]
  for (const item of features) {
    const topics: Category[] = [item.groupKey]
    if (item.historical) topics.push('historical')
    if (item.catalogRefs.length) topics.push('catalog')
    const catalogs = item.catalogRefs.map(ref => ({
      key: ref.catalog + ':' + ref.reference,
      label: catalogLabels[ref.catalog] + '词条 · ' + ref.label + ' #' + ref.reference,
    }))
    add(fact(featureLabel(item), item.value, basisLabels[item.basis], topics, item.fields.map(externalListing), catalogs), item.evidence)
  }
  for (const dimension of portrait.dimensions ?? []) {
    for (const item of dimension.items) {
      const topics: Category[] = [dimensionTopics[dimension.key]]
      if (item.historical) topics.push('historical')
      const fields: Field[] = (item.fields ?? []).map(field => ({ label: field.label, value: field.value }))
      if (item.conceptCode) fields.push({ label: '标准概念', value: item.conceptCode })
      if (item.disclosedLevelText) fields.push({ label: '披露等级', value: item.disclosedLevelText })
      else if (item.disclosedLevel != null) fields.push({ label: '披露等级', value: String(item.disclosedLevel) })
      add(fact(item.label, item.detail, sharedPortraitDimensions.find(entry => entry.key === dimension.key)?.title ?? dimension.label, topics, fields), item.evidence)
    }
  }
  for (const tag of portrait.tags ?? []) {
    const catalogs = tag.conceptCode ? [{
      key: JSON.stringify([tag.tagType, tag.conceptCode]),
      label: tag.category + '词条 · ' + tag.name + ' #' + tag.conceptCode,
    }] : []
    for (const ref of tag.evidence) {
      const topics: Category[] = ['tag']
      if (ref.supplementId) topics.push('historical')
      if (catalogs.length) topics.push('catalog')
      const fields: Field[] = []
      if (ref.supplementId) fields.push({ label: '补充采纳', value: '#' + ref.supplementId })
      if (ref.confidence != null) fields.push({ label: '原文支持度', value: Number((ref.confidence * 100).toFixed(1)) + '%' })
      add(fact(tag.name, '', tag.category + '标签', topics, fields, catalogs), [ref])
    }
  }
  for (const [key, rows] of [['strength', portrait.strengths], ['risk', portrait.risks]] as const) {
    for (const item of rows ?? []) add(fact(item.title, item.detail, categories[key], [key]), item.evidence)
  }

  for (const check of portrait.riskAssessment?.checks ?? []) {
    for (const item of check.items) add(fact(item.title, item.detail, check.label, ['risk']), item.evidence)
    for (const item of check.contextItems ?? []) add(fact(item.title, item.detail, check.label + ' · 相关背景', ['experience']), item.evidence)
  }

  for (const row of records.values()) {
    const ref = row.ref
    // Each field is searchable, including fields hidden behind a disclosure.
    const parts = ref ? [ref.resumeId, ref.sourceType, ref.recordId, sourceTypeLabels[ref.sourceType], '修订' + ref.revision] : []
    parts.push(...row.topics.map(t => categories[t]), ...row.snippets.map(q => q.text))
    for (const item of row.facts) {
      parts.push(item.title, item.description, item.origin, ...item.catalogs.map(entry => entry.label))
      for (const field of item.fields) parts.push(field.label, field.value, field.href ?? '')
      if (item.fields.some(field => field.label === 'QS 世界排名') && /QS.*前\s*(100|百)/i.test(item.description)) parts.push('QS100')
    }
    row.searchable = searchText(parts.join('\n'))
  }
  return Array.from(records.values())
}

export function factDescription(row: SourceRecord, item: Fact) {
  const value = item.description.trim()
  if (!value || value === item.title || row.snippets.some(quote => quote.text === value)) return ''
  const get = (label: string) => item.fields.find(field => field.label === label)?.value
  if (item.origin === basisLabels.school_directory) {
    const year = get('QS 榜单届次'), rank = get('QS 世界排名')
    const ranking = year && rank ? 'QS 世界前100（' + year + ' 年，' + rank + '）' : ''
    if ([get('院校目录属性'), ranking].filter(Boolean).join('、') === value) return ''
  }
  if (item.origin === basisLabels.employer_distinction) {
    const name = get('榜单'), year = get('榜单届次'), rank = get('企业排名')
    if (name && year && rank && value === year + ' 年' + name + '第 ' + rank + ' 名') return ''
  }
  const fields = new Set(item.fields.map(field => field.value))
  return value.split(/\s*[·、]\s*/u).every(part => fields.has(part)) ? '' : value
}
