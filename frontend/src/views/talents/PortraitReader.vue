<script setup lang="ts">
import { ref } from 'vue'
import type { ProfileFeatureGroup, TalentPortrait } from '../../api/talents'
import RecordTime from '../../components/management/RecordTime.vue'
import PortraitDirectory from './PortraitDirectory.vue'
import PortraitOverview from './PortraitOverview.vue'
import PortraitFeatureRows from './PortraitFeatureRows.vue'
import PortraitEvidence from './PortraitEvidence.vue'
import PortraitCapabilities from './PortraitCapabilities.vue'
import PortraitFindings from './PortraitFindings.vue'
import PortraitChart from './PortraitChart.vue'
import { chapters } from './portraitFeatures'

const props = defineProps<{ portrait: TalentPortrait; sourceCount: number }>()
defineEmits<{ sources: [] }>()
const directory = ref<InstanceType<typeof PortraitDirectory>>()
const groupedChapters = chapters.filter(section => section.groups.length || section.key === 'intent')
const dimensions: Record<string, string[]> = {
  education: ['education'], career: ['industry_company', 'position_function'], skill: ['skill_method'],
  language: ['credential_language'], experience: ['experience'], intent: ['intent'],
}
function groupsFor(keys: readonly ProfileFeatureGroup['key'][]) {
  return (props.portrait.featureGroups ?? []).filter(group => keys.includes(group.key))
}
function dimsFor(section: string) {
  return (props.portrait.dimensions ?? []).filter(group => dimensions[section]?.includes(group.key))
}
</script>

<template>
  <PortraitDirectory ref="directory">
    <template #overview><PortraitOverview :portrait="portrait" @navigate="directory?.go($event)" /></template>
    <template v-for="section in groupedChapters" :key="section.key" #[section.key]>
      <div class="chapter-content">
        <template v-if="portrait.featureGroups?.length && section.key !== 'intent'">
          <PortraitFeatureRows v-for="group in groupsFor(section.groups)" :key="group.key" :group="group" :chapter-title="section.title" />
        </template>
        <template v-else>
          <div v-for="dim in dimsFor(section.key)" :key="dim.key" class="dimension-records">
            <h4 v-if="dimsFor(section.key).length > 1">{{ dim.label }}</h4>
            <p v-if="!dim.items.length" class="quiet">{{ dim.basis || '此版本暂无已确认记录。' }}</p>
            <article v-for="(fact, index) in dim.items" :key="index" class="legacy-record">
              <strong>{{ fact.label }}</strong><small v-if="fact.historical">历史补充</small>
              <p v-if="fact.detail !== fact.label">{{ fact.detail }}</p>
              <details><summary>来源依据（{{ fact.evidence.length }}）</summary><PortraitEvidence :evidence="fact.evidence" /></details>
            </article>
          </div>
          <p v-if="!dimsFor(section.key).length" class="quiet">此版本暂无已确认记录。</p>
        </template>
        <PortraitCapabilities v-if="section.key === 'skill'" :dimensions="portrait.dimensions ?? []" />
      </div>
    </template>
    <template #findings>
      <PortraitFindings :portrait="portrait" />
      <div class="source-archive">
        <span v-if="portrait.generatedAt">发布时间 <RecordTime :value="portrait.generatedAt" /></span>
        <button type="button" class="text-button" @click="$emit('sources')">查看关联简历（{{ sourceCount }}）</button>
      </div>
    </template>
    <template #coverage><PortraitChart :dimensions="portrait.dimensions ?? []" /></template>
  </PortraitDirectory>
</template>

<style scoped>
.chapter-content { display: grid; gap: 12px; }
.dimension-records h4, .quiet { margin: 0; }
.legacy-record { padding: 6px 0; border-bottom: 1px solid var(--soft-rule); overflow-wrap: anywhere; }
.legacy-record p { margin: 3px 0; white-space: pre-line; }
.legacy-record summary { cursor: pointer; color: var(--accent); font-size: var(--font-size-meta); }
.legacy-record small { margin-inline-start: 6px; }
.quiet, .legacy-record small, .source-archive { color: var(--quiet); }
.source-archive { display: flex; align-items: center; justify-content: space-between; flex-wrap: wrap; gap: 6px; padding-top: 10px; font-size: var(--font-size-caption); }
</style>
