<script setup lang="ts">
import { computed, ref, watch } from 'vue'
import { useRoute } from 'vue-router'
import { Search } from '@element-plus/icons-vue'
import { catalogs, methods, type Reference } from '../../api/knowledge'
import { querySources, summarizeSourceKinds, type Sources } from '../../api/governance'
import { mappingStatuses, mappingSubjectLabels } from '../../api/mappings'
import { apiErrorMessage } from '../../api/client'
import KnowledgePagination from './KnowledgePagination.vue'
import SourceTermDetails from './SourceTermDetails.vue'

const props = defineProps<{
  term?: Reference
  queue?: 'pending' | 'judge' | 'direct' | 'resolved' | 'ignored'
}>()
defineEmits<{ open: [term: Reference] }>()
const route = useRoute()
const filter = (k: string) => (props.term ? '' : String(route.query[k] || ''))
const catalog = ref(props.term?.catalog || filter('catalog'))
const subject = ref(filter('subjectType'))
const status = ref(filter('status'))
const method = ref('')
const owner = ref(filter('subjectId'))
const subjectId = ref(owner.value)
const viewMode = ref<'term' | 'source'>(route.query.subjectId ? 'source' : 'term')
const termView = computed(() => !!props.queue && viewMode.value === 'term')
const draft = ref(filter('q'))
const query = ref(draft.value)
const page = ref(1),
  tick = ref(0)
const rows = ref<Sources>(),
  error = ref(''),
  busy = ref(false)
const size = ref(10)
const pages = computed(() => Math.max(1, Math.ceil((rows.value?.total ?? 0) / size.value)))
const routes = { job: 'jobs', resume: 'resumes', talent: 'talents' }
function search() {
  query.value = draft.value.trim()
  subjectId.value = owner.value.trim()
  page.value = 1
  tick.value++
}
function reset() {
  subject.value = status.value = draft.value = owner.value = method.value = ''
  if (!props.queue) catalog.value = props.term?.catalog || ''
  search()
}
watch([catalog, subject, status, method, viewMode], () => {
  page.value = 1
})
watch(
  [catalog, subject, status, method, viewMode, query, subjectId, page, size, tick],
  async (_, __, cleanup) => {
    const controller = new AbortController()
    cleanup(() => controller.abort())
    rows.value = undefined
    busy.value = true
    error.value = ''
    try {
      const result = await querySources(
        {
          catalog: catalog.value || undefined,
          subjectType: termView.value ? undefined : subject.value || undefined,
          subjectId: termView.value ? undefined : subjectId.value || undefined,
          status:
            props.queue === 'judge' || props.queue === 'direct' || props.queue === 'resolved'
              ? 'mapped'
              : props.queue || status.value,
          method:
            props.queue === 'judge' || props.queue === 'direct' ? props.queue : method.value || undefined,
          termSummary: termView.value ? 1 : undefined,
          reference: props.term?.reference,
          q: query.value || undefined,
          pageNo: page.value,
          pageSize: size.value,
        },
        controller.signal,
      )
      if (!controller.signal.aborted) {
        rows.value = result
        page.value = Math.min(page.value, pages.value)
      }
    } catch (e) {
      if (!controller.signal.aborted) error.value = apiErrorMessage(e, '读取业务来源失败')
    } finally {
      if (!controller.signal.aborted) busy.value = false
    }
  },
  { immediate: true },
)
</script>
<template>
  <div v-if="queue" class="ops-view-switch" role="group" aria-label="列表视图">
    <button type="button" :aria-pressed="termView" @click="viewMode = 'term'">按词条</button>
    <button type="button" :aria-pressed="!termView" @click="viewMode = 'source'">按来源</button>
  </div>
  <div class="kb-main kb-sources" :class="{ 'ops-content-panel kb-sources-queue': queue }">
    <form class="kb-toolbar" @submit.prevent="search">
      <label class="kb-search" :class="{ 'ops-search': queue }"
        ><Search /><input
          v-model="draft"
          type="search"
          :aria-label="termView ? '搜索原词' : '原词或来源'"
          :placeholder="termView ? '搜索原词' : '搜索原词或来源名称'"
      /></label>

      <template v-if="!termView">
        <select v-model="subject" aria-label="来源类型">
          <option value="">全部来源</option>
          <option v-for="(label, key) in mappingSubjectLabels" :key="key" :value="key">{{ label }}</option>
        </select>
        <input
          v-model="owner"
          class="kb-id"
          aria-label="业务编号"
          pattern="[1-9][0-9]{0,18}"
          placeholder="业务编号"
        />
        <select v-if="!queue" v-model="status" aria-label="映射状态">
          <option value="">全部状态</option>
          <option v-for="(name, key) in mappingStatuses" :key="key" :value="key">{{ name }}</option>
        </select>
      </template>
      <select v-if="queue === 'resolved'" v-model="method" aria-label="归一渠道">
        <option value="">全部归一渠道</option>
        <option value="direct">直接归一</option>
        <option value="judge">Judge</option>
        <option value="manual">人工</option>
      </select>
      <button class="kb-primary">查询</button>
      <button class="kb-link" type="button" @click="reset">重置</button>
    </form>
    <p v-if="error" class="kb-error" role="alert">
      {{ error }} <button class="kb-link" @click="tick++">重试</button>
    </p>
    <div v-else class="kb-scroll" :aria-busy="busy">
      <table class="kb-table">
        <thead>
          <tr>
            <th>业务原词 / 词库</th>
            <th>业务来源</th>
            <th>标准词条 / 别名</th>
            <th>{{ termView ? '处理依据' : '脱敏证据与判断依据' }}</th>
            <th v-if="queue">处理时间</th>
          </tr>
        </thead>
        <tbody>
          <tr v-for="item in rows?.list" :key="item.id">
            <td>
              <strong>{{ item.original }}</strong
              ><small>{{ catalogs[item.catalog] }} · {{ mappingStatuses[item.status] }}</small>
              <small v-if="termView">{{ item.count }} 处来源</small
              ><small v-else>{{ item.qualifiers?.join(' / ') }}</small>
            </td>
            <td>
              <small v-if="termView && summarizeSourceKinds(item)">{{ summarizeSourceKinds(item) }}</small>
              <small v-if="termView && item.count > 1">代表来源</small>
              <RouterLink :to="{ name: routes[item.subjectType], query: { id: item.subjectId } }">
                {{ mappingSubjectLabels[item.subjectType] }} #{{ item.subjectId }}
              </RouterLink>
              <small v-if="!termView">{{ item.owner }}</small>
              <small>{{ item.field }}</small>
            </td>
            <td>
              <SourceTermDetails
                :row="item"
                :compact="!!term"
                @open="$emit('open', { catalog: item.catalog, reference: $event })"
              />
              <small v-if="item.method">{{ methods[item.method] || item.method }}</small>
              <small v-if="item.publishedAlias">绑定时已加入别名</small>
              <small v-if="item.targetName && item.targetName !== item.label">决策时名称：{{ item.targetName }}</small>
            </td>
            <td>
              <span v-if="!termView" class="kb-clamp" :title="item.context ?? undefined">{{ item.context }}</span
              ><small>{{ item.reason || '—' }}</small>
            </td>
            <td v-if="queue">{{ item.updatedAt }}</td>
          </tr>
        </tbody>
      </table>
      <p v-if="!rows?.list.length" class="kb-empty">
        {{
          busy
            ? '加载中…'
            : queue === 'pending'
              ? '暂无待自动处理词条。'
              : queue === 'judge'
                ? '暂无 Judge 已归一记录。'
                : queue === 'direct'
                  ? '暂无直接归一记录。'
                  : queue === 'ignored'
                    ? '暂无已忽略记录。'
                    : '暂无符合条件的业务引用。'
        }}
      </p>
    </div>
    <KnowledgePagination
      v-model:page="page"
      v-model:size="size"
      label="来源分页"
      :pages="pages"
      :total="rows?.total ?? 0"
      :busy="busy"
      :unit="termView ? '条' : '处'"
    />
  </div>
</template>

<style scoped>
.kb-sources-queue {
  flex: 1;
  min-height: 0;
}
.kb-sources-queue > .kb-toolbar {
  padding: 12px 14px;
  border-bottom: 1px solid var(--soft-rule);
}
.kb-sources-queue > .kb-error {
  flex: 1;
}
.kb-sources {
  display: flex;
  flex-direction: column;
  min-width: 0;
}
.kb-sources:not(.kb-sources-queue) .kb-scroll {
  min-height: 0;
  max-height: max(220px, calc(100dvh - 280px));
}
.kb-sources-queue .kb-scroll {
  flex: 1;
  min-height: 0;
  overflow: auto;
}
.kb-sources-queue .kb-table th {
  position: sticky;
  top: 0;
  z-index: 1;
  background: var(--paper);
}
</style>
