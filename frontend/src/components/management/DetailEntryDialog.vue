<script setup lang="ts">
import { Close, Plus } from '@element-plus/icons-vue'
import { nextTick, onBeforeUnmount, onMounted, ref, useId } from 'vue'

const props = defineProps<{
  title: string
  busy?: boolean
  error?: string
  blocked?: boolean
  opener?: HTMLElement
}>()
const emit = defineEmits<{ save: []; cancel: [] }>()
const heading = useId()
const dialog = ref<HTMLDialogElement>()
let opener: HTMLElement | undefined

onMounted(() => {
  const active = document.activeElement
  opener = props.opener ?? (active instanceof HTMLElement ? active : undefined)
  dialog.value?.showModal()
  dialog.value?.querySelector<HTMLElement>('fieldset :is(input, select, textarea):enabled')?.focus()
})
onBeforeUnmount(() => {
  dialog.value?.close()
  void nextTick(() => opener?.focus({ preventScroll: true }))
})
function cancel() {
  if (!props.busy) emit('cancel')
}
</script>

<template>
  <Teleport to="body">
    <dialog
      ref="dialog"
      class="detail-entry-dialog workbench-overlay workbench-dialog"
      :aria-labelledby="heading"
      @cancel.prevent="cancel"
    >
      <form class="dialog-sheet" :aria-busy="busy" @submit.prevent="!busy && !blocked && emit('save')">
        <header class="drawer-header dialog-header">
          <div class="overlay-heading">
            <span class="overlay-heading-icon" aria-hidden="true"><Plus /></span>
            <h2 :id="heading" class="type-title">{{ title }}</h2>
          </div>
          <button
            type="button"
            class="overlay-icon-button"
            aria-label="关闭弹窗"
            :disabled="busy"
            @click="cancel"
          >
            <Close aria-hidden="true" />
          </button>
        </header>
        <div class="dialog-body drawer-stack">
          <fieldset class="form-fieldset" :disabled="busy"><slot /></fieldset>
          <p v-if="error" class="inline-error" role="alert">{{ error }} <slot name="error-action" /></p>
        </div>
        <footer class="drawer-footer dialog-footer">
          <button type="button" class="register-button" :disabled="busy" @click="cancel">取消</button>
          <button type="submit" class="register-button primary" :disabled="busy || blocked">
            {{ busy ? '正在保存…' : '保存' }}
          </button>
        </footer>
      </form>
    </dialog>
  </Teleport>
</template>

<style scoped>
.detail-entry-dialog {
  --dialog-width: 37rem;
}
.detail-entry-dialog .inline-error {
  margin: 0;
}
</style>
