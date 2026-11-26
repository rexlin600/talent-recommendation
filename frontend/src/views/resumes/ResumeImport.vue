<script setup lang="ts">
import { computed, ref } from 'vue'
import { Close, Document, UploadFilled } from '@element-plus/icons-vue'
import { availability, blankProfile, channels, extractText, newId, now, type Resume } from '../../domain/recruitment'
import { useRecruitment } from '../../stores/recruitment'
import RecordDrawer from '../../components/management/RecordDrawer.vue'
import { useAction } from '../../components/management/useAction'

const emit = defineEmits<{ close: []; imported: [id: string] }>()
const store = useRecruitment()
const { busy, error, run } = useAction()
const source = ref(channels[5]!)
const expectedCity = ref('')
const intent = ref('')
const jobStatus = ref('')
const authorized = ref(false)
const files = ref<File[]>([])
const dragging = ref(false)
const input = ref<HTMLInputElement>()
const allowed = ['txt', 'md', 'markdown', 'pdf', 'doc', 'docx', 'png', 'jpg', 'jpeg', 'xlsx', 'xls', 'ppt', 'pptx']
const extension = (file: File) => file.name.split('.').pop()?.toLowerCase() ?? ''
const fileKey = (file: File) => [file.name, file.size, file.lastModified].join('/')
const invalid = computed(() => files.value.filter(file => !allowed.includes(extension(file)) || !file.size || file.size > 50 * 1024 * 1024))

function add(list: FileList | null | undefined) {
  const unique = new Map(files.value.map(file => [fileKey(file), file]))
  for (const file of list ?? []) unique.set(fileKey(file), file)
  files.value = [...unique.values()]
  if (input.value) input.value.value = ''
  error.value = ''
}

async function submit() {
  await run(async () => {
    if (!files.value.length) throw new Error('请添加至少一份简历。')
    if (files.value.length > 30) throw new Error('单批最多接入 30 份简历。')
    if (invalid.value.length) throw new Error('请移除格式不支持、大小超过 50 MB 或内容为空的文件。')
    if (!authorized.value) throw new Error('请确认已取得简历处理授权。')

    const batchId = newId('B')
    const at = now()
    const attachments = new Map<string, File>()
    const defaults = { expectedCity: expectedCity.value.trim(), intent: intent.value.trim(), availability: jobStatus.value }
    const rows = await Promise.all(files.value.map(async (file): Promise<Resume> => {
      const id = newId('R')
      attachments.set(id, file)
      let raw = ''
      let result = '附件待人工补录'
      let parseStarted: number | undefined
      if (['txt', 'md', 'markdown'].includes(extension(file)) && file.size <= 1024 * 1024) {
        parseStarted = performance.now()
        try {
          raw = new TextDecoder('utf-8', { fatal: true }).decode(await file.arrayBuffer())
          result = '已检查文本字段'
        } catch {
          result = '文本编码无法识别，请核对原件'
        }
      }
      const extracted = raw ? extractText(raw) : { data: blankProfile(), evidence: {} }
      const parseDurationMs = raw && parseStarted !== undefined ? performance.now() - parseStarted : undefined
      const parsedAt = raw ? now() : ''
      for (const key of Object.keys(defaults) as (keyof typeof defaults)[]) {
        extracted.data[key] ||= defaults[key]
      }
      const status = extracted.data.name ? '待确认' : '待复核'
      return { id, fileName: file.name, attachment: true, source: source.value, at, parsedAt, parseDurationMs, status, batchId,
        personId: '', confirmed: null, raw, evidence: extracted.evidence,
        versions: [{ number: 1, at, reason: '接入简历', data: extracted.data }],
        history: [{ at, action: '接入简历', reason: source.value }, { at: parsedAt || at, action: '检查接入文件', reason: result }],
      }
    }))
    await store.save(data => {
      data.resumes.unshift(...rows)
      data.batches.unshift({ id: batchId, at, source: source.value, resumeIds: rows.map(row => row.id) })
    }, attachments)
    emit('imported', batchId)
  }, '简历已接入')
}

function drop(event: DragEvent) {
  dragging.value = false
  add(event.dataTransfer?.files)
}
</script>

<template>
  <RecordDrawer open title="接入简历" subtitle="上传原件并填写这批简历的来源。" @close="!busy && emit('close')">
    <form id="resume-intake" class="drawer-stack" @submit.prevent="submit">
      <fieldset :disabled="busy" class="form-fieldset">
        <section class="detail-section">
          <h3>上传文件</h3>
          <input ref="input" type="file" multiple class="sr-only" tabindex="-1" :accept="allowed.map(type => '.' + type).join(',')"
            aria-label="简历文件" @change="add(($event.target as HTMLInputElement).files)">
          <button class="dropzone" :class="{ dragging }" type="button" @click="input?.click()"
            @dragover.prevent="dragging = true" @dragleave="dragging = false" @drop.prevent="drop">
            <UploadFilled aria-hidden="true" />
            <strong>点击选择或拖放简历</strong>
            <span>支持文本、PDF、Office 和图片，每份最多 50 MB</span>
          </button>
          <ul v-if="files.length" class="upload-files">
            <li v-for="(file, index) in files" :key="fileKey(file)">
              <Document aria-hidden="true" /><span>{{ file.name }}<small>{{ Math.max(1, Math.ceil(file.size / 1024)) }} KB</small></span>
              <span v-if="invalid.includes(file)" class="inline-error">文件不可用</span>
              <button type="button" class="register-button icon-button" :aria-label="'移除 ' + file.name" @click="files.splice(index, 1)"><Close /></button>
            </li>
          </ul>
        </section>
        <section class="detail-section">
          <h3>接入信息</h3>
          <div class="form-grid">
            <label class="form-field"><span>来源渠道 *</span><select v-model="source" required><option v-for="item in channels" :key="item">{{ item }}</option></select></label>
            <label class="form-field"><span>求职状态</span><select v-model="jobStatus"><option value="">请选择</option><option v-for="item in availability" :key="item">{{ item }}</option></select></label>
            <label class="form-field"><span>期望职位</span><input v-model="intent"></label>
            <label class="form-field"><span>期望城市</span><input v-model="expectedCity"></label>
          </div>
          <label class="check-label"><input v-model="authorized" type="checkbox"> 已取得这些简历的处理授权</label>
        </section>
      </fieldset>
      <p class="drawer-note">带字段标签的 UTF-8 文本支持基础提取，其他附件可在待复核档案中人工补录。文件和档案保存在当前浏览器。</p>
      <p v-if="error" class="inline-error" role="alert">{{ error }}</p>
    </form>
    <template #footer>
      <button class="register-button" type="button" :disabled="busy" @click="emit('close')">取消</button>
      <button class="register-button primary" type="submit" form="resume-intake" :disabled="busy">
        {{ busy ? '正在接入…' : files.length ? '接入 ' + files.length + ' 份简历' : '接入简历' }}
      </button>
    </template>
  </RecordDrawer>
</template>
