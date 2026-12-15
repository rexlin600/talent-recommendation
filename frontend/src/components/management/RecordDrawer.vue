<script lang="ts">
import { shallowReactive } from 'vue'

const openDrawers = shallowReactive<{ expanded: boolean }[]>([])
</script>

<script setup lang="ts">
import { Close, FullScreen, ScaleToOriginal } from '@element-plus/icons-vue'
import { computed, onBeforeUnmount, onMounted, reactive, ref, useId, watch } from 'vue'

defineOptions({ inheritAttrs: false })
const props = defineProps<{ open: boolean; title: string; subtitle?: string; expandable?: boolean }>()
const emit = defineEmits<{ close: [] }>()
const headingId = useId()
const dialog = ref<HTMLDialogElement>()
const heading = ref<HTMLElement>()
const body = ref<HTMLElement>()
const drawer = reactive({ expanded: false })
const depth = computed(() => openDrawers.indexOf(drawer))
const covered = computed(() => depth.value >= 0 && depth.value < openDrawers.length - 1)
const widthScale = computed(() => 1 / 1.05 ** Math.max(0, depth.value))
// Every open drawer scales from the same base width, including in expanded view.
const stackExpanded = computed(() => openDrawers.at(-1)?.expanded ?? false)
const expandLabel = computed(() => {
  if (stackExpanded.value) return '恢复侧栏'
  return depth.value > 0 ? '加宽查看' : '全屏查看'
})
let opener: HTMLElement | null = null

function sync() {
  const node = dialog.value
  if (!node || node.open === props.open) return
  if (!props.open) {
    close()
    return
  }
  opener = document.activeElement instanceof HTMLElement ? document.activeElement : null
  drawer.expanded = stackExpanded.value
  node.showModal()
  openDrawers.push(drawer)
  heading.value?.focus({ preventScroll: true })
}

function closed() {
  const index = openDrawers.indexOf(drawer)
  if (dialog.value?.open || index < 0) return
  const wasTop = index === openDrawers.length - 1
  openDrawers.splice(index, 1)
  if (wasTop) opener?.focus({ preventScroll: true })
  opener = null
}

function close() {
  dialog.value?.close()
  closed()
}

watch(() => props.open, sync, { flush: 'post' })
watch(
  () => props.title,
  () => {
    body.value?.scrollTo(0, 0)
  },
)
onMounted(sync)
onBeforeUnmount(close)
</script>

<template>
  <Teleport to="body">
    <dialog
      ref="dialog"
      v-bind="$attrs"
      class="record-drawer workbench-overlay"
      :class="{ 'drawer-nested': depth > 0, 'drawer-full': stackExpanded }"
      :style="{ '--drawer-width-scale': widthScale }"
      :aria-labelledby="headingId"
      :aria-hidden="covered || undefined"
      @cancel.prevent="emit('close')"
      @close="closed"
      @click.self="emit('close')"
    >
      <section v-if="open" class="drawer-sheet">
        <header class="drawer-header">
          <div>
            <h2 :id="headingId" ref="heading" class="type-title" tabindex="-1">{{ title }}</h2>
            <p v-if="subtitle" class="type-subtitle">{{ subtitle }}</p>
          </div>
          <div class="drawer-controls">
            <slot name="heading-actions" />
            <button
              v-if="expandable"
              type="button"
              class="overlay-icon-button drawer-expand"
              :aria-label="expandLabel"
              :title="expandLabel"
              @click="drawer.expanded = !drawer.expanded"
            >
              <component :is="stackExpanded ? ScaleToOriginal : FullScreen" aria-hidden="true" />
            </button>
            <button type="button" class="overlay-icon-button" aria-label="关闭面板" @click="emit('close')">
              <Close aria-hidden="true" />
            </button>
          </div>
        </header>
        <div v-if="$slots.tabs" class="drawer-tabs"><slot name="tabs" /></div>
        <div ref="body" class="drawer-body"><slot /></div>
        <footer v-if="$slots.footer" class="drawer-footer"><slot name="footer" /></footer>
      </section>
    </dialog>
  </Teleport>
</template>
