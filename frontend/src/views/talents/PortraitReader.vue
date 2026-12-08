<script setup lang="ts">
import { computed, ref, useId } from 'vue'
import type { ResumeDetail } from '../../api/resumes'
import type { ProfileItem, TalentDetail, TalentPortrait } from '../../api/talents'
import CredentialGroup, { credentialGroups, type CredentialKind } from '../../components/management/CredentialGroup.vue'
import PortraitSections from './PortraitSections.vue'
import PortraitAssistance from './PortraitAssistance.vue'
import PortraitTags from './PortraitTags.vue'
import TalentArchiveFacts from './TalentArchiveFacts.vue'
import TalentExperienceSection from './TalentExperienceSection.vue'
import { talentIntentRows } from './talentIntents'
import { portraitExperienceCount } from './talentPresentation'

const props = defineProps<{ portrait?: TalentPortrait; detail: TalentDetail; resume?: ResumeDetail }>()
const strengths = computed(() => props.portrait?.strengths ?? [])
const strengthLimit = 5
const expandStrengths = ref(false)
const strengthListId = useId()
const intentRows = computed(() => talentIntentRows(props.detail, props.portrait, props.resume))
const proficiency = ['未知', '了解', '掌握', '熟练', '精通', '专家']
const credentialFacts = computed(() => props.portrait?.occupationalFacts?.credentials ?? [])
const certificates = computed(() => credentialFacts.value.filter(item => item.source.sourceType === 'resume_certificate'))
const disclosures = computed(() => new Map(certificates.value.map(item => [
  `${item.source.resumeId}:${item.source.recordId}`, item,
])))
const narrativeCertificates = computed(() => {
  const distinct = new Map<string, ReturnType<typeof qualification>>()
  for (const item of credentialFacts.value) {
    if (item.source.sourceType === 'resume_certificate' || certificates.value.some(certificate =>
      item.family === certificate.family && item.possessionStatus === certificate.possessionStatus
      && item.licenseClasses.every(value => certificate.licenseClasses.includes(value))
      && (!item.validityNote || item.validityNote === certificate.validityNote))) continue
    const license = [...item.licenseClasses].sort().join('、')
    const key = JSON.stringify([item.name, license, item.validityNote, item.possessionStatus])
    distinct.set(key, {
      label: item.name, group: 'certificates', historical: item.possessionStatus === 'historical',
      ability: license ? `准驾 ${license}` : undefined, value: item.validityNote || '未知',
    })
  }
  return [...distinct.values()]
})
const qualifications = computed(() => [
  ...['skill_method', 'credential_language'].flatMap(key =>
    props.portrait?.dimensions?.find(item => item.key === key)?.items.map(qualification) ?? []),
  ...narrativeCertificates.value,
])
const qualificationGroups = computed(() => credentialGroups.map(({ key }) => ({
  key, items: qualifications.value.filter(item => item.group === key),
})))
const assistance = computed(() => props.portrait?.modelAssistance)
const chapters = computed(() => [
  { key: 'basic', title: '基本信息' },
  { key: 'strengths', title: '个人优势' },
  ...(props.portrait ? [{ key: 'comparison', title: '岗位要求对照' }] : []),
  { key: 'intent', title: '求职意向', count: intentRows.value.length },
  { key: 'education', title: '教育经历', count: portraitExperienceCount('education', props.portrait, props.detail), unit: '段' },
  { key: 'work', title: '工作经历', count: portraitExperienceCount('work', props.portrait, props.detail), unit: '段' },
  { key: 'project', title: '项目经历', count: portraitExperienceCount('project', props.portrait, props.detail), unit: '段' },
  { key: 'qualifications', title: '技能与资质', count: qualifications.value.length },
  ...(assistance.value?.items?.length
    ? [{ key: 'assistance', title: '模型辅助复核', count: assistance.value.items.length }]
    : []),
  { key: 'tags', title: '岗位画像标签' },
])

function qualification(item: ProfileItem) {
  const fields = Object.fromEntries((item.fields ?? []).map(field => [field.key, field.value]))
  const sources = new Set(item.evidence?.map(ref => ref.sourceType))
  const isAward = ['荣誉', '奖项'].includes(fields.kind ?? '') || sources.has('resume_award')
  const isLanguage = fields.kind === '语言' || sources.has('resume_language')
  const source = item.evidence?.find(ref => ref.sourceType === 'resume_certificate')
  const certificate = source ? disclosures.value.get(`${source.resumeId}:${source.recordId}`) : undefined
  const group: CredentialKind = isAward ? 'awards'
    : fields.kind === '证书' || source ? 'certificates'
    : isLanguage ? 'languages' : fields.kind === '工具' ? 'tools' : 'skills'
  const scope = certificate?.licenseClasses.length ? `准驾 ${certificate.licenseClasses.join('、')}` : certificate?.credentialScope
  const ability = isLanguage && fields.ability_name !== item.label ? fields.ability_name : scope
  const value = group === 'certificates' || group === 'awards'
    ? fields.valid_until || certificate?.validityNote
    : item.disclosedLevelText || proficiency[item.disclosedLevel ?? 0]
  return {
    label: item.label, historical: item.historical, ability, value: value || '未知', group,
  }
}
</script>

<template>
  <PortraitSections :chapters="chapters">
    <template #basic><slot name="basic" /></template>
    <template #strengths>
      <ul v-if="strengths.length" :id="strengthListId" class="statements">
        <li v-for="(item, index) in expandStrengths ? strengths : strengths.slice(0, strengthLimit)" :key="index">{{ item.title }}</li>
      </ul>
      <p v-else class="portrait-empty">暂无个人优势</p>
      <button v-if="strengths.length > strengthLimit" type="button" class="text-button strengths-toggle"
        :aria-controls="strengthListId" :aria-expanded="expandStrengths" @click="expandStrengths = !expandStrengths">
        {{ expandStrengths ? '收起其他优势' : `展开其余 ${strengths.length - strengthLimit} 条优势` }}
      </button>
    </template>
    <template #comparison><slot name="comparison" /></template>
    <template #intent><TalentArchiveFacts :detail="detail" :rows="intentRows" /></template>
    <template #work><TalentExperienceSection kind="work" :portrait="portrait" :detail="detail" /></template>
    <template #project><TalentExperienceSection kind="project" :portrait="portrait" :detail="detail" /></template>
    <template #education><TalentExperienceSection kind="education" :portrait="portrait" :detail="detail" /></template>
    <template #qualifications>
      <CredentialGroup v-for="group in qualificationGroups" :key="group.key" :kind="group.key" :items="group.items">
        <template #name="{ item }">
          <span>{{ item.label }}</span><span v-if="item.ability">·{{ item.ability }}</span>
          <small v-if="item.historical" class="historical-credential">历史记录</small>
        </template>
        <template #default="{ item }">{{ item.value }}</template>
      </CredentialGroup>
    </template>
    <template #assistance>
      <PortraitAssistance v-if="assistance?.items?.length" :assistance="assistance" :detail="detail" />
    </template>
    <template #tags><PortraitTags :portrait="portrait" /></template>
  </PortraitSections>
</template>

<style scoped>
.statements { display: grid; gap: 4px; margin: 0; padding-inline-start: 1.25em; list-style: disc; overflow-wrap: anywhere; }
.statements li::marker { color: var(--accent); }
.strengths-toggle { margin-block-start: 5px; }
.historical-credential { margin-inline-start: 6px; color: var(--quiet); font-size: var(--font-size-caption); }
</style>
