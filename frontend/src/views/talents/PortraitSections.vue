<script setup lang="ts">
import { useId } from 'vue'
import ArchiveReaderLayout from '../../components/management/ArchiveReaderLayout.vue'

withDefaults(defineProps<{
  chapters: { key: string; title: string; count?: number; unit?: string }[]
  directoryLabel?: string
  chapterGroupLabel?: string
  editingChapter?: string
}>(), { directoryLabel: '人才画像目录', chapterGroupLabel: '人才画像章节' })
const headingPrefix = useId()
</script>

<template>
  <ArchiveReaderLayout :chapters="chapters" :directory-label="directoryLabel" :chapter-group-label="chapterGroupLabel">
    <div class="profile-sections portrait-sections">
      <section v-for="chapter in chapters" :key="chapter.key" class="detail-section portrait-chapter"
        :data-portrait-section="chapter.key" :data-reader-section="chapter.key" :aria-labelledby="headingPrefix + '-' + chapter.key">
        <header class="chapter-heading">
          <h3 :id="headingPrefix + '-' + chapter.key">{{ chapter.title }}</h3>
          <slot name="actions" :chapter="chapter.key" />
          <small v-if="chapter.count">{{ chapter.count }} {{ chapter.unit || '条' }}</small>
        </header>
        <slot v-if="editingChapter === chapter.key" name="editor" />
        <slot v-else :name="chapter.key" />
      </section>
    </div>
  </ArchiveReaderLayout>
</template>

<style scoped>
.portrait-sections { gap: 10px; }
.portrait-chapter { padding: 10px 12px; }
.chapter-heading { display: flex; gap: 8px; align-items: baseline; margin-bottom: 8px; }
.chapter-heading h3 { margin: 0; color: var(--accent); }
.chapter-heading small { color: var(--quiet); font-size: var(--font-size-caption); }
.portrait-chapter:is([data-portrait-section='education'], [data-portrait-section='skill_method'], [data-portrait-section='credential_language']) h3 { color: var(--candidate-purple); }
.portrait-chapter[data-portrait-section='risk'] h3 { color: var(--candidate-orange); }
.portrait-chapter :deep(.portrait-empty) { min-block-size: 3lh; margin: 0; color: var(--quiet); font-size: var(--font-size-body); }

@container (max-width: 580px) {
  .portrait-chapter { padding: 10px; }
}
</style>
