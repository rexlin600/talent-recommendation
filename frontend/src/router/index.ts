import { createRouter, createWebHistory } from 'vue-router'
import { workspaceGroups } from './workspaces'

const managementViews = {
  resumes: () => import('../views/resumes/ResumeWorkspace.vue'),
  talents: () => import('../views/talents/TalentWorkspace.vue'),
  jobs: () => import('../views/jobs/JobWorkspace.vue'),
} as const

export const router = createRouter({
  history: createWebHistory(import.meta.env.BASE_URL),
  scrollBehavior(to, from, savedPosition) {
    if (to.meta.management && to.name !== from.name) return savedPosition ?? { top: 0 }
    return false
  },
  routes: [
    { path: '/', redirect: { name: 'resumes' } },
    ...workspaceGroups.flatMap(({ title: group, items }) =>
      items.map(({ name, path, title, description, icon }) => ({
        name,
        path,
        component: managementViews[name as keyof typeof managementViews] ?? (() => import('../views/WorkspaceView.vue')),
        props: name in managementViews ? undefined : { title, description, icon },
        meta: { title, group, management: name in managementViews },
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

router.afterEach((to) => {
  document.title = `${to.meta.title} · 人才发现工作台`
})
