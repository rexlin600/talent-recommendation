<script setup lang="ts">
import { onBeforeUnmount, onMounted, ref } from 'vue'
import { ResumeApiError, type ResumeDetail, type ResumeProfile } from '../../api/resumes'
import { talentApi, talentErrorMessage, type TalentDetail } from '../../api/talents'
import ResumeProfileEditor, { resumeProfileIssue } from '../resumes/ResumeProfileEditor.vue'

const props = defineProps<{ detail: TalentDetail; source: ResumeDetail; section: keyof ResumeProfile }>()
const emit = defineEmits<{ saved: [source: ResumeDetail]; cancel: []; reload: [] }>()
const form = ref<ResumeProfile>(JSON.parse(JSON.stringify(props.source.profile ?? {})))
const ownerVersion = props.detail.version
const revision = props.source.revision
const ownerId = props.detail.id
const resumeId = props.source.id
const reason = ref('')
const editor = ref<HTMLFormElement>()
onMounted(() => editor.value?.querySelector<HTMLElement>('input:not([disabled]), select:not([disabled]), textarea:not([disabled])')?.focus({ preventScroll: true }))
const pending = ref(false)
const conflict = ref(false)
const error = ref('')
let controller: AbortController | undefined
onBeforeUnmount(() => controller?.abort())

async function submit() {
  if (pending.value || conflict.value) return
  const issue = resumeProfileIssue(form.value)
  if (issue) { error.value = issue; return }
  if (!reason.value.trim()) { error.value = '请填写修改说明。'; return }
  const request = new AbortController()
  controller = request
  pending.value = true; error.value = ''
  try {
    const result = await talentApi.updatePrimaryResume(ownerId, resumeId, {
      expectedTalentVersion: ownerVersion, expectedRevision: revision,
      reason: reason.value.trim(), profile: form.value,
    }, request.signal)
    if (!request.signal.aborted) emit('saved', result)
  } catch (cause) {
    if (request.signal.aborted) return
    conflict.value = cause instanceof ResumeApiError && cause.status === 409
    error.value = talentErrorMessage(cause, '保存主简历失败，请重试。')
  } finally {
    if (!request.signal.aborted) pending.value = false
  }
}
</script>

<template>
  <form ref="editor" class="talent-source-editor" :aria-busy="pending" @submit.prevent="submit" @keydown.esc.stop.prevent="!pending && emit('cancel')">
    <p class="secondary source-editor-note">保存到当前主简历，生成新修订；人才画像会据此更新。不会覆盖原件或已发布的历史画像。</p>
    <fieldset :disabled="pending">
      <ResumeProfileEditor v-model="form" inline :initial-group="section" :dictionary-labels="source.dictionaryLabels"
        :region-paths="source.dictionaryLabels?.regionPath" />
      <label class="source-editor-reason"><span>修改说明</span><textarea v-model.trim="reason" rows="2" required maxlength="1000" /></label>
    </fieldset>
    <p v-if="error" class="inline-error" role="alert">{{ error }}
      <button v-if="conflict" class="text-button" type="button" @click="emit('reload')">放弃本次修改并刷新</button>
    </p>
    <footer class="source-editor-actions">
      <button type="button" class="register-button" :disabled="pending" @click="emit('cancel')">取消</button>
      <button type="submit" class="register-button primary" :disabled="pending || conflict">{{ pending ? '保存中…' : '保存修改' }}</button>
    </footer>
  </form>
</template>

<style scoped>
.talent-source-editor { min-inline-size: 0; padding: 10px; border: 1px solid var(--rule); border-radius: 6px; background: var(--desk); }
.talent-source-editor fieldset { border: 0; padding: 0; margin: 0; min-inline-size: 0; }
.source-editor-note { margin: 0 0 8px; }
.source-editor-reason { display: grid; gap: 4px; margin-block-start: 8px; }
.source-editor-reason textarea { width: 100%; }
.source-editor-actions { display: flex; justify-content: flex-end; flex-wrap: wrap; gap: 6px; margin-block-start: 8px; }
</style>
