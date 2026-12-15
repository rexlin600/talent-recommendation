<script setup lang="ts">
import { ArrowDown, Plus } from '@element-plus/icons-vue'
import { ElAutocomplete } from 'element-plus'
import 'element-plus/es/components/autocomplete/style/css'
import { computed, ref, useTemplateRef, watch } from 'vue'
import {
  credentialEntries,
  encodeProficiencyEntries,
  proficiencyOptions,
  type ProficiencyKind,
} from '../../domain/profile-details'

const props = defineProps<{ kind: ProficiencyKind }>()
const value = defineModel<string>({ required: true })
const editor = useTemplateRef<HTMLFieldSetElement>('editor')
const dialog = computed(() => editor.value?.closest('dialog') ?? undefined)
const levels = proficiencyOptions.map(value => ({ value }))

function suggestions(query: string) {
  // Reopen an existing level with all alternatives; keep bespoke values editable.
  return proficiencyOptions.includes(query)
    ? levels
    : levels.filter(item => item.value.includes(query.trim()))
}
let nextId = 0

function readRows() {
  return credentialEntries(value.value, props.kind).map(entry => ({ ...entry, id: nextId++ }))
}

const rows = ref(readRows())
let written = value.value
watch(value, next => {
  if (next !== written) rows.value = readRows()
})

function update() {
  written = encodeProficiencyEntries(rows.value)
  value.value = written
}

function add() {
  rows.value.push({ id: nextId++, name: '', badge: '', expiry: '', notes: [] })
}

function remove(id: number) {
  rows.value = rows.value.filter(row => row.id !== id)
  update()
}
</script>

<template>
  <fieldset ref="editor" class="credential-editor">
    <legend>{{ kind === 'skills' ? '技能' : '工具' }}</legend>
    <div v-for="(row, index) in rows" :key="row.id" class="credential-editor-row">
      <label class="form-field">
        <span>{{ kind === 'skills' ? '技能名称' : '工具名称' }}</span>
        <input v-model="row.name" :required="Boolean(row.badge.trim() || row.notes.length)" @input="update" />
      </label>
      <label class="form-field">
        <span>熟练度</span>
        <ElAutocomplete
          v-model="row.badge"
          :fetch-suggestions="suggestions"
          :debounce="0"
          placeholder="待判断"
          aria-label="熟练度"
          :show-arrow="false"
          popper-class="choice-suggestions"
          :append-to="dialog"
          :popper-options="{ strategy: 'fixed' }"
          @update:model-value="update"
        >
          <template #suffix><ArrowDown aria-hidden="true" /></template>
        </ElAutocomplete>
      </label>
      <button
        type="button"
        class="text-button credential-remove"
        :aria-label="'移除第 ' + (index + 1) + ' 项'"
        @click="remove(row.id)"
      >
        移除
      </button>
    </div>
    <button type="button" class="register-button" @click="add">
      <Plus aria-hidden="true" />{{ kind === 'skills' ? '添加技能' : '添加工具' }}
    </button>
  </fieldset>
</template>
