<script setup lang="ts">
import { computed, ref, watch } from 'vue'
import { useRoute } from 'vue-router'
import {
  Collection,
  Search,
  ArrowLeft,
  ArrowRight,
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
  fields,
  origins,
  states,
  showValue,
  query,
  type Directory,
  type Reference,
} from '../../api/knowledge'
import type { CatalogName } from '../../api/mappings'
import { apiErrorMessage } from '../../api/client'
import CreateEntry from './CreateEntry.vue'
import KnowledgeDetail from './KnowledgeDetail.vue'
import BusinessSources from './BusinessSources.vue'
import GovernanceWorkspace from './GovernanceWorkspace.vue'
import './knowledge.css'

const route = useRoute()
const tabs = { directory: '知识库管理', sources: '业务映射', governance: '自动治理', decisions: '人工决策' }
const view = computed(() => String(route.query.view || 'directory'))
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
const q = ref(''),
  word = ref(''),
  origin = ref(''),
  state = ref(''),
  unused = ref(false),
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
const entryTab = ref('基础信息')
const size = 15
const pages = computed(() => Math.max(1, Math.ceil((result.value?.total || 0) / size)))
function select(value: CatalogName | '') {
  cat.value = value
  page.value = 1
}
function search() {
  word.value = q.value.trim()
  page.value = 1
  tick.value++
}
function reset() {
  q.value = word.value = state.value = origin.value = ''
  unused.value = false
  page.value = 1
}
function summary(row: Directory['list'][number]) {
  const data = Object.entries(row.fields)
    .filter(([k]) => !['review_note', 'source', 'review_status', 'main_business', 'school_json'].includes(k))
    .slice(0, 2)
  const related = Object.entries(row.relations)
    .filter(([, v]) => v.refs.length)
    .map(
      ([k, v]) =>
        fields[k] +
        ' ' +
        (v.labels?.slice(0, 2).join('、') || v.refs.length) +
        (v.refs.length > 2 ? ' 等' + v.refs.length + '项' : ''),
    )
  return (
    [...data.map(([k, v]) => fields[k] + ' ' + showValue(k, v)), ...related].slice(0, 3).join(' · ') || '—'
  )
}
watch(
  [view, cat, word, origin, state, unused, page, tick],
  async (_, __, cleanup) => {
    if (view.value !== 'directory') return
    const controller = new AbortController()
    cleanup(() => controller.abort())
    busy.value = true
    error.value = ''
    try {
      const res = await query<Directory>(
        '/directory',
        {
          catalog: cat.value,
          q: word.value,
          origin: origin.value,
          state: state.value,
          unused: unused.value ? 1 : undefined,
          pageNo: page.value,
          pageSize: size,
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
watch(view, () => {
  creating.value = undefined
  entry.value = undefined
  message.value = ''
})
function showSources(row: Directory['list'][number]) {
  entry.value = row
  entryTab.value = '业务来源'
}
function closeDetail() {
  entry.value = undefined
  entryTab.value = '基础信息'
}
function saved(text: string) {
  message.value = text
  tick.value++
}
</script>

<template>
  <section class="knowledge-home">
    <header class="kb-title">
      <h1><Collection />知识库运营</h1>
      <nav aria-label="知识库功能">
        <RouterLink
          v-for="(name, key) in tabs"
          :key="key"
          :aria-current="view === key ? 'page' : undefined"
          :to="{ name: 'knowledge', query: key === 'directory' ? {} : { view: key } }"
          >{{ name }}</RouterLink
        >
      </nav>
    </header>
    <p v-if="message" class="kb-ok" role="status">{{ message }}</p>
    <div v-if="view === 'directory'" class="kb-register">
      <aside class="kb-tree" aria-label="知识库分类">
        <button :aria-pressed="!cat" @click="select('')"><Collection />全部知识库</button>
        <button v-for="(label, k) in catalogs" :key="k" :aria-pressed="cat === k" @click="select(k)">
          <component :is="icons[k]" />{{ label }}<span>{{ result?.catalogs[k]?.toLocaleString() }}</span>
        </button>
      </aside>
      <div class="kb-main">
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
          <select v-model="origin" aria-label="知识来源" @change="page = 1">
            <option value="">全部来源</option>
            <option v-for="n in [1, 2, 3, 4]" :key="n" :value="String(n)">{{ origins[n] }}</option>
          </select>
          <label><input v-model="unused" type="checkbox" @change="page = 1" />未被引用</label>
          <button class="kb-primary">查询</button
          ><button type="button" class="kb-link" @click="reset">重置</button>
          <button v-if="cat && cat !== 'region'" class="kb-link" type="button" @click="creating = cat">
            ＋ 新增{{ catalogs[cat] }}
          </button>
        </form>
        <div v-if="error" role="alert" class="kb-error">
          {{ error }} <button class="kb-link" @click="tick++">重新加载</button>
        </div>
        <div v-else class="kb-scroll" :aria-busy="busy">
          <table class="kb-table">
            <thead>
              <tr>
                <th>标准词条 / 编码</th>
                <th>别名</th>
                <th>属性与关系</th>
                <th>业务引用<br /><small>简历 / 人才 / 岗位</small></th>
                <th>状态与来源</th>
                <th>更新时间</th>
              </tr>
            </thead>
            <tbody>
              <tr v-for="row in result?.list" :key="row.catalog + row.reference">
                <td>
                  <button class="kb-link kb-name" @click="entry = row">{{ row.label }}</button
                  ><small>{{ cat ? '' : catalogs[row.catalog] + ' · ' }}{{ row.reference }}</small>
                </td>
                <td>
                  <span class="kb-clamp" :title="row.aliases.join('、')">{{
                    row.aliases.join('、') || '—'
                  }}</span>
                </td>
                <td>{{ summary(row) }}</td>
                <td>
                  <button
                    class="kb-link kb-refs"
                    :aria-label="'查看' + row.label + '的业务引用'"
                    @click="showSources(row)"
                  >
                    {{ row.counts.resume || 0 }} / {{ row.counts.talent || 0 }} / {{ row.counts.job || 0 }}
                  </button>
                </td>
                <td>
                  <span :class="'kb-state state-' + row.state">{{ states[row.state] }}</span
                  ><small>{{ origins[row.origin] }}</small>
                </td>
                <td>
                  {{ row.updatedAt.slice(0, 10) }}<small>{{ row.updatedAt.slice(11) }}</small>
                </td>
              </tr>
            </tbody>
          </table>
          <p v-if="!result?.list.length" class="kb-empty">
            {{ busy ? '正在读取词条…' : '没有匹配的词条，请调整筛选条件。' }}
          </p>
        </div>
        <footer class="kb-pager">
          <span
            >{{ cat ? catalogs[cat] : '全部知识库' }} · 共 {{ result?.total.toLocaleString() || 0 }} 条</span
          >
          <button :disabled="busy || page <= 1" aria-label="上一页" @click="page--"><ArrowLeft /></button
          >{{ page }} / {{ pages
          }}<button :disabled="busy || page >= pages" aria-label="下一页" @click="page++">
            <ArrowRight />
          </button>
        </footer>
      </div>
    </div>
    <GovernanceWorkspace v-else-if="view === 'governance'" />
    <BusinessSources
      v-else
      :key="route.fullPath + tick"
      :manual="view === 'decisions'"
      @open="entry = $event"
    />
    <CreateEntry v-if="creating" :catalog="creating" @created="created" @close="creating = undefined" />
    <KnowledgeDetail v-if="entry" :term="entry" :initial-tab="entryTab" @close="closeDetail" @saved="saved" />
  </section>
</template>
