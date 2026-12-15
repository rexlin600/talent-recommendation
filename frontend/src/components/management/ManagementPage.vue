<script setup lang="ts">
import { computed, useTemplateRef, watch, type Component } from 'vue'
import {
  CircleCheck,
  CircleClose,
  Clock,
  Collection,
  InfoFilled,
  Loading,
  Warning,
} from '@element-plus/icons-vue'
import { useRoute } from 'vue-router'
import { statusTone } from '../../domain/recruitment'
import StorageStatus from './StorageStatus.vue'

const props = withDefaults(
  defineProps<{
    title: string
    tabs: { label: string; value: string; count: number; icon?: Component }[]
    showStorageStatus?: boolean
  }>(),
  { showStorageStatus: true },
)
const route = useRoute()
const active = defineModel<string>({ required: true })
const statusBar = useTemplateRef<HTMLElement>('statusBar')
const statusIcons = {
  positive: CircleCheck,
  danger: CircleClose,
  pending: Clock,
  warning: Warning,
  progress: Loading,
  neutral: InfoFilled,
}
const statusTabs = computed(() =>
  props.tabs.map(tab => {
    const valueTone = statusTone(tab.value)
    const tone = valueTone === 'neutral' ? statusTone(tab.label) : valueTone
    return { ...tab, tone, icon: tab.icon ?? (tab.value ? statusIcons[tone] : Collection) }
  }),
)

// A status may be opened from another workspace, outside the visible mobile strip.
const countWidths = computed(() => props.tabs.map(tab => String(tab.count).length).join(','))
watch(
  [active, statusBar, countWidths],
  () => {
    const bar = statusBar.value
    const current = bar?.querySelector<HTMLElement>('button[aria-pressed="true"]')
    if (!bar || !current || bar.scrollWidth <= bar.clientWidth) return
    const left = current.offsetLeft - bar.scrollLeft
    const overflowRight = left + current.offsetWidth - bar.clientWidth
    if (left < 0) bar.scrollLeft += left
    else if (overflowRight > 0) bar.scrollLeft += overflowRight
  },
  { flush: 'post' },
)
</script>

<template>
  <section class="management-page">
    <header class="register-heading">
      <div class="workspace-title">
        <component
          :is="route.meta.icon"
          v-if="route.meta.icon"
          class="workspace-heading-icon"
          aria-hidden="true"
        />
        <h1>{{ title }}</h1>
      </div>
      <div class="register-actions"><slot name="actions" /></div>
    </header>
    <StorageStatus v-if="showStorageStatus" />
    <section :aria-label="title + '列表'">
      <div ref="statusBar" class="register-tabs" role="group" :aria-label="title + '状态'">
        <button
          v-for="tab in statusTabs"
          :key="tab.value"
          type="button"
          :data-tone="tab.tone"
          :data-status-value="tab.value"
          :class="{ active: active === tab.value }"
          :aria-pressed="active === tab.value"
          @click="active = tab.value"
        >
          <component :is="tab.icon" class="register-tab-icon" aria-hidden="true" />
          {{ tab.label }} <span>{{ tab.count }}</span>
        </button>
      </div>
      <div class="register"><slot /></div>
    </section>
    <slot name="dialog" />
  </section>
</template>
