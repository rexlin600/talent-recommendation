import { computed, onMounted, onUnmounted, ref, watch } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import type { components } from '../../api/schema'
import { request, ResumeApiError, withQuery } from '../../api/resumes'
import { matchesProject, projectOutsideList, recommendationTarget, windowFailure } from './projectSelection'

type S = components['schemas']
export type MatchWindow = S['RecommendationWindow']
export type Project = S['RecommendationProject']
type ProjectPage = S['Page_RecommendationProject_']
const base = '/v1/recommendations'
const pageSize = 20
const segment = encodeURIComponent
const problem = (e: unknown) => e instanceof ResumeApiError && e.status > 0
  ? e.message : '无法连接推荐服务，请检查连接后重试。'

export function useRecommendationDesk() {
  const route = useRoute()
  const router = useRouter()
  const query = ref('')
  const appliedQuery = ref('')
  const projects = ref<Project[]>([])
  const current = ref<Project>()
  const loadingList = ref(true)
  const listError = ref('')
  const total = ref(0)
  const page = ref(1)
  const pages = computed(() => Math.max(1, Math.ceil(total.value / pageSize)))
  const result = ref<MatchWindow>()
  const target = computed(() => recommendationTarget(route.query.job, route.query.window, route.query.historical))
  const selectedId = computed(() => target.value.type === 'project' ? target.value.id : result.value?.jobId)
  const outsideList = computed(() => projectOutsideList(selectedId.value, projects.value, loadingList.value, listError.value))
  const history = computed(() => route.query.historical === 'true')
  const readOnly = computed(() => Boolean(history.value || result.value?.archived))
  const loadingResult = ref(false)
  const resultError = ref('')
  const previousId = ref('')
  let listRequest: AbortController | undefined
  let detailRequest: AbortController | undefined
  let poll: ReturnType<typeof setInterval> | undefined
  let channel: BroadcastChannel | undefined
  let checking = false
  const windowLocation = (id: string, historical = false) => ({
    name: 'recommendations', query: { window: id, historical: historical ? 'true' : undefined },
  })
  const readWindow = (id: string, archived: boolean, signal: AbortSignal) =>
    request<MatchWindow>(withQuery('/windows/' + segment(id), { historical: archived ? 'true' : undefined }), { signal }, base)
  const readProject = (id: string, signal: AbortSignal) => request<Project>('/projects/' + segment(id), { signal }, base)
  function choose(id: string, replace = false) {
    const target = { name: 'recommendations', query: { job: id } }
    return replace ? router.replace(target) : router.push(target)
  }
  async function loadList(nextPage = page.value, search = appliedQuery.value) {
    listRequest?.abort()
    const ctl = listRequest = new AbortController()
    loadingList.value = true
    listError.value = ''
    appliedQuery.value = search
    try {
      const data = await request<ProjectPage>(withQuery('/projects', { search, pageNo: nextPage, pageSize }), { signal: ctl.signal }, base)
      if (ctl.signal.aborted) return
      const last = Math.max(1, Math.ceil(data.total / pageSize))
      if (nextPage > last) { await loadList(last, search); return }
      projects.value = data.list
      total.value = data.total
      page.value = data.pageNo
      if (target.value.type === 'none' && data.list.length && route.name === 'recommendations') {
        await choose(data.list[0]!.id, true)
      }
    } catch (e) {
      if (!ctl.signal.aborted) { listError.value = problem(e); projects.value = []; total.value = 0 }
    } finally {
      if (!ctl.signal.aborted) loadingList.value = false
    }
  }
  function search() { return loadList(1, query.value.trim()) }
  function clearSearch() { query.value = ''; return loadList(1, '') }

  function accept(data: MatchWindow, requested?: string) {
    result.value = data
    if (!history.value && !data.archived) {
      if (requested && requested !== data.id) previousId.value = requested
      const source = projects.value.find(project => project.id === data.jobId)
      if (source) source.latestWindowId = data.id
      if (current.value?.id === data.jobId) current.value.latestWindowId = data.id
    }
  }
  async function loadSelected() {
    detailRequest?.abort()
    const ctl = detailRequest = new AbortController()
    const selection = target.value
    current.value = undefined
    result.value = undefined
    resultError.value = ''
    previousId.value = ''
    loadingResult.value = selection.type !== 'none'
    if (selection.type === 'none') return
    try {
      if (selection.type === 'invalid') throw new ResumeApiError(selection.message, 400)
      if (selection.type === 'window') {
        const data = await readWindow(selection.id, selection.historical, ctl.signal)
        if (ctl.signal.aborted) return
        if (!matchesProject(data.jobId, selection.expectedJob)) throw new ResumeApiError('链接中的招聘项目与推荐窗口不一致，请重新选择项目。', 409)
        accept(data, selection.id)
        current.value = projects.value.find(item => item.id === data.jobId)
        if (!current.value) {
          // Closed projects are not selectable; their archived evidence remains readable.
          try { const project = await readProject(data.jobId, ctl.signal); if (!ctl.signal.aborted) current.value = project }
          catch (e) { if (!(e instanceof ResumeApiError && e.status === 404)) throw e }
        }
      } else {
        const project = await readProject(selection.id, ctl.signal)
        if (ctl.signal.aborted) return
        if (project.id !== selection.id) throw new ResumeApiError('读取到的项目与所选项目不一致。', 409)
        current.value = project
        const visibleIndex = projects.value.findIndex(item => item.id === project.id)
        if (visibleIndex >= 0) projects.value[visibleIndex] = project
        if (project.ready && project.latestWindowId) {
          const data = await readWindow(project.latestWindowId, false, ctl.signal)
          if (ctl.signal.aborted) return
          if (!matchesProject(data.jobId, project.id)) throw new ResumeApiError('推荐窗口与所选项目不一致，请重新加载。', 409)
          accept(data, project.latestWindowId)
        }
      }
    } catch (e) {
      if (!ctl.signal.aborted) resultError.value = problem(e)
    } finally {
      if (!ctl.signal.aborted) loadingResult.value = false
    }
  }
  watch(() => [route.query.job, route.query.window, route.query.historical], loadSelected, { immediate: true })

  async function changeWindow(action: 'generate' | 'refresh' | 'refill', automatic = false) {
    const project = current.value
    const previous = result.value
    if (loadingResult.value || (automatic && (checking || readOnly.value)) ||
      (action === 'generate' ? !project?.ready || readOnly.value : !previous) ||
      (action === 'refill' && readOnly.value)) return
    if (automatic) checking = true
    else { loadingResult.value = true; resultError.value = '' }
    detailRequest?.abort()
    const ctl = detailRequest = new AbortController()
    try {
      const data = action === 'generate'
        ? await request<MatchWindow>('/jobs/' + segment(project!.id) + '/windows', {
            method: 'POST', headers: { 'Content-Type': 'application/json' }, body: '{}', signal: ctl.signal,
          }, base)
        : action === 'refill'
          ? await request<MatchWindow>('/windows/' + segment(previous!.id) + '/refill', { method: 'POST', signal: ctl.signal }, base)
          : await readWindow(previous!.id, readOnly.value, ctl.signal)
      if (ctl.signal.aborted) return
      if (!matchesProject(data.jobId, project?.id ?? previous?.jobId)) throw new ResumeApiError('推荐窗口与所选项目不一致，请重新加载。', 409)
      accept(data, previous?.id)
    } catch (e) {
      if (!ctl.signal.aborted) {
        const disposition = windowFailure(e instanceof ResumeApiError ? e.status : undefined, automatic)
        if (disposition === 'invalidate') {
          // Do not let a confirmed stale window keep exposing names or feedback.
          result.value = undefined
          current.value = undefined
          previousId.value = ''
          void loadList()
        }
        if (disposition !== 'retain') resultError.value = problem(e)
      }
    } finally {
      if (automatic) checking = false
      else if (!ctl.signal.aborted) loadingResult.value = false
    }
  }
  function pollVisible() { if (!document.hidden) void changeWindow('refresh', true) }
  onMounted(() => {
    void loadList()
    poll = setInterval(pollVisible, 6000)
    document.addEventListener('visibilitychange', pollVisible)
    if (typeof BroadcastChannel !== 'undefined') {
      channel = new BroadcastChannel('job-portrait-updated')
      channel.onmessage = e => { if (e.data === current.value?.id && !readOnly.value && !loadingResult.value) void loadSelected() }
    }
  })
  onUnmounted(() => {
    listRequest?.abort(); detailRequest?.abort(); channel?.close(); clearInterval(poll)
    document.removeEventListener('visibilitychange', pollVisible)
  })
  return { query, appliedQuery, projects, current, result, selectedId, outsideList, history, readOnly, loadingList, loadingResult,
    listError, resultError, page, pages, total, previousId, choose, search, clearSearch, loadList, loadSelected, changeWindow, windowLocation }
}
