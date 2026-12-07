<script setup lang="ts">
import { computed, ref, watch } from 'vue'
import type { JobRecordFields } from '../../api/jobs'
import { fieldLabel, type JobField } from './jobProfileFields'

const props = defineProps<{ field: JobField }>()
const model = defineModel<JobRecordFields[string]>()
const listDraft = ref('')
function parseList(value: string) {
  const separator = props.field.list === 'category' ? /[/／＞>»→]/ : /[,，、；;\n]/
  const items = value.split(separator).map(item => item.trim()).filter(Boolean)
  return props.field.list === 'keywords' ? [...new Set(items)] : items
}
watch(() => [props.field, model.value] as const, ([field, value]) => {
  if (field.list && JSON.stringify(parseList(listDraft.value)) !== JSON.stringify(value ?? [])) {
    listDraft.value = fieldLabel(value, field)
  }
}, { immediate: true })
const controlValue = computed(() => {
  if (props.field.list) return listDraft.value
  if (model.value == null || typeof model.value === 'object') return ''
  if (props.field.options) return Number(model.value)
  if (props.field.input === 'datetime-local') return String(model.value).slice(0, 16)
  return typeof model.value === 'number' || typeof model.value === 'string' ? model.value : ''
})

function update(event: Event) {
  const control = event.target as HTMLInputElement
  if (props.field.list) {
    listDraft.value = control.value
    const items = parseList(control.value)
    model.value = items.length ? items : null
  } else if (!control.value.trim()) model.value = null
  else if (props.field.boolean) model.value = control.value === '1'
  else if (props.field.options || props.field.input === 'number') model.value = Number(control.value)
  else model.value = control.value
}
</script>

<template>
  <label class="form-field" :class="{ 'full-field': field.input === 'textarea' }">
    <span>{{ field.label }}<span v-if="field.required" aria-hidden="true"> *</span></span>
    <select v-if="field.options" :value="controlValue" :required="field.required" @change="update">
      <option value="">请选择</option>
      <option v-for="[value, label, disabled] in field.options" :key="value" :value="value" :disabled="disabled">{{ label }}</option>
    </select>
    <textarea v-else-if="field.input === 'textarea'" :value="controlValue" rows="3" :maxlength="field.length" @input="update" />
    <input v-else :value="controlValue" :type="field.input || 'text'" :required="field.required"
      :min="field.min" :max="field.max" :step="field.input === 'time' ? '1' : field.step" :maxlength="field.length" :placeholder="field.hint" @input="update">
  </label>
</template>
