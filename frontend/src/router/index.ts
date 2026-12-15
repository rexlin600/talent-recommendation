import { markRaw } from 'vue'
import { createRouter, createWebHistory } from 'vue-router'
import { abortEntry, cancelDocument, startEntry } from '../views/recommendations/liveSelection'
import { workspaceGroups } from './workspaces'

const managementViews = {
  resumes: () => import('../views/resumes/ResumeWorkspace.vue'),
  talents: () => import('../views/talents/TalentWorkspace.vue'),
  jobs: () => import('../views/jobs/JobWorkspace.vue'),
  recommendations: () => import('../views/RecommendationWorkspace.vue'),
  'knowledge-management': () => import('../views/knowledge/KnowledgeManagement.vue'),
  knowledge: () => import('../views/knowledge/KnowledgeOperations.vue'),
} as const

export const router = createRouter({
  history: createWebHistory(import.meta.env.BASE_URL),
  scrollBehavior(to, from, savedPosition) {
    if (to.meta.management && to.name !== from.name) return savedPosition ?? { top: 0 }
    return false
  },
  routes: [
    { path: '/', redirect: { name: 'resumes' } },
    { path: '/knowledge', redirect: to => ({ name: 'knowledge-mappings', query: to.query }) },
    {
      path: '/knowledge/mappings',
      name: 'knowledge-mappings',
      component: () => import('../views/knowledge/MappingWorkspace.vue'),
      meta: { title: '词条映射审核', group: '运营治理', management: true },
    },
    ...workspaceGroups.flatMap(({ title: group, items }) =>
      items.map(({ name, path, title, icon }) => ({
        name,
        path,
        component:
          managementViews[name as keyof typeof managementViews] ??
          (() => import('../views/WorkspaceView.vue')),
        props: name in managementViews ? undefined : { title, icon: markRaw(icon) },
        meta: { title, icon: markRaw(icon), group, management: name in managementViews },
      })),
    ),
    {
      path: '/:pathMatch(.*)*',
      name: 'not-found',
      component: () => import('../views/NotFoundView.vue'),
      meta: { title: '页面不存在' },
    },
  ],
})

// A valid incoming job link already identifies the requested selection.
// Start the live request while Vue fetches the workspace JS and styles.
router.beforeEach((to, from) => {
  if (to.name === 'knowledge-mappings') {
    const view = to.query.view
    if (view === 'directory') return { name: 'knowledge-management', query: to.query }
    if (!Object.keys(to.query).length || view === 'governance' || view === 'sources' || view === 'decisions') {
      return { name: 'knowledge', query: to.query }
    }
  }
  if (to.name === 'recommendations' && from.name !== to.name) startEntry(to.meta, to.query)
  else cancelDocument()
})
router.onError((_, to) => abortEntry(to.meta))
router.afterEach((to, _, failure) => {
  if (failure) abortEntry(to.meta)
  document.title = `${to.meta.title} · 人才发现工作台`
})
