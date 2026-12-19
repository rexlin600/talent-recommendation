<script setup lang="ts">
import { computed, inject, ref } from 'vue'
import type { ResumeDetail } from '../../api/resumes'
import type { ProfileItem, TalentDetail, TalentPortrait } from '../../api/talents'
import CredentialGroup, {
  credentialGroups,
  type CredentialKind,
} from '../../components/management/CredentialGroup.vue'
import ResumeTagEditor from '../resumes/ResumeTagEditor.vue'
import { resumeInlineEdit } from '../resumes/resumeInlineEdit'
import type { ResumeCollection } from '../resumes/resumeProfileFields'
import {
  resumeCredentialSections,
  resumeSkillSections,
  resumeTagFields,
  resumeTagValue,
} from '../resumes/resumeTagFields'
import PortraitLabelEditor from './PortraitLabelEditor.vue'
import TalentRiskTags from './TalentRiskTags.vue'
import PortraitSections from './PortraitSections.vue'
import { sharedPortraitDimensions, sharedRiskDimension } from '../../domain/sharedPortrait'
import TalentArchiveFacts from './TalentArchiveFacts.vue'
import TalentExperienceSection from './TalentExperienceSection.vue'
import PrimaryResumeFields from './PrimaryResumeFields.vue'
import { primaryResumeIndex, primaryResumeRows } from './talentResumeSources'
import {
  isPortraitLabelChapter,
  portraitLabelChapters,
  portraitLabelFields,
  portraitLabelMatches,
  type PortraitLabelChange,
  type PortraitLabelEditing,
  type PortraitLabelField,
} from './portraitLabelFields'
import { talentIntentRows } from './talentIntents'
import { portraitExperienceCount } from './talentPresentation'

const props = defineProps<{
  portrait?: TalentPortrait
  detail: TalentDetail
  resume?: ResumeDetail
  labelEdit?: PortraitLabelEditing
  startAddingTag?: boolean
}>()
const emit = defineEmits<{ labelChange: [change: PortraitLabelChange] }>()
const edit = inject(resumeInlineEdit, undefined)
const editingSkills = computed(() => edit?.sections.value.includes('skills'))
const editingCredentials = computed(() =>
  resumeCredentialSections.some(section => edit?.sections.value.includes(section)),
)
const primarySections = computed(() => primaryResumeRows(props.resume))
const rowsFor = (key: ResumeCollection) =>
  primarySections.value.find(section => section.key === key)?.rows ?? []
const intentRows = computed(() => talentIntentRows(props.detail, props.portrait, props.resume))
const proficiency = ['未知', '了解', '掌握', '熟练', '精通', '专家']
const credentialFacts = computed(() => props.portrait?.occupationalFacts?.credentials ?? [])
const certificates = computed(() =>
  credentialFacts.value.filter(item => item.source.sourceType === 'resume_certificate'),
)
const disclosures = computed(
  () => new Map(certificates.value.map(item => [`${item.source.resumeId}:${item.source.recordId}`, item])),
)
const narrativeCertificates = computed(() => {
  const distinct = new Map<string, ReturnType<typeof qualification>>()
  for (const item of credentialFacts.value) {
    if (
      item.source.sourceType === 'resume_certificate' ||
      certificates.value.some(
        certificate =>
          item.family === certificate.family &&
          item.possessionStatus === certificate.possessionStatus &&
          item.licenseClasses.every(value => certificate.licenseClasses.includes(value)) &&
          (!item.validityNote || item.validityNote === certificate.validityNote),
      )
    )
      continue
    const license = [...item.licenseClasses].sort().join('、')
    const key = JSON.stringify([item.name, license, item.validityNote, item.possessionStatus])
    distinct.set(key, {
      label: item.name,
      group: 'certificates',
      historical: item.possessionStatus === 'historical',
      ability: license ? `准驾 ${license}` : undefined,
      value: item.validityNote || '未知',
      section: undefined,
      index: undefined,
    })
  }
  return [...distinct.values()]
})
const activeDimensions = computed(
  () => new Map(props.portrait?.dimensions?.map(item => [item.key, item.items])),
)
const credentials = computed(() => [
  ...(activeDimensions.value.get('credential_language') ?? []).map(qualification),
  ...narrativeCertificates.value,
])
const qualificationGroups = computed(() =>
  credentialGroups
    .map(({ key }) => {
      const items = credentials.value.filter(item => item.group === key)
      if (key === 'awards' || key === 'certificates' || key === 'languages') {
        const shown = new Set(items.map(item => item.index))
        for (const row of rowsFor(key)) {
          if (shown.has(row.recordIndex)) continue
          items.push({
            label: row.fields.find(field => field.key === resumeTagFields[key][0])?.value || '名称未记录',
            group: key,
            section: key,
            index: row.recordIndex,
            historical: false,
            value: resumeTagValue(key, row)?.value || '未知',
            ability: row.fields.find(field => field.key === 'abilityName')?.value,
          })
        }
      }
      return { key, items }
    })
    .filter(group => group.items.length),
)
const factKinds = {
  industry_company: ['企业', '行业', '企业所属行业', '细分业务', '渠道与市场', '客户场景'],
  position: ['岗位'],
  skill_method: ['工具', '技能', '方法', '实践记录'],
} as const
type FactKey = keyof typeof factKinds
type FactLabel = {
  id: string
  kind: string
  label: string
  history: boolean
  level: string
  candidate: boolean
  standard?: string
  origin?: string
  proof?: string[]
  index?: number
  sources: PortraitLabelField[]
}
const labelResume = computed(() => props.labelEdit?.resume ?? props.resume)
const labelFields = computed(() => portraitLabelFields(labelResume.value))

function addFact(rows: Map<string, FactLabel>, item: FactLabel) {
  const previous = rows.get(item.id)
  if (!previous) {
    rows.set(item.id, item)
    return
  }
  const preferred =
    (previous.history && !item.history) ||
    (previous.candidate && !item.candidate && previous.history === item.history)
      ? item
      : previous
  const sources = new Map([...previous.sources, ...item.sources].map(source => [source.id, source]))
  const proof = [...new Set([...(previous.proof ?? []), ...(item.proof ?? [])])]
  rows.set(item.id, { ...preferred, sources: [...sources.values()], proof })
}

type Proof = NonNullable<ProfileItem['evidence']>[number]
function termSource(term: string, source: Proof) {
  return [source.resumeId, source.revision, source.sourceType, source.recordId, term.toLowerCase()].join('/')
}
const reviewStatus = computed(() => {
  const result = new Map<string, string>()
  const labels = {
    pending: '待归一',
    manual: '待人工核对',
    deferred: '暂缓归一',
    ignored: '已忽略映射',
    mapped: '已归一',
  }
  for (const tag of props.portrait?.tags ?? []) {
    if (!tag.review) continue
    for (const source of tag.evidence) {
      if (tag.review.resumeId === source.resumeId) {
        result.set(termSource(tag.name, source), labels[tag.review.status])
      }
    }
  }
  return result
})
const facts = computed(
  () =>
    Object.fromEntries(
      (Object.keys(factKinds) as FactKey[]).map(key => {
        const rows = new Map<string, FactLabel>()
        const items = activeDimensions.value.get(key) ?? []
        const specialized = new Map(
          items.flatMap(item => {
            const fields = Object.fromEntries((item.fields ?? []).map(f => [f.key, f.value]))
            return fields.origin === '专项原词' || fields.origin === '原件补证'
              ? (item.evidence ?? []).map(ref => [termSource(item.label, ref), fields.kind] as const)
              : []
          }),
        )
        for (const item of items) {
          const fields = new Map(item.fields?.map(field => [field.key, field.value]))
          const type = fields.get('kind') || (key === 'skill_method' ? '技能' : factKinds[key][0])
          const origin = fields.get('origin')
          const candidate = origin === '归档语义候选' || origin === '画像语义候选'
          const raw = fields.get('raw')?.trim()
          const specific = item.evidence
            ?.map(ref => specialized.get(termSource(raw || item.label, ref)))
            .find(Boolean)
          const label =
            raw && !candidate && (type === '岗位' || type === '行业' || type === '企业' || specific)
              ? raw
              : item.label
          const kind =
            type === '行业' && origin === '企业目录'
              ? '企业所属行业'
              : key === 'skill_method'
                ? specific || type
                : type
          const id = `${kind}:${label.toLocaleLowerCase()}:${item.conceptCode || ''}`
          const proof = (item.evidence ?? []).map(ref => {
            const source = primaryResumeIndex(props.resume, 'work', [ref])
            const employer =
              source === undefined ? undefined : props.resume?.profile?.work?.[source]?.companyName
            const description =
              employer ||
              (ref.sourceType === 'parse_snapshot'
                ? '个人自述'
                : ref.sourceType === 'resume_project_experience'
                  ? '项目经历'
                  : ref.sourceType === 'resume_self_evaluation'
                    ? '个人自述'
                    : ref.sourceType === 'resume_skill'
                      ? '技能声明'
                      : '任职经历')
            const review = item.conceptCode ? '已归一' : reviewStatus.value.get(termSource(label, ref))
            return [description, origin === '原件补证' && origin, ref.snippet, review]
              .filter(Boolean)
              .join(' · ')
          })
          const index =
            key === 'skill_method' ? primaryResumeIndex(props.resume, 'skills', item.evidence) : undefined
          const sourceRow =
            index === undefined ? undefined : rowsFor('skills').find(row => row.recordIndex === index)
          const level =
            (sourceRow && resumeTagValue('skills', sourceRow)?.value) ||
            item.disclosedLevelText ||
            proficiency[item.disclosedLevel || 0] ||
            ''
          const sources =
            isPortraitLabelChapter(key) && !item.historical && (!origin || origin === '经历原文')
              ? portraitLabelMatches(labelResume.value, labelFields.value, item, kind, fields.get('raw'))
              : []
          addFact(rows, {
            id,
            kind,
            label,
            standard: item.label !== label ? item.label : undefined,
            origin,
            proof,
            history: item.historical,
            level: level === '未知' ? '' : level,
            candidate,
            sources,
            index,
          })
        }
        if (isPortraitLabelChapter(key) && !props.portrait) {
          const kinds: readonly string[] = portraitLabelChapters[key].kinds
          for (const field of labelFields.value) {
            if (!field.label || !kinds.includes(field.kind)) continue
            const id = `${field.kind}:${field.reference || field.label.toLocaleLowerCase()}`
            addFact(rows, {
              id,
              kind: field.kind,
              label: field.label,
              level: '',
              history: false,
              candidate: false,
              sources: [field],
            })
          }
        }
        if (key === 'skill_method') {
          const shown = new Set([...rows.values()].map(item => item.index))
          for (const row of rowsFor('skills')) {
            if (shown.has(row.recordIndex)) continue
            const id = 'primary-' + row.recordIndex
            rows.set(id, {
              id,
              index: row.recordIndex,
              kind: row.skillType === 2 ? '工具' : '技能',
              label: row.fields.find(field => field.key === 'skillName')?.value || '名称未记录',
              level: resumeTagValue('skills', row)?.value || '',
              history: false,
              candidate: false,
              sources: [],
            })
          }
        }
        return [
          key,
          [...rows.values()].sort(
            (a, b) => Number(a.history) - Number(b.history) || Number(a.candidate) - Number(b.candidate),
          ),
        ]
      }),
    ) as Record<FactKey, FactLabel[]>,
)
const openedFact = ref('')
function groups(key: FactKey) {
  const kinds = new Set<string>([...factKinds[key], ...facts.value[key].map(item => item.kind)])
  return [...kinds]
    .map(kind => {
      const items = facts.value[key].filter(item => item.kind === kind)
      return { kind, items, active: items.find(item => item.id === openedFact.value) }
    })
    .filter(group => group.items.length)
}

const supplementalLabels = computed(() => {
  const chapter = props.labelEdit?.chapter
  if (!chapter) return []
  const represented = new Set(facts.value[chapter].flatMap(fact => fact.sources.map(source => source.id)))
  return portraitLabelChapters[chapter].kinds
    .map(kind => ({
      kind,
      choices: labelFields.value.filter(field => field.kind === kind && !represented.has(field.id)),
    }))
    .filter(item => item.choices.length)
})
const riskChecks = computed(() => props.portrait?.riskAssessment?.checks ?? [])
const triggeredRisks = computed(() => [
  ...new Set(
    riskChecks.value.length
      ? riskChecks.value.filter(check => check.status === 'triggered').map(check => check.label)
      : (props.portrait?.risks ?? []).map(item => item.title),
  ),
])
const riskEmpty = computed(() => {
  if (!riskChecks.value.length) return '暂无风险评估结果'
  return riskChecks.value.some(check => check.status === 'insufficient')
    ? '暂未识别到风险；部分资料不足。'
    : '未识别到风险。'
})
const chapterCounts = computed<Partial<Record<(typeof sharedPortraitDimensions)[number]['key'], number>>>(
  () => ({
    intent: Math.max(intentRows.value.length, rowsFor('intents').length),
    education: Math.max(
      rowsFor('education').length,
      portraitExperienceCount('education', props.portrait, props.detail),
    ),
    credential_language: editingCredentials.value
      ? resumeCredentialSections.reduce(
          (total, section) => total + (edit?.draft.value[section]?.length ?? 0),
          0,
        )
      : qualificationGroups.value.reduce((total, group) => total + group.items.length, 0),
    skill_method: editingSkills.value
      ? (edit?.draft.value.skills?.length ?? 0)
      : facts.value.skill_method.length,
  }),
)
const chapters = computed(() => [
  ...sharedPortraitDimensions.map(dimension => ({ ...dimension, count: chapterCounts.value[dimension.key] })),
  sharedRiskDimension,
])
const labelChapters = Object.keys(factKinds) as FactKey[]
const workCount = computed(() =>
  Math.max(rowsFor('work').length, portraitExperienceCount('work', props.portrait, props.detail)),
)
const projectCount = computed(() =>
  Math.max(rowsFor('projects').length, portraitExperienceCount('project', props.portrait, props.detail)),
)

function qualification(item: ProfileItem) {
  const fields = Object.fromEntries((item.fields ?? []).map(field => [field.key, field.value]))
  const sources = new Set(item.evidence?.map(ref => ref.sourceType))
  const isAward = ['荣誉', '奖项'].includes(fields.kind ?? '') || sources.has('resume_award')
  const isLanguage = fields.kind === '语言' || sources.has('resume_language')
  const source = item.evidence?.find(ref => ref.sourceType === 'resume_certificate')
  const certificate = source ? disclosures.value.get(`${source.resumeId}:${source.recordId}`) : undefined
  const group: CredentialKind = isAward
    ? 'awards'
    : fields.kind === '证书' || source
      ? 'certificates'
      : isLanguage
        ? 'languages'
        : fields.kind === '工具'
          ? 'tools'
          : 'skills'
  const scope = certificate?.licenseClasses.length
    ? `准驾 ${certificate.licenseClasses.join('、')}`
    : certificate?.credentialScope
  const ability = isLanguage && fields.ability_name !== item.label ? fields.ability_name : scope
  const value =
    group === 'certificates' || group === 'awards'
      ? fields.valid_until || certificate?.validityNote
      : item.disclosedLevelText || proficiency[item.disclosedLevel ?? 0]
  const section = group === 'awards' || group === 'certificates' || group === 'languages' ? group : undefined
  const index = section ? primaryResumeIndex(props.resume, section, item.evidence) : undefined
  const row =
    section && index !== undefined ? rowsFor(section).find(row => row.recordIndex === index) : undefined
  const sourceValue = row && section ? resumeTagValue(section, row)?.value : undefined
  return {
    label: item.label,
    historical: item.historical,
    ability,
    value: [
      sourceValue && sourceValue !== '未知' ? sourceValue : value || '未知',
      fields.origin === '原件补证' && fields.origin,
    ]
      .filter(Boolean)
      .join(' · '),
    group,
    section,
    index,
  }
}
</script>

<template>
  <PortraitSections :chapters="chapters" chapter-group-label="七维事实与风险提示">
    <template #actions="{ chapter }"><slot name="actions" :chapter="chapter" /></template>
    <template #chapter-footer="{ chapter }"><slot name="chapter-footer" :chapter="chapter" /></template>
    <template #education>
      <TalentExperienceSection
        kind="education"
        :portrait="portrait"
        :detail="detail"
        :resume="resume"
        :source-rows="rowsFor('education')"
        presentation
      />
    </template>
    <template #intent
      ><TalentArchiveFacts :detail="detail" :rows="intentRows" :source-rows="rowsFor('intents')"
    /></template>
    <template v-for="key in labelChapters" #[key]>
      <ResumeTagEditor
        v-if="key === 'skill_method' && editingSkills"
        :sections="resumeSkillSections"
        :start-adding="startAddingTag"
      />
      <template v-else-if="facts[key].length">
        <p v-if="!portrait && isPortraitLabelChapter(key)" class="secondary portrait-label-note">
          主简历标签
        </p>
        <div :data-dimension="key" class="portrait-fact-groups">
          <div
            v-for="group in groups(key)"
            :key="group.kind"
            :data-kind="group.kind"
            class="portrait-fact-group"
          >
            <h4>{{ group.kind }}</h4>
            <ul class="portrait-fact-list" :aria-label="group.kind">
              <li v-for="entry in group.items" :key="entry.id">
                <PortraitLabelEditor
                  v-if="labelEdit?.chapter === key && entry.sources.length"
                  :kind="entry.kind"
                  :label="entry.standard || entry.label"
                  :choices="entry.sources"
                  :changes="labelEdit.changes"
                  :form-id="labelEdit.formId"
                  :disabled="labelEdit.disabled"
                  @change="emit('labelChange', $event)"
                />
                <button
                  v-else
                  class="fact-entry evidence-pill"
                  :data-label-kind="entry.kind"
                  type="button"
                  :aria-expanded="entry.proof?.length ? openedFact === entry.id : undefined"
                  :disabled="!entry.proof?.length || !!labelEdit"
                  :title="entry.proof?.length ? '查看标签依据' : undefined"
                  @click="openedFact = openedFact === entry.id ? '' : entry.id"
                >
                  <strong>{{ entry.label }}</strong>
                  <small v-if="entry.standard">标准名 {{ entry.standard }}</small>
                  <small v-if="entry.level && entry.level !== '未知'">{{ entry.level }}</small>
                  <small v-if="entry.origin === '归纳' || entry.origin === '个人自述'">{{
                    entry.origin
                  }}</small>
                  <small v-if="entry.candidate">归类候选</small>
                  <small v-if="entry.history">历史记录</small>
                </button>
              </li>
            </ul>
            <div v-if="group.active && !labelEdit" class="fact-proof" aria-live="polite">
              <p v-for="quote in group.active.proof" :key="quote">{{ quote }}</p>
            </div>
          </div>
        </div>
      </template>
      <p v-else class="portrait-empty">{{ portrait ? '本版暂无已发布事实' : '暂无已发布画像' }}</p>
      <div v-if="labelEdit?.chapter === key && supplementalLabels.length" class="portrait-label-supplement">
        <h4 data-label-supplement tabindex="-1">补充标签</h4>
        <ul class="portrait-fact-list">
          <li v-for="{ kind, choices } in supplementalLabels" :key="kind">
            <small class="fact-kind">{{ kind }}</small>
            <PortraitLabelEditor
              :kind="kind"
              :choices="choices"
              :changes="labelEdit.changes"
              :form-id="labelEdit.formId"
              :disabled="labelEdit.disabled"
              @change="emit('labelChange', $event)"
            />
          </li>
        </ul>
      </div>
      <p v-if="labelEdit?.chapter === key" class="secondary portrait-label-edit-note">
        修改会保存到标签对应的主简历经历。
      </p>
    </template>
    <template #experience>
      <div class="experience-block">
        <div class="experience-heading">
          <h4>
            工作经历 <small v-if="workCount">{{ workCount }} 段</small>
          </h4>
          <slot name="experience-actions" section="work" />
        </div>
        <TalentExperienceSection
          kind="work"
          :portrait="portrait"
          :detail="detail"
          :resume="resume"
          :source-rows="rowsFor('work')"
          presentation
        />
      </div>
      <div class="experience-block">
        <div class="experience-heading">
          <h4>
            项目经历 <small v-if="projectCount">{{ projectCount }} 段</small>
          </h4>
          <slot name="experience-actions" section="projects" />
        </div>
        <TalentExperienceSection
          kind="project"
          :portrait="portrait"
          :detail="detail"
          :resume="resume"
          :source-rows="rowsFor('projects')"
          presentation
        />
      </div>
    </template>
    <template #credential_language>
      <ResumeTagEditor
        v-if="editingCredentials"
        :sections="resumeCredentialSections"
        :start-adding="startAddingTag"
      />
      <template v-else>
        <CredentialGroup
          v-for="group in qualificationGroups"
          :key="group.key"
          :kind="group.key"
          :items="group.items"
        >
          <template #name="{ item }">
            <span>{{ item.label }}</span
            ><span v-if="item.ability"> · {{ item.ability }}</span>
            <small v-if="item.historical" class="historical-credential">历史记录</small>
          </template>
          <template #default="{ item }">{{ item.value }}</template>
        </CredentialGroup>
        <p v-if="!qualificationGroups.length" class="portrait-empty">
          {{ portrait ? '本版暂无已发布证书或语言事实' : '暂无已发布画像' }}
        </p>
        <template v-for="section in resumeCredentialSections" :key="section">
          <PrimaryResumeFields
            v-for="row in rowsFor(section)"
            :key="row.recordIndex"
            :section="section"
            :index="row.recordIndex!"
            :label="row.fields.find(field => field.key === resumeTagFields[section][0])?.value"
            :fields="
              row.fields.filter(
                field =>
                  field.key !== resumeTagFields[section][0] &&
                  !['abilityName', 'perpetual'].includes(field.key) &&
                  !(section === 'languages' && ['proficiencyCode', 'proficiencyText'].includes(field.key)) &&
                  field !== resumeTagValue(section, row),
              )
            "
          />
        </template>
      </template>
    </template>
    <template #risk>
      <TalentRiskTags v-if="triggeredRisks.length" :labels="triggeredRisks" />
      <p v-else class="portrait-empty">{{ riskEmpty }}</p>
    </template>
  </PortraitSections>
</template>

<style scoped src="../../styles/evidence-pill.css"></style>
<style scoped>
.portrait-fact-list {
  --fact-color: var(--candidate-teal);
  display: flex;
  flex-wrap: wrap;
  gap: 6px 8px;
  margin: 0;
  padding: 0;
  list-style: none;
}
.portrait-fact-groups {
  display: grid;
  gap: 9px;
}
.portrait-fact-group {
  display: grid;
  grid-template-columns: 6.5em minmax(0, 1fr);
  gap: 6px 12px;
  align-items: baseline;
}
.portrait-fact-group h4 {
  color: var(--quiet);
  font-size: var(--font-size-meta);
  margin: 0;
}
.fact-proof {
  grid-column: 2;
  padding: 6px 10px;
  border-inline-start: 2px solid var(--detail-title-color, var(--candidate-teal));
  color: var(--quiet);
  background: var(--paper);
  overflow-wrap: anywhere;
}
.fact-proof p {
  margin: 0;
}
.fact-proof p + p {
  margin-top: 5px;
}
@media (max-width: 640px) {
  .portrait-fact-group {
    grid-template-columns: minmax(0, 1fr);
  }
  .fact-proof {
    grid-column: 1;
  }
}
.portrait-fact-list li {
  display: inline-flex;
  align-items: baseline;
  flex-wrap: wrap;
  gap: 3px 6px;
  max-width: 100%;
  min-width: 0;
  overflow-wrap: anywhere;
}
.portrait-fact-list li:not(:has(.fact-entry)) {
  padding: 3px 7px 3px 3px;
  border: 1px solid var(--soft-rule);
  border-radius: 5px;
  background: var(--paper);
  overflow-wrap: anywhere;
}
.portrait-fact-list .fact-kind {
  padding: 1px 5px;
  border-radius: 3px;
  color: var(--detail-title-color, var(--fact-color));
  background: color-mix(in srgb, var(--fact-color) 9%, var(--paper));
}
.portrait-fact-list .fact-kind,
.experience-block small,
.historical-credential {
  color: var(--quiet);
  font-size: var(--font-size-caption);
}
.portrait-label-note {
  margin: 0 0 6px;
  font-size: var(--font-size-meta);
}
.portrait-label-edit-note {
  margin: 6px 0 0;
  font-size: var(--font-size-meta);
}
.portrait-label-supplement {
  margin-block-start: 8px;
}
.portrait-label-supplement h4 {
  color: var(--quiet);
  font-size: var(--font-size-meta);
}
.portrait-label-supplement .portrait-fact-list {
  margin-block-start: 6px;
}
.experience-block h4 {
  margin: 0 0 4px;
  color: var(--detail-title-color);
}
.experience-heading {
  display: flex;
  flex-wrap: wrap;
  align-items: center;
  gap: 6px;
  min-block-size: var(--control-height);
}
.experience-heading:has(:deep(.talent-source-cancel)) {
  position: sticky;
  inset-block-start: 0;
  z-index: 5;
  background: var(--paper);
  padding-block: 6px;
  margin-block-end: 6px;
  border-block-end: 1px solid var(--soft-rule);
}
.experience-block + .experience-block {
  margin-block-start: 8px;
  padding-block-start: 8px;
  border-block-start: 1px solid var(--soft-rule);
}
.historical-credential {
  margin-inline-start: 6px;
}
@container (max-width: 580px) {
  .experience-heading:has(:deep(.talent-source-cancel)) {
    inset-block-start: 38px;
  }
}
</style>
