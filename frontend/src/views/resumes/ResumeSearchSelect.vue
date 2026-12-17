<script setup lang="ts">
import { ElOption, ElSelect } from 'element-plus'
import 'element-plus/es/components/select/style/css'
import { computed, nextTick, onMounted, ref, shallowRef, useTemplateRef, watch } from 'vue'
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
const initialized = ref(false)
const searchInput = useTemplateRef<HTMLInputElement>('searchInput')
const activeOption = ref<number>(-1)
const draft = ref('')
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

watch([catalog, educationLevel], () => {
  query.value = ''
  draft.value = ''
  activeOption.value = -1
})
watch([initialized, catalog, educationLevel, query], ([ready, currentCatalog, level, search], _, cleanup) => {
  results.value = undefined
  status.value = 'ready'
  if (!ready || !currentCatalog || search.length > 256) return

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
  draft.value = value
  query.value = value.trim()
  activeOption.value = -1
}
async function setOpen(visible: boolean) {
  opened.value = visible
  if (!catalog.value) {
    if (!visible) search('')
    return
  }
  if (visible) {
    initialized.value = true
    await nextTick()
    if (opened.value) searchInput.value?.focus()
  }
}
function closeSearch() {
  select.value?.blur()
  nextTick(() => select.value?.focus())
}
function moveOption(event: KeyboardEvent) {
  if (event.isComposing) return
  event.preventDefault()
  const count = options.value.length
  if (!count) return
  const down = event.key === 'ArrowDown'
  activeOption.value = activeOption.value < 0 ? (down ? 0 : count - 1)
    : (activeOption.value + (down ? 1 : -1) + count) % count
  nextTick(() => {
    searchInput.value?.closest('.el-select-dropdown')?.querySelector('.resume-query-active')
      ?.scrollIntoView({ block: 'nearest' })
  })
}
function pickOption(event: KeyboardEvent) {
  event.preventDefault()
  if (event.isComposing || status.value !== 'ready') return
  const option = options.value[activeOption.value]
  if (!option) return
  choose(option.value)
  closeSearch()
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
    :filterable="!catalog"
    :debounce="0"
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

  >
    <template v-if="catalog" #header>
      <input ref="searchInput" class="resume-catalog-query" type="search"
        :aria-label="'搜索' + field.label" :value="draft" maxlength="256" :placeholder="'搜索' + field.label"
        @input="search(($event.target as HTMLInputElement).value)"
        @keydown.down.stop="moveOption" @keydown.up.stop="moveOption"
        @keydown.enter.stop="pickOption" @keydown.esc.stop.prevent="closeSearch" />
    </template>
    <ElOption v-for="(option, index) in options" :key="option.value" :value="option.value" :label="option.label"
      :class="{ 'resume-query-active': !!catalog && activeOption === index }">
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
.resume-catalog-query {
  box-sizing: border-box;
  inline-size: 100%;
  min-height: 32px;
  border: 1px solid var(--control-border);
  border-radius: 5px;
  padding-inline: 8px;
  font: inherit;
  color: var(--ink);
  background: var(--paper);
}
.resume-query-active { background: var(--soft-rule); }
</style>
