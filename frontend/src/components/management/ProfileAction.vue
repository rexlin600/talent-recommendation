<script setup lang="ts">
import { EditPen, Plus } from '@element-plus/icons-vue'
defineProps<{ add?: boolean; label: string }>()
</script>

<template>
  <button type="button" class="profile-action" :aria-label="label" :title="label">
    <component :is="add ? Plus : EditPen" aria-hidden="true" />
  </button>
</template>

<style scoped>
.profile-action {
  display: inline-grid;
  place-items: center;
  flex: none;
  inline-size: var(--control-height);
  block-size: var(--control-height);
  padding: 0;
  background: transparent;
  border: 1px solid transparent;
  border-radius: 6px;
  color: var(--quiet);
  cursor: pointer;
}
.profile-action svg {
  width: 16px;
  height: 16px;
}
.profile-action:is(:hover, :focus-visible):not(:disabled) {
  color: var(--accent);
  background: var(--accent-soft);
}
.profile-action:disabled {
  opacity: 0.35;
  cursor: default;
}
@media (pointer: coarse) {
  .profile-action {
    min-inline-size: 40px;
    min-block-size: 40px;
  }
  .profile-action svg {
    width: 18px;
    height: 18px;
  }
}
</style>
