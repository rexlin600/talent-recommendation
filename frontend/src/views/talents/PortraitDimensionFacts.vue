<script setup lang="ts">
import { computed, ref } from 'vue'
import type { ProfileDimension, TalentDetail } from '../../api/talents'
import PortraitEvidence from './PortraitEvidence.vue'
import TalentArchiveFacts from './TalentArchiveFacts.vue'

const props = defineProps<{ dimension?: ProfileDimension; dimensionKey: ProfileDimension['key']; detail: TalentDetail }>()
const expanded = ref(false)
const previewSize = 3
const items = computed(() => props.dimension?.items ?? [])
const visible = computed(() => expanded.value ? items.value : items.value.slice(0, previewSize))
</script>

<template>
  <h4 v-if="dimensionKey === 'education'" class="section-label">人才档案资料</h4>
  <TalentArchiveFacts v-if="dimensionKey === 'education' || dimensionKey === 'intent' || dimensionKey === 'position_function'"
    :detail="detail" :section="dimensionKey" />
  <h4 v-if="dimensionKey === 'education'" class="section-label">本版基本与教育事实</h4>
  <p class="basis">{{ dimension?.basis || '该版本没有提供这一维度的明细。' }}<template v-if="items.length"> · 共 {{ items.length }} 项</template></p>
  <div v-for="(item, index) in visible" :key="index" class="dimension-item">
    <details>
      <summary><strong>{{ item.label }}</strong><small v-if="item.historical">历史补充</small><span v-if="item.detail && item.detail !== item.label">{{ item.detail }}</span></summary>
      <dl class="fields">
        <div v-if="item.conceptCode"><dt>标准编码</dt><dd>{{ item.conceptCode }}</dd></div>
        <div v-if="item.disclosedLevelText || item.disclosedLevel"><dt>披露等级</dt><dd>{{ item.disclosedLevelText || item.disclosedLevel }}</dd></div>
        <div v-for="field in item.fields ?? []" :key="field.key"><dt>{{ field.label }}</dt><dd>{{ field.value }}</dd></div>
      </dl>
      <PortraitEvidence :evidence="item.evidence" :detail="detail" />
    </details>
  </div>
  <button v-if="items.length > previewSize" type="button" class="text-button show-all" :aria-expanded="expanded" @click="expanded = !expanded">
    {{ expanded ? '收起其余条目' : '展开其余 ' + (items.length - previewSize) + ' 项' }}
  </button>
</template>

<style scoped>
.section-label { margin: 0 0 6px; font-size: var(--font-size-subheading); }
.basis { margin: 0 0 8px; color: var(--quiet); font-size: var(--font-size-meta); }
.dimension-item { padding: 6px 0; border-top: 1px solid var(--soft-rule); overflow-wrap: anywhere; }
.dimension-item summary { cursor: pointer; padding: 4px 0; color: var(--candidate-teal); }
.dimension-item summary span { display: -webkit-box; -webkit-line-clamp: 2; -webkit-box-orient: vertical; overflow: hidden; margin: 2px 0 0 15px; color: var(--ink); }
.dimension-item details[open] summary span { display: block; white-space: pre-line; }
.dimension-item small { margin-inline-start: 6px; font-size: var(--font-size-caption); color: var(--quiet); }
.fields { margin: 0; overflow-wrap: anywhere; }
.fields div { display: grid; grid-template-columns: minmax(72px, 23%) minmax(0, 1fr); gap: 8px; padding-block: 2px; }
.fields dt { color: var(--quiet); font-size: var(--font-size-meta); }
.fields dd { margin: 0; white-space: pre-line; }
.show-all { margin-top: 6px; }
</style>
