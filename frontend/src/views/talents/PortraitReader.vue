<script setup lang="ts">
import { computed, ref, useId } from 'vue'
import type { ProfileItem, TalentDetail, TalentPortrait } from '../../api/talents'
import CredentialPill from '../../components/management/CredentialPill.vue'
import PortraitSections from './PortraitSections.vue'
import PortraitTags from './PortraitTags.vue'
import TalentArchiveFacts from './TalentArchiveFacts.vue'
import TalentExperienceSection from './TalentExperienceSection.vue'
import { talentIntentRows } from './talentIntents'
import { portraitExperienceCount } from './talentPresentation'

const props = defineProps<{ portrait?: TalentPortrait; detail: TalentDetail }>()
const strengths = computed(() => props.portrait?.strengths ?? [])
const strengthLimit = 5
const expandStrengths = ref(false)
const strengthListId = useId()
const intentRows = computed(() => talentIntentRows(props.detail, props.portrait))
const proficiency = ['未知', '了解', '掌握', '熟练', '精通', '专家']
const qualifications = computed(() => ['skill_method', 'credential_language'].flatMap(key => {
  const items = props.portrait?.dimensions?.find(item => item.key === key)?.items ?? []
  return items.map(qualification)
}))
const qualificationGroups = computed(() => ['专业技能', '证书 / 成果', '工具', '语言', '奖项'].map(title => ({
  title, items: qualifications.value.filter(item => item.group === title),
})).filter(group => group.items.length))
const chapters = computed(() => [
  { key: 'basic', title: '基本信息' },
  { key: 'strengths', title: '个人优势' },
  { key: 'intent', title: '求职意向', count: intentRows.value.length },
  { key: 'education', title: '教育经历', count: portraitExperienceCount('education', props.portrait, props.detail), unit: '段' },
  { key: 'work', title: '工作经历', count: portraitExperienceCount('work', props.portrait, props.detail), unit: '段' },
  { key: 'project', title: '项目经历', count: portraitExperienceCount('project', props.portrait, props.detail), unit: '段' },
  { key: 'qualifications', title: '技能与资质', count: qualifications.value.length },
  { key: 'tags', title: '岗位画像标签' },
])

function qualification(item: ProfileItem) {
  const fields = Object.fromEntries((item.fields ?? []).map(field => [field.key, field.value]))
  const sources = new Set(item.evidence?.map(ref => ref.sourceType))
  const isAward = ['荣誉', '奖项'].includes(fields.kind ?? '') || sources.has('resume_award')
  const hasExpiry = isAward || fields.kind === '证书' || sources.has('resume_certificate')
  const isLanguage = fields.kind === '语言' || sources.has('resume_language')
  const isTool = fields.kind === '工具'
  const ability = isLanguage && fields.ability_name !== item.label ? fields.ability_name : undefined
  const value = hasExpiry
    ? fields.valid_until
    : item.disclosedLevelText || proficiency[item.disclosedLevel ?? 0]
  return {
    ...item, ability, value: value || '未知', valueLabel: hasExpiry ? '有效期' : '熟练度',
    group: isAward ? '奖项' : hasExpiry ? '证书 / 成果' : isLanguage ? '语言' : isTool ? '工具' : '专业技能',
    tone: isLanguage || isTool ? 'teal' as const : 'purple' as const,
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
    <template #intent><TalentArchiveFacts :detail="detail" :rows="intentRows" /></template>
    <template #work><TalentExperienceSection kind="work" :portrait="portrait" :detail="detail" /></template>
    <template #project><TalentExperienceSection kind="project" :portrait="portrait" :detail="detail" /></template>
    <template #education><TalentExperienceSection kind="education" :portrait="portrait" :detail="detail" /></template>
    <template #qualifications>
      <template v-if="qualificationGroups.length">
        <div v-for="group in qualificationGroups" :key="group.title" class="qualification-group">
          <h4>{{ group.title }}</h4>
          <ul class="qualification-list" role="list">
            <li v-for="(item, index) in group.items" :key="index">
              <CredentialPill :value-label="item.valueLabel" :tone="item.tone">
                <template #name>
                  <span>{{ item.label }}</span><span v-if="item.ability">·{{ item.ability }}</span>
                  <small v-if="item.historical">历史记录</small>
                </template>
                {{ item.value }}
              </CredentialPill>
            </li>
          </ul>
        </div>
      </template>
      <p v-else class="portrait-empty">暂无技能与资质</p>
    </template>
    <template #tags><PortraitTags :portrait="portrait" /></template>
  </PortraitSections>
</template>

<style scoped>
.statements { display: grid; gap: 4px; margin: 0; padding-inline-start: 1.25em; list-style: disc; overflow-wrap: anywhere; }
.statements li::marker { color: var(--accent); }
.strengths-toggle { margin-block-start: 5px; }
.qualification-group + .qualification-group { margin-block-start: 7px; padding-block-start: 7px; border-block-start: 1px solid var(--soft-rule); }
.qualification-group h4 { margin: 0 0 4px; color: var(--quiet); font-size: var(--font-size-meta); }
.qualification-list { display: flex; flex-wrap: wrap; align-items: start; gap: 7px 8px; margin: 0; padding: 0; list-style: none; }
.qualification-list li { min-width: 0; max-width: 100%; }
.qualification-list small { margin-inline-start: 6px; color: var(--quiet); font-size: var(--font-size-caption); }
</style>
