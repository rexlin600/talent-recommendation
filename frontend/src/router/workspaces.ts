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
        title: '职位管理',
        description: '接入职位描述、确认招聘要求并管理岗位画像。',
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
        name: 'knowledge',
        path: '/knowledge/mappings',
        title: '知识库运营',
        description: '审核简历字段与知识库词条的映射。',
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
