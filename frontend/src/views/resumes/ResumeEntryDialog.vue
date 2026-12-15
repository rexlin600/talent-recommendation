<script setup lang="ts">
import { computed, ref } from 'vue'
import type { ResumeProfile } from '../../api/resumes'
import DetailEntryDialog from '../../components/management/DetailEntryDialog.vue'
import ResumeFieldControl from './ResumeFieldControl.vue'
import {
  canAppendResumeEntry,
  editableResumeFields,
  hasResumeEntryContent,
  newResumeEntry,
  resumeFieldVisible,
  resumeGroup,
  type ResumeCollection,
  type ResumeEntry,
} from './resumeProfileFields'

const props = defineProps<{
  title: string
  sections: readonly ResumeCollection[]
  profile: ResumeProfile
  busy?: boolean
  error?: string
  blocked?: boolean
  opener?: HTMLElement
}>()
const emit = defineEmits<{ save: [section: ResumeCollection, entry: ResumeEntry]; cancel: [] }>()
const selected = ref(
  props.sections.find(section => canAppendResumeEntry(props.profile, section)) ?? props.sections[0]!,
)
const rows = ref(Object.fromEntries(props.sections.map(section => [section, newResumeEntry(section)])))
const entry = computed(() => rows.value[selected.value]!)
const fields = computed(() => {
  const available = editableResumeFields(selected.value)
  if (selected.value === 'skills') {
    const kind = resumeGroup('skills').fields.find(field => field.key === 'skillType')
    if (kind) return [kind, ...available]
  }
  return available
})
const localError = ref('')
function save() {
  if (!hasResumeEntryContent(selected.value, entry.value)) {
    localError.value = '请至少填写一项内容。'
    return
  }
  emit('save', selected.value, entry.value)
}
</script>

<template>
  <DetailEntryDialog
    :title="title"
    :busy="busy"
    :error="error || localError"
    :blocked="blocked"
    :opener="opener"
    @save="save"
    @cancel="emit('cancel')"
  >
    <label v-if="sections.length > 1" class="form-field">
      <span>类型</span>
      <select v-model="selected" @change="localError = ''">
        <option
          v-for="section in sections"
          :key="section"
          :value="section"
          :disabled="!canAppendResumeEntry(profile, section)"
        >
          {{ resumeGroup(section).title }}
        </option>
      </select>
    </label>
    <div class="form-grid" @input="localError = ''">
      <component
        :is="field.kind === 'region' || field.search ? 'div' : 'label'"
        v-for="field in fields.filter(field => resumeFieldVisible(entry, field))"
        :key="field.key"
        class="form-field"
        :class="{ 'full-field': field.kind === 'textarea' }"
      >
        <span>{{ field.label }}<span v-if="field.required" aria-hidden="true"> *</span></span>
        <ResumeFieldControl
          :profile="profile"
          :entry="entry"
          :field="field"
          :disabled="busy"
          @change="localError = ''"
        />
      </component>
    </div>
    <template #error-action><slot name="error-action" /></template>
  </DetailEntryDialog>
</template>
