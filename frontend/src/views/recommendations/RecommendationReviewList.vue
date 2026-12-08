<script setup lang="ts">
import { onUnmounted, ref, watch } from 'vue'
import type { components } from '../../api/schema'
import { request, ResumeApiError, withQuery } from '../../api/resumes'
import JobMatchResults from '../../components/management/JobMatchResults.vue'
import RecommendationFeedback from '../../components/management/RecommendationFeedback.vue'
import { recordWindowFeedback } from './projectSelection'
import { questionFor, reviewShortfall } from './reviewPresentation'

type Review = components['schemas']['RecommendationReview']
type Feedback = components['schemas']['RecommendationFeedback']
type ReviewPage = components['schemas']['RecommendationReviewPage']
const props = defineProps<{
  windowId: string; jobId: string; decision: 'pending' | 'excluded'; requirementId?: string; contactPermission?: Review['contactPermission'] | ''; readonly: boolean
}>()
const emit = defineEmits<{ feedback: [record: Feedback, windowId: string, talentId: string]; loaded: [rows: Review[]] }>()
const rows = ref<Review[]>([])
const nextCursor = ref<string | null>(null)
const loading = ref(false)
const error = ref('')
let inflight: AbortController | undefined

async function load(append = false) {
  inflight?.abort()
  const ctl = inflight = new AbortController()
  const afterId = append ? nextCursor.value : undefined
  if (!append) { rows.value = []; nextCursor.value = null }
  loading.value = true
  error.value = ''
  try {
    const response = await request<ReviewPage>(withQuery('/windows/' + encodeURIComponent(props.windowId) + '/reviews', {
      decision: props.decision, requirementId: props.requirementId, contactPermission: props.contactPermission, afterId, pageSize: 20,
    }), { signal: ctl.signal }, '/v1/recommendations')
    if (ctl.signal.aborted) return
    const ids = new Set(rows.value.map(row => row.talentId))
    rows.value = [...rows.value, ...response.items.filter(row => !ids.has(row.talentId))]
    nextCursor.value = response.nextCursor
    emit('loaded', response.items)
  } catch (cause) {
    if (!ctl.signal.aborted) error.value = cause instanceof ResumeApiError && cause.status
      ? cause.message : '无法读取明细，请检查连接后重试。'
  } finally {
    if (!ctl.signal.aborted) loading.value = false
  }
}

function saveFeedback(record: Feedback, windowId: string, talentId: string) {
  recordWindowFeedback({ id: props.windowId, items: rows.value }, props.readonly, windowId, talentId, record)
  emit('feedback', record, windowId, talentId)
}
watch(() => [props.windowId, props.requirementId, props.decision, props.contactPermission], () => void load(), { immediate: true })
onUnmounted(() => inflight?.abort())
</script>

<template>
  <div class="review-feed" :aria-busy="loading">
    <p v-if="loading && !rows.length" role="status" class="secondary">正在读取可见人才明细…</p>
    <p v-if="error" role="alert">{{ error }}
      <button type="button" class="text-button" @click="load(Boolean(rows.length))">重试读取</button>
    </p>
    <p v-else-if="!loading && !rows.length" class="secondary" role="status">当前筛选下暂无可查看的人才明细。</p>
    <ul v-if="rows.length" class="review-list" :aria-label="decision === 'pending' ? '待核验候选人' : '排除人才明细'">
      <li v-for="candidate in rows" :key="candidate.talentId">
        <div class="review-title">
          <RouterLink :to="{ name: 'talents', query: { id: candidate.talentId } }">人才 #{{ candidate.talentId }}</RouterLink>
          <span>核验时画像 v{{ candidate.profileVersion }}</span>
          <span v-if="decision === 'pending'" class="contact-state" :data-permission="candidate.contactPermission">
            {{ candidate.contactPermission === 'confirmed' ? '已记录联系授权' : '联系授权待确认' }}
          </span>
        </div>
        <ul v-if="decision === 'pending' && candidate.requirements.some(reviewShortfall)" class="missing">
          <li v-for="item in candidate.requirements.filter(reviewShortfall)" :key="item.requirementId || item.requirement">
            <strong>{{ item.requirement }}</strong>：{{ questionFor(item) }}
          </li>
        </ul>
        <RecommendationFeedback v-if="decision === 'pending'" v-slot="{ review }" :key="windowId + '/' + candidate.talentId"
          :window-id="windowId" :talent-id="candidate.talentId" :requirements="candidate.requirements"
          :records="candidate.feedback" :readonly="readonly" :allow-fit="false" @saved="saveFeedback">
          <details class="review-evidence">
            <summary>查看待核验条件</summary>
            <JobMatchResults :items="candidate.requirements" :job-id="jobId" :talent-id="candidate.talentId"
              :allow-feedback="!readonly" @review="review" />
          </details>
        </RecommendationFeedback>
        <details v-else class="review-evidence">
          <summary>查看明确不满足的条件与依据</summary>
          <JobMatchResults :items="candidate.requirements.filter(item => item.required && item.state === 'gap' &&
            (!requirementId || item.requirementId === requirementId))" :job-id="jobId" :talent-id="candidate.talentId" />
        </details>
      </li>
    </ul>
    <button v-if="nextCursor" type="button" class="register-button" :disabled="loading" @click="load(true)">
      {{ loading ? '正在读取…' : '继续查看明细' }}
    </button>
  </div>
</template>

<style scoped>
.review-feed > p, .review-feed > button { margin: 10px 16px; }
.review-list, .missing { list-style: none; margin: 0; padding: 0; }
.review-list > li { padding: 12px 16px; border-block-start: 1px solid var(--soft-rule); }
.review-title { display: flex; align-items: baseline; flex-wrap: wrap; gap: 8px; }
.review-title a { color: var(--candidate-blue); font-size: var(--font-size-emphasis); font-weight: var(--font-weight-strong); text-decoration: none; }
.review-title a:hover { text-decoration: underline; }
.review-title .contact-state[data-permission="confirmed"] { color: var(--candidate-green); }
.review-title span { color: var(--quiet); font-size: var(--font-size-caption); }
.missing { margin-block-start: 6px; color: var(--candidate-orange); }
.missing li { margin-block: 2px; }
.review-evidence { margin-block-start: 5px; }
.review-evidence summary { color: var(--accent); cursor: pointer; }
</style>
