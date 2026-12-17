<script setup lang="ts">
import { Search } from '@element-plus/icons-vue'
import { ElOption, ElSelect } from 'element-plus'
import 'element-plus/es/components/select/style/css'
import { computed, nextTick, ref, shallowRef, useTemplateRef, watch } from 'vue'
import { apiErrorMessage } from '../../api/client'
import { catalogs, showValue } from '../../api/knowledge'
import { mappingApi, type CatalogName, type StandardTerm } from '../../api/mappings'

const props = defineProps<{
  catalog: CatalogName
  label: string
  multiple?: boolean
  exclude?: string
  qualifier?: string
  multipleLimit?: number
}>()
const emit = defineEmits<{ change: [value: StandardTerm[] | StandardTerm | undefined] }>()
const selectControl = useTemplateRef<InstanceType<typeof ElSelect>>('select')
const searchInput = useTemplateRef<HTMLInputElement>('searchInput')
const activeOption = ref('')
const initialized = ref(false)
// Keep the label even if the selected term is outside the current search results.
const selected = defineModel<StandardTerm[]>({ default: () => [] })
const opened = ref(false)
const query = ref('')
const draft = ref('')
const page = ref(1)
const terms = shallowRef<StandardTerm[]>([])
const options = computed(() => terms.value.filter(term => term.reference !== props.exclude))
const total = ref(0)
const loading = ref(false)
const error = ref('')

function select(value: StandardTerm[] | StandardTerm | undefined) {
  selected.value = Array.isArray(value) ? value : value ? [value] : []
}
function changed(value: StandardTerm[] | StandardTerm | undefined) {
  emit('change', value)
  if (props.multiple && opened.value) nextTick(() => searchInput.value?.focus())
}
function search(value: string) {
  draft.value = value
  const keyword = value.trim()
  if (keyword === query.value) return
  activeOption.value = ''
  query.value = keyword
  page.value = 1
}

async function setOpen(visible: boolean) {
  opened.value = visible
  if (!visible) return
  initialized.value = true
  await nextTick()
  if (opened.value) searchInput.value?.focus()
}

function moveOption(event: KeyboardEvent) {
  if (event.isComposing) return
  event.preventDefault()
  const eligible = options.value.filter(term => !props.qualifier || term.qualifier === props.qualifier)
  if (!eligible.length) return
  const current = eligible.findIndex(term => term.reference === activeOption.value)
  const direction = event.key === 'ArrowDown' ? 1 : -1
  const index = current < 0 ? (direction === 1 ? 0 : eligible.length - 1)
    : (current + direction + eligible.length) % eligible.length
  activeOption.value = eligible[index].reference
  nextTick(() => {
    const header = searchInput.value?.closest('.el-select-dropdown')
    header?.querySelector('.entry-query-active')?.scrollIntoView({ block: 'nearest' })
  })
}

function pickOption(event: KeyboardEvent) {
  event.preventDefault()
  if (event.isComposing || loading.value) return
  const term = options.value.find(item => item.reference === activeOption.value)
  if (!term || (props.qualifier && term.qualifier !== props.qualifier)) return
  if (props.multiple) {
    const exists = selected.value.some(item => item.reference === term.reference)
    if (!exists && props.multipleLimit && selected.value.length >= props.multipleLimit) return
    const value = exists ? selected.value.filter(item => item.reference !== term.reference) : [...selected.value, term]
    select(value)
    emit('change', value)
  } else {
    select(term)
    emit('change', term)
    closeSearch()
  }
}

function closeSearch() {
  selectControl.value?.blur()
  nextTick(() => selectControl.value?.focus())
}

function loadMore(direction: string) {
  if (direction === 'bottom' && !loading.value && !error.value && terms.value.length < total.value) {
    page.value++
  }
}

watch([() => props.catalog, () => props.exclude, () => props.qualifier], () => {
  activeOption.value = ''
  query.value = ''
  draft.value = ''
  page.value = 1
})
watch([initialized, () => props.catalog, () => props.exclude, () => props.qualifier, query, page],
  ([ready, catalog, , , keyword, pageNo], _, cleanup) => {
    if (pageNo === 1) {
      terms.value = []
      total.value = 0
    }
    error.value = ''
    loading.value = ready
    if (!ready) return

    const controller = new AbortController()
    const timer = window.setTimeout(
      async () => {
        try {
          const result = await mappingApi.terms(
            { catalog, q: keyword, pageNo, pageSize: 24 },
            controller.signal,
          )
          if (controller.signal.aborted) return
          terms.value = [...terms.value, ...result.list]
          total.value = result.total
        } catch (e) {
          if (!controller.signal.aborted) error.value = apiErrorMessage(e, '词条加载失败，请重新搜索')
        } finally {
          if (!controller.signal.aborted) loading.value = false
        }
      },
      keyword && pageNo === 1 ? 180 : 0,
    )
    cleanup(() => {
      window.clearTimeout(timer)
      controller.abort()
    })
  },
)
</script>

<template>
  <ElSelect
    ref="select"
    :model-value="multiple ? selected : selected[0]"
    value-key="reference"
    :multiple="multiple"
    :aria-label="label"
    :placeholder="'搜索' + catalogs[catalog] + '名称、别名或编码'"
    :multiple-limit="multipleLimit"
    clearable
    @visible-change="setOpen"
    @update:model-value="select"
    @change="changed"
    @end-reached="loadMore"
  >
    <template #prefix><Search aria-hidden="true" /></template>
    <template #header>
      <input
        ref="searchInput"
        class="entry-query"
        type="search"
        :aria-label="'搜索' + label"
        placeholder="名称、别名或编码"
        :value="draft"
        maxlength="256"
        @input="search(($event.target as HTMLInputElement).value)"
        @keydown.down.stop="moveOption"
        @keydown.up.stop="moveOption"
        @keydown.enter.stop="pickOption"
        @keydown.esc.stop.prevent="closeSearch"
      />
    </template>
    <ElOption
      v-for="term in options"
      :key="term.reference"
      :value="term"
      :label="term.label"
      :class="{ 'entry-query-active': activeOption === term.reference }"
      :disabled="!!qualifier && term.qualifier !== qualifier"
    >
      <span>{{ term.label }}</span>
      <small v-if="term.qualifier">{{
        catalog === 'skill' ? showValue('skill_kind', term.qualifier) : term.qualifier
      }}</small>
      <small>{{ term.reference }}</small>
    </ElOption>
    <template #empty>
      <span role="status">{{ loading ? '正在搜索…' : error || '未找到匹配的词条' }}</span>
    </template>
    <template v-if="terms.length && (error || loading)" #footer>
      <span role="status">{{ error || '正在加载更多词条…' }}</span>
    </template>
  </ElSelect>
</template>

<style scoped>
.entry-query {
  box-sizing: border-box;
  inline-size: 100%;
  min-width: 0;
  min-height: 32px;
  border: 1px solid var(--control-border);
  border-radius: 5px;
  padding-inline: 8px;
  font: inherit;
  color: var(--ink);
  background: var(--paper);
}
.entry-query-active { background: var(--soft-rule); }
</style>
