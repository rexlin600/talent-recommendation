<script setup lang="ts">
import RecordLink from '../../components/management/RecordLink.vue'
import { computed } from 'vue'
import type { components } from '../../api/schema'
import { formatWorkDuration, resumeEducationLabel } from '../resumes/resumePresentation'

type Candidate = components['schemas']['RecommendationCandidate']
const props = defineProps<{ candidate: Candidate }>()
const summary = computed(() => props.candidate.profileSummary)
const facts = computed(() => {
  const s = summary.value
  if (!s) return []
  const degree = resumeEducationLabel(s.educationLevel)
  return [
    s.totalWorkMonths == null ? '' : formatWorkDuration(s.totalWorkMonths) + '经验',
    degree && s.educationStatus === 'ongoing' ? degree + '在读' : degree,
    s.currentLocation?.replaceAll('/', ' '),
  ].filter(Boolean)
})
const expectation = computed(() =>
  [
    summary.value?.expectedTitle || summary.value?.expectedFunction,
    summary.value?.expectedCity?.replaceAll('/', ' '),
  ]
    .filter(Boolean)
    .join('　'),
)
</script>

<template>
  <div class="candidate-name">
    <span class="candidate-avatar" :aria-label="'推荐顺序 ' + candidate.position" role="img">
      {{ Array.from(candidate.displayName?.trim() || '')[0] || '人' }}
    </span>
    <div class="candidate-profile">
      <div class="identity-line">
        <h3>
          <RecordLink class="candidate-link" :to="{ name: 'talents', query: { id: candidate.talentId } }">{{
            candidate.displayName || '人才 #' + candidate.talentId
          }}</RecordLink>
        </h3>
        <span v-for="fact in facts" :key="fact" class="candidate-fact">{{ fact }}</span>
      </div>
      <div v-if="summary?.recentPosition || summary?.recentCompany" class="profile-line">
        <span>最近任职</span>
        <div>
          <strong v-if="summary.recentPosition">{{ summary.recentPosition }}</strong
          ><span v-if="summary.recentCompany" class="recent-company">{{ summary.recentCompany }}</span>
        </div>
      </div>
      <div v-if="expectation" class="profile-line">
        <span>求职期望</span>
        <div>{{ expectation }}</div>
      </div>
      <div v-if="summary?.schoolName || summary?.majorName" class="profile-line">
        <span>教育经历</span>
        <div>
          <span v-if="summary.schoolName" class="school">{{ summary.schoolName }}</span
          ><span v-if="summary.majorName">{{ summary.majorName }}</span>
        </div>
      </div>
    </div>
  </div>
</template>

<style scoped>
.candidate-name {
  min-width: 0;
  display: flex;
  align-items: flex-start;
  gap: 11px;
}
.candidate-name h3 {
  margin: 0;
}
.candidate-link {
  color: var(--candidate-blue);
  font-size: var(--font-size-title);
  font-weight: var(--font-weight-strong);
  text-decoration: none;
}
.candidate-link:hover {
  text-decoration: underline;
  text-underline-offset: 3px;
}
.candidate-avatar {
  flex: none;
  display: grid;
  place-items: center;
  width: 40px;
  height: 40px;
  border-radius: 50%;
  color: var(--candidate-blue);
  background: color-mix(in srgb, var(--candidate-blue) 10%, var(--paper));
  font-size: var(--font-size-title);
  font-weight: var(--font-weight-bold);
}
.candidate-profile {
  min-width: 0;
  overflow-wrap: anywhere;
}
.identity-line {
  display: flex;
  align-items: baseline;
  flex-wrap: wrap;
  gap: 3px 8px;
  margin-block-end: 7px;
}
.candidate-fact {
  color: var(--ink);
  font-size: var(--font-size-body);
}
.candidate-fact + .candidate-fact {
  padding-inline-start: 8px;
  border-inline-start: 1px solid var(--rule);
  line-height: var(--line-height-symbol);
}
.profile-line {
  display: grid;
  grid-template-columns: auto minmax(0, 1fr);
  align-items: baseline;
  gap: 8px;
  margin-block-start: 4px;
}
.profile-line > span {
  color: var(--quiet);
  font-size: var(--font-size-meta);
}
.profile-line > div {
  display: flex;
  align-items: baseline;
  flex-wrap: wrap;
  gap: 2px 9px;
}
.profile-line strong {
  font-weight: var(--font-weight-semibold);
}
.recent-company {
  color: var(--candidate-teal);
}
.school {
  color: var(--candidate-purple);
}
@container talent-panel (max-width: 34rem) {
  .candidate-name {
    gap: 8px;
  }
  .candidate-avatar {
    width: 34px;
    height: 34px;
  }
}
</style>
