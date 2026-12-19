import { ref, computed, onMounted, onUnmounted } from 'vue'
import type { components } from '../../api/schema'
import { newJobIntakeKey } from '../../api/jobs'
import { request, ApiError } from '../../api/client'

type Batch = components['schemas']['RecommendationBatch']
type Command = components['schemas']['RefreshRecruitingJobs']
const base = '/v1/recommendations'
const sessionKey = 'recommendations:running-batch'
function remember(id?: string) {
  try {
    if (id) sessionStorage.setItem(sessionKey, id)
    else sessionStorage.removeItem(sessionKey)
  } catch {
    /* Blocking storage does not prevent refreshing this tab. */
  }
}

export function useRefreshBatch(reload: () => Promise<void>) {
  const state = ref<Batch>()
  const busy = ref(false)
  const error = ref('')
  const controller = new AbortController()
  let timer: number | undefined
  let lastCommand: Command | undefined
  let runningId: string | undefined
  const label = computed(() => {
    const d = state.value
    if (!d) return ''
    const done = d.completed + d.unchanged + d.skipped + d.pending + d.partial + d.failed
    const summary = d.running ? '后台刷新中' : '刷新结束'
    return [
      summary + ' ' + done + '/' + d.total + ' 岗',
      '已更新 ' + d.completed,
      '未变化 ' + d.unchanged,
      '待补充 ' + d.pending,
      '跳过 ' + d.skipped,
      '部分完成 ' + d.partial,
      '失败 ' + d.failed,
    ].join(' · ')
  })
  async function refresh(command?: Command) {
    const { signal } = controller
    if (signal.aborted || busy.value) return
    busy.value = true
    error.value = ''
    try {
      lastCommand = command
      const data = command
        ? await request<Batch>(
            '/batches',
            {
              signal,
              method: 'POST',
              headers: { 'Content-Type': 'application/json' },
              body: JSON.stringify(command),
            },
            base,
          )
        : await request<Batch>('/batches/' + encodeURIComponent(runningId!), { signal }, base)
      if (signal.aborted) return
      state.value = data
      lastCommand = undefined
      runningId = data.running ? data.batchId : undefined
      remember(runningId)
      if (data.running) timer = window.setTimeout(() => void refresh(), 3000)
      else await reload()
    } catch (e) {
      if (signal.aborted) return
      error.value = e instanceof ApiError ? e.message : '暂时无法读取批次进度。'
      if (e instanceof ApiError && [403, 404, 409, 410].includes(e.status)) {
        remember()
        lastCommand = runningId = undefined
        state.value = undefined
      }
    } finally {
      busy.value = false
    }
  }
  function start(retry = false) {
    if (busy.value || state.value?.running || lastCommand) return
    state.value = retry ? state.value : undefined
    void refresh({ requestId: newJobIntakeKey(), retryBatch: retry ? state.value?.batchId : null })
  }
  onMounted(() => {
    try {
      runningId = sessionStorage.getItem(sessionKey) ?? undefined
    } catch {
      return
    }
    if (runningId && /^[a-f0-9]{32}$/.test(runningId)) void refresh()
  })
  onUnmounted(() => {
    window.clearTimeout(timer)
    controller.abort()
  })
  return {
    state,
    label,
    error,
    locked: computed(() => busy.value || !!state.value?.running || !!(error.value && lastCommand)),
    start,
    retry: () => refresh(lastCommand),
  }
}
