<script setup lang="ts">
import RecordLink from '../../components/management/RecordLink.vue'
import type { components } from '../../api/schema'
import { occupationalDimensions } from './reviewPresentation'

type Match = components['schemas']['OccupationalMatch']
defineProps<{ talentId: string; matches?: Match[] }>()
const labels = {
  same_position: '同岗位',
  role_family: '相近岗位',
  industry: '同行业',
  related_industry: '相近行业',
  experience: '相似实践',
}
</script>

<template>
  <section v-if="matches?.length" class="occupation-match" aria-label="相关职业经历">
    <article v-for="match in matches" :key="match.relation" :data-dimension="match.dimension">
      <h4>{{ occupationalDimensions[match.dimension] }}</h4>
      <div>
        <div v-for="(entry, index) in [match, ...(match.additionalMatches ?? [])]" :key="index">
          <div class="relation">
            <strong>{{ entry.target }}</strong>
            <span>{{
              match.workBasis === 'job_duty'
                ? '职责相符'
                : match.workBasis === 'role_practice'
                  ? '岗位实践'
                  : labels[match.relation]
            }}</span>
            <span v-if="entry.experienceLabel && entry.experienceLabel !== entry.evidence.snippet">{{
              entry.experienceLabel
            }}</span>
          </div>
          <RecordLink :to="{ name: 'resumes', query: { id: entry.evidence.resumeId, fromTalent: talentId } }">
            {{ entry.evidence.snippet }}
          </RecordLink>
        </div>
      </div>
    </article>
  </section>
</template>

<style scoped>
.occupation-match {
  margin-bottom: 12px;
  overflow-wrap: anywhere;
}
article {
  display: grid;
  grid-template-columns: 5em minmax(0, 1fr);
  gap: 10px;
  padding: 10px 0;
  border-block-end: 1px solid var(--soft-rule);
}
h4 {
  color: var(--quiet);
  margin: 0;
}
article > div {
  display: grid;
  gap: 9px;
}
.relation {
  display: flex;
  flex-wrap: wrap;
  align-items: baseline;
  gap: 5px 10px;
  margin-block-end: 4px;
}
.relation span:first-of-type {
  font-size: var(--font-size-meta);
  color: var(--accent);
}
a {
  color: var(--quiet);
  text-decoration: none;
}
a:hover {
  color: var(--accent);
  text-decoration: underline;
}
</style>
