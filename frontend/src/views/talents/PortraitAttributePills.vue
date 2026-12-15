<script setup lang="ts">
import type { components } from '../../api/schema'

defineProps<{ attributes?: components['schemas']['ProfileAttribute'][] | null }>()
</script>

<template>
  <span v-if="attributes?.length" class="portrait-attributes">
    <span
      v-for="attribute in attributes"
      :key="`${attribute.kind}/${attribute.label}`"
      class="portrait-attribute"
      :data-kind="attribute.kind"
      :title="attribute.detail || undefined"
    >
      {{ attribute.label }}<span v-if="attribute.detail" class="sr-only">（{{ attribute.detail }}）</span>
    </span>
  </span>
</template>

<style scoped>
.portrait-attributes {
  display: inline-flex;
  flex-wrap: wrap;
  align-items: baseline;
  gap: 4px;
  max-width: 100%;
}
.portrait-attribute {
  --attribute-ink: var(--candidate-teal);
  padding: 1px 7px;
  border: 1px solid color-mix(in srgb, var(--attribute-ink) 28%, var(--paper));
  border-radius: 999px;
  color: var(--attribute-ink);
  background: color-mix(in srgb, var(--attribute-ink) 8%, var(--paper));
  font-size: var(--font-size-caption);
  font-weight: var(--font-weight-semibold);
  overflow-wrap: anywhere;
}
.portrait-attribute[data-kind='school_level'] {
  --attribute-ink: var(--candidate-purple);
}
.portrait-attribute:is([data-kind='school_985'], [data-kind='school_211'], [data-kind='school_double']) {
  --attribute-ink: var(--candidate-blue);
}
.portrait-attribute:is([data-kind='qs_rank'], [data-kind='employer_listing']) {
  --attribute-ink: var(--candidate-orange);
}
</style>
