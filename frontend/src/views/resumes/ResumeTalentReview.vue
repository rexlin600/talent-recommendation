<script setup lang="ts">
import { computed } from 'vue'
import type { MatchCandidate, ResumeDetail } from '../../api/resumes'
import { resumeConstructionPathLabel } from './resumePresentation'

const props = defineProps<{
  row: ResumeDetail
  busy: boolean
  canGrant: boolean
  canRevoke: boolean
  canRecheck: boolean
  canSelect: boolean
  selectedId?: string
  inReview?: boolean
}>()
const emit = defineEmits<{
  grant: []; revoke: []; recheck: []
  select: [candidate: MatchCandidate]; reject: [candidate: MatchCandidate]
}>()

const reviewReasons: Record<NonNullable<ResumeDetail['talentReviewReason']>, string> = {
  permission_required: '登记身份比对许可后可重新查重。也可以直接人工处理。',
  missing_contact: '缺少可比对的联系方式，请核对原文后修订档案。',
  profile_review: '请核对原文与当前资料，再决定人才归属。',
  insufficient_corroboration: '候选的独立佐证不足，请核对原文后决定是否关联。',
  multiple_candidates: '联系方式命中多个人才，请逐一核对。',
  restricted_candidate: '命中的人才当前不可归属，可核对资料或选择其他人才。',
  identity_conflict: '存在身份资料冲突，请核对原文和候选证据。',
  candidate_rejected: '已拒绝候选。可补录资料、选择其他人才或保留待复核。',
}
const contacts: Record<MatchCandidate['contactTypes'][number], string> = {
  PHONE: '手机号', EMAIL: '邮箱', WECHAT: '微信号',
}
const support: Record<MatchCandidate['corroboratingTypes'][number], string> = {
  NAME: '姓名', EDUCATION: '教育经历', WORK: '任职经历', PROJECT: '项目经历',
}
const conflicts: Record<MatchCandidate['conflicts'][number], string> = {
  NAME_CONFLICT: '姓名不一致', BIRTH_DATE_CONFLICT: '出生日期不一致', UNAVAILABLE: '档案当前不可归属',
}
const candidates = computed(() => props.row.matchCandidates ?? [])
const reviewMessage = computed(() => props.row.talentReviewReason
  ? reviewReasons[props.row.talentReviewReason] : '')
</script>

<template>
  <section class="detail-section resume-talent-review" aria-label="人才归属">
    <header class="talent-review-header">
      <div class="talent-review-title">
        <h3>人才归属</h3>
        <span v-if="row.talentConstructionPath" class="talent-construction-path">
          {{ resumeConstructionPathLabel(row.talentConstructionPath, Boolean(row.confirmedAt)) }}
        </span>
        <span class="talent-permission" :class="{ 'is-allowed': row.identityMatchAllowed }">
          {{ row.identityMatchAllowed ? '已登记比对许可' : '未登记比对许可' }}
        </span>
      </div>
      <div class="talent-review-actions">
        <button v-if="canGrant" type="button" class="register-button" :disabled="busy" @click="emit('grant')">登记身份比对许可</button>
        <button v-if="canRevoke" type="button" class="register-button" :disabled="busy" @click="emit('revoke')">撤回身份比对许可</button>
        <button v-if="canRecheck" type="button" class="register-button" :disabled="busy" @click="emit('recheck')">重新查重</button>
      </div>
    </header>

    <p v-if="reviewMessage" class="review-reason">{{ reviewMessage }}</p>
    <ul v-if="candidates.length" class="identity-candidate-list" aria-label="待审人才候选">
      <li v-for="candidate in candidates" :key="candidate.talentId" class="identity-candidate"
        :class="{ 'is-selected': candidate.talentId === selectedId }">
        <div class="identity-candidate-body">
          <div class="identity-candidate-title">
            <RouterLink v-if="!candidate.conflicts.includes('UNAVAILABLE')" class="candidate-link"
              :to="{ name: 'talents', query: { id: candidate.talentId } }"
              :target="inReview ? '_blank' : undefined" :rel="inReview ? 'noopener' : undefined"
              :aria-label="'查看人才档案 ' + (candidate.name || candidate.talentId) + (inReview ? '（新标签页）' : '')">
              {{ candidate.name || '人才档案' }}
            </RouterLink>
            <strong v-else>{{ candidate.name || '人才档案' }}</strong>
            <span class="secondary">#{{ candidate.talentId }}</span>
          </div>
          <dl class="candidate-evidence">
            <div><dt>联系方式类型</dt><dd>{{ candidate.contactTypes.map(kind => contacts[kind]).join('、') || '无' }}</dd></div>
            <div><dt>一致佐证</dt><dd>{{ candidate.corroboratingTypes.map(kind => support[kind]).join('、') || '无' }}</dd></div>
          </dl>
          <p v-if="candidate.conflicts.length" class="candidate-conflicts">{{ candidate.conflicts.map(kind => conflicts[kind]).join('、') }}</p>
        </div>
        <div class="talent-review-actions candidate-actions">
          <button type="button" class="register-button" :disabled="busy || !canSelect || !candidate.canConfirm"
            :aria-pressed="candidate.talentId === selectedId" @click="emit('select', candidate)">{{ candidate.talentId === selectedId ? '已选择' : '选择关联' }}</button>
          <button type="button" class="register-button" :disabled="busy" @click="emit('reject', candidate)">拒绝候选</button>
        </div>
      </li>
    </ul>
  </section>
</template>

<style scoped>
.talent-review-header, .talent-review-title, .talent-review-actions, .identity-candidate-title {
  display: flex;
  align-items: center;
  flex-wrap: wrap;
  gap: 6px 10px;
}
.talent-review-header { justify-content: space-between; }
.talent-review-title h3 { margin: 0; }
.talent-construction-path { color: var(--ink); font-size: var(--font-size-meta); font-weight: var(--font-weight-semibold); }
.talent-permission { color: var(--quiet); font-size: var(--font-size-caption); }
.talent-permission.is-allowed { color: var(--accent); }
.review-reason, .candidate-conflicts { color: var(--candidate-orange); }
.identity-candidate-list { list-style: none; margin: 8px 0 0; border-top: 1px solid var(--rule); padding: 0; }
.identity-candidate { display: flex; flex-wrap: wrap; align-items: center; gap: 8px 16px; padding: 8px 4px; }
.identity-candidate + .identity-candidate { border-top: 1px solid var(--soft-rule); }
.identity-candidate.is-selected { background: var(--accent-soft); }
.identity-candidate-body { flex: 1 1 260px; min-width: 0; }
.identity-candidate-title { gap: 3px 8px; }
.candidate-link { color: var(--candidate-blue); font-size: var(--font-size-section); font-weight: var(--font-weight-strong); }
.candidate-evidence { display: flex; flex-wrap: wrap; gap: 2px 16px; margin: 4px 0 0; }
.candidate-evidence div { display: flex; flex-wrap: wrap; gap: 2px 6px; }
.candidate-evidence dt { color: var(--quiet); }
.candidate-evidence dd { margin: 0; }
.identity-candidate .candidate-conflicts { margin-top: 4px; }
.candidate-actions { flex: none; }
</style>
