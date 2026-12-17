<script setup lang="ts" generic="T extends { id: string }">
import { computed, onBeforeUnmount, onMounted, ref, useId, watch } from 'vue'
import { ArrowLeft, ArrowRight, Files, Setting } from '@element-plus/icons-vue'

type Column = {
  key: string
  label: string
  width: number
  minWidth?: number
  grow?: boolean
  defaultHidden?: boolean
  required?: boolean
  insertBefore?: string
}
interface Layout {
  order: string[]
  widths: Record<string, number>
  hidden: string[]
}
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
  enforceMinWidths?: boolean
  horizontalTable?: boolean
  headerOnly?: boolean
  rowSelectionLabel?: (row: T) => string
  rowSelectable?: (row: T) => boolean
  leadingColumn?: boolean
  rowClass?: (row: T) => Record<string, boolean>
  viewportClass?: string
  viewportLabel?: string
  viewportRole?: string
  tableClass?: string
  hideEmpty?: boolean
  hidePagination?: boolean
}>()
const emit = defineEmits<{ rowClick: [row: T, event: MouseEvent] }>()
const page = defineModel<number>('page', { required: true })
const pageSize = defineModel<number>('pageSize', { required: true })
const selected = defineModel<string[]>('selected')
const resizeMinimum = (column: Column) =>
  props.enforceMinWidths ? (column.minWidth ?? minColumnWidth) : minColumnWidth
const storageKey = 'recruitment-table-' + props.tableId
const defaults = (): Layout => ({
  order: props.columns.map(col => col.key),
  widths: {},
  hidden: props.headerOnly
    ? []
    : props.columns.filter(col => col.defaultHidden && !col.required).map(col => col.key),
})
const layout = ref<Layout>(defaults())
const settingsOpen = ref(false)
const settingsId = useId()
const dragKey = ref('')
const dropTarget = ref<{ key: string; side: DropSide }>()
const resizing = ref('')
const tableViewport = ref<HTMLElement>()
const viewportWidth = ref(0)
let viewportObserver: ResizeObserver | undefined
let measureFrame: number | undefined
const pageCount = computed(() => Math.max(1, Math.ceil(props.total / pageSize.value)))
const orderedColumns = computed(() =>
  layout.value.order.flatMap(key => props.columns.find(column => column.key === key) ?? []),
)
const columns = computed(() =>
  orderedColumns.value.filter(column => !layout.value.hidden.includes(column.key)),
)
const leadingWidth = computed(() => selected.value || props.leadingColumn ? checkboxWidth : 0)
const renderedWidths = computed(() => {
  const space = viewportWidth.value - leadingWidth.value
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

  return Object.fromEntries(
    columns.value.map(column => {
      const growth = growColumns.includes(column) ? column.width * excess : 0
      return [column.key, savedWidths[column.key] ?? column.width - shrinkRoom(column) * shrink + growth]
    }),
  )
})
const tableWidth = computed(
  () => leadingWidth.value + columns.value.reduce((sum, column) => sum + width(column), 0),
)
const selectableIds = computed(() =>
  props.rows.filter(row => props.rowSelectable?.(row) ?? true).map(row => row.id),
)
const selectedCount = computed(() => selectableIds.value.filter(id => selected.value?.includes(id)).length)
const allSelected = computed(
  () => selectableIds.value.length > 0 && selectedCount.value === selectableIds.value.length,
)
const width = (column: Column) => renderedWidths.value[column.key] ?? column.width

onMounted(() => {
  const viewport = tableViewport.value
  if (!viewport) return
  viewportWidth.value = viewport.clientWidth
  let pendingWidth = viewportWidth.value
  viewportObserver = new ResizeObserver(() => {
    pendingWidth = viewport.clientWidth
    if (measureFrame !== undefined || pendingWidth === viewportWidth.value) return
    measureFrame = requestAnimationFrame(() => {
      measureFrame = undefined
      if (pendingWidth !== viewportWidth.value) viewportWidth.value = pendingWidth
    })
  })
  viewportObserver.observe(viewport)
})
onBeforeUnmount(() => {
  viewportObserver?.disconnect()
  if (measureFrame !== undefined) cancelAnimationFrame(measureFrame)
})

try {
  const saved: Partial<Layout> | null = JSON.parse(localStorage.getItem(storageKey) ?? 'null')
  if (Array.isArray(saved?.order)) {
    const keys = defaults().order
    const order = [...new Set(saved.order.filter(key => keys.includes(key)))]
    const hideable = new Set(
      props.headerOnly ? [] : props.columns.filter(column => !column.required).map(column => column.key),
    )
    const storedHidden = Array.isArray(saved.hidden) ? saved.hidden.filter(key => hideable.has(key)) : []
    // The previous layout stored every visible column in order and had no hidden field.
    layout.value.hidden = [
      ...new Set([...storedHidden, ...defaults().hidden.filter(key => !order.includes(key))]),
    ]
    for (const [index, column] of props.columns.entries()) {
      if (order.includes(column.key)) continue
      const previous = keys[index - 1]
      const anchor = column.insertBefore === undefined ? -1 : order.indexOf(column.insertBefore)
      const position = anchor >= 0 ? anchor : previous === undefined ? 0 : order.indexOf(previous) + 1
      order.splice(position, 0, column.key)
    }
    layout.value.order = order
    for (const column of props.columns) {
      const size = saved.widths?.[column.key]
      if (
        typeof size === 'number' &&
        size >= Math.min(minColumnWidth, resizeMinimum(column)) &&
        size <= maxColumnWidth
      ) {
        layout.value.widths[column.key] = Math.max(size, resizeMinimum(column))
      }
    }
  }
} catch {
  /* Use default columns when layout preferences are unavailable. */
}

function persist() {
  try {
    localStorage.setItem(storageKey, JSON.stringify(layout.value))
  } catch {
    /* Preferences remain available on this page. */
  }
}

function reset() {
  layout.value = defaults()
  persist()
}

function setColumnVisibility(column: Column, visible: boolean) {
  if (column.required) return
  const hidden = layout.value.hidden.filter(key => key !== column.key)
  layout.value.hidden = visible ? hidden : [...hidden, column.key]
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
  layout.value.widths[column.key] = Math.round(
    Math.max(resizeMinimum(column), Math.min(value, maxColumnWidth)),
  )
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

watch(
  () => props.rows,
  () => {
    if (props.horizontalTable) tableViewport.value?.scrollTo({ top: 0 })
  },
  { flush: 'post' },
)

function scrollTable(event: KeyboardEvent) {
  const viewport = tableViewport.value
  if (!viewport || viewport.scrollWidth <= viewport.clientWidth) return
  if (event.key !== 'ArrowLeft' && event.key !== 'ArrowRight') return
  event.preventDefault()
  viewport.scrollBy({ left: event.key === 'ArrowLeft' ? -40 : 40 })
}
</script>

<template>
  <div v-if="!headerOnly" class="register-caption">
    <div v-if="selected?.length && $slots.selection" class="table-feedback">
      <slot name="selection" />
    </div>
    <div v-else class="result-count">
      <h2><slot name="summary">查询结果</slot></h2>
      <span
        ><b>{{ total }}</b> 条</span
      >
    </div>
    <div class="column-tools">
      <button
        class="text-button column-settings"
        type="button"
        :aria-expanded="settingsOpen"
        :aria-controls="settingsId"
        @click="settingsOpen = !settingsOpen"
      >
        <Setting aria-hidden="true" /> 列设置
      </button>
    </div>
  </div>

  <div v-if="!headerOnly" v-show="settingsOpen" :id="settingsId" class="column-panel">
    <div class="column-panel-heading">
      <p>勾选要显示的列，使用箭头调序。</p>
      <button class="text-button" type="button" @click="reset">恢复默认</button>
    </div>
    <div v-for="(column, index) in orderedColumns" :key="column.key" class="column-option">
      <label>
        <input
          type="checkbox"
          :aria-label="'显示' + column.label"
          :checked="!layout.hidden.includes(column.key)"
          :disabled="column.required"
          @change="setColumnVisibility(column, ($event.target as HTMLInputElement).checked)"
        />
        <span>{{ column.label }}</span>
      </label>
      <button
        type="button"
        :disabled="index === 0"
        :aria-label="column.label + '左移'"
        @click="move(column.key, orderedColumns[index - 1]!.key, 'before')"
      >
        ‹
      </button>
      <button
        type="button"
        :disabled="index === orderedColumns.length - 1"
        :aria-label="column.label + '右移'"
        @click="move(column.key, orderedColumns[index + 1]!.key, 'after')"
      >
        ›
      </button>
    </div>
  </div>

  <label v-if="selected && rows.length" class="mobile-select-page">
    <input
      type="checkbox"
      :checked="allSelected"
      :indeterminate="selectedCount > 0 && !allSelected"
      :disabled="!selectableIds.length"
      @change="toggleRows(selectableIds, ($event.target as HTMLInputElement).checked)"
    />
    全选当前页
  </label>

  <div
    ref="tableViewport"
    class="register-overflow"
    :class="[viewportClass, { 'resizing-table': resizing, 'horizontal-table': horizontalTable }]"
    tabindex="0"
    :role="viewportRole"
    :aria-busy="tableClass ? busy : undefined"
    :aria-label="viewportLabel ?? label + '表格滚动区域'"
    @keydown.self="scrollTable"
  >
    <table
      class="register-table"
      :class="[tableClass, { 'extra-layout-table': tableClass }]"
      role="table"
      :aria-label="label"
      :style="{ '--register-table-width': tableWidth + 'px' }"
    >
      <colgroup>
        <col v-if="leadingWidth" :style="{ width: leadingWidth + 'px' }" />
        <col v-for="column in columns" :key="column.key" :style="{ width: width(column) + 'px' }" />
      </colgroup>
      <thead role="rowgroup" @dragleave="leaveHeaders">
        <tr role="row">
          <th v-if="selected" class="check-column" scope="col" role="columnheader">
            <input
              type="checkbox"
              aria-label="全选当前页"
              :checked="allSelected"
              :indeterminate="selectedCount > 0 && !allSelected"
              :disabled="!selectableIds.length"
              @change="toggleRows(selectableIds, ($event.target as HTMLInputElement).checked)"
            />
          </th>
          <th v-else-if="leadingWidth" class="check-column select-column" scope="col" role="columnheader">
            <slot name="leading-header">
              <input class="readonly-selection" type="checkbox" aria-label="当前列表不支持批量选择" disabled />
            </slot>
          </th>
          <th
            v-for="column in columns"
            :key="column.key"
            scope="col"
            role="columnheader"
            draggable="true"
            :class="{ 'column-dragging': dragKey === column.key }"
            :data-column="column.key"
            :aria-label="column.label"
            :data-drop-side="dropTarget?.key === column.key ? dropTarget.side : undefined"
            @dragstart="startDrag($event, column.key)"
            @dragover="dragOver($event, column.key)"
            @drop="drop($event, column.key)"
            @dragend="endDrag"
          >
            <span class="column-heading">
              <span class="column-grip" aria-hidden="true" title="拖动调整列顺序" />
              <span>{{ column.label }}</span>
            </span>
            <span
              class="column-resizer"
              :class="{ resizing: resizing === column.key }"
              tabindex="0"
              role="separator"
              aria-orientation="vertical"
              :aria-label="'调整' + column.label + '列宽'"
              :aria-valuemin="resizeMinimum(column)"
              :aria-valuemax="Math.max(maxColumnWidth, Math.round(width(column)))"
              :aria-valuenow="Math.round(width(column))"
              title="拖动调整列宽，左右方向键微调"
              @pointerdown.stop="resize($event, column)"
              @keydown="resizeKey($event, column)"
            />
          </th>
        </tr>
      </thead>
      <tbody role="rowgroup">
        <tr
          role="row"
          v-for="row in rows"
          :key="row.id"
          :data-record-id="row.id"
          :class="[rowClass?.(row), { 'selected-row': selected?.includes(row.id) }]"
          @click="emit('rowClick', row, $event)"
        >
          <td v-if="selected" role="cell" class="check-column" data-column="check">
            <label>
              <input
                type="checkbox"
                :aria-label="props.rowSelectionLabel?.(row) ?? '选择 ' + row.id"
                :disabled="!selectableIds.includes(row.id)"
                :checked="selected.includes(row.id)"
                @change="toggleRows([row.id], ($event.target as HTMLInputElement).checked)"
              />
              <span class="mobile-cell-label" aria-hidden="true">选择记录</span>
            </label>
          </td>
          <td v-else-if="leadingWidth" role="cell" class="check-column select-column" data-column="check">
            <slot name="leading-cell" :row="row">
              <input class="readonly-selection" type="checkbox" aria-label="此行不可选择" disabled />
            </slot>
          </td>
          <td v-for="column in columns" :key="column.key" role="cell" :data-column="column.key">
            <span v-if="!horizontalTable" class="mobile-cell-label" aria-hidden="true">{{
              column.label
            }}</span>
            <slot name="cell" :row="row" :column="column.key" />
          </td>
        </tr>
      </tbody>
    </table>
    <slot name="viewport-footer" />
  </div>

  <div v-if="!rows.length && !hideEmpty" class="register-empty">
    <Files aria-hidden="true" />
    <p>{{ busy ? '正在读取记录…' : empty }}</p>
    <slot v-if="!busy" name="empty" />
  </div>

  <slot v-if="$slots.pagination" name="pagination" />
  <footer v-else-if="!hidePagination" class="register-pagination">
    <span>{{
      total
        ? '第 ' +
          ((page - 1) * pageSize + 1) +
          '–' +
          Math.min(page * pageSize, total) +
          ' 条，共 ' +
          total +
          ' 条'
        : '共 0 条'
    }}</span>
    <div>
      <label
        ><span class="sr-only">每页条数</span
        ><select v-model.number="pageSize">
          <option v-for="size in [5, 10, 20, 50]" :key="size" :value="size">{{ size }} 条 / 页</option>
        </select></label
      >
      <button
        class="register-button icon-button"
        type="button"
        aria-label="上一页"
        :disabled="page <= 1"
        @click="page--"
      >
        <ArrowLeft />
      </button>
      <span>{{ page }} / {{ pageCount }}</span>
      <button
        class="register-button icon-button"
        type="button"
        aria-label="下一页"
        :disabled="page >= pageCount"
        @click="page++"
      >
        <ArrowRight />
      </button>
    </div>
  </footer>
</template>

<style scoped>
.register-table.extra-layout-table { width: var(--register-table-width); min-width: 0; }
.register-table.extra-layout-table :is(th[data-column], td[data-column]):not(.select-column) {
  padding-inline-start: var(--record-cell-inset);
  text-align: start;
}
.column-settings {
  display: inline-flex;
  gap: 4px;
  align-items: center;
}
.column-settings svg {
  width: 13px;
  height: 13px;
}
.column-panel-heading {
  display: flex;
  justify-content: space-between;
  align-items: center;
  gap: 8px;
  flex: 0 0 100%;
}
.column-panel-heading p {
  flex: auto;
}
.column-option label {
  display: inline-flex;
  align-items: center;
  gap: 4px;
  cursor: pointer;
  margin-inline-end: 2px;
}
.column-option input:disabled {
  opacity: 0.65;
  cursor: default;
}
@media (width > 880px) {
  .table-feedback {
    min-width: 0;
  }
  .table-feedback :slotted(.selection-bar) {
    padding: 2px 0;
    gap: 8px;
    background: transparent;
  }
  .column-panel {
    padding: 5px 10px;
    gap: 4px 6px;
  }
}
.readonly-selection {
  margin: 0;
  pointer-events: none;
}
</style>
