<script setup lang="ts">
import { computed } from 'vue'
import type { ResumeDetail } from '../../api/resumes'
import { resumeChannelLabels, resumeStatusLabels } from '../../api/resumes'
import { blankProfile } from '../../domain/recruitment'
import ProfileAvatar from '../../components/management/ProfileAvatar.vue'
import GenderSymbol from '../../components/management/GenderSymbol.vue'
import RecordStatus from '../../components/management/RecordStatus.vue'
import ResumeContactList from './ResumeContactList.vue'
import ResumeOriginalPreview from './ResumeOriginalPreview.vue'
import ResumeMappingSummary from './ResumeMappingSummary.vue'
import ResumeMatchValue from './ResumeMatchValue.vue'
import { resumeEducationLabel, resumeGenderLabel, resumeLocationLabel, resumeSummaryAge, resumeSummaryWorkDuration } from './resumePresentation'

const props = defineProps<{
  row: ResumeDetail
  mappingReview?: { matched: number; total: number }
  unmatchedFields: ReadonlySet<string>
}>()
const profile = computed(() => {
  const dossier = props.row.profile
  const basic = dossier?.basic
  const labels = props.row.dictionaryLabels
  const ethnicityLabel = basic?.ethnicityCode ? labels?.ethnicity?.[basic.ethnicityCode] : undefined
  const locationPath = basic?.currentCityCode ? labels?.regionPath?.[basic.currentCityCode] : undefined
  const location = resumeLocationLabel(basic?.currentLocationRaw) || resumeLocationLabel(dossier ? basic?.currentLocation : props.row.currentLocation)
  const age = resumeSummaryAge(props.row)
  const education = dossier?.education?.map((entry, index) => ({ entry, index }))
    .sort((a, b) => Number(b.entry.isOngoing === true) - Number(a.entry.isOngoing === true)
      || (b.entry.startDate || b.entry.endDate || '').localeCompare(a.entry.startDate || a.entry.endDate || '')
      || (b.entry.endDate || '').localeCompare(a.entry.endDate || ''))[0]
  const school = education?.entry
  const job = dossier?.work?.slice().sort((a, b) => Number(b.isOngoing === true) - Number(a.isOngoing === true)
    || (b.startDate || '').localeCompare(a.startDate || ''))[0]
  const standardSchool = school?.schoolId ? labels?.school?.[school.schoolId] : undefined
  return {
    ...blankProfile(),
    name: (dossier ? basic?.name : props.row.name) || '',
    gender: resumeGenderLabel(dossier ? basic?.genderCode : props.row.genderCode),
    age: age == null ? '' : String(age),
    ethnicity: ethnicityLabel || (basic?.ethnicityCode ? basic.ethnicity?.trim() : undefined) || basic?.ethnicityRaw?.trim() || basic?.ethnicity?.trim(),
    ethnicityOriginal: ethnicityLabel && ethnicityLabel !== basic?.ethnicityRaw ? basic?.ethnicityRaw : undefined,
    nativePlace: basic?.nativePlace?.trim(),
    politicalStatus: basic?.politicalStatus?.trim(),
    city: locationPath || location,
    locationOriginal: locationPath && location !== locationPath ? location : undefined,
    school: standardSchool || (dossier ? school?.schoolName : props.row.school) || '',
    schoolOriginal: standardSchool && school?.schoolName !== standardSchool ? school?.schoolName : undefined,
    unmatchedSchool: education && props.unmatchedFields.has(`education.${education.index}.schoolName`),
    degree: resumeEducationLabel(dossier ? school?.educationLevel : props.row.educationLevel),
    role: (dossier ? job?.positionTitle : props.row.position) || '',
    company: (dossier ? job?.companyName : props.row.company) || '',
  }
})
const birthYear = computed(() => props.row.birthYear)
const birthMonth = computed(() => props.row.profile?.basic?.birthMonth)
const birth = computed(() => {
  if (!birthYear.value) return '-'
  return birthMonth.value ? `${birthYear.value}.${String(birthMonth.value).padStart(2, '0')}` : String(birthYear.value)
})
const workDuration = computed(() => resumeSummaryWorkDuration(props.row))
const contacts = computed(() => props.row.profile?.contacts || [])
const fileName = computed(() => props.row.fileName?.trim())
</script>

<template>
  <div class="resume-dossier-block">
    <section class="dossier resume-dossier" aria-label="档案摘要">
      <ProfileAvatar :profile="profile" :birth-year="birthYear" known-only :fallback-label="row.fileName || row.id" detail />
      <div class="dossier-content">
        <div class="dossier-identity" data-summary-row="name">
          <div class="dossier-person">
            <strong class="dossier-name" :data-resume-field="profile.name ? 'basic.0.name' : undefined">{{ profile.name || '档案摘要' }}</strong>
            <div class="dossier-experience">
              <span class="dossier-work-years">工作年限 {{ workDuration }}</span>
              <RouterLink v-if="row.talentId" class="register-button dossier-portrait-link"
                :to="{ name: 'talents', query: { id: row.talentId } }">查看人才画像</RouterLink>
            </div>
          </div>
          <RecordStatus :status="resumeStatusLabels[row.status]" />
        </div>
        <dl class="dossier-facts" data-summary-row="demographics">
          <div><dt>性别</dt><dd><GenderSymbol :value="profile.gender" empty-label="-" /></dd></div>
          <div><dt>年龄</dt><dd>{{ profile.age ? profile.age + ' 岁' : '-' }}</dd></div>
          <div><dt>出生年月</dt><dd>{{ birth }}</dd></div>
        </dl>
        <dl class="dossier-facts" data-summary-row="origin">
          <div>
            <dt>民族</dt>
            <dd :data-resume-field="profile.ethnicity ? 'basic.ethnicity' : undefined">
              <ResumeMatchValue :unmatched="unmatchedFields.has('basic.ethnicity')" :title="profile.ethnicityOriginal || undefined">{{ profile.ethnicity || '-' }}</ResumeMatchValue>
            </dd>
          </div>
          <div>
            <dt>籍贯</dt>
            <dd :data-resume-field="profile.nativePlace ? 'basic.0.nativePlace' : undefined">{{ profile.nativePlace || '-' }}</dd>
          </div>
          <div>
            <dt>政治面貌</dt>
            <dd :data-resume-field="profile.politicalStatus ? 'basic.0.politicalStatus' : undefined">{{ profile.politicalStatus || '-' }}</dd>
          </div>
          <div>
            <dt>所在地</dt>
            <dd :data-resume-field="profile.city ? 'basic.currentLocation' : undefined" :title="profile.locationOriginal">
              <ResumeMatchValue :unmatched="unmatchedFields.has('basic.currentLocation')">{{ profile.city || '-' }}</ResumeMatchValue>
            </dd>
          </div>
        </dl>
        <dl class="dossier-facts" data-summary-row="education">
          <div><dt>学历</dt><dd class="dossier-degree">{{ profile.degree || '-' }}</dd></div>
          <div class="dossier-school">
            <dt>院校</dt>
            <dd><ResumeMatchValue :unmatched="profile.unmatchedSchool" :title="profile.schoolOriginal || undefined">{{ profile.school || '-' }}</ResumeMatchValue></dd>
          </div>
        </dl>
        <ResumeContactList :key="row.revision" :contacts="contacts" data-summary-row="contacts" fixed />
      </div>
    </section>
    <div class="dossier-meta">
      <ResumeMappingSummary v-if="mappingReview" :resume-id="row.id" :review="mappingReview" />
      <dl class="dossier-origin" role="group" aria-label="简历来源">
        <div>
          <dt class="sr-only">来源渠道</dt>
          <dd class="origin-channel" data-origin-field="channel">{{ resumeChannelLabels[row.channelCode] }}</dd>
        </div>
        <div>
          <dt class="sr-only">简历原件</dt>
          <dd class="origin-attachment">
            <span class="origin-file" data-origin-field="file" :title="fileName">{{ fileName || '—' }}</span>
            <slot v-if="row.fileAvailable" name="attachment-action">
              <ResumeOriginalPreview :resume-id="row.id" :file-name="fileName" />
            </slot>
          </dd>
        </div>
      </dl>
    </div>
  </div>
</template>

<style scoped>
.resume-dossier { display: grid; grid-template-columns: auto minmax(0, 1fr); align-items: start; gap: 14px; padding: 10px; }
.resume-dossier :deep(.profile-avatar-trigger.dossier-portrait) {
  width: 100px;
  height: 100px;
  margin: 0;
  font-size: var(--font-size-avatar);
}
.dossier-content {
  display: grid;
  grid-template-columns: minmax(130px, 1fr) minmax(74px, 1fr) minmax(100px, 1fr) minmax(104px, 1fr);
  gap: 4px 12px;
  min-width: 0;
}
.dossier-identity, .dossier-facts { grid-column: 1 / -1; }
.dossier-facts {
  display: grid;
  grid-template-columns: subgrid;
  margin: 0;
}
.dossier-identity, .dossier-person, .dossier-experience { display: flex; flex-wrap: wrap; align-items: center; gap: 4px 8px; }
.dossier-identity { column-gap: 12px; }
.dossier-person, .dossier-experience { min-width: 0; }
.dossier-work-years { color: var(--quiet); font-size: var(--font-size-meta); white-space: nowrap; }
.resume-dossier .dossier-portrait-link { color: var(--accent); text-decoration: none; }
.dossier-facts { align-items: baseline; }
.dossier-facts > div { display: flex; align-items: baseline; gap: 6px; min-width: 0; }
.dossier-facts dt { flex: none; color: var(--quiet); font-size: var(--font-size-meta); }
.dossier-facts dd { min-width: 0; margin: 0; overflow-wrap: anywhere; }
.dossier-school { grid-column: 2 / -1; }
.dossier-degree { color: var(--candidate-purple); font-weight: var(--font-weight-semibold); }
.dossier-name { color: var(--candidate-blue); overflow-wrap: anywhere; }
.resume-dossier-block { min-width: 0; container: resume-dossier / inline-size; }
.dossier-meta { display: flex; align-items: center; gap: 14px; padding: 5px 0 0 8px; }
.dossier-origin { display: flex; align-items: center; gap: 14px; min-width: 0; max-width: 100%; margin: 0 0 0 auto; color: var(--quiet); font-size: var(--font-size-meta); }
.dossier-origin > div { min-width: 0; }
.dossier-origin > div:first-child { flex: none; white-space: nowrap; }
.dossier-origin dd { margin: 0; }
.origin-channel { color: var(--accent); font-weight: var(--font-weight-semibold); }
.origin-attachment { display: flex; align-items: center; gap: 8px; }
.origin-file { overflow: hidden; text-overflow: ellipsis; white-space: nowrap; }
@container resume-dossier (width < 580px) {
  .resume-dossier :deep(.profile-avatar-trigger.dossier-portrait) { width: 64px; height: 64px; }
  .dossier-content { grid-template-columns: minmax(0, 1.3fr) minmax(0, 1fr); }
}
</style>
