<script setup lang="ts">
import { computed, onBeforeUnmount, ref } from 'vue'
import type { components } from '../../api/schema'
import { request, resumeErrorMessage } from '../../api/resumes'
import RecordTime from './RecordTime.vue'

type Requirement = components['schemas']['RequirementResult']
type Feedback = components['schemas']['RecommendationFeedback']
type Input = components['schemas']['RecommendationFeedbackInput']
const props = defineProps<{
  windowId: string; talentId: string; requirements: Requirement[]; records?: Feedback[]; readonly: boolean; allowFit: boolean
}>()
const emit = defineEmits<{ saved: [record: Feedback] }>()
const kindLabels = { fit: '整体评价', follow_up: '补证', mapping: '映射问题', calibration: '建议校准' } as const
const verdictLabels = { 1: '匹配', 2: '不匹配', 3: '信息不足' } as const
const kind = ref<Input['kind']>(props.allowFit ? 'fit' : 'follow_up')
const requirementId = ref('')
const verdict = ref<Input['verdict']>(null)
const reason = ref('')
const editing = ref(false)
const saving = ref(false)
const error = ref('')
const saved = ref(false)
const requirements = computed(() => props.requirements.filter(requirement => requirement.requirementId))
const availableKinds = computed(() => (['fit', 'follow_up', 'mapping', 'calibration'] as const)
  .filter(value => value === 'fit' ? props.allowFit : requirements.value.length > 0))
const canSave = computed(() => Boolean(reason.value.trim() && (kind.value === 'fit' ? verdict.value : requirementId.value)))
const controller = new AbortController()
let attempt: { body: string; requestKey: string } | undefined
onBeforeUnmount(() => controller.abort())

async function save() {
  if (saving.value || props.readonly || !canSave.value) return
  const payload = {
    kind: kind.value, reason: reason.value.trim(),
    requirementId: kind.value === 'fit' ? undefined : requirementId.value,
    verdict: kind.value === 'fit' ? verdict.value : undefined,
  }
  const body = JSON.stringify(payload)
  if (attempt?.body !== body) attempt = { body, requestKey: crypto.randomUUID() }
  saving.value = true
  error.value = ''
  try {
    const record = await request<Feedback>(`/windows/${encodeURIComponent(props.windowId)}/candidates/${encodeURIComponent(props.talentId)}/feedback`, {
      method: 'POST', signal: controller.signal, headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ ...payload, requestKey: attempt.requestKey }),
    }, '/v1/recommendations')
    if (controller.signal.aborted) return
    emit('saved', record)
    editing.value = false
    saved.value = true
    reason.value = ''
    attempt = undefined
  } catch (cause) {
    if (!controller.signal.aborted) error.value = resumeErrorMessage(cause, '暂时无法保存招聘反馈，请重试。')
  } finally {
    saving.value = false
  }
}

function requirementName(id: string) {
  return requirements.value.find(requirement => requirement.requirementId === id)?.requirement || `条件 #${id}`
}
</script>

<template>
  <div v-if="records?.length || !readonly && (allowFit || requirements.length)" class="recommendation-feedback">
    <details v-if="records?.length">
      <summary>反馈记录（{{ records.length }}）</summary>
      <ul>
        <li v-for="record in records" :key="record.id">
          <strong>{{ kindLabels[record.kind] }}</strong>
          <span v-if="record.verdict"> · {{ verdictLabels[record.verdict] }}</span>
          <span v-if="record.requirementId"> · {{ requirementName(record.requirementId) }}</span>
          <RecordTime class="secondary" :value="record.createdAt" />
          <p>{{ record.reason }}</p>
        </li>
      </ul>
    </details>
    <template v-if="!readonly">
      <button v-if="!editing" type="button" class="text-button" @click="editing = true; saved = false; error = ''">记录反馈</button>
      <form v-else @submit.prevent="save">
        <fieldset :disabled="saving">
          <label>反馈类型
            <select v-model="kind">
              <option v-for="value in availableKinds" :key="value" :value="value">{{ kindLabels[value] }}</option>
            </select>
          </label>
          <label v-if="kind === 'fit'">评价结论
            <select v-model="verdict" required>
              <option :value="null" disabled>请选择</option>
              <option v-for="(label, value) in verdictLabels" :key="value" :value="Number(value)">{{ label }}</option>
            </select>
          </label>
          <label v-else>岗位条件
            <select v-model="requirementId" required>
              <option value="" disabled>请选择</option>
              <option v-for="requirement in requirements" :key="requirement.requirementId!" :value="requirement.requirementId">{{ requirement.requirement }}</option>
            </select>
          </label>
          <label>原因<textarea v-model="reason" rows="2" maxlength="500" required /></label>
          <p v-if="error" class="inline-error" role="alert">{{ error }}</p>
          <div class="feedback-actions">
            <button type="button" class="text-button" @click="editing = false">取消</button>
            <button type="submit" class="register-button" :disabled="!canSave">{{ saving ? '正在保存…' : '保存反馈' }}</button>
          </div>
        </fieldset>
      </form>
      <p v-if="saved" role="status">已保存反馈。</p>
    </template>
  </div>
</template>

<style scoped>
.recommendation-feedback { margin-block-start: 6px; display: grid; gap: 4px; }
.recommendation-feedback summary { cursor: pointer; color: var(--accent); }
.recommendation-feedback ul { margin: 0; padding-inline-start: 1.3em; }
.recommendation-feedback p { margin: 3px 0; overflow-wrap: anywhere; }
.recommendation-feedback > .text-button { justify-self: start; }
.recommendation-feedback fieldset { display: grid; gap: 6px; min-width: 0; border: 1px solid var(--rule); margin: 0; padding: 8px; }
.recommendation-feedback label { display: grid; gap: 3px; }
.recommendation-feedback time { margin-inline-start: 8px; }
.feedback-actions { display: flex; align-items: center; justify-content: end; gap: 8px; }
</style>
