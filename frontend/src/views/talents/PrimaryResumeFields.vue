<script setup lang="ts">
import { computed, inject } from 'vue'
import type { ResumeProfile } from '../../api/resumes'
import ResumeFieldValue from '../resumes/ResumeFieldValue.vue'
import ResumeInlineValue from '../resumes/ResumeInlineValue.vue'
import type { ResumeReadField } from '../resumes/resumePresentation'
import { resumeInlineEdit } from '../resumes/resumeInlineEdit'

const props = defineProps<{
  section: keyof ResumeProfile
  index: number
  fields: ResumeReadField[]
  label?: string
}>()
const edit = inject(resumeInlineEdit, undefined)
const editing = computed(() => edit?.sections.value.includes(props.section))
const visible = computed(() =>
  editing.value ? props.fields : props.fields.filter(field => field.value && !field.mapping),
)
</script>

<template>
  <div v-if="visible.length" class="primary-fields" :class="{ 'archive-field-area': editing }">
    <strong v-if="label" class="record-label">{{ label }}</strong>
    <dl class="read-record" :class="{ 'archive-field-grid archive-edit-grid': editing }">
      <div
        v-for="field in visible"
        :key="field.key"
        class="read-field"
        :class="{ 'read-long': field.long }"
        :data-field-key="field.key"
      >
        <dt>{{ field.label }}</dt>
        <dd>
          <ResumeInlineValue :section="section" :index="index" :field-key="field.key" block>
            <ResumeFieldValue :field="field.value ? field : undefined" fallback="未填写" />
          </ResumeInlineValue>
        </dd>
      </div>
    </dl>
  </div>
</template>

<style scoped src="../../styles/archive-record-fields.css"></style>
<style scoped>
.primary-fields {
  min-inline-size: 0;
  grid-column: 1 / -1;
}
.record-label {
  color: var(--quiet);
  font-size: var(--font-size-meta);
}
.primary-fields:has(.record-label) {
  display: flex;
  flex-wrap: wrap;
  align-items: baseline;
  gap: 6px 14px;
  padding-block-start: 5px;
}
.primary-fields:has(.record-label) .read-record {
  display: flex;
  flex-wrap: wrap;
  gap: 4px 14px;
}
.primary-fields:has(.record-label) .read-field {
  grid-template-columns: auto minmax(0, 1fr);
}
</style>
