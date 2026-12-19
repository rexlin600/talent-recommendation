<script setup lang="ts">
import { computed } from 'vue'
import { count, funnelStages, usable, type Funnel } from './parallelPresentation'

const props = defineProps<{ stats: Funnel }>()
const overall = computed(() => props.stats.overall)
const stages = computed(() => (overall.value && usable(overall.value) ? funnelStages(overall.value) : []))
</script>

<template>
  <section v-if="overall" class="parallel-funnel" aria-label="推荐漏斗">
    <ol v-if="stages.length" class="stages" aria-label="去重后的各阶段人数">
      <li v-for="stage in stages" :key="stage.label">
        <span>{{ stage.label }}</span>
        <strong>{{ count(stage.value) }} <small>人</small></strong>
        <div class="track" aria-hidden="true">
          <i :style="{ width: (100 * stage.value) / Math.max(1, overall.distinct) + '%' }" />
        </div>
        <span class="note">{{ stage.note }}</span>
      </li>
    </ol>
    <p v-else class="note">{{ overall.reason || '暂无有效召回结果，请在漏斗明细中查看原因。' }}</p>
  </section>
</template>

<style scoped>
.parallel-funnel {
  margin: 0 20px 14px;
  container-type: inline-size;
  font-variant-numeric: tabular-nums;
}
.stages {
  margin: 0;
  padding: 10px 0;
  border-block: 1px solid var(--soft-rule);
  list-style: none;
}
.stages li {
  display: grid;
  grid-template-columns: 6.5em 5.5em minmax(8rem, 1fr) minmax(18em, 1.15fr);
  gap: 12px;
  align-items: center;
  padding: 5px 0;
}
strong {
  font-size: var(--font-size-emphasis);
  text-align: right;
  white-space: nowrap;
}
.note,
small {
  color: var(--quiet);
  font-size: var(--font-size-meta);
  font-weight: var(--font-weight-regular);
}
.track {
  height: 10px;
  background: var(--desk);
  border-radius: 2px;
}
.track i {
  display: block;
  height: 100%;
  background: color-mix(in srgb, var(--candidate-blue) 65%, var(--paper));
  border-radius: inherit;
}
li:last-child {
  color: var(--accent);
  font-weight: var(--font-weight-semibold);
}
li:last-child i {
  background: var(--accent);
}
@container (width < 37rem) {
  .stages li {
    grid-template-columns: 6.5em 1fr 5em;
    gap: 2px 8px;
  }
  strong {
    grid-column: 3;
    grid-row: 1;
  }
  .note {
    grid-column: 1 / -1;
  }
}
</style>
