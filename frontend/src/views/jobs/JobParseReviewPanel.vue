<script setup lang="ts">
import { ref, watch } from 'vue'
import { jobError } from '../../api/jobs'
import { parsingApi } from '../../api/parsing'
import type { components } from '../../api/schema'

const props = defineProps<{ jobId: string }>()
const emit = defineEmits<{ close: []; resolved: [] }>()
const review = ref<components['schemas']['JobParseReview']>()
const busy = ref(false)
const loading = ref(true)
const error = ref('')
const labels: Record<string, string> = {
  title: '岗位名称', company_name: '用人单位', industry_name: '行业',
  summary_text: '岗位摘要', duties: '岗位职责', qualifications: '任职资格',
  salary_min: '薪资下限', salary_max: '薪资上限', job_work_time: '工作时间',
  job_work_address: '工作地址', job_plan: '试用与培训', job_onboarding: '入职清单',
  job_interview: '面试流程', job_contact: '招聘联系人数',
}

function display(value: unknown): string {
  if (value == null) return '未填写'
  if (Array.isArray(value)) return value.length ? value.map(display).join('\n') : '无'
  if (typeof value === 'object')
    return Object.entries(value).filter(([, item]) => item != null).map(([key, item]) => `${labels[key] ?? key}：${display(item)}`).join(' · ') || '未填写'
  return String(value)
}

watch(() => props.jobId, async (id, _previous, onCleanup) => {
  const controller = new AbortController()
  onCleanup(() => controller.abort())
  loading.value = true
  error.value = ''
  review.value = undefined
  try {
    review.value = await parsingApi.reparseReview('job', id, controller.signal)
  } catch (cause) {
    if (!controller.signal.aborted) error.value = jobError(cause)
  } finally {
    if (!controller.signal.aborted) loading.value = false
  }
}, { immediate: true })

async function resolve(decision: 'apply' | 'retain') {
  const current = review.value
  if (!current || busy.value || (decision === 'apply' && !current.canApply)) return
  busy.value = true
  error.value = ''
  try {
    await parsingApi.resolveReparseReview('job', props.jobId, {
      taskId: current.taskId,
      expectedEditToken: current.editToken,
      decision,
    })
    emit('resolved')
  } catch (cause) {
    error.value = jobError(cause)
  } finally {
    busy.value = false
  }
}
</script>

<template>
  <section class="detail-section parse-review" aria-label="解析冲突复核">
    <div class="review-heading">
      <h3>解析冲突复核</h3>
      <button type="button" class="text-button" @click="emit('close')">关闭</button>
    </div>
    <p v-if="error" role="alert">{{ error }}</p>
    <p v-if="loading" class="secondary">正在加载解析差异…</p>
    <template v-else-if="review">
      <p class="secondary">新结果尚未写入。采纳会用本次解析更新档案；保留当前档案则仅留存解析记录。</p>
      <p v-if="!review.canApply" class="secondary">招聘中不可更新档案，暂停招聘后才能采纳。</p>
      <div v-if="review.changes.length" class="detail-table-wrap">
        <table class="detail-table">
          <thead><tr><th>字段</th><th>当前档案</th><th>新解析结果</th></tr></thead>
          <tbody>
            <tr v-for="change in review.changes" :key="change.field">
              <th scope="row">{{ labels[change.field] ?? change.field }}</th>
              <td class="preserve-lines">{{ display(change.current) }}</td>
              <td class="preserve-lines">{{ display(change.proposed) }}</td>
            </tr>
          </tbody>
        </table>
      </div>
      <p v-else class="secondary">没有可显示的字段差异。</p>
      <div class="review-actions">
        <button type="button" :disabled="busy" @click="resolve('retain')">保留当前档案</button>
        <button type="button" class="primary" :disabled="busy || !review.canApply" @click="resolve('apply')">采纳解析结果</button>
      </div>
    </template>
  </section>
</template>

<style scoped>
.parse-review { margin-block-start: 12px; }
.review-heading, .review-actions { display: flex; align-items: center; gap: 8px; justify-content: space-between; }
.review-actions { justify-content: flex-end; margin-block-start: 12px; }
</style>
