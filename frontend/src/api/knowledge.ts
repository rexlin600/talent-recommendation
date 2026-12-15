import type { components } from './schema'
import type { CatalogName } from './mappings'
import { createApi, withQuery } from './client'

export const catalogs: Record<CatalogName, string> = {
  position: '岗位',
  skill: '技能',
  industry: '行业',
  function: '职能',
  company: '企业',
  certificate: '证书',
  language: '语言',
  region: '地区',
  school: '学校',
  major: '专业',
}
export const states = ['', '启用', '停用', '待确认']
export const origins = ['', '公开标准', '模型生成', '业务抽取', '人工维护']
export const methods: Record<string, string> = {
  alias: '别名命中',
  name: '标准名称',
  rule: '规则判定',
  judge: '模型判断',
  manual: '人工决策',
  direct: '直接引用',
  auto: '历史自动映射',
}
export const issues: Record<string, string> = {
  synonym: '疑似同义',
  duplicate: '疑似重复',
  new: '新词核实',
  ambiguous: '同名消歧',
  ownership: '证据归属',
  category: '分类不明',
  identity: '实体核实',
  hard: '硬条件核实',
}
export const fields: Record<string, string> = {
  parent_code: '直接上级',
  standard_code: '归一目标',
  related_json: '相关词条',
  implies_json: '蕴含技能',
  function_json: '适用职能',
  industry_json: '适用行业',
  school_json: '开设院校',
  school_code: '学校编码',
  skill_kind: '技能类别',
  source: '渠道编号',
  description: '释义',
  level_no: '层级',
  review_note: '审核说明',
  popularity: '常见度',
  review_status: '审核状态',
  language_kind: '语言类别',
  company_code: '企业编码',
  unified_code: '统一社会信用代码',
  main_business: '主营业务',
  fortune_cn_year: '财富中国年度',
  fortune_cn_rank: '财富中国排名',
  fortune_global_year: '财富世界年度',
  fortune_global_rank: '财富世界排名',
  country_code: '国家或地区',
  province_code: '省级代码',
  city_code: '城市代码',
  school_category: '学校类别',
  school_level: '办学层次',
  is_985: '985',
  is_211: '211',
  is_double: '双一流',
  qs_rank: 'QS 排名',
  qs_year: 'QS 年度',
  catalog_kind: '专业目录',
  issuer_name: '颁发单位',
  certificate_type: '证书类型',
  usage_scope: '适用范围',
  validity_months: '有效期（月）',
}
export function showValue(k: string, v: Entry['fields'][string]) {
  const codes: Record<string, string> = {
    SKILL: '专业技能',
    TOOL: '工具',
    METHOD: '方法',
    EXPERIENCE: '经历能力',
    CONDITION: '条件术语',
  }
  const enums: Record<string, string[]> = {
    certificate_type: ['', '职业资格', '专业认证', '其他证书'],
    usage_scope: ['', '通用', '特定行业'],
    review_status: ['待审', '通过', '驳回'],
  }
  if (k.startsWith('is_')) return Number(v) ? '是' : '否'
  if (k === 'skill_kind') return codes[String(v)] || v
  return enums[k]?.[Number(v)] || (Array.isArray(v) ? v.join('、') : String(v))
}
export type Change = components['schemas']['ChangeTerm']
export interface Reference {
  catalog: CatalogName
  reference: string
}
export type Entry = components['schemas']['DirectoryDetail']
export type Directory = components['schemas']['DirectoryResult']
export type Source = components['schemas']['DirectorySource']
export type Sources = components['schemas']['DirectorySources']
export type PairAction = components['schemas']['ResolvePair']
export type Pair = components['schemas']['PendingPair']
export type Pairs = components['schemas']['PendingPairs']

type Params = Record<string, string | number | undefined>
const { get, send } = createApi('/v1/knowledge')
export const query = <T>(path: string, params: Params, signal?: AbortSignal) =>
  get<T>(withQuery(path, params), signal)
export const changeEntry = (body: Change) =>
  send<components['schemas']['ChangedTerm']>('/entry', 'POST', body)
export const createEntry = (data: components['schemas']['CreateEntry']) =>
  send<components['schemas']['CreatedTerm']>('/directory', 'POST', data)
export const decidePair = (data: PairAction) =>
  send<components['schemas']['PairReceipt']>('/pairs', 'POST', data)
