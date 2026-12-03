<script setup lang="ts">
import { computed } from 'vue'
import type { TalentDetail, TalentPortrait } from '../../api/talents'
import PortraitDirectory from './PortraitDirectory.vue'
import PortraitDerivedFeatures from './PortraitDerivedFeatures.vue'
import PortraitFindings from './PortraitFindings.vue'
import { featureDimensions } from './portraitFeatures'
import { portraitDimensions } from './talentPresentation'
import PortraitDimensionFacts from './PortraitDimensionFacts.vue'
import PortraitRiskAssessment from './PortraitRiskAssessment.vue'
import PortraitOverview from './PortraitOverview.vue'
import { buildPortraitBrief } from './portraitBrief'

const props = defineProps<{ portrait: TalentPortrait; detail: TalentDetail }>()
const brief = computed(() => buildPortraitBrief(props.portrait, props.detail))
const features = computed(() => props.portrait.featureGroups?.length
  ? props.portrait.featureGroups.flatMap(group => group.items)
  : props.portrait.featuredFeatures ?? [])
const chapters = computed(() => [
  { key: 'overview', title: '画像概览' },
  ...portraitDimensions.map(dimension => ({ key: 'facts-' + dimension.key, title: dimension.title })),
  { key: 'risk-assessment', title: '风险与冲突' },
  { key: 'job-fit', title: '岗位要求对照' },
  ...(brief.value.practices.length ? [{ key: 'experience', title: '代表实践' }] : []),
  ...(brief.value.questions.length ? [{ key: 'questions', title: '待核实事项' }] : []),
])
</script>

<template>
  <PortraitDirectory :chapters="chapters">
    <template #overview>
      <PortraitOverview :brief="brief" />
      <details v-if="portrait.strengths?.length" class="original-findings">
        <summary>全部优势判断 · {{ portrait.strengths.length }} 项</summary>
        <PortraitFindings :findings="portrait.strengths" :detail="detail" />
      </details>
    </template>
    <template v-for="dimension in portraitDimensions" :key="dimension.key" #[`facts-${dimension.key}`]>
      <PortraitDimensionFacts :dimension-key="dimension.key" :detail="detail"
        :dimension="portrait.dimensions?.find(item => item.key === dimension.key)" />
      <PortraitDerivedFeatures :features="features.filter(feature => featureDimensions[feature.groupKey] === dimension.key)" :detail="detail" />
    </template>
    <template #risk-assessment><PortraitRiskAssessment :portrait="portrait" :detail="detail" /></template>
    <template #job-fit><slot name="job-fit" /></template>
    <template #experience>
      <ul class="practices">
        <li v-for="p in brief.practices" :key="p.source + p.label">
          <div><strong>{{ p.label }}</strong><small v-if="p.context">{{ p.context }}</small></div>
          <p>{{ p.text }}</p>
        </li>
      </ul>
    </template>
    <template #questions>
      <ul class="questions">
        <li v-for="q in brief.questions" :key="q.title + q.text"><strong>{{ q.title }}</strong><span>{{ q.text }}</span></li>
      </ul>
      <details v-if="portrait.risks?.length" class="original-findings">
        <summary>全部待核实判断 · {{ portrait.risks.length }} 项</summary>
        <PortraitFindings :findings="portrait.risks" :detail="detail" />
      </details>
    </template>
  </PortraitDirectory>
</template>

<style scoped>
.original-findings { margin-top: 9px; border-top: 1px solid var(--rule); padding-top: 5px; }
.original-findings > summary { color: var(--accent); cursor: pointer; padding-block: 4px; }
.original-findings :deep(.finding) { margin-inline-start: 12px; }
.practices, .questions { list-style: none; padding: 0; margin: 0; display: grid; gap: 0; }
.practices li, .questions li { min-width: 0; padding: 8px 0; border-top: 1px solid var(--soft-rule); overflow-wrap: anywhere; }
.practices li:first-child, .questions li:first-child { border-top: 0; padding-top: 0; }
.practices li:last-child, .questions li:last-child { padding-bottom: 0; }
.practices li div, .questions li { display: flex; flex-wrap: wrap; align-items: baseline; gap: 2px 9px; }
.practices strong { color: var(--candidate-teal); }
.practices small { color: var(--quiet); font-size: var(--font-size-meta); }
.practices p { margin: 3px 0 0; }
.questions strong { color: var(--candidate-orange); }
</style>
