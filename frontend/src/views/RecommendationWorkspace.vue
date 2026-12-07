<script setup lang="ts">
import { computed, onMounted, onUnmounted, ref } from 'vue'
import { Aim } from '@element-plus/icons-vue'
import type { components } from '../api/schema'
import { request, withQuery } from '../api/resumes'

type Option = components['schemas']['JobOption']
type Window = components['schemas']['RecommendationWindow']

const base = '/v1/recommendations'
const abort = new AbortController()
const query = ref('')
const jobs = ref<Option[]>([])
const selected = ref('')
const window = ref<Window>()
const busy = ref(false)
const error = ref('')
const refreshed = ref(false)
const chosen = computed(() => jobs.value.find(job => job.id === selected.value))
let channel: BroadcastChannel | undefined
let poll: ReturnType<typeof setInterval> | undefined
let checking = false

async function run(operation: () => Promise<void>) {
  busy.value = true
  error.value = ''
  try {
    await operation()
  } catch (cause) {
    if (!abort.signal.aborted) error.value = cause instanceof Error ? cause.message : '推荐服务暂不可用'
  } finally {
    busy.value = false
  }
}

async function loadJobs() {
  await run(async () => {
    jobs.value = await request<Option[]>(withQuery('/jobs', { search: query.value.trim() }), { signal: abort.signal }, base)
    if (!chosen.value) selected.value = jobs.value[0]?.id ?? ''
  })
}

async function open() {
  const job = chosen.value
  if (!job) return
  await run(async () => {
    window.value = await request<Window>(`/jobs/${encodeURIComponent(job.id)}/windows`, {
      method: 'POST', headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({}), signal: abort.signal,
    }, base)
    refreshed.value = false
  })
}

async function refresh(refill = false, automatic = false) {
  const id = window.value?.id
  if (!id || busy.value || automatic && checking) return
  const load = async () => {
    const current = await request<Window>(`/windows/${encodeURIComponent(id)}${refill ? '/refill' : ''}`, {
      method: refill ? 'POST' : 'GET', signal: abort.signal,
    }, base)
    if (window.value?.id !== id || automatic && busy.value) return
    if (current.id !== id) refreshed.value = true
    window.value = current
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
      <button class="register-button primary" type="button" :disabled="busy || !chosen" @click="open">生成推荐</button>
    </div>
    <p v-else-if="!busy && !error">没有符合查询的已确认招聘岗位。</p>
    <p v-if="busy" role="status">正在核对岗位与人才资料…</p>
    <p v-if="error" role="alert">{{ error }}</p>
  </section>
  <section v-if="window" class="module-state" aria-label="推荐窗口">
    <h2 class="type-title">{{ window.title }}</h2>
    <p v-if="refreshed" role="status">已按最新岗位画像刷新。</p>
    <p>已通过 {{ window.items.length }} · 待核验 {{ window.unknownCount }} · 不符合 {{ window.excludedCount }}</p>
    <div>
      <button class="register-button" type="button" :disabled="busy" @click="refresh()">刷新</button>
      <button v-if="window.hasMore && window.items.length < window.size" class="register-button" type="button" :disabled="busy" @click="refresh(true)">继续核验与补位</button>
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
              <ul><li v-for="(criterion, index) in candidate.requirements" :key="index">{{ criterion.requirement }} · {{ criterion.observation }}</li></ul>
            </details>
          </td>
        </tr>
      </tbody>
    </table>
    <p v-else>当前窗口还没有通过全部必要条件的候选人。</p>
  </section>
  </main>
</template>
