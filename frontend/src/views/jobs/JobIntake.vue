<script setup lang="ts">
import { parsingApi } from '../../api/parsing'
import { Close, Document, UploadFilled } from '@element-plus/icons-vue'
import { computed, ref, watch } from 'vue'
import {
  jobApi,
  jobError,
  jobParseStatuses,
  jobQualityStatuses,
  newJobIntakeKey,
  type JobBatch,
  type JobPasteReceipt,
} from '../../api/jobs'
import RecordDrawer from '../../components/management/RecordDrawer.vue'
import RecordStatus from '../../components/management/RecordStatus.vue'
import RecordTime from '../../components/management/RecordTime.vue'

const props = defineProps<{ initialMode: 'upload' | 'history' }>()
const emit = defineEmits<{
  close: []
  openJob: [id: string]
  changed: []
  pasted: [receipt: JobPasteReceipt]
}>()
const mode = ref<'upload' | 'history' | 'batch'>(props.initialMode)
const inputMode = ref<'file' | 'paste'>('file')
const pastedText = ref('')
const textField = ref<HTMLTextAreaElement>()
const textInvalid = ref(false)
const fileInput = ref<HTMLInputElement>()
const picker = ref<HTMLButtonElement>()
const staged = ref<{ id: number; file: File }[]>([])
const dragging = ref(false)
const busy = ref(false)
const error = ref('')
const page = ref(1)
const history = ref<Omit<JobBatch, 'items'>[]>([])
const historySize = 10
const historyTotal = ref(0)
const batchId = ref('')
const batch = ref<JobBatch>()
const loading = ref(false)
const reload = ref(0)
let nextId = 0
let batchKey = ''
let pasteKey = ''
const maxBytes = 16 * 1024 * 1024
const maxTotalBytes = 64 * 1024 * 1024
const maxFiles = 10
const maxTextLength = 120_000
const overBatchLimit = computed(
  () => staged.value.reduce((sum, item) => sum + item.file.size, 0) > maxTotalBytes,
)
const limitNotice = ref('')
const allowed =
  '.pdf,.doc,.docx,.ppt,.pptx,.txt,.md,.markdown,.html,.htm,.xml,.eml,.mht,.mhtml,.csv,.xlsx,.jpg,.jpeg,.png,.bmp,.gif'
const issues = computed(() => new Map(staged.value.map(({ id, file }) => [id, fileIssue(file)])))
const hasIssues = computed(() => Array.from(issues.value.values()).some(Boolean))
const countLabels = [
  ['pending', jobParseStatuses[1]],
  ['running', jobParseStatuses[2]],
  ['succeeded', jobParseStatuses[3]],
  ['failed', jobParseStatuses[4]],
  ['cancelled', jobParseStatuses[5]],
] as const

function fileIssue(file: File) {
  const extension = file.name.match(/\.[^.]+$/u)?.[0]?.toLowerCase()
  if (!extension || !allowed.split(',').includes(extension)) return '文件格式暂不支持。'
  if (Array.from(file.name).length > 256) return '文件名超过 256 个字符。'
  if (!file.size) return '文件为空。'
  if (file.size > maxBytes) return '文件超过 16 MiB。'
  return ''
}

function add(files: FileList | null | undefined) {
  if (!files?.length || busy.value) return
  const accepted = Array.from(files).slice(0, maxFiles - staged.value.length)
  staged.value.push(...accepted.map(file => ({ id: ++nextId, file })))
  limitNotice.value =
    accepted.length < files.length
      ? `单批最多 ${maxFiles} 份文件，另有 ${files.length - accepted.length} 份未添加。`
      : ''
  if (fileInput.value) fileInput.value.value = ''
}

watch(
  staged,
  () => {
    batchKey = ''
    error.value = ''
  },
  { deep: true, flush: 'sync' },
)
watch(inputMode, () => {
  error.value = ''
  textInvalid.value = false
})
watch(
  pastedText,
  () => {
    pasteKey = ''
    error.value = ''
    textInvalid.value = false
  },
  { flush: 'sync' },
)
watch(
  [mode, batchId, page, reload],
  ([active, id, number], _, onCleanup) => {
    if (active === 'upload') return
    const controller = new AbortController()
    let timer: ReturnType<typeof setTimeout> | undefined
    onCleanup(() => {
      controller.abort()
      clearTimeout(timer)
    })
    loading.value = true
    error.value = ''
    async function load(polling = false) {
      try {
        if (active === 'history') {
          const result = await parsingApi.batches('job', number, historySize, controller.signal)
          if (controller.signal.aborted) return
          history.value = result.list
          historyTotal.value = result.total
        } else {
          const result = await parsingApi.batch('job', id, controller.signal)
          if (controller.signal.aborted) return
          const previous = batch.value
          batch.value = result
          if (
            previous &&
            (previous.counts.succeeded !== result.counts.succeeded ||
              previous.counts.failed !== result.counts.failed)
          )
            emit('changed')
          if (result.counts.pending || result.counts.running) timer = setTimeout(() => void load(true), 2500)
        }
        error.value = ''
      } catch (cause) {
        if (!controller.signal.aborted) {
          error.value = jobError(cause, '无法读取导入记录。')
          if (polling) timer = setTimeout(() => void load(true), 5000)
        }
      } finally {
        if (!controller.signal.aborted) loading.value = false
      }
    }
    void load()
  },
  { immediate: true },
)

function openBatch(id: string, receipt?: JobBatch) {
  batch.value = receipt
  batchId.value = id
  mode.value = 'batch'
}

async function submit() {
  if (busy.value) return
  if (inputMode.value === 'paste') return submitText()
  if (!staged.value.length || hasIssues.value || overBatchLimit.value) {
    error.value = overBatchLimit.value
      ? '单批文件合计不得超过 64 MiB。'
      : hasIssues.value
        ? '请处理有问题的文件后重试。'
        : '请先添加岗位文件。'
    picker.value?.focus()
    return
  }
  busy.value = true
  error.value = ''
  try {
    batchKey ||= newJobIntakeKey()
    const receipt = await jobApi.upload(
      staged.value.map(item => item.file),
      batchKey,
    )
    openBatch(receipt.id, receipt)
    emit('changed')
  } catch (cause) {
    error.value = jobError(cause, '导入未完成，请重试本批。')
  } finally {
    busy.value = false
  }
}

async function submitText() {
  const hasText = Boolean(pastedText.value.trim())
  textInvalid.value = !hasText || Array.from(pastedText.value).length > maxTextLength
  if (textInvalid.value) {
    error.value = hasText ? '岗位原文最多 120,000 个字符。' : '请粘贴岗位原文。'
    textField.value?.focus()
    return
  }
  busy.value = true
  error.value = ''
  try {
    pasteKey ||= newJobIntakeKey()
    emit('pasted', await jobApi.paste({ text: pastedText.value, requestKey: pasteKey }))
  } catch (cause) {
    error.value = jobError(cause, '文字导入未完成，请重试本次提交。')
  } finally {
    busy.value = false
  }
}

async function retry(jobId?: string | null, sourceId?: string | null) {
  if (busy.value || !jobId || !sourceId) return
  busy.value = true
  error.value = ''
  try {
    await parsingApi.retry<'job'>(jobId, { purpose: 'job', sourceId })
    reload.value++
    emit('changed')
  } catch (cause) {
    error.value = jobError(cause, '重新解析未提交，请重试。')
  } finally {
    busy.value = false
  }
}

function sizeLabel(file: File) {
  return file.size >= 1024 * 1024
    ? `${(file.size / (1024 * 1024)).toFixed(1)} MiB`
    : `${Math.ceil(file.size / 1024)} KiB`
}

function viewJob(id: string, event: MouseEvent) {
  if (event.currentTarget instanceof HTMLElement) event.currentTarget.focus({ preventScroll: true })
  emit('openJob', id)
}

function onFileDrop(event: DragEvent) {
  dragging.value = false
  add(event.dataTransfer?.files)
}
</script>

<template>
  <RecordDrawer
    open
    expandable
    :title="mode === 'upload' ? '接入岗位' : mode === 'history' ? '岗位导入批次' : '岗位导入进度'"
    :subtitle="mode === 'batch' ? `批次 #${batchId}` : undefined"
    @close="!busy && emit('close')"
  >
    <template v-if="mode === 'upload'" #tabs>
      <button type="button" :aria-pressed="inputMode === 'file'" :disabled="busy" @click="inputMode = 'file'">
        上传文件
      </button>
      <button
        type="button"
        :aria-pressed="inputMode === 'paste'"
        :disabled="busy"
        @click="inputMode = 'paste'"
      >
        粘贴文字
      </button>
    </template>
    <form
      v-if="mode === 'upload'"
      id="job-upload"
      class="drawer-stack"
      novalidate
      :aria-busy="busy"
      @submit.prevent="submit"
    >
      <fieldset v-if="inputMode === 'file'" class="form-fieldset" :disabled="busy">
        <section class="detail-section">
          <div class="detail-section-heading">
            <h3>上传岗位文件</h3>
            <span v-if="staged.length" class="secondary">{{ staged.length }} 份</span>
          </div>
          <input
            ref="fileInput"
            type="file"
            multiple
            :accept="allowed"
            class="sr-only"
            tabindex="-1"
            aria-label="岗位文件"
            @change="add(($event.target as HTMLInputElement).files)"
          />
          <button
            ref="picker"
            type="button"
            class="dropzone"
            :class="{ dragging }"
            aria-labelledby="job-file-picker-label"
            aria-describedby="job-file-guidance job-file-limits"
            @click="fileInput?.click()"
            @dragover.prevent="dragging = true"
            @dragleave="dragging = false"
            @drop.prevent="onFileDrop"
          >
            <UploadFilled aria-hidden="true" /><strong id="job-file-picker-label">选择或拖放文件</strong>
            <span id="job-file-guidance">一份文件对应一份岗位！</span>
            <span id="job-file-limits"
              >PDF、Word、PPT、TXT、Markdown、HTML、XML、邮件、CSV、XLSX 和图片 · 每批最多 10 份，单份不超过
              16 MiB，总量不超过 64 MiB</span
            >
          </button>
          <p v-if="limitNotice" class="drawer-note" role="status">{{ limitNotice }}</p>
          <p v-if="overBatchLimit" class="inline-error" role="alert">
            请移除部分文件，单批总量不得超过 64 MiB。
          </p>
          <ul v-if="staged.length" class="upload-files" aria-label="待导入文件">
            <li v-for="item in staged" :key="item.id">
              <Document aria-hidden="true" />
              <span
                >{{ item.file.name }}<small>{{ sizeLabel(item.file) }}</small
                ><small v-if="issues.get(item.id)" class="inline-error">{{
                  issues.get(item.id)
                }}</small></span
              >
              <button
                class="register-button icon-button"
                type="button"
                :aria-label="`移除 ${item.file.name}`"
                @click="staged = staged.filter(row => row.id !== item.id)"
              >
                <Close aria-hidden="true" />
              </button>
            </li>
          </ul>
        </section>
      </fieldset>
      <fieldset v-else class="form-fieldset" :disabled="busy">
        <section class="detail-section">
          <label class="form-field">
            <span>岗位原文</span>
            <textarea
              ref="textField"
              v-model="pastedText"
              rows="12"
              required
              :aria-describedby="textInvalid ? 'job-paste-limit job-intake-error' : 'job-paste-limit'"
              :aria-invalid="textInvalid || undefined"
            />
          </label>
          <p id="job-paste-limit" class="secondary">每次粘贴一份岗位描述，最多 120,000 个字符。</p>
        </section>
      </fieldset>
      <p v-if="busy" class="drawer-note" role="status">
        {{ inputMode === 'file' ? '正在上传文件并登记解析任务。' : '正在保存原文并登记解析任务。' }}
      </p>
    </form>
    <section v-else-if="mode === 'history'" class="detail-section">
      <p v-if="loading" class="secondary" role="status">正在读取批次…</p>
      <p v-else-if="!history.length" class="secondary">暂无导入批次。</p>
      <ul v-else class="drawer-list">
        <li v-for="item in history" :key="item.id">
          <div>
            <strong>{{ item.label || `批次 #${item.id}` }}</strong>
            <small
              >已完成 {{ item.counts.succeeded }} · 失败 {{ item.counts.failed }} · 处理中
              {{ item.counts.pending + item.counts.running }}</small
            >
          </div>
          <RecordTime :value="item.createdAt || ''" />
          <button type="button" class="text-button" @click="openBatch(item.id)">查看进度</button>
        </li>
      </ul>
      <div v-if="historyTotal > historySize" class="detail-section-heading batch-pagination">
        <button type="button" class="register-button" :disabled="page <= 1 || loading" @click="page--">
          上一页
        </button>
        <span>第 {{ page }} 页</span>
        <button
          type="button"
          class="register-button"
          :disabled="page * historySize >= historyTotal || loading"
          @click="page++"
        >
          下一页
        </button>
      </div>
    </section>
    <div v-else class="drawer-stack">
      <p v-if="loading && !batch" class="secondary" role="status">正在读取导入进度…</p>
      <template v-if="batch">
        <section class="detail-section">
          <h3>{{ batch.label || '解析进度' }}</h3>
          <dl class="batch-counts" aria-live="polite">
            <div v-for="[key, title] in countLabels" :key="key">
              <dt>{{ title }}</dt>
              <dd>{{ batch.counts[key] }}</dd>
            </div>
          </dl>
        </section>
        <section class="detail-section">
          <h3>文件与岗位</h3>
          <p v-if="!batch.items.length" class="secondary">本批次暂无解析记录。</p>
          <ul v-else class="drawer-list">
            <li v-for="item in batch.items" :key="item.id">
              <div>
                <strong>{{ item.fileName || (item.jobId ? `岗位 #${item.jobId}` : '导入文件') }}</strong>
                <small v-if="item.jobId">岗位 #{{ item.jobId }} · 第 {{ item.attemptNo }} 次解析</small>
                <small v-if="item.qualityStatus">质量 · {{ jobQualityStatuses[item.qualityStatus] }}</small>
                <small v-if="item.failureReason" class="inline-error">{{ item.failureReason }}</small>
              </div>
              <RecordStatus v-if="item.status" :status="jobParseStatuses[item.status]" />
              <button
                v-if="item.jobId"
                type="button"
                class="text-button"
                @click="viewJob(item.jobId, $event)"
              >
                查看岗位
              </button>
              <button
                v-if="item.status === 4 || item.status === 5 || item.qualityStatus === 3"
                type="button"
                class="text-button"
                :disabled="busy"
                @click="retry(item.jobId, item.sourceId)"
              >
                重试
              </button>
            </li>
          </ul>
        </section>
      </template>
    </div>
    <p v-if="error" id="job-intake-error" class="register-warning" role="alert">{{ error }}</p>
    <template #footer>
      <button type="button" class="register-button" :disabled="busy" @click="emit('close')">关闭</button>
      <button
        v-if="mode === 'batch'"
        type="button"
        class="register-button"
        :disabled="busy"
        @click="mode = 'history'"
      >
        导入批次
      </button>
      <button
        v-if="mode !== 'upload'"
        type="button"
        class="register-button"
        :disabled="loading || busy"
        @click="reload++"
      >
        刷新
      </button>
      <button
        v-if="mode === 'upload'"
        type="submit"
        form="job-upload"
        class="register-button primary"
        :disabled="busy"
      >
        {{
          busy
            ? '正在导入…'
            : inputMode === 'paste'
              ? '导入文字'
              : staged.length
                ? `导入 ${staged.length} 份文件`
                : '导入文件'
        }}
      </button>
    </template>
  </RecordDrawer>
</template>

<style scoped>
.batch-counts {
  display: flex;
  flex-wrap: wrap;
  gap: 10px 24px;
  margin: 0;
}
.batch-counts dt {
  color: var(--detail-title-color, var(--ink));
  font-size: var(--font-size-caption);
}
.batch-counts dd {
  margin: 4px 0 0;
  font-weight: var(--font-weight-semibold);
}
.batch-pagination {
  margin-top: 12px;
  justify-content: flex-end;
}
.drawer-list .inline-error,
.upload-files .inline-error {
  color: var(--candidate-red);
}
</style>
