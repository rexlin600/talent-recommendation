<script setup lang="ts">
import ProfileAction from '../../components/management/ProfileAction.vue'
import { computed, nextTick, onBeforeUnmount, ref, watch } from 'vue'
import { ApiError } from '../../api/client'
import {
  talentApi,
  talentErrorMessage,
  talentJobSearchLabel,
  talentJobSearchLabels,
  talentStateLabel,
  type TalentDetail,
  type UpdateTalentDirectory,
} from '../../api/talents'

const props = defineProps<{ detail: TalentDetail; locked?: boolean }>()
const emit = defineEmits<{ saved: [detail: TalentDetail]; reload: []; editing: [open: boolean] }>()
type DirectoryValues = { state: number; jobSearchStatus: number; doNotContact: number }
type DirectoryEdit = { id: string; version: number; original: DirectoryValues; draft: DirectoryValues }
const edit = ref<DirectoryEdit>()
const notice = ref('')
const error = ref('')
const pending = ref(false)
const conflict = ref(false)
const editButton = ref<InstanceType<typeof ProfileAction>>()
const cancelButton = ref<HTMLButtonElement>()
let request: AbortController | undefined
const canEdit = computed(() => [1, 2].includes(props.detail.state) && !props.locked)
const rows = computed(
  () =>
    [
      {
        key: 'state',
        label: '档案状态',
        value: talentStateLabel(props.detail.state),
        options: [
          [1, '正常'],
          [2, '停用'],
        ] as const,
      },
      {
        key: 'jobSearchStatus',
        label: '求职状态',
        value: talentJobSearchLabel(props.detail.jobSearchStatus),
        options: talentJobSearchLabels.map((label, index): [number, string] => [index, label]),
      },
      {
        key: 'doNotContact',
        label: '禁止联系',
        value: props.detail.doNotContact ? '是' : '否',
        options: [
          [0, '否'],
          [1, '是'],
        ] as const,
      },
    ] as const,
)
const payload = computed<UpdateTalentDirectory | undefined>(() => {
  if (!edit.value) return
  const { draft, original, version } = edit.value
  const state = draft.state === original.state ? undefined : (draft.state as 1 | 2)
  const jobSearchStatus =
    draft.jobSearchStatus === original.jobSearchStatus ? undefined : (draft.jobSearchStatus as 0 | 1 | 2 | 3)
  const doNotContact = draft.doNotContact === original.doNotContact ? undefined : Boolean(draft.doNotContact)
  if (state === undefined && jobSearchStatus === undefined && doNotContact === undefined) return
  return { expectedVersion: version, reason: '人工修订', state, jobSearchStatus, doNotContact }
})
const sourceLabels = ['未登记', '候选人表达', '人工确认', '系统推断']
const consentLabels = ['未知', '已同意', '已撤回']
function dateText(value?: string | null) {
  return value?.slice(0, 10) || '未登记'
}
function start() {
  if (!canEdit.value || edit.value || pending.value) return
  const { id, version, state, jobSearchStatus, doNotContact } = props.detail
  const original = {
    state,
    jobSearchStatus: jobSearchStatus ?? 0,
    doNotContact: Number(Boolean(doNotContact)),
  }
  edit.value = { id, version, original, draft: { ...original } }
  notice.value = ''
  void nextTick(() => cancelButton.value?.focus({ preventScroll: true }))
}
function reset(restoreFocus = true) {
  edit.value = undefined
  error.value = ''
  conflict.value = false
  if (restoreFocus) void nextTick(() => editButton.value?.$el.focus({ preventScroll: true }))
}
function cancelOnEscape(event: KeyboardEvent) {
  if (!edit.value) return
  event.preventDefault()
  event.stopPropagation()
  if (!pending.value) reset()
}
watch(
  () => Boolean(edit.value),
  open => emit('editing', open),
)
watch(
  () => props.detail.id,
  () => {
    request?.abort()
    reset(false)
    pending.value = false
    notice.value = ''
  },
)
onBeforeUnmount(() => {
  request?.abort()
  emit('editing', false)
})
async function save() {
  const active = edit.value
  const changes = payload.value
  if (!active || !changes || pending.value || conflict.value || !canEdit.value) return
  request = new AbortController()
  const signal = request.signal
  pending.value = true
  error.value = ''
  try {
    const updated = await talentApi.updateDirectory(active.id, changes, signal)
    if (signal.aborted) return
    reset()
    notice.value = '已保存。'
    emit('saved', updated)
  } catch (cause) {
    if (signal.aborted) return
    conflict.value = cause instanceof ApiError && cause.status === 409
    error.value = talentErrorMessage(cause, '保存失败，请重试。')
  } finally {
    if (!signal.aborted) pending.value = false
  }
}

function discardAndReload() {
  reset()
  emit('reload')
}
</script>

<template>
  <section class="detail-section talent-directory-facts" aria-label="人才管理字段">
    <form @submit.prevent="save" @keydown.esc="cancelOnEscape">
      <header class="detail-section-heading directory-heading">
        <h3>档案管理</h3>
        <div v-if="edit" class="directory-field-actions">
          <button
            ref="cancelButton"
            class="register-button"
            type="button"
            :disabled="pending"
            @click="reset()"
          >
            取消
          </button>
          <button
            type="submit"
            class="register-button primary"
            :disabled="!payload || pending || conflict || !canEdit"
          >
            {{ pending ? '保存中…' : '保存' }}
          </button>
        </div>
        <ProfileAction v-else-if="canEdit" ref="editButton" label="编辑人才管理字段" @click="start" />
      </header>
      <dl>
        <div v-for="row in rows" :key="row.key" class="directory-field" :class="{ editing: edit }">
          <dt>{{ row.label }}</dt>
          <dd>
            <select v-if="edit" v-model="edit.draft[row.key]" :aria-label="row.label" :disabled="pending">
              <option v-for="[value, label] in row.options" :key="value" :value="value">{{ label }}</option>
            </select>
            <template v-else>{{ row.value }}</template>
          </dd>
        </div>
        <div v-if="detail.jobSearchStatusSource || detail.jobSearchStatusAt" class="directory-field">
          <dt>求职状态来源</dt>
          <dd>
            {{ sourceLabels[detail.jobSearchStatusSource ?? 0] }} · {{ dateText(detail.jobSearchStatusAt) }}
          </dd>
        </div>
        <div class="directory-field">
          <dt>联系授权</dt>
          <dd>
            {{ consentLabels[detail.contactConsentStatus ?? 0]
            }}<template v-if="detail.contactConsentAt"> · {{ dateText(detail.contactConsentAt) }}</template>
          </dd>
        </div>
        <div v-if="detail.retentionUntil" class="directory-field">
          <dt>资料保留至</dt>
          <dd>{{ dateText(detail.retentionUntil) }}</dd>
        </div>
        <div v-if="detail.lastActiveAt" class="directory-field">
          <dt>最近活动</dt>
          <dd>{{ dateText(detail.lastActiveAt) }}</dd>
        </div>
        <div class="directory-field">
          <dt>档案建立</dt>
          <dd>{{ dateText(detail.createdAt) }}</dd>
        </div>
      </dl>
      <div v-if="edit" class="directory-field-feedback">
        <p v-if="payload?.state === 2 || payload?.doNotContact" class="secondary">
          停用或设为禁止联系的档案会从推荐中排除。
        </p>
        <p v-if="payload?.doNotContact !== undefined" class="secondary">联系授权独立记录。</p>
        <p v-if="error" class="inline-error" role="alert">
          {{ error }}
          <button v-if="conflict" class="text-button" type="button" @click="discardAndReload()">
            放弃本次修改并刷新
          </button>
        </p>
      </div>
    </form>
    <p v-if="notice" role="status" class="secondary">{{ notice }}</p>
  </section>
</template>

<style scoped>
.talent-directory-facts {
  padding: 8px 10px;
}
.talent-directory-facts h3 {
  margin: 0;
}
.directory-heading {
  min-block-size: var(--control-height);
  align-items: center;
  margin-block-end: 6px;
}
.talent-directory-facts dl {
  display: grid;
  grid-template-columns: repeat(auto-fit, minmax(min(100%, 200px), 1fr));
  gap: 6px 12px;
  margin: 0;
}
.directory-field {
  min-width: 0;
  display: grid;
  grid-template-columns: auto minmax(0, 1fr);
  align-items: baseline;
  gap: 9px;
}
.directory-field dt {
  color: var(--quiet);
  font-size: var(--font-size-meta);
}
.directory-field dd {
  min-width: 0;
  margin: 0;
  font-weight: var(--font-weight-medium);
  overflow-wrap: anywhere;
}
.directory-field.editing {
  grid-template-columns: minmax(0, 1fr);
  gap: 4px;
  margin-block-end: 6px;
}
.directory-field select {
  inline-size: 100%;
}
.directory-field-feedback {
  display: grid;
  gap: 5px;
}
.directory-field-feedback:not(:empty) {
  margin-block-start: 6px;
}
.directory-field-feedback p {
  margin: 0;
}
.directory-field-actions {
  display: flex;
  gap: 4px 8px;
}
</style>
