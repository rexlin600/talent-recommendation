<script setup lang="ts">
import { computed } from 'vue'
import { Location, School } from '@element-plus/icons-vue'
import type { TalentSummary } from '../../api/talents'
import ProfileAvatar from '../../components/management/ProfileAvatar.vue'
import { blankProfile } from '../../domain/recruitment'
import { resumeEducationLabel, resumeLocationLabel } from '../resumes/resumePresentation'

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
const education = computed(() => [profile.value.degree, profile.value.school].filter(Boolean).join(' · '))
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
        <span class="talent-id" :title="'人才 ID ' + row.id">#{{ row.id }}</span>
      </div>
      <p v-if="profile.city || row.workStartYear" class="talent-identity-meta">
        <span v-if="profile.city"><Location aria-hidden="true" />{{ profile.city }}</span>
        <span v-if="row.workStartYear">{{ row.workStartYear }} 年入行</span>
      </p>
      <p v-if="education" class="talent-education" :title="education" aria-label="学历、毕业院校">
        <School aria-hidden="true" /><span>{{ education }}</span>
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
.talent-name-line, .talent-identity-meta { display: flex; align-items: baseline; gap: 3px 7px; flex-wrap: wrap; }
.talent-id { font-size: var(--font-size-caption); color: var(--quiet); font-variant-numeric: tabular-nums; overflow-wrap: anywhere; }
.talent-identity p { min-width: 0; margin: 0; }
.talent-identity-meta, .talent-education { color: var(--quiet); font-size: var(--font-size-meta); line-height: var(--line-height-body); }
.talent-identity-meta > span, .talent-education { display: inline-flex; align-items: baseline; gap: 4px; }
.talent-education { color: var(--candidate-purple); }
.talent-identity svg { flex: 0 0 12px; width: 12px; height: 12px; align-self: flex-start; margin-top: 1px; }
.talent-education > span { overflow-wrap: anywhere; }
</style>
