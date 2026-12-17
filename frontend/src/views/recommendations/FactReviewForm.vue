<script setup lang="ts">
import { computed, ref } from 'vue'
import { factReview, type Action, type Review, type ReviewPage } from '../../api/factReview'
import { apiErrorMessage } from '../../api/client'
import { newJobIntakeKey } from '../../api/jobs'
const props = defineProps<{ entry: Review; definitions: ReviewPage['definitions'] }>()
const emit = defineEmits<{ saved: [item: Review]; cancel: []; loading: [busy: boolean] }>()
const action = ref<Action['action']>(props.entry.state === 'pending' ? 'approve' : 'revoke')
const reason = ref('')
const choice = ref('')
const input = ref('')
const from = ref('')
const to = ref('')
const busy = ref(false)
const error = ref('')
const allowed = computed(() => props.definitions.filter(d => d.sections.includes(props.entry.section)))
const def = computed(() => allowed.value.find(d => d.part === choice.value))
let previous: string | undefined
let key = ''
async function submit() {
  const d = def.value
  if (busy.value || (action.value === 'approve' && !d)) return
  const data = {
    action: action.value,
    reason: reason.value.trim(),
    expectedVersion: props.entry.rowVersion,
    evidenceDigest: props.entry.evidenceDigest,
    value:
      d && action.value === 'approve'
        ? {
            code: d.code,
            version: d.version,
            part: d.part,
            unit: d.unit,
            valueCode: d.operator === 'in' ? input.value.trim() : null,
            valueNum: d.operator === 'range' ? Number(input.value) : null,
            valueDate: d.operator === 'on_or_after' ? input.value : null,
            validFrom: from.value || null,
            validTo: to.value || null,
          }
        : null,
  }
  const signature = JSON.stringify(data)
  if (signature !== previous) {
    key = newJobIntakeKey()
    previous = signature
  }
  busy.value = true
  emit('loading', true)
  error.value = ''
  try {
    emit('saved', await factReview.submit(props.entry.id, { ...data, requestId: key }))
  } catch (cause) {
    error.value = apiErrorMessage(cause, '审核未完成，请核对最新资料后重试。')
  } finally {
    busy.value = false
    emit('loading', false)
  }
}
</script>

<template>
  <form @submit.prevent="submit">
    <fieldset :disabled="busy">
      <label v-if="entry.state === 'pending'"
        >操作
        <select v-model="action">
          <option value="approve" :disabled="!entry.evidence">核准事实</option>
          <option value="reject">驳回</option>
        </select>
      </label>
      <template v-if="action === 'approve'">
        <label
          >事实属性
          <select v-model="choice" required @change="input = ''">
            <option value="" disabled>按原文选择已登记属性</option>
            <option v-for="d in allowed" :key="d.part" :value="d.part">{{ d.title }}</option>
          </select>
        </label>
        <label v-if="def?.part === 'accepted'"
          >本人意愿
          <select v-model="input" required>
            <option value="" disabled>请选择</option>
            <option value="true">接受</option>
            <option value="false">不接受</option>
          </select>
        </label>
        <label v-else-if="def?.operator === 'in'"
          >标准编码<input v-model.trim="input" maxlength="64" required
        /></label>
        <label v-if="def?.operator === 'range'"
          >原文数值（{{ def.unit === 'stores' ? '家' : '天/月' }}）
          <input
            v-model="input"
            type="number"
            required
            min="0"
            :max="def.part === 'max_days' ? 31 : undefined"
          />
        </label>
        <label v-if="def?.operator === 'on_or_after'"
          >证照到期日<input v-model="input" type="date" required
        /></label>
        <label>生效日（选填）<input v-model="from" type="date" /></label>
        <label>截止日（选填）<input v-model="to" type="date" :min="from" /></label>
      </template>
      <label>审核理由<input v-model.trim="reason" required minlength="2" maxlength="512" /></label>
      <p v-if="error" class="warning" role="alert">{{ error }}</p>
      <p v-else-if="action === 'approve'">
        请核对原文、属性和单位。核准后等待画像与索引发布，才会用于后续检索。
      </p>
      <p v-else-if="action === 'revoke'">撤回后该事实将停止参与推荐，并重新发布该人才的画像。</p>
      <footer>
        <button class="register-button" type="button" @click="emit('cancel')">取消</button>
        <button class="register-button primary" type="submit">
          {{
            busy
              ? '正在提交…'
              : action === 'approve'
                ? '确认核准'
                : action === 'reject'
                  ? '确认驳回'
                  : '确认撤回'
          }}
        </button>
      </footer>
    </fieldset>
  </form>
</template>

<style scoped>
fieldset {
  border: none;
  background: var(--desk);
  padding: 14px;
  display: grid;
  gap: 10px;
  grid-template-columns: repeat(auto-fit, minmax(min(100%, 12rem), 1fr));
  margin: 10px 0;
  min-width: 0;
}
label {
  display: grid;
  gap: 5px;
  min-width: 0;
}
label:last-of-type,
p,
footer {
  grid-column: 1 / -1;
  margin: 0;
}
input,
select {
  min-width: 0;
  padding: 7px;
  color: var(--ink);
  background: var(--paper);
  border: 1px solid var(--control-border);
}
footer {
  display: flex;
  justify-content: flex-end;
  gap: 8px;
}
.warning {
  color: var(--candidate-red);
}
</style>
