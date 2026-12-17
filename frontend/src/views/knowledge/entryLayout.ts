import { fields, type Directory } from '../../api/knowledge'
import type { CatalogName } from '../../api/mappings'

export const regionLevels = ['', '省级', '地级', '县级']

export function entryLayout(cat: CatalogName) {
  const hasSource = cat === 'position' || cat === 'industry'
  const sourceLabel = cat === 'position' ? '职位来源' : '行业来源'
  const levelNames =
    cat === 'position' ? ['一级 · 职位族', '二级 · 具体职位'] : ['一级 · 行业门类', '二级 · 门类下的行业']
  const hasParent = hasSource || ['skill', 'function', 'major', 'language', 'region'].includes(cat)
  const descriptionLabels: Partial<Record<CatalogName, string>> = {
    position: '岗位描述',
    industry: '行业描述',
    function: '职能描述',
    skill: '释义',
    language: '语言描述',
    company: '主营业务',
  }
  const descriptionField = cat === 'company' ? 'main_business' : 'description'
  const multipleRelations: Record<string, CatalogName> = {}
  if (['position', 'company', 'certificate'].includes(cat)) multipleRelations.industry_json = 'industry'
  if (cat === 'skill') multipleRelations.implies_json = 'skill'
  if (['skill', 'function', 'industry'].includes(cat)) multipleRelations.related_json = cat
  if (cat === 'major') multipleRelations.school_json = 'school'

  const fieldLabels: Record<string, string> = {
    ...fields,
    label: '标准名称',
    aliases: '别名',
    issuer_name: '颁发机构',
    source: sourceLabel,
    level_no: hasSource
      ? cat === 'position'
        ? '职位层级'
        : '行业层级'
      : cat === 'region'
        ? '区划层级'
        : '层级',
    lookup_only: '仅用于检索',
    province_name: '省',
    city_name: '市',
    district_name: '区',
    district_code: '区县代码',
    direct_children: '直接下级',
    description: descriptionLabels[cat] ?? fields.description,
    validity_days: '有效期（天）',
  }

  return {
    hasSource,
    hasParent,
    sourceLabel,
    levelNames,
    descriptionLabel: descriptionLabels[cat],
    descriptionField,
    multipleRelations,
    fieldLabels,
  }
}

export function certificateValidity(row: Directory['list'][number]) {
  const days = row.fields.validity_days
  const months = row.fields.validity_months
  if (days != null && Number(days) > 0) {
    const duration = Number(days)
    return duration % 7 === 0 ? duration / 7 + ' 周' : duration + ' 天'
  }
  if (months == null) return '待核实'
  const duration = Number(months)
  if (duration === 0) return '长期有效'
  const years = Math.floor(duration / 12)
  const remainder = duration % 12
  return [years ? years + ' 年' : '', remainder ? remainder + ' 个月' : ''].filter(Boolean).join(' ')
}
