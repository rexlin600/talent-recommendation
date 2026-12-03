<script setup lang="ts">
import { computed } from 'vue'
import type { ProfileEvidence, TalentDetail, TalentPortrait } from '../../api/talents'
import ResumeMatchValue from '../resumes/ResumeMatchValue.vue'
import PortraitAttributePills from './PortraitAttributePills.vue'
import { portraitExperienceEntries, portraitExperienceSections, type PortraitExperienceKind } from './talentPresentation'

type Field = [key: string, label: string]
type Tag = NonNullable<TalentPortrait['tags']>[number]
const props = defineProps<{ kind: PortraitExperienceKind; portrait?: TalentPortrait | null; detail?: TalentDetail | null }>()

const sections = {
  education: {
    titleKeys: ['school_name', 'major_name'],
    fields: [['school_name', '院校'], ['major_name', '专业'], ['degree_name', '学位'], ['education_level', '学历层次'], ['is_full_time', '学习方式']],
    longFields: [['coursework', '主修课程'], ['activity_description', '学习与校园经历']],
  },
  work: {
    titleKeys: ['company_name', 'position_title', 'role_name'],
    fields: [['company_name', '公司'], ['position_title', '职位'], ['role_name', '角色'], ['industry_name', '行业'],
      ['function_name', '职能'], ['department_name', '部门'], ['work_city', '工作城市'], ['employment_type', '雇佣类型'], ['team_size', '团队人数']],
    longFields: [['responsibilities', '职责'], ['work_content', '工作内容'], ['work_achievements', '工作成果']],
  },
  project: {
    titleKeys: ['project_name'],
    fields: [['project_name', '项目名称'], ['parent_company_name', '所属任职公司'], ['company_name', '项目公司'],
      ['position_title', '职位'], ['role_name', '角色'], ['industry_name', '行业'], ['function_name', '职能']],
    longFields: [['responsibilities', '项目职责'], ['project_content', '项目内容'], ['project_achievements', '项目成果'], ['tech_stack', '技术栈']],
  },
} satisfies Record<PortraitExperienceKind, { titleKeys: string[]; fields: Field[]; longFields: Field[] }>

const dictionaryTypes: Record<string, number> = {
  school_name: 8, major_name: 9, company_name: 10, position_title: 2, industry_name: 4, function_name: 6,
}
const studyModes: Record<string, string> = { 是: '全日制', 否: '非全日制' }

function recordKey(ref: ProfileEvidence) {
  return `${ref.resumeId}/${ref.revision}/${ref.sourceType}/${ref.recordId}`
}

const tagsByRecord = computed(() => {
  const lookup = new Map<string, Tag[]>()
  for (const tag of props.portrait?.tags ?? []) {
    for (const ref of tag.evidence) {
      const key = recordKey(ref)
      const tags = lookup.get(key) ?? []
      if (!lookup.has(key)) lookup.set(key, tags)
      tags.push(tag)
    }
  }
  return lookup
})

function displayField(key: string, label: string, original: string, tags: Tag[], long = false) {
  const candidates = tags.filter(tag => tag.tagType === dictionaryTypes[key])
  const exact = candidates.find(tag => tag.name === original)
  // An industry tag can be inferred from the work narrative, so only an exact label establishes a match for the displayed field.
  const standard = exact ?? (key !== 'industry_name' && candidates.length === 1 && candidates[0]?.conceptCode ? candidates[0] : undefined)
  const value = key === 'is_full_time' ? studyModes[original] || original : standard?.name || original
  return {
    key, label, value, long, dataKey: key.replace(/_([a-z])/g, (_, letter: string) => letter.toUpperCase()),
    original: standard?.conceptCode && value !== original ? original : undefined,
    unmatched: Boolean(exact && !exact.conceptCode),
  }
}

const entries = computed(() => {
  const section = sections[props.kind]
  return portraitExperienceEntries(props.kind, props.portrait, props.detail).map(({ key, fields, item, source }) => {
    const tags = source ? tagsByRecord.value.get(recordKey(source)) ?? [] : []
    const descriptions = section.longFields.flatMap(([field, label]) => {
      const value = fields[field]
      return value ? [displayField(field, label, value, tags, true)] : []
    })
    const regularFields = section.fields.flatMap(([field, label]) => {
      const value = fields[field]
      return value && !item?.attributes?.some(attribute => attribute.kind === field) ? [displayField(field, label, value, tags)] : []
    })
    if (item && !regularFields.length && !descriptions.length) {
      const titleKey = section.titleKeys[0]!
      regularFields.push(displayField(titleKey, section.fields.find(([field]) => field === titleKey)![1], item.label, tags))
      if (item.detail && item.detail !== item.label) descriptions.push(displayField('detail', '经历内容', item.detail, tags, true))
    }
    const displayed = [...regularFields, ...descriptions]
    const attributeField = section.titleKeys.find(field => displayed.some(value => value.key === field)) ?? displayed[0]?.key
    let period = fields.period || ''
    if (item?.historical && period.includes('至今')) {
      const status = { education: '当时在读', work: '当时在职', project: '当时进行中' }[props.kind]
      const start = period.split(' — ')[0]
      period = start && start !== '开始时间未披露' && start !== '至今' ? `${start} 起（${status}）` : status
    }
    return { key, period, fields: displayed, historical: item?.historical, attributes: item?.attributes, attributeField }
  })
})
</script>

<template>
  <div :data-experience-kind="kind">
    <ol v-if="entries.length" class="read-records career-records" :aria-label="portraitExperienceSections[kind].title" role="list">
      <li v-for="entry in entries" :key="entry.key" class="resume-experience-row">
        <div class="resume-experience-period">
          <span class="sr-only">时间</span><span>{{ entry.period || '时间未提取' }}</span>
          <small v-if="entry.historical" class="history-note">历史补充</small>
        </div>
        <dl v-if="entry.fields.length" class="resume-experience-content read-record">
          <div v-for="field in entry.fields" :key="field.key" class="read-field"
            :data-field-key="field.dataKey" :class="{ 'read-long': field.long }">
            <dt>{{ field.label }}</dt>
            <dd>
              <ResumeMatchValue :unmatched="field.unmatched" :title="field.original && `简历原词 ${field.original}`">{{ field.value }}</ResumeMatchValue>
              <PortraitAttributePills v-if="field.key === entry.attributeField && entry.attributes?.length" class="experience-pills" :attributes="entry.attributes" />
            </dd>
          </div>
        </dl>
        <p v-else class="resume-experience-content secondary">暂无已提取内容</p>
      </li>
    </ol>
    <div v-else class="resume-experience-row">
      <div class="resume-experience-period"><span class="sr-only">时间</span>—</div>
      <p class="resume-experience-content secondary">当前档案无记录</p>
    </div>
  </div>
</template>

<style scoped src="../../styles/archive-record-fields.css"></style>
<style scoped>
.career-records { list-style: none; padding: 0; margin: 0; }
.history-note { display: block; margin-top: 4px; font-size: var(--font-size-caption); }
.experience-pills { margin-inline-start: 6px; }
</style>
