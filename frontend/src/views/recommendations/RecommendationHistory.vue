<script setup lang="ts">
import { onUnmounted, ref, watch } from 'vue'
import type { components } from '../../api/schema'
import { request, ResumeApiError, withQuery } from '../../api/resumes'
import RecordTime from '../../components/management/RecordTime.vue'

type HistoryPage = components['schemas']['Page_RecommendationHistoryEntry_']
const props = defineProps<{ jobId?: string; jobTitle?: string }>()
const emit = defineEmits<{ close: [] }>()
const jobOnly = ref(false)
const search = ref('')
const applied = ref('')
const page = ref<HistoryPage>()
const loading = ref(false)
const error = ref('')
let inflight: AbortController | undefined
async function load(pageNo = 1) {
  inflight?.abort()
  const ctl = inflight = new AbortController()
  loading.value = true
  error.value = ''
  try {
    const result = await request<HistoryPage>(withQuery('/history', {
      search: applied.value, jobId: jobOnly.value ? props.jobId : undefined, pageNo, pageSize: 20,
    }), { signal: ctl.signal }, '/v1/recommendations')
    if (!ctl.signal.aborted) page.value = result
  } catch (cause) {
    if (!ctl.signal.aborted) {
      error.value = cause instanceof ResumeApiError && cause.status ? cause.message : '无法读取推荐历史，请检查连接后重试。'
    }
  } finally {
    if (!ctl.signal.aborted) loading.value = false
  }
}
function submit() { applied.value = search.value.trim(); void load() }
watch(() => props.jobId, value => { if (!value && jobOnly.value) jobOnly.value = false; else if (jobOnly.value) void load() })
watch(jobOnly, () => void load())
void load()
onUnmounted(() => inflight?.abort())
</script>

<template>
  <section class="history-panel" aria-labelledby="recommendation-history-heading">
    <header><h2 id="recommendation-history-heading">推荐历史</h2><button type="button" class="text-button" @click="emit('close')">关闭历史</button></header>
    <p>可查找已有推荐窗口，包括已停止招聘的项目。打开后只读，不显示当前姓名或联系方式。</p>
    <form class="history-search" role="search" aria-label="查询推荐历史" @submit.prevent="submit">
      <label for="recommendation-history-search" class="sr-only">搜索历史窗口</label>
      <input id="recommendation-history-search" v-model="search" type="search" maxlength="128" placeholder="搜索岗位名称或企业" />
      <button type="submit" class="register-button">查询历史</button>
      <label v-if="jobId" class="history-scope"><input v-model="jobOnly" type="checkbox" />仅当前项目<span v-if="jobTitle">（{{ jobTitle }}）</span></label>
    </form>
    <p v-if="loading" role="status">正在读取历史窗口…</p>
    <p v-else-if="error" role="alert">{{ error }} <button type="button" class="text-button" @click="load()">重试</button></p>
    <p v-else-if="!page?.list.length" role="status">没有符合查询的历史窗口。</p>
    <template v-else>
      <ul>
        <li v-for="item in page.list" :key="item.id">
          <RouterLink class="text-button" :to="{ name: 'recommendations', query: { window: item.id, historical: 'true' } }" @click="emit('close')">
            {{ item.title }}
          </RouterLink>
          <span>窗口 #{{ item.id }}</span>
          <span>{{ item.recruiting ? '招聘中' : '已停止招聘或已过期' }}<template v-if="item.replacementWindowId"> · 已更新</template></span>
          <RecordTime :value="item.createdAt" />
        </li>
      </ul>
      <nav v-if="page.total > page.pageSize" aria-label="推荐历史分页">
        <button type="button" class="register-button" :disabled="page.pageNo <= 1" @click="load(page.pageNo - 1)">上一页</button>
        <span>第 {{ page.pageNo }} / {{ Math.ceil(page.total / page.pageSize) }} 页</span>
        <button type="button" class="register-button" :disabled="page.pageNo * page.pageSize >= page.total" @click="load(page.pageNo + 1)">下一页</button>
      </nav>
    </template>
  </section>
</template>

<style scoped>
.history-panel { border: 1px solid var(--rule); background: var(--paper); border-radius: 8px; margin-block-end: 12px; padding: 10px 14px; }
.history-panel header, .history-panel form, .history-panel li, .history-panel nav { display: flex; align-items: center; flex-wrap: wrap; gap: 6px 12px; }
.history-panel header { justify-content: space-between; }
.history-panel h2 { margin: 0; }
.history-panel p, .history-panel nav, .history-panel span { color: var(--quiet); }
.history-panel p { margin: 5px 0 8px; }
.history-panel ul { list-style: none; margin: 8px 0 2px; padding: 0; max-height: 17em; overflow: auto; }
.history-panel li { padding: 6px 0; border-block-start: 1px solid var(--soft-rule); overflow-wrap: anywhere; }
.history-panel nav { margin-block-start: 8px; }
.history-search input[type='search'] { max-width: 100%; }
.history-scope { display: inline-flex; align-items: center; gap: 4px; flex-wrap: wrap; }
</style>
