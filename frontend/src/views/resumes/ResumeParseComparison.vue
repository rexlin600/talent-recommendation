<script setup lang="ts">
import { parsingApi } from '../../api/parsing'
import { ArrowLeft, Close } from '@element-plus/icons-vue'
import { computed, nextTick, onBeforeUnmount, onMounted, ref, useId } from 'vue'
import { type ReparseDecision, type ReparseReview, type ResumeDetail } from '../../api/resumes'
import { ApiError, apiErrorMessage } from '../../api/client'
import ResumeContactVisibility from './ResumeContactVisibility.vue'
import { evidenceFieldLabel, evidenceValueLabel, resumeProfileGroups } from './resumeProfileFields'

const props = defineProps<{ resumeId: string; opener?: HTMLButtonElement }>()
const emit = defineEmits<{ close: [refresh: boolean]; saved: [detail: ResumeDetail] }>()
const titleId = useId()
const dialog = ref<HTMLDialogElement>()
const heading = ref<HTMLElement>()
const stepHeading = ref<HTMLElement>()
const body = ref<HTMLElement>()
const alert = ref<HTMLElement>()
const review = ref<ReparseReview>()
const revealedReview = ref<ReparseReview>()
const choices = ref<Record<string, ReparseDecision>>({})
const currentIndex = ref(0)
const loading = ref(true)
const saving = ref(false)
const revealing = ref(false)
const error = ref('')
const stale = ref(false)
let request: AbortController | undefined
let refreshed = false
let mounted = false

type Step = ReparseReview['steps'][number]
type Field = Step['fields'][number]
const labels: Record<ReparseDecision, string> = {
  archive: '档案当前值',
  parsed: '本次解析结果',
}
const steps = computed(() => (revealedReview.value ?? review.value)?.steps ?? [])
const step = computed(() => steps.value[currentIndex.value])
const summary = computed(() => Boolean(steps.value.length && currentIndex.value === steps.value.length))
const answered = computed(() => steps.value.filter(item => choices.value[item.id]))
const adopted = computed(() => answered.value.filter(item => choices.value[item.id] === 'parsed').length)
const multipleAttempts = computed(() => new Set(steps.value.map(item => item.attemptNo)).size > 1)

function recordName(item: Step) {
  const [section, ordinal] = item.recordPath.split('.')
  const group = resumeProfileGroups.find(item => item.key === section)?.title ?? '档案资料'
  return ordinal === undefined ? group : `${group} ${Number(ordinal) + 1}`
}

function fieldLabel(path: string) {
  return evidenceFieldLabel(path).split(' / ').at(-1) ?? path
}

function printable(value: Field['archive'], empty: string, missing: string) {
  if (!value) return missing
  return evidenceValueLabel(value.field, value.value) || empty
}

function diff(current: string, parsed: string) {
  const before = Array.from(current)
  const after = Array.from(parsed)
  const common = Math.min(before.length, after.length)
  let prefix = 0
  let suffix = 0
  while (prefix < common && before[prefix] === after[prefix]) prefix++
  while (suffix < common - prefix && before[before.length - suffix - 1] === after[after.length - suffix - 1])
    suffix++
  const parts = (characters: string[]) => ({
    prefix: characters.slice(0, prefix).join(''),
    change: characters.slice(prefix, characters.length - suffix).join(''),
    suffix: characters.slice(characters.length - suffix).join(''),
  })
  return [parts(before), parts(after)] as const
}

const fieldRows = computed(() =>
  (step.value?.fields ?? []).map(field => {
    const current = field.archive ? evidenceValueLabel(field.archive.field, field.archive.value) : ''
    const parsed = evidenceValueLabel(field.parsed.field, field.parsed.value)
    const [before, after] = diff(current, parsed)
    return {
      field: field.field,
      label: fieldLabel(field.field),
      archive: before,
      parsed: after,
      archiveEmpty: printable(field.archive, '未填写', '无对应档案记录'),
      parsedEmpty: '未提取',
      hasArchiveValue: Boolean(current),
      hasParsedValue: Boolean(parsed),
    }
  }),
)

function move(index: number) {
  currentIndex.value = index
  void nextTick(() => {
    body.value?.scrollTo(0, 0)
    ;(stepHeading.value ?? heading.value)?.focus({ preventScroll: true })
  })
}

function choose(decision: ReparseDecision) {
  const current = step.value
  if (!current || stale.value || (decision === 'parsed' && current.unavailableReason)) return
  choices.value[current.id] = decision
  const next = steps.value.findIndex((item, index) => index > currentIndex.value && !choices.value[item.id])
  const remaining = next === -1 ? steps.value.findIndex(item => !choices.value[item.id]) : next
  move(remaining === -1 ? steps.value.length : remaining)
}

async function load() {
  refreshed ||= stale.value
  request?.abort()
  const controller = new AbortController()
  request = controller
  loading.value = true
  error.value = ''
  try {
    const result = await parsingApi.reparseReview('resume', props.resumeId, controller.signal)
    if (controller.signal.aborted) return
    review.value = result
    revealedReview.value = undefined
    choices.value = {}
    stale.value = false
    move(0)
  } catch (cause) {
    if (!controller.signal.aborted) {
      stale.value ||= cause instanceof ApiError && cause.status === 409
      error.value = apiErrorMessage(cause, '无法读取待复核的解析冲突。')
    }
  } finally {
    if (!controller.signal.aborted) loading.value = false
  }
}

async function toggleContacts() {
  if (revealedReview.value) {
    revealedReview.value = undefined
    return
  }
  if (!review.value?.contactsMasked || revealing.value || saving.value || stale.value) return
  const controller = new AbortController()
  request = controller
  revealing.value = true
  error.value = ''
  try {
    const result = await parsingApi.reparseReview('resume', props.resumeId, controller.signal, false)
    if (controller.signal.aborted) return
    if (result.taskId !== review.value.taskId || result.revision !== review.value.revision) {
      stale.value = true
      error.value = '档案或待复核任务已更新，请重新读取。'
      return
    }
    revealedReview.value = result
  } catch (cause) {
    if (!controller.signal.aborted) {
      stale.value ||= cause instanceof ApiError && cause.status === 409
      error.value = apiErrorMessage(cause, '暂时无法显示联系方式。')
    }
  } finally {
    if (!controller.signal.aborted) revealing.value = false
  }
}

async function save() {
  if (
    !review.value ||
    saving.value ||
    revealing.value ||
    stale.value ||
    answered.value.length !== steps.value.length
  )
    return
  error.value = ''
  saving.value = true
  try {
    const result = await parsingApi.resolveReparseReview('resume', props.resumeId, {
      expectedRevision: review.value.revision,
      taskId: review.value.taskId,
      decisions: { ...choices.value },
    })
    if (mounted) emit('saved', result)
  } catch (cause) {
    if (!mounted) return
    stale.value = cause instanceof ApiError && cause.status === 409
    error.value = stale.value
      ? '档案或待复核任务已更新，请重新读取后核对。'
      : apiErrorMessage(cause, '确认入库失败，请重试。')
    await nextTick()
    alert.value?.focus()
  } finally {
    saving.value = false
  }
}

function close() {
  if (!saving.value) emit('close', stale.value || refreshed)
}

onMounted(() => {
  mounted = true
  dialog.value?.showModal()
  heading.value?.focus({ preventScroll: true })
  void load()
})

onBeforeUnmount(() => {
  mounted = false
  request?.abort()
  dialog.value?.close()
  if (props.opener?.isConnected) props.opener.focus({ preventScroll: true })
})
</script>

<template>
  <dialog
    ref="dialog"
    class="reparse-review workbench-overlay workbench-dialog"
    :aria-labelledby="titleId"
    :aria-busy="loading || saving"
    @cancel.prevent="close"
  >
    <header class="drawer-header dialog-header">
      <h2 :id="titleId" ref="heading" tabindex="-1" class="type-title">
        {{ summary ? '确认复核结果' : '解析冲突复核' }}
      </h2>
      <div class="review-header-actions">
        <span v-if="step" class="record-status" data-tone="warning" role="status"
          >第 {{ currentIndex + 1 }} / {{ steps.length }} 项</span
        >
        <span v-else-if="summary" class="record-status" data-tone="positive"
          >已处理 {{ answered.length }} / {{ steps.length }} 项</span
        >
        <button
          type="button"
          class="overlay-icon-button"
          aria-label="关闭弹窗"
          :disabled="saving"
          @click="close"
        >
          <Close aria-hidden="true" />
        </button>
      </div>
    </header>

    <div ref="body" class="dialog-body review-body">
      <section v-if="error" ref="alert" class="review-error" role="alert" tabindex="-1">
        <p>{{ error }}</p>
        <button v-if="stale || !review" type="button" class="text-button" :disabled="loading" @click="load">
          {{ stale ? '重新读取冲突' : '重试' }}
        </button>
      </section>
      <p v-if="loading" class="secondary" role="status">正在读取解析冲突…</p>
      <template v-else-if="step">
        <div
          class="review-progress"
          role="progressbar"
          aria-label="已处理的冲突项"
          :aria-valuemin="0"
          :aria-valuemax="steps.length"
          :aria-valuenow="answered.length"
        >
          <span
            v-for="(item, index) in steps"
            :key="item.id"
            :class="{ 'progress-complete': choices[item.id], 'progress-current': index === currentIndex }"
          />
        </div>
        <div class="review-step-heading">
          <div>
            <h3 ref="stepHeading" tabindex="-1">
              {{ recordName(step) }}{{ step.recordLabel ? ' · ' + step.recordLabel : '' }}
            </h3>
            <p v-if="step.recordContext || multipleAttempts" class="secondary">
              {{
                [step.recordContext, multipleAttempts ? '第 ' + step.attemptNo + ' 次解析' : '']
                  .filter(Boolean)
                  .join(' · ')
              }}
            </p>
          </div>
          <ResumeContactVisibility
            v-if="review?.contactsMasked"
            label="复核中的联系方式"
            :revealed="Boolean(revealedReview)"
            :aria-disabled="revealing || stale ? 'true' : undefined"
            @toggle="toggleContacts"
          />
        </div>

        <div class="detail-table-wrap">
          <table class="detail-table review-values" aria-label="冲突字段对比">
            <thead>
              <tr>
                <th scope="col">字段</th>
                <th scope="col">档案当前值</th>
                <th scope="col">本次解析结果</th>
              </tr>
            </thead>
            <tbody>
              <tr v-for="field in fieldRows" :key="field.field">
                <th scope="row">{{ field.label }}</th>
                <td data-version="archive">
                  <template v-if="field.hasArchiveValue"
                    >{{ field.archive.prefix
                    }}<mark v-if="field.archive.change">{{ field.archive.change }}</mark
                    >{{ field.archive.suffix }}</template
                  >
                  <span v-else class="secondary">{{ field.archiveEmpty }}</span>
                </td>
                <td data-version="parsed">
                  <template v-if="field.hasParsedValue"
                    >{{ field.parsed.prefix }}<mark v-if="field.parsed.change">{{ field.parsed.change }}</mark
                    >{{ field.parsed.suffix }}</template
                  >
                  <span v-else class="secondary">{{ field.parsedEmpty }}</span>
                </td>
              </tr>
            </tbody>
          </table>
        </div>

        <section :key="step.id" class="review-source" aria-label="解析证据">
          <details v-if="step.evidence.some(item => item.quote)" open>
            <summary>原文证据</summary>
            <div v-for="(item, index) in step.evidence" :key="index" class="review-quote">
              <p v-if="item.location" class="secondary">{{ item.location }}</p>
              <p>{{ item.quote || '原引文无法唯一定位' }}</p>
            </div>
          </details>
          <p v-else class="secondary">暂无可定位的原文证据。</p>
          <details v-if="step.previousAttemptNo">
            <summary>
              查看上次解析结果 <span class="secondary">第 {{ step.previousAttemptNo }} 次</span>
            </summary>
            <dl class="review-previous">
              <div v-for="field in step.fields" :key="field.field">
                <dt>{{ fieldLabel(field.field) }}</dt>
                <dd>{{ printable(field.previous, '未提取', '无对应记录') }}</dd>
              </div>
            </dl>
          </details>
        </section>
        <p v-if="step.unavailableReason" class="review-adoption-note">{{ step.unavailableReason }}</p>
        <p v-else-if="step.adoptionNote" class="review-adoption-note">{{ step.adoptionNote }}</p>
      </template>

      <template v-else-if="summary">
        <div class="review-step-heading">
          <p ref="stepHeading" tabindex="-1" class="review-totals">
            <span>采用档案当前值 {{ answered.length - adopted }} 项</span>
            <span>采用本次解析结果 {{ adopted }} 项</span>
          </p>
          <ResumeContactVisibility
            v-if="review?.contactsMasked"
            label="复核中的联系方式"
            :revealed="Boolean(revealedReview)"
            :aria-disabled="revealing || stale ? 'true' : undefined"
            @toggle="toggleContacts"
          />
        </div>
        <div class="detail-table-wrap">
          <table class="detail-table review-summary" aria-label="复核结果汇总">
            <thead>
              <tr>
                <th scope="col">冲突项</th>
                <th scope="col">最终值</th>
                <th scope="col">采用结果</th>
                <th scope="col">操作</th>
              </tr>
            </thead>
            <tbody>
              <tr v-for="(item, index) in steps" :key="item.id">
                <th scope="row">
                  {{ recordName(item)
                  }}<template v-if="item.fields.length === 1">
                    · {{ fieldLabel(item.fields[0]!.field) }}</template
                  >
                  <small v-if="item.recordLabel && item.fields.length > 1" class="review-context">{{
                    item.recordLabel
                  }}</small>
                </th>
                <td>
                  <div v-for="field in item.fields" :key="field.field" class="review-final-value">
                    <span v-if="item.fields.length > 1" class="secondary">{{ fieldLabel(field.field) }}</span>
                    {{
                      choices[item.id] === 'parsed'
                        ? printable(field.parsed, '未提取', '未提取')
                        : printable(field.archive, '未填写', '无对应档案记录')
                    }}
                  </div>
                  <small v-if="choices[item.id] === 'parsed' && item.adoptionNote">{{
                    item.adoptionNote
                  }}</small>
                </td>
                <td>
                  <span
                    class="record-status"
                    :data-tone="choices[item.id] === 'parsed' ? 'positive' : undefined"
                    >{{ labels[choices[item.id]!] }}</span
                  >
                </td>
                <td>
                  <button
                    type="button"
                    class="text-button"
                    :aria-label="'修改第 ' + (index + 1) + ' 项选择'"
                    :disabled="saving || stale"
                    @click="move(index)"
                  >
                    修改
                  </button>
                </td>
              </tr>
            </tbody>
          </table>
        </div>
      </template>
    </div>

    <footer v-if="!loading && (step || summary)" class="drawer-footer dialog-footer review-footer">
      <template v-if="step">
        <button
          v-if="currentIndex > 0"
          type="button"
          class="register-button review-back"
          :disabled="stale"
          @click="move(currentIndex - 1)"
        >
          <ArrowLeft aria-hidden="true" />上一项
        </button>
        <div class="review-footer-actions">
          <span class="secondary">{{
            choices[step.id] ? '已选' + labels[choices[step.id]!] : '选择后进入下一项'
          }}</span>
          <div class="review-decisions">
            <button
              type="button"
              class="register-button review-choice"
              :aria-pressed="choices[step.id] === 'archive'"
              :disabled="stale"
              @click="choose('archive')"
            >
              采用档案当前值
            </button>
            <button
              type="button"
              class="register-button review-choice"
              :aria-pressed="choices[step.id] === 'parsed'"
              :disabled="stale || Boolean(step.unavailableReason)"
              @click="choose('parsed')"
            >
              采用本次解析结果
            </button>
          </div>
        </div>
      </template>
      <template v-else>
        <button
          type="button"
          class="register-button review-back"
          :disabled="saving || stale"
          @click="move(steps.length - 1)"
        >
          返回复核
        </button>
        <div class="review-footer-actions">
          <span class="secondary">提交后更新档案并记录处理日志</span>
          <button
            type="button"
            class="register-button primary"
            :disabled="saving || stale || revealing"
            @click="save"
          >
            {{ saving ? '正在入库…' : '确认入库' }}
          </button>
        </div>
      </template>
    </footer>
  </dialog>
</template>

<style scoped>
.reparse-review {
  --dialog-width: 60rem;
  --dialog-gutter: clamp(14px, 3vw, 28px);
}
.reparse-review .dialog-header {
  border-block-end: 1px solid var(--rule);
}
.review-header-actions,
.review-step-heading,
.review-footer-actions {
  display: flex;
  align-items: center;
  gap: 8px 12px;
}
.review-header-actions {
  justify-content: flex-end;
  flex: none;
}
.review-header-actions .record-status {
  font-size: var(--font-size-meta);
}
.review-body {
  display: grid;
  gap: 12px;
  padding-block: 16px 20px;
}
.review-progress {
  display: flex;
  gap: 4px;
}
.review-progress span {
  flex: 1;
  min-inline-size: 0;
  block-size: 5px;
  border-radius: 8px;
  background: var(--table-head);
}
.review-progress .progress-complete {
  background: var(--accent);
}
.review-progress .progress-current {
  background: var(--candidate-orange);
}
.review-step-heading {
  justify-content: space-between;
}
.review-step-heading h3 {
  margin: 0;
  overflow-wrap: anywhere;
}
.review-step-heading p {
  margin: 2px 0 0;
  overflow-wrap: anywhere;
}

.review-values,
.review-summary {
  table-layout: fixed;
}
.review-values thead th:first-child {
  inline-size: 18%;
}
.review-summary thead th:nth-child(1) {
  inline-size: 27%;
}
.review-summary thead th:nth-child(3) {
  inline-size: 18%;
}
.review-summary thead th:nth-child(4) {
  inline-size: 7%;
}
.review-values th,
.review-values td,
.review-summary th,
.review-summary td {
  padding: 8px 10px;
  min-inline-size: 0;
  overflow-wrap: anywhere;
}
.review-values td,
.review-final-value {
  white-space: pre-wrap;
}
.review-values th:last-child {
  color: var(--accent);
}
.review-values mark {
  border-radius: 2px;
  color: var(--accent);
  background: var(--accent-soft);
  font-weight: var(--font-weight-semibold);
}
.review-values [data-version='archive'] mark {
  color: var(--candidate-orange);
  background: #fff1d8;
}
.review-source {
  padding: 8px 10px;
  border-radius: 8px;
  background: var(--overlay-muted);
}
.review-source details + details {
  margin-block-start: 6px;
}
.review-source summary {
  color: var(--accent);
  font-weight: var(--font-weight-semibold);
  cursor: pointer;
}
.review-source summary .secondary {
  margin-inline-start: 4px;
  font-weight: var(--font-weight-regular);
}
.review-source p,
.review-adoption-note,
.review-error p {
  margin: 0;
}
.review-quote,
.review-previous {
  margin: 5px 0 0;
  white-space: pre-wrap;
  overflow-wrap: anywhere;
}
.review-previous > div,
.review-final-value {
  display: flex;
  align-items: baseline;
  flex-wrap: wrap;
  gap: 2px 6px;
}
.review-previous dt {
  color: var(--quiet);
}
.review-previous dd {
  margin: 0;
}
.review-totals {
  display: flex;
  flex-wrap: wrap;
  gap: 4px 14px;
}
.review-totals span:last-child {
  color: var(--accent);
}
.review-context {
  display: block;
}
.review-error {
  padding: 8px 10px;
  background: #fbe6e8;
  color: var(--candidate-red);
  border-radius: 7px;
}
.review-adoption-note {
  color: var(--candidate-orange);
}

.reparse-review .review-footer {
  border-block-start: 1px solid var(--rule);
  justify-content: space-between;
  gap: 6px 10px;
}
.review-footer-actions {
  margin-inline-start: auto;
  flex-wrap: wrap;
  justify-content: flex-end;
}
.review-decisions {
  display: grid;
  grid-template-columns: repeat(2, minmax(0, 1fr));
  gap: 6px;
}
.reparse-review .review-footer .review-back {
  border-color: var(--control-border);
}
.reparse-review .review-footer .review-choice {
  border-color: #74a79b;
  background: #f5faf7;
  color: var(--accent);
  font-weight: var(--font-weight-semibold);
}
.reparse-review .review-footer .review-choice[aria-pressed='true'] {
  background: var(--accent-soft);
  border-color: var(--accent);
}
.reparse-review .review-footer .review-choice:not(:disabled):hover {
  background: var(--accent-soft);
  color: var(--accent);
  border-color: var(--accent);
}
.reparse-review .review-footer .review-choice:disabled {
  opacity: 0.55;
}
@media (max-width: 600px) {
  .reparse-review {
    --dialog-margin: 8px;
  }
  .reparse-review .dialog-header,
  .reparse-review .review-footer {
    padding-block: 10px;
  }
  .review-header-actions {
    gap: 5px;
  }
  .review-values,
  .review-summary {
    min-inline-size: 0;
    min-width: 0;
  }
  .review-values th,
  .review-values td,
  .review-summary th,
  .review-summary td {
    padding: 5px 6px;
    white-space: normal;
  }
  .review-values td,
  .review-final-value {
    white-space: pre-wrap;
  }
  .review-values thead th:first-child {
    inline-size: 20%;
  }
  .review-summary thead th:nth-child(1) {
    inline-size: 30%;
  }
  .review-summary thead th:nth-child(3) {
    inline-size: 24%;
  }
  .review-summary thead th:nth-child(4) {
    inline-size: 12%;
  }
  .review-summary .record-status {
    white-space: normal;
  }
  .review-footer-actions {
    row-gap: 4px;
  }
}
</style>
