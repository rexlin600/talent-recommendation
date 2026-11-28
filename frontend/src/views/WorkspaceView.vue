<script setup lang="ts">
import type { Component } from 'vue'

defineProps<{
  title: string
  description: string
  icon: Component
}>()
</script>

<template>
  <header class="page-header">
    <h1>{{ title }}</h1>
    <p class="type-subtitle">{{ description }}</p>
  </header>

  <section class="empty-state" aria-label="模块状态">
    <component :is="icon" class="empty-icon" aria-hidden="true" />
    <p>功能待接入</p>
  </section>
</template>
