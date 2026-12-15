<script setup lang="ts">
import RecordLink from '../../components/management/RecordLink.vue'
import { computed } from 'vue'
import { talentStateLabel, type TalentDetail, type TalentPortrait } from '../../api/talents'
import GenderSymbol from '../../components/management/GenderSymbol.vue'
import RecordStatus from '../../components/management/RecordStatus.vue'
import ResumeMappingSummary from '../resumes/ResumeMappingSummary.vue'
import ResumeInlineValue from '../resumes/ResumeInlineValue.vue'
import { resumeEducationLabel, resumeGenderLabel, resumeLocationLabel } from '../resumes/resumePresentation'
import { sharedPortraitDimensions, sharedRiskDimension } from '../../domain/sharedPortrait'
import PortraitChart from './PortraitChart.vue'
import PortraitAttributePills from './PortraitAttributePills.vue'
import TalentRiskTags from './TalentRiskTags.vue'

const props = defineProps<{
  detail: TalentDetail
  portrait?: TalentPortrait
  primaryResumeId?: string
  workDuration?: string
  mappingReview?: { matched: number; total: number }
}>()
const workYears = computed(
  () =>
    props.workDuration ?? (props.detail.totalWorkYears == null ? '' : `${props.detail.totalWorkYears} 年`),
)
const published = computed(() => (props.portrait?.state === 2 ? props.portrait : undefined))
const scores = computed(() => {
  const dimensions = published.value?.dimensions
  if (!dimensions?.length) return []
  return sharedPortraitDimensions.map(({ key, title }) => {
    const dimension = dimensions.find(item => item.key === key)
    return { key, label: title, score: (dimension?.score ?? 0) / 5, count: dimension?.items.length ?? 0 }
  })
})
const metrics = computed(() => {
  const portrait = published.value
  const tenure = portrait?.avgTenureMonths
  const moves = portrait?.jobChangeCount
  return [
    { label: '总工龄', value: portrait?.totalWorkYears ?? props.detail.totalWorkYears, unit: '年' },
    {
      label: '平均任期',
      value: tenure,
      unit: '个月',
      warning: tenure != null && tenure < 12 ? '低于一年' : '',
    },
    { label: '换工作次数', value: moves, unit: '次', warning: moves != null && moves > 3 ? '超过三次' : '' },
  ]
})
const risks = computed(() => [
  ...new Set(
    published.value?.riskAssessment?.checks
      .filter(check => check.status === 'triggered')
      .map(check => check.label),
  ),
])
const birth = computed(() => {
  const { birthYear, birthMonth } = props.detail
  return birthYear
    ? birthMonth
      ? `${birthYear}.${String(birthMonth).padStart(2, '0')}`
      : String(birthYear)
    : ''
})
const education = computed(() => resumeEducationLabel(props.detail.educationLevel))
const school = computed(() => {
  const summary = published.value?.educationSummary
  return summary ? [summary.school, summary.major].filter(Boolean).join('/') : props.detail.school
})
const location = computed(() => resumeLocationLabel(props.detail.currentLocation))
const employment = computed(() => [props.detail.company, props.detail.position].filter(Boolean).join('/'))
</script>

<template>
  <div class="talent-basics">
    <div class="dossier talent-basics-grid" :class="{ 'with-portrait': scores.length > 0 }">
      <div class="talent-identity">
        <div class="initial" aria-hidden="true">{{ detail.name?.slice(0, 1) || '人' }}</div>
        <div class="identity-content">
          <header class="name-line">
            <h4>
              <ResumeInlineValue section="basic" field-key="name">{{
                detail.name || '姓名未披露'
              }}</ResumeInlineValue>
            </h4>
            <span class="work-duration"
              >工作年限
              <ResumeInlineValue section="basic" field-key="workDurationYears">{{
                workYears || '—'
              }}</ResumeInlineValue></span
            >
            <RecordLink
              v-if="primaryResumeId"
              class="register-button primary-resume-link"
              :to="{ name: 'resumes', query: { id: primaryResumeId, fromTalent: detail.id } }"
              >查看主简历</RecordLink
            >
            <RecordStatus :status="talentStateLabel(detail.state)" />
          </header>
          <dl class="identity-facts demographics">
            <div>
              <dt>性别</dt>
              <dd>
                <ResumeInlineValue section="basic" field-key="genderCode"
                  ><GenderSymbol
                    :value="
                      detail.genderCode === 1 || detail.genderCode === 2
                        ? resumeGenderLabel(detail.genderCode)
                        : undefined
                    "
                    empty-label="—"
                /></ResumeInlineValue>
              </dd>
            </div>
            <div>
              <dt>出生年月</dt>
              <dd>
                <ResumeInlineValue section="basic" field-key="birthDate">{{
                  birth || '—'
                }}</ResumeInlineValue>
              </dd>
            </div>
            <div>
              <dt>所在地</dt>
              <dd>
                <ResumeInlineValue section="basic" field-key="currentLocation">{{
                  location || '—'
                }}</ResumeInlineValue>
              </dd>
            </div>
          </dl>
          <dl class="identity-facts education-facts">
            <div>
              <dt>学历</dt>
              <dd class="education">{{ education || '—' }}</dd>
            </div>
            <div class="school-fact">
              <dt>学校/专业</dt>
              <dd class="fact-with-attributes">
                <span class="education">{{ school || '—' }}</span>
                <PortraitAttributePills :attributes="published?.educationSummary?.attributes" />
              </dd>
            </div>
          </dl>
          <dl class="identity-facts recent-employment">
            <div>
              <dt>最近任职</dt>
              <dd class="fact-with-attributes">
                <span class="employment">{{ employment || '—' }}</span>
                <PortraitAttributePills :attributes="published?.latestEmploymentAttributes" />
              </dd>
            </div>
          </dl>
          <dl class="identity-facts career-metrics" aria-label="职业指标">
            <div v-for="metric in metrics" :key="metric.label">
              <dt>{{ metric.label }}</dt>
              <dd :class="{ 'metric-warning': metric.warning }" :title="metric.warning || undefined">
                {{ metric.value ?? '—' }}<small v-if="metric.value != null"> {{ metric.unit }}</small>
                <span v-if="metric.warning" class="sr-only">（{{ metric.warning }}）</span>
              </dd>
            </div>
          </dl>
        </div>
      </div>
      <PortraitChart v-if="scores.length" :scores="scores" class="identity-chart" />
      <section v-if="risks.length" class="risk-line" :aria-label="sharedRiskDimension.title">
        <h5>{{ sharedRiskDimension.title }}</h5>
        <TalentRiskTags :labels="risks" />
      </section>
    </div>
    <ResumeMappingSummary
      v-if="primaryResumeId"
      class="identity-mapping"
      :resume-id="primaryResumeId"
      :review="mappingReview"
    />
  </div>
</template>

<style scoped>
.talent-basics {
  container: talent-basics / inline-size;
  min-width: 0;
}
.talent-basics-grid {
  display: grid;
  align-items: stretch;
  gap: 8px 12px;
  padding: 12px;
  background: var(--paper);
  border-block-start: 3px solid var(--candidate-blue);
}
.with-portrait {
  grid-template-columns: minmax(0, 1fr) minmax(252px, 30%);
}
.talent-identity {
  --detail-title-color: var(--candidate-blue);
  display: grid;
  grid-template-columns: auto minmax(0, 1fr);
  align-items: start;
  gap: 12px;
  min-width: 0;
}
.initial {
  display: grid;
  place-items: center;
  width: 100px;
  aspect-ratio: 1;
  border: 1px solid var(--rule);
  border-radius: 7px;
  background: color-mix(in srgb, var(--candidate-blue) 8%, var(--paper));
  color: var(--candidate-blue);
  font-size: var(--font-size-avatar);
  font-weight: var(--font-weight-bold);
}
.identity-content {
  display: grid;
  align-content: start;
  min-width: 0;
  gap: 8px;
}
.name-line {
  display: flex;
  align-items: center;
  flex-wrap: wrap;
  gap: 3px 7px;
  padding-block-end: 6px;
  border-block-end: 1px solid var(--soft-rule);
}
.name-line h4 {
  margin: 0;
  color: var(--detail-title-color);
  font-size: var(--font-size-emphasis);
  overflow-wrap: anywhere;
}
.identity-facts dt,
.work-duration {
  font-size: var(--font-size-meta);
}
.work-duration {
  color: var(--quiet);
  white-space: nowrap;
}
.talent-identity .primary-resume-link {
  color: var(--accent);
  text-decoration: none;
}
.identity-mapping {
  margin-block-start: 5px;
  padding-inline: 8px;
}
.identity-facts {
  display: grid;
  grid-template-columns: repeat(3, minmax(0, 1fr));
  gap: 4px 10px;
  margin: 0;
}
.identity-facts > div {
  display: flex;
  align-items: baseline;
  gap: 5px;
  min-width: 0;
}
.identity-facts dt {
  flex: none;
  color: var(--detail-title-color);
}
.identity-facts dd {
  min-width: 0;
  margin: 0;
  overflow-wrap: anywhere;
}
.school-fact {
  grid-column: 2 / -1;
}
.recent-employment > div {
  grid-column: 1 / -1;
}
.fact-with-attributes {
  display: flex;
  flex-wrap: wrap;
  align-items: baseline;
  gap: 4px 7px;
}
.career-metrics {
  padding: 6px 8px;
  background: var(--desk);
  border-radius: 5px;
}
.career-metrics > div {
  display: grid;
  align-content: start;
  gap: 2px;
}
.career-metrics dd {
  color: var(--ink);
  font-size: var(--font-size-emphasis);
  font-weight: var(--font-weight-semibold);
  font-variant-numeric: tabular-nums;
}
.career-metrics small {
  display: inline;
  margin: 0;
  color: var(--quiet);
  font-size: var(--font-size-meta);
  font-weight: var(--font-weight-regular);
}
.career-metrics .metric-warning,
.career-metrics .metric-warning small {
  color: var(--candidate-red);
}
.education,
.employment {
  font-weight: var(--font-weight-semibold);
}
.education {
  color: var(--candidate-purple);
}
.employment {
  color: var(--candidate-teal);
}
.identity-chart {
  align-self: stretch;
  padding-inline-start: 10px;
  border-inline-start: 1px solid var(--rule);
}
.risk-line {
  grid-column: 1 / -1;
  display: flex;
  align-items: center;
  flex-wrap: wrap;
  gap: 5px 8px;
  padding-block-start: 6px;
  border-block-start: 1px solid var(--rule);
}
.risk-line h5 {
  margin: 0;
  color: var(--quiet);
  font-size: var(--font-size-meta);
}

@container talent-basics (max-width: 880px) {
  .initial {
    width: 65px;
  }
}
@container talent-basics (max-width: 630px) {
  .with-portrait {
    grid-template-columns: minmax(0, 1fr);
  }
  .identity-chart {
    padding: 8px 0 0;
    border-inline-start: 0;
    border-block-start: 1px solid var(--rule);
  }
}
@container talent-basics (max-width: 460px) {
  .identity-facts > div {
    display: grid;
    align-content: start;
    gap: 0;
  }
  .identity-facts .fact-with-attributes {
    gap: 3px 6px;
  }
}
@container talent-basics (max-width: 375px) {
  .talent-identity {
    gap: 8px;
  }
  .initial {
    width: 43px;
    font-size: var(--font-size-emphasis);
  }
}
</style>
