<script setup lang="ts">
import type { Component } from 'vue'
import { useRoute } from 'vue-router'
import { statusTone } from '../../domain/recruitment'
import StorageStatus from './StorageStatus.vue'

withDefaults(defineProps<{
  title: string
  tabs: { label: string; value: string; count: number; icon?: Component }[]
  showStorageStatus?: boolean
}>(), { showStorageStatus: true })
const route = useRoute()
const active = defineModel<string>({ required: true })
const tabTone = (label: string, value: string) => {
  const tone = statusTone(value)
  return tone === 'neutral' ? statusTone(label) : tone
}
</script>

<template>
  <section class="management-page">
    <header class="register-heading">
      <div class="workspace-title">
        <component :is="route.meta.icon" v-if="route.meta.icon" class="workspace-heading-icon" aria-hidden="true" />
        <h1>{{ title }}</h1>
      </div>
      <div class="register-actions"><slot name="actions" /></div>
    </header>
    <StorageStatus v-if="showStorageStatus" />
    <section class="register" :aria-label="title + '列表'">
      <div class="register-tabs" role="group" :aria-label="title + '状态'">
        <button v-for="tab in tabs" :key="tab.value" type="button" :data-tone="tab.count ? tabTone(tab.label, tab.value) : 'neutral'"
          :data-status-value="tab.value"
          :class="{ active: active === tab.value }" :aria-pressed="active === tab.value"
          @click="active = tab.value">
          <component :is="tab.icon" v-if="tab.icon" class="register-tab-icon" aria-hidden="true" />
          {{ tab.label }} <span>{{ tab.count }}</span>
        </button>
      </div>
      <slot />
    </section>
    <slot name="dialog" />
  </section>
</template>

<style scoped>
.register-tab-icon { width: 1em; height: 1em; flex: none; color: var(--candidate-green); }
.register-tabs button:not(.active)[data-tone='positive'] > span { --count-color: var(--candidate-green); }
.register-tabs button:not(.active)[data-tone='progress'] > span { --count-color: var(--candidate-blue); }
.register-tabs button:not(.active)[data-tone='pending'] > span { --count-color: var(--candidate-purple); }
.register-tabs button:not(.active)[data-tone='warning'] > span { --count-color: var(--candidate-orange); }
.register-tabs button:not(.active)[data-tone='danger'] > span { --count-color: var(--candidate-red); }
.register-tabs button:not(.active):is([data-tone='positive'], [data-tone='progress'], [data-tone='pending'], [data-tone='warning'], [data-tone='danger']) > span {
  color: var(--count-color);
  background: color-mix(in srgb, var(--count-color) 11%, var(--paper));
}
@media (width > 880px) {
  .register-tabs button { min-height: 26px; padding-block: 2px; }
}
</style>
