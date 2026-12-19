<script setup lang="ts">
import {
  Aim,
  ArrowLeft,
  ArrowRight,
  Briefcase,
  Document,
  Refresh,
  Search,
  User,
} from '@element-plus/icons-vue'
import { computed, defineAsyncComponent, nextTick, provide, ref, watch } from 'vue'
import { jobStatuses } from '../api/jobs'
import RecordLink, { openRecordKey, type RecordLocation } from '../components/management/RecordLink.vue'
import RecommendationCriteriaPanel from './recommendations/RecommendationCriteriaPanel.vue'
import RecommendationResults from './recommendations/RecommendationResults.vue'
import { useRefreshBatch } from './recommendations/useRefreshBatch'
import { useRecommendationDesk } from './recommendations/useRecommendationDesk'

const JobDetail = defineAsyncComponent(() => import('./jobs/JobDetail.vue'))
const TalentArchive = defineAsyncComponent(() => import('./talents/TalentArchive.vue'))
const ResumeDetail = defineAsyncComponent(() => import('./resumes/ResumeDetail.vue'))

const {
  query,
  appliedQuery,
  projects,
  current,
  result,
  policyBlock,
  canReviewFacts,
  selectedId,
  outsideList,
  invalidLink,
  loadingList,
  loadingResult,
  listError,
  syncingProjects,
  syncNotice,
  syncError,
  syncProjects,
  resultError,
  refreshMessage,
  page,
  pages,
  total,
  candidatePages,
  choose,
  search,
  clearSearch,
  loadList,
  loadSelected,
  refreshSelected,
  turnPage,
  addFeedback,
} = useRecommendationDesk()
const {
  state: batch,
  label: batchLabel,
  locked: batchLocked,
  error: batchError,
  start: startBatch,
  retry: retryBatch,
} = useRefreshBatch(() => loadList())
const jobCriteria = computed(() => result.value?.criteria ?? current.value?.criteria)
const visibleProjects = computed(() => {
  const selected = current.value
  if (!selected || appliedQuery.value || !outsideList.value) return projects.value
  return [selected, ...projects.value]
})
const mobileProjectsOpen = ref(false)
const candidatePanel = ref<HTMLElement>()
const drawers = ref<RecordLocation[]>([])
let recordsChanged = false
provide(openRecordKey, target => {
  // A resume can link back to the talent underneath it. Reuse that drawer and its scroll position.
  const index = drawers.value.findIndex(
    item => item.name === target.name && item.query.id === target.query.id,
  )
  if (index < 0) drawers.value.push(target)
  else drawers.value.splice(index, drawers.value.length - index, target)
})
function closeDrawer() {
  drawers.value.pop()
  if (!drawers.value.length && recordsChanged) {
    recordsChanged = false
    void loadSelected(false, false, true)
  }
}
watch(selectedId, () => {
  drawers.value = []
  recordsChanged = false
  mobileProjectsOpen.value = false
  window.scrollTo({ top: 0 })
})
watch(
  () => result.value?.pageNo,
  async (next, previous) => {
    if (!next || !previous || next === previous) return
    await nextTick()
    candidatePanel.value?.scrollIntoView({ block: 'start' })
  },
)

function recommendationLabel(project: (typeof visibleProjects.value)[number]) {
  const selected = result.value?.jobId === project.id ? result.value : undefined
  const count = selected?.total ?? project.recommendedCount
  const partial = selected ? selected.complete === false : project.recommendationCountPartial
  if (count == null) return project.ready ? '未计算' : '未就绪'
  return `推荐 ${count} 人${partial ? ' · 部分' : ''}`
}

function recommendationHint(project: (typeof visibleProjects.value)[number]) {
  const selected = result.value?.jobId === project.id ? result.value : undefined
  if (selected?.total == null && project.recommendedCount == null) {
    return project.ready ? '尚无该岗位版本的推荐结果' : '岗位画像未就绪'
  }
  const at = selected?.generatedAt ?? project.recommendationCountAt
  return at ? `最近推荐 · ${at.replace('T', ' ').slice(0, 16)}` : '最近推荐结果'
}

function selectProject(id: string) {
  mobileProjectsOpen.value = false
  void choose(id)
}
</script>

<template>
  <section class="management-page record-workspace recommendation-desk" aria-label="以岗找人工作台">
    <header class="register-heading">
      <div class="workspace-title">
        <Aim class="workspace-heading-icon" aria-hidden="true" />
        <h1>以岗找人</h1>
      </div>
      <button
        type="button"
        class="register-button bulk-refresh"
        :disabled="batchLocked"
        @click="startBatch()"
        title="覆盖全部招聘中岗位，后台重新检索并复用有效的核实结果，不受当前搜索条件限制"
      >
        <Refresh aria-hidden="true" />{{ batch?.running ? '后台刷新中' : '刷新全部在招岗位' }}
      </button>
      <button
        v-if="selectedId && !invalidLink"
        class="register-button mobile-switch"
        type="button"
        aria-controls="project-picker"
        @click="mobileProjectsOpen = !mobileProjectsOpen"
      >
        {{ mobileProjectsOpen ? '返回推荐' : '切换岗位' }}
      </button>
    </header>
    <div class="desk-split" :class="{ picking: mobileProjectsOpen }">
      <section
        class="project-panel"
        aria-labelledby="project-heading"
        :class="{ 'desktop-picker': selectedId && !mobileProjectsOpen && !invalidLink && !resultError }"
      >
        <header class="panel-heading">
          <h2 id="project-heading"><Briefcase aria-hidden="true" />招聘中的项目</h2>
          <div class="project-heading-actions">
            <span v-if="!loadingList && !listError" class="list-count">
              {{ total }} 个{{ appliedQuery ? '结果' : '项目' }}
            </span>
            <button
              class="text-button"
              type="button"
              :disabled="syncingProjects"
              title="从业务数据库同步岗位到搜索索引"
              @click="syncProjects"
            >
              <Refresh aria-hidden="true" />
              {{ syncingProjects ? '正在同步…' : '同步岗位' }}
            </button>
          </div>
        </header>
        <div id="project-picker">
          <form class="project-search" role="search" @submit.prevent="search">
            <label for="recommendation-search" class="sr-only">搜索岗位</label>
            <input
              id="recommendation-search"
              v-model="query"
              type="search"
              maxlength="128"
              placeholder="搜索岗位名称或企业"
            />
            <button class="register-button icon-button" type="submit" aria-label="搜索项目">
              <Search aria-hidden="true" />
            </button>
          </form>
          <p v-if="batchLabel" class="rail-message" role="status">
            {{ batchLabel }}
            <button
              v-if="batch?.failed && !batch.running"
              type="button"
              class="text-button"
              :disabled="batchLocked"
              @click="startBatch(true)"
            >
              仅重试失败岗位
            </button>
          </p>
          <p v-if="batchError" class="rail-message" role="alert">
            {{ batchError }}
            <button v-if="batchLocked" class="text-button" type="button" @click="retryBatch()">重试</button>
          </p>
          <p v-if="syncError" class="rail-message" role="alert">{{ syncError }}</p>
          <p v-else-if="syncNotice" class="rail-message" role="status">{{ syncNotice }}</p>
          <p v-if="loadingList" class="rail-message" role="status">正在读取招聘项目…</p>
          <div v-else-if="listError" class="rail-message" role="alert">
            {{ listError }}
            <button class="text-button" type="button" @click="loadList()">重试项目列表</button>
          </div>
          <div v-else-if="!projects.length" class="rail-message">
            <strong>{{ appliedQuery ? '没有找到相关项目' : '暂无招聘中的项目' }}</strong>
            <p>
              {{
                appliedQuery
                  ? '试试其他岗位名称或企业。'
                  : '招聘状态为「招聘中」的岗位会出现在这里。如岗位刚更新，可点击上方「同步岗位」。'
              }}
            </p>
            <button v-if="appliedQuery" class="text-button" type="button" @click="clearSearch">
              清除搜索
            </button>
            <RouterLink v-else class="text-button" :to="{ name: 'jobs' }">前往岗位管理</RouterLink>
          </div>
          <ul v-else class="project-list" aria-label="招聘项目列表">
            <li v-for="project in visibleProjects" :key="project.id">
              <button
                type="button"
                class="project-row"
                :class="{ selected: selectedId === project.id }"
                :data-project-id="project.id"
                :aria-pressed="selectedId === project.id"
                @click="selectProject(project.id)"
              >
                <span class="project-title">{{ project.title }}</span>
                <span class="project-state"
                  ><b v-if="project.hasNew" class="project-new" aria-label="有新推荐">New</b
                  >{{ jobStatuses[project.status] }}</span
                >
                <span v-if="project.company" class="project-company">{{ project.company }}</span>
                <span class="project-recommend-count" :title="recommendationHint(project)">
                  {{ recommendationLabel(project) }}
                </span>
              </button>
            </li>
          </ul>
          <nav v-if="pages > 1 && !listError" class="page-nav" aria-label="招聘项目分页">
            <button
              class="register-button icon-button"
              type="button"
              :disabled="loadingList || page <= 1"
              aria-label="上一页项目"
              @click="loadList(page - 1)"
            >
              <ArrowLeft aria-hidden="true" />
            </button>
            <span>第 {{ page }} / {{ pages }} 页</span>
            <button
              class="register-button icon-button"
              type="button"
              :disabled="loadingList || page >= pages"
              aria-label="下一页项目"
              @click="loadList(page + 1)"
            >
              <ArrowRight aria-hidden="true" />
            </button>
          </nav>
        </div>
      </section>
      <section ref="candidatePanel" class="candidate-panel" aria-labelledby="candidate-heading">
        <div v-if="current || result" class="job-context">
          <header class="job-title">
            <h3>{{ current?.title || result?.title }}</h3>
            <span v-if="current?.company" class="job-company">{{ current.company }}</span>
            <RecordLink
              v-if="current"
              class="text-button job-context-link"
              :to="{ name: 'jobs', query: { id: current.id, tab: 'portrait' } }"
              >查看岗位画像<ArrowRight aria-hidden="true"
            /></RecordLink>
          </header>
          <RecommendationCriteriaPanel
            v-if="jobCriteria && selectedId"
            :key="selectedId"
            :job-id="selectedId"
            :criteria="jobCriteria"
            :score-policy="result?.scorePolicy"
          />
        </div>
        <p v-if="outsideList && appliedQuery && (current || result)" class="desk-notice selection-hint">
          所选岗位不在当前搜索结果中
        </p>
        <h2 v-if="!result" id="candidate-heading" class="result-heading">人才推荐</h2>
        <div v-if="resultError" class="desk-notice error" role="alert">
          <strong>{{ invalidLink ? '无法打开链接' : '推荐数据读取或操作失败' }}</strong>
          <p>{{ resultError }}</p>
          <button v-if="!invalidLink" class="text-button" type="button" @click="refreshSelected()">
            重新读取
          </button>
        </div>
        <div v-if="loadingResult && !result" class="desk-empty" role="status">
          {{ refreshMessage || '正在核对项目与人才资料…' }}
        </div>
        <template v-else-if="result">
          <RecommendationResults
            :key="result.jobId"
            :data="result"
            :busy="loadingResult || !!resultError"
            :can-review-facts="canReviewFacts"
            @feedback="addFeedback"
            @facts-changed="loadSelected()"
          >
            <template #title>
              <div class="candidate-heading">
                <h2 id="candidate-heading"><User aria-hidden="true" />人才推荐</h2>
                <span class="candidate-count" role="status">{{ result.total }} 人</span>
              </div>
            </template>
            <template #actions>
              <div class="result-actions">
                <span v-if="refreshMessage" class="refresh-status" role="status">{{ refreshMessage }}</span>
                <span v-else class="list-count">{{
                  result.runId ? '最多展示前 200 人' : '最多展示前 ' + result.size + ' 人'
                }}</span>
                <button
                  class="text-button refresh-action"
                  title="后台重新检索，复用仍有效的核实结果并更新本岗推荐"
                  type="button"
                  :disabled="loadingResult"
                  @click="refreshSelected()"
                >
                  {{ loadingResult ? '刷新中…' : '刷新' }}
                </button>
              </div>
            </template>
          </RecommendationResults>
          <nav v-if="candidatePages > 1" class="page-nav" aria-label="推荐人才分页">
            <button
              class="register-button icon-button"
              type="button"
              :disabled="loadingResult || result.pageNo <= 1"
              aria-label="上一页人才"
              @click="turnPage(result.pageNo - 1)"
            >
              <ArrowLeft aria-hidden="true" />
            </button>
            <span>第 {{ result.pageNo }} / {{ candidatePages }} 页</span>
            <button
              class="register-button icon-button"
              type="button"
              :disabled="loadingResult || result.pageNo >= candidatePages"
              aria-label="下一页人才"
              @click="turnPage(result.pageNo + 1)"
            >
              <ArrowRight aria-hidden="true" />
            </button>
          </nav>
        </template>
        <div v-else-if="!resultError && current && policyBlock" class="desk-empty" role="status">
          <strong>{{ policyBlock }}</strong>
          <RecordLink class="context-link" :to="{ name: 'jobs', query: { id: current.id, tab: 'portrait' } }">
            核对岗位画像
          </RecordLink>
        </div>
        <div v-else-if="!resultError && current && !current.ready" class="desk-empty" role="status">
          <Document aria-hidden="true" /><strong>岗位档案或画像尚未就绪</strong>
          <p>请在岗位管理中确认岗位资料和画像。</p>
          <RecordLink class="context-link" :to="{ name: 'jobs', query: { id: current.id } }"
            >查看岗位详情</RecordLink
          >
        </div>
        <div v-else-if="!resultError" class="desk-empty" role="status">
          <Aim aria-hidden="true" /><strong>{{
            loadingList ? '正在读取工作台…' : '请选择一个招聘项目'
          }}</strong>
          <p>选择项目后，在这里查看对应的人才推荐。</p>
        </div>
      </section>
    </div>
    <template v-for="drawer in drawers" :key="drawer.name + drawer.query.id">
      <JobDetail
        v-if="drawer.name === 'jobs'"
        :id="drawer.query.id"
        :initial-tab="drawer.query.tab"
        :requirement-id="drawer.query.requirement"
        @close="closeDrawer"
        @changed="recordsChanged = true"
      />
      <TalentArchive
        v-else-if="drawer.name === 'talents'"
        :id="drawer.query.id"
        initial-tab="archive"
        @close="closeDrawer"
        @changed="recordsChanged = true"
      />
      <ResumeDetail
        v-else
        :resume-id="drawer.query.id"
        :recommendation-proof="drawer.query.proof"
        :proof-owner="drawer.query.fromTalent"
        @close="closeDrawer"
        @changed="recordsChanged = true"
      />
    </template>
  </section>
</template>

<style scoped>
.bulk-refresh {
  margin-left: auto;
  white-space: nowrap;
}
.bulk-refresh svg {
  width: 1em;
  height: 1em;
}
.project-new {
  background: var(--accent);
  color: var(--paper);
  padding: 1px 5px;
  border-radius: 4px;
  font-size: var(--font-size-caption);
  margin-right: 6px;
}
@media (max-width: 540px) {
  .register-heading {
    flex-wrap: wrap;
    gap: 6px;
  }
}

.recommendation-desk .register-heading {
  min-height: 32px;
  margin-bottom: 12px;
}
.desk-split {
  display: grid;
  grid-template-columns: clamp(218px, 19vw, 276px) minmax(0, 1fr);
  gap: 14px;
  align-items: start;
}
.project-panel,
.candidate-panel {
  min-width: 0;
  overflow-wrap: anywhere;
  background: var(--paper);
  border: 1px solid var(--rule);
  border-radius: 10px;
}
.candidate-panel {
  container: talent-panel / inline-size;
  scroll-margin-top: 12px;
}
.project-panel {
  position: sticky;
  top: 12px;
}
.result-actions,
.panel-heading,
.candidate-heading,
.result-heading,
.panel-heading h2,
.candidate-heading h2,
.refresh-action,
.job-context-link {
  display: flex;
  align-items: center;
  gap: 7px;
}
.result-actions {
  gap: 12px;
  margin-inline-start: auto;
  max-width: 100%;
}
.refresh-status {
  color: var(--accent);
  font-size: var(--font-size-meta);
}
.refresh-action {
  flex: none;
}
.candidate-count {
  color: var(--accent);
  font-size: var(--font-size-emphasis);
  font-weight: var(--font-weight-bold);
  font-variant-numeric: tabular-nums;
}
.panel-heading,
.result-heading {
  justify-content: space-between;
  flex-wrap: wrap;
}
.panel-heading {
  padding: 14px 12px 5px;
}
.result-heading {
  margin: 0;
  padding: 13px 20px 10px;
}
.panel-heading h2,
.candidate-heading h2,
.job-context h3 {
  margin: 0;
}
.panel-heading h2 svg,
.candidate-heading h2 svg {
  width: 16px;
  height: 16px;
  color: var(--accent);
}
.refresh-action svg,
.job-context-link svg {
  width: 1em;
  height: 1em;
}
.list-count,
.page-nav {
  color: var(--quiet);
  font-size: var(--font-size-meta);
}
.project-search {
  display: grid;
  grid-template-columns: minmax(0, 1fr) auto;
  gap: 5px;
  padding: 9px 11px 12px;
}
.project-search input {
  width: 100%;
}
.project-search .register-button {
  min-width: 30px;
}
.recommendation-desk .mobile-switch {
  display: none;
}
.project-list {
  list-style: none;
  margin: 0;
  padding: 0;
  max-height: max(184px, 100dvh - 206px);
  overflow: auto;
  overscroll-behavior: contain;
  scrollbar-width: thin;
}
.project-row {
  display: grid;
  grid-template-columns: minmax(0, 1fr) auto;
  align-items: center;
  gap: 4px 6px;
  width: 100%;
  min-height: 44px;
  text-align: start;
  padding: 11px 13px;
  background: var(--paper);
  border: 0;
  border-block-start: 1px solid var(--soft-rule);
  color: var(--ink);
  cursor: pointer;
}
.project-row:hover {
  background: var(--desk);
}
.project-row.selected {
  box-shadow: inset 3px 0 var(--accent);
  background: var(--accent-soft);
}
.project-row.selected .project-title {
  color: var(--accent);
}
.project-row:focus-visible {
  outline-offset: -3px;
}
.project-title {
  min-width: 0;
  font-weight: var(--font-weight-strong);
  font-size: var(--font-size-emphasis);
}
.project-company {
  grid-column: 1;
  grid-row: 2;
  min-width: 0;
  color: var(--quiet);
  font-size: var(--font-size-meta);
}
.project-recommend-count {
  grid-column: 2;
  grid-row: 2;
  justify-self: end;
  color: var(--quiet);
  font-size: var(--font-size-caption);
  font-variant-numeric: tabular-nums;
  white-space: nowrap;
}
.project-row.selected .project-recommend-count {
  color: var(--accent);
}
.project-state {
  display: inline-flex;
  align-items: center;
  gap: 4px;
  color: var(--candidate-green);
  font-size: var(--font-size-caption);
}
.project-state::before {
  content: '';
  width: 5px;
  height: 5px;
  border-radius: 50%;
  background: currentColor;
}
.rail-message {
  margin: 0;
  padding: 12px 14px 18px;
  color: var(--quiet);
}
.rail-message p {
  margin: 4px 0 8px;
}
.page-nav {
  display: flex;
  justify-content: space-between;
  align-items: center;
  gap: 8px;
  padding: 8px 12px;
  border-block-start: 1px solid var(--soft-rule);
}
.job-context {
  padding: 15px 20px 14px;
  border-radius: 10px 10px 0 0;
  background: color-mix(in srgb, var(--accent-soft) 36%, var(--paper));
  border-bottom: 1px solid var(--soft-rule);
}
.job-title {
  display: flex;
  flex-wrap: wrap;
  align-items: center;
  gap: 5px 14px;
}
.job-title h3 {
  font-size: var(--font-size-title);
}
.job-company {
  color: var(--candidate-teal);
}
.job-context-link {
  margin-inline-start: auto;
  white-space: nowrap;
  text-decoration: none;
}
.job-context-link:hover {
  text-decoration: underline;
}
.desk-notice {
  padding: 9px 18px;
  color: var(--quiet);
  background: var(--desk);
}
.selection-hint {
  margin: 0;
  font-size: var(--font-size-meta);
}
.desk-notice.error,
.rail-message[role='alert'] {
  color: var(--candidate-red);
  background: color-mix(in srgb, var(--candidate-red) 5%, var(--paper));
}
.desk-notice p {
  margin: 3px 0;
}
.recommendation-desk :deep(.desk-empty) {
  min-height: 155px;
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: center;
  gap: 6px;
  padding: 24px 16px;
  text-align: center;
  color: var(--quiet);
}
.recommendation-desk :deep(.desk-empty strong) {
  color: var(--ink);
  font-size: var(--font-size-section);
}
.recommendation-desk :deep(.desk-empty > svg) {
  width: 26px;
  height: 26px;
  margin-block-end: 3px;
  color: var(--accent);
}
.recommendation-desk :deep(.desk-empty p) {
  margin: 0 0 5px;
  max-width: 37em;
}
@container talent-panel (max-width: 40rem) {
  .job-context,
  .result-heading {
    padding: 10px 12px;
  }
  .job-company {
    flex-basis: 100%;
    order: 1;
    font-size: var(--font-size-meta);
  }
  .result-actions {
    gap: 8px;
  }
  .result-actions .list-count {
    display: none;
  }
  .result-heading {
    padding-block: 9px;
  }
}
@media (max-width: 920px) {
  .desk-split {
    grid-template-columns: minmax(0, 1fr);
    gap: 10px;
  }
  .project-panel {
    position: static;
  }
  .project-list {
    max-height: 64dvh;
  }
  .recommendation-desk .mobile-switch {
    display: inline-flex;
  }
  .desktop-picker,
  .picking .candidate-panel {
    display: none;
  }
}
.project-heading-actions {
  display: inline-flex;
  align-items: center;
  flex-wrap: wrap;
  justify-content: flex-end;
  gap: 8px;
}
.project-heading-actions button {
  display: inline-flex;
  align-items: center;
  gap: 4px;
  white-space: nowrap;
}
</style>
