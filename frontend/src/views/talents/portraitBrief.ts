import type { ProfileFeature as Feature, ProfileFinding, TalentDetail, TalentPortrait } from '../../api/talents'
import { featureLabel } from './portraitFeatures'

export type Facet = 'education' | 'industry' | 'employer' | 'language' | 'credential' | 'skill' | 'management'
export type Capsule = { facet: Facet; label: string; note: string; tags: string[] }
export type Direction = { name: string; context: string; action: string; source: string }
export type Practice = { label: string; text: string; context: string; source: string }
export type Question = { title: string; text: string }

export const facetLabels: Record<Facet, string> = {
  education: '院校', industry: '行业', employer: '名企背景', language: '语言', credential: '资质', skill: '技能', management: '组织实践',
}
const value = (f: Feature, key: string) => f.fields.find(field => field.key === key)?.value?.trim() || ''
const sourceKey = (f: Feature) => {
  const e = f.evidence[0]
  return e ? [e.resumeId, e.revision, e.sourceType, e.recordId].join('/') : ''
}
const canonical = (s: string) => s.normalize('NFKC').replace(/[\s、，。;；:：]/g, '').toLowerCase()
const roleKey = (s: string) => canonical(s).replace(/[（(](?:实习|实习生)[)）]$/, '')
const quantitative = /\d+(?:[.%％万千百元场项条个次家人]|\+)|[一二三四五六七八九十]+场/
const genericTitle = /^(?:项目经历|项目经验|工作经历|任职经历|项目|工作|任职|职责|团队|角色)$/

const actionVerb = /负责|完成|设计|协调|优化|策划|实现|执行|调整|编写|测试|管理|编辑|监测|提升|降低|对接|跟进|处理|推进|交付|培训|组织|授课|制作|参与|核对|使用|导出|整理|配合|验证|迭代|绘制|开发|沟通|复盘|取得|输出/
const setting = /^(?:项目(?:描述|简介|介绍|背景|位于)|所在地点|位于|地处|坐落|高层加洋房|负责模块[:：])/
function sentence(text: string, focusAction = false) {
  const lines = text.split(/[\n；;。！!]+/).map(s => s.trim().replace(/^(?:[-•●]|\(?\d{1,2}[.)、．]|\d{1,2}\s+(?=[\u4e00-\u9fff]))\s*/, ''))
  const useful = lines.filter(s => s.length > 3 && !/[:：]$/.test(s))
  const actionable = focusAction ? useful.filter(s => actionVerb.test(s) && !setting.test(s)) : useful
  const line = (focusAction && actionable.find(s => quantitative.test(s))) || actionable[0] || ''
  return line.length > 105 ? line.slice(0, 104) + '…' : line
}

function directions(facts: Feature[], detail: TalentDetail) {
  const experiences = facts.filter(f => f.basis === 'work_record' || f.basis === 'project_record')
  const records = facts.filter(f => f.basis === 'role_record').map(f => {
    const name = value(f, 'rawRole')
    const source = sourceKey(f)
    const exp = experiences.find(e => source && sourceKey(e) === source)
    const context = value(f, 'project') || value(f, 'company')
    const action = exp ? sentence(value(exp, 'outcome')) || sentence(value(exp, 'responsibilities'), true) : ''
    const rank = (name === detail.position ? 10 : 0) + (action ? 2 : 0)
    return { name, context, action, source, rank }
  }).filter(f => f.name && (f.context || f.action) && !genericTitle.test(f.name)
    && !(/大学|学院|学生会|校主持人团|院文工团/.test(f.context) && /^(?:团长|队长|主持队队长|部长|班长|学生会主席)$/.test(f.name)))
  const result: Direction[] = []
  for (const record of records.sort((a, b) => b.rank - a.rank)) {
    if (!result.some(other => roleKey(other.name) === roleKey(record.name))) result.push(record)
    if (result.length === 2) break
  }
  return result
}

function capsules(facts: Feature[]) {
  const result: Capsule[] = []
  function add(facet: Facet, label: string, note = '', tags: string[] = []) {
    if (label && !result.some(i => i.facet === facet && canonical(i.label + i.note + i.tags) === canonical(label + note + tags))) {
      result.push({ facet, label, note, tags })
    }
  }
  const stated = new Map<string, Map<string, string>>()
  // Put formal qualifications and current levels ahead of bare names.
  const priority: Partial<Record<Feature['basis'], number>> = {
    school_directory: 0, employer_distinction: 1, resume_industry: 2, company_directory: 2, project_context: 2,
    people_management: 3, project_lead: 4, skill_declared: 5, skill_practice: 6, language_record: 7, exam_certificate: 8,
  }
  for (const f of [...facts].sort((a, b) => (priority[a.basis] ?? 9) - (priority[b.basis] ?? 9))) {
    switch (f.basis) {
      case 'school_directory': {
        const labels = value(f, 'schoolAttributes').split('、').map(s => s.replace(/\s/g, '')).filter(s => ['985工程','211工程','双一流'].includes(s))
        const rank = /^(并列)?第\s*(\d{1,3})\s*名$/.exec(value(f, 'qsRank'))
        const edition = value(f, 'qsEdition')
        let annotation = ''
        if (rank && Number(rank[2]) >= 1 && Number(rank[2]) <= 100 && /^\d{4}$/.test(edition) && value(f, 'qsSource')) {
          labels.push('QS100')
          annotation = edition + ' 年 · ' + value(f, 'qsRank')
        }
        if (labels.length) add('education', f.label, annotation, labels.map(s => s.replace('工程', '')))
        break
      }
      case 'employer_distinction': {
        const company = value(f, 'company'), listing = value(f, 'listing'), year = value(f, 'listingYear')
        if (company && listing && /^\d{4}$/.test(year) && value(f, 'listingSource')) {
          const rank = value(f, 'listingRank')
          add('employer', company, [year + ' ' + listing, rank ? '第 ' + rank + ' 名' : ''].filter(Boolean).join(' · '))
        }
        break
      }
      case 'resume_industry': case 'company_directory': case 'project_context':
        add('industry', f.label, f.basis === 'project_context' ? '项目场景' : '任职行业')
        break
      case 'people_management': {
        const classified = f.fields.find(field => field.key === 'peopleActions')
        const actions = classified ? classified.value.split('、').map(s => s.trim())
          : [f.label === '直接下属' ? '团队管理' : f.label]
        const confirmed = [...new Set(actions.filter(a => a === '团队管理' || a === '人员带教'))]
        for (const action of confirmed) {
          add('management', action, confirmed.length === 1 ? value(f, 'managedScope') : '')
        }
        break
      }
      case 'project_lead': add('management', '项目统筹'); break
      case 'collaboration': add('management', '协作实践'); break
      case 'skill_declared': {
        const level = value(f, 'level') || '等级未披露'
        const names = stated.get(level) ?? new Map<string, string>()
        const key = canonical(f.label)
        if (!names.has(key)) names.set(key, f.label)
        stated.set(level, names)
        break
      }
      case 'skill_practice': add('skill', f.label, value(f, 'project') ? '项目使用' : '任职实践'); break
      case 'language_record': if (value(f, 'level')) add('language', f.label, value(f, 'level')); break
      case 'exam_certificate': case 'credential': {
        const label = featureLabel(f)
        // A language disclosure and its matching exam certificate can describe the same grade.
        const grade = /普通话.*?([一二三]级[甲乙]等)/.exec(label + f.value)?.[1]
        if (grade) add('language', '普通话', grade)
        else add(f.basis === 'exam_certificate' ? 'language' : 'credential', label, f.basis === 'exam_certificate' ? '考试证书' : '')
        break
      }
      case 'award': add('credential', f.label, '荣誉'); break
    }
  }
  for (const [grade, names] of stated) {
    for (const name of names.values()) add('skill', name, grade + ' · 自述')
  }
  return result
}

function practiceRecords(facts: Feature[], roles: Direction[]) {
  const chosen: Practice[] = []
  const covered = new Set(roles.filter(r => r.action).map(r => r.source))
  const candidates = facts.flatMap(f => {
    const outcome = f.basis === 'outcome'
    const skill = f.basis === 'skill_practice'
    const project = f.basis === 'project_record'
    const job = f.basis === 'work_record'
    if (!(outcome || skill || project || job)) return []
    const source = sourceKey(f)
    const text = sentence(value(f, 'outcome') || (outcome ? f.value : '')) ||
      sentence(value(f, 'practice'), true) || sentence(value(f, 'responsibilities'), true) || sentence(value(f, 'activity'), true)
    if (!text || text.length < 6) return []
    const context = value(f, 'project') || value(f, 'company')
    const label = (genericTitle.test(f.label) ? context : f.label) || '任职实践'
    const rank = (outcome ? 5 : 0) + (quantitative.test(text) ? 3 : 0) + (skill || project ? 1 : 0)
    return [{ label, text: text.startsWith(label + '：') ? text.slice(label.length + 1) : text, context: label === context ? '' : context, source, rank }]
  })
  for (const p of candidates.sort((a, b) => b.rank - a.rank)) {
    if (!p.source || (covered.has(p.source) && !quantitative.test(p.text))) continue
    const text = canonical(p.text)
    if ([...roles.map(r => r.action), ...chosen.map(i => i.text)].some(other => other && canonical(other).includes(text))) continue
    chosen.push(p)
    covered.add(p.source)
    if (chosen.length === 3) break
  }
  return chosen
}

function questions(risks: ProfileFinding[]) {
  const result: Question[] = []
  const groups = new Map<string, ProfileFinding[]>()
  for (const risk of risks) groups.set(risk.code, [...groups.get(risk.code) ?? [], risk])
  for (const [code, findings] of groups) {
    if (code === 'SKILL_PRACTICE_TO_VERIFY') {
      result.push({ title: '技能应用', text: '可请候选人举例说明，曾在哪项任务中用到自述技能、承担了什么工作。' })
    } else {
      const titles = [...new Set(findings.map(f => f.title))]
      const more = titles.length > 2 ? '等 ' + titles.length + ' 项' : ''
      result.push({ title: code === 'PERIOD_ORDER' ? '经历时间' : code.startsWith('CERTIFICATE_') ? '证书状态' : '进一步确认', text: titles.slice(0, 2).join('；') + more })
    }
  }
  return result
}

export function buildPortraitBrief(portrait: TalentPortrait, detail: TalentDetail) {
  const facts = (portrait.featureGroups ?? []).flatMap(g => g.items).filter(i => !i.historical)
  const roles = directions(facts, detail)
  const features = capsules(facts)
  const practices = practiceRecords(facts, roles)
  if (!portrait.featureGroups?.length) {
    for (const dimension of portrait.dimensions ?? []) {
      const skill = dimension.key === 'skill_method'
      if (!skill && dimension.key !== 'credential_language') continue
      for (const item of dimension.items) {
        if (item.historical || !item.evidence.length) continue
        const language = item.evidence.some(row => row.sourceType === 'resume_language')
        if (!skill && !language) continue
        const grade = item.disclosedLevelText || ['', '了解', '掌握', '熟练', '精通', '专家'][item.disclosedLevel ?? 0] || ''
        const practice = item.evidence.some(row => row.sourceType === 'resume_work_experience' || row.sourceType === 'resume_project_experience')
        const note = grade || (practice ? '实际使用' : '')
        if (note && !features.some(f => canonical(f.label + f.note) === canonical(item.label + note))) {
          features.push({ facet: skill ? 'skill' : 'language', label: item.label, note, tags: [] })
        }
      }
    }
    for (const f of portrait.strengths ?? []) {
      const text = sentence(f.detail)
      if (text && !practices.some(p => p.text === text)) practices.push({ label: f.title, text, context: '', source: '' })
      if (practices.length === 3) break
    }
  }
  return { roles, features, practices, questions: questions(portrait.risks ?? []), intent: detail.expectedTitle?.trim() || '' }
}
export type PortraitBrief = ReturnType<typeof buildPortraitBrief>
