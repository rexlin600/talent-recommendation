<script setup lang="ts">
import { computed } from 'vue'
import type { ProfileDimension, ProfileRiskCheck } from '../../api/talents'
import { sharedPortraitDimensions, sharedRiskDimension } from '../../domain/sharedPortrait'
import { dimensionColor } from './talentPresentation'

const props = defineProps<{ dimensions: ProfileDimension[]; risk: ProfileRiskCheck[]; assessedOn?: string; ruleVersion?: string }>()
const emit = defineEmits<{ jump: [chapter: string] }>()

const titleFor = (d: ProfileDimension) => sharedPortraitDimensions.find(item => item.key === d.key)?.title ?? d.label

const center = 50
const radius = 33
function point(i: number, r: number) {
  const angle = -Math.PI / 2 + i * 2 * Math.PI / props.dimensions.length
  return { x: center + Math.cos(angle) * r, y: center + Math.sin(angle) * r }
}
const rings = computed(() => Array.from({ length: 5 }, (_, level) => ({
  key: level + 1,
  alt: (level + 1) % 2 === 0,
  points: props.dimensions.map((_, i) => {
    const p = point(i, radius * (level + 1) / 5)
    return `${p.x.toFixed(2)},${p.y.toFixed(2)}`
  }).join(' '),
})))
const axes = computed(() => props.dimensions.map((_, i) => point(i, radius)))
const shape = computed(() => props.dimensions.map((d, i) => {
  if (d.score == null) return `${center},${center}`
  const p = axes.value[i]!
  return `${p.x.toFixed(2)},${p.y.toFixed(2)}`
}).join(' '))
const label = computed(() => props.dimensions
  .map(d => `${titleFor(d)} ${d.score == null ? '暂无证据' : `证据 ${d.score} 级`}`).join('，'))

/** 轴标签放在雷达外围；范围与原型一致，避免标签被裁剪。 */
const axisLabels = computed(() => props.dimensions.map((d, i) => {
  const angle = -Math.PI / 2 + i * 2 * Math.PI / props.dimensions.length
  return {
    d,
    left: `${Math.min(85, Math.max(15, 50 + Math.cos(angle) * 42)).toFixed(1)}%`,
    top: `${Math.min(88, Math.max(12, 50 + Math.sin(angle) * 42)).toFixed(1)}%`,
  }
}))
const statusLabels = { triggered: '已识别', not_triggered: '未命中', insufficient: '资料不足' } as const
</script>

<template>
  <aside class="portrait-hub">
    <section class="hub-card" aria-label="七维证据覆盖导航">
      <h3>证据覆盖<small>七个基础维度 · 1–5 级</small></h3>
      <div v-if="dimensions.length" class="radar" role="group" aria-label="点击维度跳到对应分块">
        <svg viewBox="0 0 100 100" role="img" :aria-label="'七维证据覆盖：' + label">
          <polygon v-for="ring in rings" :key="ring.key" :points="ring.points" class="ring" :class="{ alt: ring.alt }" />
          <line v-for="(p, i) in axes" :key="'axis' + i" x1="50" y1="50" :x2="p.x.toFixed(2)" :y2="p.y.toFixed(2)" class="axis-line" />
          <polygon :points="shape" class="shape" />
          <template v-for="(d, i) in dimensions" :key="d.key">
            <circle v-if="d.score != null" :cx="axes[i]!.x.toFixed(2)" :cy="axes[i]!.y.toFixed(2)" r="2" :fill="dimensionColor(d.key)" stroke="#fff" stroke-width=".8" />
          </template>
        </svg>
        <button v-for="{ d, left, top } in axisLabels" :key="d.key" type="button" class="axis-button"
          :style="{ left, top, '--axis': dimensionColor(d.key) }" :aria-label="`跳到 ${titleFor(d)}`"
          @click="emit('jump', 'facts-' + d.key)">
          <span>{{ titleFor(d) }}</span><small>{{ d.score == null ? '暂无' : d.score + ' 级' }}</small>
        </button>
      </div>
      <p v-else class="hub-cap">本版暂无维度明细。</p>
      <p class="hub-cap">覆盖等级只说明资料多少，不代表能力高低，也不参与匹配打分。</p>
    </section>
    <section v-if="risk.length" class="hub-card" :aria-label="sharedRiskDimension.title + '快览'">
      <h3>{{ sharedRiskDimension.title }}<small>独立派生</small></h3>
      <div class="risk-quick">
        <button v-for="check in risk" :key="check.key" type="button" class="risk-row"
          :data-status="check.status" :aria-label="`查看${check.label}的判定明细`" @click="emit('jump', 'risk-assessment')">
          <b>{{ check.label }}</b>
          <span class="risk-state">{{ statusLabels[check.status] }}</span>
        </button>
      </div>
      <p class="hub-cap left">评估日 {{ assessedOn }} · 规则 {{ ruleVersion }} · 仅供核实，不作淘汰门槛或扣分项。</p>
    </section>
  </aside>
</template>

<style scoped>
.portrait-hub { display: grid; gap: 12px; align-content: start; min-width: 0; position: sticky; top: 0;
  /* 侧栏窄列放一列；抽屉全宽堆叠时雷达与风险快览并排，节省纵向空间 */
  grid-template-columns: repeat(auto-fit, minmax(min(100%, 290px), 1fr)); }
.hub-card { background: var(--paper); border: 1px solid var(--rule); border-radius: 8px; padding: 12px 14px; }
.hub-card h3 { margin: 0; display: flex; flex-wrap: wrap; justify-content: space-between; align-items: baseline; gap: 4px 10px; font-size: var(--font-size-subheading); color: var(--ink); }
.hub-card h3 small { font-weight: var(--font-weight-regular); color: var(--quiet); font-size: var(--font-size-caption); }
.radar { position: relative; width: min(100%, 236px); aspect-ratio: 1; margin: 8px auto 0; }
.radar svg { position: absolute; inset: 14%; width: 72%; height: 72%; }
.ring { fill: #f7f9fb; stroke: var(--soft-rule); stroke-width: .6; }
.ring.alt { fill: #eef1f5; }
.axis-line { stroke: var(--rule); stroke-width: .6; }
.shape { fill: color-mix(in srgb, var(--accent) 15%, transparent); stroke: var(--accent); stroke-width: 1.1; stroke-linejoin: round; }
.axis-button { position: absolute; transform: translate(-50%, -50%); display: grid; justify-items: center; gap: 1px; padding: 2px 6px; border: 1px solid transparent; border-radius: 6px; color: var(--axis); background: transparent; cursor: pointer; font-size: var(--font-size-caption); font-weight: var(--font-weight-semibold); white-space: nowrap; text-align: center; line-height: var(--line-height-compact); }
.axis-button:hover { border-color: var(--axis); background: var(--paper); box-shadow: 0 1px 4px color-mix(in srgb, var(--ink) 14%, transparent); }
.axis-button small { font-weight: var(--font-weight-medium); color: var(--quiet); }
.hub-cap { margin: 8px 0 0; text-align: center; color: var(--quiet); font-size: var(--font-size-caption); line-height: var(--line-height-body); }
.hub-cap.left { text-align: start; }
.risk-quick { display: grid; gap: 6px; margin-top: 8px; }
.risk-row { display: flex; align-items: center; justify-content: space-between; gap: 8px; padding: 6px 10px; border: 1px solid var(--soft-rule); border-radius: 7px; background: var(--paper); cursor: pointer; text-align: start; }
.risk-row:hover { border-color: var(--rule); background: var(--desk); }
.risk-row b { font-size: var(--font-size-body); color: var(--ink); font-weight: var(--font-weight-semibold); }
.risk-row[data-status='triggered'] { border-color: color-mix(in srgb, var(--candidate-red) 34%, var(--paper)); background: color-mix(in srgb, var(--candidate-red) 5%, var(--paper)); }
.risk-state { padding: 1px 7px; border-radius: 999px; font-size: var(--font-size-caption); font-weight: var(--font-weight-semibold); white-space: nowrap; }
.risk-row[data-status='triggered'] .risk-state { color: var(--candidate-red); background: color-mix(in srgb, var(--candidate-red) 10%, var(--paper)); }
.risk-row[data-status='not_triggered'] .risk-state { color: var(--candidate-teal); background: var(--accent-soft); }
.risk-row[data-status='insufficient'] .risk-state { color: var(--candidate-orange); background: color-mix(in srgb, var(--candidate-orange) 9%, var(--paper)); }
@container (max-width: 980px) {
  .portrait-hub { position: static; }
}
</style>
