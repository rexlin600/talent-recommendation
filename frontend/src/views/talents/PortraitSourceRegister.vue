<script setup lang="ts">
import { originalFileHref } from '../../api/files'
import RecordLink from '../../components/management/RecordLink.vue'
import { computed } from 'vue'
import { resumeChannelLabels, resumeIngestMethodLabels } from '../../api/resumes'
import type { TalentDetail } from '../../api/talents'
import RecordTime from '../../components/management/RecordTime.vue'
import ResumeOriginalPreview from '../resumes/ResumeOriginalPreview.vue'
import { formatResumeFileSize } from '../resumes/resumePresentation'

const props = defineProps<{ detail: TalentDetail; primaryResumeId?: string }>()
const primary = computed(() => props.detail.sources.find(source => source.resumeId === props.primaryResumeId))

function toResume(id: string) {
  return { name: 'resumes' as const, query: { id, fromTalent: props.detail.id } }
}
</script>

<template>
  <section class="detail-section primary-resume" aria-label="主简历">
    <div class="detail-section-heading primary-resume-heading">
      <h3>主简历</h3>
      <RecordLink
        v-if="primaryResumeId"
        class="register-button primary-resume-link"
        :to="toResume(primaryResumeId)"
        >查看主简历</RecordLink
      >
    </div>
    <dl v-if="primaryResumeId" class="detail-facts primary-resume-facts">
      <div>
        <dt>简历名称</dt>
        <dd>
          <strong>{{ primary?.fileName || '简历 #' + primaryResumeId }}</strong>
        </dd>
      </div>
      <div>
        <dt>简历后缀</dt>
        <dd>{{ primary?.fileExtension || '—' }}</dd>
      </div>
      <div>
        <dt>简历大小</dt>
        <dd>{{ primary?.sizeBytes == null ? '—' : formatResumeFileSize(primary.sizeBytes) }}</dd>
      </div>
      <div>
        <dt>SHA-256</dt>
        <dd>{{ primary?.sha256 || '—' }}</dd>
      </div>
      <div>
        <dt>来源渠道</dt>
        <dd>{{ (primary && resumeChannelLabels[primary.channelCode]) ?? '—' }}</dd>
      </div>
      <div>
        <dt>接入方式</dt>
        <dd>{{ (primary && resumeIngestMethodLabels[primary.ingestMethod]) ?? '—' }}</dd>
      </div>
      <div>
        <dt>更新时间</dt>
        <dd><RecordTime :value="primary?.updatedAt ?? ''" /></dd>
      </div>
      <div>
        <dt>更新人</dt>
        <dd>{{ primary?.updatedBy || '—' }}</dd>
      </div>
    </dl>
    <p v-else class="secondary">暂无主简历</p>
  </section>
  <section class="detail-section resume-sources" aria-label="简历列表">
    <h3>
      简历列表 <small>{{ detail.sources.length }} 份</small>
    </h3>
    <p v-if="!detail.sources.length" class="secondary">暂无关联简历</p>
    <div v-else class="detail-table-wrap" role="region" aria-label="关联简历表格滚动区" tabindex="0">
      <table class="detail-table resume-sources-table" aria-label="关联简历列表">
        <thead>
          <tr>
            <th scope="col">简历名称</th>
            <th scope="col">来源渠道</th>
            <th scope="col">接入方式</th>
            <th scope="col">更新时间</th>
            <th scope="col">更新人</th>
            <th scope="col">操作</th>
          </tr>
        </thead>
        <tbody>
          <tr v-for="source in detail.sources" :key="source.resumeId">
            <td class="source-name">
              <RecordLink :to="toResume(source.resumeId)">{{
                source.fileName || '简历 #' + source.resumeId
              }}</RecordLink>
              <small>{{ source.resumeId === primaryResumeId ? '主简历' : '补充简历' }}</small>
            </td>
            <td>{{ resumeChannelLabels[source.channelCode] ?? '—' }}</td>
            <td>{{ resumeIngestMethodLabels[source.ingestMethod] ?? '—' }}</td>
            <td><RecordTime :value="source.updatedAt || ''" /></td>
            <td>{{ source.updatedBy || '—' }}</td>
            <td>
              <div v-if="source.fileAvailable" class="source-attachment-actions">
                <ResumeOriginalPreview
                  :resume-id="source.resumeId"
                  :file-name="source.fileName ?? undefined"
                  label="预览原件"
                />
                <a
                  class="register-button"
                  :href="originalFileHref({ purpose: 'resume', id: source.resumeId })"
                  download
                  >下载原件</a
                >
              </div>
              <span v-else class="secondary">无原件</span>
            </td>
          </tr>
        </tbody>
      </table>
    </div>
  </section>
</template>

<style scoped>
.primary-resume,
.resume-sources {
  --detail-title-color: var(--accent);
}
.primary-resume {
  margin-block-end: var(--section-gap);
}
.primary-resume-heading {
  align-items: center;
}
.primary-resume-heading h3 {
  margin: 0;
}
.primary-resume .primary-resume-link {
  color: var(--accent);
  text-decoration: none;
}
.primary-resume-facts {
  grid-template-columns: repeat(2, minmax(0, 1fr));
  gap: 10px 14px;
  margin-block-start: 8px;
}
.primary-resume-facts strong {
  font-size: var(--font-size-emphasis);
}
@container (min-width: 40rem) {
  .primary-resume-facts {
    grid-template-columns: minmax(0, 1fr) minmax(5rem, auto) minmax(6rem, auto) minmax(0, 1.2fr);
  }
}
.resume-sources-table th {
  color: var(--detail-title-color);
}
.resume-sources-table {
  min-width: 36rem;
}
.resume-sources-table :is(th, td) {
  padding: 8px;
  vertical-align: middle;
}
.source-name a {
  color: var(--candidate-blue);
  font-weight: var(--font-weight-semibold);
  text-underline-offset: 3px;
}
.source-name small {
  display: block;
  margin-block-start: 2px;
  color: var(--quiet);
  font-size: var(--font-size-caption);
}
.source-attachment-actions {
  display: flex;
  flex-wrap: wrap;
  gap: 4px;
}
.source-attachment-actions a {
  text-decoration: none;
}
.detail-table-wrap:focus-visible {
  outline: 2px solid var(--focus);
  outline-offset: 2px;
}
</style>
