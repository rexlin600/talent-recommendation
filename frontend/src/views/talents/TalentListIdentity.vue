<script setup lang="ts">
import { computed } from 'vue'
import type { TalentSummary } from '../../api/talents'
import ProfileAvatar from '../../components/management/ProfileAvatar.vue'
import { blankProfile } from '../../domain/recruitment'
import { resumeEducationLabel } from '../resumes/resumePresentation'

const props = defineProps<{ row: TalentSummary }>()
const profile = computed(() => {
  const row = props.row
  return {
    ...blankProfile(),
    name: row.name?.trim() || '',
    degree: resumeEducationLabel(row.educationLevel) || row.degree || '',
    school: row.school || '',
    role: row.position || '',
    company: row.company || '',
    city: row.currentLocation || '',
  }
})
</script>

<template>
  <div class="person-cell talent-identity">
    <ProfileAvatar :profile="profile" fallback-label="姓名未记录" known-only />
    <div class="cell-block">
      <RouterLink class="text-button record-name" :to="{ name: 'talents', query: { id: row.id } }">
        {{ profile.name || '姓名未记录' }}
      </RouterLink>
      <p class="talent-identity-meta"><span>#{{ row.id }}</span><span v-if="row.workStartYear">{{ row.workStartYear }} 年入行</span></p>
      <p v-if="profile.degree || profile.school" class="talent-education" aria-label="学历、毕业院校">
        <strong v-if="profile.degree" :title="row.degree || undefined">{{ profile.degree }}</strong>
        <span v-if="profile.school" :title="profile.school">{{ profile.school }}</span>
      </p>
    </div>
  </div>
</template>

<style scoped>
.talent-identity :deep(.profile-avatar-trigger.record-avatar) {
  width: 50px;
  height: 50px;
  align-self: center;
  font-size: var(--font-size-title);
  font-weight: var(--font-weight-regular);
}
.talent-identity .cell-block { gap: 3px; }
.talent-identity-meta, .talent-education {
  display: flex;
  flex-wrap: wrap;
  gap: 2px 5px;
  align-items: baseline;
  min-width: 0;
  margin: 0;
}
.talent-identity-meta { color: var(--quiet); font-size: var(--font-size-caption); font-variant-numeric: tabular-nums; }
.talent-education { color: var(--candidate-purple); font-size: var(--font-size-body); }
.talent-education strong { font-weight: var(--font-weight-strong); }
</style>
