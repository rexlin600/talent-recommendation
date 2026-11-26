<script setup lang="ts">
import { computed } from 'vue'
import type { Profile } from '../../domain/recruitment'

const props = defineProps<{
  profile: Pick<Profile, 'gender' | 'age' | 'city' | 'degree' | 'school'>
  inline?: boolean
}>()

const genderValue = computed(() => props.profile.gender.trim())
const ageValue = computed(() => props.profile.age.trim())
const ageLabel = computed(() => {
  if (!ageValue.value) return props.inline ? '待确认' : '年龄待确认'
  return ageValue.value + (props.inline ? ' 岁' : '岁')
})
const gender = computed(() => {
  const value = genderValue.value
  if (/^女(性)?$/.test(value)) return 'female'
  if (/^男(性)?$/.test(value)) return 'male'
  return 'unspecified'
})
const level = computed(() => {
  const value = props.profile.degree
  if (/博士/.test(value)) return 'doctor'
  if (/硕士/.test(value)) return 'master'
  if (/本科|学士/.test(value)) return 'bachelor'
  if (/大专|专科/.test(value)) return 'college'
  return 'other'
})
</script>

<template>
  <div class="profile-metadata" :class="inline ? 'profile-metadata-inline' : 'profile-metadata-list'">
    <div class="profile-metadata-group">
      <span class="profile-demographic">
        <span :class="inline ? 'profile-demographic-label' : 'sr-only'">性别</span>
        <span :data-gender="gender" :title="genderValue || '未声明'">
          <svg v-if="gender === 'female'" class="profile-gender-icon" viewBox="0 0 24 24" aria-hidden="true">
            <circle cx="12" cy="8" r="5" /><path d="M12 13v8m-3.5-3.5h7" />
          </svg>
          <svg v-else-if="gender === 'male'" class="profile-gender-icon" viewBox="0 0 24 24" aria-hidden="true">
            <circle cx="9" cy="15" r="5" /><path d="m12.5 11.5 6-6M14 5h5v5" />
          </svg>
          <svg v-else-if="!inline" class="profile-gender-icon" viewBox="0 0 24 24" aria-hidden="true">
            <circle cx="12" cy="12" r="8" /><path d="M10 9a2 2 0 1 1 3 1.7c-.7.4-1 1-1 1.8M12 16h.01" />
          </svg>
          <span class="profile-metadata-value">{{ genderValue || '未声明' }}</span>
        </span>
      </span>
      <span class="profile-demographic" :title="ageLabel">
        <span v-if="inline || ageValue" :class="inline ? 'profile-demographic-label' : 'sr-only'">年龄</span>
        <span class="profile-metadata-value">{{ ageLabel }}</span>
      </span>
      <span v-if="profile.city || !inline" class="profile-metadata-value" :class="{ 'profile-city': profile.city }"
        :title="profile.city || '城市待确认'">{{ profile.city || '城市待确认' }}</span>
    </div>
    <div v-if="profile.degree || profile.school || !inline" class="profile-metadata-group">
      <span v-if="profile.degree || !inline" class="profile-metadata-value" :data-degree="profile.degree ? level : undefined"
        :title="profile.degree || '学历待确认'">{{ profile.degree || '学历待确认' }}</span>
      <span v-if="profile.school || !inline" class="profile-metadata-value" :title="profile.school || '院校待确认'">
        {{ profile.school || '院校待确认' }}
      </span>
    </div>
  </div>
</template>
