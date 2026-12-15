<script setup lang="ts">
import { computed, ref } from 'vue'
import type { PortraitLabelChange, PortraitLabelField } from './portraitLabelFields'

const props = defineProps<{
  kind: string
  label?: string
  choices: PortraitLabelField[]
  changes: ReadonlyMap<string, PortraitLabelChange>
  formId: string
  disabled?: boolean
}>()
const emit = defineEmits<{ change: [value: PortraitLabelChange] }>()
const selected = ref('')
const field = computed(() =>
  props.choices.length === 1 ? props.choices[0] : props.choices.find(choice => choice.id === selected.value),
)
const initial = computed(() => props.label ?? field.value?.label ?? '')
const labelName = computed(() => (props.label ? props.kind + '标签 · ' + props.label : props.kind + '标签'))
const value = computed({
  get: () => (field.value && props.changes.get(field.value.id)?.value) ?? initial.value,
  set: value => {
    if (field.value) emit('change', { field: field.value, initial: initial.value, value })
  },
})
</script>

<template>
  <span class="portrait-label-editor">
    <strong v-if="!field && label">{{ label }}</strong>
    <select
      v-if="choices.length > 1"
      v-model="selected"
      :aria-label="labelName + '的来源经历'"
      :disabled="disabled"
      :title="field?.experience"
      data-label-control
    >
      <option value="">选择来源经历</option>
      <option v-for="choice in choices" :key="choice.id" :value="choice.id">{{ choice.experience }}</option>
    </select>
    <input
      v-if="field"
      :key="field.id"
      v-model="value"
      type="text"
      :form="formId"
      :maxlength="field.maxLength"
      :aria-label="labelName"
      :placeholder="kind + '名称'"
      :title="field.experience"
      :disabled="disabled"
      data-label-control
    />
  </span>
</template>

<style scoped>
.portrait-label-editor {
  display: inline-grid;
  flex: 1 1 auto;
  align-items: center;
  gap: 4px;
  min-inline-size: 0;
  max-inline-size: 100%;
}
.portrait-label-editor :is(input, select) {
  box-sizing: border-box;
  inline-size: min(100%, 16rem);
  min-inline-size: 0;
  min-block-size: var(--control-height);
  padding: 2px 6px;
  border: 1px solid var(--rule);
  border-radius: 4px;
  background: var(--paper);
  color: var(--ink);
  font: inherit;
}
.portrait-label-editor :is(input, select):focus-visible {
  outline: 2px solid var(--focus);
  outline-offset: -1px;
}
</style>
