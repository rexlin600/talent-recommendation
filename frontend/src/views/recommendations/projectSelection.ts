/** Keep database IDs as decimal strings: BIGINT IDs may exceed JS integer precision. */
const isId = (id: unknown): id is string => typeof id === 'string' && /^[1-9]\d{0,18}$/.test(id)
type Target =
  | { type: 'none' }
  | { type: 'invalid'; message: string }
  | { type: 'project'; id: string }
  | { type: 'window'; id: string; historical: boolean; expectedJob?: string }

export function recommendationTarget(job: unknown, window: unknown, historical: unknown): Target {
  if (historical !== undefined && historical !== 'true' && historical !== 'false') {
    return { type: 'invalid', message: '快照链接参数无效。' }
  }
  if (job !== undefined && !isId(job)) return { type: 'invalid', message: '招聘项目链接无效。' }
  if (window !== undefined) {
    if (!isId(window)) return { type: 'invalid', message: '推荐窗口链接无效。' }
    return { type: 'window', id: window, historical: historical === 'true', expectedJob: job }
  }
  if (historical === 'true') return { type: 'invalid', message: '历史快照链接缺少窗口编号。' }
  return job ? { type: 'project', id: job } : { type: 'none' }
}
export const matchesProject = (windowJob: string, expectedJob?: string) =>
  expectedJob === undefined || expectedJob === windowJob
export const projectOutsideList = (selected: string | undefined, visible: { id: string }[], loading: boolean, error: string) =>
  Boolean(selected && !loading && !error && !visible.some(project => project.id === selected))

/** Check both snapshot identity and mutability, not just the person, before showing an async save. */
export function recordWindowFeedback<F extends { id: string }>(
  window: { id: string; items: { talentId: string; feedback?: F[] }[]; pending?: { talentId: string; feedback?: F[] }[] } | undefined,
  readOnly: boolean, submittedWindow: string, submittedTalent: string, record: F,
) {
  if (!window || readOnly || window.id !== submittedWindow) return
  const row = [...window.items, ...(window.pending ?? [])].find(item => item.talentId === submittedTalent)
  if (row && !row.feedback?.some(existing => existing.id === record.id)) row.feedback = [...(row.feedback ?? []), record]
}

// A definite not-found/conflict invalidates results; an unreachable server does not.
export function windowFailure(status: number | undefined, automatic: boolean) {
  if (status === 404 || status === 409) return 'invalidate'
  return automatic ? 'retain' : 'report'
}
