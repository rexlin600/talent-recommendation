<script setup lang="ts">
import { selectRowControl } from './selectRow'
import { computed, ref, shallowRef, useId, watch } from 'vue'
import { Search } from '@element-plus/icons-vue'
import { apiErrorMessage } from '../../api/client'
import { showValue, skillKinds, type SkillKind } from '../../api/knowledge'
import { mappingApi, type CatalogName, type StandardTerm } from '../../api/mappings'
import RecordTable from '../../components/management/RecordTable.vue'
import KnowledgePagination from './KnowledgePagination.vue'

const props = defineProps<{ catalog: CatalogName; exclude: string; qualifier?: string; busy?: boolean }>()
const selected = defineModel<StandardTerm>()
const radioName = useId()
const columns = [
  { key: 'term', label: '词条名称', width: 150, minWidth: 108 },
  { key: 'code', label: '编码', width: 120, minWidth: 98 },
  { key: 'description', label: '描述', width: 220, minWidth: 116, grow: true },
]
const draft = ref('')
const keyword = ref('')
const page = ref(1)
const size = ref(5)
const tick = ref(0)
const terms = shallowRef<StandardTerm[]>([])
const total = ref(0)
const loading = ref(false)
const error = ref('')
const rows = computed(() => terms.value.map(term => ({ ...term, id: term.reference })))
const pages = computed(() => Math.max(1, Math.ceil(total.value / size.value)))

function unavailable(term: StandardTerm): string {
  if (term.reference === props.exclude) return '当前待确认词条'
  if (props.qualifier && term.qualifier !== props.qualifier) return '技能子类不一致'
  return ''
}
function choose(term: StandardTerm) {
  if (!loading.value && !props.busy && !unavailable(term)) selected.value = term
}
function search() {
  if (props.busy) return
  const word = draft.value.trim()
  if (word !== keyword.value) selected.value = undefined
  keyword.value = word
  draft.value = word
  page.value = 1
  tick.value++
}
function searchOnEnter(event: KeyboardEvent) {
  event.preventDefault()
  if (!event.isComposing) search()
}
function reset() {
  selected.value = undefined
  draft.value = ''
  search()
}

watch([() => props.catalog, () => props.exclude, () => props.qualifier], () => {
  draft.value = ''
  keyword.value = ''
  page.value = 1
  selected.value = undefined
})
watch([() => props.catalog, () => props.exclude, () => props.qualifier, keyword, page, size, tick],
  async ([catalog, , qualifier, q, pageNo, pageSize], _, cleanup) => {
    const controller = new AbortController()
    cleanup(() => controller.abort())
    terms.value = []
    loading.value = true
    error.value = ''
    try {
      const skillKind = catalog === 'skill' && qualifier && Object.hasOwn(skillKinds, qualifier)
        ? qualifier as SkillKind : undefined
      const request = { catalog, q, pageNo, pageSize, ...(skillKind && { skillKind }) }
      const result = await mappingApi.terms(request, controller.signal)
      if (controller.signal.aborted) return
      total.value = result.total
      if (pageNo > pages.value) {
        page.value = pages.value
        return
      }
      terms.value = result.list
    } catch (e) {
      if (!controller.signal.aborted) {
        total.value = 0
        error.value = apiErrorMessage(e, '词条加载失败，请重试')
      }
    } finally {
      if (!controller.signal.aborted) loading.value = false
    }
  }, { immediate: true })
</script>

<template>
  <section class="merge-picker" aria-label="选择合并目标">
    <h3>选择启用词条</h3>
    <div class="kb-toolbar merge-search" role="search" aria-label="查询启用词条">
      <label class="kb-search">
        <Search aria-hidden="true" />
        <input v-model="draft" type="search" aria-label="搜索启用词条" placeholder="名称、别名或编码"
          maxlength="256" :disabled="busy" @keydown.enter="searchOnEnter" />
      </label>
      <button type="button" class="kb-primary" :disabled="busy" @click="search">查询</button>
      <button type="button" class="kb-link" :disabled="busy" @click="reset">重置</button>
    </div>
    <p v-if="error" class="kb-error" role="alert">
      {{ error }} <button type="button" class="kb-link" :disabled="busy" @click="tick++">重试</button>
    </p>
    <RecordTable
      table-id="knowledge-management-merge-target" label="启用词条列表"
      v-model:page="page" v-model:page-size="size" :columns="columns" :rows="rows" :total="total"
      :busy="loading" leading-column header-only horizontal-table enforce-min-widths hide-empty
      :row-class="term => ({
        'selectable-term': !loading && !busy && !unavailable(term),
        selected: selected?.reference === term.reference,
      })"
      @row-click="(_, event) => selectRowControl(event)"
      table-class="merge-term-table" empty="没有匹配的启用词条。"
    >
      <template #leading-header><span class="sr-only">选择目标</span></template>
      <template #leading-cell="{ row: term }">
        <input type="radio" data-row-select :name="radioName" :aria-label="'选择 ' + term.label"
          :checked="selected?.reference === term.reference"
          :disabled="loading || busy || !!unavailable(term)" @change="choose(term)" />
      </template>
      <template #cell="{ row: term, column }">
        <template v-if="column === 'term'">
          <strong>{{ term.label }}</strong>
          <small v-if="term.qualifier">{{ catalog === 'skill' ? showValue('skill_kind', term.qualifier) : term.qualifier }}</small>
          <small v-if="unavailable(term)">{{ unavailable(term) }}</small>
        </template>
        <span v-else-if="column === 'code'" :title="term.reference">{{ term.reference }}</span>
        <span v-else :title="term.description || undefined">{{ term.description || '—' }}</span>
      </template>
      <template #viewport-footer>
        <p v-if="loading" class="kb-empty" role="status">正在查询启用词条…</p>
        <p v-else-if="!error && !rows.length" class="kb-empty" role="status">没有匹配的启用词条。</p>
      </template>
      <template #pagination>
        <KnowledgePagination v-model:page="page" v-model:size="size" label="合并目标分页"
          :total="total" :pages="pages" :busy="loading || busy" />
      </template>
    </RecordTable>
    <p class="merge-selection" aria-live="polite">
      <template v-if="selected">已选目标：<strong>{{ selected.label }}</strong> · {{ selected.reference }}</template>
      <template v-else>尚未选择合并目标</template>
    </p>
  </section>
</template>

<style scoped>
.merge-picker { display: grid; gap: 10px; min-width: 0; }
.merge-search { padding: 0; }
.merge-search > .kb-search { flex: 1 1 130px; }
.merge-picker :deep(.merge-term-table td) {
  white-space: normal;
  overflow-wrap: anywhere;
  vertical-align: top;
}
.merge-picker :deep(.merge-term-table td small) {
  display: block;
  color: var(--quiet);
}
.merge-picker :deep(.merge-term-table .selectable-term) { cursor: pointer; }
.merge-picker :deep(.merge-term-table .selectable-term:hover td),
.merge-picker :deep(.merge-term-table .selected td) { background: var(--accent-soft); }
.merge-picker :deep(.merge-term-table .select-column input) { margin: 0; accent-color: var(--accent); }
.merge-selection { margin: 0; color: var(--quiet); overflow-wrap: anywhere; }
</style>
