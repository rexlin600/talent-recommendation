<script setup lang="ts">
import { computed } from 'vue'
import type { RegionOption } from '../../api/regions'
import type { ResumeProfile } from '../../api/resumes'
import RegionPicker from '../../components/management/RegionPicker.vue'
import { editableText, updateResumeField, type ResumeEntry, type ResumeField } from './resumeProfileFields'

const props = defineProps<{
  profile: ResumeProfile
  entry: ResumeEntry
  field: ResumeField
  disabled?: boolean
}>()
const code = computed(() =>
  props.field.regionCodeKey ? String(props.entry[props.field.regionCodeKey] ?? '') : '',
)

function setRegion(path: RegionOption[], enteredName?: string) {
  updateResumeField(
    props.profile,
    props.entry,
    props.field,
    enteredName ?? path.map(region => region.name).join('/'),
  )
  if (props.field.regionCodeKey) props.entry[props.field.regionCodeKey] = path.at(-1)?.code ?? null
}
</script>

<template>
  <RegionPicker
    :label="field.label"
    :value="editableText(entry, field)"
    :code="code"
    :disabled="disabled"
    @change="setRegion"
  />
</template>
