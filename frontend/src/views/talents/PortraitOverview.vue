<script setup lang="ts">
import { computed, ref, watch } from 'vue'
import { Compass } from '@element-plus/icons-vue'
import { facetLabels, type Facet, type PortraitBrief } from './portraitBrief'

const props = defineProps<{ brief: PortraitBrief }>()
const expanded = ref(false)
watch(() => props.brief, () => { expanded.value = false })
const themes: Facet[] = ['education', 'industry', 'employer', 'management', 'skill', 'language', 'credential']
const groups = computed(() => {
  const available = themes.map(key => ({ key, items: props.brief.features.filter(f => f.facet === key) })).filter(g => g.items.length)
  if (expanded.value) return available
  return available.slice(0, 5).map(g => ({ ...g, items: g.items.slice(0, 1) }))
})
const omitted = computed(() => props.brief.features.length - groups.value.reduce((n, g) => n + g.items.length, 0))
</script>

<template>
  <div class="overview">
    <div class="direction-panel" data-role-directions>
      <h4><Compass aria-hidden="true" />岗位方向</h4>
      <div v-if="brief.roles.length" class="directions">
        <div v-for="role in brief.roles" :key="role.name" class="direction">
          <strong class="direction-name">{{ role.name }}</strong>
          <span class="role-context">{{ role.context }}</span>
          <p v-if="role.action">{{ role.action }}</p>
        </div>
      </div>
      <p v-else class="muted">现有资料还不足以确认具体岗位方向。</p>
      <p v-if="brief.intent" class="intent"><span>求职意向</span>{{ brief.intent }}</p>
    </div>
    <div v-if="brief.features.length" class="strengths" data-highlights>
      <h4>优势特征</h4>
      <ul class="facets">
        <li v-for="group in groups" :key="group.key" :data-facet="group.key">
          <span class="facet-name">{{ facetLabels[group.key] }}</span>
          <div class="group-facts">
            <div v-for="item in group.items" :key="item.label + item.note" class="facet-fact">
              <template v-if="item.tags.length">
                <strong class="school">{{ item.label }}</strong><b v-for="tag in item.tags" :key="tag" class="chip">{{ tag }}</b>
                <small v-if="item.note" class="annotation">{{ item.note }}</small>
              </template>
              <span v-else class="chip"><strong>{{ item.label }}</strong><span v-if="item.note" class="facet-value">{{ item.note }}</span></span>
            </div>
          </div>
        </li>
      </ul>
      <button v-if="omitted || expanded" type="button" class="text-button more" :aria-expanded="expanded" @click="expanded = !expanded">{{ expanded ? '收起其余特征' : '展开其余 ' + omitted + ' 项特征' }}</button>
    </div>
    <p v-else-if="!brief.practices.length" class="muted empty">当前资料尚无可确认的优势特征。</p>
  </div>
</template>

<style scoped>
.overview { display: grid; gap: 14px; min-width: 0; }
.overview h4 { margin: 0; font-size: var(--font-size-subheading); color: var(--ink); }
.direction-panel { background: linear-gradient(110deg,#f6f7f9,#fbfcfd); border-inline-start: 3px solid #35745d; border-radius: 0 5px 5px 0; padding: 10px 14px 12px; }
.direction-panel h4 { display: flex; align-items: center; gap: 5px; color: var(--candidate-teal); }
.direction-panel h4 svg { width: 15px; height: 15px; }
.directions { display: grid; grid-template-columns: repeat(auto-fit,minmax(min(100%,220px),1fr)); gap: 8px 18px; margin-top: 4px; }
.direction { min-width: 0; overflow-wrap: anywhere; }
.direction-name { display: block; color: var(--candidate-teal); font-weight: var(--font-weight-bold); font-size: var(--font-size-emphasis); }
.role-context { display: block; color: var(--quiet); font-size: var(--font-size-meta); }
.direction p, .intent, .muted { margin: 3px 0 0; }
.intent { display: flex; gap: 6px; align-items: baseline; padding-top: 6px; }
.intent span, .muted { color: var(--quiet); }
.facets { display: grid; grid-template-columns: repeat(2, minmax(0,1fr)); gap: 7px 12px; padding: 0; margin: 8px 0 0; list-style: none; }
.facets li {
  --tone: #3b6859; --fill: #eef1f4; --rule: #d9dde3;
  display: flex; align-items: baseline; gap: 5px 8px; min-width: 0; color: var(--tone); overflow-wrap: anywhere;
}
.facets li[data-facet='education'] { grid-column: 1 / -1; }
.facets li[data-facet='education'], .facets li[data-facet='skill'] { --tone: #604b83; --fill: #f5f1fa; --rule: #ded2ec; }
.facets li[data-facet='employer'], .facets li[data-facet='industry'] { --tone: #295d78; --fill: #eff6fa; --rule: #ccdeeb; }
.facets li[data-facet='credential'], .facets li[data-facet='language'] { --tone: #79551d; --fill: #fcf6e9; --rule: #ebdcb8; }
.facets li[data-facet='management'] { --tone: #854f5a; --fill: #f9f0f2; --rule: #ecd6db; }
.facet-name { flex: none; color: var(--quiet); font-size: var(--font-size-meta); }
.group-facts, .facet-fact, .chip { display: inline-flex; flex-wrap: wrap; align-items: baseline; gap: 4px; min-width: 0; }
.chip { color: var(--tone); padding: 2px 8px; border: 1px solid var(--rule); border-radius: 14px; background: var(--fill); font-size: var(--font-size-body); }
.chip strong, .chip { font-weight: var(--font-weight-semibold); }
.school { color: var(--ink); font-size: var(--font-size-body); margin-right: 2px; }
.annotation, .facet-value { font-size: var(--font-size-meta); font-weight: var(--font-weight-regular); }
.annotation { color: var(--quiet); }
.strengths .more { margin-top: 6px; }
@container (max-width: 530px) { .facets { grid-template-columns: 1fr; }.directions { grid-template-columns: 1fr; }.direction + .direction { border-top: 1px solid #dcdfe4; padding-top: 5px; }.direction-panel { padding: 8px 10px; } }
</style>
