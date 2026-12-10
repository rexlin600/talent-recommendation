<script setup lang="ts">
import { computed, onBeforeUnmount, ref, watch } from 'vue'
import { ResumeApiError } from '../../api/resumes'
import { talentApi, talentErrorMessage, talentStateLabel, talentJobSearchLabels, type TalentDetail, type UpdateTalentDirectory } from '../../api/talents'

const props = defineProps<{ detail: TalentDetail; locked?: boolean }>()
const emit = defineEmits<{ saved: [detail: TalentDetail]; reload: []; editing: [open: boolean] }>()
type Editable = 'state' | 'jobSearchStatus' | 'doNotContact'
const current = ref<Editable>()
const draft = ref<number>()
const reason = ref('')
const notice = ref('')
const error = ref('')
const pending = ref(false)
const conflict = ref(false)
let request: AbortController | undefined
let capturedVersion = 0
let capturedId = ''
const canEdit = computed(() => [1, 2].includes(props.detail.state) && !props.locked)
const rows = computed(() => [
  { key: 'state', label: '档案状态', value: talentStateLabel(props.detail.state),
    options: [[1, '正常'], [2, '停用']] as [number, string][], selected: props.detail.state },
  { key: 'jobSearchStatus', label: '求职状态', value: talentJobSearchLabels[props.detail.jobSearchStatus ?? 0],
    options: talentJobSearchLabels.map((label, index): [number, string] => [index, label]), selected: props.detail.jobSearchStatus ?? 0 },
  { key: 'doNotContact', label: '禁止联系', value: props.detail.doNotContact ? '是' : '否',
    options: [[0, '否'], [1, '是']] as [number, string][], selected: Number(Boolean(props.detail.doNotContact)) },
] as const)
const sourceLabels = ['未登记', '候选人表达', '人工确认', '系统推断']
const consentLabels = ['未知', '已同意', '已撤回']
function dateText(value?: string | null) { return value?.slice(0, 10) || '未登记' }
function start(key: Editable, value: number) {
  if (!canEdit.value || pending.value) return
  capturedId = props.detail.id; capturedVersion = props.detail.version
  current.value = key; draft.value = value; notice.value = ''; reason.value = ''; error.value = ''; conflict.value = false
}
function reset() { current.value = undefined; error.value = ''; conflict.value = false }
watch(current, field => emit('editing', Boolean(field)))
watch(() => props.detail.id, () => { request?.abort(); reset(); pending.value = false; notice.value = '' })
onBeforeUnmount(() => { request?.abort(); emit('editing', false) })
async function save() {
  if (!current.value || draft.value == null || !reason.value.trim() || pending.value || conflict.value || !canEdit.value) return
  const payload = { expectedVersion: capturedVersion, reason: reason.value.trim() } as UpdateTalentDirectory
  if (current.value === 'state') payload.state = draft.value === 1 ? 1 : 2
  if (current.value === 'doNotContact') payload.doNotContact = Boolean(draft.value)
  if (current.value === 'jobSearchStatus') payload.jobSearchStatus = draft.value as 0 | 1 | 2 | 3
  request = new AbortController()
  const signal = request.signal
  pending.value = true; error.value = ''
  try {
    const updated = await talentApi.updateDirectory(capturedId, payload, signal)
    if (!signal.aborted) { reset(); notice.value = '已保存。'; emit('saved', updated) }
  } catch (cause) {
    if (signal.aborted) return
    conflict.value = cause instanceof ResumeApiError && cause.status === 409
    error.value = talentErrorMessage(cause, '保存失败，请重试。')
  } finally {
    if (!signal.aborted) pending.value = false
  }
}
</script>

<template>
  <section class="detail-section talent-directory-facts" aria-label="人才管理字段">
    <h3>人才管理字段</h3>
    <dl>
      <div v-for="row in rows" :key="row.key" class="directory-field">
        <dt>{{ row.label }}</dt>
        <dd>
          <form v-if="current === row.key" class="directory-field-editor" @submit.prevent="save" @keydown.esc.stop.prevent="!pending && reset()">
            <select v-model="draft" :aria-label="row.label" :disabled="pending">
              <option v-for="[value, label] in row.options" :key="value" :value="value">{{ label }}</option>
            </select>
            <label>修改说明<input v-model.trim="reason" required maxlength="1000" :disabled="pending" /></label>
            <p v-if="row.key === 'doNotContact'" class="secondary">禁止联系的人才不会进入推荐。解除不会改变已记录的联系授权。</p>
            <p v-if="row.key === 'state'" class="secondary">停用后，该档案不参与推荐。归档或合并不是此字段的编辑操作。</p>
            <p v-if="error" class="inline-error" role="alert">{{ error }}
              <button v-if="conflict" class="text-button" type="button" @click="reset(); emit('reload')">放弃本次修改并刷新</button>
            </p>
            <div class="directory-field-actions">
              <button class="text-button" type="button" :disabled="pending" @click="reset">取消</button>
              <button type="submit" class="register-button primary" :disabled="pending || conflict || !canEdit">{{ pending ? '保存中…' : '保存' }}</button>
            </div>
          </form>
          <template v-else>{{ row.value }}
            <button v-if="canEdit" class="text-button" type="button" :disabled="Boolean(current)" :aria-label="'编辑' + row.label" @click="start(row.key, row.selected)">编辑</button>
          </template>
        </dd>
      </div>
      <div class="directory-field"><dt>求职状态来源</dt><dd>{{ sourceLabels[detail.jobSearchStatusSource ?? 0] }} · {{ dateText(detail.jobSearchStatusAt) }}</dd></div>
      <div class="directory-field"><dt>联系授权</dt><dd>{{ consentLabels[detail.contactConsentStatus ?? 0] }} · {{ dateText(detail.contactConsentAt) }}</dd></div>
      <div class="directory-field"><dt>资料保留至</dt><dd>{{ dateText(detail.retentionUntil) }}</dd></div>
      <div class="directory-field"><dt>最近活动</dt><dd>{{ dateText(detail.lastActiveAt) }}</dd></div>
      <div class="directory-field"><dt>档案建立</dt><dd>{{ dateText(detail.createdAt) }}</dd></div>
    </dl>
    <p v-if="notice" role="status" class="secondary">{{ notice }}</p>
  </section>
</template>

<style scoped>
.talent-directory-facts { padding: 8px 10px; }
.talent-directory-facts h3 { margin: 0 0 6px; }
.talent-directory-facts dl { display: grid; grid-template-columns: repeat(auto-fit, minmax(min(100%, 200px), 1fr)); gap: 0 12px; margin: 0; }
.directory-field {
  min-width: 0; display: grid; grid-template-columns: min(42%, 86px) minmax(0, 1fr);
  align-items: baseline; gap: 8px; border-block-end: 1px solid var(--soft-rule);
}
.directory-field:has(form) { grid-column: 1 / -1; }
.directory-field dt { padding: 5px 7px; align-self: stretch; background: var(--desk); color: var(--quiet); font-size: var(--font-size-meta); }
.directory-field dd { min-width: 0; margin: 0; padding-block: 4px; overflow-wrap: anywhere; }
.directory-field dd > .text-button { margin-inline-start: 4px; }
.directory-field-editor { display: grid; gap: 5px; }
.directory-field-editor input { width: 100%; }
.directory-field-editor p { margin: 0; }
.directory-field-actions { display: flex; gap: 4px 8px; }
</style>
