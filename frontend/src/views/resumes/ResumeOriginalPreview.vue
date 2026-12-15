<script setup lang="ts">
import { originalFileHref } from '../../api/files'
import { Close, Document, FullScreen, ScaleToOriginal } from '@element-plus/icons-vue'
import { computed, ref, useId } from 'vue'

const props = defineProps<{ resumeId: string; fileName?: string; label?: string }>()

const dialog = ref<HTMLDialogElement>()
const trigger = ref<HTMLButtonElement>()
const open = ref(false)
const expanded = ref(false)
const loading = ref(false)
const previewError = ref('')
const headingId = useId()
const isPdf = computed(() => /\.pdf$/i.test(props.fileName || ''))
const isImage = computed(() => /\.(?:bmp|gif|jpe?g|png)$/i.test(props.fileName || ''))
const pdfUnavailable = computed(() => isPdf.value && navigator.pdfViewerEnabled === false)
const previewHref = computed(() => originalFileHref({ purpose: 'resume', id: props.resumeId }, true))
const previewMessage = computed(
  () => previewError.value || (pdfUnavailable.value ? '当前浏览器无法在线预览 PDF，可下载原件后查看。' : ''),
)

function showPreview() {
  if (!dialog.value || dialog.value.open) return
  dialog.value.showModal()
  loading.value = !isPdf.value
  open.value = true
}

function onClose() {
  open.value = false
  expanded.value = false
  loading.value = false
  previewError.value = ''
  trigger.value?.focus({ preventScroll: true })
}

function onPreviewLoad(event: Event) {
  loading.value = false
  const frame = event.currentTarget as HTMLIFrameElement
  const frameDocument = frame.contentDocument
  if (frameDocument?.contentType !== 'application/json') return
  try {
    const response = JSON.parse(frameDocument.body?.textContent || '')
    if (response.status === 'error' && typeof response.msg === 'string') previewError.value = response.msg
  } catch {
    previewError.value = '原件暂时无法预览，请稍后重试。'
  }
}

function onImageError() {
  loading.value = false
  previewError.value = '图片原件无法预览，可下载原件后查看。'
}
</script>

<template>
  <button
    ref="trigger"
    type="button"
    class="register-button original-preview-trigger"
    aria-haspopup="dialog"
    @click="showPreview"
  >
    {{ label ?? '预览' }}
  </button>
  <Teleport to="body">
    <dialog
      ref="dialog"
      class="resume-original-preview workbench-overlay workbench-dialog"
      :class="{ 'original-preview-expanded': expanded }"
      :aria-labelledby="headingId"
      @close="onClose"
      @click.self="dialog?.close()"
    >
      <div class="original-preview-content">
        <header class="drawer-header">
          <div class="overlay-heading">
            <span class="overlay-heading-icon" aria-hidden="true"><Document /></span>
            <div>
              <h2 :id="headingId" class="type-title">简历原件预览</h2>
              <p v-if="fileName" class="type-subtitle" :title="fileName">{{ fileName }}</p>
            </div>
          </div>
          <div class="drawer-controls">
            <a
              class="register-button original-preview-download"
              :href="originalFileHref({ purpose: 'resume', id: resumeId })"
              download
              >下载原件</a
            >
            <button
              type="button"
              class="overlay-icon-button"
              :aria-label="expanded ? '退出全屏预览' : '全屏预览'"
              :title="expanded ? '退出全屏预览' : '全屏预览'"
              @click="expanded = !expanded"
            >
              <component :is="expanded ? ScaleToOriginal : FullScreen" aria-hidden="true" />
            </button>
            <button
              type="button"
              class="overlay-icon-button"
              aria-label="关闭原件预览"
              autofocus
              @click="dialog?.close()"
            >
              <Close aria-hidden="true" />
            </button>
          </div>
        </header>
        <section v-if="open" class="original-preview-stage" aria-label="原件预览区">
          <div class="original-preview-sheet">
            <p
              v-if="previewMessage"
              class="original-preview-message"
              :role="previewError ? 'alert' : 'status'"
            >
              {{ previewMessage }}
            </p>
            <object
              v-else-if="isPdf"
              class="original-preview-frame"
              :data="previewHref"
              type="application/pdf"
              aria-label="简历原件 PDF"
            >
              <p class="original-preview-message">原件暂时无法在线预览，可下载原件后查看。</p>
            </object>
            <img
              v-else-if="isImage"
              class="original-preview-image"
              :src="previewHref"
              alt="简历原件"
              @load="loading = false"
              @error="onImageError"
            />
            <iframe
              v-else
              class="original-preview-frame"
              :src="previewHref"
              title="简历原件"
              referrerpolicy="no-referrer"
              @load="onPreviewLoad"
            />
            <p v-if="loading" class="original-preview-loading" role="status">正在加载原件…</p>
          </div>
        </section>
      </div>
    </dialog>
  </Teleport>
</template>

<style scoped>
.original-preview-trigger {
  flex: none;
}
.resume-original-preview {
  --dialog-width: 90rem;
  --dialog-margin: 12px;
  block-size: calc(100dvh - 2 * var(--dialog-margin));
}
.original-preview-expanded {
  --dialog-width: 100%;
  --dialog-margin: 0px;
  border: 0;
  border-radius: 0;
}
.original-preview-content {
  display: grid;
  flex: 1;
  min-block-size: 0;
  grid-template-rows: auto minmax(0, 1fr);
}
.drawer-header {
  align-items: center;
  padding-inline: var(--dialog-gutter);
}
.drawer-header .type-subtitle {
  overflow: hidden;
  text-overflow: ellipsis;
  white-space: nowrap;
}
.original-preview-stage {
  display: grid;
  grid-template: minmax(0, 1fr) / minmax(0, 1fr);
  padding: clamp(8px, 1.2vw, 16px);
  background: var(--overlay-muted);
}
.original-preview-sheet {
  display: grid;
  position: relative;
  grid-template: minmax(0, 1fr) / minmax(0, 1fr);
  overflow: hidden;
  border: 1px solid var(--overlay-border);
  border-radius: 10px;
  background: var(--paper);
}
.original-preview-expanded .original-preview-stage {
  padding: 0;
}
.original-preview-expanded .original-preview-sheet {
  border: 0;
  border-radius: 0;
}
.original-preview-frame {
  display: block;
  width: 100%;
  height: 100%;
  border: 0;
}
.original-preview-image {
  display: block;
  place-self: center;
  max-width: 100%;
  max-height: 100%;
  object-fit: contain;
}
.original-preview-message {
  align-self: start;
  margin: 0;
  padding: 16px;
  color: var(--quiet);
  font-size: var(--font-size-body);
}
.original-preview-loading {
  position: absolute;
  inset-block-start: 12px;
  inset-inline-end: 12px;
  margin: 0;
  padding: 5px 10px;
  border: 1px solid var(--rule);
  border-radius: 6px;
  background: var(--paper);
  color: var(--quiet);
  font-size: var(--font-size-meta);
  pointer-events: none;
}
.original-preview-download {
  min-height: 36px;
  border-radius: 8px;
  text-decoration: none;
}
@media (max-width: 480px) {
  .drawer-header {
    flex-wrap: wrap;
  }
  .overlay-heading {
    flex-basis: 100%;
  }
  .drawer-controls {
    margin-inline-start: auto;
  }
}
</style>
