<script setup lang="ts">
import { computed, ref } from 'vue'
import type { ResumeDetail } from '../../api/resumes'
import type { ProfileItem, TalentDetail, TalentPortrait } from '../../api/talents'
import CredentialGroup, { credentialGroups, type CredentialKind } from '../../components/management/CredentialGroup.vue'
import TalentRiskTags from './TalentRiskTags.vue'
import PortraitSections from './PortraitSections.vue'
import { sharedPortraitDimensions, sharedRiskDimension } from '../../domain/sharedPortrait'
import TalentArchiveFacts from './TalentArchiveFacts.vue'
import TalentExperienceSection from './TalentExperienceSection.vue'
import { talentIntentRows } from './talentIntents'
import { portraitExperienceCount } from './talentPresentation'

const props = defineProps<{ portrait?: TalentPortrait; detail: TalentDetail; resume?: ResumeDetail; editingChapter?: string }>()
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
const activeDimensions = computed(() => new Map(props.portrait?.dimensions?.map(item => [item.key, item.items])))
const credentials = computed(() => [
  ...(activeDimensions.value.get('credential_language') ?? []).map(qualification),
  ...narrativeCertificates.value,
])
const qualificationGroups = computed(() => credentialGroups.map(({ key }) => ({
  key, items: credentials.value.filter(item => item.group === key),
})).filter(group => group.items.length))
const factKinds = {
  industry_company: ['行业', '企业'],
  position_function: ['岗位', '职能'],
  skill_method: ['技能', '工具', '方法', '实践记录'],
} as const
type FactKey = keyof typeof factKinds
type FactLabel = { id: string; kind: string; label: string; history: boolean; level: string; candidate: boolean }
const facts = computed(() => Object.fromEntries(
  (Object.keys(factKinds) as FactKey[]).map(key => {
    const rows = new Map<string, FactLabel>()
    for (const item of activeDimensions.value.get(key) ?? []) {
      const fields = new Map(item.fields?.map(field => [field.key, field.value]))
      const type = fields.get('kind') || factKinds[key][0]
      const origin = fields.get('origin')
      const candidate = origin === '归档语义候选' || origin === '画像语义候选'
      const kind = type === '行业' && origin === '企业目录' ? '企业所属行业' : type
      const id = `${kind}:${item.conceptCode || item.label.toLocaleLowerCase()}`
      const level = item.disclosedLevelText || proficiency[item.disclosedLevel || 0] || ''
      const value = { id, kind, label: item.label, history: item.historical, level: level === '未知' ? '' : level, candidate }
      const previous = rows.get(id)
      if (!previous || (previous.history && !value.history) || (previous.candidate && !value.candidate && previous.history === value.history)) rows.set(id, value)
    }
    return [key, [...rows.values()].sort((a, b) => Number(a.history) - Number(b.history) || Number(a.candidate) - Number(b.candidate))]
  }),
) as Record<FactKey, FactLabel[]>)
const openFacts = ref<FactKey[]>([])
function toggleFacts(key: FactKey) {
  openFacts.value = openFacts.value.includes(key) ? openFacts.value.filter(item => item !== key) : [...openFacts.value, key]
}
const riskChecks = computed(() => props.portrait?.riskAssessment?.checks ?? [])
const triggeredRisks = computed(() => [...new Set(
  riskChecks.value.length
    ? riskChecks.value.filter(check => check.status === 'triggered').map(check => check.label)
    : (props.portrait?.risks ?? []).map(item => item.title),
)])
const riskEmpty = computed(() => {
  if (!riskChecks.value.length) return '暂无风险评估结果'
  return riskChecks.value.some(check => check.status === 'insufficient')
    ? '暂未识别到风险；部分资料不足。'
    : '未识别到风险。'
})
const chapters = computed(() => [
  ...sharedPortraitDimensions.map(dimension => dimension.key === 'intent'
    ? { ...dimension, count: intentRows.value.length }
    : dimension),
  sharedRiskDimension,
])
const factKeys = Object.keys(factKinds) as FactKey[]
const workCount = computed(() => portraitExperienceCount('work', props.portrait, props.detail))
const projectCount = computed(() => portraitExperienceCount('project', props.portrait, props.detail))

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
  <PortraitSections :chapters="chapters" :editing-chapter="editingChapter" chapter-group-label="七维事实与风险提示">
    <template #actions="{ chapter }"><slot name="actions" :chapter="chapter" /></template>
    <template #editor><slot name="editor" /></template>
    <template #education>
      <TalentExperienceSection kind="education" :portrait="portrait" :detail="detail" presentation />
    </template>
    <template #intent><TalentArchiveFacts :detail="detail" :rows="intentRows" /></template>
    <template v-for="key in factKeys" #[key]>
      <template v-if="facts[key].length">
        <ul class="portrait-fact-list" :data-dimension="key">
          <li v-for="entry in (openFacts.includes(key) ? facts[key] : facts[key].slice(0, 12))"
            :key="entry.id">
            <small class="fact-kind">{{ entry.kind }}</small><strong>{{ entry.label }}</strong>
            <small v-if="entry.level">{{ entry.level }}</small><small v-if="entry.candidate">归类候选</small><small v-if="entry.history">历史记录</small>
          </li>
        </ul>
        <button v-if="facts[key].length > 12" type="button" class="text-button facts-toggle"
          :aria-expanded="openFacts.includes(key)" @click="toggleFacts(key)">
          {{ openFacts.includes(key) ? '收起其余条目' : `展开其余 ${facts[key].length - 12} 项` }}
        </button>
      </template>
      <p v-else class="portrait-empty">{{ portrait ? '本版暂无已发布事实' : '暂无已发布画像' }}</p>
    </template>
    <template #experience>
      <div class="experience-block">
        <h4>工作经历 <small v-if="workCount">{{ workCount }} 段</small></h4>
        <TalentExperienceSection kind="work" :portrait="portrait" :detail="detail" presentation />
      </div>
      <div class="experience-block">
        <h4>项目经历 <small v-if="projectCount">{{ projectCount }} 段</small></h4>
        <TalentExperienceSection kind="project" :portrait="portrait" :detail="detail" presentation />
      </div>
    </template>
    <template #credential_language>
      <CredentialGroup v-for="group in qualificationGroups" :key="group.key" :kind="group.key" :items="group.items">
        <template #name="{ item }">
          <span>{{ item.label }}</span><span v-if="item.ability"> · {{ item.ability }}</span>
          <small v-if="item.historical" class="historical-credential">历史记录</small>
        </template>
        <template #default="{ item }">{{ item.value }}</template>
      </CredentialGroup>
      <p v-if="!qualificationGroups.length" class="portrait-empty">{{ portrait ? '本版暂无已发布证书或语言事实' : '暂无已发布画像' }}</p>
    </template>
    <template #risk>
      <TalentRiskTags v-if="triggeredRisks.length" :labels="triggeredRisks" />
      <p v-else class="portrait-empty">{{ riskEmpty }}</p>
    </template>
  </PortraitSections>
</template>

<style scoped>
.portrait-fact-list { --fact-color: var(--candidate-teal); display: flex; flex-wrap: wrap; gap: 6px 8px; margin: 0; padding: 0; list-style: none; }
.portrait-fact-list[data-dimension='skill_method'] { --fact-color: var(--candidate-purple); }
.portrait-fact-list li { display: inline-flex; align-items: baseline; flex-wrap: wrap; gap: 3px 6px; max-width: 100%; padding: 3px 7px 3px 3px; border: 1px solid var(--soft-rule); border-radius: 5px; background: var(--paper); overflow-wrap: anywhere; }
.portrait-fact-list .fact-kind { padding: 1px 5px; border-radius: 3px; color: var(--fact-color); background: color-mix(in srgb, var(--fact-color) 9%, var(--paper)); }
.portrait-fact-list li strong { color: var(--ink); font-weight: var(--font-weight-semibold); }
.portrait-fact-list small, .experience-block small, .historical-credential { color: var(--quiet); font-size: var(--font-size-caption); }
.facts-toggle { margin-block-start: 6px; }
.experience-block h4 { margin: 0 0 4px; }
.experience-block + .experience-block { margin-block-start: 8px; padding-block-start: 8px; border-block-start: 1px solid var(--soft-rule); }
.historical-credential { margin-inline-start: 6px; }
</style>
