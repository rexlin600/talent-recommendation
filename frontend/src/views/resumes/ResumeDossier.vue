<script setup lang="ts">
import RecordLink from '../../components/management/RecordLink.vue'
import { computed } from 'vue'
import type { ResumeDetail, ResumeProfile } from '../../api/resumes'
import { resumeChannelLabels } from '../../api/resumes'
import { resumeStatusLabel } from './resumePresentation'
import ResumeDossierSummary from './ResumeDossierSummary.vue'
import ResumeOriginalPreview from './ResumeOriginalPreview.vue'
import ResumeMappingSummary from './ResumeMappingSummary.vue'

const props = defineProps<{
  row: ResumeDetail
  archiveProfile?: ResumeProfile
  mappingReview?: { matched: number; total: number }
  unmatchedFields: ReadonlySet<string>
}>()
const fileName = computed(() => props.row.fileName?.trim())
</script>

<template>
  <div class="resume-dossier-block">
    <ResumeDossierSummary
      :row="row"
      :status="resumeStatusLabel(row.status, row.identityReviewPending)"
      :archive-profile="archiveProfile"
      :unmatched-fields="unmatchedFields"
    >
      <template v-if="row.talentId && !archiveProfile" #identity-link>
        <RecordLink
          class="text-button dossier-portrait-link"
          :to="{ name: 'talents', query: { id: row.talentId } }"
          >查看人才画像</RecordLink
        >
      </template>
    </ResumeDossierSummary>
    <div v-if="!archiveProfile" class="dossier-meta">
      <ResumeMappingSummary v-if="mappingReview" :resume-id="row.id" :review="mappingReview" />
      <dl class="dossier-origin" role="group" aria-label="简历来源">
        <div>
          <dt class="sr-only">来源渠道</dt>
          <dd class="origin-channel" data-origin-field="channel">
            {{ resumeChannelLabels[row.channelCode] }}
          </dd>
        </div>
        <div>
          <dt class="sr-only">简历原件</dt>
          <dd class="origin-attachment">
            <span class="origin-file" data-origin-field="file" :title="fileName">{{ fileName || '—' }}</span>
            <slot v-if="row.fileAvailable" name="attachment-action">
              <ResumeOriginalPreview :resume-id="row.id" :file-name="fileName" />
            </slot>
          </dd>
        </div>
      </dl>
    </div>
  </div>
</template>

<style scoped>
.resume-dossier-block {
  min-width: 0;
}
.resume-dossier-block .dossier-portrait-link {
  color: var(--accent);
  text-decoration: none;
}
.dossier-meta {
  display: flex;
  align-items: center;
  flex-wrap: wrap;
  gap: 4px 14px;
  padding-block-start: 6px;
  border-block-start: 1px solid var(--soft-rule);
}
.dossier-origin {
  display: flex;
  align-items: center;
  gap: 14px;
  min-width: 0;
  max-width: 100%;
  margin: 0 0 0 auto;
  color: var(--quiet);
  font-size: var(--font-size-meta);
}
.dossier-origin > div {
  min-width: 0;
}
.dossier-origin > div:first-child {
  flex: none;
  white-space: nowrap;
}
.dossier-origin dd {
  margin: 0;
}
.origin-channel {
  color: var(--accent);
  font-weight: var(--font-weight-semibold);
}
.origin-attachment {
  display: flex;
  align-items: center;
  gap: 8px;
}
.origin-file {
  overflow: hidden;
  text-overflow: ellipsis;
  white-space: nowrap;
}
</style>
