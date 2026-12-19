<script setup lang="ts">
import type { components } from '../../api/schema'
import RecordLink from '../../components/management/RecordLink.vue'
import { sections } from './parallelPresentation'
defineProps<{ refs: components['schemas']['DecisionEvidence'][]; talent: string }>()
const resumeId = (scope: string) => scope.split('/')[0] ?? ''
</script>
<template>
  <div
    v-for="ref in refs"
    :key="[ref.passageId || ref.sourceRef, ref.clauseStart, ref.clauseEnd].join('/')"
    class="proof"
  >
    <RecordLink
      v-if="/^\d+$/.test(resumeId(ref.scopeKey))"
      :to="{
        name: 'resumes',
        query: {
          id: resumeId(ref.scopeKey),
          fromTalent: talent,
          proof: [ref.revision, ref.sourceRef].join('/'),
        },
      }"
      >{{ sections[ref.section] || '查看来源' }} · 第 {{ ref.revision }} 版</RecordLink
    >
    <span>{{ ref.excerpt || '已核对结构化来源，点击查看简历。' }}</span>
  </div>
</template>
<style scoped>
.proof {
  border-left: 2px solid var(--rule);
  padding-left: 9px;
  color: var(--quiet);
  font-size: var(--font-size-meta);
  overflow-wrap: anywhere;
  margin: 5px 0;
}
a {
  margin-right: 8px;
}
</style>
