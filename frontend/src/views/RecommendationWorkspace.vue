<script setup lang="ts">
import { computed, onMounted, onUnmounted, ref, watch } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { Aim } from '@element-plus/icons-vue'
import type { components } from '../api/schema'
import { request, withQuery } from '../api/resumes'
import JobMatchResults from '../components/management/JobMatchResults.vue'
import RecommendationFeedback from '../components/management/RecommendationFeedback.vue'
import RecommendationExclusionDetails from '../components/management/RecommendationExclusionDetails.vue'

type Option = components['schemas']['JobOption']
type Window = components['schemas']['RecommendationWindow']
type Candidate = components['schemas']['RecommendationCandidate'] | components['schemas']['RecommendationReview']
type Feedback = components['schemas']['RecommendationFeedback']

const base = '/v1/recommendations'
const abort = new AbortController()
const route = useRoute()
const router = useRouter()
const query = ref('')
const jobs = ref<Option[]>([])
const selected = ref('')
const window = ref<Window>()
const operations = ref(0)
const busy = computed(() => operations.value > 0)
const error = ref('')
const previousWindow = ref<{ id: string; jobId: string }>()
const previousWindowId = computed(() => previousWindow.value?.jobId === window.value?.jobId ? previousWindow.value?.id : undefined)
const routeWindowId = computed(() => typeof route.query.window === 'string' && /^[1-9]\d{0,18}$/.test(route.query.window) ? route.query.window : '')
const historical = computed(() => route.query.historical === 'true')
const chosen = computed(() => jobs.value.find(job => job.id === selected.value))
const windowJob = computed(() => jobs.value.find(job => job.id === window.value?.jobId))
let channel: BroadcastChannel | undefined
let poll: ReturnType<typeof setInterval> | undefined
let checking = false
let loadedHistorical = false

function windowLocation(id: string, archive = false) {
  return { name: 'recommendations', query: { window: id, historical: archive ? 'true' : undefined } }
}

async function run(operation: () => Promise<void>, signal = abort.signal) {
  operations.value++
  error.value = ''
  try {
    await operation()
  } catch (cause) {
    if (!signal.aborted) error.value = cause instanceof Error ? cause.message : '推荐服务暂不可用'
  } finally {
    operations.value--
  }
}

async function loadJobs() {
  await run(async () => {
    jobs.value = await request<Option[]>(withQuery('/jobs', { search: query.value.trim() }), { signal: abort.signal }, base)
    if (!chosen.value) selected.value = windowJob.value?.id ?? jobs.value[0]?.id ?? ''
  })
}

function readWindow(id: string, archive: boolean, signal: AbortSignal) {
  return request<Window>(withQuery(`/windows/${encodeURIComponent(id)}`, { historical: archive ? 'true' : undefined }), { signal }, base)
}

function showWindow(current: Window, archive: boolean, requested = current.id) {
  loadedHistorical = archive
  if (!archive && requested !== current.id) previousWindow.value = { id: requested, jobId: current.jobId }
  window.value = current
  if (routeWindowId.value !== current.id || historical.value !== archive) void router.replace(windowLocation(current.id, archive))
}

watch([routeWindowId, historical], ([id, archive], _, onCleanup) => {
  if (!id) {
    window.value = undefined
    previousWindow.value = undefined
    return
  }
  if (window.value?.id === id && loadedHistorical === archive) return
  window.value = undefined
  const controller = new AbortController()
  onCleanup(() => controller.abort())
  void run(async () => {
    const current = await readWindow(id, archive, controller.signal)
    if (controller.signal.aborted) return
    showWindow(current, archive, id)
    if (windowJob.value) selected.value = windowJob.value.id
  }, controller.signal)
}, { immediate: true })

async function open(job = chosen.value) {
  if (!job) return
  await run(async () => {
    const previous = window.value
    const currentLocation = route.fullPath
    const current = await request<Window>(`/jobs/${encodeURIComponent(job.id)}/windows`, {
      method: 'POST', headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({}), signal: abort.signal,
    }, base)
    if (abort.signal.aborted || route.fullPath !== currentLocation) return
    previousWindow.value = previous?.jobId === job.id && previous.id !== current.id ? { id: previous.id, jobId: job.id } : undefined
    showWindow(current, false)
    selected.value = job.id
  })
}

async function refresh(refill = false, automatic = false) {
  const id = window.value?.id
  const archive = loadedHistorical || Boolean(window.value?.archived)
  if (!id || busy.value || automatic && (checking || archive) || refill && archive) return
  const currentLocation = route.fullPath
  const load = async () => {
    const current = refill
      ? await request<Window>(`/windows/${encodeURIComponent(id)}/refill`, { method: 'POST', signal: abort.signal }, base)
      : await readWindow(id, archive, abort.signal)
    if (route.fullPath !== currentLocation || window.value?.id !== id || automatic && busy.value) return
    showWindow(current, archive, id)
  }
  if (!automatic) return run(load)
  checking = true
  try {
    await load()
  } catch {
    // Background checks retry while the window is visible.
  } finally {
    checking = false
  }
}

function checkVisibleWindow() {
  if (!document.hidden) void refresh(false, true)
}

function addFeedback(candidate: Candidate, record: Feedback) {
  if (!candidate.feedback?.some(existing => existing.id === record.id)) candidate.feedback = [...(candidate.feedback || []), record]
}

onMounted(() => {
  void loadJobs()
  if (typeof BroadcastChannel !== 'undefined') {
    channel = new BroadcastChannel('job-portrait-updated')
    channel.onmessage = event => { if (event.data === window.value?.jobId) void refresh(false, true) }
  }
  poll = setInterval(checkVisibleWindow, 6000)
  document.addEventListener('visibilitychange', checkVisibleWindow)
})
onUnmounted(() => {
  abort.abort()
  channel?.close()
  clearInterval(poll)
  document.removeEventListener('visibilitychange', checkVisibleWindow)
})
</script>

<template>
  <main class="management-page" aria-label="人才推荐">
  <header class="register-heading">
    <div class="workspace-title"><Aim class="workspace-heading-icon" aria-hidden="true" /><h1>人才推荐</h1></div>
  </header>
  <section class="module-state" aria-label="推荐岗位">
    <form @submit.prevent="loadJobs">
      <label for="recommendation-search">搜索岗位</label>
      <input id="recommendation-search" v-model="query" :disabled="busy" />
      <button class="register-button" type="submit" :disabled="busy">搜索</button>
    </form>
    <div v-if="jobs.length">
      <label for="recommendation-job">已确认岗位</label>
      <select id="recommendation-job" v-model="selected" :disabled="busy">
        <option v-for="job in jobs" :key="job.id" :value="job.id">{{ job.title }}{{ job.company ? ` · ${job.company}` : '' }}</option>
      </select>
      <button class="register-button primary" type="button" :disabled="busy || !chosen" @click="open()">生成推荐</button>
    </div>
    <p v-else-if="!busy && !error">没有符合查询的已确认招聘岗位。</p>
    <p v-if="busy" role="status">正在核对岗位与人才资料…</p>
    <p v-if="error" role="alert">{{ error }}</p>
  </section>
  <section v-if="window" class="module-state" aria-label="推荐窗口">
    <h2 class="type-title">{{ window.title }}</h2>
    <p v-if="window.archived" role="status">历史窗口 · 保留当时生效的岗位条件与核验结果。</p>
    <p v-else-if="previousWindowId" role="status">已更新推荐窗口。</p>
    <p v-if="window.facetVersion != null && window.lexiconVersion != null" class="secondary">条件目录 {{ window.facetVersion }} · 词库 {{ window.lexiconVersion }}</p>
    <p>已通过 {{ window.items.length }} · 待核验 {{ window.unknownCount }} · 不符合 {{ window.excludedCount }}</p>
    <div class="window-actions">
      <button class="register-button" type="button" :disabled="busy" @click="refresh()">{{ window.archived ? '重新读取快照' : '刷新' }}</button>
      <button v-if="!window.archived && window.hasMore && window.items.length < window.size" class="register-button" type="button" :disabled="busy" @click="refresh(true)">继续核验与补位</button>
      <template v-if="window.archived">
        <RouterLink v-if="historical && windowJob" class="text-button" :to="windowLocation(window.id)">查看当前窗口</RouterLink>
        <button v-if="windowJob" class="text-button" type="button" :disabled="busy" @click="open(windowJob)">重新生成此岗位推荐</button>
      </template>
      <RouterLink v-else class="text-button" :to="windowLocation(previousWindowId || window.id, true)">{{ previousWindowId ? '查看上一窗口' : '查看本窗口快照' }}</RouterLink>
    </div>
    <table v-if="window.items.length" class="register-table">
      <thead><tr><th scope="col">人才</th><th scope="col">推荐依据</th><th scope="col">意向</th><th scope="col">条件与证据</th></tr></thead>
      <tbody>
        <tr v-for="candidate in window.items" :key="candidate.matchId">
          <td><RouterLink class="text-button" :to="{ name: 'talents', query: { id: candidate.talentId } }">人才 #{{ candidate.talentId }}</RouterLink></td>
          <td>{{ candidate.reason }}</td>
          <td>{{ { aligned: '相符', different: '有差异', unknown: '资料不足' }[candidate.intentStatus ?? 'unknown'] }}{{ candidate.intentFields?.length ? ` · ${candidate.intentFields.join('、')}` : '' }}</td>
          <td>
            <details>
              <summary>查看逐项核验</summary>
              <JobMatchResults :items="candidate.requirements" :job-id="window.jobId" />
              <RecommendationFeedback :key="window.id + candidate.talentId" :window-id="window.id" :talent-id="candidate.talentId"
                :requirements="candidate.requirements" :records="candidate.feedback" :readonly="Boolean(window.archived)"
                allow-fit @saved="record => addFeedback(candidate, record)" />
            </details>
          </td>
        </tr>
      </tbody>
    </table>
    <p v-else>当前窗口还没有通过全部硬性条件的候选人。</p>
    <section v-if="window.pending?.length" class="window-review" aria-label="待核验候选人">
      <h3>待核验候选人</h3>
      <ul>
        <li v-for="candidate in window.pending" :key="candidate.talentId">
          <RouterLink class="text-button" :to="{ name: 'talents', query: { id: candidate.talentId } }">人才 #{{ candidate.talentId }}</RouterLink>
          <details>
            <summary>查看待核验条件</summary>
            <JobMatchResults :items="candidate.requirements" :job-id="window.jobId" />
            <RecommendationFeedback :key="window.id + candidate.talentId" :window-id="window.id" :talent-id="candidate.talentId"
              :requirements="candidate.requirements" :records="candidate.feedback" :readonly="Boolean(window.archived)"
              :allow-fit="false" @saved="record => addFeedback(candidate, record)" />
          </details>
        </li>
      </ul>
    </section>
    <section v-if="window.exclusionReasons?.length" class="window-review" aria-label="排除原因">
      <h3>排除原因</h3>
      <ul>
        <li v-for="reason in window.exclusionReasons" :key="reason.requirementId">
          <RouterLink class="text-button" :to="{ name: 'jobs', query: { id: window.jobId, requirement: reason.requirementId } }">{{ reason.label }}</RouterLink>
          <span class="secondary">{{ reason.count }} 人</span>
          <RecommendationExclusionDetails :key="`${window.id}/${reason.requirementId}`" :window-id="window.id" :job-id="window.jobId"
            :requirement-id="reason.requirementId" />
        </li>
      </ul>
    </section>
  </section>
  </main>
</template>

<style scoped>
.window-actions { display: flex; align-items: center; flex-wrap: wrap; gap: 6px 12px; }
.window-review { border-block-start: 1px solid var(--rule); margin-block-start: 12px; padding-block-start: 8px; }
.window-review h3 { margin: 0 0 6px; }
.window-review > ul { margin: 0; padding: 0; list-style: none; }
.window-review > ul > li { display: grid; grid-template-columns: max-content minmax(0, 1fr); gap: 8px 12px; padding-block: 5px; }
.window-review summary { cursor: pointer; }
</style>
