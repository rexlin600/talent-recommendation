<script setup lang="ts">
import { reactive, ref, watch } from 'vue'
import { jobApi, jobError, newJobIntakeKey, type JobRecordFields } from '../../api/jobs'
import RecordDrawer from '../../components/management/RecordDrawer.vue'

const props = defineProps<{ replacing?: { id: string; editToken: number; profile: JobRecordFields; jdText: string } }>()
const emit = defineEmits<{ close: []; created: [id: string] }>()
const fieldValue = (key: string) => String(props.replacing?.profile[key] ?? '')
const fields = reactive({
  title: fieldValue('title'), companyName: fieldValue('companyName'), workCity: fieldValue('workCity'),
  jdText: props.replacing?.jdText ?? '', requirements: '', projectName: '', customerName: '',
})
const busy = ref(false)
const error = ref('')
let key = ''
watch(fields, () => { key = ''; error.value = '' }, { flush: 'sync' })

async function submit() {
  if (busy.value) return
  const title = fields.title.trim()
  const jdText = fields.jdText.trim()
  if (!title) {
    error.value = '请输入岗位名称。'
    return
  }
  if (props.replacing && !jdText) {
    error.value = '请输入补录的岗位描述。'
    return
  }
  if (Array.from(jdText).length > 100000) {
    error.value = '岗位描述最多 100000 个字符。'
    return
  }
  const lines = fields.requirements.split(/\r?\n/).map(line => line.trim()).filter(Boolean)
  if (lines.length > 200 || lines.some(line => Array.from(line).length > 192)) {
    error.value = '最多填写 200 项必要技能，每项不超过 192 个字符。'
    return
  }
  const requirements: JobRecordFields[] = lines
    .map(requirementName => ({ requirementName, requirementType: 1, evidenceOrigin: 2, isMustHave: true, weight: 1 }))
  busy.value = true
  error.value = ''
  try {
    key ||= newJobIntakeKey()
    const previousDuties = props.replacing?.profile.responsibilities
    const duties = previousDuties && previousDuties !== props.replacing?.jdText
      ? previousDuties : Array.from(jdText).length <= 16000 ? jdText || null : null
    const body = {
      requestKey: key,
      jdText: jdText || undefined,
      profile: {
        ...props.replacing?.profile,
        title,
        companyName: fields.companyName.trim() || null,
        workCity: fields.workCity.trim() || null,
        responsibilities: duties,
      },
    }
    const detail = props.replacing
      ? await jobApi.replaceSource(props.replacing.id, { ...body, editToken: props.replacing.editToken })
      : await jobApi.create({ ...body, details: {
        requirements,
        client: fields.projectName.trim() || fields.customerName.trim()
          ? [{ projectName: fields.projectName.trim() || null, customerName: fields.customerName.trim() || null }] : [],
      } })
    emit('created', detail.job.id)
  } catch (cause) {
    error.value = jobError(cause, '录入岗位失败，请重试。')
  } finally {
    busy.value = false
  }
}
</script>

<template>
  <RecordDrawer open :title="replacing ? '补录岗位来源' : '录入岗位'" @close="!busy && emit('close')">
    <form id="job-create" class="drawer-stack" :aria-busy="busy" @submit.prevent="submit">
      <fieldset class="form-fieldset" :disabled="busy">
        <section class="detail-section">
          <h3>岗位信息</h3>
          <div class="form-grid">
            <label class="form-field full-field"><span>岗位名称 *</span><input v-model="fields.title" maxlength="192" required></label>
            <label class="form-field"><span>用人单位</span><input v-model="fields.companyName" maxlength="192"></label>
            <label class="form-field"><span>工作城市</span><input v-model="fields.workCity" maxlength="128"></label>
            <label v-if="!replacing" class="form-field"><span>所属项目</span><input v-model="fields.projectName" maxlength="192"></label>
            <label v-if="!replacing" class="form-field"><span>客户</span><input v-model="fields.customerName" maxlength="192"></label>
            <label class="form-field full-field"><span>岗位描述</span><textarea v-model="fields.jdText" rows="6" maxlength="100000" :required="Boolean(replacing)" /></label>
            <label v-if="!replacing" class="form-field full-field"><span>必要技能</span><textarea v-model="fields.requirements" rows="3" placeholder="每行填写一项技能" /></label>
          </div>
        </section>
      </fieldset>
      <p v-if="error" class="register-warning" role="alert">{{ error }}</p>
    </form>
    <template #footer>
      <button type="button" class="register-button" :disabled="busy" @click="emit('close')">取消</button>
      <button type="submit" form="job-create" class="register-button primary" :disabled="busy">{{ busy ? '正在保存…' : replacing ? '提交新来源' : '创建岗位' }}</button>
    </template>
  </RecordDrawer>
</template>
