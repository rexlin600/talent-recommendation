<script setup lang="ts">
import { inject, ref, type Ref } from 'vue'
import RecordLink from '../../components/management/RecordLink.vue'
import type { ProfileEvidence, TalentDetail } from '../../api/talents'
import { sourceTypeLabels } from './sourceRegister'

defineProps<{
  evidence: (ProfileEvidence & { location?: string | null })[]
  detail: TalentDetail
}>()
const sourceNames = inject<Ref<Record<string, string | null>>>('talentEvidenceSources', ref({}))
function hasSource(id: string) {
  return Object.hasOwn(sourceNames.value, id)
}
</script>

<template>
  <ol class="portrait-evidence">
    <li v-for="(ref, index) in evidence" :key="index">
      <q>{{ ref.snippet }}</q>
      <small>
        <RecordLink
          v-if="hasSource(ref.resumeId)"
          :to="{ name: 'resumes', query: { id: ref.resumeId, fromTalent: detail.id } }"
        >
          {{ sourceNames[ref.resumeId] || '简历 #' + ref.resumeId }}
        </RecordLink>
        <span v-else>简历 #{{ ref.resumeId }}</span>
        · 修订 {{ ref.revision }} · {{ sourceTypeLabels[ref.sourceType] }} #{{ ref.recordId }}
        <template v-if="ref.location"> · {{ ref.location }}</template>
        <template v-if="ref.supplementId"> · 补充采纳 #{{ ref.supplementId }}</template>
        <template v-if="ref.confidence != null">
          · 原文支持度 {{ Number((ref.confidence * 100).toFixed(1)) }}%</template
        >
      </small>
    </li>
  </ol>
</template>

<style scoped>
.portrait-evidence {
  list-style: none;
  padding: 0;
  margin: 7px 0 2px;
  display: grid;
  gap: 7px;
}
.portrait-evidence li {
  display: grid;
  gap: 3px;
  border-inline-start: 2px solid var(--rule);
  padding-inline-start: 9px;
  overflow-wrap: anywhere;
}
q {
  white-space: pre-line;
}
small {
  color: var(--quiet);
  font-size: var(--font-size-caption);
}
a {
  color: var(--accent);
  text-underline-offset: 2px;
}
</style>
