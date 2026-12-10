<script setup lang="ts">
import { computed, nextTick, onBeforeUnmount, ref } from 'vue'
import type { components } from '../../api/schema'
import { request, resumeErrorMessage } from '../../api/resumes'
import RecordTime from './RecordTime.vue'

type Requirement = components['schemas']['RequirementResult']
type Feedback = components['schemas']['RecommendationFeedback']
type Input = components['schemas']['RecommendationFeedbackInput']
const props = defineProps<{
  windowId: string; talentId: string; requirements: Requirement[]; records?: Feedback[]; readonly: boolean; allowFit: boolean
}>()
const emit = defineEmits<{ saved: [record: Feedback, windowId: string, talentId: string] }>()
const kindLabels = { fit: '整体评价', follow_up: '补证', mapping: '映射问题', calibration: '建议校准' } as const
const quickVerdicts = [1, 2, 3] as const
const verdictLabels = { 1: '匹配', 2: '不匹配', 3: '信息不足' } as const
const kind = ref<Input['kind']>(props.allowFit ? 'fit' : 'follow_up')
const requirementId = ref('')
const verdict = ref<Input['verdict']>(null)
const reason = ref('')
const editing = ref(false)
const saving = ref(false)
const error = ref('')
const saved = ref(false)
const reasonInput = ref<HTMLTextAreaElement>()
const latestFit = computed(() => props.records?.filter(record => record.kind === 'fit' && record.verdict != null)
  .reduce<Feedback | undefined>((latest, current) => !latest || current.id.length > latest.id.length ||
    current.id.length === latest.id.length && current.id > latest.id ? current : latest, undefined))
const requirements = computed(() => props.requirements.filter(requirement => requirement.requirementId))
const availableKinds = computed(() => (['fit', 'follow_up', 'mapping', 'calibration'] as const)
  .filter(value => value === 'fit' ? props.allowFit : requirements.value.length > 0))
const canSave = computed(() => Boolean(reason.value.trim() && (kind.value === 'fit' ? verdict.value : requirementId.value)))
const controller = new AbortController()
let attempt: { body: string; requestKey: string } | undefined
onBeforeUnmount(() => controller.abort())

async function save() {
  if (saving.value || props.readonly || !canSave.value) return
  const { windowId, talentId } = props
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
    const record = await request<Feedback>(`/windows/${encodeURIComponent(windowId)}/candidates/${encodeURIComponent(talentId)}/feedback`, {
      method: 'POST', signal: controller.signal, headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ ...payload, requestKey: attempt.requestKey }),
    }, '/v1/recommendations')
    if (controller.signal.aborted) return
    emit('saved', record, windowId, talentId)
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

function start(nextKind?: Input['kind'], target?: string, nextVerdict: Input['verdict'] = null) {
  if (props.readonly || saving.value) return
  const next = nextKind ?? (props.allowFit ? 'fit' : 'follow_up')
  if (kind.value !== next || requirementId.value !== (target ?? '') || verdict.value !== nextVerdict) reason.value = ''
  kind.value = next
  requirementId.value = target ?? ''
  verdict.value = nextVerdict
  editing.value = true
  saved.value = false
  error.value = ''
  if (target || nextVerdict) void nextTick(() => reasonInput.value?.focus())
}

function requirementName(id: string) {
  return requirements.value.find(requirement => requirement.requirementId === id)?.requirement || `条件 #${id}`
}
</script>

<template>
  <slot :review="(id: string) => start('follow_up', id)" />
  <div v-if="records?.length || !readonly && (allowFit || requirements.length)" class="recommendation-feedback">
    <div v-if="latestFit?.verdict" class="feedback-verdict">最新人工评价 <strong :data-verdict="latestFit.verdict">{{ verdictLabels[latestFit.verdict] }}</strong></div>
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
      <div v-if="!editing" class="feedback-entry">
        <button type="button" class="text-button" @click="start()">{{ latestFit ? '更新评价或记录反馈' : '记录反馈' }}</button>
        <template v-if="allowFit && !latestFit">
          <button v-for="value in quickVerdicts" :key="value" type="button" class="quick-verdict"
            @click="start('fit', undefined, value)">评为{{ verdictLabels[value] }}</button>
        </template>
      </div>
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
          <label>原因<textarea ref="reasonInput" v-model="reason" rows="2" maxlength="500" required /></label>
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
.feedback-verdict { color: var(--quiet); font-size: var(--font-size-meta); }
.feedback-verdict strong { --verdict-color: var(--candidate-teal); padding: 2px 6px; border-radius: 4px; color: var(--verdict-color); background: color-mix(in srgb, var(--verdict-color) 9%, var(--paper)); }
.feedback-verdict [data-verdict='2'] { --verdict-color: var(--candidate-red); }
.feedback-verdict [data-verdict='3'] { --verdict-color: var(--candidate-orange); }
.recommendation-feedback summary { cursor: pointer; color: var(--accent); }
.recommendation-feedback ul { margin: 0; padding-inline-start: 1.3em; }
.recommendation-feedback p { margin: 3px 0; overflow-wrap: anywhere; }
.feedback-entry { display: flex; align-items: center; flex-wrap: wrap; gap: 4px 8px; }
.quick-verdict { padding: 2px 6px; border: 1px solid var(--rule); border-radius: 4px; background: var(--paper); color: var(--accent); font-size: var(--font-size-caption); }
.quick-verdict:hover { background: var(--accent-soft); }
.recommendation-feedback fieldset { display: grid; gap: 6px; min-width: 0; border: 1px solid var(--rule); margin: 0; padding: 8px; }
.recommendation-feedback label { display: grid; gap: 3px; }
.recommendation-feedback time { margin-inline-start: 8px; }
.feedback-actions { display: flex; align-items: center; justify-content: end; gap: 8px; }
</style>
