<script setup lang="ts">
import { computed } from 'vue'
import type { ProfileFacet } from '../../api/talents'
import { dimensionColor, portraitDimensions } from './talentPresentation'

const props = defineProps<{ facets: ProfileFacet[] }>()
const center = 50
const radius = 23

function point(i: number, r: number) {
  const angle = -Math.PI / 2 + i * 2 * Math.PI / portraitDimensions.length
  return { x: +(center + Math.cos(angle) * r).toFixed(2), y: +(center + Math.sin(angle) * r).toFixed(2) }
}
const scoreOf = (key: string) => props.facets.find(facet => facet.key === key)?.score ?? null
const rings = computed(() => Array.from({ length: 5 }, (_, level) => ({
  key: level + 1,
  alt: (level + 1) % 2 === 0,
  points: portraitDimensions.map((_, i) => {
    const p = point(i, radius * (level + 1) / 5)
    return `${p.x},${p.y}`
  }).join(' '),
})))
const axes = computed(() => portraitDimensions.map((_, i) => point(i, radius)))
const shape = computed(() => portraitDimensions.map((d, i) => {
  if (scoreOf(d.key) == null) return `${center},${center}`
  const p = axes.value[i]!
  return `${p.x},${p.y}`
}).join(' '))
const label = computed(() => portraitDimensions
  .map(d => `${d.title} ${scoreOf(d.key) == null ? '资料缺失' : `证据 ${scoreOf(d.key)} 级`}`).join('，'))
</script>

<template>
  <span class="talent-radar">
    <!-- 七维证据覆盖小雷达：等级只说明资料多少，不参与匹配打分 -->
    <svg width="62" height="62" viewBox="0 0 100 100" role="img" :aria-label="'七维证据覆盖：' + label">
      <polygon v-for="ring in rings" :key="ring.key" :points="ring.points" class="ring" :class="{ alt: ring.alt }" />
      <line v-for="(p, i) in axes" :key="'axis' + i" x1="50" y1="50" :x2="p.x" :y2="p.y" class="axis-line" />
      <polygon :points="shape" class="shape" />
      <circle v-for="(d, i) in portraitDimensions" :key="d.key" v-show="scoreOf(d.key) != null"
        :cx="axes[i]!.x" :cy="axes[i]!.y" r="2" :fill="dimensionColor(d.key)" stroke="#fff" stroke-width=".7" />
    </svg>
    <span class="dots" aria-hidden="true">
      <i v-for="d in portraitDimensions" :key="d.key"
        :style="{ background: scoreOf(d.key) == null ? 'var(--soft-rule)' : dimensionColor(d.key) }"
        :title="d.title + (scoreOf(d.key) == null ? '资料缺失' : `：证据 ${scoreOf(d.key)} 级`)" />
    </span>
  </span>
</template>

<style scoped>
.talent-radar { display: grid; gap: 5px; justify-items: start; }
svg { display: block; }
.ring { fill: #f7f9fb; stroke: var(--soft-rule); stroke-width: .6; }
.ring.alt { fill: #eef1f5; }
.axis-line { stroke: var(--rule); stroke-width: .6; }
.shape { fill: color-mix(in srgb, var(--accent) 16%, transparent); stroke: var(--accent); stroke-width: 1.1; stroke-linejoin: round; }
.dots { display: flex; gap: 3px; }
.dots i { width: 8px; height: 5px; border-radius: 2px; }
</style>
