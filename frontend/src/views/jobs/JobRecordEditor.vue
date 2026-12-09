<script setup lang="ts">
import type { JobRecordFields } from '../../api/jobs'
import JobInputField from './JobInputField.vue'
import type { JobField } from './jobProfileFields'

const props = defineProps<{
  row: JobRecordFields
  fields: JobField[]
  title?: string
  heading?: 'h5' | 'h6' | 'span'
  removeLabel: string
  contact?: boolean
}>()
defineEmits<{ remove: [] }>()

const contactChannels = [
  { key: 'phone', flag: 'hasPhone', label: '手机号' },
  { key: 'wechat', flag: 'hasWechat', label: '微信号' },
  { key: 'email', flag: 'hasEmail', label: '邮箱' },
] as const

function updateChannel(key: string, value: string) {
  if (value.trim()) props.row[key] = value
  else delete props.row[key]
}
</script>

<template>
  <div class="job-record-editor">
    <div class="detail-section-heading job-record-editor-heading">
      <component v-if="title" :is="heading ?? 'h5'" class="job-record-title">{{ title }}</component>
      <button type="button" class="text-button job-remove-row" :aria-label="removeLabel" @click="$emit('remove')">移除</button>
    </div>
    <div class="form-grid">
      <JobInputField v-for="field in fields" :key="field.key" v-model="row[field.key]" :field="field" />
    </div>
    <div v-if="contact" class="form-grid job-contact-fields">
      <div v-for="channel in contactChannels" :key="channel.key">
        <label class="form-field">
          <span>{{ channel.label }}</span>
          <input :value="typeof row[channel.key] === 'string' ? row[channel.key] as string : ''"
            autocomplete="off" maxlength="128" :placeholder="row[channel.flag] ? '已保存，留空保留' : '选填'"
            @input="updateChannel(channel.key, ($event.target as HTMLInputElement).value)">
        </label>
        <label v-if="row[channel.flag]" class="job-clear-channel">
          <input :checked="row[channel.key] === null" type="checkbox"
            @change="($event.target as HTMLInputElement).checked ? row[channel.key] = null : delete row[channel.key]">
          <span>清除已保存的{{ channel.label }}</span>
        </label>
      </div>
    </div>
    <slot />
  </div>
</template>

<style scoped>
.job-record-editor { min-inline-size: 0; padding: 8px 10px; border: 1px solid var(--soft-rule); border-radius: 6px; }
.job-record-editor-heading { align-items: center; margin-block-end: 5px; }
.job-record-title {
  margin: 0;
  color: var(--candidate-blue);
  font-size: var(--font-size-meta);
  font-weight: var(--font-weight-semibold);
}
.job-remove-row { margin-inline-start: auto; }
.job-contact-fields { margin-block-start: 10px; }
.job-clear-channel { display: flex; align-items: center; gap: 4px; margin-block-start: 4px; color: var(--quiet); }
</style>
