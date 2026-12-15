<script setup lang="ts">
import { computed, ref, watch } from 'vue'
import {
  Collection,
  Search,
  OfficeBuilding,
  Suitcase,
  School,
  Medal,
  Place,
  Grid,
  Reading,
  Cpu,
  Connection,
  ChatLineSquare,
} from '@element-plus/icons-vue'
import {
  catalogs,
  directoryCode,
  languageTags,
  fields,
  origins,
  positionSourceNames,
  skillKinds,
  states,
  showValue,
  query,
  type Directory,
  type Reference,
  type SkillKind,
} from '../../api/knowledge'
import type { CatalogName } from '../../api/mappings'
import { apiErrorMessage } from '../../api/client'
import RecordTable from '../../components/management/RecordTable.vue'
import CreateEntry from './CreateEntry.vue'
import DirectoryRelations from './DirectoryRelations.vue'
import KnowledgeDetail from './KnowledgeDetail.vue'
import KnowledgePagination from './KnowledgePagination.vue'
import './knowledge.css'

const icons = {
  position: Suitcase,
  skill: Cpu,
  industry: OfficeBuilding,
  function: Connection,
  company: Grid,
  certificate: Medal,
  language: ChatLineSquare,
  region: Place,
  school: School,
  major: Reading,
}
const cat = ref<CatalogName | ''>('position')
const skillKind = ref<SkillKind | ''>('')
const skillTabs = ref<HTMLElement>()
const languageTag = ref('')
const q = ref(''),
  word = ref(''),
  origin = ref(''),
  sourceFilter = ref(''),
  state = ref(''),
  page = ref(1),
  tick = ref(0)
const result = ref<Directory>(),
  busy = ref(false),
  error = ref(''),
  entry = ref<Reference>(),
  message = ref('')
const creating = ref<CatalogName>()
function created(v: Reference) {
  creating.value = undefined
  reset()
  tick.value++
  entry.value = v
}
const size = ref(10)
function currentFilters() {
  return {
    catalog: cat.value,
    keyword: word.value,
    state: state.value,
    origin: origin.value,
    sourceFilter: sourceFilter.value,
    kind: skillKind.value,
    languageTag: languageTag.value,
    page: page.value,
    size: size.value,
  }
}
const trail = ref<{ reference: string; label: string; previous: ReturnType<typeof currentFilters> }[]>([])
const parent = computed(() => trail.value.at(-1))
function showChildren(row: Directory['list'][number]) {
  trail.value.push({ reference: row.reference, label: row.label, previous: currentFilters() })
  cat.value = row.catalog
  clearFilters()
}
function goBack() {
  const previous = trail.value.pop()?.previous
  if (!previous) return
  cat.value = previous.catalog
  q.value = word.value = previous.keyword
  state.value = previous.state
  origin.value = previous.origin
  sourceFilter.value = previous.sourceFilter
  skillKind.value = previous.kind
  languageTag.value = previous.languageTag
  page.value = previous.size === size.value ? previous.page : 1
}
const pages = computed(() => Math.max(1, Math.ceil((result.value?.total || 0) / size.value)))
const skillFilters = computed(() => {
  const counts = result.value?.skillKindCounts
  const total = counts && Object.values(counts).reduce((sum, value) => sum + value, 0)
  return [
    { kind: '' as const, label: '全部', count: total },
    ...Object.entries(skillKinds).map(([kind, label]) => ({
      kind: kind as SkillKind,
      label,
      count: counts ? (counts[kind] ?? 0) : undefined,
    })),
  ]
})
function selectKind(kind: SkillKind | '') {
  skillKind.value = kind
  page.value = 1
}
function moveSkillTab(event: KeyboardEvent) {
  const choices = skillFilters.value
  const index = choices.findIndex(item => item.kind === skillKind.value)
  let next: number
  switch (event.key) {
    case 'ArrowLeft': next = (index + choices.length - 1) % choices.length; break
    case 'ArrowRight': next = (index + 1) % choices.length; break
    case 'Home': next = 0; break
    case 'End': next = choices.length - 1; break
    default: return
  }
  event.preventDefault()
  selectKind(choices[next]!.kind)
  skillTabs.value?.querySelectorAll<HTMLButtonElement>('[role=tab]')[next]?.focus()
}
function select(value: CatalogName | '') {
  trail.value = []
  if (value !== 'skill') skillKind.value = ''
  if (value !== 'language') languageTag.value = ''
  cat.value = value
  page.value = 1
}
function search() {
  word.value = q.value.trim()
  page.value = 1
  tick.value++
}
function reset() {
  trail.value = []
  clearFilters()
}
function clearFilters() {
  q.value = word.value = state.value = origin.value = sourceFilter.value = ''
  skillKind.value = ''
  languageTag.value = ''
  page.value = 1
}
const attributeTitles: Partial<Record<CatalogName, string>> = { region: '行政区划级别' }
const regionLevelLabels: Record<number, string> = { 1: '省级', 2: '市级', 3: '区级' }
const catalogColumns = computed(() => {
  const kind = cat.value
  const description = kind === 'skill' || kind === 'industry' || kind === 'function' || kind === 'certificate' || kind === 'language'
  const company = kind === 'company'
  return {
    description,
    company,
    generic: !company && kind !== 'language' && kind !== 'position' && !description,
  }
})
function attributes(row: Directory['list'][number]) {
  if (row.catalog === 'skill') return [showValue('skill_kind', row.fields.skill_kind)]
  if (row.catalog === 'region') return [regionLevelLabels[Number(row.fields.level_no)] || '—']
  if (row.catalog === 'school') {
    const { country_code, province_code, city_code, qs_rank, qs_year } = row.fields
    const location = [country_code, province_code, city_code].filter(Boolean).join(' / ')
    const qs = qs_rank ? 'QS ' + (qs_year ? qs_year + ' · ' : '') + qs_rank : ''
    return [location, qs]
  }
  if (['position', 'industry', 'function', 'company', 'language'].includes(row.catalog)) return []
  return Object.entries(row.fields)
    .filter(
      ([k]) =>
        ![
          'concept_code',
          'school_code',
          'source',
          'main_business',
          'school_json',
        ].includes(k),
    )
    .slice(0, 2)
    .map(([k, v]) => (fields[k] || k) + ' ' + showValue(k, v))
}
function displayCode(row: Directory['list'][number]) {
  if (row.catalog !== 'company') return directoryCode(row)
  const credit = row.fields.unified_code
  return typeof credit === 'string' && credit.trim() ? credit : '—'
}
function directoryDescription(row: Directory['list'][number]) {
  if (row.fields.description) return String(row.fields.description)
  if (row.catalog !== 'certificate') return '—'
  const use = row.fields.usage_scope
  return use ? '适用范围：' + showValue('usage_scope', use) : '—'
}
function certificateValidity(row: Directory['list'][number]) {
  const days = row.fields.validity_days
  const months = row.fields.validity_months
  if (days != null && Number(days) > 0) {
    const duration = Number(days)
    return duration % 7 === 0 ? duration / 7 + ' 周' : duration + ' 天'
  }
  if (months == null) return '待核实'
  const duration = Number(months)
  if (duration === 0) return '长期有效'
  const years = Math.floor(duration / 12)
  const remainder = duration % 12
  return [years ? years + ' 年' : '', remainder ? remainder + ' 个月' : ''].filter(Boolean).join(' ')
}
const rows = computed(() =>
  result.value?.list.map(row => {
    const [primary, secondary] = attributes(row)
    return { row, primary, secondary }
  }),
)
function column(key: string, label: string, width: number, minWidth: number, grow = false) {
  return { key, label, width, minWidth, grow }
}
const directoryColumns = computed(() => {
  const kind = cat.value
  if (kind === 'school') return [
    column('term', '标准词条 / 编码', 210, 140),
    column('aliases', '别名', 155, 100),
    column('attributes', '属性', 152, 100),
    column('school_category', '院校类别', 130, 95),
    column('school_level', '办学层次', 130, 95),
    column('is_985', '是否 985', 102, 80),
    column('is_211', '是否 211', 102, 80),
    column('is_double', '是否双一流', 110, 92),
    column('source', '词条来源', 135, 100),
    column('state', '状态', 96, 80),
  ]
  if (kind === 'major') return [
    column('term', '标准词条 / 编码', 210, 140),
    column('aliases', '别名', 155, 100),
    column('attributes', '属性', 152, 100),
    column('relations', '词条关系', 380, 300, true),
    column('source', '词条来源', 135, 100),
    column('state', '状态', 96, 80),
  ]
  const { description, company, generic } = catalogColumns.value
  const positions = kind === 'position'
  const region = kind === 'region'
  const standalone = positions || description
  return [
    column('term', positions ? '标准词条' : company ? '企业名称 / 统一社会信用代码' : '标准词条 / 编码', company ? 260 : 210, company ? 175 : 140),
    ...(kind === 'certificate' ? [column('certificate_identity', '证书类型 / 颁发机构', 210, 140), column('certificate_validity', '有效期', 120, 90)] : []),
    ...(generic ? [column('attributes', (kind && attributeTitles[kind]) || '属性', 152, 100)] : []),
    ...(region ? [
      column('province', '省', 144, 100),
      column('city', '市', 144, 100),
      column('district', '区', 144, 100),
    ] : []),
    column('aliases', '别名', 155, 100),
    ...(kind === 'language' ? [column('language_tag', '语种', 130, 90)] : []),
    column('relations', '词条关系', 380, 300, true),
    ...(standalone || company ? [column('source', '词条来源', 135, 100)] : []),
    column('state', standalone || company || region ? '状态' : generic ? '状态与来源' : '词条来源 / 状态', positions ? 94 : 128, 85),
    ...(standalone ? [column('description', '描述', 300, 180, true)] : []),
    ...(company ? [column('business', '主营业务', 282, 165, true)] : []),
    ...(!standalone && !company && !region ? [column('updated', '更新时间', 135, 110)] : []),
  ]
})
const tableId = computed(() => 'knowledge-' + (cat.value === 'school' ? 'school-v3' : cat.value === 'major' ? 'major-v2' : cat.value || 'all'))
const tableLabel = computed(() => cat.value ? catalogs[cat.value] + '词条' : '全部知识库词条')
const tableRows = computed(() =>
  (rows.value ?? [])
    .filter(item => !cat.value || item.row.catalog === cat.value)
    .map(item => ({ ...item, id: item.row.catalog + ':' + item.row.reference })),
)
watch(
  [cat, parent, skillKind, languageTag, word, origin, sourceFilter, state, page, size, tick],
  async (_, __, cleanup) => {
    const controller = new AbortController()
    cleanup(() => controller.abort())
    busy.value = true
    error.value = ''
    try {
      const res = await query<Directory>(
        '/directory',
        {
          catalog: cat.value,
          parentCode: parent.value?.reference,
          skillKind: skillKind.value,
          languageTag: cat.value === 'language' ? languageTag.value : undefined,
          q: word.value,
          origin: cat.value === 'position' || cat.value === 'industry' || cat.value === 'language' || cat.value === 'region' ? undefined : origin.value,
          source: cat.value === 'position' || cat.value === 'industry' ? sourceFilter.value : undefined,
          state: state.value,
          pageNo: page.value,
          pageSize: size.value,
        },
        controller.signal,
      )
      if (!controller.signal.aborted) {
        result.value = res
        page.value = Math.min(page.value, pages.value)
      }
    } catch (e) {
      if (!controller.signal.aborted) error.value = apiErrorMessage(e, '词库加载失败')
    } finally {
      if (!controller.signal.aborted) busy.value = false
    }
  },
  { immediate: true },
)
function closeDetail() {
  entry.value = undefined
}
function saved(text: string) {
  message.value = text
  tick.value++
}
</script>

<template>
  <section class="knowledge-home">
    <header class="kb-title">
      <h1><Collection />知识库管理</h1>
      <RouterLink class="kb-link" :to="{ name: 'knowledge' }">前往知识库运营 →</RouterLink>
    </header>
    <p v-if="message" class="kb-ok" role="status">{{ message }}</p>
    <div class="kb-register">
      <aside class="kb-tree" aria-label="知识库分类">
        <button :aria-pressed="!cat" @click="select('')"><Collection />全部知识库</button>
        <button v-for="(label, k) in catalogs" :key="k" :aria-pressed="cat === k" @click="select(k)">
          <component :is="icons[k]" />{{ label }}<span>{{ result?.catalogs[k]?.toLocaleString() }}</span>
        </button>
      </aside>
      <div class="kb-main directory-panel">
        <form class="kb-toolbar" @submit.prevent="search">
          <label class="kb-search"
            ><Search /><input
              v-model="q"
              type="search"
              aria-label="搜索知识库"
              :placeholder="cat ? '搜索' + catalogs[cat] + '名称、别名或编码' : '跨库搜索名称、别名或编码'"
          /></label>
          <select v-model="state" aria-label="词条状态" @change="page = 1">
            <option value="">全部状态</option>
            <option v-for="n in [1, 2, 3]" :key="n" :value="String(n)">{{ states[n] }}</option>
          </select>
          <select v-if="cat === 'position' || cat === 'industry'" v-model="sourceFilter"
            :aria-label="cat === 'industry' ? '行业来源' : '职位来源'" @change="page = 1">
            <option value="">{{ cat === 'industry' ? '全部行业来源' : '全部职位来源' }}</option>
            <option v-for="(name, code) in positionSourceNames" :key="code" :value="String(code)">{{ name }}</option>
          </select>
          <select v-else-if="cat === 'language'" v-model="languageTag" aria-label="语种筛选" @change="page = 1">
            <option value="">全部语种</option>
            <option v-for="tag in languageTags" :key="tag" :value="tag">{{ tag }}</option>
          </select>
          <select v-else-if="cat !== 'region'" v-model="origin" aria-label="知识来源" @change="page = 1">
            <option value="">全部来源</option>
            <option v-for="n in [1, 2, 3, 4]" :key="n" :value="String(n)">{{ origins[n] }}</option>
          </select>
          <button class="kb-primary">查询</button
          ><button type="button" class="kb-link" @click="reset">重置</button>
          <button v-if="cat && cat !== 'region'" class="kb-link" type="button" @click="creating = cat">
            ＋ 新增{{ catalogs[cat] }}
          </button>
        </form>
        <div v-if="parent" class="parent-filter">
          <button type="button" class="kb-link" @click="goBack">‹ 返回上一级</button>
          <span
            >直接从属于 <strong>{{ parent.label }}</strong> 的词条</span
          >
        </div>
        <div v-if="cat === 'skill'" class="skill-filter-bar">
          <div ref="skillTabs" class="skill-filters" role="tablist" aria-label="技能类型" @keydown="moveSkillTab">
            <button
              v-for="{ kind, label, count } in skillFilters"
              :key="kind"
              type="button"
              role="tab"
              :id="'skill-tab-' + (kind || 'all')"
              :aria-selected="skillKind === kind"
              aria-controls="skill-directory"
              :tabindex="skillKind === kind ? 0 : -1"
              @click="selectKind(kind)"
            >
              <span>{{ label }}</span>
              <small v-if="count != null" class="skill-filter-count">{{ count.toLocaleString('zh-CN') }}</small>
            </button>
          </div>
          <p class="skill-review-hint">
            待确认的技能尚未启用。
            <RouterLink
              class="kb-link"
              :to="{ name: 'knowledge', query: { view: 'decisions', tab: 'skills', catalog: 'skill' } }"
              >查看技能候选</RouterLink
            >
          </p>
        </div>
        <div v-if="error" role="alert" class="kb-error">
          {{ error }} <button class="kb-link" @click="tick++">重新加载</button>
        </div>
        <div
          v-else
          class="directory-records"
          :id="cat === 'skill' ? 'skill-directory' : undefined"
          :role="cat === 'skill' ? 'tabpanel' : 'region'"
          :aria-labelledby="cat === 'skill' ? 'skill-tab-' + (skillKind || 'all') : undefined"
          :aria-label="cat === 'skill' ? undefined : '知识库词条列表'"
          :aria-busy="busy"
        >
          <RecordTable
            :key="tableId"
            v-model:page="page"
            v-model:page-size="size"
            :table-id="tableId"
            :label="tableLabel"
            :columns="directoryColumns"
            :rows="tableRows"
            :total="result?.total ?? 0"
            :busy="busy"
            header-only
            horizontal-table
            enforce-min-widths
            empty="没有匹配的词条，请调整筛选条件。"
          >
            <template #cell="{ row: { row, primary, secondary }, column }">
              <template v-if="column === 'term'">
                <button class="kb-link kb-name" @click="entry = { catalog: row.catalog, reference: row.reference }">
                  {{ row.label }}
                </button>
                <span v-if="row.catalog === 'skill' && !skillKind && primary" class="skill-kind">{{ primary }}</span>
                <small class="entry-code" :title="displayCode(row)"
                  >{{ cat ? '' : catalogs[row.catalog] + ' · ' }}{{ displayCode(row) }}</small
                >
                <span v-if="cat !== 'position' && !catalogColumns.description && row.fields.description" class="kb-clamp">
                  {{ row.fields.description }}
                </span>
              </template>
              <template v-else-if="column === 'certificate_identity'">
                <span>{{ row.fields.certificate_type ? showValue('certificate_type', row.fields.certificate_type) : '—' }}</span>
                <small>{{ row.fields.issuer_name || '—' }}</small>
              </template>
              <template v-else-if="column === 'certificate_validity'">{{ certificateValidity(row) }}</template>
              <template v-else-if="column === 'attributes'">
                <span>{{ primary || '—' }}</span><small v-if="secondary">{{ secondary }}</small>
              </template>
              <template v-else-if="column === 'province' || column === 'city' || column === 'district'">
                <span>{{ row.fields[column + '_name'] || '—' }}</span>
                <small v-if="row.fields[column + '_code']" class="entry-code">{{ row.fields[column + '_code'] }}</small>
              </template>
              <template v-else-if="column === 'aliases'">
                <span class="kb-clamp" :title="row.aliases.join('、')">{{ row.aliases.join('、') || '—' }}</span>
                <small v-if="Array.isArray(row.fields.search_aliases)">检索别名：{{ row.fields.search_aliases.join('、') }}</small>
              </template>
              <template v-else-if="column === 'language_tag'">
                <span v-if="row.fields.language_tag" class="skill-kind">{{ row.fields.language_tag }}</span>
                <span v-else>—</span>
                <small v-if="Number(row.fields.lookup_only) === 1">仅供检索</small>
              </template>
              <template v-else-if="column === 'relations'">
                <DirectoryRelations
                  :row="row"
                  :preview-size="4"
                  @open="entry = $event"
                  @children="showChildren(row)"
                />
              </template>
              <template v-else-if="column === 'source'">
                <span v-if="cat === 'skill' || cat === 'function' || cat === 'company' || cat === 'certificate' || cat === 'language' || cat === 'school' || cat === 'major'">{{ origins[row.origin] || '—' }}</span>
                <span v-else-if="row.fields.source != null">
                  {{ positionSourceNames[Number(row.fields.source)] || '未知来源' }}
                </span>
                <span v-else>—</span>
              </template>
              <template v-else-if="column === 'state'">
                <template v-if="cat === 'position' || catalogColumns.description || catalogColumns.company || catalogColumns.generic">
                  <span :class="'kb-state state-' + row.state">{{ states[row.state] || '—' }}</span>
                  <small v-if="cat !== 'position' && cat !== 'region' && cat !== 'school' && cat !== 'major' && !catalogColumns.description && !catalogColumns.company">{{ origins[row.origin] }}</small>
                </template>
                <template v-else>
                  <span>{{ origins[row.origin] || '—' }}</span>
                  <small :class="'kb-state state-' + row.state">{{ states[row.state] }}</small>
                </template>
              </template>
              <template v-else-if="column === 'school_category' || column === 'school_level'">
                {{ row.fields[column] || '—' }}
              </template>
              <template v-else-if="column === 'is_985' || column === 'is_211' || column === 'is_double'">
                {{ row.fields[column] === 1 ? '是' : row.fields[column] === 0 ? '否' : '—' }}
              </template>
              <template v-else-if="column === 'description'">{{ directoryDescription(row) }}</template>
              <template v-else-if="column === 'business'">{{ row.fields.main_business || '—' }}</template>
              <template v-else-if="column === 'updated'">
                {{ row.updatedAt.slice(0, 10) }}<small>{{ row.updatedAt.slice(11) }}</small>
              </template>
            </template>
            <template #pagination>
              <KnowledgePagination
                v-model:page="page"
                v-model:size="size"
                :pages="pages"
                :total="result?.total ?? 0"
                :busy="busy"
              />
            </template>
          </RecordTable>
        </div>
      </div>
    </div>
    <CreateEntry v-if="creating" :catalog="creating" @created="created" @close="creating = undefined" />
    <KnowledgeDetail v-if="entry" :term="entry" @close="closeDetail" @saved="saved" />
  </section>
</template>

<style scoped>
.directory-panel {
  display: flex;
  flex-direction: column;
  min-width: 0;
  min-height: min(360px, calc(100dvh - 90px));
  max-height: max(350px, calc(100dvh - 105px));
}
.directory-panel > .kb-toolbar .kb-search {
  box-sizing: border-box;
  flex: 0 1 300px;
  min-width: 0;
  max-width: min(300px, 100%);
}
.directory-records {
  display: flex;
  flex-direction: column;
  flex: 1 1 auto;
  min-width: 0;
  min-height: 0;
}
.directory-records :deep(.register-overflow) {
  flex: 1 1 auto;
  min-height: 0;
  overflow: auto;
}
.directory-records :deep(.register-table th) {
  position: sticky;
  top: 0;
  z-index: 1;
  height: 36px;
  padding-block: 7px;
}
.directory-records :deep(td small) {
  display: block;
  color: var(--quiet);
}
.directory-records :deep(td) {
  overflow-wrap: anywhere;
}
.entry-code {
  white-space: nowrap;
  text-overflow: ellipsis;
  overflow: hidden;
}
.skill-kind {
  color: var(--candidate-purple);
  font-weight: var(--font-weight-semibold);
  font-size: var(--font-size-meta);
  white-space: nowrap;
}
.kb-name + .skill-kind {
  margin-left: 6px;
}
.parent-filter {
  display: flex;
  gap: 16px;
  align-items: baseline;
  padding: 0 16px 8px;
  color: var(--quiet);
  overflow-wrap: anywhere;
}
.parent-filter button {
  flex: none;
}
.parent-filter strong {
  color: var(--ink);
}
.skill-filter-bar {
  display: flex;
  align-items: center;
  flex-wrap: wrap;
  justify-content: space-between;
  padding: 0 16px;
  gap: 0 16px;
}
.skill-filters {
  display: flex;
  flex-wrap: wrap;
  gap: 6px;
  padding-block: 4px 7px;
}
.skill-filters button {
  display: inline-flex;
  align-items: center;
  gap: 6px;
  min-height: 34px;
  padding: 5px 10px;
  border: 1px solid var(--rule);
  border-radius: 6px;
  background: var(--paper);
  color: var(--ink);
  font: inherit;
  cursor: pointer;
}
.skill-filters button:hover {
  border-color: var(--accent);
}
.skill-filters button[aria-selected='true'] {
  background: var(--accent-soft);
  border-color: var(--accent);
  color: var(--accent);
  font-weight: var(--font-weight-semibold);
}
.skill-filters button:focus-visible {
  outline: 2px solid var(--focus);
  outline-offset: 1px;
}
.skill-filter-count {
  padding: 1px 5px;
  background: var(--soft-rule);
  border-radius: 10px;
  color: var(--quiet);
  font-size: var(--font-size-meta);
  font-variant-numeric: tabular-nums;
}
.skill-filters button[aria-selected='true'] .skill-filter-count {
  background: var(--paper);
  color: inherit;
}
.skill-review-hint {
  margin: 0;
  padding-bottom: 6px;
  color: var(--quiet);
}
@media (max-width: 880px) {
  .directory-panel {
    max-height: max(480px, calc(100dvh - 175px));
  }
  .skill-filter-bar {
    padding-inline: 10px;
  }
  .skill-filters {
    flex-wrap: wrap;
    gap: 6px;
    margin-bottom: 5px;
  }
}
</style>
