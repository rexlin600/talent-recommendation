<script setup lang="ts">
import { computed, nextTick, onBeforeUnmount, ref } from 'vue'
import type { components } from '../../api/schema'
import { request, apiErrorMessage } from '../../api/client'
import RecordTime from './RecordTime.vue'

type Requirement = components['schemas']['RequirementResult']
type Feedback = components['schemas']['RecommendationFeedback']
type Input = components['schemas']['RecommendationFeedbackInput']
const props = defineProps<{
  windowId: string
  talentId: string
  requirements: Requirement[]
  records?: Feedback[]
  readonly: boolean
  allowFit: boolean
}>()
const emit = defineEmits<{ saved: [record: Feedback, windowId: string, talentId: string] }>()
const kindLabels = {
  fit: '整体评价',
  follow_up: '补证',
  mapping: '映射问题',
  calibration: '建议校准',
} as const
const quickVerdicts = [1, 2] as const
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
const latestFit = computed(() =>
  props.records
    ?.filter(record => record.kind === 'fit' && record.verdict != null)
    .reduce<
      Feedback | undefined
    >((latest, current) => (!latest || current.id.length > latest.id.length || (current.id.length === latest.id.length && current.id > latest.id) ? current : latest), undefined),
)
const requirements = computed(() => props.requirements.filter(requirement => requirement.requirementId))
const availableKinds = computed(() =>
  (['fit', 'follow_up', 'mapping', 'calibration'] as const).filter(value =>
    value === 'fit' ? props.allowFit : requirements.value.length > 0,
  ),
)
const canSave = computed(() =>
  Boolean(reason.value.trim() && (kind.value === 'fit' ? verdict.value : requirementId.value)),
)
const controller = new AbortController()
let attempt: { body: string; requestKey: string } | undefined
onBeforeUnmount(() => controller.abort())

async function save() {
  if (saving.value || props.readonly || !canSave.value) return
  const { windowId, talentId } = props
  const payload = {
    kind: kind.value,
    reason: reason.value.trim(),
    requirementId: kind.value === 'fit' ? undefined : requirementId.value,
    verdict: kind.value === 'fit' ? verdict.value : undefined,
  }
  const body = JSON.stringify(payload)
  if (attempt?.body !== body) attempt = { body, requestKey: crypto.randomUUID() }
  saving.value = true
  error.value = ''
  try {
    const record = await request<Feedback>(
      `/windows/${encodeURIComponent(windowId)}/candidates/${encodeURIComponent(talentId)}/feedback`,
      {
        method: 'POST',
        signal: controller.signal,
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ ...payload, requestKey: attempt.requestKey }),
      },
      '/v1/recommendations',
    )
    if (controller.signal.aborted) return
    emit('saved', record, windowId, talentId)
    editing.value = false
    saved.value = true
    reason.value = ''
    attempt = undefined
  } catch (cause) {
    if (!controller.signal.aborted) error.value = apiErrorMessage(cause, '暂时无法保存招聘反馈，请重试。')
  } finally {
    saving.value = false
  }
}

function start(nextVerdict: Input['verdict'] = null) {
  if (props.readonly || saving.value) return
  const nextKind = props.allowFit ? 'fit' : 'follow_up'
  if (kind.value !== nextKind || requirementId.value || verdict.value !== nextVerdict) reason.value = ''
  kind.value = nextKind
  requirementId.value = ''
  verdict.value = nextVerdict
  editing.value = true
  saved.value = false
  error.value = ''
  void nextTick(() => reasonInput.value?.focus())
}

function requirementName(id: string) {
  return (
    requirements.value.find(requirement => requirement.requirementId === id)?.requirement || `条件 #${id}`
  )
}
</script>

<template>
  <div
    v-if="$slots.heading || records?.length || (!readonly && (allowFit || requirements.length))"
    class="recommendation-feedback"
  >
    <div class="feedback-heading">
      <slot name="heading" />
      <div v-if="!readonly && (allowFit || requirements.length)" class="feedback-entry">
        <slot name="actions" />
        <div v-if="allowFit" class="feedback-options" role="group" aria-label="反馈评价">
          <button
            v-for="value in quickVerdicts"
            :key="value"
            type="button"
            class="quick-verdict"
            :disabled="saving"
            :aria-pressed="editing && kind === 'fit' && verdict === value"
            @click="start(value)"
          >
            {{ verdictLabels[value] }}
          </button>
        </div>
        <button v-else type="button" class="text-button" :disabled="saving" @click="start()">记录反馈</button>
      </div>
    </div>
    <span v-if="latestFit?.verdict" class="feedback-verdict"
      >最新人工评价
      <strong :data-verdict="latestFit.verdict">{{ verdictLabels[latestFit.verdict] }}</strong></span
    >
    <template v-if="!readonly">
      <form v-if="editing" @submit.prevent="save" @keydown.esc.stop="!saving && (editing = false)">
        <fieldset :disabled="saving">
          <label
            >反馈类型
            <select v-model="kind">
              <option v-for="value in availableKinds" :key="value" :value="value">
                {{ kindLabels[value] }}
              </option>
            </select>
          </label>
          <label v-if="kind === 'fit'"
            >评价结论
            <select v-model="verdict" required>
              <option :value="null" disabled>请选择</option>
              <option v-for="(label, value) in verdictLabels" :key="value" :value="Number(value)">
                {{ label }}
              </option>
            </select>
          </label>
          <label v-else
            >岗位条件
            <select v-model="requirementId" required>
              <option value="" disabled>请选择</option>
              <option
                v-for="requirement in requirements"
                :key="requirement.requirementId!"
                :value="requirement.requirementId"
              >
                {{ requirement.requirement }}
              </option>
            </select>
          </label>
          <label class="reason-field"
            >原因<textarea ref="reasonInput" v-model="reason" rows="2" maxlength="500" required />
          </label>
          <p v-if="error" class="inline-error" role="alert">{{ error }}</p>
          <div class="feedback-actions">
            <button type="button" class="text-button" @click="editing = false">取消</button>
            <button type="submit" class="register-button primary" :disabled="!canSave">
              {{ saving ? '正在保存…' : '保存反馈' }}
            </button>
          </div>
        </fieldset>
      </form>
      <p v-if="saved" role="status">已保存反馈。</p>
    </template>
    <section v-if="records?.length" class="feedback-history" aria-label="反馈记录">
      <div v-for="record in records" :key="record.id">
        <strong>{{ kindLabels[record.kind] }}</strong>
        <span v-if="record.verdict"> · {{ verdictLabels[record.verdict] }}</span>
        <span v-if="record.requirementId"> · {{ requirementName(record.requirementId) }}</span>
        <RecordTime class="secondary" :value="record.createdAt" />
        <p>{{ record.reason }}</p>
      </div>
    </section>
  </div>
</template>

<style scoped>
.recommendation-feedback {
  --detail-title-color: var(--accent);
  display: grid;
  gap: 10px;
  min-width: 0;
}
.feedback-verdict {
  color: var(--detail-title-color);
  font-size: var(--font-size-meta);
}
.feedback-verdict strong {
  --verdict-color: var(--candidate-teal);
  padding: 2px 6px;
  border-radius: 4px;
  color: var(--verdict-color);
  background: color-mix(in srgb, var(--verdict-color) 9%, var(--paper));
}
.feedback-verdict [data-verdict='2'] {
  --verdict-color: var(--candidate-red);
}
.feedback-verdict [data-verdict='3'] {
  --verdict-color: var(--candidate-orange);
}
.feedback-history {
  font-size: var(--font-size-meta);
  color: var(--quiet);
}
.feedback-history > div {
  display: flex;
  flex-wrap: wrap;
  align-items: baseline;
  gap: 4px;
}
.feedback-history p {
  margin: 0 0 0 5px;
  overflow-wrap: anywhere;
}
.feedback-heading {
  display: flex;
  align-items: center;
  justify-content: space-between;
  flex-wrap: wrap;
  gap: 5px 12px;
}
.feedback-entry {
  min-width: 0;
  margin-inline-start: auto;
}
.feedback-options {
  display: flex;
  align-items: center;
  justify-content: flex-end;
  flex-wrap: wrap;
  gap: 7px;
}
.quick-verdict {
  min-height: 30px;
  min-width: 58px;
  padding: 4px 10px;
  border: 1px solid var(--control-border);
  border-radius: 6px;
  background: var(--paper);
  color: var(--quiet);
  font-size: var(--font-size-body);
  font-weight: var(--font-weight-semibold);
}
.quick-verdict:is(:hover, [aria-pressed='true']) {
  border-color: var(--accent);
  color: var(--accent);
  background: var(--accent-soft);
}
.quick-verdict:first-child {
  background: var(--accent);
  color: var(--paper);
  border-color: var(--accent);
}
.quick-verdict:first-child:hover {
  background: var(--candidate-teal);
}
.recommendation-feedback fieldset {
  display: grid;
  grid-template-columns: minmax(7.5rem, 1fr) minmax(8rem, 1.2fr) minmax(12rem, 3fr) auto;
  align-items: start;
  gap: 10px;
  min-width: 0;
  border: 0;
  background: var(--desk);
  margin: 0;
  padding: 12px;
  border-radius: 8px;
}
.recommendation-feedback label {
  display: grid;
  gap: 4px;
  min-width: 0;
  color: var(--quiet);
}
.recommendation-feedback :is(select, textarea) {
  min-width: 0;
  width: 100%;
}
.recommendation-feedback time {
  margin-inline-start: 8px;
}
.feedback-actions {
  display: flex;
  align-items: center;
  justify-content: end;
  gap: 10px;
  align-self: center;
}
.inline-error {
  grid-column: 1 / -1;
  order: 2;
  margin: 0;
}
@container talent-panel (max-width: 48rem) {
  .recommendation-feedback fieldset {
    grid-template-columns: repeat(2, minmax(0, 1fr));
  }
  .feedback-actions,
  .reason-field {
    grid-column: 1 / -1;
  }
  .quick-verdict {
    min-height: 34px;
  }
}
</style>
