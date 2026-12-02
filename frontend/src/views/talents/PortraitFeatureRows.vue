<script setup lang="ts">
import { computed, ref, watch } from 'vue'
import type { ProfileFeatureGroup } from '../../api/talents'
import { basisLabels, featureLabel, topicLabels } from './portraitFeatures'
import PortraitFeatureEvidence from './PortraitFeatureEvidence.vue'

const props = defineProps<{ group: ProfileFeatureGroup; chapterTitle: string }>()
const all = ref(false)
const rows = computed(() => all.value ? props.group.items : props.group.items.slice(0, 3))
watch(() => props.group, () => { all.value = false })
</script>

<template>
  <div class="feature-group" :data-group="group.key">
    <div class="group-line"><h4 v-if="topicLabels[group.key] !== chapterTitle">{{ topicLabels[group.key] }}</h4><span>{{ group.items.length }} 项</span></div>
    <p v-if="!rows.length" class="quiet">暂无已确认的{{ topicLabels[group.key] }}记录。</p>
    <article v-for="(item, index) in rows" :key="index" class="feature-row">
      <div class="fact-identity"><strong>{{ featureLabel(item) }}</strong><span>{{ basisLabels[item.basis] }}</span><span v-if="group.key === 'skill' && !item.fields.some(field => field.key === 'level')">等级未披露</span><span v-if="item.historical">历史补充</span></div>
      <p v-if="item.value !== item.label && !item.fields.some(f => f.value === item.value)" class="fact-value">{{ item.value }}</p>
      <dl v-if="item.fields.length">
        <div v-for="field in item.fields" :key="field.key" :class="{ narrative: field.value.length > 36 }">
          <dt>{{ field.label }}</dt>
          <dd><details v-if="field.value.length > 180"><summary>{{ field.value.slice(0, 92) }}… <em>全文</em></summary>{{ field.value }}</details><template v-else>{{ field.value }}</template></dd>
        </div>
      </dl>
      <PortraitFeatureEvidence :item="item" />
    </article>
    <button v-if="group.items.length > 3" type="button" class="text-button all" :aria-expanded="all" @click="all = !all">{{ all ? '收起其余记录' : '查看全部 ' + group.items.length + ' 项' }}</button>
  </div>
</template>

<style scoped>
.feature-group { min-width: 0; }
.group-line, .fact-identity { display: flex; align-items: baseline; gap: 4px 7px; flex-wrap: wrap; }
.group-line { justify-content: space-between; color: var(--quiet); border-bottom: 1px solid var(--soft-rule); padding: 3px 0 5px; }
.group-line h4 { margin: 0; }
.group-line > span { margin-inline-start: auto; }
.group-line span, .fact-identity span { color: var(--quiet); font-size: var(--font-size-caption); }
.feature-row { border-bottom: 1px solid var(--soft-rule); padding: 8px 0; min-width: 0; overflow-wrap: anywhere; }
.fact-identity strong { color: var(--candidate-teal); font-size: var(--font-size-subheading); }
.fact-identity span { padding: 1px 5px; border-radius: 3px; background: var(--desk); }
.fact-value { margin: 4px 0; white-space: pre-line; }
dl { display: grid; grid-template-columns: repeat(auto-fit, minmax(min(100%, 175px), 1fr)); gap: 4px 12px; margin: 5px 0; }
dl > div { display: grid; grid-template-columns: auto 1fr; gap: 6px; }
.narrative { grid-column: 1 / -1; }
dt, .quiet { color: var(--quiet); }
dd { margin: 0; white-space: pre-line; }
dd summary { cursor: pointer; }
dd em { font-style: normal; color: var(--accent); }
.all { margin-top: 6px; }
</style>
