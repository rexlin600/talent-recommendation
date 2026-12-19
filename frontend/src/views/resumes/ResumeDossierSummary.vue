<script setup lang="ts">
import { computed, inject } from 'vue'
import { resumeInlineEdit } from './resumeInlineEdit'
import { editableResumeFields } from './resumeProfileFields'
import type { ResumeDetail, ResumeProfile } from '../../api/resumes'
import { blankProfile } from '../../domain/recruitment'
import ProfileAvatar from '../../components/management/ProfileAvatar.vue'
import GenderSymbol from '../../components/management/GenderSymbol.vue'
import RecordStatus from '../../components/management/RecordStatus.vue'
import ResumeContactList from './ResumeContactList.vue'
import ResumeMatchValue from './ResumeMatchValue.vue'
import ResumeInlineValue from './ResumeInlineValue.vue'
import {
  resumeGenderLabel,
  resumeLocationLabel,
  resumeSummaryAge,
  resumeSummaryWorkDuration,
} from './resumePresentation'

type SummaryRecord = Pick<
  ResumeDetail,
  | 'id'
  | 'fileName'
  | 'name'
  | 'identityConflict'
  | 'age'
  | 'birthYear'
  | 'currentLocation'
  | 'workDurationYears'
  | 'workDurationMonths'
  | 'profile'
  | 'dictionaryLabels'
> & { genderCode?: number | null; birthMonth?: number | null; revision?: number }

const props = defineProps<{
  row: SummaryRecord
  status: string
  archiveProfile?: ResumeProfile
  unmatchedFields?: ReadonlySet<string>
}>()

const profile = computed(() => {
  const dossier = props.archiveProfile ?? props.row.profile
  const basic = dossier?.basic
  const labels = props.row.dictionaryLabels
  const ethnicityLabel = basic?.ethnicityCode ? labels?.ethnicity?.[basic.ethnicityCode] : undefined
  const locationPath = basic?.currentCityCode ? labels?.regionPath?.[basic.currentCityCode] : undefined
  const location =
    resumeLocationLabel(basic?.currentLocationRaw) ||
    resumeLocationLabel(dossier ? basic?.currentLocation : props.row.currentLocation)
  const age = resumeSummaryAge(props.row)
  return {
    ...blankProfile(),
    name: (dossier ? basic?.name : props.row.name) || '',
    gender: resumeGenderLabel(dossier ? basic?.genderCode : props.row.genderCode),
    age: age == null ? '' : String(age),
    ethnicity:
      ethnicityLabel ||
      (basic?.ethnicityCode ? basic.ethnicity?.trim() : undefined) ||
      basic?.ethnicityRaw?.trim() ||
      basic?.ethnicity?.trim(),
    ethnicityOriginal:
      ethnicityLabel && ethnicityLabel !== basic?.ethnicityRaw ? basic?.ethnicityRaw : undefined,
    nativePlace: basic?.nativePlace?.trim(),
    politicalStatus: basic?.politicalStatus?.trim(),
    city: locationPath || location,
    locationOriginal: locationPath && location !== locationPath ? location : undefined,
  }
})
const birthYear = computed(() => props.row.birthYear)
const birthMonth = computed(() => props.row.profile?.basic?.birthMonth ?? props.row.birthMonth)
const birth = computed(() => {
  if (!birthYear.value) return '—'
  return birthMonth.value
    ? [birthYear.value, String(birthMonth.value).padStart(2, '0')].join('.')
    : String(birthYear.value)
})
const workDuration = computed(() => resumeSummaryWorkDuration(props.row))
const edit = inject(resumeInlineEdit, undefined)
const editing = computed(() => edit?.sections.value.includes('basic'))
const basicFields = editableResumeFields('basic')
const contacts = computed(() => (props.archiveProfile ?? props.row.profile)?.contacts || [])
</script>

<template>
  <div class="resume-dossier-summary">
    <section v-if="editing" class="archive-field-area" aria-label="档案摘要">
      <dl class="archive-field-grid archive-edit-grid">
        <div v-for="field in basicFields" :key="field.key" class="read-field" :data-field-key="field.key">
          <dt>{{ field.label }}</dt>
          <dd><ResumeInlineValue section="basic" :field-key="field.key" block /></dd>
        </div>
      </dl>
      <ResumeContactList
        v-if="contacts.length"
        :key="row.id + ':' + row.revision"
        :contacts="contacts"
        data-summary-row="contacts"
      />
    </section>
    <section v-else class="dossier resume-dossier" aria-label="档案摘要">
      <ProfileAvatar
        :profile="profile"
        :birth-year="birthYear"
        known-only
        :fallback-label="row.fileName || row.id"
        detail
      />
      <div class="dossier-content">
        <div class="dossier-identity" data-summary-row="name">
          <div class="dossier-person">
            <strong class="dossier-name" :data-resume-field="profile.name ? 'basic.0.name' : undefined">
              {{ profile.name || '档案摘要' }}
            </strong>
            <span v-if="row.identityConflict" class="pending-name">姓名待核实</span>
            <div class="dossier-experience">
              <span class="dossier-work-years">工作年限 {{ workDuration }}</span>
              <slot name="identity-link" />
            </div>
          </div>
          <RecordStatus :status="status" />
        </div>
        <dl class="dossier-facts" data-summary-row="demographics">
          <div>
            <dt>性别</dt>
            <dd><GenderSymbol :value="profile.gender" empty-label="-" /></dd>
          </div>
          <div>
            <dt>年龄</dt>
            <dd>{{ profile.age ? profile.age + ' 岁' : '-' }}</dd>
          </div>
          <div>
            <dt>出生日期</dt>
            <dd>{{ birth }}</dd>
          </div>
        </dl>
        <dl class="dossier-facts" data-summary-row="origin">
          <div>
            <dt>民族</dt>
            <dd :data-resume-field="profile.ethnicity ? 'basic.ethnicity' : undefined">
              <ResumeMatchValue
                :unmatched="unmatchedFields?.has('basic.ethnicity')"
                :title="profile.ethnicityOriginal || undefined"
                >{{ profile.ethnicity || '-' }}</ResumeMatchValue
              >
            </dd>
          </div>
          <div>
            <dt>籍贯</dt>
            <dd :data-resume-field="profile.nativePlace ? 'basic.0.nativePlace' : undefined">
              {{ profile.nativePlace || '-' }}
            </dd>
          </div>
          <div>
            <dt>政治面貌</dt>
            <dd :data-resume-field="profile.politicalStatus ? 'basic.0.politicalStatus' : undefined">
              {{ profile.politicalStatus || '-' }}
            </dd>
          </div>
          <div>
            <dt>所在地</dt>
            <dd
              :data-resume-field="profile.city ? 'basic.currentLocation' : undefined"
              :title="profile.locationOriginal"
            >
              <ResumeMatchValue :unmatched="unmatchedFields?.has('basic.currentLocation')">{{
                profile.city || '-'
              }}</ResumeMatchValue>
            </dd>
          </div>
        </dl>
        <ResumeContactList
          v-if="contacts.length"
          :key="row.id + ':' + row.revision"
          :contacts="contacts"
          data-summary-row="contacts"
          fixed
        />
      </div>
    </section>
  </div>
</template>

<style scoped src="../../styles/archive-record-fields.css"></style>
<style scoped>
.resume-dossier {
  display: grid;
  grid-template-columns: auto minmax(0, 1fr);
  align-items: start;
  gap: 16px;
  padding: 2px 0 6px;
  background: var(--paper);
  border: 0;
}
.resume-dossier :deep(.profile-avatar-trigger.dossier-portrait) {
  width: 80px;
  height: 80px;
  margin: 0;
  background: color-mix(in srgb, var(--candidate-blue) 8%, var(--paper));
  color: var(--candidate-blue);
  font-size: var(--font-size-avatar);
}
.dossier-content {
  display: grid;
  grid-template-columns: minmax(130px, 1fr) minmax(74px, 1fr) minmax(100px, 1fr) minmax(104px, 1fr);
  gap: 7px 12px;
  min-width: 0;
}
.dossier-identity,
.dossier-facts {
  grid-column: 1 / -1;
}
.dossier-facts {
  display: grid;
  grid-template-columns: subgrid;
  margin: 0;
}
.dossier-identity,
.dossier-person,
.dossier-experience {
  display: flex;
  flex-wrap: wrap;
  align-items: center;
  gap: 4px 8px;
}
.dossier-identity {
  column-gap: 12px;
  padding-block-end: 3px;
}
.dossier-person,
.dossier-experience {
  min-width: 0;
}
.dossier-work-years {
  color: var(--quiet);
  font-size: var(--font-size-meta);
  white-space: nowrap;
}
.dossier-facts {
  align-items: baseline;
}
.dossier-facts > div {
  display: flex;
  align-items: baseline;
  gap: 6px;
  min-width: 0;
}
.dossier-facts dt {
  flex: none;
  color: var(--quiet);
  font-size: var(--font-size-meta);
}
.dossier-facts dd {
  min-width: 0;
  margin: 0;
  color: var(--ink);
  font-weight: var(--font-weight-medium);
  overflow-wrap: anywhere;
}
.dossier-name {
  color: var(--candidate-blue);
  overflow-wrap: anywhere;
}
.pending-name {
  color: var(--candidate-orange);
  font-size: var(--font-size-caption);
  font-weight: var(--font-weight-semibold);
}
.resume-dossier-summary {
  min-width: 0;
  container: resume-dossier / inline-size;
}
@container resume-dossier (width < 590px) {
  .resume-dossier :deep(.profile-avatar-trigger.dossier-portrait) {
    width: 58px;
    height: 58px;
    font-size: var(--font-size-title);
  }
  .resume-dossier {
    gap: 10px;
  }
  .dossier-content {
    grid-template-columns: minmax(0, 1.3fr) minmax(0, 1fr);
  }
}
@container resume-dossier (width < 400px) {
  .resume-dossier {
    grid-template-columns: auto minmax(0, 1fr);
    align-items: center;
  }
  .dossier-content {
    display: contents;
  }
  .dossier-identity {
    grid-column: 2;
  }
  .dossier-facts {
    grid-column: 1 / -1;
    grid-template-columns: repeat(2, minmax(0, 1fr));
    gap: 7px;
  }
  .dossier-facts[data-summary-row='demographics'] {
    grid-template-columns: auto auto minmax(0, 1fr);
  }
  .dossier-facts,
  .dossier-facts > div {
    align-items: start;
  }
  .resume-dossier :deep(.contact-fixed) {
    grid-template-columns: minmax(0, 1fr);
  }
  .resume-dossier :deep(.contact-fixed dl > div) {
    grid-column: 1 / -1;
  }
}
</style>
