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
const codePrefixes: Partial<Record<CatalogName, string>> = {
  position: 'ZW',
  industry: 'HY',
  function: 'FN',
  skill: 'SK',
  language: 'LA',
  major: 'MA',
  certificate: 'CE',
}

export function newRequestKey() {
  if (typeof crypto.randomUUID === 'function') return crypto.randomUUID()
  const bytes = crypto.getRandomValues(new Uint8Array(16))
  bytes[6] = (bytes[6]! & 15) | 64
  bytes[8] = (bytes[8]! & 63) | 128
  const hex = Array.from(bytes, value => value.toString(16).padStart(2, '0')).join('')
  return [hex.slice(0, 8), hex.slice(8, 12), hex.slice(12, 16), hex.slice(16, 20), hex.slice(20)].join('-')
}

export function entryCodeRule(catalog: CatalogName) {
  if (catalog === 'company') return { pattern: '[0-9A-Z]{18}', length: 18, hint: '18 位统一社会信用代码' }
  const prefix = codePrefixes[catalog]
  if (!prefix) return undefined
  return {
    pattern: prefix + '[A-Z0-9]{10}',
    length: 12,
    hint: prefix + ' 开头，后接 10 位大写字母或数字，留空自动生成',
  }
}

export function directoryCode(row: Directory['list'][number]) {
  return String(row.fields.concept_code || row.fields.school_code || row.reference)
}

export const languageKinds = ["语言", "宏语言", "标准语", "方言区", "方言", "地区称谓"] as const
export const languageTags = ["大语种", "小语种", "方言", "标准语"] as const
export const states = ['', '启用', '停用', '待确认']
export const origins = ['', '公开标准', '模型生成', '业务抽取', '人工维护']
export type SkillKind = components['schemas']['SkillCandidate']['kind']
export const skillKinds: Record<SkillKind, string> = {
  SKILL: '专业技能',
  TOOL: '工具',
  METHOD: '方法',
  EXPERIENCE: '经验',
  CONDITION: '条件术语',
}
export const relationTypes: Record<string, string> = {
  standard_code: 'EQUIVALENT',
  parent_code: 'BROADER',
  related_json: 'RELATED',
  implies_json: 'IMPLIES',
  industry_json: 'INDUSTRY_OF',
  function_json: 'FUNCTION_OF',
  school_json: 'OFFERED_BY',
}
export const relationLabels: Record<string, string> = {
  EQUIVALENT: '等价',
  BROADER: '从属',
  RELATED: '关联',
  IMPLIES: '蕴含',
  INDUSTRY_OF: '关联行业',
  FUNCTION_OF: '关联职能',
  OFFERED_BY: '开设院校',
}
// Knowledge catalog source codes, distinct from résumé intake-channel codes.
export const knowledgeChannelNames: Record<number, string> = {
  10: 'BOSS 直聘',
  11: '58 同城',
  12: '智联招聘',
  13: '鱼泡直聘',
  14: '拉勾网',
  15: '猎聘',
  16: '前程无忧',
  17: '赶集网',
  18: 'Job Radar',
  19: 'JobResearchHub',
  20: '中华英才网',
  21: '中智招聘网',
  22: 'DAIJOB',
  23: '店长直聘',
  24: '597 直聘',
  25: '中国公共招聘网',
  26: '国聘',
  27: '高校人才网',
  28: '汇博招聘',
  29: 'Indeed',
  30: '卓博人才网',
  31: '兼职猫',
  32: '就业在线',
  33: 'LinkedIn',
  34: '脉脉',
  35: 'MYNAVI',
  36: '南方人才网',
  37: '牛客',
  38: '国家大学生就业服务平台',
  39: '齐鲁人才网',
  40: 'SEEK',
  41: '实习僧',
  42: '应届生求职网',
  43: '一览英才网',
  44: '智通直聘',
}
export const positionSourceNames: Record<number, string> = { ...knowledgeChannelNames, 100: '其他' }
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
  industry_json: '关联行业',
  school_json: '开设院校',
  concept_code: '词条编码',
  school_code: '学校编码',
  skill_kind: '技能类别',
  source: '渠道编号',
  description: '释义',
  level_no: '层级',
  language_tag: '语种',
  search_aliases: '检索别名',
  company_code: '企业编码',
  unified_code: '统一社会信用代码',
  main_business: '主营业务',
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
  validity_days: '有效期（天，与月数二选一）',
}
export function showValue(k: string, v: Entry['fields'][string]) {
  const enums: Record<string, string[]> = {
    certificate_type: ['', '职业资格', '专业认证', '其他证书'],
    usage_scope: ['', '通用', '特定行业'],
  }
  if (k.startsWith('is_')) return Number(v) ? '是' : '否'
  if (k === 'skill_kind') return skillKinds[String(v) as SkillKind] || String(v)
  return enums[k]?.[Number(v)] || (Array.isArray(v) ? v.join('、') : String(v))
}
export type Change = components['schemas']['ChangeTerm']
export interface Reference {
  catalog: CatalogName
  reference: string
}
export type TermHistory = components['schemas']['TermHistory']
export type Entry = components['schemas']['DirectoryDetail']
export type Directory = components['schemas']['DirectoryResult']

type Params = Record<string, string | number | undefined>
const { get, send } = createApi('/v1/knowledge/management')
export type EntryCreation = components['schemas']['CreateEntry']
export const createEntry = (data: EntryCreation) =>
  send<components['schemas']['CreatedTerm']>('/directory', 'POST', data)
export const query = <T>(path: string, params: Params, signal?: AbortSignal) =>
  get<T>(withQuery(path, params), signal)
export const changeEntry = (body: Change) =>
  send<components['schemas']['ChangedTerm']>('/entry', 'POST', body)

export type CandidateBatchReceipt = { applied: number; skipped?: number; conflicts: { reference?: string; code?: string; reason: string }[] }
type CandidateAction = components['schemas']['CandidateBatchDecision']['action']
type CandidateSnapshotAction = Exclude<CandidateAction, 'merge'>
export type CandidateScopeFilters = {
  parentCode?: string
  skillKind?: SkillKind | ''
  languageTag?: string
  q?: string
  origin?: string
  source?: string
  reference?: string
  evidence?: string
}
export const previewCandidateAction = (body: {
  catalog: CatalogName
  action: CandidateSnapshotAction
  state: number
  filters: Omit<CandidateScopeFilters, 'origin' | 'source'> & { origin?: number; source?: number }
}) => send<{ total: number; token: string }>('/candidates/batch-preview', 'POST', body)
export const decideCandidates = (body:
  | { catalog: CatalogName; action: CandidateSnapshotAction; token: string }
  | {
      catalog: CatalogName
      action: CandidateAction
      references: string[]
      revisions?: Record<string, number>
      targetReference?: string
    },
) => send<CandidateBatchReceipt>('/candidates/batch-decisions', 'POST', body)
