<script setup lang="ts">
import type { JobRecordFields } from '../../api/jobs'
import JobRegionField from './JobRegionField.vue'
import JobInputField from './JobInputField.vue'
import type { JobField } from './jobProfileFields'

const props = defineProps<{
  row: JobRecordFields
  fields: JobField[]
  contact?: boolean
}>()
const contactChannels = [
  { key: 'phone', label: '手机号' },
  { key: 'wechat', label: '微信号' },
  { key: 'email', label: '邮箱' },
] as const

function updateChannel(key: string, value: string) {
  if (value.trim()) props.row[key] = value
  else delete props.row[key]
}
</script>

<template>
  <div class="form-grid">
    <template v-for="field in fields" :key="field.key">
      <div v-if="field.key === 'workCity'" class="form-field full-field">
        <span>{{ field.label }}</span>
        <JobRegionField :row="row" />
      </div>
      <JobInputField v-else v-model="row[field.key]" :field="field" />
    </template>
    <template v-if="contact">
      <label v-for="channel in contactChannels" :key="channel.key" class="form-field">
        <span>{{ channel.label }}</span>
        <input
          :value="typeof row[channel.key] === 'string' ? (row[channel.key] as string) : ''"
          autocomplete="off"
          maxlength="128"
          placeholder="选填"
          @input="updateChannel(channel.key, ($event.target as HTMLInputElement).value)"
        />
      </label>
    </template>
  </div>
</template>
