<script setup lang="ts">
import { computed, inject } from 'vue'
import type { ResumeProfile } from '../../api/resumes'
import ResumeFieldControl from './ResumeFieldControl.vue'
import { resumeInlineEdit } from './resumeInlineEdit'
import { editableResumeFields, resumeEntry, resumeFieldVisible } from './resumeProfileFields'

const props = defineProps<{
  section: keyof ResumeProfile
  index?: number
  fieldKey: string
  block?: boolean
  masked?: boolean
}>()
const edit = inject(resumeInlineEdit, undefined)
const spec = computed(() =>
  editableResumeFields(props.section, edit?.experienceFacts).find(field => field.key === props.fieldKey),
)
const entry = computed(() =>
  props.index !== -1 && edit?.sections.value.includes(props.section)
    ? resumeEntry(edit.draft.value, props.section, props.index)
    : undefined,
)
const inlineField = computed(() => props.section + '.' + (props.index ?? 0) + '.' + props.fieldKey)
</script>

<template>
  <component
    :is="block ? 'div' : 'span'"
    v-if="edit && entry && spec && resumeFieldVisible(entry, spec)"
    class="resume-inline-control"
    :class="{ 'resume-inline-block': block }"
  >
    <ResumeFieldControl
      :profile="edit.draft.value"
      :entry="entry"
      :field="spec"
      :masked="masked"
      :form="edit.formId"
      :disabled="edit.busy.value"
      :data-inline-field="inlineField"
    />
  </component>
  <span v-else-if="entry && spec" class="resume-inline-unavailable">不适用</span>
  <slot v-else />
</template>

<style scoped>
.resume-inline-control {
  display: inline-block;
  inline-size: min(100%, 13rem);
  min-inline-size: 0;
  vertical-align: middle;
}
.resume-inline-block {
  display: block;
  inline-size: 100%;
}
.resume-inline-unavailable {
  display: flex;
  align-items: center;
  min-block-size: var(--control-height);
  padding: 4px 8px;
  border: 1px solid var(--soft-rule);
  border-radius: 6px;
  background: var(--desk);
  color: var(--quiet);
}
</style>
