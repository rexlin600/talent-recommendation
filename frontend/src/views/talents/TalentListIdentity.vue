<script setup lang="ts">
import { computed } from 'vue'
import type { TalentSummary } from '../../api/talents'
import ProfileAvatar from '../../components/management/ProfileAvatar.vue'
import { blankProfile } from '../../domain/recruitment'
import { resumeEducationLabel, resumeGenderLabel, resumeLocationLabel } from '../resumes/resumePresentation'

const props = defineProps<{ row: TalentSummary }>()
const profile = computed(() => {
  const row = props.row
  return {
    ...blankProfile(),
    name: row.name?.trim() || '',
    degree: row.degree || resumeEducationLabel(row.educationLevel),
    school: row.school || '', role: row.position || '', company: row.company || '',
    city: resumeLocationLabel(row.currentLocation) || '',
  }
})
const years = computed(() => props.row.profileState === 2 && props.row.profileVersion && props.row.totalWorkYears != null
  ? props.row.totalWorkYears + ' 年工作经验' : '')
const gender = computed(() => props.row.genderCode === 1 || props.row.genderCode === 2 ? resumeGenderLabel(props.row.genderCode) : '')
const palette = computed(() => Number(props.row.id.slice(-2)) % 4)
</script>

<template>
  <div class="person-cell talent-identity" :data-palette="palette">
    <ProfileAvatar :profile="profile" fallback-label="姓名未记录" known-only />
    <div class="talent-id-body">
      <div class="talent-name-line">
        <RouterLink class="text-button record-name" :to="{ name: 'talents', query: { id: row.id } }">
          {{ profile.name || '姓名未记录' }}
        </RouterLink>
      </div>
      <p v-if="gender || years || profile.city" class="talent-meta">
        <span v-if="gender">{{ gender }}</span><span v-if="years">{{ years }}</span><span v-if="profile.city" :title="'所在地 ' + profile.city">{{ profile.city }}</span>
      </p>
      <p v-if="profile.degree || profile.school" class="talent-education">
        <span v-if="profile.degree" class="degree">{{ profile.degree }}</span><span v-if="profile.school">{{ profile.school }}</span>
      </p>
    </div>
  </div>
</template>

<style scoped>
.talent-identity { --portrait-color: var(--candidate-teal); align-items: flex-start; gap: 10px; }
.talent-identity[data-palette='1'] { --portrait-color: var(--candidate-blue); }
.talent-identity[data-palette='2'] { --portrait-color: var(--candidate-purple); }
.talent-identity[data-palette='3'] { --portrait-color: var(--candidate-orange); }
.talent-identity :deep(.profile-avatar-trigger.record-avatar) {
  width: 42px; height: 46px; flex: 0 0 42px; border-radius: 10px 10px 10px 3px;
  background: color-mix(in srgb, var(--portrait-color) 11%, var(--paper));
  border: 1px solid color-mix(in srgb, var(--portrait-color) 23%, var(--paper)); color: var(--portrait-color);
  font-size: var(--font-size-title); font-weight: var(--font-weight-semibold);
}
.talent-id-body { display: grid; gap: 4px; min-width: 0; }
.talent-name-line { display: flex; align-items: baseline; gap: 3px 7px; flex-wrap: wrap; }
.talent-meta, .talent-education { display: flex; flex-wrap: wrap; align-items: baseline; gap: 3px 7px; margin: 0; overflow-wrap: anywhere; }
.talent-meta { color: var(--quiet); font-size: var(--font-size-meta); }
.talent-education { font-size: var(--font-size-meta); color: var(--ink); }
.talent-education .degree { padding: 1px 5px; border-radius: 3px; background: color-mix(in srgb, var(--candidate-purple) 7%, var(--paper)); color: var(--candidate-purple); font-weight: var(--font-weight-semibold); }
@media (max-width: 880px) {
  .talent-identity { gap: 7px; }
  .talent-identity :deep(.profile-avatar-trigger.record-avatar) { width: 32px; height: 36px; flex-basis: 32px; }
}
</style>
