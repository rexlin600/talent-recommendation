<script setup lang="ts">
import { Plus } from '@element-plus/icons-vue'
import { ref, useId, watch } from 'vue'
import { credentialEntries, encodeProficiencyEntries, proficiencyOptions, type ProficiencyKind } from '../../domain/profile-details'

const props = defineProps<{ kind: ProficiencyKind }>()
const value = defineModel<string>({ required: true })
const levelListId = useId()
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
  <fieldset class="credential-editor" @input="update">
    <legend>{{ kind === 'skills' ? '技能' : '工具' }}</legend>
    <div v-for="(row, index) in rows" :key="row.id" class="credential-editor-row">
      <label class="form-field">
        <span>{{ kind === 'skills' ? '技能名称' : '工具名称' }}</span>
        <input v-model="row.name" :required="Boolean(row.badge.trim() || row.notes.length)">
      </label>
      <label class="form-field">
        <span>熟练度</span>
        <input v-model="row.badge" :list="levelListId" placeholder="待判断">
      </label>
      <button type="button" class="text-button credential-remove" :aria-label="'移除第 ' + (index + 1) + ' 项'" @click="remove(row.id)">移除</button>
    </div>
    <datalist :id="levelListId"><option v-for="level in proficiencyOptions" :key="level" :value="level" /></datalist>
    <button type="button" class="register-button" @click="add"><Plus aria-hidden="true" />{{ kind === 'skills' ? '添加技能' : '添加工具' }}</button>
  </fieldset>
</template>
