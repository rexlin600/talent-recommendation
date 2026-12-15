<script setup lang="ts">
import { Connection, Expand, Fold, RefreshRight } from '@element-plus/icons-vue'
import { computed, onMounted, onUnmounted, ref, watch } from 'vue'
import { useRoute } from 'vue-router'
import { isTalentExampleView, workspaceGroups } from '../router/workspaces'
import { useConnectionStore } from '../stores/connection'

const route = useRoute()
const connection = useConnectionStore()
const main = ref<HTMLElement | null>(null)
const compactViewport = window.matchMedia('(max-width: 880px)')
const compact = ref(compactViewport.matches)
const compactOpen = ref(false)
const desktopCollapsed = ref(false)
const collapsed = computed(() => (compact.value ? !compactOpen.value : desktopCollapsed.value))
function viewportChanged() {
  compact.value = compactViewport.matches
  compactOpen.value = false
}
const navigationKey = 'workbench-navigation-collapsed'
const connectionLabels = {
  idle: '等待检查服务',
  checking: '正在检查服务',
  online: '服务已连接',
  offline: '服务连接失败',
}
const localRecords = computed(() => route.name === 'talents' && isTalentExampleView(route.query))

function toggleNavigation() {
  if (compact.value) {
    compactOpen.value = !compactOpen.value
    return
  }
  desktopCollapsed.value = !desktopCollapsed.value
  try {
    localStorage.setItem(navigationKey, String(collapsed.value))
  } catch {
    /* Session preference still applies. */
  }
}

onMounted(() => {
  try {
    const preference = localStorage.getItem(navigationKey)
    if (preference !== null) desktopCollapsed.value = preference === 'true'
  } catch {
    /* Keep the viewport default when storage is unavailable. */
  }
  compactViewport.addEventListener('change', viewportChanged)
  void connection.check()
})
onUnmounted(() => compactViewport.removeEventListener('change', viewportChanged))
watch(
  () => route.fullPath,
  () => {
    compactOpen.value = false
  },
)
watch(
  () => route.name,
  () => main.value?.focus({ preventScroll: Boolean(route.meta.management) }),
  { flush: 'post' },
)
</script>

<template>
  <div class="workbench management-shell" :class="{ 'nav-collapsed': collapsed }">
    <div v-if="compactOpen" class="navigation-backdrop" aria-hidden="true" @click="compactOpen = false" />
    <aside class="sidebar" @keydown.esc="compactOpen = false">
      <RouterLink class="brand" :to="{ name: 'resumes' }" aria-label="人才发现，返回简历管理">
        <span class="brand-mark"><Connection aria-hidden="true" /></span>
        <span class="brand-label">人才发现</span>
      </RouterLink>
      <nav id="workspace-navigation" class="workspace-nav" aria-label="工作台导航">
        <div v-for="group in workspaceGroups" :key="group.title" class="nav-group">
          <h2>{{ group.title }}</h2>
          <RouterLink
            v-for="item in group.items"
            :key="item.name"
            :to="{ name: item.name }"
            class="nav-link"
            :aria-label="item.title"
            :title="collapsed ? item.title : undefined"
          >
            <component :is="item.icon" class="nav-icon" aria-hidden="true" />
            <span class="nav-label">{{ item.title }}</span>
          </RouterLink>
        </div>
      </nav>

      <div class="rail-footer">
        <span v-if="localRecords && !collapsed" class="storage-hint">档案保存在当前浏览器</span>
        <button
          class="service-check"
          type="button"
          :data-state="connection.state"
          :disabled="connection.state === 'checking'"
          :aria-label="connectionLabels[connection.state] + '，重新检查 API 连接'"
          :title="connectionLabels[connection.state] + '，点击重新检查'"
          @click="connection.check()"
        >
          <span class="service-light" aria-hidden="true" /><span class="service-label" role="status">{{
            connectionLabels[connection.state]
          }}</span>
          <RefreshRight class="service-refresh" aria-hidden="true" />
        </button>
        <button
          type="button"
          class="rail-toggle"
          aria-controls="workspace-navigation"
          :aria-expanded="!collapsed"
          :aria-label="collapsed ? '展开导航' : '收起导航'"
          :title="collapsed ? '展开导航' : '收起导航'"
          @click="toggleNavigation"
        >
          <component :is="collapsed ? Expand : Fold" aria-hidden="true" /><span class="nav-label"
            >收起导航</span
          >
        </button>
      </div>
    </aside>

    <main ref="main" class="workspace-main" :inert="compactOpen" tabindex="-1">
      <RouterView />
    </main>
  </div>
</template>

<style scoped>
@media (max-width: 880px) {
  .workbench:not(.nav-collapsed) .sidebar {
    position: fixed;
    inset: 0 auto 0 0;
    z-index: 25;
    width: 184px;
  }
  .workbench:not(.nav-collapsed) .workspace-main {
    grid-column: 2;
  }
  .navigation-backdrop {
    position: fixed;
    inset: 0;
    z-index: 24;
    background: rgb(16 39 48 / 30%);
  }
  .workbench:not(.nav-collapsed) {
    --rail-width: 56px;
  }
}
@media (max-width: 600px) {
  .workbench:not(.nav-collapsed) {
    --rail-width: 44px;
  }
}
</style>
