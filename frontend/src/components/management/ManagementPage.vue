<script setup lang="ts">
import StorageStatus from './StorageStatus.vue'

defineProps<{ title: string; tabs: { label: string; value: string; count: number }[] }>()
const active = defineModel<string>({ required: true })
</script>

<template>
  <section class="management-page">
    <header class="register-heading">
      <h1>{{ title }}</h1>
      <div class="register-actions"><slot name="actions" /></div>
    </header>
    <StorageStatus />
    <section class="register" :aria-label="title + '列表'">
      <div class="register-tabs" role="group" :aria-label="title + '状态'">
        <button v-for="tab in tabs" :key="tab.value" type="button"
          :class="{ active: active === tab.value }" :aria-pressed="active === tab.value"
          @click="active = tab.value">
          {{ tab.label }} <span>{{ tab.count }}</span>
        </button>
      </div>
      <slot />
    </section>
    <slot name="dialog" />
  </section>
</template>
