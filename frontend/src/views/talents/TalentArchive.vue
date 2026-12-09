<script setup lang="ts">
import { computed, nextTick, onBeforeUnmount, ref, useId, watch } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { Refresh } from '@element-plus/icons-vue'
import { resumeApi, ResumeApiError, type ResumeDetail } from '../../api/resumes'
import { talentApi, talentErrorMessage, talentProfileStatus, type TalentDetail, type TalentPortrait } from '../../api/talents'
import RecordDrawer from '../../components/management/RecordDrawer.vue'
import RecordStatus from '../../components/management/RecordStatus.vue'
import { resumeDictionaryRows, summarizeResumeDictionary } from '../resumes/ResumeProfileEditor.vue'
import { resumeSummaryWorkDuration } from '../resumes/resumePresentation'
import PortraitSupplements from './PortraitSupplements.vue'
import PortraitAssistance from './PortraitAssistance.vue'
import PortraitTags from './PortraitTags.vue'
import { sharedPortraitDimensions, sharedRiskDimension } from '../../domain/sharedPortrait'
import PortraitReader from './PortraitReader.vue'
import PortraitDimensionFacts from './PortraitDimensionFacts.vue'
import PortraitFindings from './PortraitFindings.vue'
import PortraitJobFit from './PortraitJobFit.vue'
import PortraitSections from './PortraitSections.vue'
import PortraitSourceRegister from './PortraitSourceRegister.vue'
import TalentBasicCard from './TalentBasicCard.vue'

const props = defineProps<{ id: string }>()
const emit = defineEmits<{ close: []; changed: [] }>()
const detail = ref<TalentDetail>()
const portrait = ref<TalentPortrait>()
const primaryResume = ref<{ record: ResumeDetail; workDuration?: string; mappingReview: ReturnType<typeof summarizeResumeDictionary> }>()
const primaryResumeId = computed(() => detail.value?.sources.find(source => source.isPrimary)?.resumeId ?? detail.value?.primaryResumeId ?? undefined)
const basicCardProps = computed(() => ({
  portrait: portrait.value,
  primaryResumeId: primaryResumeId.value,
  workDuration: primaryResume.value?.workDuration,
  mappingReview: primaryResume.value?.mappingReview,
}))
const error = ref('')
const profileError = ref('')
const missing = ref(false)
const refresh = ref(0)
const route = useRoute()
const router = useRouter()
const panelId = useId()
type Tab = 'portrait' | 'comparison' | 'sources'
const tab = computed<Tab>(() => route.query.tab === 'sources' || route.query.tab === 'comparison' ? route.query.tab : 'portrait')
const dossier = ref<HTMLElement>()
const supplementOpen = ref(false)
const scrollPositions = { portrait: 0, comparison: 0, sources: 0 }
function chooseTab(value: Tab) {
  if (value === tab.value) return
  const query = { ...route.query }
  if (value !== 'portrait') query.tab = value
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
const canRebuild = computed(() => detail.value?.state === 1 && portrait.value?.primaryResumeId && [2, 4, 6].includes(portrait.value.state))
const published = computed(() => portrait.value?.state === 2 ? portrait.value : undefined)
const dimensions = computed(() => sharedPortraitDimensions.map(dimension => ({
  ...dimension, facts: published.value?.dimensions?.find(facts => facts.key === dimension.key),
})))
const evidenceChapters = [...sharedPortraitDimensions, sharedRiskDimension]
const riskLabels = { triggered: '命中 · 待核实', not_triggered: '未命中', insufficient: '资料不足' } as const
watch(() => props.id, () => {
  mutation?.abort(); busy.value = false; editing.value = false; reason.value = ''; conflict.value = false
  actionError.value = ''; notice.value = ''; scrollPositions.portrait = 0; scrollPositions.comparison = 0; scrollPositions.sources = 0
  supplementOpen.value = false
})
watch([() => props.id, refresh], async ([id], _, cleanup) => {
  const request = new AbortController()
  cleanup(() => request.abort())
  detail.value = undefined; portrait.value = undefined; primaryResume.value = undefined; error.value = ''; profileError.value = ''; missing.value = false
  await Promise.all([
    talentApi.detail(id, request.signal).then(async data => {
      if (request.signal.aborted) return
      detail.value = data
      const resumeId = primaryResumeId.value
      if (!resumeId) return
      const resume = await resumeApi.detail(resumeId, request.signal).catch(() => undefined)
      if (request.signal.aborted || !resume) return
      const workDuration = resumeSummaryWorkDuration(resume)
      primaryResume.value = {
        record: resume,
        workDuration: workDuration === '-' ? undefined : workDuration,
        mappingReview: summarizeResumeDictionary(resumeDictionaryRows(resume.profile || {})),
      }
    }).catch(cause => {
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
  <RecordDrawer open wide class="talent-dossier" title="人才档案" @close="emit('close')">
    <template #heading-actions><button class="register-button icon-button" type="button" aria-label="刷新人才画像" title="刷新人才画像" :disabled="busy" @click="reload"><Refresh /></button></template>
    <template v-if="detail" #tabs>
      <button type="button" :aria-pressed="tab === 'portrait'" :aria-controls="panelId + '-portrait'" @click="chooseTab('portrait')">人才画像</button>
      <button type="button" :aria-pressed="tab === 'comparison'" :aria-controls="panelId + '-comparison'" @click="chooseTab('comparison')">岗位对照</button>
      <button type="button" :aria-pressed="tab === 'sources'" :aria-controls="panelId + '-sources'" @click="chooseTab('sources')">来源与字段证据</button>
    </template>
    <div v-if="detail" ref="dossier" class="dossier-body">
      <div :id="panelId + '-' + tab" class="dossier-panel">
        <template v-if="tab === 'portrait'">
          <p v-if="profileError" class="inline-error profile-note" role="alert">{{ profileError }} <button type="button" class="text-button" @click="reload">重新加载</button></p>
          <p v-else-if="!portrait" class="profile-note" role="status">正在读取画像…</p>
          <p v-else-if="!published" class="profile-note" role="status">
            <RecordStatus :status="talentProfileStatus(portrait.state).status" />
            <span v-if="portrait.message"> {{ portrait.message }}</span>
          </p>
          <TalentBasicCard :detail="detail" :portrait="portrait" :work-duration="primaryResume?.workDuration" compact />
          <details v-if="published?.strengths?.length" class="detail-section portrait-strengths">
            <summary>个人优势 <small>{{ published.strengths.length }} 项</small></summary>
            <ul><li v-for="(item, index) in published.strengths" :key="index">{{ item.title }}</li></ul>
          </details>
          <div class="portrait-reading-label">
            <strong>人才事实</strong><span>按七个维度浏览；风险单独列示。</span>
          </div>
          <PortraitReader :key="id + '-' + (published?.profileVersion ?? 0)" :portrait="published" :detail="detail" :resume="primaryResume?.record" />
        </template>
        <template v-else-if="tab === 'comparison'">
          <section class="detail-section related-basics" aria-label="岗位要求对照">
            <h3>岗位要求对照</h3>
            <PortraitJobFit v-if="published" :talent-id="id" :profile-version="published.profileVersion" @refresh="reload" />
            <p v-else class="secondary">人才画像发布后可进行岗位对照。</p>
          </section>
        </template>
        <template v-else>
          <TalentBasicCard class="source-summary" :detail="detail" v-bind="basicCardProps" />
          <PortraitSourceRegister :detail="detail" />
          <div v-if="detail.state === 1 && detail.sources.some(source => !source.isPrimary)" class="supplement-action">
            <button type="button" class="register-button" :aria-expanded="supplementOpen" @click="supplementOpen = !supplementOpen">
              {{ supplementOpen ? '收起补充事实' : '管理补充事实' }}
            </button>
            <PortraitSupplements v-if="supplementOpen" :key="id" :talent-id="id" @changed="reload(); emit('changed')" />
          </div>
          <section v-if="published" class="portrait-source-evidence" aria-label="本版画像证据">
            <p class="secondary">画像版本 {{ published.profileVersion }} · 证据覆盖等级 1–5 级</p>
            <PortraitSections :key="id + '-' + published.profileVersion" :chapters="evidenceChapters"
              directory-label="画像证据目录" chapter-group-label="七维事实与风险">
              <template v-for="dimension in dimensions" #[dimension.key]>
                <p class="coverage-level">证据覆盖 {{ dimension.facts?.score == null ? '—（暂无证据）' : dimension.facts.score + ' 级' }}</p>
                <PortraitDimensionFacts :dimension-key="dimension.key" :dimension="dimension.facts" :detail="detail" />
              </template>
              <template #risk>
                <template v-if="published.riskAssessment?.checks.length">
                  <p class="coverage-level">评估日 {{ published.riskAssessment.assessedOn }} · 供人工核实</p>
                  <details v-for="check in published.riskAssessment.checks" :key="check.key" class="risk-check">
                    <summary>{{ check.label }}<span class="secondary">{{ riskLabels[check.status] }}</span></summary>
                    <p>{{ check.basis }}</p>
                    <PortraitFindings :findings="check.items" :detail="detail" />
                    <PortraitFindings v-if="check.contextItems?.length" :findings="check.contextItems" :detail="detail" label="相关记录" />
                  </details>
                </template>
                <PortraitFindings v-else-if="published.risks?.length" :findings="published.risks" :detail="detail" />
                <p v-else class="coverage-level">本版暂无风险核对记录。</p>
              </template>
            </PortraitSections>
            <section v-if="published.modelAssistance?.items?.length" class="detail-section supplemental-review">
              <h3>模型辅助复核</h3>
              <PortraitAssistance :assistance="published.modelAssistance" :detail="detail" />
            </section>
            <section v-if="published.tags?.length" class="detail-section supplemental-review">
              <h3>画像标签记录</h3>
              <PortraitTags :portrait="published" />
            </section>
          </section>
          <p v-else-if="profileError" class="inline-error profile-note" role="alert">{{ profileError }} <button type="button" class="text-button" @click="reload">重新加载</button></p>
          <p v-else-if="portrait" class="profile-note">{{ portrait.message || '当前暂无已发布的画像证据。' }}</p>
        </template>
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
.dossier-body { min-width: 0; }
.portrait-reading-label { display: flex; align-items: baseline; flex-wrap: wrap; gap: 4px 12px; margin: 12px 0 7px; }
.portrait-reading-label strong { color: var(--accent); font-size: var(--font-size-section); }
.portrait-reading-label span { color: var(--quiet); font-size: var(--font-size-meta); }
.portrait-strengths { margin-block-start: 8px; padding: 7px 10px; overflow-wrap: anywhere; }
.portrait-strengths summary { cursor: pointer; font-weight: var(--font-weight-semibold); }
.portrait-strengths small { color: var(--quiet); font-size: var(--font-size-caption); }
.portrait-strengths ul { margin: 6px 0 0; padding-inline-start: 16px; }
.source-summary { margin-block-end: var(--section-gap); }
.supplemental-review { margin-block-start: var(--section-gap); padding: 8px 10px; }
.supplemental-review h3 { margin: 0 0 5px; }
.related-basics { margin-block-end: var(--section-gap); padding: 7px 10px; }
.related-basics h3 { margin: 0 0 5px; color: var(--accent); }
@container (max-width: 580px) {
  .related-basics { padding: 10px; }
}
.dossier-panel { min-width: 0; }
.profile-note { margin: 0 0 10px; padding: 7px 11px; border-inline-start: 2px solid var(--rule); color: var(--quiet); }
.empty-message { color: var(--quiet); }
.supplement-action { margin-top: 12px; }
.portrait-source-evidence { margin-top: var(--section-gap); }
.coverage-level { margin: 2px 0 6px; color: var(--quiet); }
.risk-check { padding-block: 5px; border-top: 1px solid var(--soft-rule); }
.risk-check summary { cursor: pointer; }
.risk-check summary span { margin-inline-start: 8px; }
.risk-check p { margin: 5px 0; }
.rebuild-form { display: grid; gap: 5px; width: 100%; }
.rebuild-form label { display: grid; gap: 4px; }
.rebuild-form textarea { border: 1px solid var(--control-border); border-radius: 4px; padding: 4px 6px; font: inherit; }
.rebuild-form > div { display: flex; gap: 6px; justify-content: end; }
</style>
