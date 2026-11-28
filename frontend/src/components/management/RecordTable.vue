<script setup lang="ts" generic="T extends { id: string }">
import { computed, onBeforeUnmount, onMounted, ref, useId } from 'vue'
import { ArrowLeft, ArrowRight, Files } from '@element-plus/icons-vue'

type Column = { key: string; label: string; width: number; minWidth?: number; grow?: boolean }
interface Layout { order: string[]; widths: Record<string, number> }
type DropSide = 'before' | 'after'
const minColumnWidth = 76
const maxColumnWidth = 2400
const checkboxWidth = 32
const props = defineProps<{
  tableId: string
  columns: Column[]
  rows: T[]
  total: number
  empty: string
  label: string
  busy?: boolean
}>()
const page = defineModel<number>('page', { required: true })
const pageSize = defineModel<number>('pageSize', { required: true })
const selected = defineModel<string[]>('selected')
const storageKey = 'recruitment-table-' + props.tableId
const defaults = () => ({ order: props.columns.map(col => col.key), widths: {} })
const layout = ref<Layout>(defaults())
const settingsOpen = ref(false)
const settingsId = useId()
const dragKey = ref('')
const dropTarget = ref<{ key: string; side: DropSide }>()
const resizing = ref('')
const tableViewport = ref<HTMLElement>()
const viewportWidth = ref(0)
let viewportObserver: ResizeObserver | undefined
const pageCount = computed(() => Math.max(1, Math.ceil(props.total / pageSize.value)))
const columns = computed(() => layout.value.order.flatMap(key => props.columns.find(column => column.key === key) ?? []))
const renderedWidths = computed(() => {
  const space = viewportWidth.value - (selected.value ? checkboxWidth : 0)
  const savedWidths = layout.value.widths
  const total = columns.value.reduce((sum, column) => sum + (savedWidths[column.key] ?? column.width), 0)
  const automatic = columns.value.filter(column => savedWidths[column.key] === undefined)
  const growing = automatic.filter(column => column.grow)
  const growColumns = growing.length ? growing : automatic
  const growWidth = growColumns.reduce((sum, column) => sum + column.width, 0)
  const shrinkRoom = (column: Column) => column.width - (column.minWidth ?? column.width)
  const shrinkWidth = automatic.reduce((sum, column) => sum + shrinkRoom(column), 0)
  const shrink = shrinkWidth ? Math.min(1, Math.max(0, total - space) / shrinkWidth) : 0
  const excess = growWidth ? Math.max(0, space - total) / growWidth : 0

  return Object.fromEntries(columns.value.map(column => {
    const growth = growColumns.includes(column) ? column.width * excess : 0
    return [column.key, savedWidths[column.key] ?? column.width - shrinkRoom(column) * shrink + growth]
  }))
})
const tableWidth = computed(() => (selected.value ? checkboxWidth : 0) + columns.value.reduce((sum, column) => sum + width(column), 0))
const selectedCount = computed(() => props.rows.filter(row => selected.value?.includes(row.id)).length)
const allSelected = computed(() => props.rows.length > 0 && selectedCount.value === props.rows.length)
const width = (column: Column) => renderedWidths.value[column.key] ?? column.width

onMounted(() => {
  const viewport = tableViewport.value
  if (!viewport) return
  const measure = () => { viewportWidth.value = viewport.clientWidth }
  measure()
  viewportObserver = new ResizeObserver(measure)
  viewportObserver.observe(viewport)
})
onBeforeUnmount(() => viewportObserver?.disconnect())

try {
  const saved: Partial<Layout> | null = JSON.parse(localStorage.getItem(storageKey) ?? 'null')
  if (Array.isArray(saved?.order)) {
    const keys = defaults().order
    const order = [...new Set(saved.order.filter(key => keys.includes(key)))]
    for (const [index, key] of keys.entries()) {
      if (order.includes(key)) continue
      const previous = keys[index - 1]
      order.splice(previous === undefined ? 0 : order.indexOf(previous) + 1, 0, key)
    }
    layout.value.order = order
    for (const key of keys) {
      const size = saved.widths?.[key]
      if (typeof size === 'number' && size >= minColumnWidth && size <= maxColumnWidth) layout.value.widths[key] = size
    }
  }
} catch { /* Use default columns when layout preferences are unavailable. */ }

function persist() {
  try { localStorage.setItem(storageKey, JSON.stringify(layout.value)) } catch { /* Preferences remain available on this page. */ }
}

function reset() {
  layout.value = defaults()
  persist()
}

function move(source: string, target: string, side: DropSide) {
  const order = layout.value.order
  if (source === target || !order.includes(source) || !order.includes(target)) return
  const next = order.filter(key => key !== source)
  next.splice(next.indexOf(target) + (side === 'after' ? 1 : 0), 0, source)
  layout.value.order = next
  persist()
}

function startDrag(event: DragEvent, key: string) {
  if (resizing.value || (event.target as HTMLElement).closest('.column-resizer')) {
    event.preventDefault()
    return
  }
  dragKey.value = key
  event.dataTransfer?.setData('text/plain', key)
  if (event.dataTransfer) event.dataTransfer.effectAllowed = 'move'
}

function dragOver(event: DragEvent, key: string) {
  if (!dragKey.value || dragKey.value === key) {
    dropTarget.value = undefined
    return
  }
  event.preventDefault()
  if (event.dataTransfer) event.dataTransfer.dropEffect = 'move'
  const { left, width } = (event.currentTarget as HTMLElement).getBoundingClientRect()
  dropTarget.value = { key, side: event.clientX < left + width / 2 ? 'before' : 'after' }
}

function leaveHeaders(event: DragEvent) {
  const related = event.relatedTarget
  if (related instanceof Node && (event.currentTarget as HTMLElement).contains(related)) return
  dropTarget.value = undefined
}

function drop(event: DragEvent, key: string) {
  if (dropTarget.value?.key === key) {
    event.preventDefault()
    move(dragKey.value, key, dropTarget.value.side)
  }
  endDrag()
}

function endDrag() {
  dragKey.value = ''
  dropTarget.value = undefined
}

function setWidth(column: Column, value: number) {
  layout.value.widths[column.key] = Math.round(Math.max(minColumnWidth, Math.min(value, maxColumnWidth)))
}

function resize(event: PointerEvent, column: Column) {
  if (event.button !== 0) return
  event.preventDefault()
  const handle = event.currentTarget as HTMLElement
  const start = event.clientX
  const original = width(column)
  handle.focus({ preventScroll: true })
  handle.setPointerCapture(event.pointerId)
  resizing.value = column.key
  handle.onpointermove = next => {
    if (next.clientX !== start || layout.value.widths[column.key] !== undefined) {
      setWidth(column, original + next.clientX - start)
    }
  }
  handle.onlostpointercapture = () => {
    resizing.value = ''
    handle.onpointermove = null
    persist()
  }
}

function resizeKey(event: KeyboardEvent, column: Column) {
  if (!['ArrowLeft', 'ArrowRight', 'Home'].includes(event.key)) return
  event.preventDefault()
  if (event.key === 'Home') delete layout.value.widths[column.key]
  else setWidth(column, width(column) + (event.key === 'ArrowLeft' ? -10 : 10))
  persist()
}

function toggleRows(ids: string[], checked: boolean) {
  const next = new Set(selected.value)
  for (const id of ids) checked ? next.add(id) : next.delete(id)
  selected.value = [...next]
}
</script>

<template>
  <div class="register-caption">
    <div class="result-count"><slot name="summary">查询结果</slot> <b>{{ total }}</b> 条</div>
    <div class="column-tools">
      <button class="text-button" type="button" @click="reset">恢复默认</button>
      <button class="text-button column-settings" type="button" :aria-expanded="settingsOpen" :aria-controls="settingsId" @click="settingsOpen = !settingsOpen">列设置</button>
    </div>
  </div>

  <div v-show="settingsOpen" :id="settingsId" class="column-panel">
    <p>使用左右箭头移动列。桌面端可拖动表头调序，拖动分隔线调整列宽。</p>
    <div v-for="(column, index) in columns" :key="column.key" class="column-option">
      <span>{{ column.label }}</span>
      <button type="button" :disabled="index === 0" :aria-label="column.label + '左移'" @click="move(column.key, columns[index - 1]!.key, 'before')">‹</button>
      <button type="button" :disabled="index === columns.length - 1" :aria-label="column.label + '右移'" @click="move(column.key, columns[index + 1]!.key, 'after')">›</button>
    </div>
  </div>

  <label v-if="selected && rows.length" class="mobile-select-page">
    <input type="checkbox" :checked="allSelected" :indeterminate="selectedCount > 0 && !allSelected"
      @change="toggleRows(rows.map(row => row.id), ($event.target as HTMLInputElement).checked)">
    全选当前页
  </label>
  <slot name="selection" />

  <div ref="tableViewport" class="register-overflow" :class="{ 'resizing-table': resizing }" tabindex="0" :aria-label="label + '表格滚动区域'">
    <table class="register-table" role="table" :aria-label="label" :style="{ '--register-table-width': tableWidth + 'px' }">
      <colgroup>
        <col v-if="selected" :style="{ width: checkboxWidth + 'px' }">
        <col v-for="column in columns" :key="column.key" :style="{ width: width(column) + 'px' }">
      </colgroup>
      <thead role="rowgroup" @dragleave="leaveHeaders">
        <tr role="row">
          <th v-if="selected" class="check-column" scope="col" role="columnheader">
            <input type="checkbox" aria-label="全选当前页" :checked="allSelected" :indeterminate="selectedCount > 0 && !allSelected"
              :disabled="!rows.length" @change="toggleRows(rows.map(row => row.id), ($event.target as HTMLInputElement).checked)">
          </th>
          <th v-for="column in columns" :key="column.key" scope="col" role="columnheader" draggable="true"
            :class="{ 'column-dragging': dragKey === column.key }"
            :data-column="column.key"
            :data-drop-side="dropTarget?.key === column.key ? dropTarget.side : undefined"
            @dragstart="startDrag($event, column.key)" @dragover="dragOver($event, column.key)"
            @drop="drop($event, column.key)" @dragend="endDrag">
            <span class="column-heading">
              <span class="column-grip" aria-hidden="true" title="拖动调整列顺序" />
              <span>{{ column.label }}</span>
            </span>
            <span class="column-resizer" :class="{ resizing: resizing === column.key }" tabindex="0" role="separator" aria-orientation="vertical"
              :aria-label="'调整' + column.label + '列宽'" :aria-valuemin="minColumnWidth"
              :aria-valuemax="Math.max(maxColumnWidth, Math.round(width(column)))" :aria-valuenow="Math.round(width(column))"
              title="拖动调整列宽，左右方向键微调" @pointerdown.stop="resize($event, column)" @keydown="resizeKey($event, column)" />
          </th>
        </tr>
      </thead>
      <tbody role="rowgroup">
        <tr role="row" v-for="row in rows" :key="row.id" :class="{ 'selected-row': selected?.includes(row.id) }">
          <td v-if="selected" role="cell" class="check-column" data-column="check">
            <label>
              <input type="checkbox" :aria-label="'选择 ' + row.id" :checked="selected.includes(row.id)"
                @change="toggleRows([row.id], ($event.target as HTMLInputElement).checked)">
              <span class="mobile-cell-label" aria-hidden="true">选择记录</span>
            </label>
          </td>
          <td v-for="column in columns" :key="column.key" role="cell" :data-column="column.key">
            <span class="mobile-cell-label" aria-hidden="true">{{ column.label }}</span>
            <slot name="cell" :row="row" :column="column.key" />
          </td>
        </tr>
      </tbody>
    </table>
  </div>

  <div v-if="!rows.length" class="register-empty">
    <Files aria-hidden="true" />
    <p>{{ busy ? '正在读取记录…' : empty }}</p>
    <slot v-if="!busy" name="empty" />
  </div>

  <footer class="register-pagination">
    <span>{{ total ? '第 ' + ((page - 1) * pageSize + 1) + '–' + Math.min(page * pageSize, total) + ' 条，共 ' + total + ' 条' : '共 0 条' }}</span>
    <div>
      <label><span class="sr-only">每页条数</span><select v-model.number="pageSize">
        <option v-for="size in [5, 10, 20, 50]" :key="size" :value="size">{{ size }} 条 / 页</option>
      </select></label>
      <button class="register-button icon-button" type="button" aria-label="上一页" :disabled="page <= 1" @click="page--"><ArrowLeft /></button>
      <span>{{ page }} / {{ pageCount }}</span>
      <button class="register-button icon-button" type="button" aria-label="下一页" :disabled="page >= pageCount" @click="page++"><ArrowRight /></button>
    </div>
  </footer>
</template>
