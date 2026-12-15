<script setup lang="ts">
import { computed } from 'vue'
import type { TalentPortrait } from '../../api/talents'

const props = defineProps<{ portrait?: TalentPortrait }>()

type Tag = NonNullable<TalentPortrait['tags']>[number]
const occupationalTypes = new Set([2, 3, 4, 5, 6, 7, 11, 12, 13, 17, 18, 19, 20])
const categories = computed(() => {
  const groups = new Map<number, { type: number; name: string; tags: Map<string, Tag> }>()
  for (const tag of props.portrait?.tags ?? []) {
    if (!occupationalTypes.has(tag.tagType)) continue
    const group = groups.get(tag.tagType) ?? {
      type: tag.tagType,
      name: tag.category,
      tags: new Map<string, Tag>(),
    }
    if (!group.tags.has(tag.name)) group.tags.set(tag.name, tag)
    groups.set(tag.tagType, group)
  }
  return [...groups.values()]
})
</script>

<template>
  <div v-if="categories.length" class="portrait-tags">
    <dl class="tag-categories">
      <div
        v-for="category in categories"
        :key="category.type"
        class="tag-category"
        :data-tag-type="category.type"
      >
        <dt>{{ category.name }}</dt>
        <dd>
          <ul role="list">
            <li
              v-for="tag in category.tags.values()"
              :key="tag.name"
              :title="
                tag.attributes?.map(attribute => attribute.detail || attribute.label).join('、') || undefined
              "
            >
              {{ tag.name }}
            </li>
          </ul>
        </dd>
      </div>
    </dl>
  </div>
  <p v-else class="portrait-empty">暂无岗位画像标签</p>
</template>

<style scoped>
.tag-categories {
  display: grid;
  gap: 5px;
  margin: 0;
  min-width: 0;
}
.tag-category {
  --tag-color: var(--quiet);
  display: grid;
  grid-template-columns: 5.25em minmax(0, 1fr);
  align-items: baseline;
  gap: 4px 8px;
}
.tag-category dt {
  color: var(--detail-title-color, var(--tag-color));
  font-size: var(--font-size-meta);
  overflow-wrap: anywhere;
}
.tag-category dd {
  min-width: 0;
  margin: 0;
}
.portrait-tags ul {
  display: flex;
  flex-wrap: wrap;
  gap: 5px;
  margin: 0;
  padding: 0;
  list-style: none;
}
.portrait-tags li {
  max-width: 100%;
  min-width: 0;
  padding: 3px 9px;
  border-radius: 999px;
  overflow-wrap: anywhere;
  color: var(--tag-color);
  border: 1px solid color-mix(in srgb, var(--tag-color) 27%, var(--paper));
  background: color-mix(in srgb, var(--tag-color) 8%, var(--paper));
}
.tag-category[data-tag-type='2'] {
  --tag-color: #304895;
}
.tag-category[data-tag-type='3'] {
  --tag-color: #304895;
}
.tag-category[data-tag-type='4'] {
  --tag-color: var(--candidate-orange);
}
.tag-category[data-tag-type='5'] {
  --tag-color: #795018;
}
.tag-category[data-tag-type='6'] {
  --tag-color: #2c546f;
}
.tag-category[data-tag-type='7'] {
  --tag-color: #66541a;
}
.tag-category[data-tag-type='11'] {
  --tag-color: var(--candidate-green);
}
.tag-category[data-tag-type='12'] {
  --tag-color: #376067;
}
.tag-category[data-tag-type='13'] {
  --tag-color: var(--candidate-red);
}
.tag-category[data-tag-type='17'] {
  --tag-color: var(--candidate-purple);
}
.tag-category[data-tag-type='18'] {
  --tag-color: var(--candidate-teal);
}
.tag-category[data-tag-type='19'] {
  --tag-color: #8d3e5c;
}
.tag-category[data-tag-type='20'] {
  --tag-color: #2c546f;
}
</style>
