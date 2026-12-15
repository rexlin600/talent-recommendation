<script setup lang="ts">
import RecordLink from '../../components/management/RecordLink.vue'
import { computed } from 'vue'
import type { components } from '../../api/schema'
import {
  candidateReasons,
  evidenceRecordKey,
  hardChecks,
  reasonExcerpts,
  semanticSources,
} from './reviewPresentation'
type Candidate = components['schemas']['RecommendationCandidate']
const props = defineProps<{ candidate: Candidate }>()
const grades = { S: '高度对口', A: '经历对口', B: '相关经历', C: '相邻经历' } as const
const grade = computed(() => props.candidate.occupationalMatches?.[0]?.relevanceGrade)
const reasons = computed(() => candidateReasons(props.candidate))
const excerpts = computed(() => reasonExcerpts(reasons.value))
const sources = computed(() => semanticSources(props.candidate.semanticHits))
const passed = computed(() => hardChecks(props.candidate.requirements).passed)
const cityRule = computed(() =>
  passed.value.find(rule => rule.facetCode === 'BASIC.LOCATION' || rule.facetCode === 'INTENT.CITY'),
)
const city = computed(() => {
  const rule = cityRule.value
  if (!rule) return null
  const terms = rule.terms?.length ? rule.terms : [rule]
  const matches = terms.filter(term => term.state === 'supported').map(term => term.facetCode)
  const home = matches.includes('BASIC.LOCATION')
  const intent = matches.includes('INTENT.CITY')
  if (!home && !intent) return null
  const text = home && intent ? '期望城市和所在地均符合' : home ? '所在地符合' : '期望城市符合'
  return { text, title: rule.observation }
})
const requiredLabels = computed(() =>
  passed.value.filter(rule => rule !== cityRule.value).map(rule => rule.requirement),
)
const resume = (id: string) => ({
  name: 'resumes' as const,
  query: { id, fromTalent: props.candidate.talentId },
})
</script>

<template>
  <section v-if="reasons.length" class="reasons" aria-label="推荐依据">
    <div class="reason-strip">
      <strong v-if="grade" class="fit-grade" :data-grade="grade">{{ grades[grade] }}</strong>
      <span v-if="city" class="city-fact confirmed" :title="city.title">{{ city.text }}</span>
      <RecordLink
        v-for="reason in reasons"
        :key="reason.key + reason.label"
        class="reason-pill"
        :data-kind="reason.kind"
        :to="resume(reason.entries[0].evidence.resumeId)"
      >
        <span>{{ reason.caption }}</span
        ><strong>{{ reason.label }}</strong>
      </RecordLink>
    </div>
    <div v-for="entry in excerpts" :key="evidenceRecordKey(entry.evidence)" class="experience-line">
      <RecordLink :to="resume(entry.evidence.resumeId)">
        <strong
          v-if="
            entry.experience &&
            (excerpts.length > 1 || !reasons.some(reason => reason.label === entry.experience))
          "
          >{{ entry.experience }}</strong
        >
        <span>{{ entry.lines.join('；') }}</span>
      </RecordLink>
    </div>
    <details v-if="sources" class="semantic-sources">
      <summary>语义检索线索 · {{ sources.labels }}</summary>
      <p>{{ sources.detail }}</p>
    </details>
    <p v-if="requiredLabels.length" class="met-conditions">
      符合<span>{{ requiredLabels.join('、') }}</span>
    </p>
  </section>
</template>

<style scoped>
.city-fact {
  color: var(--quiet);
  background: var(--paper);
  border: 1px solid currentColor;
  border-radius: 1rem;
  padding: 2px 8px;
  font-size: var(--font-size-meta);
}
.city-fact.confirmed {
  color: var(--candidate-teal);
  background: color-mix(in srgb, currentColor 6%, var(--paper));
}
.reasons {
  display: grid;
  gap: 5px;
  overflow-wrap: anywhere;
  min-width: 0;
}
.reason-strip {
  display: flex;
  align-items: baseline;
  flex-wrap: wrap;
  gap: 5px 6px;
}
.fit-grade {
  color: var(--candidate-teal);
  font-size: var(--font-size-meta);
}
.fit-grade[data-grade='C'] {
  color: var(--quiet);
}
.reason-pill {
  --tone: var(--candidate-teal);
  display: inline;
  border-radius: 12px;
  padding: 3px 8px;
  color: var(--tone);
  background: color-mix(in srgb, var(--tone) 8%, var(--paper));
  text-decoration: none;
}
.reason-pill[data-kind='preferred'] {
  --tone: var(--candidate-blue);
}
.reason-pill[data-kind='bonus'] {
  --tone: var(--candidate-purple);
}
.reason-pill span {
  margin-inline-end: 5px;
  font-size: var(--font-size-meta);
}
.reason-pill strong {
  font-weight: var(--font-weight-semibold);
}
.reason-pill:hover {
  background: color-mix(in srgb, var(--tone) 14%, var(--paper));
}
.experience-line a {
  color: var(--quiet);
  text-decoration: none;
  line-height: var(--line-height-body);
}
.experience-line a:hover {
  color: var(--accent);
  text-decoration: underline;
  text-underline-offset: 2px;
}
.experience-line strong {
  display: inline;
  margin-inline-end: 7px;
  color: var(--ink);
  font-weight: var(--font-weight-semibold);
}
.semantic-sources {
  color: var(--quiet);
  font-size: var(--font-size-meta);
}
.semantic-sources summary {
  width: fit-content;
  cursor: pointer;
}
.semantic-sources summary:hover {
  color: var(--accent);
}
.semantic-sources p {
  margin: 4px 0 0;
}
.met-conditions {
  margin: 0;
  color: var(--quiet);
  font-size: var(--font-size-meta);
}
.met-conditions span {
  margin-inline-start: 5px;
  color: var(--candidate-green);
}
</style>
