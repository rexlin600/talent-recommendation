<script setup lang="ts">
import { computed } from 'vue'
import type { ResumeDetail } from '../../api/resumes'
import type { MatchCandidate } from '../../api/talentOwnership'

const props = defineProps<{ row: ResumeDetail }>()

const reviewReasons: Record<NonNullable<ResumeDetail['talentReviewReason']>, string> = {
  permission_required: '这份简历当前未启用身份比对。',
  missing_contact: '缺少可用于比对的联系方式，请核对简历原文。',
  profile_review: '现有资料不足以自动确认人才归属，请核对原文和字段证据。',
  insufficient_corroboration: '命中的人才缺少足够的独立佐证。',
  multiple_candidates: '联系方式命中多个人才。',
  restricted_candidate: '命中的人才档案当前无法关联。',
  identity_conflict: '存在身份资料冲突，请核对原文和候选证据。',
  candidate_rejected: '此前命中的候选已被拒绝。',
}
const contacts: Record<MatchCandidate['contactTypes'][number], string> = {
  PHONE: '手机号',
  EMAIL: '邮箱',
  WECHAT: '微信号',
}
const support: Record<MatchCandidate['corroboratingTypes'][number], string> = {
  NAME: '姓名',
  EDUCATION: '教育经历',
  WORK: '任职经历',
  PROJECT: '项目经历',
}
const conflicts: Record<MatchCandidate['conflicts'][number], string> = {
  NAME_CONFLICT: '姓名不一致',
  BIRTH_DATE_CONFLICT: '出生日期不一致',
  UNAVAILABLE: '档案当前不可归属',
}
const candidates = computed(() => props.row.matchCandidates ?? [])
const reviewMessage = computed(() => {
  const { identityReviewHint: hint, identityConflict, talentReviewReason: reason } = props.row
  if (identityConflict && (!reason || reason === 'identity_conflict')) return ''
  if (!reason || (reason === 'profile_review' && hint)) return hint
  if (reason === 'missing_contact' && hint) return hint + '，请核对简历原文。'
  return reviewReasons[reason]
})
</script>

<template>
  <section
    v-if="reviewMessage || candidates.length || $slots.actions"
    class="detail-section"
    aria-label="身份比对结果"
  >
    <header class="identity-review-heading">
      <h3>身份比对结果</h3>
      <slot name="actions" />
    </header>
    <p v-if="reviewMessage" class="review-reason">{{ reviewMessage }}</p>
    <ul v-if="candidates.length" class="identity-candidate-list" aria-label="匹配人才候选">
      <li v-for="candidate in candidates" :key="candidate.talentId" class="identity-candidate">
        <div class="identity-candidate-title">
          <RouterLink
            v-if="!candidate.conflicts.includes('UNAVAILABLE')"
            class="candidate-link"
            :to="{ name: 'talents', query: { id: candidate.talentId } }"
            target="_blank"
            rel="noopener"
            :aria-label="'查看人才档案 ' + (candidate.name || candidate.talentId) + '（新标签页）'"
          >
            {{ candidate.name || '人才档案' }}
          </RouterLink>
          <strong v-else>{{ candidate.name || '人才档案' }}</strong>
          <span class="secondary">#{{ candidate.talentId }}</span>
        </div>
        <dl class="candidate-evidence">
          <div>
            <dt>联系方式类型</dt>
            <dd>{{ candidate.contactTypes.map(kind => contacts[kind]).join('、') || '无' }}</dd>
          </div>
          <div>
            <dt>一致佐证</dt>
            <dd>{{ candidate.corroboratingTypes.map(kind => support[kind]).join('、') || '无' }}</dd>
          </div>
        </dl>
        <p v-if="candidate.conflicts.length" class="candidate-conflicts">
          {{ candidate.conflicts.map(kind => conflicts[kind]).join('、') }}
        </p>
      </li>
    </ul>
  </section>
</template>

<style scoped>
.identity-review-heading {
  display: flex;
  justify-content: space-between;
  align-items: center;
  flex-wrap: wrap;
  gap: 6px 10px;
}
.identity-review-heading h3 {
  margin: 0;
}
.identity-candidate-title {
  display: flex;
  align-items: center;
  flex-wrap: wrap;
  gap: 3px 8px;
}
.review-reason,
.candidate-conflicts {
  color: var(--candidate-orange);
}
.identity-candidate-list {
  list-style: none;
  margin: 8px 0 0;
  border-top: 1px solid var(--rule);
  padding: 0;
}
.identity-candidate {
  padding: 8px 4px;
}
.identity-candidate + .identity-candidate {
  border-top: 1px solid var(--soft-rule);
}
.candidate-link {
  color: var(--candidate-blue);
  font-size: var(--font-size-section);
  font-weight: var(--font-weight-strong);
}
.candidate-evidence {
  display: flex;
  flex-wrap: wrap;
  gap: 2px 16px;
  margin: 4px 0 0;
}
.candidate-evidence div {
  display: flex;
  flex-wrap: wrap;
  gap: 2px 6px;
}
.candidate-evidence dt {
  color: var(--detail-title-color, var(--ink));
}
.candidate-evidence dd {
  margin: 0;
}
.identity-candidate .candidate-conflicts {
  margin-top: 4px;
}
</style>
