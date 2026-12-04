<script setup lang="ts">
import { computed } from 'vue'
import type { TalentDetail, TalentPortrait } from '../../api/talents'
import ResumeIntentTable from '../resumes/ResumeIntentTable.vue'
import type { ResumeReadRow } from '../resumes/resumePresentation'
import { talentIntentRows } from './talentIntents'

const props = defineProps<{ detail: TalentDetail; portrait?: TalentPortrait; rows?: ResumeReadRow[] }>()
const intents = computed(() => props.rows ?? talentIntentRows(props.detail, props.portrait))
</script>

<template>
  <ResumeIntentTable v-if="intents.length" :rows="intents" />
  <p v-else class="portrait-empty">暂未填写求职意向</p>
</template>
