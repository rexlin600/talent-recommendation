<script setup lang="ts">
import { computed } from 'vue'
import type { TalentDetail, TalentPortrait } from '../../api/talents'
import PortraitFindings from './PortraitFindings.vue'

const props = defineProps<{ portrait: TalentPortrait; detail: TalentDetail }>()
const rules = [
  { key: 'employment_gap', label: '履历空档' }, { key: 'date_conflict', label: '时间或经历冲突' },
  { key: 'industry_change', label: '跨行业' }, { key: 'frequent_moves', label: '频繁跳槽提示' },
] as const
const statusLabels = { triggered: '命中 · 待核实', not_triggered: '未命中', insufficient: '资料不足' }
const checks = computed(() => rules.map(rule => ({
  ...rule, result: props.portrait.riskAssessment?.checks.find(check => check.key === rule.key),
})))
</script>

<template>
  <div class="risk-assessment">
    <p v-if="portrait.riskAssessment" class="assessment-meta">
      <span>画像第 {{ portrait.profileVersion }} 版</span><span>评估日 {{ portrait.riskAssessment.assessedOn }}</span>
      <span>规则版本 {{ portrait.riskAssessment.ruleVersion }}</span>
    </p>
    <p v-else class="assessment-meta">画像第 {{ portrait.profileVersion }} 版未记录这四项规则的评估结果。</p>
    <div v-for="{ key, label, result } in checks" :key="key" class="rule-row" :data-rule="key">
      <h4>{{ result?.label || label }}</h4>
      <span class="decision" :data-status="result?.status">{{ result ? statusLabels[result.status] : '未评估' }}</span>
      <p v-if="result?.basis" class="rule-basis">{{ result.basis }}</p>
      <template v-if="result">
        <PortraitFindings :findings="result.items" label="判定明细" :detail="detail" />
        <PortraitFindings :findings="result.contextItems ?? []" label="相关背景" :detail="detail" />
      </template>
    </div>
  </div>
</template>

<style scoped>
.risk-assessment { min-width: 0; overflow-wrap: anywhere; }
.assessment-meta { display: flex; flex-wrap: wrap; gap: 4px 14px; color: var(--quiet); font-size: var(--font-size-meta); margin: 0 0 6px; }
.rule-row { display: grid; grid-template-columns: minmax(0, 1fr) auto; align-items: baseline; gap: 4px 10px; padding: 9px 0; border-top: 1px solid var(--soft-rule); }
.rule-row:last-child { padding-bottom: 0; }
.rule-row h4, .rule-basis { margin: 0; }
.rule-row h4 { font-size: var(--font-size-subheading); }
.rule-basis { grid-column: 1 / -1; white-space: pre-line; }
.decision { padding: 2px 6px; border-radius: 4px; color: var(--quiet); background: var(--desk); font-size: var(--font-size-meta); }
.decision[data-status='triggered'] { color: var(--candidate-orange); background: #fff4e4; }
.decision[data-status='not_triggered'] { color: var(--candidate-teal); background: var(--accent-soft); }
</style>
