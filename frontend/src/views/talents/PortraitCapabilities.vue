<script setup lang="ts">
import { computed, ref, watch } from 'vue'
import type { ProfileDimension, ProfileEvidence } from '../../api/talents'
import PortraitEvidence from './PortraitEvidence.vue'

const props = defineProps<{ dimensions: ProfileDimension[] }>()
type Basis = 'practice' | 'declared' | 'historical'
type Capability = {
  id: string; label: string; levels: Set<number>; stated: Set<string>
  sources: Record<Basis, Map<string, ProfileEvidence>>
}
const basisLabels: Record<Basis, string> = { practice: '实践', declared: '自述', historical: '历史' }
const basisOrder: Basis[] = ['practice', 'declared', 'historical']
const labels = ['', '了解', '掌握', '熟练', '精通', '专家']
const open = ref(new Set<string>())
const showAll = ref(false)
const rows = computed(() => {
  const groups = new Map<string, Capability>()
  for (const dimension of props.dimensions) {
    const skill = dimension.key === 'skill_method'
    if (!skill && dimension.key !== 'credential_language') continue
    for (const item of dimension.items) {
      if (!skill && !item.evidence.some(e => e.sourceType === 'resume_language')) continue
      const id = dimension.key + ':' + (item.conceptCode || item.label.trim().toLowerCase())
      let group = groups.get(id)
      if (!group) {
        group = { id, label: item.label, levels: new Set(), stated: new Set(),
          sources: { practice: new Map(), declared: new Map(), historical: new Map() } }
        groups.set(id, group)
      }
      if (!item.historical) {
        if (item.disclosedLevel != null) group.levels.add(item.disclosedLevel)
        if (item.disclosedLevelText) group.stated.add(item.disclosedLevelText)
      }
      for (const ref of item.evidence) {
        const basis = item.historical ? 'historical' : (ref.sourceType === 'resume_project_experience' || ref.sourceType === 'resume_work_experience') ? 'practice' : 'declared'
        const source = [ref.resumeId, ref.sourceType, ref.recordId].join(':')
        if (!group.sources[basis].has(source)) group.sources[basis].set(source, ref)
      }
    }
  }
  function priority(row: Capability) {
    if (row.levels.size || row.stated.size) return 0
    if (row.sources.practice.size) return 1
    if (row.sources.declared.size) return 2
    return 3
  }
  return Array.from(groups.values()).sort((a, b) => priority(a) - priority(b))
})
const visible = computed(() => showAll.value ? rows.value : rows.value.slice(0, 4))
function toggle(key: string) {
  if (open.value.has(key)) open.value.delete(key)
  else open.value.add(key)
}
watch(() => props.dimensions, () => { open.value.clear(); showAll.value = false })
</script>

<template>
  <section class="capabilities" aria-label="能力表现">
    <div class="cap-heading"><h3>能力表现</h3><span>技能、方法与语言 · {{ rows.length }} 项</span></div>
    <p v-if="!rows.length" class="absent">当前资料尚无可展示的技能、方法或语言能力。</p>
    <table v-else>
      <thead><tr><th scope="col">能力</th><th scope="col">披露的熟练度</th><th scope="col">来源依据</th></tr></thead>
      <tbody>
        <template v-for="row in visible" :key="row.id">
          <tr>
            <th scope="row" class="cap-name">{{ row.label }}</th>
            <td>
              <div v-for="value in row.levels" :key="value" class="skill-level">
                <span class="scale" role="meter" :aria-label="row.label + '熟练度'" aria-valuemin="1" aria-valuemax="5" :aria-valuenow="value" :aria-valuetext="labels[value]">
                  <i v-for="step in 5" :key="step" :class="{ filled: step <= value }"></i>
                </span><span>{{ labels[value] }}</span>
              </div>
              <span v-if="row.stated.size" class="exact-grade">{{ [...row.stated].join('、') }}</span>
              <span v-if="!row.levels.size && !row.stated.size" class="undisclosed">未披露</span>
            </td>
            <td>
              <button type="button" class="basis-control" :aria-expanded="open.has(row.id)" :aria-label="'查看' + row.label + '的来源证据'" @click="toggle(row.id)">
                <template v-for="kind in basisOrder" :key="kind"><span v-if="row.sources[kind].size" class="basis-tag" :class="kind">{{ basisLabels[kind] }} {{ row.sources[kind].size }}</span></template>
                <span aria-hidden="true" class="caret">{{ open.has(row.id) ? '▴' : '▾' }}</span>
              </button>
            </td>
          </tr>
          <tr v-if="open.has(row.id)" class="cap-evidence"><td colspan="3">
            <template v-for="kind in basisOrder" :key="kind"><div v-if="row.sources[kind].size">
              <strong>{{ basisLabels[kind] }}依据</strong><PortraitEvidence :evidence="[...row.sources[kind].values()]" />
            </div></template>
          </td></tr>
        </template>
      </tbody>
    </table>
    <button v-if="rows.length > 4" type="button" class="text-button all" :aria-expanded="showAll" @click="showAll = !showAll">{{ showAll ? '收起其余能力' : '查看全部 ' + rows.length + ' 项能力' }}</button>
  </section>
</template>

<style scoped>
.capabilities { border: 1px solid var(--rule); border-radius: 7px; background: var(--paper); min-width: 0; overflow: clip; }
.cap-heading { display: flex; align-items: baseline; justify-content: space-between; flex-wrap: wrap; gap: 4px 12px; padding: 9px 13px; }
.cap-heading h3 { margin: 0; }
.cap-heading span, .undisclosed { color: var(--quiet); font-size: var(--font-size-caption); }
.capabilities table { border-collapse: collapse; width: 100%; table-layout: fixed; }
.capabilities th, .capabilities td { text-align: left; padding: 5px 12px; overflow-wrap: anywhere; }
.capabilities thead th { background: #f2f7f5; color: var(--quiet); font-size: var(--font-size-caption); font-weight: var(--font-weight-medium); }
.capabilities tbody tr { border-top: 1px solid var(--soft-rule); }
.cap-name { color: var(--candidate-purple); font-size: var(--font-size-body); font-weight: var(--font-weight-semibold); }
.skill-level, .scale, .basis-control { display: inline-flex; align-items: center; gap: 3px; }
.skill-level { flex-wrap: wrap; gap: 5px; color: var(--candidate-purple); }
.scale i { width: 9px; height: 6px; border-radius: 2px; background: #e5e0eb; }
.scale .filled { background: #705287; }
.exact-grade { color: var(--candidate-blue); }
.basis-control { flex-wrap: wrap; justify-content: start; border: 0; background: transparent; padding: 3px 0; cursor: pointer; }
.basis-tag { padding: 2px 6px; border-radius: 3px; font-size: var(--font-size-caption); font-weight: var(--font-weight-semibold); white-space: nowrap; }
.practice { background: #e5f2eb; color: #225e4e; }
.declared { background: #eee9f3; color: #60467b; }
.historical { background: #f4ecdf; color: #784c20; }
.caret { color: var(--quiet); }
.all { margin: 4px 12px 7px; }
.absent { color: var(--quiet); padding: 0 13px 10px; margin: 0; }
.cap-evidence td { background: #f8faf9; }
.cap-evidence strong { color: var(--quiet); font-size: var(--font-size-meta); }
@container (max-width: 500px) {
  .capabilities th, .capabilities td { padding: 5px 7px; }
  .basis-control { min-height: 32px; }
}
</style>
