<script setup lang="ts">
import { Aim, ArrowLeft, ArrowRight, Briefcase, Document, Refresh, Search, User } from '@element-plus/icons-vue'
import { jobStatuses } from '../api/jobs'
import type { components } from '../api/schema'
import { recordWindowFeedback } from './recommendations/projectSelection'
import RecommendationResults from './recommendations/RecommendationResults.vue'
import { useRecommendationDesk } from './recommendations/useRecommendationDesk'

const { query, appliedQuery, projects, current, result, selectedId, outsideList, invalidLink, loadingList, loadingResult,
  listError, resultError, page, pages, total, updated, choose, search, clearSearch, loadList, loadSelected, changeWindow } = useRecommendationDesk()
type Feedback = components['schemas']['RecommendationFeedback']
function addFeedback(record: Feedback, windowId: string, talentId: string) {
  recordWindowFeedback(result.value, windowId, talentId, record)
}
</script>

<template>
  <section class="management-page record-workspace recommendation-desk" aria-label="以岗找人工作台">
    <header class="register-heading">
      <div class="workspace-title"><Aim class="workspace-heading-icon" aria-hidden="true" /><h1>以岗找人</h1></div>
    </header>
    <div class="desk-split">
      <section class="project-panel" aria-labelledby="project-heading">
        <header class="panel-heading">
          <h2 id="project-heading"><Briefcase aria-hidden="true" />招聘中的项目</h2>
          <span v-if="!loadingList && !listError" class="list-count">{{ total }} 个{{ appliedQuery ? '结果' : '项目' }}</span>
        </header>
        <form class="project-search" role="search" @submit.prevent="search">
          <label for="recommendation-search" class="sr-only">搜索岗位</label>
          <input id="recommendation-search" v-model="query" type="search" maxlength="128" placeholder="搜索岗位名称或企业" />
          <button class="register-button icon-button" type="submit" aria-label="搜索项目"><Search aria-hidden="true" /></button>
        </form>
        <p v-if="loadingList" class="rail-message" role="status">正在读取招聘项目…</p>
        <div v-else-if="listError" class="rail-message" role="alert">{{ listError }} <button class="text-button" type="button" @click="loadList()">重试项目列表</button></div>
        <div v-else-if="!projects.length" class="rail-message">
          <strong>{{ appliedQuery ? '没有找到相关项目' : '暂无招聘中的项目' }}</strong>
          <p>{{ appliedQuery ? '试试其他岗位名称或企业。' : '招聘状态为「招聘中」的岗位会出现在这里。' }}</p>
          <button v-if="appliedQuery" class="text-button" type="button" @click="clearSearch">清除搜索</button>
          <RouterLink v-else class="text-button" :to="{ name: 'jobs' }">前往岗位管理</RouterLink>
        </div>
        <ul v-else class="project-list" aria-label="招聘项目列表">
          <li v-for="project in projects" :key="project.id">
            <button type="button" class="project-row" :class="{ selected: selectedId === project.id }"
              :data-project-id="project.id" :aria-pressed="selectedId === project.id" @click="choose(project.id)">
              <span class="project-row-heading">
                <span class="project-title">{{ project.title }}</span>
                <span class="project-state">{{ jobStatuses[project.status] }}</span>
              </span>
              <span class="project-counts">
                <span>计划招聘人数 <strong :class="{ missing: project.plannedHeadcount == null }">{{ project.plannedHeadcount == null ? '未填写' : project.plannedHeadcount + ' 人' }}</strong></span>
                <span>当前待招聘人数 <strong :class="{ missing: project.openHeadcount == null }">{{ project.openHeadcount == null ? '未填写' : project.openHeadcount + ' 人' }}</strong></span>
              </span>
            </button>
          </li>
        </ul>
        <nav v-if="pages > 1 && !listError" class="page-nav" aria-label="招聘项目分页">
          <button class="register-button icon-button" type="button" :disabled="loadingList || page <= 1" aria-label="上一页项目" @click="loadList(page - 1)"><ArrowLeft aria-hidden="true" /></button>
          <span>第 {{ page }} / {{ pages }} 页</span>
          <button class="register-button icon-button" type="button" :disabled="loadingList || page >= pages" aria-label="下一页项目" @click="loadList(page + 1)"><ArrowRight aria-hidden="true" /></button>
        </nav>
      </section>
      <section class="candidate-panel" aria-labelledby="candidate-heading" :aria-busy="loadingResult">
        <header class="panel-heading"><h2 id="candidate-heading"><User aria-hidden="true" />人才推荐</h2>
          <button v-if="result" class="text-button refresh-action" type="button" :disabled="loadingResult" @click="changeWindow('refresh')"><Refresh aria-hidden="true" />刷新</button>
        </header>
        <div v-if="current || result" class="job-context">
          <div>
            <h3>{{ current?.title || result?.title }}</h3>
            <p><span v-if="current?.company" class="job-company">{{ current.company }}</span><span>项目 #{{ result?.jobId || current?.id }}</span></p>
          </div>
          <RouterLink v-if="current" class="text-button" :to="{ name: 'jobs', query: { id: current.id } }">查看岗位</RouterLink>
        </div>
        <p v-if="outsideList && (current || result)" class="desk-notice selection-hint">当前项目不在左侧本页列表中，右侧保留所选项目。</p>
        <div v-if="resultError" class="desk-notice error" role="alert">
          <strong>{{ invalidLink ? '无法打开链接' : '推荐数据读取或操作失败' }}</strong>
          <p>{{ resultError }}</p><button v-if="!invalidLink" class="text-button" type="button" @click="loadSelected">重新读取</button>
        </div>
        <div v-if="loadingResult && !result" class="desk-empty" role="status">正在核对项目与人才资料…</div>
        <template v-else-if="result">
          <div v-if="updated" class="desk-notice updated" role="status">
            岗位、人才或匹配依据已重新核验，下方为更新后的结果。
          </div>
          <RecommendationResults :data="result" @feedback="addFeedback" />
          <footer v-if="result.canRefill ?? (result.hasMore && result.items.length < result.size)" class="window-actions">
            <button class="text-button" type="button" :disabled="loadingResult" @click="changeWindow('refill')">继续核验与补位</button>
          </footer>
        </template>
        <div v-else-if="!resultError && current" class="desk-empty" role="status">
          <component :is="current.ready ? Aim : Document" aria-hidden="true" />
          <strong>{{ current.ready ? '这个项目尚未生成推荐' : '岗位档案或画像尚未就绪' }}</strong>
          <p>{{ current.ready ? '生成后可查看推荐人才及推荐依据。设置了硬性条件的岗位，只推荐全部通过的人才。' : '请在岗位管理中确认岗位资料和画像，再回到这里生成推荐。' }}</p>
          <button v-if="current.ready" class="register-button primary" type="button" @click="changeWindow('generate')">生成推荐</button>
          <RouterLink v-else class="context-link" :to="{ name: 'jobs', query: { id: current.id } }">前往岗位确认</RouterLink>
        </div>
        <div v-else-if="!resultError" class="desk-empty" role="status">
          <Aim aria-hidden="true" /><strong>{{ loadingList ? '正在读取工作台…' : '请选择一个招聘项目' }}</strong>
          <p>选择项目后，在这里查看对应的人才推荐。</p>
        </div>
      </section>
    </div>
  </section>
</template>

<style scoped>
.recommendation-desk { --section-gap: 12px; }
.desk-split { display: grid; grid-template-columns: minmax(0, 1fr) minmax(0, 3fr); gap: 12px; align-items: start; }
.project-panel, .candidate-panel { min-width: 0; overflow-wrap: anywhere; background: var(--paper); border: 1px solid var(--rule); border-radius: 8px; }
.panel-heading { display: flex; align-items: center; justify-content: space-between; flex-wrap: wrap; gap: 4px 10px; min-height: 47px; padding: 10px 14px; border-block-end: 1px solid var(--rule); border-radius: 8px 8px 0 0; background: color-mix(in srgb, var(--desk) 55%, var(--paper)); }
.panel-heading h2, .job-context h3 { margin: 0; }
.panel-heading h2, .refresh-action { display: inline-flex; align-items: center; gap: 7px; }
.panel-heading h2 svg { width: 16px; height: 16px; color: var(--accent); }
.refresh-action svg { width: 1em; height: 1em; }
.list-count, .page-nav, .window-actions { color: var(--quiet); font-size: var(--font-size-meta); }
.project-search { display: grid; grid-template-columns: minmax(0, 1fr) auto; gap: 5px; padding: 10px; }
.project-search input { width: 100%; }
.project-search .register-button { min-width: 30px; }
.project-list { list-style: none; margin: 0; padding: 0; max-height: max(260px, 68dvh); overflow: auto; }
.project-row { display: grid; gap: 8px; width: 100%; min-height: 70px; text-align: start; padding: 10px 14px; background: var(--paper); border: 0; border-block-start: 1px solid var(--soft-rule); color: var(--ink); cursor: pointer; }
.project-row:hover { background: var(--desk); }
.project-row.selected { box-shadow: inset 3px 0 var(--accent); background: var(--accent-soft); }
.project-row.selected .project-title { color: var(--accent); }
.project-row:focus-visible { outline-offset: -3px; }
.project-title { font-weight: var(--font-weight-strong); font-size: var(--font-size-emphasis); }
.project-row-heading { display: flex; align-items: baseline; justify-content: space-between; gap: 8px; }
.project-counts { display: grid; grid-template-columns: repeat(2, minmax(0, 1fr)); gap: 8px; color: var(--quiet); font-size: var(--font-size-caption); }
.project-counts > span { display: grid; align-content: start; gap: 2px; }
.project-counts > span + span { padding-inline-start: 10px; border-inline-start: 1px solid var(--rule); }
.project-counts strong { color: var(--ink); font-size: var(--font-size-section); font-weight: var(--font-weight-strong); font-variant-numeric: tabular-nums; }
.project-counts > span + span strong { color: var(--accent); }
.project-counts strong.missing { color: var(--quiet); font-size: var(--font-size-meta); font-weight: var(--font-weight-regular); }
.project-state { flex: none; display: inline-flex; align-items: center; gap: 4px; color: var(--candidate-green); font-size: var(--font-size-meta); }
.project-state::before { content: ''; width: 5px; height: 5px; border-radius: 50%; background: currentColor; }
.rail-message { margin: 0; padding: 12px 14px 18px; color: var(--quiet); }
.rail-message p { margin: 4px 0 8px; }
.page-nav, .window-actions { display: flex; justify-content: space-between; align-items: center; gap: 8px; padding: 8px 12px; border-block-start: 1px solid var(--soft-rule); }
.job-context { display: flex; flex-wrap: wrap; gap: 8px; align-items: center; justify-content: space-between; padding: 16px 18px; border-block-end: 1px solid var(--rule); }
.job-context h3 { font-size: var(--font-size-title); }
.job-context p { display: flex; align-items: baseline; flex-wrap: wrap; gap: 4px 12px; margin: 5px 0 0; color: var(--quiet); font-size: var(--font-size-caption); }
.job-company { color: var(--candidate-teal); font-size: var(--font-size-body); font-weight: var(--font-weight-semibold); }
.desk-notice { padding: 9px 18px; color: var(--quiet); background: var(--desk); }
.selection-hint { margin: 0; font-size: var(--font-size-meta); }
.desk-notice.updated { background: var(--accent-soft); color: var(--candidate-green); }
.desk-notice.error, .rail-message[role='alert'] { color: var(--candidate-red); background: color-mix(in srgb, var(--candidate-red) 5%, var(--paper)); }
.desk-notice p { margin: 3px 0; }
.window-actions { justify-content: flex-end; padding-inline: 18px; }
.recommendation-desk :deep(.desk-empty) { min-height: 155px; display: flex; flex-direction: column; align-items: center; justify-content: center; gap: 6px; padding: 24px 16px; text-align: center; color: var(--quiet); }
.recommendation-desk :deep(.desk-empty strong) { color: var(--ink); font-size: var(--font-size-section); }
.recommendation-desk :deep(.desk-empty > svg) { width: 26px; height: 26px; margin-block-end: 3px; color: var(--accent); }
.recommendation-desk :deep(.desk-empty p) { margin: 0 0 5px; max-width: 37em; }
@media (max-width: 800px) {
  .desk-split { grid-template-columns: minmax(0, 1fr); gap: 10px; }
  .project-list { max-height: 13.5rem; }
  .panel-heading { min-height: 38px; }
}
</style>
