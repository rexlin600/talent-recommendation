<script setup lang="ts">
import { computed, ref } from 'vue'
import RecordDrawer from '../../components/management/RecordDrawer.vue'
import {
  count,
  outcomes,
  sections,
  routeMethods,
  usable,
  type Funnel,
  type Slice,
} from './parallelPresentation'
const props = defineProps<{ stats: Funnel; time?: string | null }>()
defineEmits<{ close: [] }>()
const tab = ref('routes')
const tabs = { routes: '多路召回对比', conditions: '条件查询', requests: '执行明细', coverage: '资料覆盖' }
const selected = ref('')
const routes = computed(() => props.stats.routes ?? [])
const subset = computed(() => routes.value.filter(r => !selected.value || selected.value === r.id))
const conditions = computed(
  () => props.stats.conditionQueries?.filter(q => !selected.value || q.routeId === selected.value) ?? [],
)
const requests = computed(
  () => props.stats.requests?.filter(q => !selected.value || q.routeId === selected.value) ?? [],
)
const label = (id: string) =>
  props.stats.conditionQueries?.find(q => q.requirementId === id)?.label ?? '条件已变更'
const rows = computed(() => (props.stats.overall ? [props.stats.overall, ...subset.value] : subset.value))
const columns = [
  ['baseCount', '基础命中'],
  ['extraCount', '补充命中'],
  ['distinct', '去重后'],
  ['overlaps', '跨路重叠'],
  ['exclusive', '独有'],
  ['addedCount', '本路新增'],
  ['globalAdded', '整体新增'],
  ['finalAdded', '推荐新增'],
] as const
const checks = [
  ['confirmed', '确认通过'],
  ['allowedUnknown', '待核放行'],
  ['conflict', '冲突'],
  ['insufficient', '证据不足'],
  ['invalid', '失效'],
  ['mismatch', '不匹配'],
  ['missingCore', '核心材料不足'],
  ['failed', '失败'],
  ['unfinished', '未完成'],
] as const
function metric(row: Slice, key: (typeof columns | typeof checks)[number][0]) {
  if (
    !usable(row) ||
    (row.id === 'all' && (key === 'exclusive' || key === 'overlaps' || key === 'addedCount'))
  )
    return '—'
  if (key === 'baseCount' || key === 'extraCount') {
    const kind = key === 'baseCount' ? 'base' : 'condition'
    if (
      !props.stats.requests?.some(
        r => r.kind === kind && r.status === 'completed' && (row.id === 'all' || row.id === r.routeId),
      )
    )
      return '—'
  }
  return count(row[key])
}
</script>

<template>
  <RecordDrawer open expandable title="漏斗明细" :subtitle="time || undefined" @close="$emit('close')">
    <template #tabs>
      <nav class="tabs" aria-label="漏斗明细视图">
        <button
          v-for="(name, key) in tabs"
          :key="key"
          type="button"
          :aria-pressed="tab === key"
          @click="tab = key"
        >
          {{ name }}
        </button>
      </nav>
    </template>
    <section class="breakdowns">
      <ul v-if="stats.partialReasons?.length" class="warning" role="alert">
        <li v-for="reason in stats.partialReasons" :key="reason">{{ reason }}</li>
      </ul>
      <div v-if="tab !== 'coverage'" class="filter">
        <label
          >召回路
          <select v-model="selected">
            <option value="">全部召回路</option>
            <option v-for="r in routes" :key="r.id" :value="r.id">{{ r.id }} · {{ r.name }}</option>
          </select>
        </label>
        <span v-if="selected">{{ routeMethods[selected] }}</span>
        <span v-else>人数按路内去重，跨路、跨条件有重叠。未执行或不可比较记作「—」。</span>
      </div>
      <p v-if="stats.comparisonReason && ['routes', 'conditions'].includes(tab)" class="warning">
        补充查询新增不可比较 · {{ stats.comparisonReason }}
      </p>
      <template v-if="tab === 'routes'">
        <section v-for="(fields, i) in [columns, checks]" :key="i">
          <h3>{{ i ? '硬条件复核与决策去向' : '基础查询与补充贡献' }}（人）</h3>
          <div class="scroll" tabindex="0">
            <table>
              <thead>
                <tr>
                  <th>召回路</th>
                  <th v-for="[key, name] in fields" :key="key">{{ name }}</th>
                </tr>
              </thead>
              <tbody>
                <tr v-for="row in rows" :key="row.id" :title="row.reason || routeMethods[row.id]">
                  <th scope="row">
                    {{ row.id === 'all' ? '整体' : row.id + ' · ' + row.name }}
                    <small v-if="row.status !== 'completed'">{{ outcomes[row.status] }}</small>
                  </th>
                  <td v-for="[key] in fields" :key="key">{{ metric(row, key) }}</td>
                </tr>
              </tbody>
            </table>
          </div>
          <p v-if="!i">
            本路新增扣除本路基础命中，整体新增扣除八路全部基础命中，推荐新增取整体新增与最终名单的交集。整体行始终按全批计算。
          </p>
          <p v-else>复核通过包括待核放行。模型失败、缺少核心资料或未完成判断的人不进入名单。</p>
        </section>
      </template>
      <template v-else-if="tab === 'conditions'">
        <h3>逐项补充查询与核实（人）</h3>
        <div v-if="conditions.length" class="scroll" tabindex="0">
          <table>
            <thead>
              <tr>
                <th>条件</th>
                <th>来源</th>
                <th>命中</th>
                <th>基础重叠</th>
                <th>本路新增</th>
                <th>整体新增</th>
                <th>核实满足</th>
                <th>证据不足</th>
                <th>推荐新增</th>
              </tr>
            </thead>
            <tbody>
              <tr v-for="(q, i) in conditions" :key="i">
                <th class="phrase" scope="row">
                  {{ q.label }}<small v-if="q.reason">{{ q.reason }}</small>
                </th>
                <td>
                  {{ q.routeId || '仅核实' }}<small v-if="q.routeId">{{ outcomes[q.status] }}</small>
                </td>
                <td
                  v-for="(n, j) in [
                    q.hits,
                    q.overlap,
                    q.addedCount,
                    q.globalAdded,
                    q.supported,
                    q.unknown,
                    q.finalAdded,
                  ]"
                  :key="j"
                >
                  {{ count(n) }}
                </td>
              </tr>
            </tbody>
          </table>
        </div>
        <p v-else>本范围没有条件查询。</p>
        <p>同一请求可以关联多条条件。新增人数反映补充查询的贡献，不代表去掉某条条件后榜单的变化。</p>
      </template>
      <template v-else-if="tab === 'requests'">
        <h3>执行明细</h3>
        <p>每次请求单独应用五类硬条件和反馈排除。ES 在人才索引检索，Milvus 在 talent_vector 检索。</p>
        <p v-if="requests.some(q => q.materialCount != null)">
          属性覆盖人数按本批可查范围去重，表示有可比较的记录。满足岗位要求的人数见条件查询。
        </p>
        <div class="scroll" tabindex="0">
          <table>
            <thead>
              <tr>
                <th>来源</th>
                <th>查询内容</th>
                <th>状态</th>
                <th>上限</th>
                <th>读取行</th>
                <th>命中人数</th>
              </tr>
            </thead>
            <tbody>
              <tr v-for="q in requests" :key="q.queryId">
                <th scope="row">{{ q.routeId }} · {{ q.kind === 'base' ? '基础' : '补充' }}</th>
                <td class="phrase">
                  {{ q.requirementIds.map(label).join('、') || routeMethods[q.routeId] }}
                  <small v-if="q.materialCount != null">属性覆盖 {{ count(q.materialCount) }} 人</small>
                </td>
                <td class="phrase">
                  {{ outcomes[q.status] }}{{ q.truncated ? ' · 已截断' : ''
                  }}<small v-if="q.reason">{{ q.reason }}</small>
                </td>
                <td>{{ count(q.limit) }}</td>
                <td>{{ q.status === 'completed' ? count(q.depth) : '—' }}</td>
                <td>{{ count(q.hitCount) }}</td>
              </tr>
            </tbody>
          </table>
        </div>
      </template>
      <template v-else-if="stats.coverage">
        <h3>同口径可查资料 · {{ count(stats.coverage.scope) }} 人</h3>
        <p>下列覆盖人数各自去重。未覆盖的章节无法用正文检索，缺少记录的事实保留为待核。</p>
        <dl>
          <div v-for="(name, key) in sections" :key="key">
            <dt>{{ name }}</dt>
            <dd>{{ count(stats.coverage.sections[key]) }} 人</dd>
          </div>
          <div>
            <dt>已发布事实</dt>
            <dd>{{ count(stats.coverage.confirmedFacts) }} 人</dd>
          </div>
          <div>
            <dt>雇主行业码</dt>
            <dd>{{ count(stats.coverage.employerIndustry) }} 人</dd>
          </div>
          <div>
            <dt>可编码经历（不等于已入库）</dt>
            <dd>{{ count(stats.coverage.vectorInputs) }} 人</dd>
          </div>
        </dl>
      </template>
      <p v-else>此批次未返回资料覆盖统计。</p>
    </section>
  </RecordDrawer>
</template>
<style scoped>
.tabs,
.filter {
  display: flex;
  gap: 10px 20px;
  flex-wrap: wrap;
  align-items: center;
}
.tabs {
  padding: 0 20px;
}
.tabs button {
  background: transparent;
  color: var(--quiet);
  border: 0;
  border-bottom: 2px solid transparent;
  padding: 12px 0;
  cursor: pointer;
}
.tabs button[aria-pressed='true'] {
  color: var(--accent);
  border-color: currentColor;
  font-weight: var(--font-weight-bold);
}
.breakdowns {
  padding: 20px;
  font-variant-numeric: tabular-nums;
}
select {
  margin-left: 6px;
  color: var(--ink);
  padding: 6px;
  border: 1px solid var(--control-border);
  background: var(--paper);
}
h3 {
  margin: 22px 0 12px;
}
small,
.warning {
  display: block;
  margin-top: 4px;
  color: var(--candidate-orange);
}
p,
.filter span {
  color: var(--quiet);
}
.scroll {
  overflow-x: auto;
}
table {
  width: 100%;
  border-collapse: collapse;
  text-align: right;
  white-space: nowrap;
}
th,
td {
  border-bottom: 1px solid var(--soft-rule);
  padding: 9px 8px;
  font-weight: var(--font-weight-regular);
}
th:first-child {
  position: sticky;
  left: 0;
  text-align: left;
  background: var(--paper);
}
thead th,
thead th:first-child {
  background: var(--table-head);
}
tbody th,
tbody td:last-child {
  color: var(--accent);
  font-weight: var(--font-weight-semibold);
}
.phrase {
  white-space: normal;
  min-width: 9rem;
  max-width: 15rem;
  overflow-wrap: anywhere;
  text-align: left;
}
dl > div {
  display: flex;
  justify-content: space-between;
  padding: 10px;
  border-bottom: 1px solid var(--soft-rule);
}
dd {
  color: var(--accent);
  font-weight: var(--font-weight-bold);
}
</style>
