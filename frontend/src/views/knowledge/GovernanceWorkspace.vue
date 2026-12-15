<script setup lang="ts">
import { onBeforeUnmount, ref } from 'vue'
import { Refresh } from '@element-plus/icons-vue'
import { overview, type Overview } from '../../api/governance'
import { catalogLabels } from '../../api/mappings'
import { apiErrorMessage } from '../../api/client'

const data = ref<Overview>()
const error = ref('')
const busy = ref(false)
const mode = { off: '暂停', live: '自动发布', shadow: '仅预览' }
const controller = new AbortController()
async function refresh() {
  busy.value = true
  error.value = ''
  try {
    data.value = await overview(controller.signal)
  } catch (e) {
    if (!controller.signal.aborted) error.value = apiErrorMessage(e, '无法加载词条统计')
  } finally {
    busy.value = false
  }
}
onBeforeUnmount(() => controller.abort())
void refresh()
</script>

<template>
  <section class="management-page overview">
    <header class="register-heading">
      <h2>自动治理</h2>
      <span v-if="data"
        >词库 v{{ data.version }} · {{ mode[data.mode] }} ·
        {{ data.model ? '模型审核已启用' : '仅规则匹配' }}</span
      >
      <button class="text-button" :disabled="busy" @click="refresh">
        <Refresh aria-hidden="true" />刷新
      </button>
    </header>
    <p v-if="error" role="alert">{{ error }}</p>
    <p v-if="!data && busy" role="status">正在汇总词条…</p>
    <template v-if="data">
      <nav aria-label="审核工作区">
        <RouterLink :to="{ query: { view: 'decisions' } }" class="todo">
          待人工审核 · 词条 <strong>{{ data.status.manual?.terms || 0 }}</strong
          ><span>按问题处理 →</span>
        </RouterLink>
        <RouterLink :to="{ query: { view: 'decisions', tab: 'skills' } }" class="todo">
          待人工审核 · 技能候选 <strong>{{ data.manualSkills }}</strong
          ><span>核对候选 →</span>
        </RouterLink>
        <RouterLink :to="{ query: { view: 'sources', status: 'pending' } }">
          待归一 · 词条 <strong>{{ data.status.pending?.terms || 0 }}</strong
          ><span>查看来源 →</span>
        </RouterLink>
        <RouterLink :to="{ query: { view: 'sources', status: 'mapped' } }">
          已自动归一 · 引用 <strong>{{ data.status.mapped?.automatic || 0 }}</strong
          ><span>查看映射 →</span>
        </RouterLink>
      </nav>
      <div class="results">
        <header>
          <h2>各词库当前映射</h2>
          <RouterLink :to="{ query: { view: 'sources' } }">全部业务映射 →</RouterLink>
        </header>
        <table>
          <thead>
            <tr>
              <th>知识类别</th>
              <th>待归一词条</th>
              <th>待人工审核词条</th>
              <th>自动归一引用</th>
              <th>自动忽略引用</th>
              <th>处理</th>
            </tr>
          </thead>
          <tbody>
            <tr v-for="row in data.catalogs" :key="row.catalog">
              <td>{{ catalogLabels[row.catalog] }}</td>
              <td>{{ row.pending }}</td>
              <td :class="{ attention: row.manual > 0 }">{{ row.manual }}</td>
              <td>{{ row.mapped }}</td>
              <td>{{ row.ignored }}</td>
              <td>
                <RouterLink
                  :to="{ query: { view: row.manual ? 'decisions' : 'sources', catalog: row.catalog } }"
                  >{{ row.manual ? '审核' : '查看' }}</RouterLink
                >
              </td>
            </tr>
            <tr v-if="!data.catalogs.length">
              <td colspan="6">暂无词条映射</td>
            </tr>
          </tbody>
        </table>
        <p>
          词条按类别和原词去重，同一词的不同用法可能处于不同状态。待归一包含尚未确认或受人工保护的来源。引用按当前有效字段计数，技能候选统计为其中的待确认技能。
        </p>
      </div>
    </template>
  </section>
</template>

<style scoped>
.overview {
  display: grid;
  align-content: start;
  gap: 16px;
  color: var(--ink);
  font-size: var(--font-size-body);
}
.overview header {
  display: flex;
  align-items: center;
  gap: 16px;
}
.register-heading span,
.results p {
  color: var(--quiet);
  font-size: var(--font-size-meta);
}
.register-heading button,
.results header a {
  margin-left: auto;
  display: inline-flex;
  align-items: center;
  gap: 6px;
}
.register-heading button svg {
  width: 14px;
}
nav {
  display: grid;
  gap: 12px;
  grid-template-columns: repeat(4, minmax(0, 1fr));
}
nav a,
.results {
  border: 1px solid var(--rule);
  border-radius: 9px;
  background: var(--paper);
}
a {
  color: var(--accent);
  text-decoration: none;
}
nav a {
  padding: 16px 18px;
  color: var(--quiet);
}
nav a:hover {
  border-color: var(--accent);
}
nav strong {
  display: block;
  margin: 8px 0;
  font-size: var(--font-size-metric);
  color: var(--ink);
}
nav span {
  color: var(--accent);
  font-weight: var(--font-weight-semibold);
}
.todo strong,
.attention {
  color: var(--candidate-orange);
}
.results {
  overflow: auto;
}
.results header,
.results p {
  padding: 12px 18px;
}
table {
  width: 100%;
  border-collapse: collapse;
  font-variant-numeric: tabular-nums;
}
th,
td {
  padding: 10px 18px;
  text-align: right;
  white-space: nowrap;
  border-bottom: 1px solid var(--soft-rule);
}
th {
  background: var(--table-head);
  font-size: var(--font-size-meta);
}
th:first-child,
td:first-child {
  text-align: left;
  font-weight: var(--font-weight-semibold);
}
tbody tr:hover {
  background: var(--accent-soft);
}
@media (max-width: 880px) {
  nav {
    grid-template-columns: repeat(2, minmax(0, 1fr));
  }
}
</style>
