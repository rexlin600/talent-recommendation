<script setup lang="ts">
import { computed, ref } from 'vue'
import { useReaderDirectory } from './useReaderDirectory'

const props = withDefaults(
  defineProps<{
    chapters: { key: string; title: string; count?: number; unit?: string }[]
    directory?: boolean
    directoryLabel?: string
    chapterGroupLabel?: string
  }>(),
  { directory: true, directoryLabel: '档案明细目录', chapterGroupLabel: '正文七章' },
)

const root = ref<HTMLElement>()
const navigation = ref<HTMLElement>()
const { active, go } = useReaderDirectory(
  root,
  navigation,
  computed(() => props.chapters),
)
</script>

<template>
  <div ref="root" :class="directory ? 'profile-overview archive-reader-layout' : 'drawer-stack'">
    <nav
      v-if="directory"
      ref="navigation"
      class="section-directory archive-directory"
      :aria-label="directoryLabel"
    >
      <span>档案目录</span>
      <div class="archive-chapter-links" role="group" :aria-label="chapterGroupLabel">
        <button
          v-for="chapter in chapters"
          :key="chapter.key"
          type="button"
          :data-target="chapter.key"
          :aria-current="active === chapter.key ? 'location' : undefined"
          @click="go(chapter.key)"
        >
          {{ chapter.title
          }}<small v-if="chapter.count != null" :aria-label="chapter.count + ' ' + (chapter.unit || '条')">{{
            chapter.count
          }}</small>
        </button>
      </div>
    </nav>
    <slot />
  </div>
</template>

<style scoped>
.archive-reader-layout {
  grid-template-columns: minmax(0, 1fr) 126px;
}
.archive-directory {
  grid-column: 2;
  grid-row: 1;
  display: grid;
  position: sticky;
  top: 0;
  gap: 2px;
  max-height: calc(100dvh - 150px);
  overflow: auto;
}
.archive-chapter-links {
  display: grid;
  gap: 2px;
}
.archive-directory button {
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: 4px;
  min-height: 26px;
}
.archive-directory small {
  font-size: var(--font-size-caption);
  font-variant-numeric: tabular-nums;
  opacity: 0.82;
}
@container (max-width: 580px) {
  .archive-reader-layout {
    grid-template-columns: minmax(0, 1fr);
    gap: 6px;
  }
  .archive-directory {
    grid-column: 1;
    grid-row: 1;
    display: flex;
    flex-wrap: nowrap;
    overflow-x: auto;
    max-height: none;
    z-index: 2;
    padding: 4px;
  }
  .archive-directory > span {
    display: none;
  }
  .archive-directory button {
    flex: none;
    white-space: nowrap;
    gap: 5px;
    background: var(--paper);
  }
  .archive-chapter-links {
    display: flex;
    gap: 3px;
  }
  .archive-reader-layout > :slotted(.profile-sections) {
    grid-row: 2;
  }
}
</style>
