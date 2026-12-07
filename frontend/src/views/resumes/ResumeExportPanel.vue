<script setup lang="ts">
import { computed, nextTick, onMounted, onUnmounted, ref, watch } from 'vue'
import { resumeApi, resumeErrorMessage, type ExportReceipt } from '../../api/resumes'
import RecordDrawer from '../../components/management/RecordDrawer.vue'
import RecordStatus from '../../components/management/RecordStatus.vue'
import { dateLabel } from '../../domain/recruitment'

const props = defineProps<{ resumeIds: string[] }>()
const emit = defineEmits<{ close: []; exported: [] }>()

const maximum = 200
const pageSize = 10
const pollMs = 2500
const labels: Record<ExportReceipt['status'], string> = {
  pending: '待执行', running: '执行中', ready: '已生成', failed: '失败',
}
const formats = [
  { kind: 'xlsx', title: '档案 Excel（XLSX）', description: '导出已确认档案的结构化资料。' },
  { kind: 'zip', title: '原件压缩包（ZIP）', description: '导出已确认档案对应的可用原件。' },
] as const

const showRecords = ref(props.resumeIds.length === 0)
const kind = ref<ExportReceipt['kind']>('xlsx')
const records = ref<ExportReceipt[]>([])
const page = ref(1)
const total = ref(0)
const loading = ref(false)
const submitting = ref(false)
const retrying = ref('')
const downloading = ref('')
const error = ref('')
const readError = ref('')
const message = ref('')
const recordsHeading = ref<HTMLElement>()
const chooserHeading = ref<HTMLElement>()
let request: AbortController | undefined
let timer: ReturnType<typeof setTimeout> | undefined

const pageCount = computed(() => Math.max(1, Math.ceil(total.value / pageSize)))
const count = computed(() => new Set(props.resumeIds).size)
const active = computed(() => records.value.some(record => record.status === 'pending' || record.status === 'running'))
const busy = computed(() => submitting.value || Boolean(retrying.value || downloading.value))

function stopPolling() {
  clearTimeout(timer)
  timer = undefined
}

function schedulePoll() {
  stopPolling()
  if (showRecords.value && active.value && !readError.value && document.visibilityState === 'visible') {
    timer = setTimeout(() => void load(true), pollMs)
  }
}

async function load(background = false) {
  if (!showRecords.value || background && document.visibilityState !== 'visible') return
  stopPolling()
  request?.abort()
  const controller = new AbortController()
  request = controller
  if (!background) loading.value = true
  readError.value = ''
  try {
    const result = await resumeApi.exports(page.value, pageSize, controller.signal)
    if (request === controller) {
      records.value = result.list
      total.value = result.total
    }
  } catch (cause) {
    if (request === controller && !controller.signal.aborted) {
      readError.value = resumeErrorMessage(cause, '无法读取导出记录。')
    }
  } finally {
    if (request === controller && !controller.signal.aborted) {
      loading.value = false
      schedulePoll()
    }
  }
}

function visibilityChanged() {
  if (document.visibilityState === 'hidden') stopPolling()
  else if (showRecords.value && active.value && !loading.value) void load(true)
}

function openRecords() {
  error.value = ''
  showRecords.value = true
  void nextTick(() => recordsHeading.value?.focus())
}

function returnToChooser() {
  error.value = ''
  showRecords.value = false
  void nextTick(() => chooserHeading.value?.focus())
}

function remember(receipt: ExportReceipt) {
  if (page.value === 1 && !records.value.some(record => record.id === receipt.id)) {
    records.value = [receipt, ...records.value].slice(0, pageSize)
    total.value++
  }
}

async function submit() {
  if (busy.value || count.value < 1 || count.value > maximum) return
  submitting.value = true
  error.value = ''
  message.value = ''
  try {
    const receipt = await resumeApi.createExport({ kind: kind.value, resumeIds: [...new Set(props.resumeIds)] })
    page.value = 1
    remember(receipt)
    message.value = `已提交导出 #${receipt.id}，生成完成后可在此下载。`
    openRecords()
    emit('exported')
  } catch (cause) {
    error.value = resumeErrorMessage(cause, '未能提交导出，请重试。')
  } finally {
    submitting.value = false
  }
}

async function retry(id: string) {
  if (busy.value) return
  retrying.value = id
  error.value = ''
  message.value = ''
  try {
    const receipt = await resumeApi.retryExport(id)
    const oldPage = page.value
    page.value = 1
    remember(receipt)
    message.value = `已按原清单提交导出 #${receipt.id}。`
    if (oldPage === 1) void load(true)
  } catch (cause) {
    error.value = resumeErrorMessage(cause, '未能重试导出，请稍后再试。')
  } finally {
    retrying.value = ''
  }
}

async function download(id: string) {
  if (busy.value) return
  downloading.value = id
  error.value = ''
  try {
    const receipt = await resumeApi.export(id)
    if (receipt.downloadIssue) {
      error.value = receipt.downloadIssue
      return
    }
    if (receipt.status !== 'ready') {
      error.value = '导出文件尚未生成，请稍后再试。'
      return
    }
    const link = document.createElement('a')
    link.href = resumeApi.exportHref(id)
    link.download = `简历导出-${id}.${receipt.kind}`
    document.body.append(link)
    link.click()
    link.remove()
  } catch (cause) {
    error.value = resumeErrorMessage(cause, '无法检查导出文件，请稍后重试。')
  } finally {
    downloading.value = ''
  }
}

function requestClose() {
  if (!busy.value) emit('close')
}

watch([showRecords, page], () => {
  if (showRecords.value) void load()
  else {
    stopPolling()
    request?.abort()
    loading.value = false
  }
}, { immediate: true })

onMounted(() => document.addEventListener('visibilitychange', visibilityChanged))
onUnmounted(() => {
  document.removeEventListener('visibilitychange', visibilityChanged)
  stopPolling()
  request?.abort()
})
</script>

<template>
  <RecordDrawer open :title="showRecords ? '导出记录' : '导出简历'"
    @close="requestClose">
    <div class="drawer-stack">
      <p v-if="error" class="register-warning" role="alert">{{ error }}</p>
      <form v-if="!showRecords" id="resume-export" class="drawer-stack" :aria-busy="submitting" @submit.prevent="submit">
        <section class="detail-section">
          <h3 ref="chooserHeading" tabindex="-1">已选择 {{ count }} 份简历</h3>
          <p class="secondary">导出内容以提交时为准。</p>
          <p v-if="count > maximum" class="inline-error" role="alert">单次最多导出 200 份。请返回调整选择。</p>
        </section>
        <fieldset class="detail-section export-format" :disabled="submitting">
          <legend>导出格式</legend>
          <div class="export-options">
            <label v-for="format in formats" :key="format.kind" class="export-option">
              <input v-model="kind" type="radio" name="export-format" :value="format.kind">
              <span><strong>{{ format.title }}</strong><small>{{ format.description }}</small></span>
            </label>
          </div>
        </fieldset>
      </form>

      <section v-else class="detail-section" :aria-busy="loading">
        <h3 ref="recordsHeading" class="sr-only" tabindex="-1">导出任务列表</h3>
        <p v-if="message" class="drawer-note export-message" role="status">{{ message }}</p>
        <p v-if="loading && !records.length" class="secondary" role="status">正在读取导出记录…</p>
        <p v-if="readError" class="register-warning" role="alert">
          {{ readError }} <button type="button" class="text-button" @click="load()">重新加载</button>
        </p>
        <ul v-if="records.length" class="drawer-list export-list" aria-label="导出记录">
          <li v-for="record in records" :key="record.id">
            <div class="export-main">
              <strong>{{ formats.find(format => format.kind === record.kind)?.title }} · #{{ record.id }}</strong>
              <small>{{ record.itemCount }} 份 · 提交于 {{ dateLabel(record.createdAt) }}</small>
              <small v-if="record.finishedAt">完成于 {{ dateLabel(record.finishedAt) }}</small>
              <small v-if="record.retryOf">重试自 #{{ record.retryOf }}</small>
              <small v-if="record.errorMessage" class="export-issue">{{ record.errorMessage }}</small>
            </div>
            <div class="export-actions">
              <RecordStatus :status="labels[record.status]" />
              <button v-if="record.status === 'ready'" type="button" class="text-button" :disabled="busy"
                @click="download(record.id)">{{ downloading === record.id ? '正在检查…' : '下载' }}</button>
              <button v-if="record.status === 'failed'" type="button" class="text-button" :disabled="busy"
                @click="retry(record.id)">{{ retrying === record.id ? '正在重试…' : '重试' }}</button>
            </div>
          </li>
        </ul>
        <p v-else-if="!loading && !readError" class="secondary">暂无导出记录。勾选简历后可提交导出。</p>
        <nav v-if="total > pageSize" class="batch-pagination" aria-label="导出记录分页">
          <button type="button" class="register-button" :disabled="loading || page <= 1" @click="page--">上一页</button>
          <span>第 {{ page }} / {{ pageCount }} 页</span>
          <button type="button" class="register-button" :disabled="loading || page >= pageCount" @click="page++">下一页</button>
        </nav>
      </section>
    </div>
    <template #footer>
      <template v-if="!showRecords">
        <button type="button" class="register-button export-history" :disabled="busy" @click="openRecords">查看导出记录</button>
        <button type="button" class="register-button" :disabled="busy" @click="requestClose">取消</button>
        <button type="submit" class="register-button primary" form="resume-export"
          :disabled="busy || count < 1 || count > maximum">{{ submitting ? '正在提交…' : '提交导出' }}</button>
      </template>
      <template v-else>
        <button v-if="count > 0 && !message" type="button" class="register-button export-history" :disabled="busy"
          @click="returnToChooser">返回导出设置</button>
        <button type="button" class="register-button" :disabled="busy" @click="requestClose">关闭</button>
      </template>
    </template>
  </RecordDrawer>
</template>

<style scoped>
.export-format { margin: 0; }
.export-format legend { padding-inline: 4px; font-size: var(--font-size-section); font-weight: var(--font-weight-bold); }
.export-options { display: grid; grid-template-columns: repeat(auto-fit, minmax(min(100%, 12rem), 1fr)); gap: 8px; }
.export-option { display: flex; gap: 7px; align-items: start; border: 1px solid var(--rule); border-radius: 5px; padding: 9px; cursor: pointer; }
.export-option:has(:checked) { border-color: var(--accent); background: var(--accent-soft); }
.export-option input { margin-top: 2px; }
.export-option strong, .export-option small { display: block; }
.export-option small { margin-top: 3px; color: var(--quiet); font-size: var(--font-size-caption); }
.export-history { margin-inline-end: auto; }
.export-message { margin-block-end: 8px; }
.export-list li { flex-wrap: wrap; }
.export-list li:first-child { border-block-start: 0; }
.drawer-list li .export-main { flex: 1 1 10rem; }
.drawer-list li .export-actions { display: flex; flex: none; flex-wrap: wrap; align-items: center; gap: 6px 8px; }
.export-main .export-issue { color: #863b32; }
</style>
