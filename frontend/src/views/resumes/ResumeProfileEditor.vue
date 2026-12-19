<script setup lang="ts">
import { computed } from 'vue'
import type { ResumeDetail, ResumeProfile } from '../../api/resumes'
import ResumeReadProfile from './ResumeReadProfile.vue'
import { readResumeSections } from './resumeProfileFields'

const props = defineProps<{
  modelValue: ResumeProfile
  showAllSections?: boolean
  includeArchiveFields?: boolean
  startAddingTag?: boolean
  skillEvidenceCount?: number
  regionPaths?: Record<string, string>
  dictionaryLabels?: ResumeDetail['dictionaryLabels']
  unmatchedFields?: ReadonlySet<string>
  applicationHeaderIntentIndexes?: number[]
  educationWorkIndexes?: number[]
  languageProofs?: ResumeDetail['originalDisclosures']
}>()
const populated = computed(() => readResumeSections(props.modelValue, props))
</script>

<template>
  <ResumeReadProfile
    :sections="populated"
    :directory="showAllSections"
    :all-fields="includeArchiveFields"
    :start-adding-tag="startAddingTag"
    :skill-evidence-count="skillEvidenceCount"
    :language-proofs="languageProofs"
  >
    <template v-if="$slots.identity" #identity><slot name="identity" /></template>
    <template v-if="$slots['chapter-action']" #chapter-action="{ chapter }"
      ><slot name="chapter-action" :chapter="chapter"
    /></template>
    <template v-if="$slots['chapter-footer']" #chapter-footer="{ chapter }"
      ><slot name="chapter-footer" :chapter="chapter"
    /></template>
  </ResumeReadProfile>
</template>
