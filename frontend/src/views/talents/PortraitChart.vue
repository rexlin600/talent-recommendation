<script setup lang="ts">
import { nextTick, onBeforeUnmount, onMounted, ref, watch } from 'vue'
import { portraitDimensionPalette as colors } from './talentPresentation'

const props = defineProps<{ scores: { key: string; label: string; score: number; count: number }[] }>()
const surface = ref<HTMLCanvasElement>()
const diagram = ref<HTMLElement>()
let observer: ResizeObserver | undefined

function angle(i: number) {
  return -Math.PI / 2 + (i * 2 * Math.PI) / props.scores.length
}
function point(i: number, radius: number) {
  return { x: 190 + Math.cos(angle(i)) * radius, y: 133 + Math.sin(angle(i)) * radius }
}
function labelPoint(i: number) {
  const radians = angle(i)
  return { x: 190 + Math.cos(radians) * 133, y: 133 + Math.sin(radians) * 103 }
}
function draw() {
  const canvas = surface.value
  const context = canvas?.getContext('2d')
  if (!canvas || !context || !canvas.clientWidth || !props.scores.length) return
  const ratio = Math.min(window.devicePixelRatio || 1, 3)
  canvas.width = Math.round(canvas.clientWidth * ratio)
  canvas.height = Math.round(canvas.clientHeight * ratio)
  context.setTransform(canvas.width / 380, 0, 0, canvas.height / 266, 0, 0)
  context.lineJoin = 'round'
  const radius = 84
  function polygon(points: { x: number; y: number }[]) {
    if (!context) return
    context.beginPath()
    points.forEach((p, i) => (i ? context.lineTo(p.x, p.y) : context.moveTo(p.x, p.y)))
    context.closePath()
  }
  for (let level = 5; level >= 1; level--) {
    polygon(props.scores.map((_, i) => point(i, (radius * level) / 5)))
    context.fillStyle = level % 2 ? '#f3f7f6' : '#fbfdfc'
    context.fill()
    context.strokeStyle = '#c9d8d4'
    context.lineWidth = 0.8
    context.stroke()
  }
  props.scores.forEach((axis, i) => {
    const end = point(i, radius)
    const center = point(i, 0)
    const tip = point(i, radius * axis.score)
    const next = (i + 1) % props.scores.length
    const nextAxis = props.scores[next]!
    const tint = colors[i % colors.length]!
    context.beginPath()
    context.moveTo(center.x, center.y)
    context.lineTo(end.x, end.y)
    context.setLineDash(axis.count ? [] : [2, 3])
    context.strokeStyle = '#a9bcb6'
    context.stroke()
    context.setLineDash([])
    if (!axis.count) return
    if (nextAxis.count) {
      const other = point(next, radius * nextAxis.score)
      polygon([center, tip, other])
      context.fillStyle = tint + '38'
      context.fill()
      context.beginPath()
      context.moveTo(tip.x, tip.y)
      context.lineTo(other.x, other.y)
      context.strokeStyle = tint
      context.lineWidth = 1.7
      context.stroke()
    }
    context.beginPath()
    context.moveTo(center.x, center.y)
    context.lineTo(tip.x, tip.y)
    context.strokeStyle = tint
    context.lineWidth = 1.6
    context.stroke()
    context.beginPath()
    context.arc(tip.x, tip.y, 3.8, 0, Math.PI * 2)
    context.fillStyle = tint
    context.fill()
    context.strokeStyle = '#fff'
    context.lineWidth = 1.3
    context.stroke()
  })
}
watch(
  () => props.scores,
  () => void nextTick(draw),
)
onMounted(() => {
  observer = new ResizeObserver(draw)
  if (diagram.value) observer.observe(diagram.value)
  draw()
})
onBeforeUnmount(() => observer?.disconnect())
</script>

<template>
  <section class="portrait-chart" aria-label="七维画像">
    <div ref="diagram" class="diagram" role="group" aria-label="画像维度">
      <canvas ref="surface" aria-hidden="true"></canvas>
      <div
        v-for="(axis, i) in scores"
        :key="axis.key"
        :data-axis="axis.key"
        class="axis-label"
        :title="!axis.count ? '暂无证据' : `${axis.count} 条画像事实`"
        :style="{
          left: (labelPoint(i).x / 380) * 100 + '%',
          top: (labelPoint(i).y / 266) * 100 + '%',
          color: colors[i % colors.length],
        }"
      >
        <span>{{ axis.label }}</span
        ><small>{{ axis.count ? `${Math.round(axis.score * 5)} 级` : '—' }}</small>
      </div>
    </div>
  </section>
</template>

<style scoped>
.portrait-chart {
  min-width: 0;
  width: 100%;
  justify-self: center;
  align-self: start;
}
.diagram {
  position: relative;
  width: min(100%, 268px);
  aspect-ratio: 380 / 266;
  margin-inline: auto;
}
.diagram canvas {
  display: block;
  width: 100%;
  height: 100%;
}
.axis-label {
  position: absolute;
  transform: translate(-50%, -50%);
  display: grid;
  justify-items: center;
  gap: 1px;
  font-size: var(--font-size-meta);
  font-weight: var(--font-weight-semibold);
  white-space: nowrap;
  line-height: var(--line-height-compact);
}
.axis-label small {
  color: var(--quiet);
  font-size: var(--font-size-caption);
  font-weight: var(--font-weight-medium);
}
</style>
