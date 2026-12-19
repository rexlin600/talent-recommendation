<script setup lang="ts">
import { computed } from 'vue'
import RecordDrawer from '../../components/management/RecordDrawer.vue'
import {
  count,
  funnelNotices,
  grouped,
  outcomes,
  routeMethods,
  usable,
  type Funnel,
  type Slice,
} from './parallelPresentation'

const props = defineProps<{ stats: Funnel; time?: string | null }>()
defineEmits<{ close: [] }>()
const groups = computed(() => grouped(props.stats))
const total = computed(() => props.stats.overall)
const columns = [
  ['distinct', '召回'],
  ['qualified', '资格通过'],
  ['supportedCore', '职责有据'],
  ['recommended', '推荐'],
  ['exclusiveSelected', '独有推荐'],
] as const

function metric(row: Slice, key: (typeof columns)[number][0]) {
  return usable(row) ? count(row[key]) : '—'
}
const notices = computed(() => funnelNotices(props.stats))
</script>

<template>
  <RecordDrawer open expandable title="漏斗明细" :subtitle="time || undefined" @close="$emit('close')">
    <section class="breakdowns" aria-label="多路召回对比">
      <header>
        <h3>多路召回对比</h3>
        <span>单位为人</span>
      </header>
      <table aria-label="各组与各路召回人数">
        <thead>
          <tr>
            <th scope="col">召回来源</th>
            <th v-for="[key, name] in columns" :key="key" scope="col">
              <span>{{ name.slice(0, 2) }}</span
              ><span v-if="name.length > 2">{{ name.slice(2) }}</span>
            </th>
          </tr>
        </thead>
        <tbody v-for="{ group, routes } in groups" :key="group.id">
          <tr class="group">
            <th scope="rowgroup">{{ group.name }}</th>
            <td v-for="[key] in columns" :key="key">{{ metric(group, key) }}</td>
          </tr>
          <tr v-for="row in routes" :key="row.id" class="route" :class="{ inactive: !usable(row) }">
            <th scope="row" :title="routeMethods[row.id]">
              <span class="route-id">{{ row.id }}</span
              >{{ row.name }}
              <small v-if="row.status !== 'completed'" :class="row.status">{{ outcomes[row.status] }}</small>
            </th>
            <template v-if="usable(row)">
              <td
                v-for="[key] in columns"
                :key="key"
                :class="{ selected: key === 'recommended' && row.recommended > 0 }"
              >
                <div v-if="key === 'distinct' && total?.distinct" class="magnitude">
                  <span aria-hidden="true"
                    ><i :style="{ width: (100 * row.distinct) / total.distinct + '%' }"
                  /></span>
                  {{ metric(row, key) }}
                </div>
                <template v-else>{{ metric(row, key) }}</template>
              </td>
            </template>
            <td v-else :colspan="columns.length" class="reason">{{ row.reason || '—' }}</td>
          </tr>
        </tbody>
        <tfoot v-if="total">
          <tr>
            <th scope="row">整体去重</th>
            <td v-for="[key] in columns" :key="key">{{ metric(total, key) }}</td>
          </tr>
        </tfoot>
      </table>
      <p>
        各组和整体分别去重。职责有据指至少一项核心职责得分，仅作参考。独有推荐指仅由该组或该路找到并入选的人。横线表示无法比较。
      </p>
      <p v-if="total?.verified && total.singleCore != null && total.zeroScore != null">
        计分 {{ count(total.verified) }} 人，其中
        <b>{{ count(total.singleCore) }}</b> 人只有一项核心职责得分，
        <b>{{ count(total.zeroScore) }}</b> 人总分为零。零分也参与排序。
      </p>
      <p v-if="total?.globalAdded">
        补充条件额外找到 <b>{{ count(total.globalAdded) }}</b> 人<template v-if="total.finalAdded != null"
          >，其中 <b>{{ count(total.finalAdded) }}</b> 人入选</template
        >。
      </p>
      <ul v-if="notices.length" class="warnings">
        <li v-for="notice in notices" :key="notice">{{ notice }}</li>
      </ul>
    </section>
  </RecordDrawer>
</template>

<style scoped>
.breakdowns {
  padding: 18px 22px 24px;
  font-variant-numeric: tabular-nums;
  container-type: inline-size;
}
header {
  display: flex;
  align-items: baseline;
  justify-content: space-between;
  margin-bottom: 10px;
}
h3 {
  font-size: var(--font-size-section);
  margin: 0;
}
header span,
p,
.inactive,
small {
  color: var(--quiet);
  font-size: var(--font-size-meta);
}
table {
  width: 100%;
  border-spacing: 0;
  table-layout: fixed;
}
th,
td {
  text-align: right;
  padding: 10px 8px;
  border-bottom: 1px solid var(--soft-rule);
  overflow-wrap: anywhere;
}
th:first-child {
  width: 32%;
  text-align: left;
}
thead th {
  font-weight: var(--font-weight-medium);
  color: var(--quiet);
}
thead span {
  display: inline-block;
  white-space: nowrap;
}
.magnitude {
  display: grid;
  grid-template-columns: minmax(0, 1fr) 3.5ch;
  gap: 8px;
  align-items: center;
}
.magnitude span {
  height: 5px;
  background: var(--soft-rule);
}
.magnitude i {
  display: block;
  height: 100%;
  background: color-mix(in srgb, var(--candidate-blue) 65%, var(--paper));
}
.group {
  background: var(--desk);
  font-weight: var(--font-weight-semibold);
}
.route th {
  font-weight: var(--font-weight-regular);
}
.route-id {
  color: var(--quiet);
  margin-right: 8px;
  font-size: var(--font-size-meta);
}
small {
  display: block;
  margin-left: 2em;
}
.reason {
  text-align: left;
}
.selected,
b,
tfoot {
  color: var(--accent);
  font-weight: var(--font-weight-bold);
}
tfoot {
  background: var(--accent-soft);
}
p {
  margin: 12px 0 0;
  line-height: var(--line-height-body);
}
.warnings,
.failed,
.partial {
  color: var(--candidate-orange);
}
.warnings {
  padding: 12px 0 0 1.2em;
  border-top: 1px solid var(--soft-rule);
}
@container (width < 40rem) {
  .magnitude {
    display: block;
  }
  .magnitude span {
    display: none;
  }
}
@container (width < 34rem) {
  th,
  td {
    padding: 8px 2px;
    font-size: var(--font-size-meta);
  }
  th:first-child {
    width: 34%;
  }
  .route-id {
    display: block;
  }
  thead th:not(:first-child) span {
    display: block;
  }
  small {
    margin: 0;
  }
}
@media (max-width: 560px) {
  .breakdowns {
    padding: 12px;
  }
}
</style>
