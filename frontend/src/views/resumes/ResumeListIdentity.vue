<script setup lang="ts">
import { computed } from 'vue'
import type { ResumeItem } from '../../api/resumes'
import GenderSymbol from '../../components/management/GenderSymbol.vue'
import ProfileAvatar from '../../components/management/ProfileAvatar.vue'
import { blankProfile } from '../../domain/recruitment'
import {
  resumeEducationLabel,
  resumeGenderLabel,
  resumeLocationLabel,
  resumeWorkYears,
} from './resumePresentation'

const props = defineProps<{ row: ResumeItem }>()
const emit = defineEmits<{ open: [event: MouseEvent] }>()
const profile = computed(() => {
  const row = props.row
  const age = row.age
  return {
    ...blankProfile(),
    name: row.name?.trim() || '',
    gender: resumeGenderLabel(row.genderCode),
    age: age == null ? '' : String(age),
    city: resumeLocationLabel(row.currentLocation),
    degree: resumeEducationLabel(row.educationLevel),
    school: row.school?.trim() || '',
    role: row.position || '',
    company: row.company || '',
  }
})
const workDuration = computed(() =>
  resumeWorkYears(props.row.workDurationYears, props.row.workDurationMonths),
)
const fileName = computed(() => props.row.fileName?.trim())
const ageTitle = computed(() => {
  if (props.row.age != null) return `按出生日期计算：${props.row.age} 岁`
  return props.row.birthYear ? `年龄未记录，${props.row.birthYear} 年出生` : '年龄未记录'
})
</script>

<template>
  <div class="person-cell">
    <ProfileAvatar :profile="profile" :birth-year="row.birthYear" fallback-label="姓名未记录" known-only />
    <div class="cell-block">
      <div class="identity-name">
        <button
          class="text-button record-name"
          :class="{ 'missing-name': !profile.name }"
          type="button"
          @click="emit('open', $event)"
        >
          {{ profile.name || '姓名未记录' }}
        </button>
        <span v-if="row.identityConflict">待核实</span>
      </div>
      <div class="summary-line" role="group" aria-label="性别、年龄、工作年限">
        <span data-field="gender" :title="profile.gender || '性别未记录'"
          ><GenderSymbol :value="profile.gender" empty-label="性别 —"
        /></span>
        <span data-field="age" :title="ageTitle">{{ profile.age ? profile.age + '岁' : '年龄 —' }}</span>
        <span
          data-field="work-duration"
          :title="workDuration ? '工作年限 ' + workDuration : '工作年限未记录'"
          >{{ workDuration || '工作年限 —' }}</span
        >
      </div>
      <div class="summary-line" role="group" aria-label="学历、毕业院校">
        <span data-field="education" :class="{ 'known-degree': profile.degree }">{{
          profile.degree || '学历 —'
        }}</span>
        <span
          data-field="school"
          :class="{ 'known-school': profile.school }"
          :title="profile.school || '院校未记录'"
          >{{ profile.school || '院校 —' }}</span
        >
      </div>
      <small v-if="fileName" class="file-name" data-field="file-name">{{ fileName }}</small>
    </div>
  </div>
</template>

<style scoped>
.person-cell :deep(.profile-avatar-trigger.record-avatar) {
  align-self: center;
  color: var(--candidate-blue);
  background: color-mix(in srgb, var(--candidate-blue) 8%, var(--paper));
  border-color: color-mix(in srgb, var(--candidate-blue) 20%, var(--paper));
  font-size: var(--font-size-title);
  font-weight: var(--font-weight-regular);
}
.person-cell .cell-block {
  gap: 2px;
}
.identity-name {
  display: contents;
}
.identity-name:has(span) {
  display: flex;
  flex-wrap: wrap;
  align-items: baseline;
  gap: 0 6px;
}
.identity-name span {
  color: var(--candidate-orange);
  font-size: var(--font-size-record-note);
  font-weight: var(--font-weight-semibold);
}
.record-name.missing-name {
  font-weight: var(--font-weight-regular);
}
.summary-line {
  display: flex;
  align-items: baseline;
  gap: 0;
  max-width: 100%;
  min-width: 0;
  color: var(--quiet);
}
.summary-line > span {
  flex: 0 0 auto;
  white-space: nowrap;
}
.summary-line > span + span {
  margin-inline-start: 5px;
  border-inline-start: 1px solid var(--rule);
  padding-inline-start: 5px;
}
.summary-line > span:last-child {
  flex: 0 1 auto;
  min-width: 0;
  overflow: hidden;
  text-overflow: ellipsis;
}
.summary-line > span[data-field='work-duration'] {
  overflow: visible;
  white-space: normal;
  overflow-wrap: normal;
}
.summary-line :deep(.gender-symbol) {
  font-size: inherit;
  font-weight: var(--font-weight-regular);
}
.known-degree {
  padding: 1px 5px;
  border-radius: 4px;
  background: color-mix(in srgb, var(--candidate-purple) 10%, var(--paper));
  color: var(--candidate-purple);
  font-weight: var(--font-weight-strong);
}
.known-school {
  color: var(--candidate-purple);
}
.known-degree + .known-school {
  border-inline-start: 0;
  padding-inline-start: 0;
}
</style>
