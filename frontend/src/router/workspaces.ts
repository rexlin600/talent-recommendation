import { Aim, Collection, DataAnalysis, Document, Postcard, User } from '@element-plus/icons-vue'
import type { LocationQuery } from 'vue-router'

export function isTalentExampleView(query: LocationQuery) {
  return query.view === 'examples' || (typeof query.id === 'string' && query.id.startsWith('T-'))
}

export const workspaceGroups = [
  {
    title: '人才资产',
    items: [
      {
        name: 'resumes',
        path: '/resumes',
        title: '简历管理',
        description: '接入简历、跟踪解析任务并确认入库版本。',
        icon: Document,
      },
      {
        name: 'talents',
        path: '/talents',
        title: '人才管理',
        description: '管理人才档案、关联简历和人才画像。',
        icon: User,
      },
      {
        name: 'jobs',
        path: '/jobs',
        title: '岗位管理',
        description: '录入和发布岗位，管理招聘状态与岗位画像。',
        icon: Postcard,
      },
    ],
  },
  {
    title: '智能匹配',
    items: [
      {
        name: 'recommendations',
        path: '/recommendations',
        title: '以岗找人',
        description: '从开放岗位发起推荐，查看候选、匹配依据和推荐漏斗。',
        icon: Aim,
      },
    ],
  },
  {
    title: '运营治理',
    items: [
      {
        name: 'knowledge-management',
        path: '/knowledge/management',
        title: '知识库管理',
        description: '查询、新增和维护标准词条。',
        icon: Collection,
      },
      {
        name: 'knowledge',
        path: '/knowledge/operations',
        title: '知识库运营',
        description: '跟踪自动审核、核对业务映射并完成人工决策。',
        icon: Collection,
      },
      {
        name: 'evaluations',
        path: '/evaluations',
        title: '评测中心',
        description: '管理评测批次，查看评测结果和待核问题。',
        icon: DataAnalysis,
      },
    ],
  },
]
