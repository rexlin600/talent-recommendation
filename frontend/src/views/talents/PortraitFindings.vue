<script setup lang="ts">
import type { ProfileFinding, TalentDetail } from '../../api/talents'
import PortraitEvidence from './PortraitEvidence.vue'
defineProps<{ findings: ProfileFinding[]; detail: TalentDetail; label?: string }>()
</script>

<template>
  <details v-for="(item, index) in findings" :key="index" class="finding">
    <summary>
      <template v-if="label">{{ label }} · </template>{{ item.title }}
    </summary>
    <p>{{ item.detail }}</p>
    <small>判断代码 {{ item.code }}</small>
    <PortraitEvidence :evidence="item.evidence" :detail="detail" />
  </details>
</template>

<style scoped>
.finding {
  grid-column: 1 / -1;
  overflow-wrap: anywhere;
}
.finding summary {
  color: var(--accent);
  cursor: pointer;
  padding-block: 4px;
}
.finding p {
  margin: 3px 0;
  white-space: pre-line;
}
.finding small {
  color: var(--quiet);
  font-size: var(--font-size-caption);
}
</style>
