<script setup lang="ts">
import { Search } from '@element-plus/icons-vue'
import { ElInput, ElOption, ElSelect } from 'element-plus'
import 'element-plus/es/components/input/style/css'
import 'element-plus/es/components/select/style/css'
import type { FilterField } from './useRegister'

defineProps<{ field: FilterField; advanced?: boolean }>()
const value = defineModel<string>({ default: '' })
const emit = defineEmits<{ select: [] }>()
</script>

<template>
  <ElSelect
    v-if="field.options"
    v-model="value"
    class="filter-select"
    :aria-label="field.label"
    :aria-description="field.hint"
    :title="field.hint"
    :placeholder="advanced ? '不限' : field.placeholder || '全部'"
    popper-class="register-filter-popper"
    :show-arrow="false"
    :offset="4"
    :persistent="false"
    clearable
    value-on-clear=""
    @change="emit('select')"
  >
    <ElOption v-for="option in field.options" :key="option" :label="option" :value="option" />
  </ElSelect>
  <ElInput
    v-else
    v-model="value"
    :aria-label="field.label"
    :type="field.type === 'number' ? 'number' : 'text'"
    :inputmode="field.type === 'number' ? 'numeric' : undefined"
    :min="field.type === 'number' ? 0 : undefined"
    :prefix-icon="field.type === 'search' ? Search : undefined"
    :placeholder="field.placeholder || '请输入' + field.label"
    clearable
  />
</template>

<style scoped>
:deep(.el-input__inner[type='number']) {
  appearance: textfield;
}
:deep(.el-input__inner[type='number']::-webkit-inner-spin-button),
:deep(.el-input__inner[type='number']::-webkit-outer-spin-button) {
  -webkit-appearance: none;
}
</style>
