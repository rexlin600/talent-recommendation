<script setup lang="ts">
import { resumeApi, resumeChannelLabels, resumeIngestMethodLabels, resumeStatusLabels } from '../../api/resumes'
import type { TalentDetail } from '../../api/talents'
import RecordStatus from '../../components/management/RecordStatus.vue'
import RecordTime from '../../components/management/RecordTime.vue'
import ResumeOriginalPreview from '../resumes/ResumeOriginalPreview.vue'

const props = defineProps<{ detail: TalentDetail }>()
function toResume(id: string) {
  return { name: 'resumes', query: { id, fromTalent: props.detail.id } }
}
</script>

<template>
  <section class="detail-section resume-sources" aria-label="关联简历">
    <h3>关联简历</h3>
    <p v-if="!detail.sources.length" class="secondary">暂无关联简历</p>
    <div v-else class="detail-table-wrap" role="region" aria-label="关联简历表格滚动区" tabindex="0">
      <table class="detail-table resume-sources-table" aria-label="关联简历列表">
        <thead>
          <tr>
            <th scope="col">ID/编号</th>
            <th scope="col">简历名称</th>
            <th scope="col">来源渠道</th>
            <th scope="col">接入方式</th>
            <th scope="col">简历状态</th>
            <th scope="col">更新人</th>
            <th scope="col">更新时间</th>
            <th scope="col">操作</th>
          </tr>
        </thead>
        <tbody>
          <tr v-for="source in detail.sources" :key="source.resumeId">
            <td class="source-id">{{ source.resumeId }}</td>
            <td class="source-name">
              <RouterLink :to="toResume(source.resumeId)">{{ source.fileName || '简历 #' + source.resumeId }}</RouterLink>
              <small>{{ source.isPrimary ? '主简历' : '补充简历' }}</small>
            </td>
            <td>{{ resumeChannelLabels[source.channelCode] ?? '—' }}</td>
            <td>{{ resumeIngestMethodLabels[source.ingestMethod] ?? '—' }}</td>
            <td><RecordStatus :status="resumeStatusLabels[source.status]" /></td>
            <td>{{ source.updatedBy || '—' }}</td>
            <td><RecordTime :value="source.updatedAt || ''" /></td>
            <td>
              <div v-if="source.fileAvailable" class="source-attachment-actions">
                <ResumeOriginalPreview :resume-id="source.resumeId" :file-name="source.fileName ?? undefined" label="预览原件" />
                <a class="register-button" :href="resumeApi.originalHref(source.resumeId)" download>下载原件</a>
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
.resume-sources h3 { color: var(--accent); }
.resume-sources-table { min-width: 41rem; }
.resume-sources-table :is(th, td) { padding: 8px; vertical-align: middle; }
.source-id { color: var(--quiet); font-variant-numeric: tabular-nums; }
.source-name a { color: var(--candidate-blue); font-weight: var(--font-weight-semibold); text-underline-offset: 3px; }
.source-name small { display: block; margin-block-start: 2px; color: var(--quiet); font-size: var(--font-size-caption); }
.source-attachment-actions { display: flex; flex-wrap: wrap; gap: 4px; }
.source-attachment-actions a { text-decoration: none; }
.detail-table-wrap:focus-visible { outline: 2px solid var(--focus); outline-offset: 2px; }
</style>
