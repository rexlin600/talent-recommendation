<script setup lang="ts">
import { ElOption, ElSelect } from 'element-plus'
import 'element-plus/es/components/select/style/css'
import { computed, onMounted, ref, shallowRef, useTemplateRef, watch } from 'vue'
import { mappingApi, type StandardTerm } from '../../api/mappings'
import type { ResumeProfile } from '../../api/resumes'
import type { Page } from '../../api/client'
import {
  editableText,
  resumeFieldOptions,
  updateResumeField,
  type ResumeEntry,
  type ResumeField,
} from './resumeProfileFields'

type SearchOption = { value: string; label: string; reference?: string; qualifier?: string | null }

const props = defineProps<{
  profile: ResumeProfile
  entry: ResumeEntry
  field: ResumeField
  disabled?: boolean
}>()
const select = useTemplateRef<InstanceType<typeof ElSelect>>('select')
const dialog = shallowRef<HTMLElement>()
const lookup = computed(() => (typeof props.field.search === 'object' ? props.field.search : undefined))
const catalog = computed(() => lookup.value?.catalog)
const educationLevel = computed(() =>
  catalog.value === 'major' && typeof props.entry.educationLevel === 'number'
    ? props.entry.educationLevel
    : undefined,
)
const text = computed(() => editableText(props.entry, props.field))
const reference = computed(() => lookup.value && props.entry[lookup.value.referenceKey])
const selection = computed(() => {
  if (!lookup.value) return text.value
  if (reference.value) return `term:${reference.value}`
  return text.value ? `original:${text.value}` : ''
})

const opened = ref(false)
const query = ref('')
const status = ref<'ready' | 'loading' | 'error'>('ready')
const results = shallowRef<Page<StandardTerm>>()
const fixedOptions = computed(() =>
  resumeFieldOptions(props.profile, props.field).map(([value, label]) => ({ value: String(value), label })),
)
const selectedLabel = computed(
  () => fixedOptions.value.find(option => option.value === selection.value)?.label ?? text.value,
)
const options = computed(() => {
  const search = query.value.toLowerCase()
  const matches: SearchOption[] = catalog.value
    ? (results.value?.list ?? []).map(term => ({ ...term, value: `term:${term.reference}` }))
    : fixedOptions.value.filter(option => option.label.toLowerCase().includes(search))

  if (!search && selection.value && !matches.some(option => option.value === selection.value)) {
    matches.unshift({ value: selection.value, label: text.value || String(reference.value ?? '') })
  }
  if (
    search &&
    status.value === 'ready' &&
    props.field.kind !== 'select' &&
    query.value.length <= (props.field.maxLength ?? 0) &&
    !matches.some(option => option.label.toLowerCase() === search)
  ) {
    const label = query.value
    matches.push({ value: catalog.value ? `original:${label}` : label, label, qualifier: '使用原文' })
  }
  if (!search && selection.value && !props.field.required) matches.push({ value: '', label: '未披露' })
  return matches
})
const hasMore = computed(() => Boolean(results.value && results.value.total > results.value.list.length))
const searchIssue = computed(() => (status.value === 'error' ? '词库加载失败，请重新搜索' : ''))

onMounted(() => {
  // A native modal makes content outside its dialog inert.
  dialog.value = (select.value?.$el as HTMLElement | undefined)?.closest('dialog') ?? undefined
})

watch([opened, catalog, educationLevel, query], ([visible, currentCatalog, level, search], _, cleanup) => {
  results.value = undefined
  status.value = 'ready'
  if (!visible || !currentCatalog || search.length > 256) return

  status.value = 'loading'
  const request = new AbortController()
  const timer = window.setTimeout(
    async () => {
      try {
        const page = await mappingApi.terms(
          { catalog: currentCatalog, educationLevel: level, q: search, pageSize: 24 },
          request.signal,
        )
        if (request.signal.aborted) return
        results.value = page
        status.value = 'ready'
      } catch {
        if (!request.signal.aborted) status.value = 'error'
      }
    },
    search ? 220 : 0,
  )
  cleanup(() => {
    window.clearTimeout(timer)
    request.abort()
  })
})

function search(value: string) {
  query.value = value.trim()
}
function setOpen(visible: boolean) {
  opened.value = visible
  if (!visible) query.value = ''
}

function choose(value: string) {
  const option = value ? options.value.find(item => item.value === value) : undefined
  if (props.disabled || (value && !option)) return
  const target = lookup.value
  updateResumeField(props.profile, props.entry, props.field, target ? (option?.label ?? '') : value)
  if (target && (option?.reference || props.entry[target.referenceKey] != null)) {
    props.entry[target.referenceKey] = option?.reference ?? null
  }
}
</script>

<template>
  <ElSelect
    ref="select"
    class="resume-search-select"
    :model-value="selection"
    :aria-label="field.label"
    :disabled="disabled"
    :title="selectedLabel || undefined"
    :placeholder="'选择' + field.label"
    filterable
    :remote="Boolean(catalog)"
    remote-show-suffix
    :debounce="0"
    :remote-method="catalog ? search : undefined"
    :filter-method="catalog ? undefined : search"
    :loading="status === 'loading'"
    :clearable="!field.required"
    value-on-clear=""
    default-first-option
    :append-to="dialog"
    :popper-options="{ strategy: 'fixed' }"
    popper-class="resume-search-popper"
    :offset="4"
    :show-arrow="false"
    @visible-change="setOpen"
    @update:model-value="choose"
    @keydown.esc.capture="search('')"
  >
    <ElOption v-for="option in options" :key="option.value" :value="option.value" :label="option.label">
      {{ option.label }}
      <small v-if="option.qualifier" class="resume-option-qualifier">{{ option.qualifier }}</small>
    </ElOption>
    <template #empty>
      <span role="status">{{ status === 'loading' ? '正在搜索…' : searchIssue || '暂无匹配选项' }}</span>
    </template>
    <template v-if="hasMore || (searchIssue && options.length)" #footer>
      <span class="resume-option-qualifier" role="status">{{
        searchIssue || '继续输入关键词以缩小范围'
      }}</span>
    </template>
  </ElSelect>
</template>

<style scoped>
.resume-search-select {
  inline-size: 100%;
  min-inline-size: 0;
}
.resume-option-qualifier {
  margin-inline-start: 8px;
  color: var(--quiet);
  font-size: var(--font-size-meta);
}
</style>
