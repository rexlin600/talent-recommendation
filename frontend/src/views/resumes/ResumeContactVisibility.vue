<script setup lang="ts">
import { Hide, View } from '@element-plus/icons-vue'

defineProps<{ revealed: boolean; label: string }>()
defineEmits<{ toggle: [] }>()
</script>

<template>
  <button
    type="button"
    class="contact-toggle"
    :aria-label="(revealed ? '隐藏' : '显示') + label"
    :title="(revealed ? '隐藏' : '显示') + label"
    @click="$emit('toggle')"
  >
    <component :is="revealed ? Hide : View" aria-hidden="true" />
  </button>
</template>

<style scoped>
.contact-toggle {
  display: inline-grid;
  place-items: center;
  width: 24px;
  height: 24px;
  padding: 0;
  flex: none;
  border: 1px solid transparent;
  border-radius: 5px;
  background: transparent;
  color: var(--quiet);
}
.contact-toggle svg {
  width: 15px;
  height: 15px;
}
.contact-toggle:hover:not([aria-disabled='true']) {
  color: var(--accent);
  background: var(--accent-soft);
}
.contact-toggle[aria-disabled='true'] {
  cursor: wait;
  opacity: 0.55;
}
.contact-toggle:focus-visible {
  outline: 2px solid var(--focus);
  outline-offset: 1px;
}
</style>
