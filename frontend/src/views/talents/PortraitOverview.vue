<script setup lang="ts">
import { computed } from 'vue'
import { ArrowRight, Briefcase, Collection, Flag, OfficeBuilding, Reading, Suitcase, Tools } from '@element-plus/icons-vue'
import type { ProfileFeature, ProfileFeatureGroup, TalentPortrait } from '../../api/talents'
import { basisLabels, chapters, featureLabel, overviewFacts, topicLabels } from './portraitFeatures'
import PortraitFeatureEvidence from './PortraitFeatureEvidence.vue'

const props = defineProps<{ portrait: TalentPortrait }>()
const emit = defineEmits<{ navigate: [key: string] }>()
const icons = { education: Reading, industry: OfficeBuilding, role: Briefcase, skill: Tools, language: Collection, management: Flag, experience: Suitcase }
const boards = computed(() => chapters.flatMap(chapter => {
  const keys: readonly ProfileFeatureGroup['key'][] = chapter.groups
  return (props.portrait.featureGroups ?? []).filter(group => keys.includes(group.key) && group.items.length)
    .map(group => ({ topic: group.key, facts: overviewFacts(group), target: chapter.key }))
}))
function subline(item: ProfileFeature) {
  if (item.basis === 'project_context') return item.fields.find(f => f.key === 'project')?.value || item.value
  if (['language_record', 'skill_declared'].includes(item.basis) && !item.fields.some(field => field.key === 'level')) {
    return '等级未披露'
  }
  if (item.value !== item.label) return item.value.replace(item.label + '：', '')
  return item.fields.find(f => f.value !== item.label)?.value
}
function matches(a: ProfileFeature, b: ProfileFeature) {
  return a.groupKey === b.groupKey && a.basis === b.basis && a.label === b.label && a.value === b.value && a.historical === b.historical
}
const additions = computed(() => {
  const visible = boards.value.flatMap(board => board.facts)
  return (props.portrait.featuredFeatures ?? []).filter(item => !visible.some(fact => matches(fact, item)))
})
function emphasized(item: ProfileFeature) {
  return item.basis === 'school_directory' || item.fields.some(field => field.key === 'level')
}
</script>

<template>
  <div v-if="boards.length" class="fact-board">
    <article v-for="board in boards" :key="board.topic" class="topic" :data-theme="board.topic">
      <button type="button" class="topic-link" :data-topic="board.topic" @click="emit('navigate', board.target)">
        <span class="topic-heading"><component :is="icons[board.topic]" aria-hidden="true" />{{ topicLabels[board.topic] }}<ArrowRight class="next" aria-hidden="true" /></span>
        <span v-for="(item, index) in board.facts" :key="index" class="signal">
          <strong>{{ featureLabel(item) }}</strong>
          <span v-if="subline(item)" class="signal-value" :class="{ emphasized: emphasized(item) }">{{ subline(item) }}</span>
          <small>{{ item.historical ? '历史补充 · ' : '' }}{{ basisLabels[item.basis] }}</small>
        </span>
      </button>
      <details class="topic-source"><summary>查看依据</summary>
        <div v-for="(item, i) in board.facts" :key="i">
          <strong v-if="board.facts.length > 1">{{ featureLabel(item) }}</strong>
          <PortraitFeatureEvidence :item="item" expanded />
        </div>
      </details>
    </article>
  </div>
  <p v-else class="quiet">{{ portrait.summaryText || '此版本尚无可展示的结构化特征。' }}</p>
  <div v-if="additions.length" class="highlights">
    <h4>精选事实</h4>
    <details v-for="(item, i) in additions" :key="i" class="selected-fact">
      <summary><span class="lead">{{ basisLabels[item.basis] }}</span> <strong>{{ featureLabel(item) }}</strong><span v-if="item.value !== item.label"> · {{ item.value }}</span><span v-if="item.historical"> · 历史补充</span></summary>
      <PortraitFeatureEvidence :item="item" expanded />
    </details>
  </div>
  <div v-else-if="!boards.length && portrait.strengths?.length" class="highlights">
    <h4>已发布的职业优势</h4><p v-for="item in portrait.strengths.slice(0, 2)" :key="item.title">{{ item.title }}</p>
    <button type="button" class="text-button" @click="emit('navigate', 'findings')">查看职业优势与依据</button>
  </div>
</template>

<style scoped>
.fact-board { display: grid; grid-template-columns: repeat(3, minmax(0, 1fr)); gap: 6px; }
.topic {
  --tone: #276b63; --tint: #edf6f3;
  min-width: 0; display: flex; flex-direction: column; align-items: stretch; gap: 4px;
  padding: 0; border: 1px solid var(--soft-rule); border-top: 2px solid var(--tone);
  border-radius: 4px; background: linear-gradient(145deg,var(--tint),var(--paper) 90%); text-align: start; color: var(--ink);
}
.topic[data-theme='education'], .topic[data-theme='skill'] { --tone: #6a5289; --tint: #f5f1fa; }
.topic[data-theme='role'], .topic[data-theme='experience'] { --tone: #38687f; --tint: #edf5f8; }
.topic[data-theme='language'] { --tone: #94642a; --tint: #fbf6ed; }
.topic[data-theme='management'] { --tone: #87535c; --tint: #faf0f2; }
.topic:focus-within, .topic:hover { border-color: var(--tone); }
.topic-link { flex: 1; align-content: start; display: grid; gap: 5px; width: 100%; min-width: 0; text-align: start; background: transparent; border: 0; padding: 9px 10px 0; color: var(--ink); }
.topic-source { margin: 0 10px 6px; }
.topic-source > summary { width: fit-content; cursor: pointer; color: var(--tone); font-size: var(--font-size-caption); }
.topic-source > div { margin: 5px 0; overflow-wrap: anywhere; }
.topic:has(.topic-source[open]) { grid-column: 1 / -1; }
.topic-heading { display: flex; align-items: center; gap: 4px; color: var(--tone); font-size: var(--font-size-caption); font-weight: var(--font-weight-semibold); }
.topic-heading svg { flex: none; width: 13px; height: 13px; }
.topic-heading .next { margin-left: auto; width: 11px; }
.signal { display: flex; align-items: baseline; flex-wrap: wrap; gap: 1px 4px; overflow-wrap: anywhere; }
.signal strong, .signal-value { display: -webkit-box; -webkit-box-orient: vertical; overflow: hidden; -webkit-line-clamp: 2; }
.signal strong { font-size: var(--font-size-subheading); }
.signal-value { color: var(--ink); font-size: var(--font-size-meta); }
.signal-value.emphasized { font-size: var(--font-size-subheading); font-weight: var(--font-weight-bold); color: var(--tone); }
.signal small { width: 100%; color: var(--quiet); font-size: var(--font-size-caption); }
.highlights { margin-top: 12px; }
.highlights h4 { margin: 0 0 5px; color: var(--ink); }
.selected-fact { border-top: 1px solid var(--soft-rule); padding: 5px 0; overflow-wrap: anywhere; }
.selected-fact > summary { cursor: pointer; }
.selected-fact > summary::marker { color: var(--candidate-teal); }
.selected-fact > .feature-evidence { margin: 4px 0 2px 14px; }
.lead { color: var(--candidate-teal); margin-right: 5px; font-size: var(--font-size-caption); }
.quiet { color: var(--quiet); }
@container (max-width: 720px) { .fact-board { grid-template-columns: repeat(2, minmax(0, 1fr)); } }
@container (max-width: 450px) { .topic-link { padding: 7px 7px 0; }.topic-source { margin-inline: 7px; } }
</style>
