<script setup lang="ts">
import { computed, inject } from 'vue'
import type { TalentDetail, TalentPortrait } from '../../api/talents'
import { resumeInlineEdit } from '../resumes/resumeInlineEdit'
import ResumeIntentTable from '../resumes/ResumeIntentTable.vue'
import type { ResumeReadRow } from '../resumes/resumePresentation'
import { talentIntentRows } from './talentIntents'
import PrimaryResumeFields from './PrimaryResumeFields.vue'

const props = defineProps<{
  detail: TalentDetail
  portrait?: TalentPortrait
  rows?: ResumeReadRow[]
  sourceRows?: ResumeReadRow[]
}>()
const intents = computed(() => props.rows ?? talentIntentRows(props.detail, props.portrait))
const inlineKeys = new Set([
  'expectedCity',
  'salaryText',
  'noticePeriodDays',
  'expectedIndustry',
  'expectedTitle',
])
const edit = inject(resumeInlineEdit, undefined)
const editing = computed(() => edit?.sections.value.includes('intents'))
const unmatched = computed(() =>
  (props.sourceRows ?? []).filter(
    row =>
      row.recordIndex !== undefined && !intents.value.some(intent => intent.recordIndex === row.recordIndex),
  ),
)
</script>

<template>
  <ResumeIntentTable v-if="intents.length" :rows="intents">
    <template #record-extra="{ recordIndex }">
      <PrimaryResumeFields
        v-if="editing && recordIndex !== undefined"
        section="intents"
        :index="recordIndex"
        :fields="
          sourceRows
            ?.find(row => row.recordIndex === recordIndex)
            ?.fields.filter(field => !inlineKeys.has(field.key)) ?? []
        "
      />
    </template>
  </ResumeIntentTable>
  <p v-else class="portrait-empty">暂未填写求职意向</p>
  <PrimaryResumeFields
    v-for="row in unmatched"
    :key="row.recordIndex"
    section="intents"
    :index="row.recordIndex!"
    :fields="row.fields"
  />
</template>
