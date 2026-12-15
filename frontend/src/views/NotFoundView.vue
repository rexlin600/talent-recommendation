<script setup lang="ts">
import { ArrowRight, Guide } from '@element-plus/icons-vue'
</script>

<template>
  <header class="register-heading">
    <div class="workspace-title">
      <Guide class="workspace-heading-icon" aria-hidden="true" />
      <h1>页面不存在</h1>
    </div>
  </header>
  <section class="module-state" aria-label="页面找不到">
    <p>当前地址没有对应的工作台页面。</p>
    <RouterLink :to="{ name: 'resumes' }" class="context-link"
      >返回简历管理<ArrowRight aria-hidden="true"
    /></RouterLink>
  </section>
</template>
