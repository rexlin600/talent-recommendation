<script setup lang="ts">
import { onBeforeUnmount, ref } from 'vue'
import type { components } from '../../api/schema'
import { request, resumeErrorMessage } from '../../api/resumes'
import JobMatchResults from './JobMatchResults.vue'

type Review = components['schemas']['RecommendationReview']
const props = defineProps<{ windowId: string; jobId: string; requirementId: string }>()
const rows = ref<Review[]>()
const loading = ref(false)
const error = ref('')
const controller = new AbortController()
onBeforeUnmount(() => controller.abort())

async function load() {
  if (rows.value || loading.value) return
  loading.value = true
  error.value = ''
  try {
    rows.value = await request<Review[]>(
      `/windows/${encodeURIComponent(props.windowId)}/exclusions/${encodeURIComponent(props.requirementId)}`,
      { signal: controller.signal }, '/v1/recommendations',
    )
  } catch (cause) {
    if (!controller.signal.aborted) error.value = resumeErrorMessage(cause, '暂时无法读取排除明细，请重试。')
  } finally {
    loading.value = false
  }
}
</script>

<template>
  <details class="exclusion-details" @toggle="event => (event.currentTarget as HTMLDetailsElement).open && load()">
    <summary>查看排除明细</summary>
    <p v-if="loading" role="status">正在读取排除明细…</p>
    <p v-else-if="error" role="alert">{{ error }} <button type="button" class="text-button" @click="load">重试</button></p>
    <ul v-else-if="rows?.length">
      <li v-for="candidate in rows" :key="candidate.talentId">
        <RouterLink class="text-button" :to="{ name: 'talents', query: { id: candidate.talentId } }">人才 #{{ candidate.talentId }}</RouterLink>
        <JobMatchResults :items="candidate.requirements.filter(item => item.requirementId === requirementId)" :job-id="jobId" />
      </li>
    </ul>
    <p v-else-if="rows">当前没有可查看的排除明细。</p>
  </details>
</template>

<style scoped>
.exclusion-details { grid-column: 1 / -1; }
.exclusion-details summary { cursor: pointer; color: var(--accent); }
.exclusion-details ul { list-style: none; margin: 4px 0; padding-inline-start: 12px; }
.exclusion-details li { padding-block: 4px; }
</style>
