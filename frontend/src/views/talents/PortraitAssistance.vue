<script setup lang="ts">
import { computed } from 'vue'
import type { TalentDetail, TalentPortrait } from '../../api/talents'
import PortraitEvidence from './PortraitEvidence.vue'

const props = defineProps<{
  assistance: NonNullable<TalentPortrait['modelAssistance']>
  detail: TalentDetail
}>()
type AssessedItem = NonNullable<typeof props.assistance.items>[number]
const tasks = {
  experience: '经历语义补充',
  conflicts: '跨来源核对',
  facts: '原文补证',
  classification: '词库候选',
  strengths: '优势建议',
} as const
const groups = computed(() =>
  props.assistance.runs.map(run => ({
    ...run,
    label: tasks[run.task],
    proposals: props.assistance.items?.filter(item => item.task === run.task) ?? [],
  })),
)
const unavailable = computed(() =>
  groups.value.filter(group => group.status === 'unavailable').map(group => group.label),
)
const partial = computed(() =>
  groups.value.filter(group => group.status === 'partial').map(group => group.label),
)
const relationships: Record<string, string> = {
  work_industry: '简历填报行业',
  direct_business: '实际业务',
  employer_industry: '雇主行业',
  customer_industry: '客户行业',
  project_context: '项目场景',
  possible_context: '可能相关',
}
function relations(item: AssessedItem) {
  return [
    ...new Set(item.evidence.flatMap(ref => (ref.relationship ? [relationships[ref.relationship]] : []))),
  ]
}
</script>

<template>
  <div class="assistance-groups">
    <p class="assistance-status">展开条目查看对应的简历引文。</p>
    <p v-if="unavailable.length" class="assistance-status">
      暂未取得{{ unavailable.join('、') }}结果，当前已发布规则画像。
    </p>
    <p v-if="partial.length" class="assistance-status">{{ partial.join('、') }}仅发布通过校验的结果。</p>
    <template v-for="group in groups" :key="group.task">
      <div v-if="group.proposals.length" class="assistance-group">
        <h4>{{ group.label }}</h4>
        <details v-for="(item, index) in group.proposals" :key="index" class="assistance-item">
          <summary>
            {{ item.title }} <small v-if="item.conceptCode">{{ item.conceptCode }}</small>
          </summary>
          <p>
            {{ item.detail }}<span v-if="relations(item).length"> · {{ relations(item).join('、') }}</span>
          </p>
          <PortraitEvidence :evidence="item.evidence" :detail="detail" />
        </details>
      </div>
    </template>
  </div>
</template>

<style scoped>
.assistance-groups {
  display: grid;
  gap: 8px;
}
.assistance-group h4 {
  margin: 0 0 4px;
  font-size: var(--font-size-meta);
}
.assistance-item {
  border-block-start: 1px solid var(--soft-rule);
  padding: 6px 0;
  overflow-wrap: anywhere;
}
.assistance-item summary {
  color: var(--accent);
  cursor: pointer;
}
.assistance-item small {
  color: var(--quiet);
  font-size: var(--font-size-caption);
}
.assistance-item p,
.assistance-status {
  margin: 4px 0 0;
}
.assistance-status {
  color: var(--quiet);
}
</style>
