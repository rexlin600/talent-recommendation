<script setup lang="ts">
import { computed, nextTick, onBeforeUnmount, onMounted, ref, watch } from 'vue'
import type { ProfileDimension } from '../../api/talents'

const props = defineProps<{ dimensions: ProfileDimension[] }>()
const selected = ref('')
const active = computed(() => props.dimensions.find(row => row.key === selected.value) ?? props.dimensions[0])
const colors = ['#26698d', '#35766b', '#755598', '#a24e53', '#886321', '#436fa3', '#407943']
const surface = ref<HTMLCanvasElement>()
const diagram = ref<HTMLElement>()
const axisButtons = ref<HTMLButtonElement[]>([])
let observer: ResizeObserver | undefined

function angle(i: number) { return -Math.PI / 2 + i * 2 * Math.PI / props.dimensions.length }
function point(i: number, radius: number) {
  return { x: 190 + Math.cos(angle(i)) * radius, y: 133 + Math.sin(angle(i)) * radius }
}
function labelPoint(i: number) {
  const radians = angle(i)
  return { x: 190 + Math.cos(radians) * 133, y: 133 + Math.sin(radians) * 103 }
}
function select(i: number, focus = false) {
  const row = props.dimensions[i]
  if (!row) return
  selected.value = row.key
  if (focus) axisButtons.value[i]?.focus()
}
function keydown(event: KeyboardEvent, index: number) {
  const length = props.dimensions.length
  const target = { ArrowRight: (index + 1) % length, ArrowDown: (index + 1) % length,
    ArrowLeft: (index - 1 + length) % length, ArrowUp: (index - 1 + length) % length,
    Home: 0, End: length - 1 }[event.key]
  if (target !== undefined) { event.preventDefault(); select(target, true) }
}

function draw() {
  const canvas = surface.value
  const context = canvas?.getContext('2d')
  if (!canvas || !context || !canvas.clientWidth || !props.dimensions.length) return
  const ratio = Math.min(window.devicePixelRatio || 1, 3)
  canvas.width = Math.round(canvas.clientWidth * ratio)
  canvas.height = Math.round(canvas.clientHeight * ratio)
  context.setTransform(canvas.width / 380, 0, 0, canvas.height / 266, 0, 0)
  context.lineJoin = 'round'
  const radius = 84
  function polygon(points: { x: number; y: number }[]) {
    if (!context) return
    context.beginPath()
    points.forEach((p, i) => i ? context.lineTo(p.x, p.y) : context.moveTo(p.x, p.y))
    context.closePath()
  }
  for (let level = 5; level >= 1; level--) {
    polygon(props.dimensions.map((_, i) => point(i, radius * level / 5)))
    context.fillStyle = level % 2 ? '#f3f7f6' : '#fbfdfc'
    context.fill()
    context.strokeStyle = '#c9d8d4'; context.lineWidth = .8; context.stroke()
  }
  props.dimensions.forEach((d, i) => {
    const end = point(i, radius)
    const center = point(i, 0)
    const tip = point(i, radius * (d.score ?? 0) / 5)
    const next = (i + 1) % props.dimensions.length
    const nextScore = props.dimensions[next]?.score
    const tint = colors[i % colors.length]!
    context.beginPath(); context.moveTo(center.x, center.y); context.lineTo(end.x, end.y)
    context.setLineDash(d.score == null ? [2, 3] : []); context.strokeStyle = '#a9bcb6'; context.stroke()
    context.setLineDash([])
    if (d.score == null) return
    if (nextScore != null) {
      const other = point(next, radius * nextScore / 5)
      polygon([center, tip, other]); context.fillStyle = tint + '38'; context.fill()
      context.beginPath(); context.moveTo(tip.x, tip.y); context.lineTo(other.x, other.y)
      context.strokeStyle = tint; context.lineWidth = 1.7; context.stroke()
    }
    context.beginPath(); context.moveTo(center.x, center.y); context.lineTo(tip.x, tip.y)
    context.strokeStyle = tint; context.lineWidth = d.key === active.value?.key ? 2.8 : 1.1; context.stroke()
    context.beginPath(); context.arc(tip.x, tip.y, d.key === active.value?.key ? 5.2 : 3.8, 0, Math.PI * 2)
    context.fillStyle = tint; context.fill()
    context.strokeStyle = '#fff'; context.lineWidth = 1.3; context.stroke()
  })
}
watch(() => props.dimensions, dims => {
  const preferred = dims.find(d => d.key === 'skill_method' && d.items.length)
    ?? dims.find(d => d.key === 'experience' && d.items.length) ?? dims.find(d => d.items.length) ?? dims[0]
  selected.value = preferred?.key ?? ''
  void nextTick(draw)
}, { immediate: true })
watch(selected, () => void nextTick(draw))
onMounted(() => {
  observer = new ResizeObserver(draw)
  if (diagram.value) observer.observe(diagram.value)
  draw()
})
onBeforeUnmount(() => observer?.disconnect())
</script>

<template>
  <section class="portrait-chart" aria-label="七维资料覆盖图">
    <div class="chart-heading"><span>每条来源明细计一次 · 覆盖等级 1–5</span></div>
    <div class="plot-and-facts">
      <div ref="diagram" class="diagram" role="group" aria-label="选择画像维度">
        <canvas ref="surface" aria-hidden="true"></canvas>
        <button v-for="(axis, i) in dimensions" :key="axis.key" ref="axisButtons" type="button"
          class="axis-button" :aria-pressed="axis.key === active?.key"
          :style="{ left: (labelPoint(i).x / 380 * 100) + '%', top: (labelPoint(i).y / 266 * 100) + '%', '--axis': colors[i % colors.length] }"
          :aria-label="axis.label + '，' + (axis.score == null ? '暂无证据' : '证据覆盖 ' + axis.score + ' 级')"
          @click="select(i)" @keydown="keydown($event, i)">
          <span>{{ axis.label }}</span><small>{{ axis.score == null ? '暂无' : axis.score + ' 级' }}</small>
        </button>
      </div>
      <div v-if="active" :key="active.key" class="axis-detail" aria-live="polite">
        <div class="axis-heading"><h4>{{ active.label }}</h4><span>{{ active.items.length }} 项</span></div>
        <p class="basis">{{ active.basis }}</p>
        <p v-if="active.items.length" class="coverage-note">在上方证据记录中可按关键词查找相关材料。</p>
      </div>
    </div>
  </section>
</template>

<style scoped>
.portrait-chart { min-width: 0; background: var(--paper); border: 1px solid var(--rule); border-radius: 8px; overflow: clip; }
.chart-heading, .axis-heading { display: flex; flex-wrap: wrap; align-items: baseline; justify-content: space-between; gap: 5px 12px; }
.chart-heading { padding: 10px 13px; border-bottom: 1px solid var(--soft-rule); }
.chart-heading h3, .axis-heading h4 { margin: 0; }
.chart-heading span, .axis-heading span, .basis { color: var(--quiet); font-size: var(--font-size-caption); }
.plot-and-facts { display: grid; grid-template-columns: minmax(235px, 1fr) minmax(0, 1.12fr); }
.diagram { position: relative; width: min(100%, 420px); aspect-ratio: 380 / 266; align-self: start; justify-self: center; }
.diagram canvas { display: block; width: 100%; height: 100%; }
.axis-button { position: absolute; transform: translate(-50%, -50%); display: grid; justify-items: center; gap: 1px; min-width: 50px; padding: 3px 5px; border: 1px solid transparent; border-radius: 5px; color: var(--axis); background: transparent; cursor: pointer; font-size: var(--font-size-meta); font-weight: var(--font-weight-semibold); white-space: nowrap; }
.axis-button:hover, .axis-button[aria-pressed='true'] { border-color: var(--axis); background: var(--paper); }
.axis-button small { font-size: var(--font-size-caption); font-weight: var(--font-weight-medium); }
.axis-detail { min-width: 0; padding: 13px; border-inline-start: 1px solid var(--soft-rule); }
.basis { margin: 3px 0 8px; }
.coverage-note { margin: 6px 0 0; font-size: var(--font-size-meta); color: var(--quiet); }
@container (max-width: 600px) {
  .plot-and-facts { grid-template-columns: minmax(0, 1fr); }
  .axis-detail { border: 0; border-top: 1px solid var(--soft-rule); }
  .axis-button { padding: 5px; }
}
</style>
