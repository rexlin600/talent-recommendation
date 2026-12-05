<script setup lang="ts">
import { Close, Document, UploadFilled } from '@element-plus/icons-vue'
import { computed, nextTick, ref, watch } from 'vue'
import { resumeApi, resumeChannels, resumeErrorMessage, type BatchDetail, type IntakeReceipt, type ResumeChannel } from '../../api/resumes'
import RecordDrawer from '../../components/management/RecordDrawer.vue'

const emit = defineEmits<{ close: []; imported: [receipt: BatchDetail]; pasted: [receipt: IntakeReceipt] }>()

const maxFiles = 100
const maxBytes = 50 * 1024 * 1024
const maxTextLength = 120_000

const channel = ref<ResumeChannel>(100)
const sourceLabel = ref('')
const identityMatchAllowed = ref(true)
const inputMode = ref<'file' | 'paste'>('file')
const pastedText = ref('')
const textField = ref<HTMLTextAreaElement>()
const textInvalid = ref(false)
const files = ref<{ id: number; file: File; issue: string }[]>([])
const fileInput = ref<HTMLInputElement>()
const filePicker = ref<HTMLButtonElement>()
const dragging = ref(false)
const busy = ref(false)
const error = ref('')
const limitNotice = ref('')
const partial = ref<BatchDetail>()
const invalidCount = computed(() => files.value.filter(item => item.issue).length)
const results = computed(() => new Map(partial.value?.items.map(item => [item.ordinal, item])))
let nextId = 0
let batchKey = ''
let pasteKey = ''

watch([channel, sourceLabel, identityMatchAllowed], () => {
  clearSubmission()
}, { flush: 'sync' })
watch(inputMode, () => { error.value = ''; textInvalid.value = false })
watch(pastedText, () => { pasteKey = ''; error.value = ''; textInvalid.value = false }, { flush: 'sync' })

function clearSubmission() {
  batchKey = ''
  error.value = ''
  partial.value = undefined
}

function fileIssue(file: File) {
  if (file.size === 0) return '文件为空，请移除后重新选择'
  if (file.size > maxBytes) return '超过 50 MiB，请移除或压缩后重新选择'
  return ''
}

function fileSize(bytes: number) {
  if (bytes < 1024) return bytes + ' B'
  const unit = bytes < 1024 * 1024 ? 1024 : 1024 * 1024
  return new Intl.NumberFormat('zh-CN', { maximumFractionDigits: 1 }).format(bytes / unit)
    + (unit === 1024 ? ' KiB' : ' MiB')
}

function add(list: FileList | null | undefined) {
  if (busy.value || !list?.length) return
  const available = maxFiles - files.value.length
  const added = Array.from(list).slice(0, available)
  const over = list.length - added.length
  files.value.push(...added.map(file => ({ id: ++nextId, file, issue: fileIssue(file) })))
  if (fileInput.value) fileInput.value.value = ''
  if (added.length) clearSubmission()
  limitNotice.value = over ? `单批最多接入 100 份，另有 ${over} 份未添加。` : ''
}

function remove(id: number) {
  const index = files.value.findIndex(item => item.id === id)
  files.value = files.value.filter(item => item.id !== id)
  clearSubmission()
  limitNotice.value = ''
  const next = files.value[Math.min(index, files.value.length - 1)]
  void nextTick(() => {
    if (next) document.getElementById('resume-intake-remove-' + next.id)?.focus()
    else filePicker.value?.focus()
  })
}

function leave(event: DragEvent) {
  if (event.currentTarget instanceof Element && event.relatedTarget instanceof Node
    && event.currentTarget.contains(event.relatedTarget)) return
  dragging.value = false
}

function drop(event: DragEvent) {
  dragging.value = false
  add(event.dataTransfer?.files)
}

function newBatchKey() {
  if (typeof crypto.randomUUID === 'function') return crypto.randomUUID()
  const bytes = crypto.getRandomValues(new Uint8Array(16))
  bytes[6] = (bytes[6]! & 15) | 64
  bytes[8] = (bytes[8]! & 63) | 128
  const hex = Array.from(bytes, value => value.toString(16).padStart(2, '0')).join('')
  return `${hex.slice(0, 8)}-${hex.slice(8, 12)}-${hex.slice(12, 16)}-${hex.slice(16, 20)}-${hex.slice(20)}`
}

async function submit() {
  if (busy.value) return
  if (inputMode.value === 'paste') return submitText()
  if (!files.value.length || invalidCount.value) {
    error.value = invalidCount.value ? '请处理有问题的文件后再接入。' : '请添加至少一份简历。'
    filePicker.value?.focus()
    return
  }
  error.value = ''
  limitNotice.value = ''
  busy.value = true
  try {
    batchKey ||= newBatchKey()
    const receipt = await resumeApi.uploadBatch({
      batchKey,
      channelCode: channel.value,
      ingestMethod: 1,
      sourceLabel: sourceLabel.value.trim() || null,
      identityMatchAllowed: identityMatchAllowed.value,
    }, files.value.map(item => item.file))
    if (receipt.items.some(item => item.errorCode === 'STORAGE_UNAVAILABLE' || item.errorCode === 'UPLOAD_INTERRUPTED')) {
      partial.value = receipt
      return
    }
    emit('imported', receipt)
  } catch (cause) {
    error.value = resumeErrorMessage(cause, '接入未完成，请重试本次提交。')
  } finally {
    busy.value = false
  }
}

async function submitText() {
  const hasText = Boolean(pastedText.value.trim())
  textInvalid.value = !hasText || Array.from(pastedText.value).length > maxTextLength
  if (textInvalid.value) {
    error.value = hasText ? '简历原文最多 120,000 个字符。' : '请粘贴简历原文。'
    textField.value?.focus()
    return
  }
  busy.value = true
  error.value = ''
  try {
    pasteKey ||= newBatchKey()
    emit('pasted', await resumeApi.paste({ text: pastedText.value, requestKey: pasteKey }))
  } catch (cause) {
    error.value = resumeErrorMessage(cause, '文字接入未完成，请重试本次提交。')
  } finally {
    busy.value = false
  }
}

function requestClose() {
  if (!busy.value) emit('close')
}
</script>

<template>
  <RecordDrawer open title="接入简历" @close="requestClose">
    <template #tabs>
      <button type="button" :aria-pressed="inputMode === 'file'" :disabled="busy" @click="inputMode = 'file'">上传文件</button>
      <button type="button" :aria-pressed="inputMode === 'paste'" :disabled="busy" @click="inputMode = 'paste'">粘贴文字</button>
    </template>
    <form id="resume-intake" class="drawer-stack" novalidate :aria-busy="busy" @submit.prevent="submit">
      <fieldset v-if="inputMode === 'file'" :disabled="busy" class="form-fieldset">
        <section class="detail-section">
          <div class="detail-section-heading">
            <h3>上传文件</h3>
            <span v-if="files.length" class="intake-count" role="status">{{ files.length }} / {{ maxFiles }} 份</span>
          </div>
          <input ref="fileInput" type="file" multiple class="sr-only" tabindex="-1" aria-label="简历文件"
            @change="add(($event.target as HTMLInputElement).files)">
          <button ref="filePicker" class="dropzone" :class="{ dragging }" type="button" aria-describedby="resume-file-limits"
            @click="fileInput?.click()" @dragover.prevent="dragging = true" @dragleave="leave" @drop.prevent="drop">
            <UploadFilled aria-hidden="true" />
            <strong>点击选择或拖放简历</strong>
            <span id="resume-file-limits">每批最多 100 份，每份不超过 50 MiB</span>
          </button>
          <p v-if="limitNotice" class="inline-error" role="status">{{ limitNotice }}</p>
          <ul v-if="files.length" class="upload-files" aria-label="待接入文件">
            <li v-for="(item, index) in files" :key="item.id">
              <Document aria-hidden="true" />
              <span>
                {{ item.file.name }}
                <small>{{ fileSize(item.file.size) }}</small>
                <small v-if="item.issue" class="file-issue">{{ item.issue }}</small>
                <small v-else-if="results.get(index + 1)?.errorMessage" class="file-issue">{{ results.get(index + 1)?.errorMessage }}</small>
                <small v-else-if="results.get(index + 1)?.resumeId">已受理</small>
              </span>
              <button :id="'resume-intake-remove-' + item.id" type="button" class="register-button icon-button" :aria-label="'移除 ' + item.file.name"
                @click="remove(item.id)"><Close aria-hidden="true" /></button>
            </li>
          </ul>
        </section>
        <section class="detail-section">
          <h3>接入信息</h3>
          <div class="form-grid">
            <label class="form-field">
              <span>来源渠道 *</span>
              <select v-model="channel">
                <option v-for="option in resumeChannels" :key="option.value" :value="option.value">{{ option.label }}</option>
              </select>
            </label>
            <label class="form-field">
              <span>来源备注</span>
              <input v-model="sourceLabel" type="text" maxlength="192">
            </label>
          </div>
          <div class="identity-authorization">
            <label>
              <input v-model="identityMatchAllowed" type="checkbox" aria-describedby="resume-identity-authorization-note">
              <span>本批简历已获准用于人才身份比对</span>
            </label>
            <p id="resume-identity-authorization-note" class="secondary">身份比对用于判断不同简历是否属于同一人。未勾选也可接入，解析后由人工确认归属。</p>
          </div>
        </section>
      </fieldset>
      <fieldset v-else :disabled="busy" class="form-fieldset">
        <section class="detail-section">
          <label class="form-field">
            <span>简历原文</span>
            <textarea ref="textField" v-model="pastedText" rows="12" required
              :aria-describedby="textInvalid ? 'resume-paste-limit resume-intake-error' : 'resume-paste-limit'"
              :aria-invalid="textInvalid || undefined" />
          </label>
          <p id="resume-paste-limit" class="secondary">每次粘贴一份简历，最多 120,000 个字符。</p>
        </section>
      </fieldset>
      <p v-if="inputMode === 'file' && partial" class="drawer-note" role="status">
        已受理 {{ partial.acceptedCount }} 份，未受理 {{ partial.rejectedCount }} 份。可重试本批或查看完整结果。
      </p>
      <p v-if="error" id="resume-intake-error" class="register-warning" role="alert">{{ error }}</p>
      <p v-if="busy" class="drawer-note" role="status">{{ inputMode === 'file' ? '正在上传文件并登记解析任务。' : '正在保存原文并登记解析任务。' }}</p>
    </form>
    <template #footer>
      <button class="register-button" type="button" :disabled="busy" @click="requestClose">取消</button>
      <button v-if="inputMode === 'file' && partial" class="register-button" type="button" :disabled="busy"
        @click="emit('imported', partial)">查看批次结果</button>
      <button class="register-button primary" type="submit" form="resume-intake" :disabled="busy">
        {{ busy ? '正在接入…' : inputMode === 'paste' ? '接入文字' : partial ? '重试本批' : files.length ? '接入 ' + files.length + ' 份简历' : '接入简历' }}
      </button>
    </template>
  </RecordDrawer>
</template>

<style scoped>
.intake-count { color: var(--quiet); font-size: var(--font-size-caption); }
.upload-files small.file-issue { color: #863b32; }
.upload-files li > .icon-button { flex: none; }
.identity-authorization { border-block-start: 1px solid var(--soft-rule); margin-block-start: 14px; padding-block-start: 12px; }
.identity-authorization label { display: flex; align-items: flex-start; gap: 8px; width: fit-content; font-weight: var(--font-weight-semibold); cursor: pointer; }
.identity-authorization input { accent-color: var(--accent); margin: 2px 0 0; }
.identity-authorization p { margin: 6px 0 0 22px; }
</style>
