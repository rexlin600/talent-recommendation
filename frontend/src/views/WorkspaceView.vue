<script setup lang="ts">
import { computed, type Component } from 'vue'
import { ArrowRight } from '@element-plus/icons-vue'
import { useRoute } from 'vue-router'

defineProps<{ title: string; icon: Component }>()
const route = useRoute()
const modules = {
  recommendations: { text: '推荐服务待接入。可先在职位管理核对岗位和招聘要求。', destination: 'jobs', action: '查看职位' },
  evaluations: { text: '评测服务待接入。可先在人才管理查看画像和任职依据。', destination: 'talents', action: '查看人才' },
} as const
const module = computed(() => modules[route.name as keyof typeof modules])
</script>

<template>
  <header class="register-heading">
    <div class="workspace-title"><component :is="icon" class="workspace-heading-icon" aria-hidden="true" /><h1>{{ title }}</h1></div>
  </header>
  <section class="module-state" :aria-label="title + '模块状态'">
    <p>{{ module.text }}</p>
    <RouterLink :to="{ name: module.destination }" class="context-link">{{ module.action }}<ArrowRight aria-hidden="true" /></RouterLink>
  </section>
</template>
