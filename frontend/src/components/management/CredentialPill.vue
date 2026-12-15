<script setup lang="ts">
defineProps<{ valueLabel: string; tone?: 'purple' | 'teal' }>()
</script>

<template>
  <span class="credential-pill" :class="{ 'credential-teal': tone === 'teal' }">
    <span class="credential-title"><slot name="name" /></span>
    <span class="credential-separator" aria-hidden="true">/</span>
    <span class="credential-value"
      ><span class="sr-only">{{ valueLabel + ' ' }}</span
      ><slot
    /></span>
  </span>
</template>

<style scoped>
.credential-pill {
  display: inline-flex;
  align-items: baseline;
  gap: 6px;
  box-sizing: border-box;
  min-width: 0;
  max-width: 100%;
  padding: 5px 10px;
  border: 1px solid color-mix(in srgb, var(--candidate-purple) 22%, var(--paper));
  border-radius: 16px;
  background: color-mix(in srgb, var(--candidate-purple) 8%, var(--paper));
  color: var(--candidate-purple);
  overflow-wrap: anywhere;
}
.credential-teal {
  border-color: var(--rule);
  background: var(--accent-soft);
  color: var(--candidate-teal);
}
.credential-title {
  min-width: 0;
  font-weight: var(--font-weight-semibold);
}
.credential-separator {
  color: var(--quiet);
}
.credential-value {
  flex: 0 0 auto;
  max-width: 45%;
  color: var(--quiet);
  font-size: var(--font-size-meta);
}
</style>
