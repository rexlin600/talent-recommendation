<script setup lang="ts">
import { computed, ref } from 'vue'
import type { ProfileDimension, TalentDetail } from '../../api/talents'
import PortraitEvidence from './PortraitEvidence.vue'

const props = defineProps<{
  dimension?: ProfileDimension
  dimensionKey: ProfileDimension['key']
  detail: TalentDetail
}>()
const expanded = ref(false)
const previewSize = 3
const items = computed(() => props.dimension?.items ?? [])
const visible = computed(() => (expanded.value ? items.value : items.value.slice(0, previewSize)))
/** 证书与技能两维用胶囊标签呈现：胶囊正面是名称 + 披露等级，展开核对字段与原文。 */
const pillMode = computed(
  () => props.dimensionKey === 'credential_language' || props.dimensionKey === 'skill_method',
)
const kindOf = (item: { fields?: { key: string; value: string }[] }) =>
  item.fields?.find(field => field.key === 'kind')?.value ?? ''
const levelOf = (item: { disclosedLevelText?: string | null; disclosedLevel?: number | null }) =>
  item.disclosedLevelText || (item.disclosedLevel != null ? String(item.disclosedLevel) : '')
</script>

<template>
  <p class="basis">
    {{ dimension?.basis || '该版本没有提供这一维度的明细。'
    }}<template v-if="items.length"> · 共 {{ items.length }} 项</template>
  </p>
  <template v-if="pillMode && items.length">
    <div class="pill-row">
      <details v-for="(item, index) in visible" :key="index" class="dimension-pill">
        <summary>
          <strong>{{ item.label }}</strong>
          <span v-if="levelOf(item)" class="pill-level">{{ levelOf(item) }}</span>
          <span v-else-if="kindOf(item)" class="pill-level none">{{ kindOf(item) }}</span>
        </summary>
        <div class="pill-body">
          <dl v-if="item.conceptCode || item.disclosedLevelText || item.fields?.length" class="fields">
            <div v-if="item.conceptCode">
              <dt>{{ kindOf(item) === '证书' ? '证书词条编号' : '标准编码' }}</dt>
              <dd>{{ item.conceptCode }}</dd>
            </div>
            <div v-if="item.disclosedLevelText || item.disclosedLevel">
              <dt>披露等级</dt>
              <dd>{{ item.disclosedLevelText || item.disclosedLevel }}</dd>
            </div>
            <div v-for="field in item.fields ?? []" :key="field.key">
              <dt>{{ field.label }}</dt>
              <dd>{{ field.value }}</dd>
            </div>
          </dl>
          <PortraitEvidence :evidence="item.evidence" :detail="detail" />
        </div>
      </details>
    </div>
  </template>
  <div v-else v-for="(item, index) in visible" :key="index" class="dimension-item">
    <details>
      <summary>
        <strong>{{ item.label }}</strong
        ><small v-if="item.historical">历史补充</small
        ><span v-if="item.detail && item.detail !== item.label">{{ item.detail }}</span>
      </summary>
      <dl class="fields">
        <div v-if="item.conceptCode">
          <dt>标准编码</dt>
          <dd>{{ item.conceptCode }}</dd>
        </div>
        <div v-if="item.disclosedLevelText || item.disclosedLevel">
          <dt>披露等级</dt>
          <dd>{{ item.disclosedLevelText || item.disclosedLevel }}</dd>
        </div>
        <div v-for="field in item.fields ?? []" :key="field.key">
          <dt>{{ field.label }}</dt>
          <dd>{{ field.value }}</dd>
        </div>
      </dl>
      <PortraitEvidence :evidence="item.evidence" :detail="detail" />
    </details>
  </div>
  <button
    v-if="items.length > previewSize"
    type="button"
    class="text-button show-all"
    :aria-expanded="expanded"
    @click="expanded = !expanded"
  >
    {{ expanded ? '收起其余条目' : '展开其余 ' + (items.length - previewSize) + ' 项' }}
  </button>
</template>

<style scoped>
.basis {
  margin: 0 0 8px;
  color: var(--quiet);
  font-size: var(--font-size-meta);
}
.dimension-item {
  padding: 6px 0;
  border-top: 1px solid var(--soft-rule);
  overflow-wrap: anywhere;
}
.dimension-item summary {
  cursor: pointer;
  padding: 4px 0;
  color: var(--candidate-teal);
}
.dimension-item summary span {
  display: -webkit-box;
  -webkit-line-clamp: 2;
  -webkit-box-orient: vertical;
  overflow: hidden;
  margin: 2px 0 0 15px;
  color: var(--ink);
}
.dimension-item details[open] summary span {
  display: block;
  white-space: pre-line;
}
.dimension-item small {
  margin-inline-start: 6px;
  font-size: var(--font-size-caption);
  color: var(--quiet);
}
.fields {
  margin: 0;
  overflow-wrap: anywhere;
}
.fields div {
  display: grid;
  grid-template-columns: minmax(72px, 23%) minmax(0, 1fr);
  gap: 8px;
  padding-block: 2px;
}
.fields dt {
  color: var(--detail-title-color, var(--quiet));
  font-size: var(--font-size-meta);
}
.fields dd {
  margin: 0;
  white-space: pre-line;
}
.show-all {
  margin-top: 6px;
}
/* 胶囊标签（证书与语言、技能与方法） */
.pill-row {
  display: flex;
  flex-wrap: wrap;
  align-items: start;
  gap: 7px 8px;
  min-width: 0;
}
.dimension-pill {
  max-width: 100%;
  border: 1px solid color-mix(in srgb, var(--candidate-purple) 24%, var(--paper));
  border-radius: 999px;
  background: color-mix(in srgb, var(--candidate-purple) 6%, var(--paper));
  color: var(--candidate-purple);
  overflow-wrap: anywhere;
}
.dimension-pill[open] {
  border-radius: 12px;
}
.dimension-pill summary {
  display: inline-flex;
  align-items: baseline;
  gap: 6px;
  padding: 4px 12px;
  cursor: pointer;
  list-style: none;
}
.dimension-pill summary::-webkit-details-marker {
  display: none;
}
.dimension-pill summary strong {
  font-weight: var(--font-weight-semibold);
}
.dimension-pill summary::after {
  content: '展开';
  color: var(--quiet);
  font-size: var(--font-size-caption);
}
.dimension-pill[open] summary::after {
  content: '收起';
}
.pill-level {
  flex: none;
  padding: 1px 8px;
  border-radius: 999px;
  background: color-mix(in srgb, var(--candidate-purple) 14%, var(--paper));
  font-size: var(--font-size-caption);
  font-weight: var(--font-weight-semibold);
}
.pill-level.none {
  background: transparent;
  color: var(--quiet);
  font-weight: var(--font-weight-regular);
}
.pill-body {
  display: grid;
  gap: 7px;
  margin: 2px 12px 10px;
  padding-top: 7px;
  border-top: 1px solid color-mix(in srgb, var(--candidate-purple) 16%, var(--paper));
}
</style>
