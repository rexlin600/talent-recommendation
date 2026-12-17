<script setup lang="ts">
import { ArrowDown, Check, Search } from '@element-plus/icons-vue'
import { computed, nextTick, onMounted, ref, useId, useTemplateRef, watch } from 'vue'
import type { RegionOption } from '../../api/regions'
import {
  loadRegions,
  regionPath,
  regionsUnder,
  regionStatus,
  savedRegion,
  searchRegions,
} from './regionCatalog'

defineOptions({ inheritAttrs: false })
const props = defineProps<{ label: string; value?: string; code?: string; disabled?: boolean }>()
const emit = defineEmits<{ change: [path: RegionOption[], enteredName?: string] }>()
const panel = useTemplateRef<HTMLElement>('panel')
const search = useTemplateRef<HTMLInputElement>('search')
const panelId = useId()
const open = ref(false)
const query = ref('')
const selected = computed(() => savedRegion(props.code, props.value ?? ''))
const display = computed(() => selected.value.map(region => region.name).join('/') || props.value)
const provinces = computed(() => regionsUnder(null, 1))
const searching = computed(() => !!query.value.trim())

const columns = computed(() => {
  const current = selected.value
  if (searching.value) {
    return [{ label: '搜索结果', options: searchRegions(query.value), selected: current.at(-1)?.code }]
  }
  const code = (level: number) => current.find(item => item.levelNo === level)?.code
  const province = code(1)
  const city = code(2)
  // Municipalities and directly administered counties skip the prefecture level.
  const cities = regionsUnder(province ?? null, 2)
  const districts = regionsUnder(city ?? province ?? null, 3)
  const levels = [{ label: '省级', options: provinces.value, selected: province }]
  if (!province || cities.length) levels.push({ label: '地市', options: cities, selected: city })
  if (!province || districts.length || (!city && cities.length)) {
    levels.push({ label: '区县', options: districts, selected: code(3) })
  }
  return levels
})

function choose(code?: string) {
  if (props.disabled) return
  emit('change', regionPath(code))
  if (searching.value) search.value?.focus({ preventScroll: true })
}

function clear() {
  if (props.disabled) return
  query.value = ''
  choose()
  search.value?.focus({ preventScroll: true })
}

// A place outside the region catalog has a name, but no verified region code.
function chooseEnteredName() {
  const name = query.value.trim()
  if (props.disabled || !name) return
  emit('change', [], name)
  panel.value?.hidePopover()
}

function focusOption(column: number, index?: number) {
  const list = panel.value?.querySelectorAll<HTMLElement>('[role=listbox]')[column]
  const item =
    index === undefined
      ? list?.querySelector<HTMLElement>('[tabindex="0"]')
      : list?.querySelectorAll<HTMLElement>('[role=option]')[index]
  item?.focus({ preventScroll: true })
  item?.scrollIntoView({ block: 'nearest' })
}

function navigate(event: KeyboardEvent, column: number, index: number, length: number) {
  const last = length - 1
  switch (event.key) {
    case 'Home':
      focusOption(column, 0)
      break
    case 'End':
      focusOption(column, last)
      break
    case 'ArrowDown':
      focusOption(column, Math.min(last, index + 1))
      break
    case 'ArrowUp':
      focusOption(column, Math.max(0, index - 1))
      break
    case 'ArrowLeft':
      focusOption(column - 1)
      break
    case 'ArrowRight': {
      const current = columns.value[column]
      if (!current || searching.value) return
      const option = current.options[index]
      if (option && option.code !== current.selected) choose(option.code)
      void nextTick(() => focusOption(column + 1))
      break
    }
    default:
      return
  }
  event.preventDefault()
}

function searchKey(event: KeyboardEvent) {
  if (event.isComposing) return
  if (event.key === 'Escape') {
    // The native search input otherwise consumes Escape to clear its value.
    event.preventDefault()
    event.stopPropagation()
    panel.value?.hidePopover()
    return
  }
  if (!['ArrowDown', 'Enter'].includes(event.key)) return
  event.preventDefault()
  if (event.key === 'Enter' && searching.value) {
    const first = columns.value[0]?.options[0]
    if (first) choose(first.code)
    else if (regionStatus.value !== 'loading') chooseEnteredName()
  } else focusOption(0)
}

function toggle() {
  open.value = Boolean(panel.value?.matches(':popover-open'))
  if (open.value && document.activeElement?.matches(':focus-visible')) {
    void nextTick(() => search.value?.focus({ preventScroll: true }))
  }
}

watch([columns, open], async () => {
  if (!open.value) return
  await nextTick()
  panel.value?.querySelectorAll<HTMLElement>('[role=listbox]').forEach(list => {
    const selected = list.querySelector<HTMLElement>('[aria-selected=true]')
    if (!selected) list.scrollTop = 0
    else if (
      selected.offsetTop < list.scrollTop ||
      selected.offsetTop + selected.offsetHeight > list.scrollTop + list.clientHeight
    ) {
      list.scrollTop = selected.offsetTop - list.clientHeight / 2
    }
  })
})
onMounted(loadRegions)
</script>

<template>
  <span class="resume-region-field">
    <button
      v-bind="$attrs"
      type="button"
      class="resume-region-trigger"
      :aria-label="label"
      :aria-describedby="display ? panelId + '-value' : undefined"
      :title="display || undefined"
      :disabled="disabled"
      aria-haspopup="dialog"
      :aria-expanded="open"
      :popovertarget="panelId"
    >
      <span :id="panelId + '-value'">{{ display || '选择地区' }}</span
      ><ArrowDown aria-hidden="true" />
    </button>
    <span
      :id="panelId"
      ref="panel"
      class="resume-region-panel"
      popover="auto"
      role="dialog"
      :aria-label="label"
      @toggle="toggle"
    >
      <template v-if="open">
        <span class="region-search">
          <Search aria-hidden="true" />
          <input
            ref="search"
            v-model="query"
            type="search"
            aria-label="搜索地区"
            placeholder="搜索地区或输入完整地名"
            autocomplete="off"
            maxlength="128"
            @keydown="searchKey"
          />
        </span>
        <span v-if="regionStatus === 'loading'" role="status">正在加载地区…</span>
        <template v-else-if="regionStatus === 'error' || !provinces.length">
          <span role="status">{{ regionStatus === 'error' ? '地区加载失败。' : '暂无可选地区。' }}</span>
          <button type="button" class="text-button" @click="loadRegions">重试</button>
        </template>
        <span v-else class="region-columns">
          <span v-for="(column, level) in columns" :key="column.label" class="region-column">
            <span class="region-label">{{ column.label }}</span>
            <span v-if="column.options.length" role="listbox" :aria-label="column.label">
              <button
                v-for="(option, index) in column.options"
                :key="option.code"
                role="option"
                type="button"
                :tabindex="
                  column.selected && !searching
                    ? option.code === column.selected
                      ? 0
                      : -1
                    : index === 0
                      ? 0
                      : -1
                "
                :aria-selected="option.code === column.selected"
                :disabled="disabled"
                @keydown="navigate($event, level, index, column.options.length)"
                @click="choose(option.code)"
              >
                {{ option.name }} <Check v-if="option.code === column.selected" aria-hidden="true" />
              </button>
            </span>
            <span v-else-if="searching" role="status" class="region-empty"
              >未找到匹配项，可以直接使用输入的地名。</span
            >
            <span v-else class="region-empty">{{ column.label === '地市' ? '先选省份' : '先选地市' }}</span>
          </span>
        </span>
        <button
          v-if="searching"
          type="button"
          class="text-button use-entered-name"
          :disabled="disabled"
          @click="chooseEnteredName"
        >
          使用输入的地名「{{ query.trim() }}」
        </button>
        <span class="region-actions">
          <span aria-live="polite">{{ display || '未选择' }}</span>
          <button
            v-if="display || code"
            type="button"
            class="text-button"
            :disabled="disabled"
            @click="clear"
          >
            清除
          </button>
          <button
            type="button"
            class="register-button primary"
            :popovertarget="panelId"
            popovertargetaction="hide"
          >
            完成
          </button>
        </span>
      </template>
    </span>
  </span>
</template>

<style scoped>
.resume-region-field {
  display: block;
  min-inline-size: 0;
  inline-size: 100%;
}
.resume-region-trigger {
  display: inline-flex;
  align-items: center;
  justify-content: space-between;
  gap: 6px;
  inline-size: 100%;
}
.resume-region-trigger > span {
  min-inline-size: 0;
  overflow: hidden;
  text-overflow: ellipsis;
  white-space: nowrap;
}
.resume-region-trigger svg {
  flex: none;
  inline-size: 13px;
  block-size: 13px;
  color: var(--quiet);
}
.resume-region-trigger[aria-expanded='true'] svg {
  transform: rotate(180deg);
  color: var(--accent);
}
.resume-region-panel {
  --panel-height: min(15rem, 33dvh);
  inline-size: min(29rem, 100vw - 20px);
  max-block-size: calc(100dvh - 20px);
  padding: 10px;
  border: 1px solid var(--rule);
  border-radius: 9px;
  box-shadow: var(--choice-shadow);
  color: var(--ink);
  background: var(--paper);
  font-size: var(--font-size-body);
  font-weight: var(--font-weight-regular);
  text-align: start;
  white-space: normal;
  overflow: auto;
  overscroll-behavior: contain;
}
.resume-region-panel:popover-open {
  display: grid;
  gap: 9px;
}
.region-search {
  position: relative;
  display: flex;
  align-items: center;
  --field-inset-start: 30px;
}
.region-search svg {
  position: absolute;
  pointer-events: none;
  inset-inline-start: 9px;
  inline-size: 14px;
  color: var(--quiet);
}
.region-search input {
  inline-size: 100%;
}
.use-entered-name {
  justify-self: start;
  overflow-wrap: anywhere;
  text-align: start;
}
.region-columns {
  display: grid;
  grid-auto-flow: column;
  grid-auto-columns: minmax(0, 1fr);
}
.region-column {
  display: grid;
  grid-template-rows: auto var(--panel-height);
  gap: 4px;
}
.region-column + .region-column {
  border-inline-start: 1px solid var(--soft-rule);
}
.region-label {
  color: var(--quiet);
  font-size: var(--font-size-meta);
  font-weight: var(--font-weight-semibold);
  padding: 1px 10px;
  text-align: start;
}
.region-column [role='listbox'] {
  position: relative;
  padding-inline: 4px;
  overflow: auto;
  overscroll-behavior: contain;
  scrollbar-width: thin;
}
.region-column [role='option'] {
  display: flex;
  inline-size: 100%;
  gap: 4px;
  align-items: center;
  justify-content: space-between;
  min-block-size: var(--choice-row);
  padding: 5px 7px;
  border: 0;
  border-radius: 5px;
  background: none;
  color: inherit;
  font: inherit;
  text-align: start;
  overflow-wrap: anywhere;
  cursor: pointer;
}
.region-column [role='option']:not([aria-selected='true']):hover {
  background: var(--desk);
}
.region-column [role='option']:focus-visible {
  outline: 1px solid var(--focus);
  outline-offset: -1px;
}
.region-column [aria-selected='true'] {
  background: var(--accent-soft);
  color: var(--accent);
  font-weight: var(--font-weight-semibold);
}
.region-column [role='option'] svg {
  flex: none;
  inline-size: 13px;
}
.region-empty {
  padding: 8px 10px;
  color: var(--quiet);
}
.region-actions {
  display: flex;
  align-items: center;
  gap: 10px;
  border-block-start: 1px solid var(--soft-rule);
  padding-block-start: 9px;
}
.region-actions > span {
  flex: 1;
  color: var(--accent);
  font-weight: var(--font-weight-semibold);
  overflow-wrap: anywhere;
}
.region-actions .register-button {
  min-inline-size: 4.5em;
}
@supports (position-area: block-end span-inline-end) {
  @media (min-width: 940px) and (min-height: 640px) {
    .resume-region-panel {
      --panel-height: min(15rem, 50dvh - 180px);
      inset: auto;
      margin: 4px 0;
      position-area: block-end span-inline-end;
      position-try-fallbacks:
        flip-inline,
        flip-block,
        flip-block flip-inline;
      justify-self: start;
    }
  }
}
@media (max-width: 520px) {
  .resume-region-panel {
    padding: 9px 6px;
  }
  .region-search,
  .region-actions {
    margin-inline: 4px;
  }
  .region-column [role='listbox'] {
    padding-inline: 2px;
  }
  .region-column [role='option'] {
    padding-inline: 6px;
  }
  .region-column [aria-selected='true'] svg {
    display: none;
  }
}
</style>
