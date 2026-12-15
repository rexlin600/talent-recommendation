<script setup lang="ts">
import { computed } from 'vue'
import type { ResumeProfile } from '../../api/resumes'
import ResumeRegionControl from './ResumeRegionControl.vue'
import ResumeSearchSelect from './ResumeSearchSelect.vue'
import {
  editableText,
  fieldInput,
  resumeFieldOptions,
  updateResumeField,
  visibleValue,
  type ResumeEntry,
  type ResumeField,
} from './resumeProfileFields'

defineOptions({ inheritAttrs: false })
const props = defineProps<{
  profile: ResumeProfile
  entry: ResumeEntry
  field: ResumeField
  masked?: boolean
}>()
const options = computed(() => resumeFieldOptions(props.profile, props.field))
const selection = computed(() => fieldInput(props.entry, props.field))
const legacyNotice = computed(
  () =>
    props.field.key === 'noticePeriodDays' &&
    visibleValue(selection.value) &&
    !options.value.some(([value]) => value === selection.value),
)
function update(event: Event) {
  updateResumeField(props.profile, props.entry, props.field, (event.target as HTMLInputElement).value)
}
</script>

<template>
  <ResumeRegionControl
    v-if="field.kind === 'region'"
    v-bind="$attrs"
    :profile="profile"
    :entry="entry"
    :field="field"
  />
  <ResumeSearchSelect
    v-else-if="field.search"
    v-bind="$attrs"
    :profile="profile"
    :entry="entry"
    :field="field"
  />
  <select
    v-else-if="field.kind === 'select' || field.kind === 'association'"
    class="resume-field-control"
    v-bind="$attrs"
    :aria-label="field.label"
    :value="String(selection ?? '')"
    :required="field.required"
    @change="update"
  >
    <option v-if="!field.required" value="">{{ field.kind === 'association' ? '未关联' : '未披露' }}</option>
    <option v-if="legacyNotice" :value="String(selection)">{{ selection }} 天（原有记录）</option>
    <option v-for="[value, label] in options" :key="String(value)" :value="String(value)">{{ label }}</option>
  </select>
  <textarea
    v-else-if="field.kind === 'textarea'"
    class="resume-field-control"
    v-bind="$attrs"
    :aria-label="field.label"
    rows="4"
    :value="String(entry[field.key] ?? '')"
    :maxlength="field.maxLength"
    @input="update"
  />
  <input
    v-else
    class="resume-field-control"
    v-bind="$attrs"
    :aria-label="field.label"
    :autocomplete="field.key === 'value' ? 'off' : undefined"
    :type="masked ? 'password' : field.kind === 'date' ? 'date' : field.kind === 'number' ? 'number' : 'text'"
    :inputmode="field.kind === 'decimal' ? 'decimal' : undefined"
    :value="editableText(entry, field)"
    :min="field.min"
    :max="field.max"
    :placeholder="field.placeholder"
    :maxlength="field.maxLength"
    :required="field.required"
    :pattern="field.pattern"
    @input="update"
  />
</template>

<style scoped>
.resume-field-control {
  box-sizing: border-box;
  inline-size: 100%;
}
textarea.resume-field-control {
  display: block;
  line-height: var(--line-height-body);
}
.resume-field-control:user-invalid {
  border-color: var(--candidate-red);
}
</style>
