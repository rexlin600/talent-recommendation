<script setup lang="ts">
import { computed } from 'vue'
import { CollectionTag } from '@element-plus/icons-vue'
import type { TalentSummary } from '../../api/talents'
import { portraitDimensions } from './talentPresentation'
import { talentProfileStatus } from '../../api/talents'

const props = defineProps<{ row: TalentSummary }>()
const published = computed(() => props.row.profileState === 2 && (props.row.profileVersion ?? 0) > 0)
const highlights = computed(() => published.value ? (props.row.profileHighlights ?? []).slice(0, 2) : [])
const skills = computed(() => published.value ? (props.row.profileSkills ?? []).slice(0, 3) : [])
const facets = computed(() => published.value ? portraitDimensions.flatMap(dimension => {
  const facet = props.row.profileFacets?.find(row => row.key === dimension.key)
  return facet ? [{ ...facet, label: dimension.title }] : []
}) : [])
const risk = computed(() => published.value ? props.row.profileRiskSummary : null)
</script>

<template>
  <div v-if="highlights.length || skills.length" class="talent-signals">
    <ul v-if="highlights.length" class="talent-strengths" aria-label="人才优势">
      <li v-for="title in highlights" :key="title"><i aria-hidden="true" /><span :title="title">{{ title }}</span></li>
    </ul>
    <ul v-if="skills.length" class="talent-skills" aria-label="画像技能">
      <li v-for="skill in skills" :key="skill" :title="skill">{{ skill }}</li>
    </ul>
  </div>
  <span v-else class="profile-empty"><CollectionTag aria-hidden="true" />
    {{ published ? '暂无可展示的优势或技能' : '画像' + talentProfileStatus(row.profileState).status }}
  </span>
  <div v-if="published" class="portrait-summary">
    <div class="risk-summary" :data-hit="Boolean(risk?.triggeredCount)">
      <strong>风险与冲突</strong>
      <span v-if="!risk">本版未评估</span>
      <template v-else>
        <span v-if="risk.triggeredCount">{{ risk.triggeredCount }} 项规则命中</span>
        <span v-else-if="!risk.insufficientCount">四项规则均未命中</span>
        <span v-if="risk.insufficientCount">{{ risk.insufficientCount }} 项资料不足</span>
      </template>
    </div>
    <details class="facet-preview">
      <summary>查看画像摘要</summary>
      <dl>
        <div v-for="facet in facets" :key="facet.key"><dt>{{ facet.label }}</dt>
          <dd>{{ facet.values.join('、') || (facet.count ? '查看详情' : '本版暂无条目') }}<small v-if="facet.count"> · 共 {{ facet.count }} 项</small></dd>
        </div>
      </dl>
      <p v-if="risk">评估日 {{ risk.assessedOn }}<template v-if="risk.labels.length"> · {{ risk.labels.join('、') }}</template></p>
      <RouterLink class="text-button" :to="{ name: 'talents', query: { id: row.id } }">阅读完整画像</RouterLink>
    </details>
  </div>
</template>

<style scoped>
.talent-signals { display: grid; gap: 7px; min-width: 0; }
.talent-signals ul { list-style: none; padding: 0; margin: 0; }
.talent-strengths { display: grid; gap: 4px; }
.talent-strengths li { display: flex; align-items: baseline; gap: 7px; color: var(--ink); }
.talent-strengths i { flex: 0 0 5px; height: 5px; border-radius: 1px; background: var(--candidate-orange); }
.talent-strengths span { display: -webkit-box; -webkit-box-orient: vertical; -webkit-line-clamp: 2; overflow: hidden;
  font-size: var(--font-size-body); line-height: var(--line-height-body); overflow-wrap: anywhere; }
.talent-skills { display: flex; flex-wrap: wrap; gap: 4px; }
.talent-skills li { border: 1px solid color-mix(in srgb, var(--candidate-purple) 18%, var(--paper));
  border-radius: 4px; padding: 2px 6px; color: var(--candidate-purple);
  background: color-mix(in srgb, var(--candidate-purple) 5%, var(--paper)); font-size: var(--font-size-meta);
  max-width: 100%; overflow: hidden; text-overflow: ellipsis; white-space: nowrap; }
.profile-empty { display: inline-flex; align-items: center; gap: 5px; color: var(--quiet); font-size: var(--font-size-meta); }
.profile-empty svg { width: 13px; height: 13px; }
.portrait-summary { display: grid; gap: 4px; margin-top: 6px; overflow-wrap: anywhere; }
.risk-summary { display: flex; flex-wrap: wrap; align-items: baseline; gap: 2px 7px; color: var(--quiet); font-size: var(--font-size-meta); }
.risk-summary[data-hit='true'] span { color: var(--candidate-orange); }
.risk-summary strong { font-weight: var(--font-weight-semibold); }
.facet-preview { font-size: var(--font-size-meta); }
.facet-preview summary { color: var(--accent); cursor: pointer; padding-block: 3px; }
.facet-preview dl { margin: 1px 0 6px; }
.facet-preview dl div { display: grid; grid-template-columns: minmax(60px, auto) 1fr; gap: 6px; padding: 3px 0; border-bottom: 1px solid var(--soft-rule); }
.facet-preview dt, .facet-preview small, .facet-preview p { color: var(--quiet); }
.facet-preview dd, .facet-preview p { margin: 0; }
.facet-preview p { margin-bottom: 4px; }
</style>
