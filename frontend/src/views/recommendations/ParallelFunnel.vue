<script setup lang="ts">
import { computed } from 'vue'
import { count, grouped, outcomes, routeMethods, steps, usable, type Funnel } from './parallelPresentation'

const props = defineProps<{ stats: Funnel }>()
const rows = computed(() => grouped(props.stats).flatMap(({ group, routes }) => [group, ...routes]))
const overall = computed(() => props.stats.overall)
</script>

<template>
  <section v-if="overall" class="parallel-funnel" aria-label="四组八路推荐漏斗">
    <div class="stages">
      <div v-for="([key, name, unit], index) in steps" :key="key">
        <span>{{ name }}</span>
        <div>
          <strong>{{ count(overall[key]) }}</strong> {{ unit }}
        </div>
        <small v-if="index === 0">路内先去重</small>
        <small v-else-if="index === 1">重复 {{ count(overall.hits - overall.distinct) }} 次</small>
        <small v-else-if="index === 2">待核放行 {{ count(overall.allowedUnknown) }} 人</small>
        <small v-else-if="index === 3">失败 {{ count(overall.failed) }} 人</small>
        <small v-else>上限 500 人</small>
      </div>
    </div>
    <div class="matrix" tabindex="0" role="region" aria-label="按来源对比各层人数">
      <table>
        <thead>
          <tr>
            <th scope="col">组别与召回路</th>
            <th v-for="[key, name, unit] in steps" :key="key" scope="col">{{ name }}（{{ unit }}）</th>
          </tr>
        </thead>
        <tbody>
          <tr
            v-for="row in rows"
            :key="row.id"
            :class="{ group: row.id.length === 1 }"
            :title="row.reason || routeMethods[row.id]"
          >
            <th scope="row">
              <b>{{ row.id }}</b
              >{{ row.name }}
              <small v-if="row.status !== 'completed'">{{ outcomes[row.status] }}</small>
            </th>
            <td v-for="[key] in steps" :key="key">
              <template v-if="usable(row)">
                <i v-if="row[key]" :style="{ width: (100 * row[key]) / Math.max(1, overall.hits) + '%' }"></i>
                <span>{{ count(row[key]) }}</span>
              </template>
              <template v-else>—</template>
            </td>
          </tr>
        </tbody>
      </table>
    </div>
    <footer>
      <span>每路按人计一次，组内与整体分别去重。各路最终推荐可重叠。</span>
      <strong v-if="overall.globalAdded != null"
        >补充查询新增 {{ count(overall.globalAdded) }} 人 · 进入名单
        {{ count(overall.finalAdded) }} 人</strong
      >
      <span v-else>新增人数不可比较 · {{ stats.comparisonReason }}</span>
    </footer>
  </section>
</template>

<style scoped>
.parallel-funnel {
  margin: 0 20px 16px;
  min-width: 0;
  font-variant-numeric: tabular-nums;
  container-type: inline-size;
}
.stages {
  display: grid;
  grid-template-columns: repeat(5, minmax(0, 1fr));
  padding: 12px 0;
  background: var(--accent-soft);
  border-block: 1px solid var(--rule);
}
.stages > div {
  text-align: center;
  font-size: var(--font-size-meta);
}
.stages > div + div {
  border-left: 1px solid var(--rule);
}
.stages strong {
  color: var(--accent);
  font-size: var(--font-size-metric);
}
small,
footer {
  font-size: var(--font-size-caption);
  color: var(--quiet);
}
.matrix {
  overflow-x: auto;
}
table {
  width: 100%;
  min-width: 36rem;
  border-collapse: collapse;
  text-align: right;
  white-space: nowrap;
  font-size: var(--font-size-body);
}
th,
td {
  padding: 5px 10px;
  border-bottom: 1px solid var(--soft-rule);
  font-weight: var(--font-weight-regular);
}
thead th {
  padding-block: 8px;
  color: var(--quiet);
  font-size: var(--font-size-meta);
}
th:first-child {
  text-align: left;
  position: sticky;
  left: 0;
  z-index: 1;
  background: var(--paper);
}
th b {
  display: inline-block;
  width: 2rem;
  margin-left: 13px;
  color: var(--quiet);
}
th small {
  margin-left: 6px;
  color: var(--candidate-orange);
}
td {
  position: relative;
  min-width: 12%;
}
td span {
  position: relative;
}
td i {
  position: absolute;
  right: 0;
  top: 17%;
  bottom: 17%;
  background: var(--accent);
  opacity: 0.1;
}
td:last-child {
  color: var(--accent);
  font-weight: var(--font-weight-bold);
}
.group :is(th, td) {
  background: var(--desk);
  font-weight: var(--font-weight-semibold);
}
.group b {
  margin-left: 0;
  color: var(--accent);
}
.group i {
  display: none;
}
footer {
  display: flex;
  flex-wrap: wrap;
  justify-content: space-between;
  gap: 6px;
  padding-top: 8px;
}
footer strong {
  color: var(--accent);
}
@container (max-width: 30rem) {
  .stages small {
    display: none;
  }
  .stages strong {
    font-size: var(--font-size-emphasis);
  }
  .stages span {
    display: flex;
    align-items: center;
    justify-content: center;
    font-size: var(--font-size-caption);
    min-height: 2.9em;
  }
  .stages > div {
    padding-inline: 4px;
  }
}
</style>
