import { computed, onMounted, onUnmounted, ref, watch } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import type { components } from '../../api/schema'
import { request, ResumeApiError, withQuery } from '../../api/resumes'
import { projectOutsideList, recommendationTarget, windowFailure } from './projectSelection'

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
  const invalidLink = computed(() => target.value.type === 'invalid')
  const selectedId = computed(() => target.value.type === 'project' ? target.value.id : undefined)
  const outsideList = computed(() => projectOutsideList(selectedId.value, projects.value, loadingList.value, listError.value))
  const loadingResult = ref(false)
  const resultError = ref('')
  const updated = ref(false)
  let listRequest: AbortController | undefined
  let detailRequest: AbortController | undefined
  let poll: ReturnType<typeof setInterval> | undefined
  let channel: BroadcastChannel | undefined
  let checking = false
  const readWindow = (id: string, signal: AbortSignal) =>
    request<MatchWindow>('/windows/' + segment(id), { signal }, base)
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
    if (data.archived) throw new ResumeApiError('推荐结果已失效，请重新选择项目。', 409)
    result.value = data
    if (requested && requested !== data.id) updated.value = true
  }
  async function loadSelected() {
    detailRequest?.abort()
    const ctl = detailRequest = new AbortController()
    const selection = target.value
    current.value = undefined
    result.value = undefined
    resultError.value = ''
    updated.value = false
    loadingResult.value = selection.type !== 'none'
    if (selection.type === 'none') return
    try {
      if (selection.type === 'invalid') throw new ResumeApiError(selection.message, 400)
      const project = await readProject(selection.id, ctl.signal)
      if (ctl.signal.aborted) return
      if (project.id !== selection.id) throw new ResumeApiError('读取到的项目与所选项目不一致。', 409)
      current.value = project
      const visibleIndex = projects.value.findIndex(item => item.id === project.id)
      if (visibleIndex >= 0) projects.value[visibleIndex] = project
      if (project.ready && project.latestWindowId) {
        const data = await readWindow(project.latestWindowId, ctl.signal)
        if (ctl.signal.aborted) return
        if (data.jobId !== project.id) throw new ResumeApiError('推荐窗口与所选项目不一致，请重新加载。', 409)
        accept(data, project.latestWindowId)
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
    if (loadingResult.value || (automatic && checking) || !project ||
      (action === 'generate' ? !project.ready : !previous)) return
    if (automatic) checking = true
    else { loadingResult.value = true; resultError.value = '' }
    detailRequest?.abort()
    const ctl = detailRequest = new AbortController()
    try {
      const data = action === 'generate'
        ? await request<MatchWindow>('/jobs/' + segment(project.id) + '/windows', {
            method: 'POST', headers: { 'Content-Type': 'application/json' }, body: '{}', signal: ctl.signal,
          }, base)
        : action === 'refill'
          ? await request<MatchWindow>('/windows/' + segment(previous!.id) + '/refill', { method: 'POST', signal: ctl.signal }, base)
          : await readWindow(previous!.id, ctl.signal)
      if (ctl.signal.aborted) return
      if (data.jobId !== project.id) throw new ResumeApiError('推荐窗口与所选项目不一致，请重新加载。', 409)
      accept(data, previous?.id)
    } catch (e) {
      if (!ctl.signal.aborted) {
        const disposition = windowFailure(e instanceof ResumeApiError ? e.status : undefined, automatic)
        if (disposition === 'invalidate') {
          // Do not let a confirmed stale window keep exposing names or feedback.
          result.value = undefined
          current.value = undefined
          updated.value = false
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
      channel.onmessage = e => { if (e.data === current.value?.id && !loadingResult.value) void loadSelected() }
    }
  })
  onUnmounted(() => {
    listRequest?.abort(); detailRequest?.abort(); channel?.close(); clearInterval(poll)
    document.removeEventListener('visibilitychange', pollVisible)
  })
  return { query, appliedQuery, projects, current, result, selectedId, outsideList, invalidLink, loadingList, loadingResult,
    listError, resultError, page, pages, total, updated, choose, search, clearSearch, loadList, loadSelected, changeWindow }
}
