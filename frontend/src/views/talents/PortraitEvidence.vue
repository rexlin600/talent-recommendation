<script setup lang="ts">
import type { ProfileDimension } from '../../api/talents'

type Evidence = ProfileDimension['items'][number]['evidence'][number]
defineProps<{ evidence: Evidence[] }>()

const labels: Record<Evidence['sourceType'], string> = {
  resume_work_experience: '任职', resume_project_experience: '项目', resume_basic: '基本资料',
  resume_skill: '技能', resume_language: '语言', resume_award: '荣誉', resume_certificate: '证书',
  resume_education: '教育', resume_intent: '意向', resume_self_evaluation: '自评',
}
</script>

<template>
  <ul class="source-quotes">
    <li v-for="ref in evidence" :key="[ref.resumeId, ref.sourceType, ref.recordId, ref.snippet].join(':')">
      <blockquote>{{ ref.snippet }}</blockquote>
      <div>
        <RouterLink :to="{ name: 'resumes', query: { id: ref.resumeId } }">简历 #{{ ref.resumeId }}</RouterLink>
        <span>修订 {{ ref.revision }} · {{ labels[ref.sourceType] }} #{{ ref.recordId }}</span>
      </div>
    </li>
  </ul>
</template>

<style scoped>
.source-quotes { display: grid; gap: 8px; margin: 5px 0 0; padding: 0; list-style: none; }
.source-quotes li { padding: 5px 9px; border-inline-start: 2px solid var(--control-border); background: var(--desk); }
.source-quotes blockquote { margin: 0; white-space: pre-line; overflow-wrap: anywhere; color: var(--ink); font-size: var(--font-size-body); }
.source-quotes li div { display: flex; align-items: center; flex-wrap: wrap; gap: 3px 7px; margin-top: 4px; color: var(--quiet); font-size: var(--font-size-caption); }
.source-quotes a { color: var(--accent); text-decoration: underline; text-underline-offset: 2px; }
</style>
