<script setup lang="ts">
import { computed } from 'vue'
import type { TalentDetail, TalentPortrait } from '../../api/talents'
import PortraitDirectory from './PortraitDirectory.vue'
import PortraitOverview from './PortraitOverview.vue'
import { buildPortraitBrief } from './portraitBrief'

const props = defineProps<{ portrait: TalentPortrait; detail: TalentDetail }>()
const brief = computed(() => buildPortraitBrief(props.portrait, props.detail))
const chapters = computed(() => [
  { key: 'overview', title: '画像概览' },
  { key: 'job-fit', title: '岗位要求对照' },
  ...(brief.value.practices.length ? [{ key: 'experience', title: '代表实践' }] : []),
  ...(brief.value.questions.length ? [{ key: 'questions', title: '待核实事项' }] : []),
])
</script>

<template>
  <PortraitDirectory :chapters="chapters">
    <template #overview><PortraitOverview :brief="brief" /></template>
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
    </template>
  </PortraitDirectory>
</template>

<style scoped>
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
