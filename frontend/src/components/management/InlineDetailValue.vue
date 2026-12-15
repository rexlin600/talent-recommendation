<script setup lang="ts">
defineProps<{ editing?: boolean; block?: boolean }>()
</script>

<template>
  <component
    :is="block ? 'div' : 'span'"
    class="inline-detail-value"
    :class="{ 'inline-detail-block': block, 'inline-detail-active': editing }"
  >
    <span v-if="editing" class="inline-detail-control"><slot name="control" /></span>
    <slot v-else />
  </component>
</template>

<style scoped>
.inline-detail-value {
  display: inline-block;
  min-inline-size: 0;
  max-inline-size: 100%;
  vertical-align: baseline;
}
.inline-detail-block,
.inline-detail-control {
  display: block;
}
.inline-detail-active {
  inline-size: 100%;
}
.inline-detail-control :deep(:is(input, select, textarea)) {
  inline-size: 100%;
  min-inline-size: 0;
  min-block-size: var(--control-height);
  font-weight: var(--font-weight-regular);
  color: var(--ink);
}
.inline-detail-control :deep(textarea) {
  min-block-size: 5lh;
  resize: vertical;
}
.inline-detail-control :deep(:is(input, select, textarea):user-invalid) {
  border-color: var(--candidate-red);
}
</style>
