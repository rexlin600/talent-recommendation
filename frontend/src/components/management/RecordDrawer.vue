<script setup lang="ts">
import { Close, FullScreen, ScaleToOriginal } from '@element-plus/icons-vue'
import { nextTick, onBeforeUnmount, onMounted, ref, useId, watch } from 'vue'

defineOptions({ inheritAttrs: false })
const props = defineProps<{ open: boolean; title: string; subtitle?: string; wide?: boolean }>()
const emit = defineEmits<{ close: [] }>()
const headingId = useId()
const dialog = ref<HTMLDialogElement>()
const heading = ref<HTMLElement>()
const body = ref<HTMLElement>()
const expanded = ref(false)
let opener: HTMLElement | null = null

async function sync(open: boolean) {
  await nextTick()
  if (open && dialog.value && !dialog.value.open) {
    opener = document.activeElement instanceof HTMLElement ? document.activeElement : null
    dialog.value.showModal()
    heading.value?.focus({ preventScroll: true })
  } else if (!open && dialog.value?.open) {
    dialog.value.close()
  }
}
function closed() {
  opener?.focus({ preventScroll: true })
  opener = null
}
watch(() => props.open, open => {
  if (!open) expanded.value = false
  void sync(open)
})
watch(() => props.title, () => { body.value?.scrollTo(0, 0) })
onMounted(() => void sync(props.open))
onBeforeUnmount(() => {
  if (dialog.value?.open) dialog.value.close()
  closed()
})
</script>

<template>
  <Teleport to="body">
    <dialog ref="dialog" v-bind="$attrs" class="record-drawer" :class="{ 'drawer-wide': wide, 'drawer-full': expanded }" :aria-labelledby="headingId"
      @cancel.prevent="emit('close')" @close="closed" @click.self="emit('close')">
      <section v-if="open" class="drawer-sheet">
        <header class="drawer-header">
          <div>
            <h2 :id="headingId" ref="heading" class="type-title" tabindex="-1">{{ title }}</h2>
            <p v-if="subtitle" class="type-subtitle">{{ subtitle }}</p>
          </div>
          <div class="drawer-controls">
            <slot name="heading-actions" />
            <button v-if="wide" type="button" class="register-button icon-button drawer-expand"
              :aria-label="expanded ? '恢复侧栏' : '全屏查看'" :title="expanded ? '恢复侧栏' : '全屏查看'"
              @click="expanded = !expanded"><component :is="expanded ? ScaleToOriginal : FullScreen" /></button>
            <button type="button" class="register-button icon-button" aria-label="关闭面板" @click="emit('close')"><Close /></button>
          </div>
        </header>
        <div v-if="$slots.tabs" class="drawer-tabs"><slot name="tabs" /></div>
        <div ref="body" class="drawer-body"><slot /></div>
        <footer v-if="$slots.footer" class="drawer-footer"><slot name="footer" /></footer>
      </section>
    </dialog>
  </Teleport>
</template>
