<script setup lang="ts">
import { Collection } from '@element-plus/icons-vue'
import { computed, ref, useId } from 'vue'
import { useReaderDirectory } from '../../components/management/useReaderDirectory'
import { focusResumeTarget } from '../resumes/resumePresentation'
import { chapters } from './portraitFeatures'

const root = ref<HTMLElement>()
const navigation = ref<HTMLElement>()
const headingPrefix = useId()
const { active, go } = useReaderDirectory(root, navigation, computed(() => chapters), focusResumeTarget)
defineExpose({ go })
</script>

<template>
  <div ref="root" class="portrait-reader-layout">
    <nav ref="navigation" class="portrait-directory" aria-label="人才画像目录">
      <span class="directory-caption"><Collection aria-hidden="true" />画像目录</span>
      <button v-for="chapter in chapters" :key="chapter.key" type="button"
        :aria-current="active === chapter.key ? 'location' : undefined"
        :aria-controls="headingPrefix + '-' + chapter.key" :data-target="chapter.key" @click="go(chapter.key)">
        {{ chapter.title }}
      </button>
    </nav>
    <div class="portrait-sections">
      <component :is="chapter.key === 'coverage' ? 'div' : 'section'" v-for="chapter in chapters" :key="chapter.key"
        :id="headingPrefix + '-' + chapter.key" class="portrait-chapter"
        :data-reader-section="chapter.key" :data-portrait-section="chapter.key"
        :aria-labelledby="chapter.key === 'coverage' ? undefined : headingPrefix + '-title-' + chapter.key">
        <h3 v-if="chapter.key !== 'coverage'" :id="headingPrefix + '-title-' + chapter.key" class="chapter-heading">{{ chapter.title }}</h3>
        <slot :name="chapter.key" />
      </component>
    </div>
  </div>
</template>

<style scoped>
.portrait-reader-layout {
  display: grid;
  grid-template-columns: minmax(0, 1fr) clamp(112px, 12cqi, 152px);
  align-items: start;
  gap: 12px;
  min-width: 0;
}
.portrait-directory {
  position: sticky;
  top: 0;
  z-index: 2;
  grid-column: 2;
  grid-row: 1;
  display: grid;
  align-content: start;
  gap: 2px;
  max-height: calc(100dvh - 152px);
  overflow: auto;
  padding: 9px 6px;
  background: var(--paper);
  border: 1px solid var(--rule);
  border-radius: 7px;
  scrollbar-width: thin;
}
.directory-caption { display: flex; align-items: center; gap: 6px; padding: 4px 6px 9px; color: var(--ink); font-weight: var(--font-weight-bold); }
.directory-caption svg { width: 15px; height: 15px; color: var(--candidate-teal); }
.portrait-directory button {
  min-height: 31px;
  padding: 5px 8px;
  color: var(--quiet);
  background: transparent;
  border: 0;
  border-radius: 3px;
  text-align: start;
  font-size: var(--font-size-meta);
  font-weight: var(--font-weight-medium);
}
.portrait-directory button:hover { color: var(--accent); background: var(--desk); }
.portrait-directory button[aria-current='location'] {
  color: var(--accent); background: var(--accent-soft); box-shadow: inset 3px 0 var(--accent); font-weight: var(--font-weight-bold);
}
.portrait-directory button:focus-visible { outline-offset: -2px; }
.portrait-sections { grid-column: 1; grid-row: 1; display: grid; gap: 12px; min-width: 0; }
.portrait-chapter {
  min-width: 0;
  padding: 12px 16px 16px;
  border: 1px solid var(--rule);
  border-radius: 8px;
  background: var(--paper);
}
.chapter-heading {
  margin: 0 0 11px;
  padding-block: 1px 9px;
  border-bottom: 1px solid var(--soft-rule);
  color: var(--ink);
  font-size: var(--font-size-section);
  font-weight: var(--font-weight-bold);
}
.portrait-chapter[data-portrait-section='overview'] { border-color: #b5cec2; }
.portrait-chapter[data-portrait-section='coverage'] { padding: 0; border: 0; background: transparent; }
.portrait-chapter :deep(h3:focus-visible) { outline: 2px solid var(--focus); outline-offset: 2px; }

@container (max-width: 600px) {
  .portrait-reader-layout { display: flex; flex-direction: column; align-items: stretch; gap: 8px; }
  .portrait-directory {
    display: flex;
    flex-direction: row;
    align-items: center;
    gap: 4px;
    max-height: none;
    padding: 3px;
    overflow-x: auto;
    overscroll-behavior-x: contain;
    scrollbar-width: thin;
  }
  .directory-caption { display: none; }
  .portrait-directory button { flex: none; min-height: 40px; padding-inline: 9px; }
  .portrait-directory button[aria-current='location'] { box-shadow: inset 0 -2px var(--accent); }
  .portrait-chapter { padding: 10px; }
  .portrait-sections { gap: 8px; }
}
</style>
