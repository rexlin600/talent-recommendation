<script setup lang="ts">
import { computed, nextTick, onBeforeUnmount, ref, useId, watch } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { Location, OfficeBuilding, Reading, Refresh, User } from '@element-plus/icons-vue'
import { ResumeApiError } from '../../api/resumes'
import { talentApi, talentErrorMessage, talentJobSearchLabel, talentProfileStatus, talentStateLabel, type TalentDetail, type TalentPortrait } from '../../api/talents'
import RecordDrawer from '../../components/management/RecordDrawer.vue'
import RecordStatus from '../../components/management/RecordStatus.vue'
import { resumeEducationLabel, resumeLocationLabel } from '../resumes/resumePresentation'
import { dateLabel } from '../../domain/recruitment'
import TalentArchiveFacts from './TalentArchiveFacts.vue'
import PortraitReader from './PortraitReader.vue'
import PortraitJobFit from './PortraitJobFit.vue'
import PortraitSourceRegister from './PortraitSourceRegister.vue'
import PortraitChart from './PortraitChart.vue'

const props = defineProps<{ id: string }>()
const emit = defineEmits<{ close: []; changed: [] }>()
const detail = ref<TalentDetail>()
const portrait = ref<TalentPortrait>()
const error = ref('')
const profileError = ref('')
const missing = ref(false)
const refresh = ref(0)
const route = useRoute()
const router = useRouter()
const panelId = useId()
type Tab = 'portrait' | 'sources'
const tab = computed<Tab>(() => route.query.tab === 'sources' ? 'sources' : 'portrait')
const dossier = ref<HTMLElement>()
const scrollPositions = { portrait: 0, sources: 0 }
function chooseTab(value: Tab) {
  if (value === tab.value) return
  const query = { ...route.query }
  if (value === 'sources') query.tab = value
  else delete query.tab
  void router.replace({ name: 'talents', query })
}
watch(tab, async (next, previous) => {
  const scroller = dossier.value?.closest('.drawer-body')
  if (scroller) scrollPositions[previous] = scroller.scrollTop
  await nextTick()
  if (scroller && tab.value === next) scroller.scrollTop = scrollPositions[next]
})
const editing = ref(false)
const reason = ref('')
const reasonInput = ref<HTMLTextAreaElement>()
const actionError = ref('')
const notice = ref('')
const conflict = ref(false)
const busy = ref(false)
let mutation: AbortController | undefined
const degree = computed(() => detail.value && (detail.value.degree || resumeEducationLabel(detail.value.educationLevel)))
const location = computed(() => detail.value && resumeLocationLabel(detail.value.currentLocation))
const canRebuild = computed(() => detail.value?.state === 1 && portrait.value?.primaryResumeId && [2, 4, 6].includes(portrait.value.state))
watch(() => props.id, () => {
  mutation?.abort(); busy.value = false; editing.value = false; reason.value = ''; conflict.value = false
  actionError.value = ''; notice.value = ''; scrollPositions.portrait = 0; scrollPositions.sources = 0
})
watch([() => props.id, refresh], async ([id], _, cleanup) => {
  const request = new AbortController()
  cleanup(() => request.abort())
  detail.value = undefined; portrait.value = undefined; error.value = ''; profileError.value = ''; missing.value = false
  await Promise.all([
    talentApi.detail(id, request.signal).then(data => { if (!request.signal.aborted) detail.value = data }).catch(cause => {
      if (request.signal.aborted) return
      missing.value = cause instanceof ResumeApiError && cause.status === 404
      if (!missing.value) error.value = talentErrorMessage(cause, '无法读取这份人才档案，请重新加载。')
    }),
    talentApi.profile(id, request.signal).then(data => { if (!request.signal.aborted) portrait.value = data }).catch(cause => {
      if (!request.signal.aborted) profileError.value = talentErrorMessage(cause, '无法读取画像，请重新加载。')
    }),
  ])
}, { immediate: true })
onBeforeUnmount(() => mutation?.abort())
function reload() { conflict.value = false; actionError.value = ''; refresh.value++ }
async function openRebuild() {
  editing.value = true; actionError.value = ''; notice.value = ''
  await nextTick(); reasonInput.value?.focus()
}
async function rebuild() {
  if (!portrait.value || !reason.value.trim() || busy.value || conflict.value) return
  const id = props.id
  const request = new AbortController(); mutation = request
  busy.value = true; actionError.value = ''
  try {
    const result = await talentApi.rebuild(id, {
      expectedTalentVersion: portrait.value.talentVersion, expectedProfileVersion: portrait.value.profileVersion, reason: reason.value.trim(),
    }, request.signal)
    if (request.signal.aborted || props.id !== id) return
    portrait.value = result; editing.value = false; reason.value = ''; notice.value = '重建请求已登记。'; emit('changed')
  } catch (cause) {
    if (request.signal.aborted) return
    conflict.value = cause instanceof ResumeApiError && cause.status === 409
    actionError.value = talentErrorMessage(cause, '重建请求失败，请稍后重试。')
  } finally { if (mutation === request) busy.value = false }
}
</script>

<template>
  <RecordDrawer open wide class="talent-dossier" title="人才档案" :subtitle="'人才 #' + id" @close="emit('close')">
    <template #heading-actions><button class="register-button icon-button" type="button" aria-label="刷新人才画像" title="刷新人才画像" :disabled="busy" @click="reload"><Refresh /></button></template>
    <template v-if="detail" #tabs>
      <button type="button" :aria-pressed="tab === 'portrait'" :aria-controls="panelId + '-portrait'" @click="chooseTab('portrait')">人才画像</button>
      <button type="button" :aria-pressed="tab === 'sources'" :aria-controls="panelId + '-sources'" @click="chooseTab('sources')">来源与证据</button>
    </template>
    <div v-if="detail" ref="dossier" class="dossier-body">
      <section class="identity-band">
        <div class="initial" aria-hidden="true">{{ detail.name?.slice(-2) || '人' }}</div>
        <div class="identity-main">
          <div class="name-line"><h3>{{ detail.name || '姓名未披露' }}</h3><RecordStatus :status="talentStateLabel(detail.state)" /></div>
          <div v-if="detail.position || detail.company" class="employment"><OfficeBuilding aria-hidden="true" /><strong v-if="detail.position">{{ detail.position }}</strong><span v-if="detail.company">{{ detail.company }}</span></div>
          <div v-if="location || degree || detail.school || detail.workStartYear || detail.jobSearchStatus" class="identity-meta">
            <span v-if="location"><Location aria-hidden="true" />{{ location }}</span>
            <span v-if="degree || detail.school"><Reading aria-hidden="true" />{{ [degree, detail.school].filter(Boolean).join(' · ') }}</span>
            <span v-if="detail.workStartYear">{{ detail.workStartYear }} 年入行</span>
            <span v-if="detail.jobSearchStatus">{{ talentJobSearchLabel(detail.jobSearchStatus) }}</span>
          </div>
        </div>
        <div class="publication">
          <RecordStatus v-bind="talentProfileStatus(portrait?.state ?? detail.profileState)" />
          <span v-if="portrait?.profileVersion || detail.profileVersion">画像第 {{ portrait?.profileVersion || detail.profileVersion }} 版</span>
          <span v-else>尚无发布版本</span>
          <span v-if="portrait?.state === 2 && portrait.generatedAt">发布于 {{ dateLabel(portrait.generatedAt) }}</span>
        </div>
      </section>

      <div :id="panelId + '-' + tab" class="dossier-panel">
        <template v-if="tab === 'portrait' && portrait?.state !== 2">
          <p v-if="profileError" class="inline-error" role="alert">{{ profileError }} <button type="button" class="text-button" @click="reload">重新加载</button></p>
          <p v-else-if="!portrait" class="empty-message" role="status">正在读取画像…</p>
          <section v-else class="empty-state"><User aria-hidden="true" /><h3>{{ talentProfileStatus(portrait.state).status }}</h3><p>{{ portrait.message }}</p></section>
          <details class="archive-summary"><summary>查看人才档案资料</summary>
            <TalentArchiveFacts section="education" :detail="detail" /><TalentArchiveFacts section="position_function" :detail="detail" />
            <TalentArchiveFacts section="intent" :detail="detail" />
          </details>
        </template>
        <KeepAlive>
          <PortraitReader v-if="tab === 'portrait' && portrait?.state === 2" :key="id + '-' + portrait.profileVersion" :portrait="portrait" :detail="detail">
            <template #job-fit><PortraitJobFit :talent-id="id" :profile-version="portrait.profileVersion" @refresh="reload" /></template>
          </PortraitReader>
        </KeepAlive>
        <KeepAlive>
          <PortraitSourceRegister v-if="tab === 'sources'" :key="id" :detail="detail" :portrait="portrait" :profile-error="profileError" @retry="reload">
            <template #coverage><PortraitChart v-if="portrait?.state === 2 && portrait.dimensions?.length" :dimensions="portrait.dimensions" /></template>
          </PortraitSourceRegister>
        </KeepAlive>
      </div>
    </div>
    <p v-else-if="missing" class="empty-message" role="status">人才档案不存在或已无法访问。</p>
    <p v-else-if="error" class="inline-error" role="alert">{{ error }} <button type="button" class="text-button" @click="reload">重新加载</button></p>
    <p v-else class="empty-message" role="status">正在读取人才档案…</p>

    <template v-if="detail && (canRebuild || editing || notice)" #footer>
      <form v-if="editing" class="rebuild-form" @submit.prevent="rebuild">
        <label>重建原因<textarea ref="reasonInput" v-model="reason" maxlength="1000" rows="2" required placeholder="说明需要重新生成画像的原因"></textarea></label>
        <p v-if="actionError" class="inline-error" role="alert">{{ actionError }} <button v-if="conflict" type="button" class="text-button" @click="reload">刷新档案</button></p>
        <div><button type="button" class="register-button" :disabled="busy" @click="editing = false">取消</button>
          <button class="register-button primary" type="submit" :disabled="!canRebuild || !reason.trim() || busy || conflict">{{ busy ? '正在提交…' : '确认重新生成' }}</button></div>
      </form>
      <template v-else><span v-if="notice" class="action-notice" role="status">{{ notice }}</span>
        <button v-if="canRebuild" type="button" class="register-button" @click="openRebuild"><Refresh aria-hidden="true" />重新生成画像</button></template>
    </template>
  </RecordDrawer>
</template>

<style scoped>
.dossier-body { display: grid; gap: 10px; padding: 4px 0; }
.identity-band { display: flex; align-items: center; gap: 13px; min-width: 0; padding: 14px 16px; border: 1px solid #c6dbd5; border-radius: 8px; background: linear-gradient(110deg, #e5f2ee 0%, #f4f9f7 60%, #f9fcfa 100%); }
.initial { display: grid; place-items: center; flex: none; width: 49px; height: 49px; border: 1px solid #9cbfb4; border-radius: 50%; background: #d4e9e0; color: var(--candidate-teal); font-size: var(--font-size-emphasis); font-weight: var(--font-weight-bold); }
.identity-main { min-width: 0; flex: 1; display: grid; gap: 4px; overflow-wrap: anywhere; }
.name-line, .employment, .identity-meta, .identity-meta span { display: flex; align-items: center; flex-wrap: wrap; gap: 4px 8px; }
.name-line h3 { margin: 0; color: var(--candidate-blue); font-size: var(--font-size-emphasis); }
.employment { color: var(--candidate-teal); }
.identity-meta { color: var(--quiet); font-size: var(--font-size-meta); gap: 5px 12px; }
.identity-meta span { gap: 4px; }
.employment svg, .identity-meta svg { width: 13px; height: 13px; flex: none; }
.publication { display: grid; justify-items: end; gap: 4px; color: var(--quiet); font-size: var(--font-size-caption); }
.archive-summary { margin: 10px 0; padding: 9px 13px; border: 1px solid var(--rule); background: var(--paper); border-radius: 7px; }
.archive-summary summary { cursor: pointer; color: var(--accent); padding: 4px 0; }
.archive-summary[open] summary { margin-bottom: 10px; }
.dossier-panel { min-width: 0; }
.empty-state h3 { margin: 0 0 4px; }
.empty-state { padding: 13px; border: 1px solid var(--rule); background: var(--paper); border-radius: 7px; }
.empty-message, .empty-state p { color: var(--quiet); }
.empty-state svg { width: 24px; color: var(--candidate-teal); }
.rebuild-form { display: grid; gap: 5px; width: 100%; }
.rebuild-form label { display: grid; gap: 4px; }
.rebuild-form textarea { border: 1px solid var(--control-border); border-radius: 4px; padding: 4px 6px; font: inherit; }
.rebuild-form > div { display: flex; gap: 6px; justify-content: end; }
@container (max-width: 500px) {
  .identity-band { padding: 10px; gap: 8px; }
  .initial { width: 36px; height: 36px; }
}
</style>
