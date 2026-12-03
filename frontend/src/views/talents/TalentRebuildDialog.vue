<script setup lang="ts">
import { nextTick, onBeforeUnmount, onMounted, ref, useId } from 'vue'
import { ResumeApiError } from '../../api/resumes'
import { talentApi, talentErrorMessage, type TalentSummary } from '../../api/talents'

const props = defineProps<{ row: TalentSummary }>()
const emit = defineEmits<{ close: [refresh: boolean]; submitted: [] }>()
const headingId = useId()
const descriptionId = useId()
const dialog = ref<HTMLDialogElement>()
const alert = ref<HTMLElement>()
const reason = ref('')
const busy = ref(false)
const conflict = ref(false)
const error = ref('')
let request: AbortController | undefined

onMounted(() => dialog.value?.showModal())
onBeforeUnmount(() => {
  request?.abort()
  dialog.value?.close()
})

function close() {
  if (!busy.value) emit('close', conflict.value)
}

async function submit() {
  const explanation = reason.value.trim()
  if (!explanation || busy.value || conflict.value) return
  const controller = new AbortController()
  request = controller
  busy.value = true
  error.value = ''
  try {
    await talentApi.rebuild(props.row.id, {
      expectedTalentVersion: props.row.version,
      expectedProfileVersion: props.row.profileVersion ?? 0,
      reason: explanation,
    }, controller.signal)
    if (!controller.signal.aborted) emit('submitted')
  } catch (cause) {
    if (controller.signal.aborted) return
    conflict.value = cause instanceof ResumeApiError && cause.status === 409
    error.value = talentErrorMessage(cause, '重建请求失败，请稍后重试。')
    await nextTick()
    alert.value?.focus()
  } finally {
    busy.value = false
  }
}
</script>

<template>
  <dialog ref="dialog" class="talent-rebuild-dialog" :aria-labelledby="headingId" :aria-describedby="descriptionId"
    @cancel.prevent="close" @click.self="close">
    <form class="rebuild-prompt" @submit.prevent="submit">
      <header>
        <h2 :id="headingId" class="type-title">重新生成画像</h2>
        <p :id="descriptionId">为「{{ row.name || '该人才' }}」提交画像重建请求。</p>
      </header>
      <label class="form-field"><span>重建原因</span>
        <textarea v-model="reason" autofocus required maxlength="1000" rows="3" :disabled="busy || conflict" />
      </label>
      <p v-if="error" ref="alert" class="inline-error" role="alert" tabindex="-1">{{ error }}</p>
      <footer>
        <button type="button" class="register-button" :disabled="busy" @click="close">取消</button>
        <button type="submit" class="register-button primary" :disabled="!reason.trim() || busy || conflict">
          {{ busy ? '正在提交…' : '确认重新生成' }}
        </button>
      </footer>
    </form>
  </dialog>
</template>

<style scoped>
.talent-rebuild-dialog {
  width: min(26rem, calc(100% - 24px)); max-height: calc(100dvh - 24px); padding: 0;
  border: 1px solid var(--rule); border-radius: 9px; background: var(--paper); color: var(--ink);
  box-shadow: 0 12px 38px #173e3136;
}
.talent-rebuild-dialog::backdrop { background: #19342b47; }
.rebuild-prompt { display: grid; gap: 12px; padding: 16px; }
.rebuild-prompt h2, .rebuild-prompt p { margin: 0; overflow-wrap: anywhere; }
.rebuild-prompt header p { margin-block-start: 4px; color: var(--quiet); }
.rebuild-prompt textarea { resize: vertical; }
.rebuild-prompt footer { display: flex; flex-wrap: wrap; gap: 7px; justify-content: end; }
</style>
