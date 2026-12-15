<script setup lang="ts">
import { computed, ref, useId, watch } from 'vue'
import { ArrowDown, Calendar, Close, Search } from '@element-plus/icons-vue'
import { ElConfigProvider, ElDatePicker } from 'element-plus'
import zhCn from 'element-plus/es/locale/lang/zh-cn'
import 'element-plus/es/components/date-picker/style/css'
import FilterInput from './FilterInput.vue'
import type { FilterField } from './useRegister'

const props = defineProps<{
  quick: FilterField[]
  advanced?: FilterField[]
  dateRange?: { label: string; from: string; to: string }
  quickDateRange?: boolean
}>()
const applied = defineModel<Record<string, string>>({ required: true })
const emit = defineEmits<{ reset: [] }>()
const filterId = useId()
const advancedId = filterId + '-advanced'
const expanded = ref(false)
const error = ref('')
const calendarPosition = {
  modifiers: [{ name: 'preventOverflow', options: { padding: 8, altAxis: true, tether: false } }],
}
const dateFields = [
  { key: 'from', label: '开始时间', defaultTime: new Date(2000, 0, 1, 0, 0) },
  { key: 'to', label: '结束时间', defaultTime: new Date(2000, 0, 1, 23, 59) },
] as const
const fields = computed(() => {
  const range = props.dateRange
  return [
    ...props.quick,
    ...(range ? dateFields.map(field => ({ key: field.key, label: range[field.key] })) : []),
    ...(props.advanced ?? []),
  ]
})
const readDraft = (value: Record<string, string>) =>
  Object.fromEntries(fields.value.map(field => [field.key, value[field.key] ?? '']))
const draft = ref(readDraft(applied.value))
const chips = computed(() => fields.value.filter(field => applied.value[field.key]))
watch(applied, value => {
  draft.value = readDraft(value)
  error.value = ''
})

function apply() {
  const { from, to } = draft.value
  if (from && to && from > to) {
    error.value = '开始时间须早于或等于结束时间。'
    return
  }
  error.value = ''
  applied.value = Object.fromEntries(
    Object.entries(draft.value).map(([key, value]) => [key, String(value ?? '').trim()]),
  )
}

function reset() {
  applied.value = {}
  expanded.value = false
  emit('reset')
}

function remove(key: string) {
  applied.value = { ...applied.value, [key]: '' }
}

function chipValue(key: string) {
  const value = applied.value[key] ?? ''
  const formatter = props.quick.find(field => field.key === key)?.formatValue
  if (formatter) return formatter(value)
  return key === 'from' || key === 'to' ? value.replaceAll('-', '/').replace('T', ' ') : value
}
</script>

<template>
  <ElConfigProvider :locale="zhCn">
    <form class="register-filters" :class="{ 'quick-date-filters': quickDateRange }" @submit.prevent="apply">
      <div class="filter-main">
        <div
          v-for="field in quick"
          :key="field.key"
          class="filter-control"
          :class="{ 'filter-search': field.type === 'search' }"
        >
          <label class="quick-filter-label" :for="filterId + '-' + field.key">{{ field.label }}</label>
          <FilterInput
            :id="filterId + '-' + field.key"
            v-model="draft[field.key]"
            :field="field"
            @select="apply"
          />
        </div>

        <div
          v-if="dateRange"
          class="filter-range"
          :class="{ 'filter-range-collapsed': !expanded }"
          role="group"
          :aria-label="dateRange.label"
          title="按北京时间筛选"
        >
          <span class="filter-range-label">{{ dateRange.label }}</span>
          <div class="filter-range-editors">
            <template v-for="field in dateFields" :key="field.key">
              <span v-if="field.key === 'to'" class="filter-range-divider" aria-hidden="true">至</span>
              <ElDatePicker
                v-model="draft[field.key]"
                class="filter-date-editor"
                type="datetime"
                :placeholder="field.label"
                :aria-label="dateRange[field.key]"
                :default-time="field.defaultTime"
                format="YYYY/MM/DD HH:mm"
                value-format="YYYY-MM-DDTHH:mm"
                time-format="HH:mm"
                :prefix-icon="Calendar"
                placement="bottom-start"
                :popper-options="calendarPosition"
                popper-class="register-filter-popper register-calendar"
                clearable
                value-on-clear=""
              />
            </template>
          </div>
        </div>

        <div class="filter-actions">
          <button class="register-button primary filter-query" type="submit">
            <Search aria-hidden="true" /> 查询
          </button>
          <button type="button" class="register-button" @click="reset">重置</button>
          <button
            v-if="advanced?.length || dateRange"
            type="button"
            class="register-button filter-expand"
            :aria-expanded="expanded"
            :aria-controls="advancedId"
            @click="expanded = !expanded"
          >
            高级筛选 <ArrowDown aria-hidden="true" />
          </button>
        </div>
      </div>
      <div v-if="expanded" :id="advancedId" class="filter-advanced">
        <div v-for="field in advanced" :key="field.key" class="form-field">
          <span>{{ field.label }}</span>
          <FilterInput v-model="draft[field.key]" :field="field" advanced />
          <small v-if="field.hint" class="secondary type-subtitle">{{ field.hint }}</small>
        </div>
      </div>
      <p v-if="error" class="inline-error" role="alert">{{ error }}</p>
      <div v-if="chips.length" class="filter-chips" aria-label="已选筛选">
        <button
          v-for="field in chips"
          :key="field.key"
          type="button"
          :aria-label="'移除' + field.label + '筛选'"
          @click="remove(field.key)"
        >
          <span>{{ field.label }}</span> {{ chipValue(field.key) }} <Close aria-hidden="true" />
        </button>
      </div>
    </form>
  </ElConfigProvider>
</template>

<style scoped>
.quick-date-filters {
  container: quick-date-filters / inline-size;
}
.filter-range-collapsed {
  display: none;
}
@media (width > 880px) {
  .filter-search {
    max-width: 360px;
  }
  .filter-actions {
    margin-inline-start: auto;
    padding-block-start: calc(5px + var(--font-size-meta) * var(--line-height-compact));
  }
}
@container quick-date-filters (min-width: 1040px) {
  .filter-range-collapsed {
    display: flex;
  }
}
</style>
