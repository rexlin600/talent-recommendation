<script setup lang="ts">
import { computed } from 'vue'
import GenderSymbol from './GenderSymbol.vue'
import type { Profile } from '../../domain/recruitment'

const props = defineProps<{
  profile: Pick<Profile, 'gender' | 'age' | 'city' | 'degree' | 'school'> & Partial<Pick<Profile, 'name'>>
  inline?: boolean
  birthYear?: number | null
  knownOnly?: boolean
}>()

const genderValue = computed(() => props.profile.gender.trim())
const ageValue = computed(() => props.profile.age.trim())
const ageLabel = computed(() => {
  if (!ageValue.value) {
    return props.birthYear ? `${props.birthYear} 年出生` : props.inline ? '待确认' : '年龄待确认'
  }
  return ageValue.value + (props.inline ? ' 岁' : '岁')
})
const knownAge = computed(() => Boolean(ageValue.value || props.birthYear))
const showDemographics = computed(
  () => !props.knownOnly || genderValue.value || knownAge.value || props.profile.city,
)
const showEducation = computed(
  () => props.profile.degree || props.profile.school || (!props.knownOnly && !props.inline),
)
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
    <div v-if="showDemographics" class="profile-metadata-group">
      <span v-if="genderValue || !knownOnly" class="profile-demographic">
        <span :class="inline ? 'profile-demographic-label' : 'sr-only'">性别</span>
        <GenderSymbol :value="genderValue" />
      </span>
      <span v-if="knownAge || !knownOnly" class="profile-demographic" :title="ageLabel">
        <span
          v-if="(inline || ageValue) && (ageValue || !birthYear)"
          :class="inline ? 'profile-demographic-label' : 'sr-only'"
          >年龄</span
        >
        <span class="profile-metadata-value">{{ ageLabel }}</span>
      </span>
      <span
        v-if="profile.city || (!inline && !knownOnly)"
        class="profile-metadata-value"
        :class="{ 'profile-city': profile.city }"
        :title="profile.city || '城市待确认'"
        >{{ profile.city || '城市待确认' }}</span
      >
    </div>
    <div v-if="showEducation" class="profile-metadata-group">
      <span
        v-if="profile.degree || (!inline && !knownOnly)"
        class="profile-metadata-value"
        :data-degree="profile.degree ? level : undefined"
        :title="profile.degree || '学历待确认'"
        >{{ profile.degree || '学历待确认' }}</span
      >
      <span
        v-if="profile.school || (!inline && !knownOnly)"
        class="profile-metadata-value"
        :title="profile.school || '院校待确认'"
      >
        {{ profile.school || '院校待确认' }}
      </span>
    </div>
    <span v-if="!showDemographics && !showEducation && !profile.name?.trim()" class="profile-metadata-value"
      >暂无基本信息</span
    >
  </div>
</template>
