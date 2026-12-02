<script setup lang="ts">
import { computed } from 'vue'
import { CollectionTag } from '@element-plus/icons-vue'
import type { TalentSummary } from '../../api/talents'
import { talentProfileStatus } from '../../api/talents'

const props = defineProps<{ row: TalentSummary }>()
const published = computed(() => props.row.profileState === 2 && (props.row.profileVersion ?? 0) > 0)
const highlights = computed(() => published.value ? (props.row.profileHighlights ?? []).slice(0, 2) : [])
const skills = computed(() => published.value ? (props.row.profileSkills ?? []).slice(0, 3) : [])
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
</style>
