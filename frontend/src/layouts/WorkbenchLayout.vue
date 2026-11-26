<script setup lang="ts">
import { RefreshRight } from '@element-plus/icons-vue'
import { ElButton } from 'element-plus'
import 'element-plus/es/components/button/style/css'
import { onMounted, ref, watch } from 'vue'
import { useRoute } from 'vue-router'
import { workspaceGroups } from '../router/workspaces'
import { useConnectionStore } from '../stores/connection'

const route = useRoute()
const connection = useConnectionStore()
const main = ref<HTMLElement | null>(null)

const connectionLabels = {
  idle: '等待检查',
  checking: '正在检查 API',
  online: 'API 已连接',
  offline: 'API 未连接',
}

onMounted(() => void connection.check())
watch(() => route.name, () => main.value?.focus({ preventScroll: Boolean(route.meta.management) }), { flush: 'post' })
</script>

<template>
  <div class="workbench" :class="{ 'management-shell': route.meta.management }">
    <aside class="sidebar">
      <RouterLink class="brand" :to="{ name: 'resumes' }">
        <span class="brand-mark" aria-hidden="true">TR</span>
        <span>人才发现</span>
      </RouterLink>

      <nav class="workspace-nav" aria-label="工作台导航">
        <div v-for="group in workspaceGroups" :key="group.title" class="nav-group">
          <h2>{{ group.title }}</h2>
          <RouterLink
            v-for="item in group.items"
            :key="item.name"
            :to="{ name: item.name }"
            class="nav-link"
          >
            <component :is="item.icon" class="nav-icon" aria-hidden="true" />
            {{ item.title }}
          </RouterLink>
        </div>
      </nav>
    </aside>

    <div class="workspace">
      <header class="topbar">
        <div class="breadcrumb">
          <span>人才推荐系统</span>
          <template v-if="route.meta.group">
            <span class="breadcrumb-divider" aria-hidden="true">/</span>
            <span>{{ route.meta.management ? route.meta.title : route.meta.group }}</span>
          </template>
        </div>

        <div class="connection">
          <span v-if="route.meta.management" class="local-workspace" title="档案和附件保存在当前浏览器">本地工作区</span>
          <span class="connection-status" role="status" :data-state="connection.state">
            {{ connectionLabels[connection.state] }}
          </span>
          <ElButton
            :icon="RefreshRight"
            size="small"
            circle
            :disabled="connection.state === 'checking'"
            aria-label="重新检查 API 连接"
            title="重新检查 API 连接"
            @click="connection.check"
          />
        </div>
      </header>

      <main ref="main" class="workspace-main" tabindex="-1">
        <RouterView />
      </main>
    </div>
  </div>
</template>
