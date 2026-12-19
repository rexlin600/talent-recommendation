/** Keep database IDs as decimal strings: BIGINT IDs may exceed JS integer precision. */
const isId = (id: unknown): id is string => typeof id === 'string' && /^[1-9]\d{0,18}$/.test(id)
type Target = { type: 'none' } | { type: 'invalid'; message: string } | { type: 'project'; id: string }

export function recommendationTarget(job: unknown, window: unknown, historical: unknown): Target {
  if (window !== undefined || historical !== undefined) {
    return { type: 'invalid', message: '此链接已停用。请从左侧选择招聘项目，查看当前推荐。' }
  }
  if (job !== undefined && !isId(job)) return { type: 'invalid', message: '招聘项目链接无效。' }
  return job ? { type: 'project', id: job } : { type: 'none' }
}
export const projectOutsideList = (
  selected: string | undefined,
  visible: { id: string }[],
  loading: boolean,
  error: string,
) => Boolean(selected && !loading && !error && !visible.some(project => project.id === selected))

/** A pending job has no receipt. Never paint an archived or unrelated selection. */
export function validSelection(
  id: string,
  project: { id: string; ready: boolean },
  page: { jobId: string; archived?: boolean } | null,
) {
  if (project.id !== id) return false
  if (!project.ready) return page === null
  return page?.jobId === id && !page.archived
}

/** Check both window identity, not just the person, before showing an async save. */
export function recordWindowFeedback<F extends { id: string }>(
  window: { id: string; items: { talentId: string; feedback?: F[] }[] } | undefined,
  submittedWindow: string,
  submittedTalent: string,
  record: F,
) {
  if (!window || window.id !== submittedWindow) return
  const row = window.items.find(item => item.talentId === submittedTalent)
  if (row && !row.feedback?.some(existing => existing.id === record.id))
    row.feedback = [...(row.feedback ?? []), record]
}

export const candidatePageSize = 10
const windowLimit = 200

export function candidatePageNumber(value: unknown) {
  const n = typeof value === 'string' && /^[1-9]\d*$/.test(value) ? Number(value) : 1
  return Math.min(n, Math.ceil(windowLimit / candidatePageSize))
}
