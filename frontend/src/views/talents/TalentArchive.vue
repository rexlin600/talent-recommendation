<script setup lang="ts">
import { computed, nextTick, onBeforeUnmount, ref, watch } from 'vue'
import { Document, Location, OfficeBuilding, Reading, Refresh, User } from '@element-plus/icons-vue'
import { ResumeApiError, resumeStatusLabels } from '../../api/resumes'
import { talentApi, talentErrorMessage, talentJobSearchLabel, talentProfileStatus, talentStateLabel, type TalentDetail, type TalentPortrait } from '../../api/talents'
import RecordDrawer from '../../components/management/RecordDrawer.vue'
import RecordStatus from '../../components/management/RecordStatus.vue'
import RecordTime from '../../components/management/RecordTime.vue'
import { resumeEducationLabel, resumeLocationLabel } from '../resumes/resumePresentation'
import { talentJobPeriod } from './talentPresentation'
import PortraitCapabilities from './PortraitCapabilities.vue'
import PortraitChart from './PortraitChart.vue'
import PortraitFindings from './PortraitFindings.vue'

const props = defineProps<{ id: string }>()
const emit = defineEmits<{ close: []; changed: [] }>()
const detail = ref<TalentDetail>()
const portrait = ref<TalentPortrait>()
const error = ref('')
const profileError = ref('')
const missing = ref(false)
const refresh = ref(0)
const tab = ref<'portrait' | 'archive'>('portrait')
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
  actionError.value = ''; notice.value = ''; tab.value = 'portrait'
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
      <button type="button" :aria-pressed="tab === 'portrait'" @click="tab = 'portrait'">人才画像</button>
      <button type="button" :aria-pressed="tab === 'archive'" @click="tab = 'archive'">档案与来源（{{ detail.sources.length }}）</button>
    </template>
    <div v-if="detail" class="dossier-body">
      <section class="identity-band">
        <div class="initial" aria-hidden="true">{{ detail.name?.slice(-2) || '人' }}</div>
        <div class="identity-main">
          <div class="name-line"><h3>{{ detail.name || '姓名未披露' }}</h3><RecordStatus :status="talentStateLabel(detail.state)" /></div>
          <div v-if="detail.position || detail.company" class="employment"><OfficeBuilding aria-hidden="true" /><strong v-if="detail.position">{{ detail.position }}</strong><span v-if="detail.company">{{ detail.company }}</span></div>
          <div v-if="location || degree || detail.school" class="identity-meta">
            <span v-if="location"><Location aria-hidden="true" />{{ location }}</span>
            <span v-if="degree || detail.school"><Reading aria-hidden="true" />{{ [degree, detail.school].filter(Boolean).join(' · ') }}</span>
            <span v-if="detail.workStartYear">{{ detail.workStartYear }} 年入行</span>
            <span v-if="detail.jobSearchStatus">{{ talentJobSearchLabel(detail.jobSearchStatus) }}</span>
          </div>
        </div>
        <div class="publication">
          <RecordStatus v-bind="talentProfileStatus(portrait?.state ?? detail.profileState)" />
          <span v-if="portrait?.profileVersion">画像第 {{ portrait.profileVersion }} 版</span>
          <span v-else>尚无发布版本</span>
          <button type="button" class="text-button source-count" @click="tab = 'archive'">{{ detail.sources.length }} 份关联简历</button>
        </div>
      </section>

      <template v-if="tab === 'portrait'">
        <p v-if="profileError" class="inline-error" role="alert">{{ profileError }} <button type="button" class="text-button" @click="reload">重新加载</button></p>
        <p v-else-if="!portrait" class="empty-message" role="status">正在读取画像…</p>
        <template v-else-if="portrait.state === 2">
          <section v-if="portrait.summaryText" class="summary-block"><h3>画像摘要</h3><p>{{ portrait.summaryText }}</p></section>
          <PortraitChart :dimensions="portrait.dimensions ?? []" />
          <PortraitCapabilities :dimensions="portrait.dimensions ?? []" />
          <PortraitFindings :portrait="portrait" />
          <div class="archive-meta"><span v-if="portrait.generatedAt">发布时间 <RecordTime :value="portrait.generatedAt" /></span><button type="button" class="text-button" @click="tab = 'archive'">查看关联简历（{{ detail.sources.length }}）</button></div>
        </template>
        <section v-else class="empty-state">
          <User aria-hidden="true" /><h3>{{ talentProfileStatus(portrait.state).status }}</h3><p>{{ portrait.message }}</p>
          <button type="button" class="text-button" @click="tab = 'archive'">查看档案与来源</button>
        </section>
      </template>

      <template v-else>
        <section class="archive-panel"><h3>档案资料</h3>
          <dl class="fact-grid">
            <div><dt>所在地</dt><dd>{{ location || '—' }}</dd></div>
            <div><dt>毕业院校</dt><dd>{{ detail.school || '—' }}</dd></div>
            <div><dt>最高学历</dt><dd>{{ degree || '—' }}</dd></div>
            <div><dt>任职公司</dt><dd>{{ detail.company || '—' }}</dd></div>
            <div><dt>最近职位</dt><dd>{{ detail.position || '—' }}</dd></div>
            <div><dt>最近任职时间</dt><dd>{{ talentJobPeriod(detail) || '—' }}</dd></div>
            <div><dt>期望职位</dt><dd>{{ detail.expectedTitle || '—' }}</dd></div>
            <div><dt>期望城市</dt><dd>{{ detail.expectedCity || '—' }}</dd></div>
            <div><dt>求职状态</dt><dd>{{ talentJobSearchLabel(detail.jobSearchStatus) }}</dd></div>
            <div><dt>首次工作</dt><dd>{{ detail.workStartYear ? detail.workStartYear + ' 年' : '—' }}</dd></div>
            <div><dt>建档时间</dt><dd><RecordTime :value="detail.createdAt ?? ''" /></dd></div>
            <div><dt>更新时间</dt><dd><RecordTime :value="detail.updatedAt ?? ''" /></dd></div>
          </dl>
        </section>
        <section class="archive-panel"><h3>关联简历（{{ detail.sources.length }}）</h3>
          <p v-if="!detail.sources.length" class="secondary">暂无有效关联简历。</p>
          <ul v-else class="source-register"><li v-for="source in detail.sources" :key="source.resumeId">
            <Document aria-hidden="true" /><div class="source-name"><strong>{{ source.fileName || '简历档案' }}</strong><small>简历 #{{ source.resumeId }} · 修订 {{ source.revision }}</small></div>
            <span v-if="source.isPrimary" class="record-tag">主简历</span><RecordStatus :status="resumeStatusLabels[source.status]" />
            <RouterLink class="text-button" :aria-label="'查看简历 #' + source.resumeId" :to="{ name: 'resumes', query: { id: source.resumeId } }">查看简历</RouterLink>
          </li></ul>
        </section>
      </template>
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
.source-count { font-size: var(--font-size-caption); }
.summary-block { padding: 2px 3px 2px 10px; border-inline-start: 3px solid #9bc7b8; }
.summary-block h3, .archive-panel h3, .empty-state h3 { margin: 0 0 4px; }
.summary-block p { margin: 0; overflow-wrap: anywhere; }
.archive-panel, .empty-state { padding: 13px; border: 1px solid var(--rule); background: var(--paper); border-radius: 7px; }
.archive-meta { display: flex; flex-wrap: wrap; align-items: center; justify-content: space-between; gap: 5px; color: var(--quiet); font-size: var(--font-size-caption); }
.empty-message, .empty-state p { color: var(--quiet); }
.empty-state svg { width: 24px; color: var(--candidate-teal); }
.fact-grid { display: grid; grid-template-columns: repeat(3, minmax(0, 1fr)); margin: 0; }
.fact-grid > div { padding: 7px 5px 6px 0; border-bottom: 1px solid var(--soft-rule); }
.fact-grid dt, .source-name small { display: block; color: var(--quiet); font-size: var(--font-size-caption); }
.fact-grid dd { margin: 3px 0 0; overflow-wrap: anywhere; }
.source-register { padding: 0; margin: 0; list-style: none; }
.source-register li { padding: 7px 0; display: flex; flex-wrap: wrap; align-items: center; gap: 6px; border-top: 1px solid var(--soft-rule); }
.source-register svg { width: 18px; color: var(--candidate-teal); }
.source-name { flex: 1 1 135px; overflow-wrap: anywhere; }
.rebuild-form { display: grid; gap: 5px; width: 100%; }
.rebuild-form label { display: grid; gap: 4px; }
.rebuild-form textarea { border: 1px solid var(--control-border); border-radius: 4px; padding: 4px 6px; font: inherit; }
.rebuild-form > div { display: flex; gap: 6px; justify-content: end; }
@container (max-width: 500px) {
  .identity-band { padding: 10px; gap: 8px; }
  .initial { width: 36px; height: 36px; }
  .fact-grid { grid-template-columns: repeat(2, minmax(0, 1fr)); }
}
</style>
