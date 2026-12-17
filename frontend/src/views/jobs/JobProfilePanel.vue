<script setup lang="ts">
import { EditPen, Plus } from '@element-plus/icons-vue'
import { computed, ref, useId, watch } from 'vue'
import type { JobDetail, JobProfileInput, JobRecordFields, JobSection } from '../../api/jobs'
import DetailEntryDialog from '../../components/management/DetailEntryDialog.vue'
import DrawerActions from '../../components/management/DrawerActions.vue'
import InlineDetailValue from '../../components/management/InlineDetailValue.vue'
import JobInputField from './JobInputField.vue'
import JobRecordEditor from './JobRecordEditor.vue'
import JobRecordFacts from './JobRecordFacts.vue'
import {
  fieldLabel,
  fieldsForJobDetail,
  jobAddressFields,
  jobDetailCards,
  jobRecordFacts,
  profileGroups,
  regionLabel,
  recruitingContactSpec,
  recruitingGroup,
  sectionSpecs,
  type ChapterKey,
  type JobAddition,
  type JobField,
  type JobSectionSpec,
} from './jobProfileFields'

const props = defineProps<{
  editBlock?: string
  addBlock?: string
  addError?: string
  editable?: boolean
  busy?: boolean
  saving?: boolean
  recruitingDetails?: Pick<
    JobDetail['job'],
    'status' | 'openHeadcount' | 'headcountChangeNote' | 'recruitingStartedOn' | 'recruitingEndsOn'
  >
  recruitingDraft?: JobRecordFields
  recruitingFields?: JobField[]
  originalRound?: (row: JobRecordFields) => number | undefined
  savedProfile?: JobRecordFields
}>()
const emit = defineEmits<{
  edit: [key: string]
  add: [key: string]
  append: [addition: JobAddition]
  cancel: []
  recruiting: []
  reload: []
}>()
const data = defineModel<JobProfileInput>({ required: true })
const headingPrefix = useId()
let nextKey = 0
const keys = new WeakMap<JobRecordFields, number>()
const rowVariants = new WeakMap<JobRecordFields, boolean>()
const contactChannels = [
  { key: 'phone', displayKey: 'hasPhone', label: '手机号' },
  { key: 'wechat', displayKey: 'hasWechat', label: '微信号' },
  { key: 'email', displayKey: 'hasEmail', label: '邮箱' },
] as const
const interviewContactSpec = computed(() => ({
  ...fieldsForJobDetail(recruitingContactSpec),
  label: '本轮联系人',
}))
const rounds = computed(() =>
  orderedRows(data.value.details.interview ?? [], 'roundNo').filter(row => roundNumber(row) > 0),
)
const roundNumber = (row: JobRecordFields) => props.originalRound?.(row) ?? Number(row.roundNo)
const interviewOptions = computed<JobField>(() => ({
  key: 'interviewRoundNo',
  label: '关联面试轮次',
  options: rounds.value.map(row => [Number(row.roundNo), `第 ${row.roundNo} 轮`]),
  format: value => `第 ${value} 轮`,
}))
const contacts = computed(() => {
  const roundNumbers = new Set(rounds.value.map(roundNumber))
  const unassigned: JobRecordFields[] = []
  const byRound = new Map<number, JobRecordFields[]>()
  for (const contact of orderedRows(data.value.details.contacts ?? [], 'sortOrder')) {
    const round = Number(contact.interviewRoundNo)
    if (roundNumbers.has(round)) {
      const related = byRound.get(round) ?? []
      related.push(contact)
      byRound.set(round, related)
    } else unassigned.push(contact)
  }
  return { unassigned, byRound }
})
const groups = computed(() => {
  const displayedProfile = { ...props.savedProfile, ...data.value.profile }
  const sources = [
    ...profileGroups.map(group => ({
      ...fieldsForJobDetail(group),
      editFields: group.fields,
      record: displayedProfile,
      draft: data.value.profile,
    })),
    {
      ...recruitingGroup,
      editFields: props.recruitingFields ?? [],
      record: props.recruitingDraft ?? props.recruitingDetails ?? {},
      draft: props.recruitingDraft,
    },
  ]
  const offerKeys = new Set(['employmentType', 'workMode', 'expectedStartDate'])
  return sources.flatMap(({ record, ...group }) => {
    const offer = group.chapter === 'overview' ? group.fields.filter(field => offerKeys.has(field.key)) : []
    const fields = group.fields.filter(field => !(group.chapter === 'overview' && offerKeys.has(field.key)))
    const rendered = [
      {
        ...group,
        fields,
        editFields: group.editFields.filter(
          field => !(group.chapter === 'overview' && offerKeys.has(field.key)),
        ),
        kind: 'fields' as const,
        facts: jobRecordFacts(fields, record, '未填写'),
      },
    ]
    if (offer.length)
      rendered.push({
        ...group,
        chapter: 'job-offer',
        label: '用工与办公',
        fields: offer,
        editFields: offer,
        kind: 'fields',
        facts: jobRecordFacts(offer, record, '未填写'),
      })
    return rendered
  })
})
const sections = computed(() =>
  sectionSpecs.map(spec => {
    const storedRows = data.value.details[spec.name] ?? []
    const orderKey = spec.orderKey
    const filteredRows =
      orderKey === 'roundNo' || orderKey === 'stageType'
        ? storedRows.filter(row => {
            const singleton = rowVariants.get(row) ?? row[orderKey] === 0
            rowVariants.set(row, singleton)
            return singleton === (spec.fixedNumber !== undefined)
          })
        : storedRows
    const readSpec = fieldsForJobDetail(spec)
    const rows =
      spec.name === 'contacts'
        ? contacts.value.unassigned
        : orderKey
          ? orderedRows(filteredRows, orderKey)
          : filteredRows
    return { ...readSpec, editorSpec: spec, rows, allRows: filteredRows, kind: 'rows' as const }
  }),
)
type Block = (typeof groups.value)[number] | (typeof sections.value)[number]
const cards = computed(() =>
  jobDetailCards
    .map(card => ({
      ...card,
      subsections: card.subsections
        .map(subsection => ({
          key: subsection.chapters[0],
          title: subsection.title,
          blocks: blocksFor(subsection.chapters).filter(
            block => props.editable || block.chapter === 'recruiting' || hasFacts(block),
          ),
        }))
        .filter(subsection => subsection.blocks.length),
    }))
    .filter(card => card.subsections.length),
)

function hasFacts(block: Block) {
  if (block.kind === 'fields') return block.facts.some(fact => !fact.empty)
  if (block.singleton) return Boolean(jobRecordFacts(block.fields, block.rows[0] ?? {}).length)
  return block.rows.length > 0
}

function blockKey(block: { chapter: ChapterKey; label: string }) {
  return `${block.chapter}:${block.label}`
}
function blocksFor(chapters: ChapterKey[]) {
  return chapters.flatMap(chapter => [
    ...groups.value.filter(group => group.chapter === chapter),
    ...sections.value.filter(section => section.chapter === chapter),
  ])
}

function rowKey(row: JobRecordFields) {
  let key = keys.get(row)
  if (key === undefined) {
    key = ++nextKey
    keys.set(row, key)
  }
  return key
}

function orderedRows(rows: JobRecordFields[], key: string) {
  if (key === 'roundNo') return [...rows].sort((left, right) => roundNumber(left) - roundNumber(right))
  return [...rows].sort(
    (left, right) =>
      Number(left[key] ?? Number.MAX_SAFE_INTEGER) - Number(right[key] ?? Number.MAX_SAFE_INTEGER),
  )
}

function isInterviewRound(section: JobSectionSpec) {
  return section.name === 'interview' && section.fixedNumber === undefined
}

function availableStages(section: JobSectionSpec, row?: JobRecordFields) {
  const used = new Set(
    (data.value.details.workPlan ?? []).filter(item => item !== row).map(item => Number(item.stageType)),
  )
  return (
    section.fields
      .find(field => field.key === 'stageType')
      ?.options?.filter(([code]) => !used.has(Number(code))) ?? []
  )
}

function fieldsFor(section: JobSectionSpec, row: JobRecordFields, editing = false) {
  if (section.name === 'workAddresses') return jobAddressFields(section.fields)
  if (isInterviewRound(section)) {
    const contacts = data.value.details.contacts ?? []
    return section.fields.concat({
      key: 'contactId',
      label: '招聘联系人',
      options: contacts.flatMap(contact =>
        typeof contact.contactId === 'string'
          ? [[contact.contactId, String(contact.name || contact.contactId)] as const]
          : [],
      ),
    })
  }
  if (section.name === 'contacts') {
    return section.fields.concat(interviewOptions.value)
  }
  if (section.name === 'workPlan' && section.fixedNumber === undefined) {
    const fields =
      row.stageType === 3 ? section.fields : section.fields.filter(field => field.key !== 'offJobTraining')
    return editing
      ? fields.map(field =>
          field.key === 'stageType' ? { ...field, options: availableStages(section, row) } : field,
        )
      : fields
  }
  return section.fields
}

function readFacts(section: JobSectionSpec, row: JobRecordFields) {
  const fields = fieldsFor(section, row).filter(field => field.key !== section.titleKey)
  const display =
    section.name === 'workAddresses'
      ? { ...row, workCity: regionLabel(row) }
      : section.name === 'contacts'
        ? {
            ...row,
            ...Object.fromEntries(
              contactChannels.map(({ key, displayKey }) => [
                displayKey,
                key in row ? Boolean(row[key]) : row[displayKey],
              ]),
            ),
          }
        : row
  return jobRecordFacts(fields, display, '未填写')
}

const contactBlock = blockKey(recruitingContactSpec)
const listFields = (block: Extract<Block, { kind: 'fields' }>) => block.editFields.filter(field => field.list)
const contactFields = (row: JobRecordFields) => [
  ...fieldsFor(recruitingContactSpec, row, true),
  ...contactChannels.map(channel => ({
    ...channel,
    length: 128,
    keepBlank: true,
    hint: row[channel.displayKey] ? '已保存，留空保留' : '选填',
  })),
]
function editorFields(section: JobSectionSpec, row: JobRecordFields) {
  return section.name === 'contacts' ? contactFields(row) : fieldsFor(section, row, true)
}

const supportsAdd = (block: Block) =>
  block.kind === 'fields' ? listFields(block).length > 0 : !block.singleton
const atStageLimit = (block: Block) =>
  block.kind === 'rows' && block.orderKey === 'stageType' && !availableStages(block).length

function newRow(section: JobSectionSpec) {
  const rows = data.value.details[section.name] ?? []
  const row = { ...section.defaults }
  const orderKey = section.orderKey
  if (orderKey === 'stageType') row[orderKey] = availableStages(section)[0]?.[0]
  else if (orderKey) row[orderKey] = Math.max(0, ...rows.map(item => Number(item[orderKey] || 0))) + 1
  return row
}

function remove(section: JobSection, row: JobRecordFields) {
  const records = data.value.details[section] ?? []
  if (!records.includes(row)) return
  data.value.details[section] = records.filter(record => record !== row)
  if (section === 'contacts' && row.contactId) {
    for (const interview of data.value.details.interview ?? []) {
      if (interview.contactId === row.contactId) interview.contactId = null
    }
  }
}

function itemTitle(section: JobSectionSpec, row: JobRecordFields, index: number) {
  if (isInterviewRound(section) && row.roundNo != null) return `第 ${row.roundNo} 轮`
  const field = section.fields.find(field => field.key === section.titleKey)
  const title = field ? fieldLabel(row[field.key], field) : ''
  return title || `第 ${index + 1} 项`
}

function removeLabel(section: JobSectionSpec, row: JobRecordFields) {
  const index = data.value.details[section.name]?.indexOf(row) ?? -1
  return `移除${section.label} ${index + 1}`
}

const adding = computed(() =>
  cards.value
    .flatMap(card => card.subsections.flatMap(section => section.blocks))
    .find(block => blockKey(block) === props.addBlock),
)
const entry = ref<JobRecordFields>({})
const item = ref('')
const itemField = ref('')
const entryError = ref('')
let addOpener: HTMLElement | undefined

function requestAdd(key: string, event: MouseEvent) {
  addOpener = event.currentTarget instanceof HTMLElement ? event.currentTarget : undefined
  emit('add', key)
}

watch(
  () => props.addBlock,
  () => {
    const block = adding.value
    if (!block) return
    entryError.value = ''
    item.value = ''
    if (block.kind === 'rows') entry.value = newRow(block)
    else itemField.value = listFields(block)[0]?.key ?? ''
  },
)
function saveEntry() {
  const block = adding.value
  if (!block || props.busy) return
  if (block.kind === 'fields') {
    if (!item.value.trim()) {
      entryError.value = '请填写要新增的内容。'
      return
    }
    emit('append', { field: itemField.value, item: item.value.trim() })
    return
  }
  if (
    block.name === 'workAddresses' &&
    !Object.entries(entry.value).some(([key, value]) => key !== 'sortOrder' && String(value ?? '').trim())
  ) {
    entryError.value = '请填写工作地址。'
    return
  }
  emit('append', { section: block.name, row: entry.value })
}

function titleField(section: JobSectionSpec, row: JobRecordFields) {
  return editorFields(section, row).find(field => field.key === section.titleKey)
}
</script>

<template>
  <div class="job-profile-panel">
    <section
      v-for="card in cards"
      :key="card.key"
      class="job-profile-card"
      :data-job-chapter="card.key"
      :aria-labelledby="headingPrefix + '-' + card.key"
    >
      <h3 :id="headingPrefix + '-' + card.key">{{ card.title }}</h3>
      <div v-for="subsection in card.subsections" :key="subsection.key" class="job-profile-subsection">
        <div
          v-for="block in subsection.blocks"
          :key="blockKey(block)"
          class="job-profile-block"
          :class="{ 'is-editing': editBlock === blockKey(block), 'is-empty': !hasFacts(block) }"
          :data-job-edit-block="blockKey(block)"
          :data-job-section="block.kind === 'rows' ? block.name : undefined"
        >
          <div class="detail-section-heading job-chapter-subheading">
            <h4>{{ block.label }}</h4>
            <div class="job-inline-actions">
              <template v-if="editBlock === blockKey(block)">
                <DrawerActions
                  v-if="block.kind === 'rows' && block.allRows.length"
                  label="记录操作"
                  :disabled="busy"
                >
                  <template #more>
                    <template v-for="row in block.allRows" :key="rowKey(row)">
                      <button type="button" @click="remove(block.name, row)">
                        {{ removeLabel(block, row) }}
                      </button>
                      <template v-if="block.name === 'contacts'">
                        <button
                          v-for="channel in contactChannels.filter(item => row[item.displayKey])"
                          :key="channel.key"
                          type="button"
                          @click="row[channel.key] = null"
                        >
                          清除{{ row.name }}的{{ channel.label }}
                        </button>
                      </template>
                    </template>
                  </template>
                </DrawerActions>
                <button type="button" class="register-button" :disabled="busy" @click="emit('cancel')">
                  取消
                </button>
                <button type="submit" class="register-button primary" :disabled="busy">
                  {{ saving ? '正在保存…' : '保存此处' }}
                </button>
              </template>
              <template v-else>
                <button
                  v-if="block.chapter === 'recruiting' && recruitingFields"
                  type="button"
                  class="inline-tool"
                  :aria-label="'编辑' + block.label"
                  :title="'编辑' + block.label"
                  :disabled="busy || Boolean(editBlock || addBlock)"
                  @click="emit('recruiting')"
                >
                  <EditPen aria-hidden="true" />
                </button>
                <button
                  v-else-if="
                    block.chapter !== 'recruiting' &&
                    editable &&
                    (block.kind === 'fields' || block.singleton || block.allRows.length)
                  "
                  type="button"
                  class="inline-tool"
                  :aria-label="'编辑' + block.label"
                  :title="'编辑' + block.label"
                  :disabled="busy || Boolean(editBlock || addBlock)"
                  @click="emit('edit', blockKey(block))"
                >
                  <EditPen aria-hidden="true" />
                </button>
                <button
                  v-if="editable && supportsAdd(block)"
                  type="button"
                  class="inline-tool"
                  aria-haspopup="dialog"
                  :title="'新增' + block.label"
                  :aria-label="'新增' + block.label"
                  :disabled="busy || Boolean(editBlock || addBlock) || atStageLimit(block)"
                  @click="requestAdd(blockKey(block), $event)"
                >
                  <Plus aria-hidden="true" />
                </button>
              </template>
            </div>
          </div>
          <JobRecordFacts
            v-if="block.kind === 'fields'"
            :facts="block.facts"
            :heading="block.label"
            :edit-record="editBlock === blockKey(block) ? block.draft : undefined"
            :edit-fields="block.editFields"
          />
          <JobRecordFacts
            v-else-if="block.singleton"
            :facts="jobRecordFacts(block.fields, block.rows[0] ?? {}, '未填写')"
            :edit-record="editBlock === blockKey(block) ? block.rows[0] : undefined"
            :edit-fields="block.editorSpec.fields"
          />
          <div v-else-if="block.rows.length" class="job-profile-items">
            <article v-for="(row, index) in block.rows" :key="rowKey(row)" class="job-profile-item">
              <div class="job-item-title" :data-field-key="block.titleKey">
                <InlineDetailValue
                  :editing="editBlock === blockKey(block) && Boolean(titleField(block.editorSpec, row))"
                >
                  {{ itemTitle(block, row, index) }}
                  <template
                    v-if="editBlock === blockKey(block) && titleField(block.editorSpec, row)"
                    #control
                  >
                    <JobInputField
                      inline
                      :field="titleField(block.editorSpec, row)!"
                      v-model="row[block.titleKey!]"
                    />
                  </template>
                </InlineDetailValue>
              </div>
              <JobRecordFacts
                :facts="readFacts(block, row)"
                :edit-record="editBlock === blockKey(block) ? row : undefined"
                :edit-fields="editorFields(block.editorSpec, row)"
              />
              <div
                v-if="isInterviewRound(block) && contacts.byRound.has(roundNumber(row))"
                class="job-round-contacts"
              >
                <h6>本轮联系人</h6>
                <div class="job-profile-items">
                  <article
                    v-for="(contact, contactIndex) in contacts.byRound.get(roundNumber(row))"
                    :key="rowKey(contact)"
                    class="job-profile-item"
                  >
                    <div class="job-item-title" data-field-key="name">
                      <InlineDetailValue :editing="editBlock === contactBlock">
                        {{ itemTitle(interviewContactSpec, contact, contactIndex) }}
                        <template v-if="editBlock === contactBlock" #control>
                          <JobInputField
                            inline
                            :field="titleField(recruitingContactSpec, contact)!"
                            v-model="contact.name"
                          />
                        </template>
                      </InlineDetailValue>
                    </div>
                    <JobRecordFacts
                      :facts="readFacts(interviewContactSpec, contact)"
                      :edit-record="editBlock === contactBlock ? contact : undefined"
                      :edit-fields="contactFields(contact)"
                    />
                  </article>
                </div>
              </div>
            </article>
          </div>
          <p v-else-if="block.name === 'contacts' && contacts.byRound.size" class="job-section-empty">
            关联联系人显示在各轮面试下。
          </p>
          <slot v-if="editBlock === blockKey(block)" name="feedback" />
        </div>
      </div>
    </section>
    <DetailEntryDialog
      v-if="adding"
      :title="'新增' + adding.label"
      :busy="busy"
      :blocked="!editable"
      :opener="addOpener"
      :error="addError || entryError"
      @save="saveEntry"
      @cancel="emit('cancel')"
    >
      <template v-if="adding.kind === 'fields'">
        <label v-if="listFields(adding).length > 1" class="form-field"
          ><span>类型</span>
          <select v-model="itemField">
            <option v-for="field in listFields(adding)" :key="field.key" :value="field.key">
              {{ field.label }}
            </option>
          </select>
        </label>
        <label class="form-field">
          <span>{{ listFields(adding).find(field => field.key === itemField)?.label }}</span>
          <textarea v-model.trim="item" rows="3" required maxlength="500" @input="entryError = ''" />
        </label>
      </template>
      <JobRecordEditor
        v-else
        :row="entry"
        :fields="fieldsFor(adding.editorSpec, entry, true)"
        :contact="adding.name === 'contacts'"
      />
      <template #error-action>
        <button v-if="addError" type="button" class="text-button" @click="emit('reload')">
          放弃新增并重新读取
        </button>
      </template>
    </DetailEntryDialog>
  </div>
</template>

<style scoped>
.job-profile-panel {
  display: grid;
  gap: 10px;
  container-type: inline-size;
  min-inline-size: 0;
  overflow-wrap: anywhere;
}
.job-profile-card {
  border-radius: 10px;
  background: var(--paper);
}
.job-profile-card {
  min-inline-size: 0;
  padding: 16px clamp(14px, 3%, 24px);
}
.job-profile-card h3 {
  display: flex;
  align-items: center;
  gap: 9px;
  margin: 0 0 9px;
  color: var(--ink);
  font-size: var(--font-size-section);
}
.job-profile-card h3::before {
  content: '';
  flex: 0 0 3px;
  block-size: 1em;
  border-radius: 2px;
  background: var(--candidate-teal);
}
.job-profile-subsection + .job-profile-subsection {
  margin-block-start: 12px;
  padding-block-start: 12px;
  border-block-start: 1px solid var(--soft-rule);
}
.job-profile-block {
  --detail-title-color: var(--candidate-teal);
  min-width: 0;
}
.job-profile-block.is-editing {
  padding: 12px 14px 14px;
  background: color-mix(in srgb, var(--accent-soft) 55%, var(--paper));
  border: 1px solid color-mix(in srgb, var(--accent) 32%, var(--paper));
  border-radius: 9px;
}
.job-profile-block.is-editing .job-chapter-subheading {
  margin-block-end: 12px;
}
.job-profile-block.is-empty:not(.is-editing) h4 {
  color: var(--quiet);
  font-weight: var(--font-weight-medium);
}
.job-profile-block.is-empty:not(.is-editing) .job-chapter-subheading {
  margin-block-end: 0;
}
.job-profile-block.is-empty:not(.is-editing) .job-inline-actions {
  margin-inline-start: 5px;
}
.job-profile-block + .job-profile-block {
  margin-block-start: 10px;
  padding-block-start: 10px;
  border-block-start: 1px solid var(--soft-rule);
}
.job-profile-block h4 {
  margin: 0;
  color: var(--detail-title-color);
  font-size: var(--font-size-subheading);
}
.job-chapter-subheading {
  align-items: center;
  flex-wrap: wrap;
  min-block-size: var(--control-height);
  margin-block-end: 4px;
}
.job-inline-actions {
  display: flex;
  flex-wrap: wrap;
  align-items: center;
  justify-content: flex-end;
  gap: 6px;
  margin-inline-start: auto;
}
.job-inline-actions :deep(.drawer-tab-actions) {
  padding-block: 0;
}
.inline-tool {
  display: inline-flex;
  align-items: center;
  justify-content: center;
  inline-size: 30px;
  block-size: 30px;
  padding: 0;
  border: none;
  border-radius: 6px;
  color: var(--accent);
  background: var(--accent-soft);
}
.inline-tool:hover:not(:disabled),
.inline-tool:focus-visible {
  background: var(--accent);
  color: var(--paper);
}
.inline-tool svg {
  inline-size: 15px;
  block-size: 15px;
}
@media (hover: hover) {
  .job-profile-block:not(:hover, :focus-within, .is-empty) .inline-tool {
    color: var(--quiet);
    background: none;
  }
}
@container (max-width: 410px) {
  .job-profile-block.is-editing {
    padding-inline: 9px;
  }
  .job-profile-block.is-editing .job-inline-actions {
    margin-inline-start: 0;
  }
  .job-inline-actions .register-button {
    padding-inline: 8px;
  }
  .inline-tool {
    inline-size: 34px;
    block-size: 34px;
  }
}
.job-section-empty {
  margin: 0;
  padding: 6px 8px;
  border-radius: 6px;
  background: var(--desk);
  color: var(--quiet);
  font-size: var(--font-size-body);
  line-height: var(--line-height-body);
}
.job-profile-items {
  display: grid;
  gap: 8px;
}
.job-profile-item {
  min-inline-size: 0;
}
.job-profile-item + .job-profile-item {
  padding-block-start: 8px;
  border-block-start: 1px solid var(--soft-rule);
}
.job-item-title {
  padding-block: 4px;
  color: var(--candidate-blue);
  font-size: var(--font-size-meta);
  font-weight: var(--font-weight-semibold);
}

.job-round-contacts {
  margin-block-start: 8px;
  padding-inline-start: 10px;
  border-inline-start: 1px solid var(--rule);
}
.job-round-contacts h6 {
  margin: 0 0 4px;
  color: var(--quiet);
  font-size: var(--font-size-meta);
}
.job-round-contacts-heading {
  margin-block-end: 5px;
}
</style>
