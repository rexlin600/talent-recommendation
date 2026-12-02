<script setup lang="ts">
import { ref, watch } from 'vue'
import { ResumeApiError, resumeStatusLabels } from '../../api/resumes'
import { talentApi, talentErrorMessage, talentJobSearchLabel, talentProfileStatus, talentStateLabel, type TalentDetail } from '../../api/talents'
import RecordDrawer from '../../components/management/RecordDrawer.vue'
import RecordStatus from '../../components/management/RecordStatus.vue'
import RecordTime from '../../components/management/RecordTime.vue'
import { resumeEducationLabel, resumeLocationLabel } from '../resumes/resumePresentation'
import { talentJobPeriod } from './talentPresentation'

const props = defineProps<{ id: string }>()
const emit = defineEmits<{ close: [] }>()
const detail = ref<TalentDetail>()
const error = ref('')
const missing = ref(false)
const refresh = ref(0)

watch([() => props.id, refresh], async ([id], _, cleanup) => {
  const request = new AbortController()
  cleanup(() => request.abort())
  detail.value = undefined
  error.value = ''
  missing.value = false
  try {
    const data = await talentApi.detail(id, request.signal)
    if (!request.signal.aborted) detail.value = data
  } catch (cause) {
    if (request.signal.aborted) return
    missing.value = cause instanceof ResumeApiError && cause.status === 404
    if (!missing.value) error.value = talentErrorMessage(cause, '无法读取这份人才档案，请重新加载。')
  }
}, { immediate: true })
</script>

<template>
  <RecordDrawer open :title="detail?.name || '人才档案'" :subtitle="'人才 #' + id" @close="emit('close')">
    <div v-if="detail" class="drawer-stack">
      <section class="detail-section">
        <div class="detail-section-heading">
          <h3>档案资料</h3><RecordStatus :status="talentStateLabel(detail.state)" />
        </div>
        <dl class="detail-facts">
          <div><dt>所在地</dt><dd>{{ resumeLocationLabel(detail.currentLocation) || '—' }}</dd></div>
          <div><dt>毕业院校</dt><dd :class="{ 'talent-school': detail.school }">{{ detail.school || '—' }}</dd></div>
          <div><dt>最高学历</dt><dd>{{ resumeEducationLabel(detail.educationLevel) || detail.degree || '—' }}</dd></div>
          <div><dt>任职公司</dt><dd :class="{ 'talent-company': detail.company }">{{ detail.company || '—' }}</dd></div>
          <div><dt>最近职位</dt><dd>{{ detail.position || '—' }}</dd></div>
          <div><dt>最近任职时间</dt><dd>{{ talentJobPeriod(detail) || '—' }}</dd></div>
          <div><dt>期望职位</dt><dd>{{ detail.expectedTitle || '—' }}</dd></div>
          <div><dt>期望城市</dt><dd>{{ detail.expectedCity || '—' }}</dd></div>
          <div><dt>求职状态</dt><dd>{{ talentJobSearchLabel(detail.jobSearchStatus) }}</dd></div>
          <div><dt>首次工作</dt><dd>{{ detail.workStartYear ? detail.workStartYear + ' 年' : '—' }}</dd></div>
          <div><dt>建档时间</dt><dd><RecordTime :value="detail.createdAt ?? ''" /></dd></div>
          <div><dt>更新时间</dt><dd><RecordTime :value="detail.updatedAt ?? ''" /></dd></div>
        </dl>
        <div class="talent-profile-summary">
          <div class="talent-profile-status">
            <h3>画像状态</h3>
            <RecordStatus v-bind="talentProfileStatus(detail.profileState)" />
          </div>
          <small v-if="detail.profileVersion" class="talent-profile-version">最近发布第 {{ detail.profileVersion }} 版</small>
          <small v-else class="talent-profile-version">尚无发布版本</small>
        </div>
      </section>
      <section class="detail-section">
        <div class="detail-section-heading">
          <h3>关联简历（{{ detail.sources.length }}）</h3>
          <span v-if="!detail.primaryResumeId" class="secondary type-subtitle">主简历未设置</span>
        </div>
        <p v-if="!detail.sources.length" class="secondary">暂无关联简历。</p>
        <ul v-else class="drawer-list">
          <li v-for="source in detail.sources" :key="source.resumeId">
            <div>
              <strong>{{ source.fileName || '简历档案' }}</strong>
              <small>简历 #{{ source.resumeId }} · 修订 {{ source.revision }}</small>
            </div>
            <div class="talent-source-actions">
              <span v-if="source.isPrimary" class="record-tag">主简历</span>
              <RecordStatus :status="resumeStatusLabels[source.status]" />
              <RouterLink class="text-button" :aria-label="'查看简历 #' + source.resumeId"
                :to="{ name: 'resumes', query: { id: source.resumeId } }">查看简历</RouterLink>
            </div>
          </li>
        </ul>
      </section>
    </div>
    <p v-else-if="missing" class="secondary" role="status">人才档案不存在或已无法访问。</p>
    <p v-else-if="error" class="inline-error" role="alert">{{ error }} <button type="button" class="text-button" @click="refresh++">重新加载</button></p>
    <p v-else class="secondary" role="status">正在读取人才档案…</p>
  </RecordDrawer>
</template>

<style scoped>
.talent-company { color: var(--candidate-teal); }
.talent-school { color: var(--candidate-purple); }
.talent-profile-summary { display: flex; flex-wrap: wrap; justify-content: space-between; align-items: center; gap: 5px 12px; margin-top: 10px; padding-top: 7px; border-top: 1px solid var(--soft-rule); }
.talent-profile-status { display: flex; flex-wrap: wrap; align-items: center; gap: 6px; }
.talent-profile-status h3 { margin: 0; }
.talent-profile-version { color: var(--quiet); font-size: var(--font-size-caption); }
.drawer-list li > .talent-source-actions { display: flex; flex: 0 0 auto; flex-wrap: wrap; align-items: center; gap: 5px 8px; }
@media (max-width: 475px) {
  .drawer-list li > div:first-child { flex-basis: 100%; }
}
</style>
