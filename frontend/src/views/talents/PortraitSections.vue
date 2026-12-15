<script setup lang="ts">
import { useId } from 'vue'
import ArchiveReaderLayout from '../../components/management/ArchiveReaderLayout.vue'

withDefaults(
  defineProps<{
    chapters: { key: string; title: string; count?: number; unit?: string }[]
    directoryLabel?: string
    chapterGroupLabel?: string
  }>(),
  { directoryLabel: '人才画像目录', chapterGroupLabel: '人才画像章节' },
)
const headingPrefix = useId()
</script>

<template>
  <ArchiveReaderLayout
    :chapters="chapters"
    :directory-label="directoryLabel"
    :chapter-group-label="chapterGroupLabel"
  >
    <div class="profile-sections portrait-sections">
      <section
        v-for="chapter in chapters"
        :key="chapter.key"
        class="detail-section portrait-chapter"
        :data-portrait-section="chapter.key"
        :data-reader-section="chapter.key"
        :aria-labelledby="headingPrefix + '-' + chapter.key"
      >
        <header class="chapter-heading">
          <h3 :id="headingPrefix + '-' + chapter.key">{{ chapter.title }}</h3>
          <small v-if="chapter.count">{{ chapter.count }} {{ chapter.unit || '条' }}</small>
          <slot name="actions" :chapter="chapter.key" />
        </header>
        <slot :name="chapter.key" />
        <slot name="chapter-footer" :chapter="chapter.key" />
      </section>
    </div>
  </ArchiveReaderLayout>
</template>

<style scoped>
.portrait-sections {
  gap: 10px;
}
.portrait-chapter {
  --detail-title-color: var(--accent);
  padding: 10px 12px;
}
.chapter-heading {
  display: flex;
  flex-wrap: wrap;
  gap: 6px 8px;
  align-items: center;
  min-block-size: var(--control-height);
  margin-bottom: 8px;
}
.portrait-chapter:has(:deep(.talent-source-cancel)) {
  border-color: color-mix(in srgb, var(--accent) 55%, var(--rule));
}
.chapter-heading:has(:deep(.talent-source-cancel)) {
  position: sticky;
  inset-block-start: 0;
  z-index: 4;
  padding-block: 7px;
  background: var(--paper);
  border-block-end: 1px solid var(--soft-rule);
}
.chapter-heading h3 {
  margin: 0;
  color: var(--detail-title-color);
}
.chapter-heading small {
  color: var(--quiet);
  font-size: var(--font-size-caption);
}
.portrait-chapter:is(
  [data-portrait-section='education'],
  [data-portrait-section='skill_method'],
  [data-portrait-section='credential_language']
) {
  --detail-title-color: var(--candidate-purple);
}
.portrait-chapter[data-portrait-section='risk'] {
  --detail-title-color: var(--candidate-orange);
}
.portrait-chapter :deep(.portrait-empty) {
  min-block-size: 1lh;
  margin: 0;
  color: var(--quiet);
  font-size: var(--font-size-body);
}

@container (max-width: 580px) {
  .portrait-chapter {
    padding: 10px;
  }
  .chapter-heading:has(:deep(.talent-source-cancel)) {
    inset-block-start: 38px;
  }
}
</style>
