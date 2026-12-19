import { computed, nextTick, onMounted, onUnmounted, ref, shallowReactive, shallowRef, watch } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import {
  finishSelection,
  projectPageSize,
  readLivePage,
  refreshLive,
  selectLive,
  takeFirstPage,
} from './liveSelection'
import type { components } from '../../api/schema'
import { request, ApiError, withQuery } from '../../api/client'
import {
  projectOutsideList,
  recommendationTarget,
  recordWindowFeedback,
  candidatePageNumber,
  candidatePageSize,
  validSelection,
} from './projectSelection'

type S = components['schemas']
export type MatchWindow = S['LiveRecommendationPage']
type Project = S['RecommendationProject']
type ProjectDetail = Project & { criteria?: MatchWindow['criteria'] }
type ProjectPage = S['Page_RecommendationProject_']
const base = '/v1/recommendations'
const problem = (e: unknown) =>
  e instanceof ApiError && e.status > 0 ? e.message : '无法连接推荐服务，请检查连接后重试。'

export function useRecommendationDesk() {
  const route = useRoute()
  const router = useRouter()
  const query = ref('')
  const appliedQuery = ref('')
  const projects = ref<Project[]>([])
  const current = ref<ProjectDetail>()
  const loadingList = ref(true)
  const listError = ref('')
  const syncingProjects = ref(false)
  const syncNotice = ref('')
  const syncError = ref('')
  let syncRequest: AbortController | undefined
  const total = ref(0)
  const page = ref(1)
  const pages = computed(() => Math.max(1, Math.ceil(total.value / projectPageSize)))
  // The receipt's evidence is immutable. Only row feedback and the page itself change.
  const result = shallowRef<MatchWindow>()
  const target = computed(() =>
    recommendationTarget(route.query.job, route.query.window, route.query.historical),
  )
  const invalidLink = computed(() => target.value.type === 'invalid')
  const selectedId = computed(() => (target.value.type === 'project' ? target.value.id : undefined))
  const outsideList = computed(() =>
    projectOutsideList(selectedId.value, projects.value, loadingList.value, listError.value),
  )
  const loadingResult = ref(false)
  const refreshMessage = ref('')
  let portraitToken: string | null | undefined
  const lastSelection = shallowRef<S['RecommendationSelection']>()
  const canReviewFacts = computed(() => Boolean(lastSelection.value?.canReviewFacts))
  const policyBlock = computed(() => {
    const status = lastSelection.value?.policyState
    return status === 'migration'
      ? '有历史硬条件等待确认，请先在岗位画像中核对用途。'
      : status === 'pending'
        ? lastSelection.value?.pendingReason || '计分条件已变化，请先在岗位画像中确认分值。'
        : ''
  })
  function present(data: MatchWindow) {
    result.value = { ...data, items: data.items.map(row => shallowReactive(row)) }
  }
  const resultError = ref('')
  const candidatePage = computed(() => candidatePageNumber(route.query.candidatePage))
  const candidatePages = computed(() =>
    Math.max(1, Math.ceil((result.value?.total ?? 0) / (result.value?.pageSize ?? candidatePageSize))),
  )
  let listRequest: AbortController | undefined
  let detailRequest: AbortController | undefined
  const seen = new Map<string, number>()
  function updateReadMark(project: Project) {
    if (project.contentRev && project.contentRev <= (seen.get(project.id) ?? 0)) project.hasNew = false
    return project
  }
  async function markVisible(data: MatchWindow, signal: AbortSignal) {
    if (!data.contentRev || !data.runId || data.archived || data.contentRev <= (seen.get(data.jobId) ?? 0))
      return
    await nextTick()
    if (
      signal.aborted ||
      document.visibilityState !== 'visible' ||
      selectedId.value !== data.jobId ||
      result.value?.runId !== data.runId ||
      result.value.contentRev !== data.contentRev ||
      resultError.value
    )
      return
    try {
      const receipt = await request<S['ReadReceipt']>(
        '/jobs/' + encodeURIComponent(data.jobId) + '/read',
        {
          method: 'POST',
          headers: { 'Content-Type': 'application/json' },
          signal,
          body: JSON.stringify({ runId: data.runId, contentRev: data.contentRev }),
        },
        base,
      )
      if (!receipt.acknowledged || signal.aborted) return
      seen.set(data.jobId, Math.max(data.contentRev, seen.get(data.jobId) ?? 0))
      if (current.value?.id === data.jobId) updateReadMark(current.value)
      const listed = projects.value.find(p => p.id === data.jobId)
      if (listed) updateReadMark(listed)
    } catch {
      /* Do not clear the New marker on a failed receipt. */
    }
  }
  function visible() {
    if (result.value && detailRequest && !loadingResult.value)
      void markVisible(result.value, detailRequest.signal)
  }
  let channel: BroadcastChannel | undefined
  let correctedPage: { jobId: string; page: number } | undefined
  async function choose(id: string, replace = false) {
    const target = { name: 'recommendations', query: { job: id } }
    if (selectedId.value === id && candidatePage.value === 1) {
      return loadSelected()
    }
    return replace ? router.replace(target) : router.push(target)
  }
  async function loadList(nextPage = page.value, search = appliedQuery.value) {
    listRequest?.abort()
    const entry = takeFirstPage(route.meta)
    const initial = nextPage === 1 && !search ? entry : undefined
    if (!initial) entry?.controller.abort()
    const ctl = (listRequest = initial?.controller ?? new AbortController())
    loadingList.value = true
    listError.value = ''
    appliedQuery.value = search
    try {
      const data = await (initial?.response ??
        request<ProjectPage>(
          withQuery('/desk-projects', { search, pageNo: nextPage, pageSize: projectPageSize }),
          { signal: ctl.signal },
          base,
        ))
      if (ctl.signal.aborted) return
      const last = Math.max(1, Math.ceil(data.total / projectPageSize))
      if (nextPage > last) {
        await loadList(last, search)
        return
      }
      projects.value = data.list.map(updateReadMark)
      total.value = data.total
      page.value = data.pageNo
      if (target.value.type === 'none' && data.list.length && route.name === 'recommendations') {
        await choose(data.list[0]!.id, true)
      }
    } catch (e) {
      if (!ctl.signal.aborted) {
        listError.value = problem(e)
        projects.value = []
        total.value = 0
      }
    } finally {
      if (!ctl.signal.aborted) loadingList.value = false
    }
  }
  async function syncProjects() {
    if (syncingProjects.value) return
    const ctl = (syncRequest = new AbortController())
    syncingProjects.value = true
    syncNotice.value = ''
    syncError.value = ''
    try {
      const stats = await request<S['JobIndexRefreshResult']>(
        '/desk-projects/refresh',
        { method: 'POST', signal: ctl.signal },
        base,
      )
      if (ctl.signal.aborted) return
      await loadList(1)
      if (ctl.signal.aborted) return
      if (listError.value) {
        syncNotice.value = '同步请求已结束，但列表读取失败，请重试列表。'
      } else if (stats.deferred) {
        syncNotice.value = `岗位列表已重新读取，${stats.deferred} 个岗位正在变更，稍后可再同步。`
      } else {
        syncNotice.value =
          stats.updated || stats.removed
            ? `岗位已同步：更新 ${stats.updated} 个，撤下 ${stats.removed} 个。`
            : '岗位索引已是最新。'
      }
      if (
        selectedId.value &&
        projects.value.some(item => item.id === selectedId.value) &&
        resultError.value
      ) {
        void loadSelected()
      }
    } catch (e) {
      if (!ctl.signal.aborted) syncError.value = problem(e)
    } finally {
      if (syncRequest === ctl) syncingProjects.value = false
    }
  }
  function search() {
    return loadList(1, query.value.trim())
  }
  function clearSearch() {
    query.value = ''
    return loadList(1, '')
  }

  function turnPage(next: number) {
    return router.push({ query: { ...route.query, candidatePage: next > 1 ? String(next) : undefined } })
  }

  function refreshSelected() {
    return loadSelected(true)
  }

  async function loadSelected(refresh = false, paging = false, edited = false) {
    detailRequest?.abort()
    refreshMessage.value = ''
    const selection = target.value
    const requestedPage = candidatePage.value
    if (selection.type !== 'project' || current.value?.id !== selection.id) {
      current.value = undefined
      result.value = undefined
      portraitToken = undefined
      lastSelection.value = undefined
    }
    resultError.value = ''
    loadingResult.value = selection.type !== 'none'
    if (selection.type === 'none') return
    if (selection.type === 'invalid') {
      resultError.value = selection.message
      loadingResult.value = false
      return
    }
    const previous = result.value
    const { controller: ctl, response } =
      paging && lastSelection.value?.page?.runId
        ? readLivePage(lastSelection.value, requestedPage)
        : refresh || edited
          ? refreshLive(
              selection.id,
              requestedPage,
              message => {
                refreshMessage.value = previous ? message + '当前显示上次结果。' : message
              },
              refresh,
            )
          : selectLive(route.meta, selection.id, requestedPage)
    detailRequest = ctl
    try {
      const state = await finishSelection(
        selection.id,
        requestedPage,
        ctl.signal,
        await response,
        progress => {
          const task = progress.calculation!
          if (ctl.signal.aborted || selectedId.value !== selection.id) return
          current.value = { ...progress.project, criteria: progress.page?.criteria ?? previous?.criteria }
          if (progress.page) present(progress.page)
          const count = task.total ? ' · ' + task.completed + '/' + task.total + ' 人' : ''
          refreshMessage.value = task.stage + count + (result.value ? '，当前显示上次结果。' : '…')
        },
      )
      const { project, page: data, portraitToken: version, calculation } = state
      if (ctl.signal.aborted || selectedId.value !== selection.id || candidatePage.value !== requestedPage)
        return
      lastSelection.value = state
      if (calculation?.status === 'invalid') throw new ApiError(calculation.stage, 409)
      const failed = calculation?.status === 'failed'
      const heldPrevious = calculation?.status === 'partial' && data && calculation.runId !== data.runId
      const blocked = !!policyBlock.value
      if (!(data === null && (blocked || failed)) && !validSelection(selection.id, project, data)) {
        throw new ApiError('返回的推荐结果与当前招聘项目不一致。', 409)
      }
      const updated = portraitToken && portraitToken !== version
      portraitToken = version
      const index = projects.value.findIndex(item => item.id === project.id)
      const listed = projects.value[index]
      const reuseCount = !updated && !blocked && project.ready
      const counted = {
        ...project,
        contentRev: data?.contentRev ?? project.contentRev ?? listed?.contentRev,
        hasNew: project.hasNew || listed?.hasNew || false,
        recommendedCount:
          data?.total ?? (reuseCount ? (project.recommendedCount ?? listed?.recommendedCount) : null),
        recommendationCountAt:
          data?.generatedAt ??
          (reuseCount ? (project.recommendationCountAt ?? listed?.recommendationCountAt) : null),
        recommendationCountPartial: data
          ? data.complete === false
          : Boolean(reuseCount && (project.recommendationCountPartial || listed?.recommendationCountPartial)),
      }
      updateReadMark(counted)
      current.value = { ...counted, criteria: data?.criteria }
      if (index >= 0) projects.value[index] = counted
      refreshMessage.value = ''
      if (failed)
        resultError.value =
          (data ? '本次更新失败，当前显示上次有效结果。' : '本次计算失败。') + calculation.stage
      if (heldPrevious) resultError.value = '本次仅部分完成，当前显示上次有效结果。' + calculation.stage
      if (!data) {
        result.value = undefined
        return
      }
      present(data)
      if (!failed) void markVisible(data, ctl.signal)
      if (!failed && !heldPrevious && (refresh || edited)) {
        const time = new Date().toLocaleTimeString('zh-CN', { hour12: false })
        const same =
          previous &&
          previous.pageNo === data.pageNo &&
          previous.items.length === data.items.length &&
          previous.items.every((row, i) => row.talentId === data.items[i]?.talentId)
        const change =
          previous?.total !== data.total
            ? `推荐 ${data.total} 人`
            : same
              ? '本页人选及顺序未变'
              : '本页人选或顺序已更新'
        refreshMessage.value =
          `${time} ${updated ? '已应用新画像' : '已刷新'} · ${change}` +
          (data.funnel?.reusedCount ? ` · 复用 ${data.funnel.reusedCount} 人核实结果` : '')
      }
      if (data.pageNo !== requestedPage) {
        correctedPage = { jobId: data.jobId, page: data.pageNo }
        // A prefetched response can correct the page before the legacy query cleanup finishes.
        await router.replace({
          query: {
            ...route.query,
            list: undefined,
            pendingPage: undefined,
            candidatePage: data.pageNo > 1 ? String(data.pageNo) : undefined,
          },
        })
      }
    } catch (e) {
      if (ctl.signal.aborted) return
      refreshMessage.value = ''
      if (refresh && previous && e instanceof ApiError && (e.status >= 500 || !e.status)) {
        resultError.value = '本次更新失败，当前显示上次有效结果。' + problem(e)
      } else {
        result.value = undefined
        lastSelection.value = undefined
        resultError.value = problem(e)
      }
    } finally {
      if (!ctl.signal.aborted) loadingResult.value = false
    }
  }

  // Keep links saved before the single-list change on the same job and recommendation page.
  watch(
    [() => route.query.list, () => route.query.pendingPage],
    ([list, oldPage]) => {
      if (route.name === 'recommendations' && (list !== undefined || oldPage !== undefined)) {
        void router.replace({ query: { ...route.query, list: undefined, pendingPage: undefined } })
      }
    },
    { immediate: true },
  )

  watch(
    [selectedId, invalidLink, () => route.query.window, () => route.query.historical, candidatePage],
    ([job, , , , next], [oldJob, , , , prior]) => {
      const correction = correctedPage
      correctedPage = undefined
      if (correction && correction.jobId === selectedId.value && correction.page === candidatePage.value)
        return
      void loadSelected(false, job === oldJob && prior !== next)
    },
    { immediate: true },
  )

  function addFeedback(record: S['RecommendationFeedback'], windowId: string, talentId: string) {
    const data = result.value
    if (!data || data.id !== windowId || data.jobId !== selectedId.value) return
    if (record.kind === 'fit' && record.verdict === 1) {
      const index = data.items.findIndex(row => row.talentId === talentId)
      if (index < 0) return
      result.value = { ...data, items: data.items.filter((_, i) => i !== index), total: data.total - 1 }
      void loadSelected()
    } else {
      recordWindowFeedback(data, windowId, talentId, record)
    }
  }

  onMounted(() => {
    document.addEventListener('visibilitychange', visible)
    void loadList()
    if (typeof BroadcastChannel !== 'undefined') {
      channel = new BroadcastChannel('job-portrait-updated')
      channel.onmessage = e => {
        if (e.data === selectedId.value) void loadSelected(false, false, true)
      }
    }
  })
  onUnmounted(() => {
    document.removeEventListener('visibilitychange', visible)
    listRequest?.abort()
    detailRequest?.abort()
    syncRequest?.abort()
    channel?.close()
  })
  return {
    query,
    appliedQuery,
    projects,
    current,
    result,
    canReviewFacts,
    policyBlock,
    selectedId,
    outsideList,
    invalidLink,
    loadingList,
    loadingResult,
    listError,
    syncingProjects,
    syncNotice,
    syncError,
    syncProjects,
    resultError,
    refreshMessage,
    page,
    pages,
    total,
    candidatePages,
    choose,
    search,
    clearSearch,
    loadList,
    loadSelected,
    refreshSelected,
    turnPage,
    addFeedback,
  }
}
