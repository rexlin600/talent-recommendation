<script setup lang="ts">
import { WarningFilled } from '@element-plus/icons-vue'
import type { ResumeDetail } from '../../api/resumes'

defineProps<{ conflict: NonNullable<ResumeDetail['identityConflict']> }>()
</script>

<template>
  <section role="note" aria-label="身份信息冲突" class="identity-conflict">
    <header>
      <strong><WarningFilled aria-hidden="true" />{{ conflict.label }}</strong>
      <slot />
    </header>
    <p v-if="conflict.detail">{{ conflict.detail }}</p>
    <p>请核实姓名与手机号是否属于同一人，再确认人才归属。</p>
  </section>
</template>

<style scoped>
.identity-conflict {
  display: grid;
  gap: 4px;
  padding: 10px 12px;
  border-inline-start: 3px solid var(--candidate-orange);
  border-radius: 6px;
  background: color-mix(in srgb, var(--candidate-orange) 9%, var(--paper));
  color: var(--ink);
  overflow-wrap: anywhere;
}
header,
strong {
  display: flex;
  align-items: center;
  gap: 6px;
}
header {
  justify-content: space-between;
  flex-wrap: wrap;
}
strong {
  color: var(--candidate-orange);
}
svg {
  width: 1.15em;
  height: 1.15em;
}
p {
  margin: 0;
}
</style>
