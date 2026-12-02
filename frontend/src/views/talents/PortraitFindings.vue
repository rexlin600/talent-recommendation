<script setup lang="ts">
import { computed, ref, watch } from 'vue'
import { CircleCheck, Warning } from '@element-plus/icons-vue'
import type { TalentPortrait } from '../../api/talents'
import PortraitEvidence from './PortraitEvidence.vue'

const props = defineProps<{ portrait: TalentPortrait }>()
const allStrengths = ref(false)
const showRisks = ref(false)
watch(() => props.portrait, () => { allStrengths.value = false; showRisks.value = false })
const labels: Record<string, string> = {
  CERTIFICATE_EXPIRED: '证书续期', CERTIFICATE_VALIDITY_TO_VERIFY: '证书适用期限',
  SKILL_PRACTICE_TO_VERIFY: '技能实践案例', PERIOD_ORDER: '经历起止时间',
}
const groups = computed(() => {
  const grouped = new Map<string, TalentPortrait['risks']>()
  for (const item of props.portrait.risks ?? []) {
    const prior = grouped.get(item.code)
    if (prior) prior.push(item)
    else grouped.set(item.code, [item])
  }
  return Array.from(grouped, ([code, items]) => ({ code, items, label: labels[code] ?? items?.[0]?.title ?? '待核实事项' }))
})
</script>

<template>
  <div class="finding-columns">
    <section class="finding-pane strengths">
      <div class="finding-heading"><CircleCheck aria-hidden="true" /><h3>职业优势</h3><span>{{ portrait.strengths?.length ?? 0 }} 项</span></div>
      <p v-if="!portrait.strengths?.length" class="empty">当前资料尚无可引用的优势条目。</p>
      <details v-for="(item, i) in (allStrengths ? portrait.strengths : portrait.strengths?.slice(0, 2))" :key="i" class="finding">
        <summary>{{ item.title }}</summary><p>{{ item.detail }}</p><PortraitEvidence :evidence="item.evidence" />
      </details>
      <button v-if="(portrait.strengths?.length ?? 0) > 2" type="button" class="text-button" :aria-expanded="allStrengths" @click="allStrengths = !allStrengths">
        {{ allStrengths ? '收起其余优势' : '查看其余 ' + ((portrait.strengths?.length ?? 0) - 2) + ' 项优势' }}
      </button>
    </section>
    <section class="finding-pane risks">
      <div class="finding-heading"><Warning aria-hidden="true" /><h3>待核实事项</h3><span>{{ portrait.risks?.length ?? 0 }} 项</span></div>
      <p v-if="!groups.length" class="empty">当前来源中未发现需核实的事项。</p>
      <template v-for="group in groups" :key="group.code">
        <details class="finding">
          <summary>{{ group.items?.length === 1 ? group.items[0]?.title : group.label + '（' + group.items?.length + '）' }}</summary>
          <div v-for="(item, index) in (showRisks ? group.items : group.items?.slice(0, 2))" :key="index" class="risk-detail">
            <strong v-if="(group.items?.length ?? 0) > 1">{{ item.title }}</strong><p>{{ item.detail }}</p><PortraitEvidence :evidence="item.evidence" />
          </div>
          <button v-if="(group.items?.length ?? 0) > 2" type="button" class="text-button" :aria-expanded="showRisks" @click="showRisks = !showRisks">{{ showRisks ? '收起其余事项' : '展开此类全部事项' }}</button>
        </details>
      </template>
    </section>
  </div>
</template>

<style scoped>
.finding-columns { display: grid; grid-template-columns: repeat(2, minmax(0, 1fr)); gap: 10px; }
.finding-pane { min-width: 0; padding: 10px 13px; background: var(--paper); border: 1px solid var(--rule); border-top: 3px solid var(--candidate-teal); border-radius: 6px; }
.risks { border-top-color: #b97a3d; }
.finding-heading { display: flex; align-items: center; gap: 6px; color: var(--candidate-teal); }
.risks .finding-heading { color: var(--candidate-orange); }
.finding-heading svg { width: 16px; height: 16px; }
.finding-heading h3 { margin: 0; }
.finding-heading span { margin-left: auto; color: var(--quiet); font-size: var(--font-size-caption); }
.finding { border-top: 1px solid var(--soft-rule); margin-top: 6px; padding-top: 6px; overflow-wrap: anywhere; }
.finding summary { cursor: pointer; color: var(--ink); font-weight: var(--font-weight-semibold); }
.finding summary::marker { color: var(--candidate-teal); }
.risks summary::marker { color: var(--candidate-orange); }
.empty, .finding p { margin: 5px 0; color: var(--quiet); }
.risk-detail + .risk-detail { border-top: 1px solid var(--soft-rule); padding-top: 7px; margin-top: 7px; }
.text-button { margin-top: 7px; }
@container (max-width: 530px) { .finding-columns { grid-template-columns: minmax(0, 1fr); } }
</style>
