<script setup lang="ts">
import { ArrowDown } from '@element-plus/icons-vue'
import { ref, useId, watch } from 'vue'

defineProps<{ label: string; disabled?: boolean }>()
const menuId = useId()
const open = ref(false)
const menu = ref<HTMLElement>()
const trigger = ref<HTMLButtonElement>()

function dismiss(target: EventTarget | null) {
  if (target instanceof Node && !menu.value?.contains(target)) open.value = false
}

function escape(event: KeyboardEvent) {
  if (!open.value) return
  event.preventDefault()
  event.stopPropagation()
  open.value = false
  trigger.value?.focus()
}

function select(event: MouseEvent) {
  if (event.target instanceof Element && event.target.closest('button:not(:disabled)')) {
    open.value = false
    trigger.value?.focus({ preventScroll: true })
  }
}

watch(open, (visible, _, onCleanup) => {
  if (!visible) return
  const outside = (event: PointerEvent) => dismiss(event.target)
  document.addEventListener('pointerdown', outside)
  onCleanup(() => document.removeEventListener('pointerdown', outside))
})
</script>

<template>
  <div class="drawer-tab-actions" role="group" :aria-label="label">
    <slot />
    <div
      v-if="$slots.more"
      ref="menu"
      class="drawer-action-menu"
      @focusout="dismiss($event.relatedTarget)"
      @keydown.esc="escape"
    >
      <button
        ref="trigger"
        type="button"
        class="register-button"
        :disabled="disabled"
        :aria-expanded="open"
        :aria-controls="menuId"
        @click="open = !open"
      >
        更多操作 <ArrowDown aria-hidden="true" />
      </button>
      <div v-show="open" :id="menuId" class="drawer-action-options" @click.capture="select">
        <slot name="more" />
      </div>
    </div>
  </div>
</template>

<style scoped>
.drawer-tab-actions {
  display: flex;
  flex: none;
  align-items: center;
  gap: 6px;
  margin-inline-start: auto;
  padding-block: 4px;
  white-space: nowrap;
}
.drawer-action-menu {
  position: relative;
}
.drawer-action-options {
  position: absolute;
  z-index: 3;
  inset-block-start: calc(100% + 4px);
  inset-inline-end: 0;
  min-inline-size: 10rem;
  padding: 4px;
  border: 1px solid var(--rule);
  border-radius: 6px;
  background: var(--paper);
  box-shadow: 0 6px 18px #19342b24;
}
.drawer-action-options :deep(button) {
  display: block;
  width: 100%;
  min-height: var(--control-height);
  padding: 4px 8px;
  border: 0;
  border-radius: 4px;
  background: var(--paper);
  color: var(--ink);
  font-size: var(--font-size-meta);
  text-align: start;
}
.drawer-action-options :deep(button:is(:hover, :focus-visible)) {
  color: var(--accent);
  background: var(--accent-soft);
}
.drawer-action-options :deep(button:focus-visible) {
  outline-offset: -2px;
}
</style>
