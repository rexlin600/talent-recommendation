<script setup lang="ts">
import { Close, Plus } from '@element-plus/icons-vue'
import { computed, inject, nextTick, onMounted, useTemplateRef } from 'vue'
import ResumeFieldControl from './ResumeFieldControl.vue'
import { resumeInlineEdit } from './resumeInlineEdit'
import {
  appendResumeEntry,
  canAppendResumeEntry,
  editableResumeFields,
  entries,
  newResumeEntry,
  removeResumeEntry,
  resumeGroup,
  type ResumeEntry,
  type ResumeField,
} from './resumeProfileFields'
import { resumeTagFields, type ResumeTagSection } from './resumeTagFields'

const props = defineProps<{ sections: readonly ResumeTagSection[]; startAdding?: boolean }>()
const edit = inject(resumeInlineEdit)!
const editor = useTemplateRef<HTMLDivElement>('editor')
const addControl = useTemplateRef<HTMLElement>('addControl')
const available = computed(() =>
  props.sections.filter(section => canAppendResumeEntry(edit.draft.value, section)),
)
const keys = new WeakMap<ResumeEntry, number>()
let nextKey = 0

function rowKey(entry: ResumeEntry) {
  const existing = keys.get(entry)
  if (existing !== undefined) return existing
  const key = nextKey++
  keys.set(entry, key)
  return key
}

const rows = computed(() =>
  props.sections.flatMap(section => {
    const group = resumeGroup(section)
    const fieldKeys: readonly string[] = resumeTagFields[section]
    const fields = fieldKeys.map(key => group.fields.find(field => field.key === key)!)
    const extra = editableResumeFields(section).filter(field => !fieldKeys.includes(field.key))
    return entries(edit.draft.value, group).map((entry, index) => ({
      key: rowKey(entry),
      name: String(entry[fieldKeys[0]!] || group.title),
      section,
      index,
      entry,
      fields,
      extra,
    }))
  }),
)

function nameInput(key: number) {
  return editor.value?.querySelector<HTMLInputElement>(`[data-tag-row="${key}"] input`)
}

function add(section: ResumeTagSection) {
  if (edit.busy.value || !appendResumeEntry(edit.draft.value, section, newResumeEntry(section))) return
  const entry = entries(edit.draft.value, resumeGroup(section)).at(-1)
  if (entry) void nextTick(() => nameInput(rowKey(entry))?.focus())
}

function selectType(event: Event) {
  const control = event.target as HTMLSelectElement
  const section = available.value.find(item => item === control.value)
  control.value = ''
  if (section) add(section)
}

function remove(key: number) {
  if (edit.busy.value) return
  const index = rows.value.findIndex(row => row.key === key)
  const row = rows.value[index]
  if (!row) return
  const neighbor = rows.value[index + 1] ?? rows.value[index - 1]
  removeResumeEntry(edit.draft.value, row.section, row.index)
  void nextTick(() => (neighbor ? nameInput(neighbor.key) : addControl.value)?.focus())
}

function unavailable(entry: ResumeEntry, field: ResumeField) {
  return field.key === 'validUntil' && entry.perpetual === 1
}

onMounted(() => {
  if (!props.startAdding) return
  if (available.value.length === 1) add(available.value[0]!)
  else addControl.value?.focus()
})
</script>

<template>
  <div ref="editor" class="resume-tag-editor">
    <div
      v-for="row in rows"
      :key="row.key"
      :data-tag-row="row.key"
      class="tag-edit-row"
      role="group"
      :aria-label="row.name"
    >
      <div class="tag-edit-content">
        <div class="tag-edit-fields tag-primary-fields">
          <label v-for="field in row.fields" :key="field.key" class="tag-edit-field">
            <span>{{ field.label }}</span>
            <ResumeFieldControl
              :profile="edit.draft.value"
              :entry="row.entry"
              :field="field"
              :form="edit.formId"
              :data-inline-field="`${row.section}.${row.index}.${field.key}`"
              :disabled="edit.busy.value || unavailable(row.entry, field)"
            />
          </label>
        </div>
        <div v-if="row.extra.length" class="tag-edit-extra tag-edit-fields">
          <label v-for="field in row.extra" :key="field.key" class="tag-edit-field">
            <span>{{ field.label }}</span>
            <ResumeFieldControl
              :profile="edit.draft.value"
              :entry="row.entry"
              :field="field"
              :form="edit.formId"
              :data-inline-field="`${row.section}.${row.index}.${field.key}`"
              :disabled="edit.busy.value"
            />
          </label>
        </div>
      </div>
      <button
        type="button"
        class="tag-remove"
        :aria-label="`删除 ${row.name}`"
        :title="`删除 ${row.name}`"
        :disabled="edit.busy.value"
        @click="remove(row.key)"
      >
        <Close aria-hidden="true" />
      </button>
    </div>
    <label v-if="available.length > 1" class="tag-add-type">
      <Plus aria-hidden="true" />
      <select ref="addControl" aria-label="新增标签类型" :disabled="edit.busy.value" @change="selectType">
        <option value="" disabled selected>选择新增类型</option>
        <option v-for="section in available" :key="section" :value="section">
          {{ resumeGroup(section).title }}
        </option>
      </select>
    </label>
    <button
      v-else-if="available.length"
      ref="addControl"
      type="button"
      class="register-button tag-add"
      :disabled="edit.busy.value"
      @click="add(available[0]!)"
    >
      <Plus aria-hidden="true" />{{
        sections.length === 1 ? '新增标签' : '新增' + resumeGroup(available[0]!).title
      }}
    </button>
  </div>
</template>

<style scoped>
.resume-tag-editor {
  container: tag-editor / inline-size;
  display: grid;
  gap: 8px;
  min-inline-size: 0;
}
.tag-edit-row {
  display: grid;
  grid-template-columns: minmax(0, 1fr) auto;
  align-items: start;
  gap: 8px;
  padding-block: 3px 9px;
  border-bottom: 1px solid var(--soft-rule);
}
.tag-edit-fields {
  display: grid;
  grid-template-columns: repeat(3, minmax(0, 1fr));
  gap: 6px 10px;
}
.tag-primary-fields {
  grid-template-columns: minmax(0, 2fr) minmax(0, 1fr) minmax(0, 1fr);
}
.tag-edit-field {
  display: grid;
  align-content: start;
  gap: 3px;
  min-inline-size: 0;
}
.tag-edit-field > span {
  color: var(--quiet);
  font-size: var(--font-size-meta);
  font-weight: var(--font-weight-medium);
}
.tag-edit-extra {
  margin-block-start: 5px;
}
.tag-remove {
  display: grid;
  place-items: center;
  inline-size: var(--control-height);
  block-size: var(--control-height);
  margin-block-start: 18px;
  padding: 0;
  border: 0;
  border-radius: 5px;
  background: transparent;
  color: var(--quiet);
}
.tag-remove:not(:disabled):is(:hover, :focus-visible) {
  border-color: color-mix(in srgb, var(--candidate-red) 24%, var(--paper));
  color: var(--candidate-red);
  background: color-mix(in srgb, var(--candidate-red) 8%, var(--paper));
}
.tag-remove svg,
.tag-add svg,
.tag-add-type svg {
  inline-size: 15px;
  block-size: 15px;
}
.tag-add,
.tag-add-type {
  justify-self: start;
  color: var(--accent);
}
.tag-add-type {
  display: flex;
  align-items: center;
  gap: 6px;
}
.tag-add-type select {
  color: var(--accent);
}
@container tag-editor (width < 475px) {
  .tag-edit-fields {
    grid-template-columns: repeat(2, minmax(0, 1fr));
  }
  .tag-primary-fields > :first-child {
    grid-column: 1 / -1;
  }
}
@container tag-editor (width < 285px) {
  .tag-edit-fields {
    grid-template-columns: minmax(0, 1fr);
  }
}
</style>
