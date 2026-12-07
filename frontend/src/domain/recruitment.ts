export interface Profile {
  name: string
  city: string
  gender: string
  age: string
  phone: string
  email: string
  wechat: string
  role: string
  company: string
  years: string
  degree: string
  school: string
  major: string
  intent: string
  expectedCity: string
  salary: string
  availability: string
  arrival: string
  workType: string
  industry: string
  skills: string
  work: string
  education: string
  projects: string
  certificates: string
  tools: string
  languages: string
  selfReview: string
}

export type ResumeStatus = '解析中' | '待复核' | '待确认' | '异常' | '已入库' | '标记无效'
export type ProfileStatus = '待构建' | '已就绪' | '待更新'

export interface Version<T> {
  number: number
  at: string
  reason: string
  data: T
}

export interface History {
  at: string
  action: string
  reason: string
  actor?: string
  result?: string
}

export interface Resume {
  id: string
  fileName: string
  attachment: boolean
  source: string
  at: string
  parsedAt: string
  parseDurationMs?: number
  status: ResumeStatus
  batchId: string
  personId: string
  confirmed: number | null
  raw: string
  evidence: Partial<Record<keyof Profile, string>>
  versions: Version<Profile>[]
  history: History[]
}

export interface Batch {
  id: string
  at: string
  source: string
  resumeIds: string[]
}

export interface Talent {
  id: string
  data: Profile
  state: '活跃' | '冻结'
  profile: ProfileStatus
  sourceId: string
  notes: string
  updatedAt: string
  history: History[]
}

export interface JobData {
  title: string
  company: string
  city: string
  owner: string
  source: string
  jd: string
  required: string
  preferred: string
  weights: { name: string; value: number }[]
}

export interface Job {
  id: string
  state: '待确认' | '招聘中' | '已暂停' | '已关闭'
  confirmed: number | null
  versions: Version<JobData>[]
}

export interface Recruitment {
  resumes: Resume[]
  batches: Batch[]
  talents: Talent[]
  jobs: Job[]
}

export const channels = ['猎聘', 'Boss 直聘', '员工内推', '招聘邮箱', '官网投递', '本地导入']
export const degrees = ['高中', '大专', '本科', '硕士', '博士']
export const availability = ['求职中', '在看机会', '在职中', '已离职可到岗', '暂不考虑', '未知']
export const resumeStates: ResumeStatus[] = ['解析中', '待复核', '待确认', '异常', '已入库', '标记无效']
export const jobStates: Job['state'][] = ['待确认', '招聘中', '已暂停', '已关闭']

export const blankProfile = (): Profile => ({
  name: '', city: '', gender: '', age: '', phone: '', email: '', wechat: '', role: '', company: '', years: '',
  degree: '', school: '', major: '', intent: '', expectedCity: '', salary: '', availability: '', arrival: '', workType: '',
  industry: '', skills: '', work: '', education: '', projects: '', certificates: '', tools: '', languages: '', selfReview: '',
})

export const blankJob = (): JobData => ({
  title: '', company: '', city: '', owner: '', source: 'JD 录入', jd: '', required: '', preferred: '',
  weights: [
    { name: '行业', value: 15 }, { name: '职能', value: 20 }, { name: '技能', value: 30 },
    { name: '经历', value: 15 }, { name: '地点', value: 5 }, { name: '意向', value: 10 },
    { name: '新近性', value: 5 },
  ],
})

export const now = () => new Date().toISOString()
export const newId = (prefix: string) => prefix + '-' + crypto.randomUUID().slice(0, 12).toUpperCase()
export const current = <T>(item: { versions: Version<T>[] }) => item.versions[item.versions.length - 1]!
export const terms = (value: string) => value.split(/[,，、\n]+/).map(part => part.trim()).filter(Boolean)
export const lines = (value: string) => value.split('\n').map(part => part.trim()).filter(Boolean)
export const normalize = (value: string) => value.normalize('NFKC').trim().toLocaleLowerCase('zh-CN')
export const matches = (query: string, ...fields: string[]) =>
  normalize(query).split(/\s+/).every(word => fields.some(field => normalize(field).includes(word)))

export function timestamp(value: string) {
  if (!value) return ['', '']
  const [date = '', time = ''] = new Date(value).toLocaleString('sv-SE', { timeZone: 'Asia/Shanghai' }).split(' ')
  return [date.replaceAll('-', '/'), time]
}

export const dateLabel = (value: string) => timestamp(value).join(' ').trim()
export function maskPhone(value: string) {
  if (!value) return ''
  const digits = value.replace(/\D/g, '')
  return digits.length >= 11 ? digits.slice(-11, -8) + '****' + digits.slice(-4) : '****'
}

export function maskEmail(value: string) {
  if (!value) return ''
  const at = value.lastIndexOf('@')
  return at > 0 ? value[0] + '***' + value.slice(at) : '****'
}

export function statusTone(status: string) {
  if (['已入库', '活跃', '正常', '已就绪', '招聘中', '已确认', '已生成', '可用', '成功'].includes(status)) return 'positive'
  if (['待确认', '待解析', '待执行', '待生成', '草稿', '排队'].includes(status)) return 'pending'
  if (['待复核', '待构建', '待更新', '暂停', '已暂停', '待核对', '已合并'].includes(status)) return 'warning'
  if (['异常', '解析失败', '生成失败', '失败', '停用', '无效'].includes(status)) return 'danger'
  if (['解析中', '生成中', '执行中', '推理中'].includes(status)) return 'progress'
  return 'neutral'
}

type ProfileField = { key: keyof Profile; label: string }

export const profileGroups: { title: string; fields: ProfileField[] }[] = [
  { title: '基本信息', fields: [
    { key: 'name', label: '姓名' }, { key: 'gender', label: '性别' }, { key: 'age', label: '年龄' },
    { key: 'city', label: '当前城市' }, { key: 'phone', label: '手机号' },
    { key: 'email', label: '邮箱' }, { key: 'wechat', label: '微信号' },
  ] },
  { title: '求职意向', fields: [
    { key: 'intent', label: '期望岗位' }, { key: 'expectedCity', label: '期望城市' },
    { key: 'salary', label: '期望薪资' }, { key: 'availability', label: '求职状态' },
    { key: 'arrival', label: '到岗时间' }, { key: 'workType', label: '工作性质' },
  ] },
  { title: '教育经历', fields: [
    { key: 'degree', label: '最高学历' }, { key: 'school', label: '院校' },
    { key: 'major', label: '专业' }, { key: 'education', label: '教育经历' },
  ] },
  { title: '工作经历', fields: [
    { key: 'role', label: '最近岗位' }, { key: 'company', label: '任职公司' },
    { key: 'years', label: '工作年限' }, { key: 'industry', label: '行业' }, { key: 'work', label: '工作经历' },
  ] },
  { title: '项目经历', fields: [{ key: 'projects', label: '项目经历' }] },
  { title: '证书与技能', fields: [
    { key: 'certificates', label: '证书' }, { key: 'skills', label: '技能' }, { key: 'tools', label: '工具' }, { key: 'languages', label: '语言' },
  ] },
  { title: '自我评价', fields: [{ key: 'selfReview', label: '自我评价' }] },
]

export const displayProfile = profileGroups.flatMap(group => group.fields)
export const privateProfileFields: (keyof Profile)[] = ['phone', 'email', 'wechat']
export const historyFields: (keyof Profile)[] = ['work', 'education', 'projects']
export const credentialFields: (keyof Profile)[] = ['skills', 'certificates', 'tools', 'languages']
const repeatedFields = [...historyFields, ...credentialFields]

export function completeProfiles(state: Recruitment) {
  function complete(profile: Profile) {
    for (const { key } of displayProfile) profile[key] = String(profile[key] ?? '')
  }
  for (const resume of state.resumes) for (const version of resume.versions) complete(version.data)
  for (const talent of state.talents) complete(talent.data)
  return state
}

export function maskWechat(value: string) {
  return value.length > 4 ? value.slice(0, 2) + '****' + value.slice(-2) : value ? '****' : ''
}

export function profileValue(key: keyof Profile, value: string) {
  if (key === 'phone') return maskPhone(value)
  if (key === 'email') return maskEmail(value)
  if (key === 'wechat') return maskWechat(value)
  if (key === 'age' && value) return value + ' 岁'
  if (key === 'years' && value) return value + ' 年'
  return value
}

export function maskResumeText(value: string) {
  return value
    .replace(/(?<!\d)(?:\+?86[ -]?)?1[3-9]\d(?:[ -]?\d){8}(?!\d)/g, maskPhone)
    .replace(/[\w.%+-]+@[\w.-]+\.[a-z]{2,}/gi, maskEmail)
    .replace(/^(\s*(?:(?:联系|移动)?电话|手机号?|邮箱|电子邮件|微信号?|we(?:chat|ixin)|e-?mail|phone|mobile)\s*[:：]\s*)(.+)$/gim,
      (line, label: string, body: string) => /^[\w@.]*\*{3,}[\w@.]*$/.test(body) ? line : label + '****')
}

const aliases: Partial<Record<keyof Profile, string[]>> = {
  name: ['候选人'], city: ['城市'], phone: ['手机', '电话', '联系电话'], email: ['电子邮箱', 'Email'], wechat: ['微信', 'WeChat'], role: ['岗位', '当前岗位', '职位', '当前职位', '最近职位'],
  company: ['公司', '当前公司'], degree: ['学历', '学位'], school: ['学校'], years: ['工作经验'],
  intent: ['求职意向', '期望职位'], expectedCity: ['意向城市'], availability: ['到岗状态'], arrival: ['预计到岗', '到岗周期'], workType: ['用工性质'], languages: ['语言能力'],
  skills: ['专业技能'], certificates: ['证书与成果', '证书 / 成果'], tools: ['软件工具', '常用工具'],
}

export function extractText(raw: string) {
  const data = blankProfile()
  const evidence: Resume['evidence'] = {}
  for (const line of lines(raw)) {
    const part = line.match(/^\s*([^:：]{1,16})[:：]\s*(.+)$/)
    if (!part) continue
    const [, label, value] = part
    const field = displayProfile.find(({ key, label: canonical }) => canonical === label!.trim() || aliases[key]?.includes(label!.trim()))
    if (!field) continue
    const { key } = field
    if (data[key] && !repeatedFields.includes(key)) continue
    const extracted = key === 'age' || key === 'years' ? value!.match(/\d+(?:\.\d+)?/)?.[0] ?? '' : value!.trim()
    if (!extracted) continue
    data[key] = [data[key], extracted].filter(Boolean).join('\n')
    evidence[key] = [evidence[key], line].filter(Boolean).join('\n')
  }
  return { data, evidence }
}

export function publishedProfile(resume: Resume) {
  return resume.versions.find(version => version.number === resume.confirmed)?.data
}

export function invalidateProfile(state: Recruitment, id: string) {
  const talent = state.talents.find(item => item.id === id)
  if (talent?.profile === '已就绪') talent.profile = '待更新'
}
