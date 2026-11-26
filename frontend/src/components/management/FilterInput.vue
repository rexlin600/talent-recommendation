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
  <ElSelect v-if="field.options" v-model="value" class="filter-select" :aria-label="field.label"
    :placeholder="advanced ? '不限' : field.placeholder || '全部' + field.label"
    popper-class="register-filter-popper" clearable value-on-clear="" @change="emit('select')">
    <ElOption v-for="option in field.options" :key="option" :label="option" :value="option" />
  </ElSelect>
  <ElInput v-else v-model="value" :aria-label="field.label" :type="field.type === 'number' ? 'number' : 'text'"
    :min="field.type === 'number' ? 0 : undefined" :prefix-icon="field.type === 'search' ? Search : undefined"
    :placeholder="field.placeholder || (advanced ? '请输入' + field.label : field.label)" clearable />
</template>
