import {
  blankJob,
  blankProfile,
  extractText,
  type Batch,
  type Job,
  type JobData,
  type Profile,
  type Recruitment,
  type Resume,
  type ResumeStatus,
  type Talent,
} from './recruitment'

const examples = [
  [
    '0831',
    '顾言舟',
    '数据产品经理',
    '云禾科技',
    '上海',
    '上海交通大学',
    '硕士',
    '8',
    '指标体系、SQL、数据治理',
    '企业服务',
    '猎聘',
    '已入库',
  ],
  [
    '0826',
    '周晨曦',
    '后端研发工程师',
    '星环数据',
    '杭州',
    '浙江大学',
    '本科',
    '6',
    'Java、Redis、微服务',
    '数据智能',
    'Boss 直聘',
    '待复核',
  ],
  [
    '0819',
    '许若宁',
    '品牌策略负责人',
    '观澜消费',
    '上海',
    '复旦大学',
    '本科',
    '10',
    '品牌策略、用户洞察、增长',
    '消费零售',
    '员工内推',
    '已入库',
  ],
  [
    '0816',
    '陈嘉树',
    '算法工程师',
    '远岚智能',
    '南京',
    '南京大学',
    '硕士',
    '5',
    'PyTorch、推荐系统、Python',
    '人工智能',
    '官网投递',
    '待确认',
  ],
  [
    '0812',
    '沈念安',
    '用户研究员',
    '未名设计',
    '上海',
    '同济大学',
    '硕士',
    '4',
    '可用性测试、访谈、问卷',
    '企业服务',
    '猎聘',
    '已入库',
  ],
  [
    '0807',
    '李亦航',
    '销售运营经理',
    '知远软件',
    '苏州',
    '苏州大学',
    '本科',
    '7',
    'CRM、销售预测、Excel',
    '企业服务',
    '招聘邮箱',
    '异常',
  ],
  [
    '0803',
    '宋知遥',
    '设计系统负责人',
    '溪木数字',
    '杭州',
    '中国美术学院',
    '本科',
    '9',
    '设计系统、交互设计、Figma',
    '数字产品',
    '员工内推',
    '已入库',
  ],
  [
    '0798',
    '高予诚',
    '供应链计划经理',
    '澄川物流',
    '苏州',
    '东南大学',
    '本科',
    '8',
    '库存计划、S&OP、供应商管理',
    '供应链',
    '猎聘',
    '待确认',
  ],
  [
    '0794',
    '姜文珂',
    '数据分析师',
    '启元咨询',
    '南京',
    '河海大学',
    '硕士',
    '3',
    'SQL、Python、Tableau',
    '商业咨询',
    'Boss 直聘',
    '待复核',
  ],
  [
    '0788',
    '林远川',
    '平台研发经理',
    '南岛信息',
    '上海',
    '华东师范大学',
    '本科',
    '11',
    'Go、Kubernetes、平台架构',
    '企业服务',
    '官网投递',
    '已入库',
  ],
  [
    '0782',
    '乔岁宁',
    '财务分析师',
    '青禾制造',
    '苏州',
    '南京审计大学',
    '本科',
    '4',
    '预算管理、Excel、财务建模',
    '智能制造',
    '招聘邮箱',
    '标记无效',
  ],
  [
    '0776',
    '唐以南',
    '商业化产品经理',
    '海桐互联',
    '杭州',
    '浙江工商大学',
    '本科',
    '6',
    '商业化、增长实验、SQL',
    '数字产品',
    '猎聘',
    '已入库',
  ],
] as const

const background = [
  ['信息管理与信息系统', '矩阵科技', '产品经理', '负责数据平台规划、指标体系梳理和跨团队交付。'],
  ['软件工程', '灵犀网络', '软件开发工程师', '拆分服务并补齐链路监控，维护核心交易接口。'],
  ['广告学', '青禾消费', '品牌策划', '负责新品定位和渠道推广，持续跟踪用户反馈。'],
  ['计算机科学与技术', '云策系统', '机器学习工程师', '搭建推荐模型的离线评估流程，分析线上实验。'],
  ['工业设计', '造物研究所', '体验研究助理', '通过访谈和可用性测试核对用户需求。'],
  ['市场营销', '南岛科技', '销售运营专员', '梳理 CRM 数据口径，跟踪团队经营目标。'],
  ['视觉传达设计', '听澜设计', '交互设计师', '梳理产品组件和使用规则，维护设计交付文档。'],
  ['物流管理', '启航制造', '仓储计划专员', '维护库存计划，协调采购和物流交接。'],
  ['应用统计', '新程数据', '数据分析实习生', '编写数据清洗脚本和业务报表。'],
  ['软件工程', '广川信息', '平台研发工程师', '搭建容器部署流程，统一流水线监控。'],
  ['财务管理', '辰星实业', '财务助理', '维护部门预算，核对月度成本和偏差。'],
  ['管理科学', '常青互联', '增长产品经理', '跟踪使用行为并组织渠道增长实验。'],
] as const

export function exampleRecruitment(): Recruitment {
  const talents: Talent[] = []
  const batches: Batch[] = []
  const resumes: Resume[] = examples.map(
    ([suffix, name, role, company, city, school, degree, years, skills, industry, source, status], index) => {
      const id = 'R-202611-' + suffix
      const at = new Date(Date.UTC(2026, 10, 24 - Math.floor(index / 3), 2, 36 - index * 2)).toISOString()
      const parsedAt = new Date(Date.parse(at) + 120_000).toISOString()
      const batchId = 'B-202611-' + suffix
      const personId = status === '已入库' ? 'T-10' + suffix : ''
      const [major, formerCompany, formerRole, duties] = background[index]!
      const careerStart = 2026 - Number(years)
      const roleStart = Math.max(careerStart + 1, 2023 - (index % 3))
      const detailed = index === 0
      const currentWork = [`${roleStart}.07–至今`, company, role]
      const previousWork = [`${careerStart}.07–${roleStart}.06`, formerCompany, formerRole]
      const project = [`${roleStart + 1}.03–${roleStart + 1}.11`, `${company}业务流程改版`, role]
      if (detailed) {
        currentWork.push(
          `地点 / 行业：${city} / ${industry}`,
          `职责：${duties}`,
          '工作内容：梳理指标口径、数据来源和维护人；设计数据目录和指标权限；组织业务试用并跟踪使用情况',
          '工作成果：上线核心指标目录，供经营团队与数据团队共同维护。',
        )
        previousWork.push(
          `地点 / 行业：${city} / B2B SaaS`,
          '职责：负责企业产品需求分析和业务流程设计。',
          '工作内容：访谈交付团队并整理权限需求；绘制审批原型并跟进试点',
          '工作成果：完成试点客户培训和上线交接。',
        )
        project.push(
          '职责：推进产品方案、版本排期和验收。',
          '项目内容：统一采购与履约流程中的审批口径；设计状态追踪和提醒功能；组织试点并收集问题',
          '项目成果：将试点反馈整理为标准操作指引，并推广至后续业务团队。',
        )
      } else {
        currentWork.push(duties)
        previousWork.push('参与需求梳理、交付验证和上线后复盘。')
        project.push('整理问题清单，推动关键环节上线并验证交付结果。')
      }
      const data: Profile = {
        ...blankProfile(),
        name,
        role,
        company,
        city,
        school,
        degree,
        years,
        industry,
        major,
        gender: index % 3 === 0 ? '男' : index % 3 === 1 ? '女' : '',
        age: String(22 + Number(years) + (index % 2)),
        email: 'candidate-' + suffix + '@example.com',
        intent: role,
        expectedCity: city,
        availability: index % 2 ? '求职中' : '在看机会',
        arrival: index % 2 ? '两周内' : '一个月内',
        workType: '全职',
        salary: index % 2 ? '25–35K' : '30–45K',
        work: [currentWork, previousWork].map(parts => parts.join(' | ')).join('\n'),
        education: `${careerStart - (degree === '硕士' ? 3 : 4)}.09–${careerStart}.06 | ${school} | ${degree} | ${major}`,
        projects: project.join(' | '),
        skills: detailed ? '指标体系 | 熟练\nSQL | 熟练\n数据治理' : skills,
        certificates: detailed ? 'PMP | 有效 | 有效期：2027.08\n数据治理工程师 | 已取得' : '',
        tools: detailed ? 'Axure | 熟练\nTableau | 具备项目经验\nJira | 熟练' : '',
        languages: detailed ? '普通话\n英语 CET-6 | 工作熟练' : '普通话、英语',
        selfReview: '习惯记录实施过程和复盘结论，能够与上下游团队协作推进交付。',
      }
      const raw = [
        `姓名：${name}`,
        `当前城市：${city}`,
        `年龄：${data.age} 岁`,
        `邮箱：${data.email}`,
        `任职公司：${company}`,
        `最近岗位：${role}`,
        `工作年限：${years} 年`,
        `最高学历：${degree}`,
        `院校：${school}`,
        `专业：${major}`,
        ...(data.gender ? [`性别：${data.gender}`] : []),
        ...data.work.split('\n').map(item => `工作经历：${item}`),
        `教育经历：${data.education}`,
        `项目经历：${data.projects}`,
        `求职意向：${role}`,
        `期望城市：${city}`,
        `期望薪资：${data.salary}`,
        `求职状态：${data.availability}`,
        `行业：${industry}`,
        ...(
          [
            ['技能', data.skills],
            ['证书', data.certificates],
            ['工具', data.tools],
            ['语言', data.languages],
          ] as const
        ).flatMap(([label, value]) =>
          value
            .split('\n')
            .filter(Boolean)
            .map(item => `${label}：${item}`),
        ),
        `到岗时间：${data.arrival}`,
        `工作性质：${data.workType}`,
        `自我评价：${data.selfReview}`,
      ].join('\n')
      if (personId)
        talents.push({
          id: personId,
          data: { ...data },
          state: index === 11 ? '冻结' : '活跃',
          profile: index === 4 ? '待构建' : index === 6 ? '待更新' : '已就绪',
          sourceId: id,
          notes: '',
          updatedAt: parsedAt,
          history: [{ at: parsedAt, action: '从简历创建档案', reason: id }],
        })
      batches.push({ id: batchId, at, source, resumeIds: [id] })
      return {
        id,
        fileName: `${name}_${role}.txt`,
        attachment: false,
        source,
        at,
        parsedAt,
        status: status as ResumeStatus,
        batchId,
        personId,
        confirmed: personId ? 1 : null,
        raw,
        evidence: extractText(raw).evidence,
        versions: [{ number: 1, at: parsedAt, reason: '接入并建立档案', data }],
        history: [
          { at, action: '接入简历', reason: source, actor: '示例导入' },
          {
            at: parsedAt,
            actor: '系统',
            action: status === '异常' ? '检查接入文件' : '建立档案',
            reason: status === '异常' ? '原件信息需要核对' : status === '待复核' ? '身份与经历需核对' : '',
            result: status,
          },
        ],
      }
    },
  )
  const jobs: Job[] = [
    [
      'J-202611-0048',
      '资深数据产品经理',
      '云禾科技',
      '上海',
      '林晓',
      '招聘中',
      '有企业级数据产品建设经验',
      '熟悉数据治理与指标体系',
    ],
    [
      'J-202611-0046',
      '后端研发工程师',
      '星环数据',
      '杭州',
      '许清',
      '招聘中',
      '熟悉 Java 与微服务架构',
      '有分布式系统建设经验',
    ],
    [
      'J-202611-0043',
      '用户增长产品经理',
      '海桐互联',
      '杭州',
      '林晓',
      '待确认',
      '具备用户增长或商业化经验',
      '能设计并分析 A/B 实验',
    ],
    [
      'J-202611-0042',
      '供应链计划经理',
      '澄川物流',
      '苏州',
      '程宁',
      '已暂停',
      '熟悉库存计划与供应商协同',
      '有制造业项目经验',
    ],
    [
      'J-202611-0037',
      '资深用户研究员',
      '未名设计',
      '上海',
      '许清',
      '已关闭',
      '独立开展用户研究项目',
      '能推动研究结果落地',
    ],
  ].map(([id, title, company, city, owner, state, required, preferred], index) => {
    const at = resumes[index]!.at
    const data: JobData = {
      ...blankJob(),
      title: title!,
      company: company!,
      city: city!,
      owner: owner!,
      required: required!,
      preferred: preferred!,
      source: '内部招聘',
      jd: `${company}招聘${title}，工作地点为${city}。\n\n岗位要求\n${required}。\n\n优先考虑\n${preferred}。`,
    }
    return {
      id: id!,
      state: state as Job['state'],
      confirmed: state === '待确认' ? null : 1,
      versions: [{ number: 1, at, reason: '接入岗位描述', data }],
    }
  })
  return { resumes, talents, batches, jobs }
}
