<script setup lang="ts">
import { computed, inject } from 'vue'
import type { ProfileEvidence, TalentDetail, TalentPortrait } from '../../api/talents'
import type { ResumeDetail } from '../../api/resumes'
import ResumeMatchValue from '../resumes/ResumeMatchValue.vue'
import ResumeInlineValue from '../resumes/ResumeInlineValue.vue'
import { resumeInlineEdit } from '../resumes/resumeInlineEdit'
import type { ResumeReadRow } from '../resumes/resumePresentation'
import ExperienceClassification from './ExperienceClassification.vue'
import PortraitAttributePills from './PortraitAttributePills.vue'
import { distinctDescriptions } from '../resumes/resumePresentation'
import { primaryResumeIndex } from './talentResumeSources'
import {
  portraitExperienceEntries,
  portraitExperienceSections,
  type PortraitExperienceKind,
} from './talentPresentation'

type Field = [key: string, label: string]
type Tag = NonNullable<TalentPortrait['tags']>[number]
const props = defineProps<{
  kind: PortraitExperienceKind
  portrait?: TalentPortrait | null
  detail?: TalentDetail | null
  presentation?: boolean
  resume?: ResumeDetail
  sourceRows?: ResumeReadRow[]
}>()
const resumeSection = computed(() => (props.kind === 'project' ? 'projects' : props.kind))
const edit = inject(resumeInlineEdit, undefined)
const editing = computed(() => edit?.sections.value.includes(resumeSection.value))

const sections = {
  education: {
    titleKeys: ['school_name', 'major_name'],
    fields: [
      ['school_name', '院校'],
      ['major_name', '专业'],
      ['degree_name', '学位'],
      ['education_level', '学历'],
      ['is_full_time', '学习方式'],
      ['is_unified_admission', '招生方式'],
    ],
    longFields: [
      ['coursework', '主修课程'],
      ['activity_description', '学习与校园经历'],
    ],
  },
  work: {
    titleKeys: ['company_name', 'position_title', 'role_name'],
    fields: [
      ['company_name', '公司'],
      ['position_title', '任职岗位'],
      ['role_name', '角色'],
      ['industry_name', '行业'],
      ['employer_nature', '企业属性'],
      ['function_name', '职能'],
      ['department_name', '部门'],
      ['work_city', '工作城市'],
      ['employment_type', '雇佣类型'],
      ['team_size', '团队人数'],
    ],
    longFields: [
      ['responsibilities', '职责'],
      ['work_content', '工作内容'],
      ['work_achievements', '工作成果'],
    ],
  },
  project: {
    titleKeys: ['project_name'],
    fields: [
      ['project_name', '项目名称'],
      ['parent_company_name', '所属任职公司'],
      ['company_name', '项目公司'],
      ['position_title', '岗位'],
      ['role_name', '角色'],
      ['industry_name', '行业'],
      ['employer_nature', '企业属性'],
      ['function_name', '职能'],
    ],
    longFields: [
      ['responsibilities', '项目职责'],
      ['project_content', '项目内容'],
      ['project_achievements', '项目成果'],
      ['tech_stack', '技术栈'],
    ],
  },
} satisfies Record<PortraitExperienceKind, { titleKeys: string[]; fields: Field[]; longFields: Field[] }>

const dictionaryTypes: Record<string, number> = {
  school_name: 8,
  major_name: 9,
  company_name: 10,
  position_title: 2,
  industry_name: 4,
  function_name: 6,
}
const studyModes: Record<string, string> = { 是: '全日制', 否: '非全日制' }
const educationAttributeFields: Record<string, string> = {
  study_mode: 'is_full_time',
  admission_mode: 'is_unified_admission',
}

function recordKey(ref: Pick<ProfileEvidence, 'resumeId' | 'revision' | 'sourceType' | 'recordId'>) {
  return `${ref.resumeId}/${ref.revision}/${ref.sourceType}/${ref.recordId}`
}

const overlapCodes = new Set(['EDUCATION_PERIOD_OVERLAP', 'CAREER_PERIOD_OVERLAP', 'OVERLAPPING_FULL_TIME'])
const overlapByRecord = computed(() => {
  const messages = new Map<string, string[]>()
  const findings = (props.portrait?.riskAssessment?.checks ?? []).flatMap(check =>
    check.status === 'triggered' ? check.items : [],
  )
  for (const finding of findings) {
    if (!overlapCodes.has(finding.code)) continue
    const text = [finding.title, finding.detail].filter(Boolean).join('。')
    for (const ref of finding.evidence) {
      const key = recordKey(ref)
      const details = messages.get(key) ?? []
      if (!details.includes(text)) details.push(text)
      messages.set(key, details)
    }
  }
  return messages
})

const industryLabels = {
  work_industry: '简历填报行业',
  employer_industry: '雇主所属行业',
  direct_business: '实际业务',
  customer_industry: '客户所属行业',
  project_context: '项目场景',
} as const
const factsByRecord = computed(
  () =>
    new Map(
      (props.portrait?.occupationalFacts?.experiences ?? []).map(item => [recordKey(item.source), item]),
    ),
)
const durations = computed(() =>
  props.kind === 'work' ? (props.portrait?.occupationalFacts?.industryDurations ?? []) : [],
)
const employmentTypes = ['用工类型未披露', '全职', '兼职', '实习', '外包或派遣', '自由职业']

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

function displayField(
  key: string,
  label: string,
  original: string,
  tags: Tag[],
  long = false,
  mappedName?: string,
) {
  const candidates = tags.filter(tag => tag.tagType === dictionaryTypes[key])
  const exact = candidates.find(tag => tag.name === original)
  const canUseSingleTag = !['industry_name', 'position_title', 'function_name'].includes(key)
  const standard =
    exact ??
    (canUseSingleTag && candidates.length === 1 && candidates[0]?.conceptCode ? candidates[0] : undefined)
  const value =
    key === 'is_full_time' ? studyModes[original] || original : mappedName || standard?.name || original
  return {
    key,
    label,
    value,
    long,
    dataKey: key.replace(/_([a-z])/g, (_, letter: string) => letter.toUpperCase()),
    original: (mappedName || standard?.conceptCode) && value !== original ? original : undefined,
    unmatched: Boolean(!mappedName && exact && !exact.conceptCode),
  }
}

const entries = computed(() => {
  const section = sections[props.kind]
  const sourceRows = props.sourceRows ?? []
  const records = portraitExperienceEntries(
    props.kind,
    props.portrait,
    sourceRows.length ? undefined : props.detail,
  )
  const seenPeriod = new Set(['startDate', 'endDate', 'startPrecision', 'endPrecision', 'isOngoing'])
  const shown = new Set<number>()
  const projected = records.map(({ key, fields, item, source }) => {
    const index = primaryResumeIndex(props.resume, resumeSection.value, source ? [source] : undefined)
    const primary = index === undefined ? undefined : sourceRows.find(row => row.recordIndex === index)
    if (index !== undefined) shown.add(index)
    const tags = source ? (tagsByRecord.value.get(recordKey(source)) ?? []) : []
    const occupation = source ? factsByRecord.value.get(recordKey(source)) : undefined
    const industries = occupation?.industries ?? []
    const descriptions = section.longFields.flatMap(([field, label]) => {
      const value = fields[field]
      return value ? [displayField(field, label, value, tags, true)] : []
    })
    const regularFields = section.fields.flatMap(([field, label]) => {
      const value = fields[field]
      const mappedName =
        field === 'industry_name'
          ? industries.find(
              claim => claim.origin === 'resume_field' && claim.rawName === value && claim.conceptCode,
            )?.name
          : field === 'position_title' && occupation?.positionCode
            ? occupation.position
            : field === 'function_name' && occupation?.functionCode
              ? occupation.functionName
              : undefined
      return value && !item?.attributes?.some(attribute => attribute.kind === field)
        ? [displayField(field, label, value, tags, false, mappedName ?? undefined)]
        : []
    })
    if (item && !regularFields.length && !descriptions.length) {
      const titleKey = section.titleKeys[0]!
      regularFields.push(
        displayField(titleKey, section.fields.find(([field]) => field === titleKey)![1], item.label, tags),
      )
      if (item.detail && item.detail !== item.label)
        descriptions.push(displayField('detail', '经历内容', item.detail, tags, true))
    }
    const displayed = [...regularFields, ...descriptions]
    const attributes = item?.attributes?.filter(
      attribute => !displayed.some(field => field.key === educationAttributeFields[attribute.kind]),
    )
    const attributeField =
      section.titleKeys.find(field => displayed.some(value => value.key === field)) ?? displayed[0]?.key
    let period = fields.period || ''
    if (item?.historical && period.includes('至今')) {
      const status = { education: '当时在读', work: '当时在职', project: '当时进行中' }[props.kind]
      const start = period.split(' — ')[0]
      period = start && start !== '开始时间未披露' && start !== '至今' ? `${start} 起（${status}）` : status
    }
    return {
      key,
      period,
      fields: displayed,
      historical: item?.historical,
      attributes,
      attributeField,
      index: primary?.recordIndex,
      extraFields:
        primary?.fields.filter(field => !displayed.some(current => current.dataKey === field.key)) ?? [],
      industries,
      occupation,
      overlap:
        props.kind !== 'project' && source
          ? overlapByRecord.value.get(recordKey(source))?.join('\n')
          : undefined,
    }
  })
  const direct = sourceRows
    .filter(row => row.recordIndex !== undefined && !shown.has(row.recordIndex))
    .map(row => {
      const dataKeys = new Set(
        [...section.fields, ...section.longFields].map(([key]) =>
          key.replace(/_([a-z])/g, (_, letter: string) => letter.toUpperCase()),
        ),
      )
      const fields = row.fields.filter(field => dataKeys.has(field.key) && field.value)
      return {
        key: 'primary-' + row.recordIndex,
        index: row.recordIndex,
        period: row.period,
        fields: fields.map(field => ({ ...field, dataKey: field.key })),
        extraFields: row.fields.filter(field => !fields.includes(field)),
        historical: false,
        attributes: undefined,
        attributeField: undefined,
        industries: [],
        occupation: undefined,
        overlap: undefined,
      }
    })
  return [
    ...projected.filter(row => !row.historical),
    ...direct,
    ...projected.filter(row => row.historical),
  ].map(entry => {
    if (!editing.value || entry.index === undefined) {
      const extras = entry.extraFields
        .filter(field => field.value && !field.mapping && !seenPeriod.has(field.key))
        .map(field => ({ ...field, dataKey: field.key }))
      return { ...entry, fields: distinctDescriptions([...entry.fields, ...extras]) }
    }
    const source = sourceRows.find(row => row.recordIndex === entry.index)
    if (!source) return entry
    const fields = [
      ...source.fields.filter(field => !field.long),
      ...source.fields.filter(field => field.long),
    ]
    return { ...entry, fields: fields.map(field => ({ ...field, dataKey: field.key })), extraFields: [] }
  })
})
</script>

<template>
  <div :data-experience-kind="kind">
    <ol
      v-if="entries.length"
      class="read-records career-records"
      :aria-label="portraitExperienceSections[kind].title"
      role="list"
    >
      <li
        v-for="entry in entries"
        :key="entry.key"
        class="resume-experience-row"
        :class="{ 'archive-field-area editing-experience': editing && entry.index !== undefined }"
      >
        <div class="resume-experience-period">
          <span class="sr-only">时间</span><span>{{ entry.period || '时间未提取' }}</span>
          <small v-if="entry.historical" class="history-note">历史补充</small>
          <small v-if="!presentation && entry.overlap" class="experience-overlap" :title="entry.overlap"
            >时间重叠 · 待核对</small
          >
        </div>
        <dl
          v-if="
            entry.fields.length || entry.industries.length || entry.occupation || entry.extraFields.length
          "
          class="resume-experience-content read-record"
          :class="{ 'archive-field-grid archive-edit-grid': editing && entry.index !== undefined }"
        >
          <div
            v-for="field in entry.fields"
            :key="field.key"
            class="read-field"
            :data-field-key="field.dataKey"
            :class="{ 'read-long': field.long }"
          >
            <dt>{{ field.label }}</dt>
            <dd
              :class="{
                'education-value-with-pills':
                  kind === 'education' && field.key === entry.attributeField && entry.attributes?.length,
              }"
            >
              <ResumeInlineValue
                :section="resumeSection"
                :index="entry.index ?? -1"
                :field-key="field.dataKey"
                block
              >
                <ResumeMatchValue
                  :unmatched="field.unmatched"
                  :title="!presentation && field.original ? `简历原词 ${field.original}` : undefined"
                  >{{ field.value || '未填写' }}</ResumeMatchValue
                >
              </ResumeInlineValue>
              <PortraitAttributePills
                v-if="field.key === entry.attributeField && entry.attributes?.length"
                class="experience-pills"
                :attributes="entry.attributes"
              />
            </dd>
          </div>
          <ExperienceClassification
            v-if="!presentation && entry.occupation"
            :industries="entry.occupation.industryCandidates ?? []"
            :positions="entry.occupation.positionCandidates ?? []"
            :functions="entry.occupation.functionCandidates ?? []"
            :skills="entry.occupation.skillCandidates ?? []"
            :show-pending-skill="kind === 'work' && !entry.occupation.skills.some(skill => skill.conceptCode)"
          />
          <div v-if="!presentation && entry.industries.length" class="read-field read-long">
            <dt>行业依据</dt>
            <dd>
              <div
                v-for="claim in entry.industries"
                :key="`${claim.relationship}/${claim.origin}/${claim.name}/${claim.evidence}`"
              >
                <span class="secondary">{{ industryLabels[claim.relationship] }} · </span>{{ claim.name }}
                <small v-if="claim.origin === 'company_directory'" class="secondary">（企业目录）</small>
                <small v-else-if="claim.origin === 'archive_semantic'" class="secondary">（归档候选）</small>
                <small v-else-if="claim.origin === 'talent_semantic'" class="secondary">（画像候选）</small>
                <small v-if="claim.evidence !== claim.name" class="secondary"> · {{ claim.evidence }}</small>
              </div>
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
    <section
      v-if="!presentation && kind === 'work' && portrait?.occupationalFacts && entries.length"
      class="industry-durations"
    >
      <h4>行业任职时长</h4>
      <ul v-if="durations.length">
        <li v-for="(item, index) in durations" :key="index">
          {{ item.name }} · {{ industryLabels[item.relationship] }} ·
          {{ employmentTypes[item.employmentType ?? 0] }} ·
          {{ item.minMonths == null ? '日期不足，待核对' : `至少 ${item.minMonths} 个月` }}
          <span v-if="item.partial && item.minMonths != null" class="secondary"
            >（部分日期不完整或精度有限）</span
          >
        </li>
      </ul>
      <p v-else class="secondary">当前档案缺少可按行业统计的任职期间</p>
    </section>
  </div>
</template>

<style scoped src="../../styles/archive-record-fields.css"></style>
<style scoped>
.career-records {
  list-style: none;
  padding: 0;
  margin: 0;
}
.history-note {
  display: block;
  margin-top: 4px;
  font-size: var(--font-size-caption);
}
.experience-overlap {
  display: block;
  margin-block-start: 4px;
  color: var(--candidate-red);
  font-size: var(--font-size-caption);
  font-weight: var(--font-weight-semibold);
}
.experience-pills {
  margin-inline-start: 6px;
}
.education-value-with-pills {
  display: flex;
  align-items: baseline;
  gap: 6px;
}
.editing-experience .education-value-with-pills {
  display: block;
}
.education-value-with-pills .experience-pills {
  flex: none;
  max-inline-size: 60%;
  margin-inline-start: 0;
}
.education-value-with-pills :deep(.portrait-attribute) {
  white-space: nowrap;
}
.industry-durations {
  margin-block-start: 8px;
  padding-block-start: 7px;
  border-block-start: 1px solid var(--soft-rule);
}
.industry-durations h4 {
  color: var(--accent);
}
.industry-durations ul {
  display: grid;
  gap: 4px;
  margin: 7px 0 0;
  padding-inline-start: 1.5em;
}
.industry-durations p {
  margin: 7px 0 0;
}
@container (max-width: 580px) {
  .editing-experience {
    grid-template-columns: minmax(0, 1fr);
    gap: 5px;
  }
  .editing-experience .resume-experience-period {
    border-inline-end: 0;
  }
}
</style>
