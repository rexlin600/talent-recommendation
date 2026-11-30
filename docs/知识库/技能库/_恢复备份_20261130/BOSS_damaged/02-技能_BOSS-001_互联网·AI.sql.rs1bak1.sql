-- kb_skill 技能词表批量数据，由词表构建 Agent 追加
SET NAMES utf8mb4;
-- 行业: BOSS-001 互联网/AI（根）| Agent N1 | 2026-11-29
-- 来源登记: [960000001] 计算机软件测试员国家职业技能标准 | 人力资源社会保障部·技能人才评价工作网 | https://www.osta.org.cn/zcwj/attachment/20240325_12.pdf
-- 来源登记: [960000002] 计算机程序设计员国家职业技能标准(职业代码4-04-05-01) | 人力资源社会保障部·技能人才评价工作网 | https://www.osta.org.cn/skillStandard
-- 来源登记: [960000003] MDN Web Docs 开发者文档 | Mozilla | https://developer.mozilla.org/zh-CN/
-- 来源登记: [960000004] Android Developers 官方文档 | Google | https://developer.android.com/docs
-- 来源登记: [960000005] Java SE 官方文档 | Oracle | https://docs.oracle.com/en/java/javase/21/
-- 来源登记: [960000006] MySQL 参考手册 | Oracle | https://dev.mysql.com/doc/
-- 来源登记: [960000007] Docker 官方文档 | Docker Inc | https://docs.docker.com/
-- 来源登记: [960000008] Kubernetes 官方文档 | CNCF | https://kubernetes.io/zh-cn/docs/
-- 来源登记: [960000009] Redis 官方文档 | Redis Ltd | https://redis.io/docs/
-- 来源登记: [960000010] Apache Spark 官方文档 | Apache 软件基金会 | https://spark.apache.org/docs/latest/
-- 来源登记: [960000011] Scrum 指南 | Scrum.org | https://scrumguides.org/
-- 来源登记: [960000012] Apache Kafka 官方文档 | Apache 软件基金会 | https://kafka.apache.org/documentation/
-- 来源登记: [960000013] OWASP Web 安全测试指南 | OWASP 基金会 | https://owasp.org/www-project-web-security-testing-guide/
-- 来源登记: [960000014] Git 官方文档 | Software Freedom Conservancy | https://git-scm.com/doc
-- 来源登记: [960000015] Linux man 手册 | kernel.org | https://man7.org/linux/man-pages/
-- 来源登记: [960000016] Apple Developer 官方文档 | Apple | https://developer.apple.com/documentation/
-- 来源登记: [960000017] Figma 帮助中心 | Figma Inc | https://help.figma.com/
-- 来源登记: [960000018] Python 官方文档 | Python 软件基金会 | https://docs.python.org/zh-cn/3/
-- 来源登记: [960000019] WCAG 2.1 无障碍指南 | W3C | https://www.w3.org/TR/WCAG21/
-- 来源登记: [960000020] Google 搜索中心文档(SEO) | Google | https://developers.google.com/search/docs
-- BATCH: 行业 BOSS-001 互联网/AI × 职位 互联网产品经理（职位码: JC-1ASG28TM44）| 2026-11-29 | 编码区间 SK015001~EXP015024 | 来源清单 无（LLM_GEN 为主） | 覆盖: 新增 24/复用 0 | 缺口: 见 [REVIEW]
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK015001', '需求分析方法', '["需求分析"]', 'SKILL', NULL, '["JC-1ASG28TM44"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015002', 'PRD 文档撰写', '["产品需求文档","PRD写作"]', 'SKILL', NULL, '["JC-1ASG28TM44"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015003', '商业需求文档撰写', '["BRD写作","商业需求文档"]', 'SKILL', NULL, '["JC-1ASG28TM44"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015004', '竞品分析', '["竞争对手分析","竞品调研"]', 'METHOD', NULL, '["JC-1ASG28TM44"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015005', '产品规划', '[]', 'METHOD', NULL, '["JC-1ASG28TM44"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015006', '产品原型设计', '["原型图","交互原型"]', 'SKILL', NULL, '["JC-1ASG28TM44"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('TOL015007', 'Axure 原型工具', '["Axure RP"]', 'TOOL', NULL, '["JC-1ASG28TM44"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015008', '需求评审', '[]', 'METHOD', NULL, '["JC-1ASG28TM44"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015009', '需求池管理', '["需求管理"]', 'METHOD', NULL, '["JC-1ASG28TM44"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015010', '功能优先级排序', '["KANO模型","需求优先级评估"]', 'METHOD', NULL, '["JC-1ASG28TM44"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015011', '用户画像构建', '["用户画像","Persona"]', 'METHOD', NULL, '["JC-1ASG28TM44"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015012', '用户旅程地图', '["用户旅程"]', 'METHOD', NULL, '["JC-1ASG28TM44"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015013', 'MVP 定义', '["最小可行产品","MVP"]', 'METHOD', NULL, '["JC-1ASG28TM44"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015014', '产品生命周期管理', '[]', 'SKILL', NULL, '["JC-1ASG28TM44"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015015', '版本迭代管理', '["迭代规划"]', 'METHOD', NULL, '["JC-1ASG28TM44"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015016', '数据埋点设计', '["埋点方案"]', 'METHOD', NULL, '["JC-1ASG28TM44"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015017', 'A/B 测试设计', '["AB测试","分组实验设计"]', 'METHOD', NULL, '["JC-1ASG28TM44"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015018', '产品数据分析', '[]', 'SKILL', NULL, '["JC-1ASG28TM44"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015019', '商业模式设计', '["盈利模式设计"]', 'SKILL', NULL, '["JC-1ASG28TM44"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015020', '产品路线图制定', '["Roadmap规划"]', 'SKILL', NULL, '["JC-1ASG28TM44"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015021', '跨部门协作沟通', '["跨团队协作"]', 'SKILL', NULL, '["JC-1ASG28TM44"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015022', '用户需求调研', '["需求调研"]', 'METHOD', NULL, '["JC-1ASG28TM44"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015023', '产品验收', '["UAT验收","产品验收测试"]', 'METHOD', NULL, '["JC-1ASG28TM44"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('EXP015024', '五年互联网产品经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"5年以上互联网产品策划经验，独立负责过完整产品线"}', '["JC-1ASG28TM44"]', 'LLM_GEN', NULL, 1, 2, NULL);
-- [REVIEW] SK015001 需求分析方法
-- [REVIEW] SK015002 PRD 文档撰写
-- [REVIEW] SK015003 商业需求文档撰写
-- [REVIEW] MED015004 竞品分析
-- [REVIEW] MED015005 产品规划
-- [REVIEW] SK015006 产品原型设计
-- [REVIEW] TOL015007 Axure 原型工具
-- [REVIEW] MED015008 需求评审
-- [REVIEW] MED015009 需求池管理
-- [REVIEW] MED015010 功能优先级排序
-- [REVIEW] MED015011 用户画像构建
-- [REVIEW] MED015012 用户旅程地图
-- [REVIEW] MED015013 MVP 定义
-- [REVIEW] SK015014 产品生命周期管理
-- [REVIEW] MED015015 版本迭代管理
-- [REVIEW] MED015016 数据埋点设计
-- [REVIEW] MED015017 A/B 测试设计
-- [REVIEW] SK015018 产品数据分析
-- [REVIEW] SK015019 商业模式设计
-- [REVIEW] SK015020 产品路线图制定
-- [REVIEW] SK015021 跨部门协作沟通
-- [REVIEW] MED015022 用户需求调研
-- [REVIEW] MED015023 产品验收
-- [REVIEW] EXP015024 五年互联网产品经验
COMMIT;
-- BATCH: 行业 BOSS-001 互联网/AI × 职位 产品总监（职位码: FJ-25R00CZQ82）| 2026-11-29 | 编码区间 MED015004~EXP015039 | 来源清单 无（LLM_GEN 为主） | 覆盖: 新增 15/复用 6 | 缺口: 见 [REVIEW]
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK015025', '产品战略规划', '[]', 'SKILL', NULL, '["FJ-25R00CZQ82"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015026', '产品组合管理', '[]', 'METHOD', NULL, '["FJ-25R00CZQ82"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015027', '商业变现设计', '["商业化设计"]', 'SKILL', NULL, '["FJ-25R00CZQ82"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015028', '产品定价策略', '["定价策略"]', 'METHOD', NULL, '["FJ-25R00CZQ82"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015029', 'OKR 目标管理', '["OKR"]', 'METHOD', NULL, '["FJ-25R00CZQ82"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015030', '经营分析', '["业务经营分析"]', 'SKILL', NULL, '["FJ-25R00CZQ82"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015031', '团队梯队建设', '["人才梯队建设"]', 'SKILL', NULL, '["FJ-25R00CZQ82"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015032', '行业趋势研判', '["行业洞察"]', 'SKILL', NULL, '["FJ-25R00CZQ82"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015033', '高管汇报表达', '["管理层汇报"]', 'SKILL', NULL, '["FJ-25R00CZQ82"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015034', '组织架构设计', '[]', 'SKILL', NULL, '["FJ-25R00CZQ82"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015035', '产品方法论沉淀', '[]', 'METHOD', NULL, '["FJ-25R00CZQ82"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015036', '战略合作伙伴管理', '["BD合作管理"]', 'SKILL', NULL, '["FJ-25R00CZQ82"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015037', '数据驱动决策', '[]', 'METHOD', NULL, '["FJ-25R00CZQ82"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015038', '用户价值洞察', '[]', 'SKILL', NULL, '["FJ-25R00CZQ82"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('EXP015039', '十年产品管理经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"10年以上产品经验并管理过20人以上产品团队"}', '["FJ-25R00CZQ82"]', 'LLM_GEN', NULL, 1, 2, NULL);
-- [REVIEW] SK015025 产品战略规划
-- [REVIEW] MED015026 产品组合管理
-- [REVIEW] SK015027 商业变现设计
-- [REVIEW] MED015028 产品定价策略
-- [REVIEW] MED015029 OKR 目标管理
-- [REVIEW] SK015030 经营分析
-- [REVIEW] SK015031 团队梯队建设
-- [REVIEW] SK015032 行业趋势研判
-- [REVIEW] SK015033 高管汇报表达
-- [REVIEW] SK015034 组织架构设计
-- [REVIEW] MED015035 产品方法论沉淀
-- [REVIEW] SK015036 战略合作伙伴管理
-- [REVIEW] MED015037 数据驱动决策
-- [REVIEW] SK015038 用户价值洞察
-- [REVIEW] EXP015039 十年产品管理经验
COMMIT;
-- BATCH: 行业 BOSS-001 互联网/AI × 职位 用户研究工程师（职位码: JC-UDVSTDPFV）| 2026-11-29 | 编码区间 MED015011~MED015055 | 来源清单 无（LLM_GEN 为主） | 覆盖: 新增 16/复用 4 | 缺口: 见 [REVIEW]
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED015040', '用户访谈', '["深度访谈"]', 'METHOD', NULL, '["JC-UDVSTDPFV"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015041', '问卷设计', '["问卷调查","问卷调研"]', 'METHOD', NULL, '["JC-UDVSTDPFV"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015042', '可用性测试', '["可用性评估"]', 'METHOD', NULL, '["JC-UDVSTDPFV"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015043', '焦点小组', '[]', 'METHOD', NULL, '["JC-UDVSTDPFV"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015044', '用户行为数据分析', '["行为数据分析"]', 'SKILL', NULL, '["JC-UDVSTDPFV"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015045', 'NPS 调研', '["净推荐值","NPS"]', 'METHOD', NULL, '["JC-UDVSTDPFV"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015046', '用户体验度量', '["体验度量"]', 'SKILL', NULL, '["JC-UDVSTDPFV"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015047', '桌面研究', '["案头研究","二手资料研究"]', 'METHOD', NULL, '["JC-UDVSTDPFV"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015048', '研究报告撰写', '["用户研究报告"]', 'SKILL', NULL, '["JC-UDVSTDPFV"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015049', '眼动与生理实验', '["眼动测试"]', 'METHOD', NULL, '["JC-UDVSTDPFV"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015050', '统计假设检验', '["假设检验","显著性检验"]', 'METHOD', NULL, '["JC-UDVSTDPFV"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015051', '交互流程设计', '["交互设计"]', 'SKILL', NULL, '["JC-UDVSTDPFV"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015052', '可用性原则应用', '["尼尔森十大原则"]', 'METHOD', NULL, '["JC-UDVSTDPFV"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015053', '用户任务流分析', '[]', 'METHOD', NULL, '["JC-UDVSTDPFV"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015054', '数据透视表分析', '["Excel透视表"]', 'SKILL', NULL, '["JC-UDVSTDPFV"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015055', '用户反馈收集分析', '["反馈闭环"]', 'METHOD', NULL, '["JC-UDVSTDPFV"]', 'LLM_GEN', NULL, 1, 2, NULL);
-- [REVIEW] MED015040 用户访谈
-- [REVIEW] MED015041 问卷设计
-- [REVIEW] MED015042 可用性测试
-- [REVIEW] MED015043 焦点小组
-- [REVIEW] SK015044 用户行为数据分析
-- [REVIEW] MED015045 NPS 调研
-- [REVIEW] SK015046 用户体验度量
-- [REVIEW] MED015047 桌面研究
-- [REVIEW] SK015048 研究报告撰写
-- [REVIEW] MED015049 眼动与生理实验
-- [REVIEW] MED015050 统计假设检验
-- [REVIEW] SK015051 交互流程设计
-- [REVIEW] MED015052 可用性原则应用
-- [REVIEW] MED015053 用户任务流分析
-- [REVIEW] SK015054 数据透视表分析
-- [REVIEW] MED015055 用户反馈收集分析
COMMIT;
-- BATCH: 行业 BOSS-001 互联网/AI × 职位 服务端开发工程师（职位码: JC-20MWZD6KNE）| 2026-11-29 | 编码区间 SK015056~EXP015081 | 来源清单 [960000002]计算机程序设计员国家职业技能标准(职业代码4-04-05-01) [960000003]MDN Web Docs 开发者文档 [960000005]Java SE 官方文档 [960000006]MySQL 参考手册 [960000007]Docker 官方文档 [960000009]Redis 官方文档 [960000012]Apache Kafka 官方文档 [960000014]Git 官方文档 [960000015]Linux man 手册 | 覆盖: 新增 26/复用 0 | 缺口: 见 [REVIEW]
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK015056', 'Java 后端开发', '["Java开发","服务端开发"]', 'SKILL', NULL, '["JC-20MWZD6KNE"]', 'STANDARD', NULL, 1, 2, '["960000002","960000005"]'),
  ('TOL015057', 'Spring Boot 框架应用', '["SpringBoot","Spring"]', 'TOOL', NULL, '["JC-20MWZD6KNE"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015058', 'RESTful API 设计', '["REST接口设计"]', 'SKILL', NULL, '["JC-20MWZD6KNE"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015059', '微服务架构', '[]', 'METHOD', NULL, '["JC-20MWZD6KNE"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015060', '分布式系统设计', '[]', 'SKILL', NULL, '["JC-20MWZD6KNE"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('TOL015061', 'MySQL 数据库设计与优化', '["MySQL"]', 'TOOL', NULL, '["JC-20MWZD6KNE"]', 'STANDARD', NULL, 1, 2, '["960000006"]'),
  ('TOL015062', 'Redis 缓存应用', '["Redis","缓存设计"]', 'TOOL', NULL, '["JC-20MWZD6KNE"]', 'STANDARD', NULL, 1, 2, '["960000009"]'),
  ('TOL015063', '消息队列应用', '["Kafka","MQ"]', 'TOOL', NULL, '["JC-20MWZD6KNE"]', 'STANDARD', NULL, 1, 2, '["960000012"]'),
  ('SK015064', '多线程并发编程', '["并发编程"]', 'SKILL', NULL, '["JC-20MWZD6KNE"]', 'STANDARD', NULL, 1, 2, '["960000005"]'),
  ('MED015065', 'JVM 调优', '[]', 'METHOD', NULL, '["JC-20MWZD6KNE"]', 'STANDARD', NULL, 1, 2, '["960000005"]'),
  ('SK015066', 'SQL 编写优化', '["SQL优化"]', 'SKILL', NULL, '["JC-20MWZD6KNE"]', 'STANDARD', NULL, 1, 2, '["960000006"]'),
  ('TOL015067', 'Git 版本管理', '["Git"]', 'TOOL', NULL, '["JC-20MWZD6KNE"]', 'STANDARD', NULL, 1, 2, '["960000014"]'),
  ('MED015068', '接口联调', '[]', 'METHOD', NULL, '["JC-20MWZD6KNE"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015069', '单元测试', '[]', 'METHOD', NULL, '["JC-20MWZD6KNE"]', 'STANDARD', NULL, 1, 2, '["960000002"]'),
  ('TOL015070', 'Linux 服务器操作', '["Linux"]', 'TOOL', NULL, '["JC-20MWZD6KNE"]', 'STANDARD', NULL, 1, 2, '["960000015"]'),
  ('TOL015071', 'Docker 容器化', '["Docker"]', 'TOOL', NULL, '["JC-20MWZD6KNE"]', 'STANDARD', NULL, 1, 2, '["960000007"]'),
  ('SK015072', '高并发系统设计', '[]', 'SKILL', NULL, '["JC-20MWZD6KNE"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015073', '分布式事务处理', '[]', 'METHOD', NULL, '["JC-20MWZD6KNE"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015074', '分库分表设计', '[]', 'METHOD', NULL, '["JC-20MWZD6KNE"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015075', '代码评审', '["Code Review"]', 'METHOD', NULL, '["JC-20MWZD6KNE"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015076', '设计模式应用', '["设计模式"]', 'SKILL', NULL, '["JC-20MWZD6KNE"]', 'STANDARD', NULL, 1, 2, '["960000005"]'),
  ('SK015077', '网络协议基础', '["TCP/IP","HTTP协议"]', 'SKILL', NULL, '["JC-20MWZD6KNE"]', 'STANDARD', NULL, 1, 2, '["960000003"]'),
  ('SK015078', '线上故障排查', '[]', 'SKILL', NULL, '["JC-20MWZD6KNE"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015079', '自动化部署', '[]', 'METHOD', NULL, '["JC-20MWZD6KNE"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015080', '接口测试', '[]', 'METHOD', NULL, '["JC-20MWZD6KNE"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('EXP015081', '三年后端开发经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"3年以上Java后端开发经验并支撑过高并发线上系统"}', '["JC-20MWZD6KNE"]', 'LLM_GEN', NULL, 1, 2, NULL);
-- [REVIEW] TOL015057 Spring Boot 框架应用
-- [REVIEW] SK015058 RESTful API 设计
-- [REVIEW] MED015059 微服务架构
-- [REVIEW] SK015060 分布式系统设计
-- [REVIEW] MED015068 接口联调
-- [REVIEW] SK015072 高并发系统设计
-- [REVIEW] MED015073 分布式事务处理
-- [REVIEW] MED015074 分库分表设计
-- [REVIEW] MED015075 代码评审
-- [REVIEW] SK015078 线上故障排查
-- [REVIEW] MED015079 自动化部署
-- [REVIEW] MED015080 接口测试
-- [REVIEW] EXP015081 三年后端开发经验
COMMIT;
-- BATCH: 行业 BOSS-001 互联网/AI × 职位 前端开发工程师（职位码: JC-2FWOWX0FOB）| 2026-11-29 | 编码区间 SK015058~MED015097 | 来源清单 [960000002]计算机程序设计员国家职业技能标准(职业代码4-04-05-01) [960000003]MDN Web Docs 开发者文档 [960000014]Git 官方文档 [960000019]WCAG 2.1 无障碍指南 | 覆盖: 新增 16/复用 5 | 缺口: 见 [REVIEW]
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK015082', 'HTML/CSS 开发', '["HTML5","CSS3"]', 'SKILL', NULL, '["JC-2FWOWX0FOB"]', 'STANDARD', NULL, 1, 2, '["960000003"]'),
  ('SK015083', 'JavaScript 开发', '["JS","ES6+"]', 'SKILL', NULL, '["JC-2FWOWX0FOB"]', 'STANDARD', NULL, 1, 2, '["960000003"]'),
  ('TOL015084', 'TypeScript 应用', '["TypeScript"]', 'TOOL', NULL, '["JC-2FWOWX0FOB"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('TOL015085', 'Vue/React 框架应用', '["Vue","React"]', 'TOOL', NULL, '["JC-2FWOWX0FOB"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015086', '响应式布局', '[]', 'METHOD', NULL, '["JC-2FWOWX0FOB"]', 'STANDARD', NULL, 1, 2, '["960000003"]'),
  ('MED015087', '浏览器兼容调试', '[]', 'METHOD', NULL, '["JC-2FWOWX0FOB"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('TOL015088', '前端工程化', '["Webpack构建","Vite"]', 'TOOL', NULL, '["JC-2FWOWX0FOB"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015089', '前端性能优化', '[]', 'SKILL', NULL, '["JC-2FWOWX0FOB"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015090', '小程序开发', '[]', 'METHOD', NULL, '["JC-2FWOWX0FOB"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015091', '组件库应用', '[]', 'METHOD', NULL, '["JC-2FWOWX0FOB"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('TOL015092', 'Node.js 服务端渲染', '["Node.js","SSR"]', 'TOOL', NULL, '["JC-2FWOWX0FOB"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015093', '前端埋点接入', '[]', 'METHOD', NULL, '["JC-2FWOWX0FOB"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015094', '跨端开发方案', '[]', 'METHOD', NULL, '["JC-2FWOWX0FOB"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015095', 'UI 视觉设计', '["界面视觉设计"]', 'SKILL', NULL, '["JC-2FWOWX0FOB"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015096', '设计走查', '["UI走查","视觉走查验收"]', 'METHOD', NULL, '["JC-2FWOWX0FOB"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015097', '无障碍设计', '["适老化设计"]', 'METHOD', NULL, '["JC-2FWOWX0FOB"]', 'STANDARD', NULL, 1, 2, '["960000019"]');
-- [REVIEW] TOL015084 TypeScript 应用
-- [REVIEW] TOL015085 Vue/React 框架应用
-- [REVIEW] MED015087 浏览器兼容调试
-- [REVIEW] TOL015088 前端工程化
-- [REVIEW] SK015089 前端性能优化
-- [REVIEW] MED015090 小程序开发
-- [REVIEW] MED015091 组件库应用
-- [REVIEW] TOL015092 Node.js 服务端渲染
-- [REVIEW] MED015093 前端埋点接入
-- [REVIEW] MED015094 跨端开发方案
-- [REVIEW] SK015095 UI 视觉设计
-- [REVIEW] MED015096 设计走查
COMMIT;
-- BATCH: 行业 BOSS-001 互联网/AI × 职位 Android开发工程师（职位码: GJ-MMFQQ9IQN）| 2026-11-29 | 编码区间 SK015058~MED015108 | 来源清单 [960000002]计算机程序设计员国家职业技能标准(职业代码4-04-05-01) [960000003]MDN Web Docs 开发者文档 [960000004]Android Developers 官方文档 [960000014]Git 官方文档 | 覆盖: 新增 11/复用 8 | 缺口: 见 [REVIEW]
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK015098', 'Android 应用开发', '[]', 'SKILL', NULL, '["GJ-MMFQQ9IQN"]', 'STANDARD', NULL, 1, 2, '["960000004"]'),
  ('TOL015099', 'Kotlin 移动开发', '["Kotlin"]', 'TOOL', NULL, '["GJ-MMFQQ9IQN"]', 'STANDARD', NULL, 1, 2, '["960000004"]'),
  ('MED015100', 'Android 四大组件', '[]', 'METHOD', NULL, '["GJ-MMFQQ9IQN"]', 'STANDARD', NULL, 1, 2, '["960000004"]'),
  ('SK015101', '自定义控件开发', '[]', 'SKILL', NULL, '["GJ-MMFQQ9IQN"]', 'STANDARD', NULL, 1, 2, '["960000004"]'),
  ('SK015102', '移动端性能优化', '[]', 'SKILL', NULL, '["GJ-MMFQQ9IQN"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015103', '屏幕适配', '[]', 'METHOD', NULL, '["GJ-MMFQQ9IQN"]', 'STANDARD', NULL, 1, 2, '["960000004"]'),
  ('SK015104', 'APK 打包发布', '[]', 'SKILL', NULL, '["GJ-MMFQQ9IQN"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015105', '移动网络编程', '[]', 'METHOD', NULL, '["GJ-MMFQQ9IQN"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015106', '混合开发', '["Hybrid开发"]', 'METHOD', NULL, '["GJ-MMFQQ9IQN"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015107', '崩溃日志分析', '[]', 'SKILL', NULL, '["GJ-MMFQQ9IQN"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015108', '灰度发布策略', '["灰度发布"]', 'METHOD', NULL, '["GJ-MMFQQ9IQN"]', 'LLM_GEN', NULL, 1, 2, NULL);
-- [REVIEW] SK015102 移动端性能优化
-- [REVIEW] SK015104 APK 打包发布
-- [REVIEW] MED015105 移动网络编程
-- [REVIEW] MED015106 混合开发
-- [REVIEW] SK015107 崩溃日志分析
-- [REVIEW] MED015108 灰度发布策略
COMMIT;
-- BATCH: 行业 BOSS-001 互联网/AI × 职位 iOS开发工程师（职位码: NK-22OV377C85）| 2026-11-29 | 编码区间 SK015058~TOL015115 | 来源清单 [960000002]计算机程序设计员国家职业技能标准(职业代码4-04-05-01) [960000003]MDN Web Docs 开发者文档 [960000004]Android Developers 官方文档 [960000014]Git 官方文档 [960000016]Apple Developer 官方文档 | 覆盖: 新增 7/复用 13 | 缺口: 见 [REVIEW]
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK015109', 'iOS 应用开发', '[]', 'SKILL', NULL, '["NK-22OV377C85"]', 'STANDARD', NULL, 1, 2, '["960000016"]'),
  ('TOL015110', 'Swift/Objective-C 开发', '["Swift","Objective-C"]', 'TOOL', NULL, '["NK-22OV377C85"]', 'STANDARD', NULL, 1, 2, '["960000016"]'),
  ('MED015111', 'UIKit 界面开发', '[]', 'METHOD', NULL, '["NK-22OV377C85"]', 'STANDARD', NULL, 1, 2, '["960000016"]'),
  ('MED015112', 'App Store 上架流程', '[]', 'METHOD', NULL, '["NK-22OV377C85"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015113', 'iOS 内存管理', '[]', 'SKILL', NULL, '["NK-22OV377C85"]', 'STANDARD', NULL, 1, 2, '["960000016"]'),
  ('MED015114', 'iOS 签名打包', '[]', 'METHOD', NULL, '["NK-22OV377C85"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('TOL015115', 'CocoaPods 依赖管理', '[]', 'TOOL', NULL, '["NK-22OV377C85"]', 'LLM_GEN', NULL, 1, 2, NULL);
-- [REVIEW] MED015112 App Store 上架流程
-- [REVIEW] MED015114 iOS 签名打包
-- [REVIEW] TOL015115 CocoaPods 依赖管理
COMMIT;
-- BATCH: 行业 BOSS-001 互联网/AI × 职位 测试工程师（职位码: LI-1X44GVCR9F）| 2026-11-29 | 编码区间 MED015008~SK015126 | 来源清单 [960000001]计算机软件测试员国家职业技能标准 [960000006]MySQL 参考手册 [960000014]Git 官方文档 [960000015]Linux man 手册 | 覆盖: 新增 11/复用 10 | 缺口: 见 [REVIEW]
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED015116', '测试用例设计', '[]', 'METHOD', NULL, '["LI-1X44GVCR9F"]', 'STANDARD', NULL, 1, 2, '["960000001"]'),
  ('MED015117', '功能测试', '["黑盒测试"]', 'METHOD', NULL, '["LI-1X44GVCR9F"]', 'STANDARD', NULL, 1, 2, '["960000001"]'),
  ('MED015118', '缺陷管理跟踪', '["Bug管理"]', 'METHOD', NULL, '["LI-1X44GVCR9F"]', 'STANDARD', NULL, 1, 2, '["960000001"]'),
  ('MED015119', '测试计划制定', '[]', 'METHOD', NULL, '["LI-1X44GVCR9F"]', 'STANDARD', NULL, 1, 2, '["960000001"]'),
  ('MED015120', '回归测试', '[]', 'METHOD', NULL, '["LI-1X44GVCR9F"]', 'STANDARD', NULL, 1, 2, '["960000001"]'),
  ('MED015121', '兼容性测试', '[]', 'METHOD', NULL, '["LI-1X44GVCR9F"]', 'STANDARD', NULL, 1, 2, '["960000001"]'),
  ('MED015122', '性能测试基础', '["压力测试"]', 'METHOD', NULL, '["LI-1X44GVCR9F"]', 'STANDARD', NULL, 1, 2, '["960000001"]'),
  ('SK015123', '测试报告编写', '[]', 'SKILL', NULL, '["LI-1X44GVCR9F"]', 'STANDARD', NULL, 1, 2, '["960000001"]'),
  ('SK015124', '抓包调试分析', '[]', 'SKILL', NULL, '["LI-1X44GVCR9F"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015125', '自动化测试脚本', '[]', 'SKILL', NULL, '["LI-1X44GVCR9F"]', 'STANDARD', NULL, 1, 2, '["960000001"]'),
  ('SK015126', 'SQL 数据提取', '["取数","SQL查询"]', 'SKILL', NULL, '["LI-1X44GVCR9F"]', 'STANDARD', NULL, 1, 2, '["960000006"]');
-- [REVIEW] SK015124 抓包调试分析
COMMIT;
-- BATCH: 行业 BOSS-001 互联网/AI × 职位 测试开发工程师（职位码: JC-8G8MBPL3Y）| 2026-11-29 | 编码区间 SK015058~SK015134 | 来源清单 [960000001]计算机软件测试员国家职业技能标准 [960000006]MySQL 参考手册 [960000007]Docker 官方文档 [960000014]Git 官方文档 [960000015]Linux man 手册 [960000018]Python 官方文档 | 覆盖: 新增 8/复用 13 | 缺口: 见 [REVIEW]
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK015127', '自动化测试框架开发', '[]', 'SKILL', NULL, '["JC-8G8MBPL3Y"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015128', '测试平台开发', '[]', 'SKILL', NULL, '["JC-8G8MBPL3Y"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015129', '接口自动化测试', '[]', 'METHOD', NULL, '["JC-8G8MBPL3Y"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015130', '性能压测实施', '["全链路压测"]', 'SKILL', NULL, '["JC-8G8MBPL3Y"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015131', 'Mock 服务搭建', '[]', 'METHOD', NULL, '["JC-8G8MBPL3Y"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015132', '质量度量体系建设', '[]', 'METHOD', NULL, '["JC-8G8MBPL3Y"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015133', '持续集成流水线', '["CI/CD","持续集成"]', 'METHOD', NULL, '["JC-8G8MBPL3Y"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015134', 'Python 数据分析', '["pandas数据分析"]', 'SKILL', NULL, '["JC-8G8MBPL3Y"]', 'STANDARD', NULL, 1, 2, '["960000018"]');
-- [REVIEW] SK015127 自动化测试框架开发
-- [REVIEW] SK015128 测试平台开发
-- [REVIEW] MED015129 接口自动化测试
-- [REVIEW] SK015130 性能压测实施
-- [REVIEW] MED015131 Mock 服务搭建
-- [REVIEW] MED015132 质量度量体系建设
-- [REVIEW] MED015133 持续集成流水线
COMMIT;
-- BATCH: 行业 BOSS-001 互联网/AI × 职位 运维工程师（职位码: JC-12W9J2BKJ6）| 2026-11-29 | 编码区间 TOL015067~MED015149 | 来源清单 [960000003]MDN Web Docs 开发者文档 [960000006]MySQL 参考手册 [960000007]Docker 官方文档 [960000008]Kubernetes 官方文档 [960000013]OWASP Web 安全测试指南 [960000014]Git 官方文档 [960000015]Linux man 手册 | 覆盖: 新增 15/复用 8 | 缺口: 见 [REVIEW]
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK015135', 'Linux 系统管理', '[]', 'SKILL', NULL, '["JC-12W9J2BKJ6"]', 'STANDARD', NULL, 1, 2, '["960000015"]'),
  ('SK015136', 'Shell 脚本编写', '["Shell"]', 'SKILL', NULL, '["JC-12W9J2BKJ6"]', 'STANDARD', NULL, 1, 2, '["960000015"]'),
  ('TOL015137', 'Nginx 配置调优', '["Nginx"]', 'TOOL', NULL, '["JC-12W9J2BKJ6"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('TOL015138', 'Kubernetes 容器编排', '["K8s"]', 'TOOL', NULL, '["JC-12W9J2BKJ6"]', 'STANDARD', NULL, 1, 2, '["960000008"]'),
  ('SK015139', '监控告警体系建设', '["Prometheus","Zabbix"]', 'SKILL', NULL, '["JC-12W9J2BKJ6"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015140', '日志分析', '["ELK"]', 'SKILL', NULL, '["JC-12W9J2BKJ6"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015141', '故障应急响应', '[]', 'SKILL', NULL, '["JC-12W9J2BKJ6"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015142', '数据库运维备份', '[]', 'SKILL', NULL, '["JC-12W9J2BKJ6"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015143', '云平台运维', '[]', 'SKILL', NULL, '["JC-12W9J2BKJ6"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015144', '容量规划', '[]', 'METHOD', NULL, '["JC-12W9J2BKJ6"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015145', '系统安全加固', '[]', 'METHOD', NULL, '["JC-12W9J2BKJ6"]', 'STANDARD', NULL, 1, 2, '["960000013"]'),
  ('MED015146', 'SLA 可用性管理', '[]', 'METHOD', NULL, '["JC-12W9J2BKJ6"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015147', '灾备设计', '[]', 'METHOD', NULL, '["JC-12W9J2BKJ6"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015148', '高可用架构设计', '[]', 'METHOD', NULL, '["JC-12W9J2BKJ6"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015149', '性能容量评估', '[]', 'METHOD', NULL, '["JC-12W9J2BKJ6"]', 'LLM_GEN', NULL, 1, 2, NULL);
-- [REVIEW] TOL015137 Nginx 配置调优
-- [REVIEW] SK015139 监控告警体系建设
-- [REVIEW] SK015140 日志分析
-- [REVIEW] SK015141 故障应急响应
-- [REVIEW] SK015142 数据库运维备份
-- [REVIEW] SK015143 云平台运维
-- [REVIEW] MED015144 容量规划
-- [REVIEW] MED015146 SLA 可用性管理
-- [REVIEW] MED015147 灾备设计
-- [REVIEW] MED015148 高可用架构设计
-- [REVIEW] MED015149 性能容量评估
COMMIT;
-- BATCH: 行业 BOSS-001 互联网/AI × 职位 大数据开发工程师（职位码: JC-1UDWX7TBPV）| 2026-11-29 | 编码区间 MED015016~SK015162 | 来源清单 [960000006]MySQL 参考手册 [960000010]Apache Spark 官方文档 [960000012]Apache Kafka 官方文档 [960000014]Git 官方文档 [960000015]Linux man 手册 [960000018]Python 官方文档 | 覆盖: 新增 13/复用 8 | 缺口: 见 [REVIEW]
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('TOL015150', 'Hadoop 生态应用', '["Hadoop"]', 'TOOL', NULL, '["JC-1UDWX7TBPV"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('TOL015151', 'Spark 数据处理', '["Spark"]', 'TOOL', NULL, '["JC-1UDWX7TBPV"]', 'STANDARD', NULL, 1, 2, '["960000010"]'),
  ('TOL015152', 'Hive 数仓开发', '["Hive"]', 'TOOL', NULL, '["JC-1UDWX7TBPV"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015153', '数据仓库建模', '["数仓建模"]', 'METHOD', NULL, '["JC-1UDWX7TBPV"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('TOL015154', 'Flink 实时计算', '["Flink"]', 'TOOL', NULL, '["JC-1UDWX7TBPV"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015155', 'ETL 流程开发', '["ETL"]', 'SKILL', NULL, '["JC-1UDWX7TBPV"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('TOL015156', '任务调度平台', '["Airflow调度","调度系统"]', 'TOOL', NULL, '["JC-1UDWX7TBPV"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015157', '数据质量校验', '[]', 'METHOD', NULL, '["JC-1UDWX7TBPV"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015158', '维度建模', '[]', 'METHOD', NULL, '["JC-1UDWX7TBPV"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015159', '海量数据SQL调优', '[]', 'SKILL', NULL, '["JC-1UDWX7TBPV"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015160', '指标看板搭建', '["数据看板","BI看板"]', 'SKILL', NULL, '["JC-1UDWX7TBPV"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015161', '数据口径管理', '[]', 'METHOD', NULL, '["JC-1UDWX7TBPV"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015162', '数据可视化', '["可视化报表"]', 'SKILL', NULL, '["JC-1UDWX7TBPV"]', 'LLM_GEN', NULL, 1, 2, NULL);
-- [REVIEW] TOL015150 Hadoop 生态应用
-- [REVIEW] TOL015152 Hive 数仓开发
-- [REVIEW] MED015153 数据仓库建模
-- [REVIEW] TOL015154 Flink 实时计算
-- [REVIEW] SK015155 ETL 流程开发
-- [REVIEW] TOL015156 任务调度平台
-- [REVIEW] MED015157 数据质量校验
-- [REVIEW] MED015158 维度建模
-- [REVIEW] SK015159 海量数据SQL调优
-- [REVIEW] SK015160 指标看板搭建
-- [REVIEW] MED015161 数据口径管理
-- [REVIEW] SK015162 数据可视化
COMMIT;
-- BATCH: 行业 BOSS-001 互联网/AI × 职位 数据分析师（职位码: LI-PQ7J0E2GB）| 2026-11-29 | 编码区间 MED015004~MED015172 | 来源清单 [960000006]MySQL 参考手册 [960000018]Python 官方文档 | 覆盖: 新增 10/复用 13 | 缺口: 见 [REVIEW]
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED015163', '相关与回归分析', '["回归分析"]', 'METHOD', NULL, '["LI-PQ7J0E2GB"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015164', '漏斗分析', '[]', 'METHOD', NULL, '["LI-PQ7J0E2GB"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015165', '留存分析', '[]', 'METHOD', NULL, '["LI-PQ7J0E2GB"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015166', '用户分群', '["RFM模型","用户分群模型"]', 'METHOD', NULL, '["LI-PQ7J0E2GB"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015167', '归因分析', '[]', 'METHOD', NULL, '["LI-PQ7J0E2GB"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015168', '业务指标体系设计', '["指标体系设计"]', 'METHOD', NULL, '["LI-PQ7J0E2GB"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015169', '报表体系搭建', '[]', 'SKILL', NULL, '["LI-PQ7J0E2GB"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015170', '数据解读汇报', '["数据分析报告"]', 'SKILL', NULL, '["LI-PQ7J0E2GB"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015171', '用户分层运营', '["用户分层"]', 'METHOD', NULL, '["LI-PQ7J0E2GB"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015172', '转化率优化', '["CRO","转化优化"]', 'METHOD', NULL, '["LI-PQ7J0E2GB"]', 'LLM_GEN', NULL, 1, 2, NULL);
-- [REVIEW] MED015163 相关与回归分析
-- [REVIEW] MED015164 漏斗分析
-- [REVIEW] MED015165 留存分析
-- [REVIEW] MED015166 用户分群
-- [REVIEW] MED015167 归因分析
-- [REVIEW] MED015168 业务指标体系设计
-- [REVIEW] SK015169 报表体系搭建
-- [REVIEW] SK015170 数据解读汇报
-- [REVIEW] MED015171 用户分层运营
-- [REVIEW] MED015172 转化率优化
COMMIT;
-- BATCH: 行业 BOSS-001 互联网/AI × 职位 算法工程师（职位码: LI-ECBDJSEUX）| 2026-11-29 | 编码区间 MED015016~EXP015184 | 来源清单 [960000006]MySQL 参考手册 [960000014]Git 官方文档 [960000018]Python 官方文档 | 覆盖: 新增 12/复用 8 | 缺口: 见 [REVIEW]
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK015173', '机器学习算法', '["机器学习"]', 'SKILL', NULL, '["LI-ECBDJSEUX"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('TOL015174', '深度学习框架应用', '["PyTorch","TensorFlow"]', 'TOOL', NULL, '["LI-ECBDJSEUX"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015175', '特征工程', '[]', 'METHOD', NULL, '["LI-ECBDJSEUX"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015176', '模型训练调参', '["超参调优"]', 'METHOD', NULL, '["LI-ECBDJSEUX"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015177', '模型评估指标', '[]', 'METHOD', NULL, '["LI-ECBDJSEUX"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015178', '数据清洗', '[]', 'METHOD', NULL, '["LI-ECBDJSEUX"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015179', '不均衡样本处理', '[]', 'METHOD', NULL, '["LI-ECBDJSEUX"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015180', '论文复现', '["论文精读复现"]', 'METHOD', NULL, '["LI-ECBDJSEUX"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015181', '模型部署上线', '["模型部署"]', 'SKILL', NULL, '["LI-ECBDJSEUX"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015182', 'GPU 训练优化', '[]', 'SKILL', NULL, '["LI-ECBDJSEUX"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015183', '搜索排序算法', '[]', 'SKILL', NULL, '["LI-ECBDJSEUX"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('EXP015184', '两年算法研究经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"2年以上机器学习算法落地经验并有论文或专利成果"}', '["LI-ECBDJSEUX"]', 'LLM_GEN', NULL, 1, 2, NULL);
-- [REVIEW] SK015173 机器学习算法
-- [REVIEW] TOL015174 深度学习框架应用
-- [REVIEW] MED015175 特征工程
-- [REVIEW] MED015176 模型训练调参
-- [REVIEW] MED015177 模型评估指标
-- [REVIEW] MED015178 数据清洗
-- [REVIEW] MED015179 不均衡样本处理
-- [REVIEW] MED015180 论文复现
-- [REVIEW] SK015181 模型部署上线
-- [REVIEW] SK015182 GPU 训练优化
-- [REVIEW] SK015183 搜索排序算法
-- [REVIEW] EXP015184 两年算法研究经验
COMMIT;
-- BATCH: 行业 BOSS-001 互联网/AI × 职位 搜索算法工程师（职位码: YL-25JNRHZBVV）| 2026-11-29 | 编码区间 MED015017~SK015193 | 来源清单 [960000006]MySQL 参考手册 [960000018]Python 官方文档 | 覆盖: 新增 9/复用 11 | 缺口: 见 [REVIEW]
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK015185', 'Query 理解', '["查询理解"]', 'SKILL', NULL, '["YL-25JNRHZBVV"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015186', '中文分词技术', '[]', 'METHOD', NULL, '["YL-25JNRHZBVV"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015187', '向量检索', '["向量召回"]', 'METHOD', NULL, '["YL-25JNRHZBVV"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015188', '语义匹配', '[]', 'METHOD', NULL, '["YL-25JNRHZBVV"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015189', '点击率预估', '["CTR预估"]', 'METHOD', NULL, '["YL-25JNRHZBVV"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015190', 'Learning to Rank', '["LTR排序学习"]', 'METHOD', NULL, '["YL-25JNRHZBVV"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015191', '知识图谱应用', '[]', 'SKILL', NULL, '["YL-25JNRHZBVV"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015192', '搜索效果评估', '["NDCG评估"]', 'METHOD', NULL, '["YL-25JNRHZBVV"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015193', '倒排索引原理', '[]', 'SKILL', NULL, '["YL-25JNRHZBVV"]', 'LLM_GEN', NULL, 1, 2, NULL);
-- [REVIEW] SK015185 Query 理解
-- [REVIEW] MED015186 中文分词技术
-- [REVIEW] MED015187 向量检索
-- [REVIEW] MED015188 语义匹配
-- [REVIEW] MED015189 点击率预估
-- [REVIEW] MED015190 Learning to Rank
-- [REVIEW] SK015191 知识图谱应用
-- [REVIEW] MED015192 搜索效果评估
-- [REVIEW] SK015193 倒排索引原理
COMMIT;
-- BATCH: 行业 BOSS-001 互联网/AI × 职位 架构师（职位码: 51-M9BMN9CI5）| 2026-11-29 | 编码区间 MED015059~SK015201 | 来源清单 [960000008]Kubernetes 官方文档 [960000009]Redis 官方文档 [960000012]Apache Kafka 官方文档 | 覆盖: 新增 8/复用 13 | 缺口: 见 [REVIEW]
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK015194', '系统架构设计', '[]', 'SKILL', NULL, '["51-M9BMN9CI5"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015195', '技术选型评估', '[]', 'METHOD', NULL, '["51-M9BMN9CI5"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015196', '分布式一致性设计', '["CAP理论应用"]', 'METHOD', NULL, '["51-M9BMN9CI5"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015197', '架构评审', '[]', 'METHOD', NULL, '["51-M9BMN9CI5"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015198', '中间件选型', '[]', 'METHOD', NULL, '["51-M9BMN9CI5"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015199', '领域驱动设计', '["DDD"]', 'METHOD', NULL, '["51-M9BMN9CI5"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015200', '技术债管理', '[]', 'METHOD', NULL, '["51-M9BMN9CI5"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015201', '架构决策记录', '[]', 'SKILL', NULL, '["51-M9BMN9CI5"]', 'LLM_GEN', NULL, 1, 2, NULL);
-- [REVIEW] SK015194 系统架构设计
-- [REVIEW] MED015195 技术选型评估
-- [REVIEW] MED015196 分布式一致性设计
-- [REVIEW] MED015197 架构评审
-- [REVIEW] MED015198 中间件选型
-- [REVIEW] MED015199 领域驱动设计
-- [REVIEW] MED015200 技术债管理
-- [REVIEW] SK015201 架构决策记录
COMMIT;
-- BATCH: 行业 BOSS-001 互联网/AI × 职位 技术总监（职位码: 51-1BS4KC2QWH）| 2026-11-29 | 编码区间 SK015021~EXP015213 | 来源清单 [960000011]Scrum 指南 | 覆盖: 新增 12/复用 8 | 缺口: 见 [REVIEW]
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK015202', '技术战略规划', '[]', 'SKILL', NULL, '["51-1BS4KC2QWH"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015203', '研发团队管理', '[]', 'SKILL', NULL, '["51-1BS4KC2QWH"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015204', '研发流程规范制定', '[]', 'METHOD', NULL, '["51-1BS4KC2QWH"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015205', '技术招聘面试', '[]', 'SKILL', NULL, '["51-1BS4KC2QWH"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015206', '代码质量管控', '[]', 'METHOD', NULL, '["51-1BS4KC2QWH"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015207', '研发效能提升', '[]', 'METHOD', NULL, '["51-1BS4KC2QWH"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015208', '技术预算管理', '[]', 'METHOD', NULL, '["51-1BS4KC2QWH"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015209', '关键技术决策', '[]', 'METHOD', NULL, '["51-1BS4KC2QWH"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015210', '敏捷开发管理', '["Scrum","敏捷开发"]', 'METHOD', NULL, '["51-1BS4KC2QWH"]', 'STANDARD', NULL, 1, 2, '["960000011"]'),
  ('MED015211', '项目风险管理', '["风险管控"]', 'METHOD', NULL, '["51-1BS4KC2QWH"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015212', '研发资源协调', '["资源协调"]', 'SKILL', NULL, '["51-1BS4KC2QWH"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('EXP015213', '八年技术管理经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"8年以上研发经验且管理过30人以上研发团队"}', '["51-1BS4KC2QWH"]', 'LLM_GEN', NULL, 1, 2, NULL);
-- [REVIEW] SK015202 技术战略规划
-- [REVIEW] SK015203 研发团队管理
-- [REVIEW] MED015204 研发流程规范制定
-- [REVIEW] SK015205 技术招聘面试
-- [REVIEW] MED015206 代码质量管控
-- [REVIEW] MED015207 研发效能提升
-- [REVIEW] MED015208 技术预算管理
-- [REVIEW] MED015209 关键技术决策
-- [REVIEW] MED015211 项目风险管理
-- [REVIEW] SK015212 研发资源协调
-- [REVIEW] EXP015213 八年技术管理经验
COMMIT;
-- BATCH: 行业 BOSS-001 互联网/AI × 职位 UI设计师（职位码: 51-1NIIXNWLFX）| 2026-11-29 | 编码区间 MED015012~EXP015227 | 来源清单 [960000017]Figma 帮助中心 [960000019]WCAG 2.1 无障碍指南 | 覆盖: 新增 14/复用 6 | 缺口: 见 [REVIEW]
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED015214', '设计规范制定', '["设计系统","Design System"]', 'METHOD', NULL, '["51-1NIIXNWLFX"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015215', '图标设计', '[]', 'SKILL', NULL, '["51-1NIIXNWLFX"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015216', '切图标注', '[]', 'SKILL', NULL, '["51-1NIIXNWLFX"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015217', '移动端界面设计', '[]', 'SKILL', NULL, '["51-1NIIXNWLFX"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015218', '运营图设计', '["Banner设计","活动页设计"]', 'SKILL', NULL, '["51-1NIIXNWLFX"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015219', '组件化设计', '["组件库设计"]', 'METHOD', NULL, '["51-1NIIXNWLFX"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('TOL015220', 'Figma 设计工具', '["Figma","Sketch"]', 'TOOL', NULL, '["51-1NIIXNWLFX"]', 'STANDARD', NULL, 1, 2, '["960000017"]'),
  ('TOL015221', '图像处理软件应用', '["Photoshop","PS修图"]', 'TOOL', NULL, '["51-1NIIXNWLFX"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015222', '线框图绘制', '["低保真原型"]', 'SKILL', NULL, '["51-1NIIXNWLFX"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015223', '品牌调性把握', '[]', 'SKILL', NULL, '["51-1NIIXNWLFX"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015224', '色彩搭配', '[]', 'SKILL', NULL, '["51-1NIIXNWLFX"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015225', '版式设计', '[]', 'SKILL', NULL, '["51-1NIIXNWLFX"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015226', '素材版权合规', '["版权合规"]', 'SKILL', NULL, '["51-1NIIXNWLFX"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('EXP015227', '三年UI设计经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"3年以上UI设计经验并有已上线App作品"}', '["51-1NIIXNWLFX"]', 'LLM_GEN', NULL, 1, 2, NULL);
-- [REVIEW] MED015214 设计规范制定
-- [REVIEW] SK015215 图标设计
-- [REVIEW] SK015216 切图标注
-- [REVIEW] SK015217 移动端界面设计
-- [REVIEW] SK015218 运营图设计
-- [REVIEW] MED015219 组件化设计
-- [REVIEW] TOL015221 图像处理软件应用
-- [REVIEW] SK015222 线框图绘制
-- [REVIEW] SK015223 品牌调性把握
-- [REVIEW] SK015224 色彩搭配
-- [REVIEW] SK015225 版式设计
-- [REVIEW] SK015226 素材版权合规
-- [REVIEW] EXP015227 三年UI设计经验
COMMIT;
-- BATCH: 行业 BOSS-001 互联网/AI × 职位 交互设计师（职位码: LI-1NVGYNOM0O）| 2026-11-29 | 编码区间 SK015006~MED015231 | 来源清单 [960000019]WCAG 2.1 无障碍指南 | 覆盖: 新增 4/复用 16 | 缺口: 见 [REVIEW]
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED015228', '信息架构设计', '[]', 'METHOD', NULL, '["LI-1NVGYNOM0O"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015229', '交互文档撰写', '[]', 'SKILL', NULL, '["LI-1NVGYNOM0O"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015230', '动效设计基础', '["微动效设计"]', 'SKILL', NULL, '["LI-1NVGYNOM0O"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015231', '多端交互适配', '[]', 'METHOD', NULL, '["LI-1NVGYNOM0O"]', 'LLM_GEN', NULL, 1, 2, NULL);
-- [REVIEW] MED015228 信息架构设计
-- [REVIEW] SK015229 交互文档撰写
-- [REVIEW] SK015230 动效设计基础
-- [REVIEW] MED015231 多端交互适配
COMMIT;
-- BATCH: 行业 BOSS-001 互联网/AI × 职位 视觉设计师（职位码: 51-1406034J5J）| 2026-11-29 | 编码区间 SK015095~MED015239 | 来源清单 [960000017]Figma 帮助中心 | 覆盖: 新增 8/复用 12 | 缺口: 见 [REVIEW]
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK015232', '品牌视觉设计', '["VI设计","品牌设计"]', 'SKILL', NULL, '["51-1406034J5J"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015233', '海报设计', '[]', 'SKILL', NULL, '["51-1406034J5J"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015234', '插画绘制', '[]', 'SKILL', NULL, '["51-1406034J5J"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015235', '创意提案', '[]', 'SKILL', NULL, '["51-1406034J5J"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015236', '动效制作', '["AE动效"]', 'SKILL', NULL, '["51-1406034J5J"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015237', '字体设计', '[]', 'SKILL', NULL, '["51-1406034J5J"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015238', '内容合规审核', '["内容审核"]', 'SKILL', NULL, '["51-1406034J5J"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015239', '内容选题策划', '[]', 'METHOD', NULL, '["51-1406034J5J"]', 'LLM_GEN', NULL, 1, 2, NULL);
-- [REVIEW] SK015232 品牌视觉设计
-- [REVIEW] SK015233 海报设计
-- [REVIEW] SK015234 插画绘制
-- [REVIEW] SK015235 创意提案
-- [REVIEW] SK015236 动效制作
-- [REVIEW] SK015237 字体设计
-- [REVIEW] SK015238 内容合规审核
-- [REVIEW] MED015239 内容选题策划
COMMIT;
-- BATCH: 行业 BOSS-001 互联网/AI × 职位 用户运营（职位码: JC-1VFQOMXKJ2）| 2026-11-29 | 编码区间 MED015011~SK015252 | 来源清单 无（LLM_GEN 为主） | 覆盖: 新增 13/复用 9 | 缺口: 见 [REVIEW]
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED015240', '用户生命周期管理', '[]', 'METHOD', NULL, '["JC-1VFQOMXKJ2"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015241', '社群运营', '["社区运营","私域社群"]', 'SKILL', NULL, '["JC-1VFQOMXKJ2"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015242', '激励体系设计', '["积分体系","会员体系设计"]', 'METHOD', NULL, '["JC-1VFQOMXKJ2"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015243', '用户促活召回', '["用户召回","促活"]', 'METHOD', NULL, '["JC-1VFQOMXKJ2"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015244', '客诉处理', '["投诉处理"]', 'SKILL', NULL, '["JC-1VFQOMXKJ2"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015245', '用户满意度调研', '["满意度调研","CSAT"]', 'METHOD', NULL, '["JC-1VFQOMXKJ2"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015246', '私域流量运营', '["私域运营"]', 'SKILL', NULL, '["JC-1VFQOMXKJ2"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015247', '种子用户运营', '[]', 'METHOD', NULL, '["JC-1VFQOMXKJ2"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015248', '留存率提升', '["留存优化"]', 'METHOD', NULL, '["JC-1VFQOMXKJ2"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015249', '运营活动策划', '["活动策划"]', 'SKILL', NULL, '["JC-1VFQOMXKJ2"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015250', '文案撰写', '["文案写作"]', 'SKILL', NULL, '["JC-1VFQOMXKJ2"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015251', 'KOL 管理', '["达人运营","KOL运营"]', 'SKILL', NULL, '["JC-1VFQOMXKJ2"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015252', '舆情监控', '["舆情监测"]', 'SKILL', NULL, '["JC-1VFQOMXKJ2"]', 'LLM_GEN', NULL, 1, 2, NULL);
-- [REVIEW] MED015240 用户生命周期管理
-- [REVIEW] SK015241 社群运营
-- [REVIEW] MED015242 激励体系设计
-- [REVIEW] MED015243 用户促活召回
-- [REVIEW] SK015244 客诉处理
-- [REVIEW] MED015245 用户满意度调研
-- [REVIEW] SK015246 私域流量运营
-- [REVIEW] MED015247 种子用户运营
-- [REVIEW] MED015248 留存率提升
-- [REVIEW] SK015249 运营活动策划
-- [REVIEW] SK015250 文案撰写
-- [REVIEW] SK015251 KOL 管理
-- [REVIEW] SK015252 舆情监控
COMMIT;
-- BATCH: 行业 BOSS-001 互联网/AI × 职位 产品运营（职位码: JC-2IBHTVJFV）| 2026-11-29 | 编码区间 MED015004~MED015256 | 来源清单 无（LLM_GEN 为主） | 覆盖: 新增 4/复用 17 | 缺口: 见 [REVIEW]
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED015253', '应用商店优化', '["ASO"]', 'METHOD', NULL, '["JC-2IBHTVJFV"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015254', '功能上线推广', '[]', 'METHOD', NULL, '["JC-2IBHTVJFV"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015255', '渠道效果评估', '["渠道分析"]', 'SKILL', NULL, '["JC-2IBHTVJFV"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015256', '产品使用引导设计', '["新手引导设计"]', 'METHOD', NULL, '["JC-2IBHTVJFV"]', 'LLM_GEN', NULL, 1, 2, NULL);
-- [REVIEW] MED015253 应用商店优化
-- [REVIEW] MED015254 功能上线推广
-- [REVIEW] SK015255 渠道效果评估
-- [REVIEW] MED015256 产品使用引导设计
COMMIT;
-- BATCH: 行业 BOSS-001 互联网/AI × 职位 内容运营（职位码: 51-268I3M8IKN）| 2026-11-29 | 编码区间 MED015017~SK015266 | 来源清单 无（LLM_GEN 为主） | 覆盖: 新增 10/复用 11 | 缺口: 见 [REVIEW]
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK015257', '图文排版编辑', '[]', 'SKILL', NULL, '["51-268I3M8IKN"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015258', '内容分发管理', '["分发渠道管理"]', 'SKILL', NULL, '["51-268I3M8IKN"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015259', '热点追踪借势', '["热点营销"]', 'METHOD', NULL, '["51-268I3M8IKN"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015260', '内容数据复盘', '[]', 'METHOD', NULL, '["51-268I3M8IKN"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015261', 'UGC 激励', '["UGC运营"]', 'METHOD', NULL, '["51-268I3M8IKN"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015262', '专题策划', '[]', 'METHOD', NULL, '["51-268I3M8IKN"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015263', '标题优化', '[]', 'SKILL', NULL, '["51-268I3M8IKN"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015264', '短视频运营', '[]', 'SKILL', NULL, '["51-268I3M8IKN"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015265', '直播运营', '["直播间运营"]', 'SKILL', NULL, '["51-268I3M8IKN"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015266', '平台规则研究', '["平台算法研究"]', 'SKILL', NULL, '["51-268I3M8IKN"]', 'LLM_GEN', NULL, 1, 2, NULL);
-- [REVIEW] SK015257 图文排版编辑
-- [REVIEW] SK015258 内容分发管理
-- [REVIEW] MED015259 热点追踪借势
-- [REVIEW] MED015260 内容数据复盘
-- [REVIEW] MED015261 UGC 激励
-- [REVIEW] MED015262 专题策划
-- [REVIEW] SK015263 标题优化
-- [REVIEW] SK015264 短视频运营
-- [REVIEW] SK015265 直播运营
-- [REVIEW] SK015266 平台规则研究
COMMIT;
-- BATCH: 行业 BOSS-001 互联网/AI × 职位 新媒体运营（职位码: 51-HZBGBKHUP）| 2026-11-29 | 编码区间 SK015160~SK015272 | 来源清单 无（LLM_GEN 为主） | 覆盖: 新增 6/复用 15 | 缺口: 见 [REVIEW]
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK015267', '新媒体账号运营', '["公众号运营","账号运营"]', 'SKILL', NULL, '["51-HZBGBKHUP"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015268', '粉丝互动维护', '["粉丝运营"]', 'SKILL', NULL, '["51-HZBGBKHUP"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015269', '内容日历规划', '["内容排期"]', 'METHOD', NULL, '["51-HZBGBKHUP"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015270', '涨粉策略', '[]', 'METHOD', NULL, '["51-HZBGBKHUP"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015271', '评论互动管理', '[]', 'SKILL', NULL, '["51-HZBGBKHUP"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015272', '短视频剪辑', '["视频剪辑"]', 'SKILL', NULL, '["51-HZBGBKHUP"]', 'LLM_GEN', NULL, 1, 2, NULL);
-- [REVIEW] SK015267 新媒体账号运营
-- [REVIEW] SK015268 粉丝互动维护
-- [REVIEW] MED015269 内容日历规划
-- [REVIEW] MED015270 涨粉策略
-- [REVIEW] SK015271 评论互动管理
-- [REVIEW] SK015272 短视频剪辑
COMMIT;
-- BATCH: 行业 BOSS-001 互联网/AI × 职位 社区运营（职位码: FJ-ILEC7P4EU）| 2026-11-29 | 编码区间 SK015038~MED015275 | 来源清单 无（LLM_GEN 为主） | 覆盖: 新增 3/复用 18 | 缺口: 见 [REVIEW]
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED015273', '社区氛围维护', '[]', 'METHOD', NULL, '["FJ-ILEC7P4EU"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015274', '社区规则制定', '[]', 'METHOD', NULL, '["FJ-ILEC7P4EU"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015275', '话题策划', '[]', 'METHOD', NULL, '["FJ-ILEC7P4EU"]', 'LLM_GEN', NULL, 1, 2, NULL);
-- [REVIEW] MED015273 社区氛围维护
-- [REVIEW] MED015274 社区规则制定
-- [REVIEW] MED015275 话题策划
COMMIT;
-- BATCH: 行业 BOSS-001 互联网/AI × 职位 数据运营（职位码: 51-1YYNL8AFC6）| 2026-11-29 | 编码区间 MED015017~MED015277 | 来源清单 [960000006]MySQL 参考手册 | 覆盖: 新增 2/复用 19 | 缺口: 见 [REVIEW]
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK015276', '运营数据分析', '[]', 'SKILL', NULL, '["51-1YYNL8AFC6"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015277', '渠道数据对账', '[]', 'METHOD', NULL, '["51-1YYNL8AFC6"]', 'LLM_GEN', NULL, 1, 2, NULL);
-- [REVIEW] SK015276 运营数据分析
-- [REVIEW] MED015277 渠道数据对账
COMMIT;
-- BATCH: 行业 BOSS-001 互联网/AI × 职位 用户增长（职位码: JC-10VF8KD6OY）| 2026-11-29 | 编码区间 MED015017~MED015283 | 来源清单 [960000006]MySQL 参考手册 | 覆盖: 新增 6/复用 15 | 缺口: 见 [REVIEW]
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED015278', '增长模型搭建', '["AARRR模型"]', 'METHOD', NULL, '["JC-10VF8KD6OY"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015279', '裂变活动设计', '["裂变增长"]', 'METHOD', NULL, '["JC-10VF8KD6OY"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015280', '获客成本优化', '["CAC优化"]', 'METHOD', NULL, '["JC-10VF8KD6OY"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015281', '病毒系数分析', '["K因子分析"]', 'METHOD', NULL, '["JC-10VF8KD6OY"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015282', '增长瓶颈诊断', '[]', 'METHOD', NULL, '["JC-10VF8KD6OY"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015283', '落地页优化', '[]', 'METHOD', NULL, '["JC-10VF8KD6OY"]', 'LLM_GEN', NULL, 1, 2, NULL);
-- [REVIEW] MED015278 增长模型搭建
-- [REVIEW] MED015279 裂变活动设计
-- [REVIEW] MED015280 获客成本优化
-- [REVIEW] MED015281 病毒系数分析
-- [REVIEW] MED015282 增长瓶颈诊断
-- [REVIEW] MED015283 落地页优化
COMMIT;
-- BATCH: 行业 BOSS-001 互联网/AI × 职位 广告优化师（职位码: JC-1P1YGMP50）| 2026-11-29 | 编码区间 MED015017~MED015291 | 来源清单 [960000006]MySQL 参考手册 | 覆盖: 新增 8/复用 13 | 缺口: 见 [REVIEW]
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK015284', '信息流广告投放', '["信息流投放"]', 'SKILL', NULL, '["JC-1P1YGMP50"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015285', '竞价出价策略', '["竞价策略"]', 'METHOD', NULL, '["JC-1P1YGMP50"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015286', '广告预算管理', '[]', 'METHOD', NULL, '["JC-1P1YGMP50"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015287', '广告素材测试', '["素材AB测试"]', 'METHOD', NULL, '["JC-1P1YGMP50"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015288', '定向人群策略', '["人群定向"]', 'METHOD', NULL, '["JC-1P1YGMP50"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015289', '点击率优化', '["CTR优化"]', 'SKILL', NULL, '["JC-1P1YGMP50"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015290', '投放数据复盘', '[]', 'METHOD', NULL, '["JC-1P1YGMP50"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015291', '广告反作弊识别', '[]', 'METHOD', NULL, '["JC-1P1YGMP50"]', 'LLM_GEN', NULL, 1, 2, NULL);
-- [REVIEW] SK015284 信息流广告投放
-- [REVIEW] MED015285 竞价出价策略
-- [REVIEW] MED015286 广告预算管理
-- [REVIEW] MED015287 广告素材测试
-- [REVIEW] MED015288 定向人群策略
-- [REVIEW] SK015289 点击率优化
-- [REVIEW] MED015290 投放数据复盘
-- [REVIEW] MED015291 广告反作弊识别
COMMIT;
-- BATCH: 行业 BOSS-001 互联网/AI × 职位 SEO专员（职位码: FJ-1KRDQ6OSXM）| 2026-11-29 | 编码区间 MED015004~MED015298 | 来源清单 [960000003]MDN Web Docs 开发者文档 [960000020]Google 搜索中心文档(SEO) | 覆盖: 新增 7/复用 14 | 缺口: 见 [REVIEW]
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED015292', '关键词研究', '["关键词挖掘"]', 'METHOD', NULL, '["FJ-1KRDQ6OSXM"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015293', '站内优化', '["TDK优化"]', 'METHOD', NULL, '["FJ-1KRDQ6OSXM"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015294', '外链建设', '[]', 'METHOD', NULL, '["FJ-1KRDQ6OSXM"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015295', '搜索引擎收录优化', '["收录优化"]', 'METHOD', NULL, '["FJ-1KRDQ6OSXM"]', 'STANDARD', NULL, 1, 2, '["960000020"]'),
  ('MED015296', '网站结构优化', '[]', 'METHOD', NULL, '["FJ-1KRDQ6OSXM"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015297', 'SEO 效果监测', '[]', 'SKILL', NULL, '["FJ-1KRDQ6OSXM"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015298', '移动SEO优化', '[]', 'METHOD', NULL, '["FJ-1KRDQ6OSXM"]', 'LLM_GEN', NULL, 1, 2, NULL);
-- [REVIEW] MED015292 关键词研究
-- [REVIEW] MED015293 站内优化
-- [REVIEW] MED015294 外链建设
-- [REVIEW] MED015296 网站结构优化
-- [REVIEW] SK015297 SEO 效果监测
-- [REVIEW] MED015298 移动SEO优化
COMMIT;
-- BATCH: 行业 BOSS-001 互联网/AI × 职位 项目经理（职位码: LI-ZS97P3RMF）| 2026-11-29 | 编码区间 MED015008~EXP015306 | 来源清单 [960000011]Scrum 指南 | 覆盖: 新增 8/复用 12 | 缺口: 见 [REVIEW]
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED015299', '项目计划制定', '["项目排期","WBS分解"]', 'METHOD', NULL, '["LI-ZS97P3RMF"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015300', '需求变更控制', '[]', 'METHOD', NULL, '["LI-ZS97P3RMF"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015301', '干系人管理', '["干系人沟通"]', 'SKILL', NULL, '["LI-ZS97P3RMF"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015302', '项目进度跟踪', '["进度管理"]', 'SKILL', NULL, '["LI-ZS97P3RMF"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015303', '项目复盘', '["复盘会组织"]', 'METHOD', NULL, '["LI-ZS97P3RMF"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015304', '里程碑管理', '[]', 'METHOD', NULL, '["LI-ZS97P3RMF"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015305', '项目文档管理', '[]', 'METHOD', NULL, '["LI-ZS97P3RMF"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('EXP015306', '三年项目管理经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"3年以上互联网项目管理经验，主导过10人以上跨职能项目"}', '["LI-ZS97P3RMF"]', 'LLM_GEN', NULL, 1, 2, NULL);
-- [REVIEW] MED015299 项目计划制定
-- [REVIEW] MED015300 需求变更控制
-- [REVIEW] SK015301 干系人管理
-- [REVIEW] SK015302 项目进度跟踪
-- [REVIEW] MED015303 项目复盘
-- [REVIEW] MED015304 里程碑管理
-- [REVIEW] MED015305 项目文档管理
-- [REVIEW] EXP015306 三年项目管理经验
COMMIT;
-- BATCH: 行业 BOSS-001 互联网/AI × 职位 售前解决方案经理（职位码: JC-ELRETYUDN）| 2026-11-29 | 编码区间 SK015001~SK015315 | 来源清单 无（LLM_GEN 为主） | 覆盖: 新增 9/复用 11 | 缺口: 见 [REVIEW]
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK015307', '解决方案设计', '[]', 'SKILL', NULL, '["JC-ELRETYUDN"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015308', '投标书撰写', '["标书撰写","投标方案"]', 'SKILL', NULL, '["JC-ELRETYUDN"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015309', '客户需求挖掘', '["销售需求挖掘"]', 'SKILL', NULL, '["JC-ELRETYUDN"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015310', '产品演示讲解', '["产品Demo演示"]', 'SKILL', NULL, '["JC-ELRETYUDN"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015311', '技术方案宣讲', '[]', 'SKILL', NULL, '["JC-ELRETYUDN"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015312', '商务谈判支持', '[]', 'METHOD', NULL, '["JC-ELRETYUDN"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015313', '客户关系维护', '[]', 'SKILL', NULL, '["JC-ELRETYUDN"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015314', '招投标流程管理', '["招投标"]', 'METHOD', NULL, '["JC-ELRETYUDN"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015315', '行业解决方案沉淀', '[]', 'SKILL', NULL, '["JC-ELRETYUDN"]', 'LLM_GEN', NULL, 1, 2, NULL);
-- [REVIEW] SK015307 解决方案设计
-- [REVIEW] SK015308 投标书撰写
-- [REVIEW] SK015309 客户需求挖掘
-- [REVIEW] SK015310 产品演示讲解
-- [REVIEW] SK015311 技术方案宣讲
-- [REVIEW] MED015312 商务谈判支持
-- [REVIEW] SK015313 客户关系维护
-- [REVIEW] MED015314 招投标流程管理
-- [REVIEW] SK015315 行业解决方案沉淀
COMMIT;
-- BATCH: 行业 BOSS-001 互联网/AI × 职位 客服（职位码: 51-K0MDZOS5R）| 2026-11-29 | 编码区间 SK015021~MED015324 | 来源清单 [960000006]MySQL 参考手册 | 覆盖: 新增 9/复用 11 | 缺口: 见 [REVIEW]
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK015316', '在线客服接待', '["在线咨询接待"]', 'SKILL', NULL, '["51-K0MDZOS5R"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015317', '工单系统操作', '["工单处理"]', 'SKILL', NULL, '["51-K0MDZOS5R"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015318', '服务话术规范', '["客服话术"]', 'SKILL', NULL, '["51-K0MDZOS5R"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015319', '情绪安抚技巧', '["客户情绪安抚"]', 'SKILL', NULL, '["51-K0MDZOS5R"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015320', '多任务并行处理', '[]', 'SKILL', NULL, '["51-K0MDZOS5R"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015321', '服务质检标准', '["客服质检"]', 'METHOD', NULL, '["51-K0MDZOS5R"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015322', '客户信息登记', '[]', 'SKILL', NULL, '["51-K0MDZOS5R"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015323', 'FAQ 知识库维护', '["FAQ维护","常见问题库"]', 'SKILL', NULL, '["51-K0MDZOS5R"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015324', '疑难问题升级处理', '["工单升级"]', 'METHOD', NULL, '["51-K0MDZOS5R"]', 'LLM_GEN', NULL, 1, 2, NULL);
-- [REVIEW] SK015316 在线客服接待
-- [REVIEW] SK015317 工单系统操作
-- [REVIEW] SK015318 服务话术规范
-- [REVIEW] SK015319 情绪安抚技巧
-- [REVIEW] SK015320 多任务并行处理
-- [REVIEW] MED015321 服务质检标准
-- [REVIEW] SK015322 客户信息登记
-- [REVIEW] SK015323 FAQ 知识库维护
-- [REVIEW] MED015324 疑难问题升级处理
COMMIT;
-- BATCH: 行业 BOSS-001 互联网/AI × 职位 技术文档工程师（职位码: 51-LSPM8WURI）| 2026-11-29 | 编码区间 MED015015~TOL015332 | 来源清单 [960000003]MDN Web Docs 开发者文档 [960000014]Git 官方文档 | 覆盖: 新增 8/复用 12 | 缺口: 见 [REVIEW]
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK015325', 'API 文档编写', '["接口文档编写"]', 'SKILL', NULL, '["51-LSPM8WURI"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015326', '技术文档撰写规范', '["文档规范"]', 'METHOD', NULL, '["51-LSPM8WURI"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015327', '架构图绘制', '["技术架构图"]', 'SKILL', NULL, '["51-LSPM8WURI"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015328', '文档版本管理', '[]', 'METHOD', NULL, '["51-LSPM8WURI"]', 'STANDARD', NULL, 1, 2, '["960000014"]'),
  ('MED015329', '术语表维护', '[]', 'METHOD', NULL, '["51-LSPM8WURI"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015330', '文档国际化', '["文档多语言"]', 'SKILL', NULL, '["51-LSPM8WURI"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015331', '发布说明编写', '["Release Notes"]', 'SKILL', NULL, '["51-LSPM8WURI"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('TOL015332', 'Markdown 排版', '["Markdown"]', 'TOOL', NULL, '["51-LSPM8WURI"]', 'LLM_GEN', NULL, 1, 2, NULL);
-- [REVIEW] SK015325 API 文档编写
-- [REVIEW] MED015326 技术文档撰写规范
-- [REVIEW] SK015327 架构图绘制
-- [REVIEW] MED015329 术语表维护
-- [REVIEW] SK015330 文档国际化
-- [REVIEW] SK015331 发布说明编写
-- [REVIEW] TOL015332 Markdown 排版
COMMIT;
-- kb_skill 技能词表批量数据，由词表构建 Agent 追加

SET NAMES utf8mb4;

-- 行业: BOSS-001 互联网/AI（根）| Agent N1 | 2026-11-29

-- 来源登记: [960000001] 计算机软件测试员国家职业技能标准 | 人力资源社会保障部·技能人才评价工作网 | https://www.osta.org.cn/zcwj/attachment/20240325_12.pdf

-- 来源登记: [960000002] 计算机程序设计员国家职业技能标准(职业代码4-04-05-01) | 人力资源社会保障部·技能人才评价工作网 | https://www.osta.org.cn/skillStandard

-- 来源登记: [960000003] MDN Web Docs 开发者文档 | Mozilla | https://developer.mozilla.org/zh-CN/

-- 来源登记: [960000004] Android Developers 官方文档 | Google | https://developer.android.com/docs

-- 来源登记: [960000005] Java SE 官方文档 | Oracle | https://docs.oracle.com/en/java/javase/21/

-- 来源登记: [960000006] MySQL 参考手册 | Oracle | https://dev.mysql.com/doc/

-- 来源登记: [960000007] Docker 官方文档 | Docker Inc | https://docs.docker.com/

-- 来源登记: [960000008] Kubernetes 官方文档 | CNCF | https://kubernetes.io/zh-cn/docs/

-- 来源登记: [960000009] Redis 官方文档 | Redis Ltd | https://redis.io/docs/

-- 来源登记: [960000010] Apache Spark 官方文档 | Apache 软件基金会 | https://spark.apache.org/docs/latest/

-- 来源登记: [960000011] Scrum 指南 | Scrum.org | https://scrumguides.org/

-- 来源登记: [960000012] Apache Kafka 官方文档 | Apache 软件基金会 | https://kafka.apache.org/documentation/

-- 来源登记: [960000013] OWASP Web 安全测试指南 | OWASP 基金会 | https://owasp.org/www-project-web-security-testing-guide/

-- 来源登记: [960000014] Git 官方文档 | Software Freedom Conservancy | https://git-scm.com/doc

-- 来源登记: [960000015] Linux man 手册 | kernel.org | https://man7.org/linux/man-pages/

-- 来源登记: [960000016] Apple Developer 官方文档 | Apple | https://developer.apple.com/documentation/

-- 来源登记: [960000017] Figma 帮助中心 | Figma Inc | https://help.figma.com/

-- 来源登记: [960000018] Python 官方文档 | Python 软件基金会 | https://docs.python.org/zh-cn/3/

-- 来源登记: [960000019] WCAG 2.1 无障碍指南 | W3C | https://www.w3.org/TR/WCAG21/

-- 来源登记: [960000020] Google 搜索中心文档(SEO) | Google | https://developers.google.com/search/docs

-- BATCH: 行业 BOSS-001 互联网/AI × 职位 互联网产品经理（职位码: JC-1ASG28TM44）| 2026-11-29 | 编码区间 SK015001~EXP015024 | 来源清单 无（LLM_GEN 为主） | 覆盖: 新增 24/复用 0 | 缺口: 见 [REVIEW]

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK015001', '需求分析方法', '["需求分析"]', 'SKILL', NULL, '["JC-1ASG28TM44"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015002', 'PRD 文档撰写', '["产品需求文档","PRD写作"]', 'SKILL', NULL, '["JC-1ASG28TM44"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015003', '商业需求文档撰写', '["BRD写作","商业需求文档"]', 'SKILL', NULL, '["JC-1ASG28TM44"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015004', '竞品分析', '["竞争对手分析","竞品调研"]', 'METHOD', NULL, '["JC-1ASG28TM44"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015005', '产品规划', '[]', 'METHOD', NULL, '["JC-1ASG28TM44"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015006', '产品原型设计', '["原型图","交互原型"]', 'SKILL', NULL, '["JC-1ASG28TM44"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('TOL015007', 'Axure 原型工具', '["Axure RP"]', 'TOOL', NULL, '["JC-1ASG28TM44"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015008', '需求评审', '[]', 'METHOD', NULL, '["JC-1ASG28TM44"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015009', '需求池管理', '["需求管理"]', 'METHOD', NULL, '["JC-1ASG28TM44"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015010', '功能优先级排序', '["KANO模型","需求优先级评估"]', 'METHOD', NULL, '["JC-1ASG28TM44"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015011', '用户画像构建', '["用户画像","Persona"]', 'METHOD', NULL, '["JC-1ASG28TM44"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015012', '用户旅程地图', '["用户旅程"]', 'METHOD', NULL, '["JC-1ASG28TM44"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015013', 'MVP 定义', '["最小可行产品","MVP"]', 'METHOD', NULL, '["JC-1ASG28TM44"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015014', '产品生命周期管理', '[]', 'SKILL', NULL, '["JC-1ASG28TM44"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015015', '版本迭代管理', '["迭代规划"]', 'METHOD', NULL, '["JC-1ASG28TM44"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015016', '数据埋点设计', '["埋点方案"]', 'METHOD', NULL, '["JC-1ASG28TM44"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015017', 'A/B 测试设计', '["AB测试","分组实验设计"]', 'METHOD', NULL, '["JC-1ASG28TM44"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015018', '产品数据分析', '[]', 'SKILL', NULL, '["JC-1ASG28TM44"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015019', '商业模式设计', '["盈利模式设计"]', 'SKILL', NULL, '["JC-1ASG28TM44"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015020', '产品路线图制定', '["Roadmap规划"]', 'SKILL', NULL, '["JC-1ASG28TM44"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015021', '跨部门协作沟通', '["跨团队协作"]', 'SKILL', NULL, '["JC-1ASG28TM44"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015022', '用户需求调研', '["需求调研"]', 'METHOD', NULL, '["JC-1ASG28TM44"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015023', '产品验收', '["UAT验收","产品验收测试"]', 'METHOD', NULL, '["JC-1ASG28TM44"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('EXP015024', '五年互联网产品经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"5年以上互联网产品策划经验，独立负责过完整产品线"}', '["JC-1ASG28TM44"]', 'LLM_GEN', NULL, 1, 2, NULL);

-- [REVIEW] SK015001 需求分析方法

-- [REVIEW] SK015002 PRD 文档撰写

-- [REVIEW] SK015003 商业需求文档撰写

-- [REVIEW] MED015004 竞品分析

-- [REVIEW] MED015005 产品规划

-- [REVIEW] SK015006 产品原型设计

-- [REVIEW] TOL015007 Axure 原型工具

-- [REVIEW] MED015008 需求评审

-- [REVIEW] MED015009 需求池管理

-- [REVIEW] MED015010 功能优先级排序

-- [REVIEW] MED015011 用户画像构建

-- [REVIEW] MED015012 用户旅程地图

-- [REVIEW] MED015013 MVP 定义

-- [REVIEW] SK015014 产品生命周期管理

-- [REVIEW] MED015015 版本迭代管理

-- [REVIEW] MED015016 数据埋点设计

-- [REVIEW] MED015017 A/B 测试设计

-- [REVIEW] SK015018 产品数据分析

-- [REVIEW] SK015019 商业模式设计

-- [REVIEW] SK015020 产品路线图制定

-- [REVIEW] SK015021 跨部门协作沟通

-- [REVIEW] MED015022 用户需求调研

-- [REVIEW] MED015023 产品验收

-- [REVIEW] EXP015024 五年互联网产品经验

COMMIT;

-- BATCH: 行业 BOSS-001 互联网/AI × 职位 产品总监（职位码: FJ-25R00CZQ82）| 2026-11-29 | 编码区间 MED015004~EXP015039 | 来源清单 无（LLM_GEN 为主） | 覆盖: 新增 15/复用 6 | 缺口: 见 [REVIEW]

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK015025', '产品战略规划', '[]', 'SKILL', NULL, '["FJ-25R00CZQ82"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015026', '产品组合管理', '[]', 'METHOD', NULL, '["FJ-25R00CZQ82"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015027', '商业变现设计', '["商业化设计"]', 'SKILL', NULL, '["FJ-25R00CZQ82"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015028', '产品定价策略', '["定价策略"]', 'METHOD', NULL, '["FJ-25R00CZQ82"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015029', 'OKR 目标管理', '["OKR"]', 'METHOD', NULL, '["FJ-25R00CZQ82"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015030', '经营分析', '["业务经营分析"]', 'SKILL', NULL, '["FJ-25R00CZQ82"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015031', '团队梯队建设', '["人才梯队建设"]', 'SKILL', NULL, '["FJ-25R00CZQ82"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015032', '行业趋势研判', '["行业洞察"]', 'SKILL', NULL, '["FJ-25R00CZQ82"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015033', '高管汇报表达', '["管理层汇报"]', 'SKILL', NULL, '["FJ-25R00CZQ82"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015034', '组织架构设计', '[]', 'SKILL', NULL, '["FJ-25R00CZQ82"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015035', '产品方法论沉淀', '[]', 'METHOD', NULL, '["FJ-25R00CZQ82"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015036', '战略合作伙伴管理', '["BD合作管理"]', 'SKILL', NULL, '["FJ-25R00CZQ82"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015037', '数据驱动决策', '[]', 'METHOD', NULL, '["FJ-25R00CZQ82"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015038', '用户价值洞察', '[]', 'SKILL', NULL, '["FJ-25R00CZQ82"]', 'LLM_GEN', NULL, 1, 2, NULL),

-- [REVIEW] SK015025 产品战略规划

-- [REVIEW] MED015026 产品组合管理

-- [REVIEW] SK015027 商业变现设计

-- [REVIEW] MED015028 产品定价策略

-- [REVIEW] MED015029 OKR 目标管理

-- [REVIEW] SK015030 经营分析

-- [REVIEW] SK015031 团队梯队建设

-- [REVIEW] SK015032 行业趋势研判

-- [REVIEW] SK015033 高管汇报表达

-- [REVIEW] SK015034 组织架构设计

-- [REVIEW] MED015035 产品方法论沉淀

-- [REVIEW] SK015036 战略合作伙伴管理

-- [REVIEW] MED015037 数据驱动决策

-- [REVIEW] SK015038 用户价值洞察

-- [REVIEW] EXP015039 十年产品管理经验

COMMIT;

-- BATCH: 行业 BOSS-001 互联网/AI × 职位 用户研究工程师（职位码: JC-UDVSTDPFV）| 2026-11-29 | 编码区间 MED015011~MED015055 | 来源清单 无（LLM_GEN 为主） | 覆盖: 新增 16/复用 4 | 缺口: 见 [REVIEW]

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('MED015040', '用户访谈', '["深度访谈"]', 'METHOD', NULL, '["JC-UDVSTDPFV"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015041', '问卷设计', '["问卷调查","问卷调研"]', 'METHOD', NULL, '["JC-UDVSTDPFV"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015042', '可用性测试', '["可用性评估"]', 'METHOD', NULL, '["JC-UDVSTDPFV"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015043', '焦点小组', '[]', 'METHOD', NULL, '["JC-UDVSTDPFV"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015044', '用户行为数据分析', '["行为数据分析"]', 'SKILL', NULL, '["JC-UDVSTDPFV"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015045', 'NPS 调研', '["净推荐值","NPS"]', 'METHOD', NULL, '["JC-UDVSTDPFV"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015046', '用户体验度量', '["体验度量"]', 'SKILL', NULL, '["JC-UDVSTDPFV"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015047', '桌面研究', '["案头研究","二手资料研究"]', 'METHOD', NULL, '["JC-UDVSTDPFV"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015048', '研究报告撰写', '["用户研究报告"]', 'SKILL', NULL, '["JC-UDVSTDPFV"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015049', '眼动与生理实验', '["眼动测试"]', 'METHOD', NULL, '["JC-UDVSTDPFV"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015050', '统计假设检验', '["假设检验","显著性检验"]', 'METHOD', NULL, '["JC-UDVSTDPFV"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015051', '交互流程设计', '["交互设计"]', 'SKILL', NULL, '["JC-UDVSTDPFV"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015052', '可用性原则应用', '["尼尔森十大原则"]', 'METHOD', NULL, '["JC-UDVSTDPFV"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015053', '用户任务流分析', '[]', 'METHOD', NULL, '["JC-UDVSTDPFV"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015054', '数据透视表分析', '["Excel透视表"]', 'SKILL', NULL, '["JC-UDVSTDPFV"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015055', '用户反馈收集分析', '["反馈闭环"]', 'METHOD', NULL, '["JC-UDVSTDPFV"]', 'LLM_GEN', NULL, 1, 2, NULL);

-- [REVIEW] MED015040 用户访谈

-- [REVIEW] MED015041 问卷设计

-- [REVIEW] MED015042 可用性测试

-- [REVIEW] MED015043 焦点小组

-- [REVIEW] SK015044 用户行为数据分析

-- [REVIEW] MED015045 NPS 调研

-- [REVIEW] SK015046 用户体验度量

-- [REVIEW] MED015047 桌面研究

-- [REVIEW] SK015048 研究报告撰写

-- [REVIEW] MED015049 眼动与生理实验

-- [REVIEW] MED015050 统计假设检验

-- [REVIEW] SK015051 交互流程设计

-- [REVIEW] MED015052 可用性原则应用

-- [REVIEW] MED015053 用户任务流分析

-- [REVIEW] SK015054 数据透视表分析

-- [REVIEW] MED015055 用户反馈收集分析

COMMIT;

-- BATCH: 行业 BOSS-001 互联网/AI × 职位 服务端开发工程师（职位码: JC-20MWZD6KNE）| 2026-11-29 | 编码区间 SK015056~EXP015081 | 来源清单 [960000002]计算机程序设计员国家职业技能标准(职业代码4-04-05-01) [960000003]MDN Web Docs 开发者文档 [960000005]Java SE 官方文档 [960000006]MySQL 参考手册 [960000007]Docker 官方文档 [960000009]Redis 官方文档 [960000012]Apache Kafka 官方文档 [960000014]Git 官方文档 [960000015]Linux man 手册 | 覆盖: 新增 26/复用 0 | 缺口: 见 [REVIEW]

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK015056', 'Java 后端开发', '["Java开发","服务端开发"]', 'SKILL', NULL, '["JC-20MWZD6KNE"]', 'STANDARD', NULL, 1, 2, '["960000002","960000005"]'),

  ('TOL015057', 'Spring Boot 框架应用', '["SpringBoot","Spring"]', 'TOOL', NULL, '["JC-20MWZD6KNE"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015058', 'RESTful API 设计', '["REST接口设计"]', 'SKILL', NULL, '["JC-20MWZD6KNE"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015059', '微服务架构', '[]', 'METHOD', NULL, '["JC-20MWZD6KNE"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015060', '分布式系统设计', '[]', 'SKILL', NULL, '["JC-20MWZD6KNE"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('TOL015061', 'MySQL 数据库设计与优化', '["MySQL"]', 'TOOL', NULL, '["JC-20MWZD6KNE"]', 'STANDARD', NULL, 1, 2, '["960000006"]'),

  ('TOL015062', 'Redis 缓存应用', '["Redis","缓存设计"]', 'TOOL', NULL, '["JC-20MWZD6KNE"]', 'STANDARD', NULL, 1, 2, '["960000009"]'),

  ('TOL015063', '消息队列应用', '["Kafka","MQ"]', 'TOOL', NULL, '["JC-20MWZD6KNE"]', 'STANDARD', NULL, 1, 2, '["960000012"]'),

  ('SK015064', '多线程并发编程', '["并发编程"]', 'SKILL', NULL, '["JC-20MWZD6KNE"]', 'STANDARD', NULL, 1, 2, '["960000005"]'),

  ('MED015065', 'JVM 调优', '[]', 'METHOD', NULL, '["JC-20MWZD6KNE"]', 'STANDARD', NULL, 1, 2, '["960000005"]'),

  ('SK015066', 'SQL 编写优化', '["SQL优化"]', 'SKILL', NULL, '["JC-20MWZD6KNE"]', 'STANDARD', NULL, 1, 2, '["960000006"]'),

  ('TOL015067', 'Git 版本管理', '["Git"]', 'TOOL', NULL, '["JC-20MWZD6KNE"]', 'STANDARD', NULL, 1, 2, '["960000014"]'),

  ('MED015068', '接口联调', '[]', 'METHOD', NULL, '["JC-20MWZD6KNE"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015069', '单元测试', '[]', 'METHOD', NULL, '["JC-20MWZD6KNE"]', 'STANDARD', NULL, 1, 2, '["960000002"]'),

  ('TOL015070', 'Linux 服务器操作', '["Linux"]', 'TOOL', NULL, '["JC-20MWZD6KNE"]', 'STANDARD', NULL, 1, 2, '["960000015"]'),

  ('TOL015071', 'Docker 容器化', '["Docker"]', 'TOOL', NULL, '["JC-20MWZD6KNE"]', 'STANDARD', NULL, 1, 2, '["960000007"]'),

  ('SK015072', '高并发系统设计', '[]', 'SKILL', NULL, '["JC-20MWZD6KNE"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015073', '分布式事务处理', '[]', 'METHOD', NULL, '["JC-20MWZD6KNE"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015074', '分库分表设计', '[]', 'METHOD', NULL, '["JC-20MWZD6KNE"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015075', '代码评审', '["Code Review"]', 'METHOD', NULL, '["JC-20MWZD6KNE"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015076', '设计模式应用', '["设计模式"]', 'SKILL', NULL, '["JC-20MWZD6KNE"]', 'STANDARD', NULL, 1, 2, '["960000005"]'),

  ('SK015077', '网络协议基础', '["TCP/IP","HTTP协议"]', 'SKILL', NULL, '["JC-20MWZD6KNE"]', 'STANDARD', NULL, 1, 2, '["960000003"]'),

  ('SK015078', '线上故障排查', '[]', 'SKILL', NULL, '["JC-20MWZD6KNE"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015079', '自动化部署', '[]', 'METHOD', NULL, '["JC-20MWZD6KNE"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015080', '接口测试', '[]', 'METHOD', NULL, '["JC-20MWZD6KNE"]', 'LLM_GEN', NULL, 1, 2, NULL),

-- [REVIEW] TOL015057 Spring Boot 框架应用

-- [REVIEW] SK015058 RESTful API 设计

-- [REVIEW] MED015059 微服务架构

-- [REVIEW] SK015060 分布式系统设计

-- [REVIEW] MED015068 接口联调

-- [REVIEW] SK015072 高并发系统设计

-- [REVIEW] MED015073 分布式事务处理

-- [REVIEW] MED015074 分库分表设计

-- [REVIEW] MED015075 代码评审

-- [REVIEW] SK015078 线上故障排查

-- [REVIEW] MED015079 自动化部署

-- [REVIEW] MED015080 接口测试

-- [REVIEW] EXP015081 三年后端开发经验

COMMIT;

-- BATCH: 行业 BOSS-001 互联网/AI × 职位 前端开发工程师（职位码: JC-2FWOWX0FOB）| 2026-11-29 | 编码区间 SK015058~MED015097 | 来源清单 [960000002]计算机程序设计员国家职业技能标准(职业代码4-04-05-01) [960000003]MDN Web Docs 开发者文档 [960000014]Git 官方文档 [960000019]WCAG 2.1 无障碍指南 | 覆盖: 新增 16/复用 5 | 缺口: 见 [REVIEW]

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK015082', 'HTML/CSS 开发', '["HTML5","CSS3"]', 'SKILL', NULL, '["JC-2FWOWX0FOB"]', 'STANDARD', NULL, 1, 2, '["960000003"]'),

  ('SK015083', 'JavaScript 开发', '["JS","ES6+"]', 'SKILL', NULL, '["JC-2FWOWX0FOB"]', 'STANDARD', NULL, 1, 2, '["960000003"]'),

  ('TOL015084', 'TypeScript 应用', '["TypeScript"]', 'TOOL', NULL, '["JC-2FWOWX0FOB"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('TOL015085', 'Vue/React 框架应用', '["Vue","React"]', 'TOOL', NULL, '["JC-2FWOWX0FOB"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015086', '响应式布局', '[]', 'METHOD', NULL, '["JC-2FWOWX0FOB"]', 'STANDARD', NULL, 1, 2, '["960000003"]'),

  ('MED015087', '浏览器兼容调试', '[]', 'METHOD', NULL, '["JC-2FWOWX0FOB"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('TOL015088', '前端工程化', '["Webpack构建","Vite"]', 'TOOL', NULL, '["JC-2FWOWX0FOB"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015089', '前端性能优化', '[]', 'SKILL', NULL, '["JC-2FWOWX0FOB"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015090', '小程序开发', '[]', 'METHOD', NULL, '["JC-2FWOWX0FOB"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015091', '组件库应用', '[]', 'METHOD', NULL, '["JC-2FWOWX0FOB"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('TOL015092', 'Node.js 服务端渲染', '["Node.js","SSR"]', 'TOOL', NULL, '["JC-2FWOWX0FOB"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015093', '前端埋点接入', '[]', 'METHOD', NULL, '["JC-2FWOWX0FOB"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015094', '跨端开发方案', '[]', 'METHOD', NULL, '["JC-2FWOWX0FOB"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015095', 'UI 视觉设计', '["界面视觉设计"]', 'SKILL', NULL, '["JC-2FWOWX0FOB"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015096', '设计走查', '["UI走查","视觉走查验收"]', 'METHOD', NULL, '["JC-2FWOWX0FOB"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015097', '无障碍设计', '["适老化设计"]', 'METHOD', NULL, '["JC-2FWOWX0FOB"]', 'STANDARD', NULL, 1, 2, '["960000019"]');

-- [REVIEW] TOL015084 TypeScript 应用

-- [REVIEW] TOL015085 Vue/React 框架应用

-- [REVIEW] MED015087 浏览器兼容调试

-- [REVIEW] TOL015088 前端工程化

-- [REVIEW] SK015089 前端性能优化

-- [REVIEW] MED015090 小程序开发

-- [REVIEW] MED015091 组件库应用

-- [REVIEW] TOL015092 Node.js 服务端渲染

-- [REVIEW] MED015093 前端埋点接入

-- [REVIEW] MED015094 跨端开发方案

-- [REVIEW] SK015095 UI 视觉设计

-- [REVIEW] MED015096 设计走查

COMMIT;

-- BATCH: 行业 BOSS-001 互联网/AI × 职位 Android开发工程师（职位码: GJ-MMFQQ9IQN）| 2026-11-29 | 编码区间 SK015058~MED015108 | 来源清单 [960000002]计算机程序设计员国家职业技能标准(职业代码4-04-05-01) [960000003]MDN Web Docs 开发者文档 [960000004]Android Developers 官方文档 [960000014]Git 官方文档 | 覆盖: 新增 11/复用 8 | 缺口: 见 [REVIEW]

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK015098', 'Android 应用开发', '[]', 'SKILL', NULL, '["GJ-MMFQQ9IQN"]', 'STANDARD', NULL, 1, 2, '["960000004"]'),

  ('TOL015099', 'Kotlin 移动开发', '["Kotlin"]', 'TOOL', NULL, '["GJ-MMFQQ9IQN"]', 'STANDARD', NULL, 1, 2, '["960000004"]'),

  ('MED015100', 'Android 四大组件', '[]', 'METHOD', NULL, '["GJ-MMFQQ9IQN"]', 'STANDARD', NULL, 1, 2, '["960000004"]'),

  ('SK015101', '自定义控件开发', '[]', 'SKILL', NULL, '["GJ-MMFQQ9IQN"]', 'STANDARD', NULL, 1, 2, '["960000004"]'),

  ('SK015102', '移动端性能优化', '[]', 'SKILL', NULL, '["GJ-MMFQQ9IQN"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015103', '屏幕适配', '[]', 'METHOD', NULL, '["GJ-MMFQQ9IQN"]', 'STANDARD', NULL, 1, 2, '["960000004"]'),

  ('SK015104', 'APK 打包发布', '[]', 'SKILL', NULL, '["GJ-MMFQQ9IQN"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015105', '移动网络编程', '[]', 'METHOD', NULL, '["GJ-MMFQQ9IQN"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015106', '混合开发', '["Hybrid开发"]', 'METHOD', NULL, '["GJ-MMFQQ9IQN"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015107', '崩溃日志分析', '[]', 'SKILL', NULL, '["GJ-MMFQQ9IQN"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015108', '灰度发布策略', '["灰度发布"]', 'METHOD', NULL, '["GJ-MMFQQ9IQN"]', 'LLM_GEN', NULL, 1, 2, NULL);

-- [REVIEW] SK015102 移动端性能优化

-- [REVIEW] SK015104 APK 打包发布

-- [REVIEW] MED015105 移动网络编程

-- [REVIEW] MED015106 混合开发

-- [REVIEW] SK015107 崩溃日志分析

-- [REVIEW] MED015108 灰度发布策略

COMMIT;

-- BATCH: 行业 BOSS-001 互联网/AI × 职位 iOS开发工程师（职位码: NK-22OV377C85）| 2026-11-29 | 编码区间 SK015058~TOL015115 | 来源清单 [960000002]计算机程序设计员国家职业技能标准(职业代码4-04-05-01) [960000003]MDN Web Docs 开发者文档 [960000004]Android Developers 官方文档 [960000014]Git 官方文档 [960000016]Apple Developer 官方文档 | 覆盖: 新增 7/复用 13 | 缺口: 见 [REVIEW]

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK015109', 'iOS 应用开发', '[]', 'SKILL', NULL, '["NK-22OV377C85"]', 'STANDARD', NULL, 1, 2, '["960000016"]'),

  ('TOL015110', 'Swift/Objective-C 开发', '["Swift","Objective-C"]', 'TOOL', NULL, '["NK-22OV377C85"]', 'STANDARD', NULL, 1, 2, '["960000016"]'),

  ('MED015111', 'UIKit 界面开发', '[]', 'METHOD', NULL, '["NK-22OV377C85"]', 'STANDARD', NULL, 1, 2, '["960000016"]'),

  ('MED015112', 'App Store 上架流程', '[]', 'METHOD', NULL, '["NK-22OV377C85"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015113', 'iOS 内存管理', '[]', 'SKILL', NULL, '["NK-22OV377C85"]', 'STANDARD', NULL, 1, 2, '["960000016"]'),

  ('MED015114', 'iOS 签名打包', '[]', 'METHOD', NULL, '["NK-22OV377C85"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('TOL015115', 'CocoaPods 依赖管理', '[]', 'TOOL', NULL, '["NK-22OV377C85"]', 'LLM_GEN', NULL, 1, 2, NULL);

-- [REVIEW] MED015112 App Store 上架流程

-- [REVIEW] MED015114 iOS 签名打包

-- [REVIEW] TOL015115 CocoaPods 依赖管理

COMMIT;

-- BATCH: 行业 BOSS-001 互联网/AI × 职位 测试工程师（职位码: LI-1X44GVCR9F）| 2026-11-29 | 编码区间 MED015008~SK015126 | 来源清单 [960000001]计算机软件测试员国家职业技能标准 [960000006]MySQL 参考手册 [960000014]Git 官方文档 [960000015]Linux man 手册 | 覆盖: 新增 11/复用 10 | 缺口: 见 [REVIEW]

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('MED015116', '测试用例设计', '[]', 'METHOD', NULL, '["LI-1X44GVCR9F"]', 'STANDARD', NULL, 1, 2, '["960000001"]'),

  ('MED015117', '功能测试', '["黑盒测试"]', 'METHOD', NULL, '["LI-1X44GVCR9F"]', 'STANDARD', NULL, 1, 2, '["960000001"]'),

  ('MED015118', '缺陷管理跟踪', '["Bug管理"]', 'METHOD', NULL, '["LI-1X44GVCR9F"]', 'STANDARD', NULL, 1, 2, '["960000001"]'),

  ('MED015119', '测试计划制定', '[]', 'METHOD', NULL, '["LI-1X44GVCR9F"]', 'STANDARD', NULL, 1, 2, '["960000001"]'),

  ('MED015120', '回归测试', '[]', 'METHOD', NULL, '["LI-1X44GVCR9F"]', 'STANDARD', NULL, 1, 2, '["960000001"]'),

  ('MED015121', '兼容性测试', '[]', 'METHOD', NULL, '["LI-1X44GVCR9F"]', 'STANDARD', NULL, 1, 2, '["960000001"]'),

  ('MED015122', '性能测试基础', '["压力测试"]', 'METHOD', NULL, '["LI-1X44GVCR9F"]', 'STANDARD', NULL, 1, 2, '["960000001"]'),

  ('SK015123', '测试报告编写', '[]', 'SKILL', NULL, '["LI-1X44GVCR9F"]', 'STANDARD', NULL, 1, 2, '["960000001"]'),

  ('SK015124', '抓包调试分析', '[]', 'SKILL', NULL, '["LI-1X44GVCR9F"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015125', '自动化测试脚本', '[]', 'SKILL', NULL, '["LI-1X44GVCR9F"]', 'STANDARD', NULL, 1, 2, '["960000001"]'),

  ('SK015126', 'SQL 数据提取', '["取数","SQL查询"]', 'SKILL', NULL, '["LI-1X44GVCR9F"]', 'STANDARD', NULL, 1, 2, '["960000006"]');

-- [REVIEW] SK015124 抓包调试分析

COMMIT;

-- BATCH: 行业 BOSS-001 互联网/AI × 职位 测试开发工程师（职位码: JC-8G8MBPL3Y）| 2026-11-29 | 编码区间 SK015058~SK015134 | 来源清单 [960000001]计算机软件测试员国家职业技能标准 [960000006]MySQL 参考手册 [960000007]Docker 官方文档 [960000014]Git 官方文档 [960000015]Linux man 手册 [960000018]Python 官方文档 | 覆盖: 新增 8/复用 13 | 缺口: 见 [REVIEW]

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK015127', '自动化测试框架开发', '[]', 'SKILL', NULL, '["JC-8G8MBPL3Y"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015128', '测试平台开发', '[]', 'SKILL', NULL, '["JC-8G8MBPL3Y"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015129', '接口自动化测试', '[]', 'METHOD', NULL, '["JC-8G8MBPL3Y"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015130', '性能压测实施', '["全链路压测"]', 'SKILL', NULL, '["JC-8G8MBPL3Y"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015131', 'Mock 服务搭建', '[]', 'METHOD', NULL, '["JC-8G8MBPL3Y"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015132', '质量度量体系建设', '[]', 'METHOD', NULL, '["JC-8G8MBPL3Y"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015133', '持续集成流水线', '["CI/CD","持续集成"]', 'METHOD', NULL, '["JC-8G8MBPL3Y"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015134', 'Python 数据分析', '["pandas数据分析"]', 'SKILL', NULL, '["JC-8G8MBPL3Y"]', 'STANDARD', NULL, 1, 2, '["960000018"]');

-- [REVIEW] SK015127 自动化测试框架开发

-- [REVIEW] SK015128 测试平台开发

-- [REVIEW] MED015129 接口自动化测试

-- [REVIEW] SK015130 性能压测实施

-- [REVIEW] MED015131 Mock 服务搭建

-- [REVIEW] MED015132 质量度量体系建设

-- [REVIEW] MED015133 持续集成流水线

COMMIT;

-- BATCH: 行业 BOSS-001 互联网/AI × 职位 运维工程师（职位码: JC-12W9J2BKJ6）| 2026-11-29 | 编码区间 TOL015067~MED015149 | 来源清单 [960000003]MDN Web Docs 开发者文档 [960000006]MySQL 参考手册 [960000007]Docker 官方文档 [960000008]Kubernetes 官方文档 [960000013]OWASP Web 安全测试指南 [960000014]Git 官方文档 [960000015]Linux man 手册 | 覆盖: 新增 15/复用 8 | 缺口: 见 [REVIEW]

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK015135', 'Linux 系统管理', '[]', 'SKILL', NULL, '["JC-12W9J2BKJ6"]', 'STANDARD', NULL, 1, 2, '["960000015"]'),

  ('SK015136', 'Shell 脚本编写', '["Shell"]', 'SKILL', NULL, '["JC-12W9J2BKJ6"]', 'STANDARD', NULL, 1, 2, '["960000015"]'),

  ('TOL015137', 'Nginx 配置调优', '["Nginx"]', 'TOOL', NULL, '["JC-12W9J2BKJ6"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('TOL015138', 'Kubernetes 容器编排', '["K8s"]', 'TOOL', NULL, '["JC-12W9J2BKJ6"]', 'STANDARD', NULL, 1, 2, '["960000008"]'),

  ('SK015139', '监控告警体系建设', '["Prometheus","Zabbix"]', 'SKILL', NULL, '["JC-12W9J2BKJ6"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015140', '日志分析', '["ELK"]', 'SKILL', NULL, '["JC-12W9J2BKJ6"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015141', '故障应急响应', '[]', 'SKILL', NULL, '["JC-12W9J2BKJ6"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015142', '数据库运维备份', '[]', 'SKILL', NULL, '["JC-12W9J2BKJ6"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015143', '云平台运维', '[]', 'SKILL', NULL, '["JC-12W9J2BKJ6"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015144', '容量规划', '[]', 'METHOD', NULL, '["JC-12W9J2BKJ6"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015145', '系统安全加固', '[]', 'METHOD', NULL, '["JC-12W9J2BKJ6"]', 'STANDARD', NULL, 1, 2, '["960000013"]'),

  ('MED015146', 'SLA 可用性管理', '[]', 'METHOD', NULL, '["JC-12W9J2BKJ6"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015147', '灾备设计', '[]', 'METHOD', NULL, '["JC-12W9J2BKJ6"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015148', '高可用架构设计', '[]', 'METHOD', NULL, '["JC-12W9J2BKJ6"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015149', '性能容量评估', '[]', 'METHOD', NULL, '["JC-12W9J2BKJ6"]', 'LLM_GEN', NULL, 1, 2, NULL);

-- [REVIEW] TOL015137 Nginx 配置调优

-- [REVIEW] SK015139 监控告警体系建设

-- [REVIEW] SK015140 日志分析

-- [REVIEW] SK015141 故障应急响应

-- [REVIEW] SK015142 数据库运维备份

-- [REVIEW] SK015143 云平台运维

-- [REVIEW] MED015144 容量规划

-- [REVIEW] MED015146 SLA 可用性管理

-- [REVIEW] MED015147 灾备设计

-- [REVIEW] MED015148 高可用架构设计

-- [REVIEW] MED015149 性能容量评估

COMMIT;

-- BATCH: 行业 BOSS-001 互联网/AI × 职位 大数据开发工程师（职位码: JC-1UDWX7TBPV）| 2026-11-29 | 编码区间 MED015016~SK015162 | 来源清单 [960000006]MySQL 参考手册 [960000010]Apache Spark 官方文档 [960000012]Apache Kafka 官方文档 [960000014]Git 官方文档 [960000015]Linux man 手册 [960000018]Python 官方文档 | 覆盖: 新增 13/复用 8 | 缺口: 见 [REVIEW]

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('TOL015150', 'Hadoop 生态应用', '["Hadoop"]', 'TOOL', NULL, '["JC-1UDWX7TBPV"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('TOL015151', 'Spark 数据处理', '["Spark"]', 'TOOL', NULL, '["JC-1UDWX7TBPV"]', 'STANDARD', NULL, 1, 2, '["960000010"]'),

  ('TOL015152', 'Hive 数仓开发', '["Hive"]', 'TOOL', NULL, '["JC-1UDWX7TBPV"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015153', '数据仓库建模', '["数仓建模"]', 'METHOD', NULL, '["JC-1UDWX7TBPV"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('TOL015154', 'Flink 实时计算', '["Flink"]', 'TOOL', NULL, '["JC-1UDWX7TBPV"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015155', 'ETL 流程开发', '["ETL"]', 'SKILL', NULL, '["JC-1UDWX7TBPV"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('TOL015156', '任务调度平台', '["Airflow调度","调度系统"]', 'TOOL', NULL, '["JC-1UDWX7TBPV"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015157', '数据质量校验', '[]', 'METHOD', NULL, '["JC-1UDWX7TBPV"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015158', '维度建模', '[]', 'METHOD', NULL, '["JC-1UDWX7TBPV"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015159', '海量数据SQL调优', '[]', 'SKILL', NULL, '["JC-1UDWX7TBPV"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015160', '指标看板搭建', '["数据看板","BI看板"]', 'SKILL', NULL, '["JC-1UDWX7TBPV"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015161', '数据口径管理', '[]', 'METHOD', NULL, '["JC-1UDWX7TBPV"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015162', '数据可视化', '["可视化报表"]', 'SKILL', NULL, '["JC-1UDWX7TBPV"]', 'LLM_GEN', NULL, 1, 2, NULL);

-- [REVIEW] TOL015150 Hadoop 生态应用

-- [REVIEW] TOL015152 Hive 数仓开发

-- [REVIEW] MED015153 数据仓库建模

-- [REVIEW] TOL015154 Flink 实时计算

-- [REVIEW] SK015155 ETL 流程开发

-- [REVIEW] TOL015156 任务调度平台

-- [REVIEW] MED015157 数据质量校验

-- [REVIEW] MED015158 维度建模

-- [REVIEW] SK015159 海量数据SQL调优

-- [REVIEW] SK015160 指标看板搭建

-- [REVIEW] MED015161 数据口径管理

-- [REVIEW] SK015162 数据可视化

COMMIT;

-- BATCH: 行业 BOSS-001 互联网/AI × 职位 数据分析师（职位码: LI-PQ7J0E2GB）| 2026-11-29 | 编码区间 MED015004~MED015172 | 来源清单 [960000006]MySQL 参考手册 [960000018]Python 官方文档 | 覆盖: 新增 10/复用 13 | 缺口: 见 [REVIEW]

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('MED015163', '相关与回归分析', '["回归分析"]', 'METHOD', NULL, '["LI-PQ7J0E2GB"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015164', '漏斗分析', '[]', 'METHOD', NULL, '["LI-PQ7J0E2GB"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015165', '留存分析', '[]', 'METHOD', NULL, '["LI-PQ7J0E2GB"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015166', '用户分群', '["RFM模型","用户分群模型"]', 'METHOD', NULL, '["LI-PQ7J0E2GB"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015167', '归因分析', '[]', 'METHOD', NULL, '["LI-PQ7J0E2GB"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015168', '业务指标体系设计', '["指标体系设计"]', 'METHOD', NULL, '["LI-PQ7J0E2GB"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015169', '报表体系搭建', '[]', 'SKILL', NULL, '["LI-PQ7J0E2GB"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015170', '数据解读汇报', '["数据分析报告"]', 'SKILL', NULL, '["LI-PQ7J0E2GB"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015171', '用户分层运营', '["用户分层"]', 'METHOD', NULL, '["LI-PQ7J0E2GB"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015172', '转化率优化', '["CRO","转化优化"]', 'METHOD', NULL, '["LI-PQ7J0E2GB"]', 'LLM_GEN', NULL, 1, 2, NULL);

-- [REVIEW] MED015163 相关与回归分析

-- [REVIEW] MED015164 漏斗分析

-- [REVIEW] MED015165 留存分析

-- [REVIEW] MED015166 用户分群

-- [REVIEW] MED015167 归因分析

-- [REVIEW] MED015168 业务指标体系设计

-- [REVIEW] SK015169 报表体系搭建

-- [REVIEW] SK015170 数据解读汇报

-- [REVIEW] MED015171 用户分层运营

-- [REVIEW] MED015172 转化率优化

COMMIT;

-- BATCH: 行业 BOSS-001 互联网/AI × 职位 算法工程师（职位码: LI-ECBDJSEUX）| 2026-11-29 | 编码区间 MED015016~EXP015184 | 来源清单 [960000006]MySQL 参考手册 [960000014]Git 官方文档 [960000018]Python 官方文档 | 覆盖: 新增 12/复用 8 | 缺口: 见 [REVIEW]

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK015173', '机器学习算法', '["机器学习"]', 'SKILL', NULL, '["LI-ECBDJSEUX"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('TOL015174', '深度学习框架应用', '["PyTorch","TensorFlow"]', 'TOOL', NULL, '["LI-ECBDJSEUX"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015175', '特征工程', '[]', 'METHOD', NULL, '["LI-ECBDJSEUX"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015176', '模型训练调参', '["超参调优"]', 'METHOD', NULL, '["LI-ECBDJSEUX"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015177', '模型评估指标', '[]', 'METHOD', NULL, '["LI-ECBDJSEUX"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015178', '数据清洗', '[]', 'METHOD', NULL, '["LI-ECBDJSEUX"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015179', '不均衡样本处理', '[]', 'METHOD', NULL, '["LI-ECBDJSEUX"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015180', '论文复现', '["论文精读复现"]', 'METHOD', NULL, '["LI-ECBDJSEUX"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015181', '模型部署上线', '["模型部署"]', 'SKILL', NULL, '["LI-ECBDJSEUX"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015182', 'GPU 训练优化', '[]', 'SKILL', NULL, '["LI-ECBDJSEUX"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015183', '搜索排序算法', '[]', 'SKILL', NULL, '["LI-ECBDJSEUX"]', 'LLM_GEN', NULL, 1, 2, NULL),

-- [REVIEW] SK015173 机器学习算法

-- [REVIEW] TOL015174 深度学习框架应用

-- [REVIEW] MED015175 特征工程

-- [REVIEW] MED015176 模型训练调参

-- [REVIEW] MED015177 模型评估指标

-- [REVIEW] MED015178 数据清洗

-- [REVIEW] MED015179 不均衡样本处理

-- [REVIEW] MED015180 论文复现

-- [REVIEW] SK015181 模型部署上线

-- [REVIEW] SK015182 GPU 训练优化

-- [REVIEW] SK015183 搜索排序算法

-- [REVIEW] EXP015184 两年算法研究经验

COMMIT;

-- BATCH: 行业 BOSS-001 互联网/AI × 职位 搜索算法工程师（职位码: YL-25JNRHZBVV）| 2026-11-29 | 编码区间 MED015017~SK015193 | 来源清单 [960000006]MySQL 参考手册 [960000018]Python 官方文档 | 覆盖: 新增 9/复用 11 | 缺口: 见 [REVIEW]

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK015185', 'Query 理解', '["查询理解"]', 'SKILL', NULL, '["YL-25JNRHZBVV"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015186', '中文分词技术', '[]', 'METHOD', NULL, '["YL-25JNRHZBVV"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015187', '向量检索', '["向量召回"]', 'METHOD', NULL, '["YL-25JNRHZBVV"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015188', '语义匹配', '[]', 'METHOD', NULL, '["YL-25JNRHZBVV"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015189', '点击率预估', '["CTR预估"]', 'METHOD', NULL, '["YL-25JNRHZBVV"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015190', 'Learning to Rank', '["LTR排序学习"]', 'METHOD', NULL, '["YL-25JNRHZBVV"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015191', '知识图谱应用', '[]', 'SKILL', NULL, '["YL-25JNRHZBVV"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015192', '搜索效果评估', '["NDCG评估"]', 'METHOD', NULL, '["YL-25JNRHZBVV"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015193', '倒排索引原理', '[]', 'SKILL', NULL, '["YL-25JNRHZBVV"]', 'LLM_GEN', NULL, 1, 2, NULL);

-- [REVIEW] SK015185 Query 理解

-- [REVIEW] MED015186 中文分词技术

-- [REVIEW] MED015187 向量检索

-- [REVIEW] MED015188 语义匹配

-- [REVIEW] MED015189 点击率预估

-- [REVIEW] MED015190 Learning to Rank

-- [REVIEW] SK015191 知识图谱应用

-- [REVIEW] MED015192 搜索效果评估

-- [REVIEW] SK015193 倒排索引原理

COMMIT;

-- BATCH: 行业 BOSS-001 互联网/AI × 职位 架构师（职位码: 51-M9BMN9CI5）| 2026-11-29 | 编码区间 MED015059~SK015201 | 来源清单 [960000008]Kubernetes 官方文档 [960000009]Redis 官方文档 [960000012]Apache Kafka 官方文档 | 覆盖: 新增 8/复用 13 | 缺口: 见 [REVIEW]

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK015194', '系统架构设计', '[]', 'SKILL', NULL, '["51-M9BMN9CI5"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015195', '技术选型评估', '[]', 'METHOD', NULL, '["51-M9BMN9CI5"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015196', '分布式一致性设计', '["CAP理论应用"]', 'METHOD', NULL, '["51-M9BMN9CI5"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015197', '架构评审', '[]', 'METHOD', NULL, '["51-M9BMN9CI5"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015198', '中间件选型', '[]', 'METHOD', NULL, '["51-M9BMN9CI5"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015199', '领域驱动设计', '["DDD"]', 'METHOD', NULL, '["51-M9BMN9CI5"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015200', '技术债管理', '[]', 'METHOD', NULL, '["51-M9BMN9CI5"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015201', '架构决策记录', '[]', 'SKILL', NULL, '["51-M9BMN9CI5"]', 'LLM_GEN', NULL, 1, 2, NULL);

-- [REVIEW] SK015194 系统架构设计

-- [REVIEW] MED015195 技术选型评估

-- [REVIEW] MED015196 分布式一致性设计

-- [REVIEW] MED015197 架构评审

-- [REVIEW] MED015198 中间件选型

-- [REVIEW] MED015199 领域驱动设计

-- [REVIEW] MED015200 技术债管理

-- [REVIEW] SK015201 架构决策记录

COMMIT;

-- BATCH: 行业 BOSS-001 互联网/AI × 职位 技术总监（职位码: 51-1BS4KC2QWH）| 2026-11-29 | 编码区间 SK015021~EXP015213 | 来源清单 [960000011]Scrum 指南 | 覆盖: 新增 12/复用 8 | 缺口: 见 [REVIEW]

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK015202', '技术战略规划', '[]', 'SKILL', NULL, '["51-1BS4KC2QWH"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015203', '研发团队管理', '[]', 'SKILL', NULL, '["51-1BS4KC2QWH"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015204', '研发流程规范制定', '[]', 'METHOD', NULL, '["51-1BS4KC2QWH"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015205', '技术招聘面试', '[]', 'SKILL', NULL, '["51-1BS4KC2QWH"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015206', '代码质量管控', '[]', 'METHOD', NULL, '["51-1BS4KC2QWH"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015207', '研发效能提升', '[]', 'METHOD', NULL, '["51-1BS4KC2QWH"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015208', '技术预算管理', '[]', 'METHOD', NULL, '["51-1BS4KC2QWH"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015209', '关键技术决策', '[]', 'METHOD', NULL, '["51-1BS4KC2QWH"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015210', '敏捷开发管理', '["Scrum","敏捷开发"]', 'METHOD', NULL, '["51-1BS4KC2QWH"]', 'STANDARD', NULL, 1, 2, '["960000011"]'),

  ('MED015211', '项目风险管理', '["风险管控"]', 'METHOD', NULL, '["51-1BS4KC2QWH"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015212', '研发资源协调', '["资源协调"]', 'SKILL', NULL, '["51-1BS4KC2QWH"]', 'LLM_GEN', NULL, 1, 2, NULL),

-- [REVIEW] SK015202 技术战略规划

-- [REVIEW] SK015203 研发团队管理

-- [REVIEW] MED015204 研发流程规范制定

-- [REVIEW] SK015205 技术招聘面试

-- [REVIEW] MED015206 代码质量管控

-- [REVIEW] MED015207 研发效能提升

-- [REVIEW] MED015208 技术预算管理

-- [REVIEW] MED015209 关键技术决策

-- [REVIEW] MED015211 项目风险管理

-- [REVIEW] SK015212 研发资源协调

-- [REVIEW] EXP015213 八年技术管理经验

COMMIT;

-- BATCH: 行业 BOSS-001 互联网/AI × 职位 UI设计师（职位码: 51-1NIIXNWLFX）| 2026-11-29 | 编码区间 MED015012~EXP015227 | 来源清单 [960000017]Figma 帮助中心 [960000019]WCAG 2.1 无障碍指南 | 覆盖: 新增 14/复用 6 | 缺口: 见 [REVIEW]

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('MED015214', '设计规范制定', '["设计系统","Design System"]', 'METHOD', NULL, '["51-1NIIXNWLFX"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015215', '图标设计', '[]', 'SKILL', NULL, '["51-1NIIXNWLFX"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015216', '切图标注', '[]', 'SKILL', NULL, '["51-1NIIXNWLFX"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015217', '移动端界面设计', '[]', 'SKILL', NULL, '["51-1NIIXNWLFX"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015218', '运营图设计', '["Banner设计","活动页设计"]', 'SKILL', NULL, '["51-1NIIXNWLFX"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015219', '组件化设计', '["组件库设计"]', 'METHOD', NULL, '["51-1NIIXNWLFX"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('TOL015220', 'Figma 设计工具', '["Figma","Sketch"]', 'TOOL', NULL, '["51-1NIIXNWLFX"]', 'STANDARD', NULL, 1, 2, '["960000017"]'),

  ('TOL015221', '图像处理软件应用', '["Photoshop","PS修图"]', 'TOOL', NULL, '["51-1NIIXNWLFX"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015222', '线框图绘制', '["低保真原型"]', 'SKILL', NULL, '["51-1NIIXNWLFX"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015223', '品牌调性把握', '[]', 'SKILL', NULL, '["51-1NIIXNWLFX"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015224', '色彩搭配', '[]', 'SKILL', NULL, '["51-1NIIXNWLFX"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015225', '版式设计', '[]', 'SKILL', NULL, '["51-1NIIXNWLFX"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015226', '素材版权合规', '["版权合规"]', 'SKILL', NULL, '["51-1NIIXNWLFX"]', 'LLM_GEN', NULL, 1, 2, NULL),

-- [REVIEW] MED015214 设计规范制定

-- [REVIEW] SK015215 图标设计

-- [REVIEW] SK015216 切图标注

-- [REVIEW] SK015217 移动端界面设计

-- [REVIEW] SK015218 运营图设计

-- [REVIEW] MED015219 组件化设计

-- [REVIEW] TOL015221 图像处理软件应用

-- [REVIEW] SK015222 线框图绘制

-- [REVIEW] SK015223 品牌调性把握

-- [REVIEW] SK015224 色彩搭配

-- [REVIEW] SK015225 版式设计

-- [REVIEW] SK015226 素材版权合规

-- [REVIEW] EXP015227 三年UI设计经验

COMMIT;

-- BATCH: 行业 BOSS-001 互联网/AI × 职位 交互设计师（职位码: LI-1NVGYNOM0O）| 2026-11-29 | 编码区间 SK015006~MED015231 | 来源清单 [960000019]WCAG 2.1 无障碍指南 | 覆盖: 新增 4/复用 16 | 缺口: 见 [REVIEW]

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('MED015228', '信息架构设计', '[]', 'METHOD', NULL, '["LI-1NVGYNOM0O"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015229', '交互文档撰写', '[]', 'SKILL', NULL, '["LI-1NVGYNOM0O"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015230', '动效设计基础', '["微动效设计"]', 'SKILL', NULL, '["LI-1NVGYNOM0O"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015231', '多端交互适配', '[]', 'METHOD', NULL, '["LI-1NVGYNOM0O"]', 'LLM_GEN', NULL, 1, 2, NULL);

-- [REVIEW] MED015228 信息架构设计

-- [REVIEW] SK015229 交互文档撰写

-- [REVIEW] SK015230 动效设计基础

-- [REVIEW] MED015231 多端交互适配

COMMIT;

-- BATCH: 行业 BOSS-001 互联网/AI × 职位 视觉设计师（职位码: 51-1406034J5J）| 2026-11-29 | 编码区间 SK015095~MED015239 | 来源清单 [960000017]Figma 帮助中心 | 覆盖: 新增 8/复用 12 | 缺口: 见 [REVIEW]

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK015232', '品牌视觉设计', '["VI设计","品牌设计"]', 'SKILL', NULL, '["51-1406034J5J"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015233', '海报设计', '[]', 'SKILL', NULL, '["51-1406034J5J"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015234', '插画绘制', '[]', 'SKILL', NULL, '["51-1406034J5J"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015235', '创意提案', '[]', 'SKILL', NULL, '["51-1406034J5J"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015236', '动效制作', '["AE动效"]', 'SKILL', NULL, '["51-1406034J5J"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015237', '字体设计', '[]', 'SKILL', NULL, '["51-1406034J5J"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015238', '内容合规审核', '["内容审核"]', 'SKILL', NULL, '["51-1406034J5J"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015239', '内容选题策划', '[]', 'METHOD', NULL, '["51-1406034J5J"]', 'LLM_GEN', NULL, 1, 2, NULL);

-- [REVIEW] SK015232 品牌视觉设计

-- [REVIEW] SK015233 海报设计

-- [REVIEW] SK015234 插画绘制

-- [REVIEW] SK015235 创意提案

-- [REVIEW] SK015236 动效制作

-- [REVIEW] SK015237 字体设计

-- [REVIEW] SK015238 内容合规审核

-- [REVIEW] MED015239 内容选题策划

COMMIT;

-- BATCH: 行业 BOSS-001 互联网/AI × 职位 用户运营（职位码: JC-1VFQOMXKJ2）| 2026-11-29 | 编码区间 MED015011~SK015252 | 来源清单 无（LLM_GEN 为主） | 覆盖: 新增 13/复用 9 | 缺口: 见 [REVIEW]

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('MED015240', '用户生命周期管理', '[]', 'METHOD', NULL, '["JC-1VFQOMXKJ2"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015241', '社群运营', '["社区运营","私域社群"]', 'SKILL', NULL, '["JC-1VFQOMXKJ2"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015242', '激励体系设计', '["积分体系","会员体系设计"]', 'METHOD', NULL, '["JC-1VFQOMXKJ2"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015243', '用户促活召回', '["用户召回","促活"]', 'METHOD', NULL, '["JC-1VFQOMXKJ2"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015244', '客诉处理', '["投诉处理"]', 'SKILL', NULL, '["JC-1VFQOMXKJ2"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015245', '用户满意度调研', '["满意度调研","CSAT"]', 'METHOD', NULL, '["JC-1VFQOMXKJ2"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015246', '私域流量运营', '["私域运营"]', 'SKILL', NULL, '["JC-1VFQOMXKJ2"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015247', '种子用户运营', '[]', 'METHOD', NULL, '["JC-1VFQOMXKJ2"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015248', '留存率提升', '["留存优化"]', 'METHOD', NULL, '["JC-1VFQOMXKJ2"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015249', '运营活动策划', '["活动策划"]', 'SKILL', NULL, '["JC-1VFQOMXKJ2"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015250', '文案撰写', '["文案写作"]', 'SKILL', NULL, '["JC-1VFQOMXKJ2"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015251', 'KOL 管理', '["达人运营","KOL运营"]', 'SKILL', NULL, '["JC-1VFQOMXKJ2"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015252', '舆情监控', '["舆情监测"]', 'SKILL', NULL, '["JC-1VFQOMXKJ2"]', 'LLM_GEN', NULL, 1, 2, NULL);

-- [REVIEW] MED015240 用户生命周期管理

-- [REVIEW] SK015241 社群运营

-- [REVIEW] MED015242 激励体系设计

-- [REVIEW] MED015243 用户促活召回

-- [REVIEW] SK015244 客诉处理

-- [REVIEW] MED015245 用户满意度调研

-- [REVIEW] SK015246 私域流量运营

-- [REVIEW] MED015247 种子用户运营

-- [REVIEW] MED015248 留存率提升

-- [REVIEW] SK015249 运营活动策划

-- [REVIEW] SK015250 文案撰写

-- [REVIEW] SK015251 KOL 管理

-- [REVIEW] SK015252 舆情监控

COMMIT;

-- BATCH: 行业 BOSS-001 互联网/AI × 职位 产品运营（职位码: JC-2IBHTVJFV）| 2026-11-29 | 编码区间 MED015004~MED015256 | 来源清单 无（LLM_GEN 为主） | 覆盖: 新增 4/复用 17 | 缺口: 见 [REVIEW]

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('MED015253', '应用商店优化', '["ASO"]', 'METHOD', NULL, '["JC-2IBHTVJFV"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015254', '功能上线推广', '[]', 'METHOD', NULL, '["JC-2IBHTVJFV"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015255', '渠道效果评估', '["渠道分析"]', 'SKILL', NULL, '["JC-2IBHTVJFV"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015256', '产品使用引导设计', '["新手引导设计"]', 'METHOD', NULL, '["JC-2IBHTVJFV"]', 'LLM_GEN', NULL, 1, 2, NULL);

-- [REVIEW] MED015253 应用商店优化

-- [REVIEW] MED015254 功能上线推广

-- [REVIEW] SK015255 渠道效果评估

-- [REVIEW] MED015256 产品使用引导设计

COMMIT;

-- BATCH: 行业 BOSS-001 互联网/AI × 职位 内容运营（职位码: 51-268I3M8IKN）| 2026-11-29 | 编码区间 MED015017~SK015266 | 来源清单 无（LLM_GEN 为主） | 覆盖: 新增 10/复用 11 | 缺口: 见 [REVIEW]

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK015257', '图文排版编辑', '[]', 'SKILL', NULL, '["51-268I3M8IKN"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015258', '内容分发管理', '["分发渠道管理"]', 'SKILL', NULL, '["51-268I3M8IKN"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015259', '热点追踪借势', '["热点营销"]', 'METHOD', NULL, '["51-268I3M8IKN"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015260', '内容数据复盘', '[]', 'METHOD', NULL, '["51-268I3M8IKN"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015261', 'UGC 激励', '["UGC运营"]', 'METHOD', NULL, '["51-268I3M8IKN"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015262', '专题策划', '[]', 'METHOD', NULL, '["51-268I3M8IKN"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015263', '标题优化', '[]', 'SKILL', NULL, '["51-268I3M8IKN"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015264', '短视频运营', '[]', 'SKILL', NULL, '["51-268I3M8IKN"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015265', '直播运营', '["直播间运营"]', 'SKILL', NULL, '["51-268I3M8IKN"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015266', '平台规则研究', '["平台算法研究"]', 'SKILL', NULL, '["51-268I3M8IKN"]', 'LLM_GEN', NULL, 1, 2, NULL);

-- [REVIEW] SK015257 图文排版编辑

-- [REVIEW] SK015258 内容分发管理

-- [REVIEW] MED015259 热点追踪借势

-- [REVIEW] MED015260 内容数据复盘

-- [REVIEW] MED015261 UGC 激励

-- [REVIEW] MED015262 专题策划

-- [REVIEW] SK015263 标题优化

-- [REVIEW] SK015264 短视频运营

-- [REVIEW] SK015265 直播运营

-- [REVIEW] SK015266 平台规则研究

COMMIT;

-- BATCH: 行业 BOSS-001 互联网/AI × 职位 新媒体运营（职位码: 51-HZBGBKHUP）| 2026-11-29 | 编码区间 SK015160~SK015272 | 来源清单 无（LLM_GEN 为主） | 覆盖: 新增 6/复用 15 | 缺口: 见 [REVIEW]

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK015267', '新媒体账号运营', '["公众号运营","账号运营"]', 'SKILL', NULL, '["51-HZBGBKHUP"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015268', '粉丝互动维护', '["粉丝运营"]', 'SKILL', NULL, '["51-HZBGBKHUP"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015269', '内容日历规划', '["内容排期"]', 'METHOD', NULL, '["51-HZBGBKHUP"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015270', '涨粉策略', '[]', 'METHOD', NULL, '["51-HZBGBKHUP"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015271', '评论互动管理', '[]', 'SKILL', NULL, '["51-HZBGBKHUP"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015272', '短视频剪辑', '["视频剪辑"]', 'SKILL', NULL, '["51-HZBGBKHUP"]', 'LLM_GEN', NULL, 1, 2, NULL);

-- [REVIEW] SK015267 新媒体账号运营

-- [REVIEW] SK015268 粉丝互动维护

-- [REVIEW] MED015269 内容日历规划

-- [REVIEW] MED015270 涨粉策略

-- [REVIEW] SK015271 评论互动管理

-- [REVIEW] SK015272 短视频剪辑

COMMIT;

-- BATCH: 行业 BOSS-001 互联网/AI × 职位 社区运营（职位码: FJ-ILEC7P4EU）| 2026-11-29 | 编码区间 SK015038~MED015275 | 来源清单 无（LLM_GEN 为主） | 覆盖: 新增 3/复用 18 | 缺口: 见 [REVIEW]

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('MED015273', '社区氛围维护', '[]', 'METHOD', NULL, '["FJ-ILEC7P4EU"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015274', '社区规则制定', '[]', 'METHOD', NULL, '["FJ-ILEC7P4EU"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015275', '话题策划', '[]', 'METHOD', NULL, '["FJ-ILEC7P4EU"]', 'LLM_GEN', NULL, 1, 2, NULL);

-- [REVIEW] MED015273 社区氛围维护

-- [REVIEW] MED015274 社区规则制定

-- [REVIEW] MED015275 话题策划

COMMIT;

-- BATCH: 行业 BOSS-001 互联网/AI × 职位 数据运营（职位码: 51-1YYNL8AFC6）| 2026-11-29 | 编码区间 MED015017~MED015277 | 来源清单 [960000006]MySQL 参考手册 | 覆盖: 新增 2/复用 19 | 缺口: 见 [REVIEW]

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK015276', '运营数据分析', '[]', 'SKILL', NULL, '["51-1YYNL8AFC6"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015277', '渠道数据对账', '[]', 'METHOD', NULL, '["51-1YYNL8AFC6"]', 'LLM_GEN', NULL, 1, 2, NULL);

-- [REVIEW] SK015276 运营数据分析

-- [REVIEW] MED015277 渠道数据对账

COMMIT;

-- BATCH: 行业 BOSS-001 互联网/AI × 职位 用户增长（职位码: JC-10VF8KD6OY）| 2026-11-29 | 编码区间 MED015017~MED015283 | 来源清单 [960000006]MySQL 参考手册 | 覆盖: 新增 6/复用 15 | 缺口: 见 [REVIEW]

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('MED015278', '增长模型搭建', '["AARRR模型"]', 'METHOD', NULL, '["JC-10VF8KD6OY"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015279', '裂变活动设计', '["裂变增长"]', 'METHOD', NULL, '["JC-10VF8KD6OY"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015280', '获客成本优化', '["CAC优化"]', 'METHOD', NULL, '["JC-10VF8KD6OY"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015281', '病毒系数分析', '["K因子分析"]', 'METHOD', NULL, '["JC-10VF8KD6OY"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015282', '增长瓶颈诊断', '[]', 'METHOD', NULL, '["JC-10VF8KD6OY"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015283', '落地页优化', '[]', 'METHOD', NULL, '["JC-10VF8KD6OY"]', 'LLM_GEN', NULL, 1, 2, NULL);

-- [REVIEW] MED015278 增长模型搭建

-- [REVIEW] MED015279 裂变活动设计

-- [REVIEW] MED015280 获客成本优化

-- [REVIEW] MED015281 病毒系数分析

-- [REVIEW] MED015282 增长瓶颈诊断

-- [REVIEW] MED015283 落地页优化

COMMIT;

-- BATCH: 行业 BOSS-001 互联网/AI × 职位 广告优化师（职位码: JC-1P1YGMP50）| 2026-11-29 | 编码区间 MED015017~MED015291 | 来源清单 [960000006]MySQL 参考手册 | 覆盖: 新增 8/复用 13 | 缺口: 见 [REVIEW]

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK015284', '信息流广告投放', '["信息流投放"]', 'SKILL', NULL, '["JC-1P1YGMP50"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015285', '竞价出价策略', '["竞价策略"]', 'METHOD', NULL, '["JC-1P1YGMP50"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015286', '广告预算管理', '[]', 'METHOD', NULL, '["JC-1P1YGMP50"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015287', '广告素材测试', '["素材AB测试"]', 'METHOD', NULL, '["JC-1P1YGMP50"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015288', '定向人群策略', '["人群定向"]', 'METHOD', NULL, '["JC-1P1YGMP50"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015289', '点击率优化', '["CTR优化"]', 'SKILL', NULL, '["JC-1P1YGMP50"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015290', '投放数据复盘', '[]', 'METHOD', NULL, '["JC-1P1YGMP50"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015291', '广告反作弊识别', '[]', 'METHOD', NULL, '["JC-1P1YGMP50"]', 'LLM_GEN', NULL, 1, 2, NULL);

-- [REVIEW] SK015284 信息流广告投放

-- [REVIEW] MED015285 竞价出价策略

-- [REVIEW] MED015286 广告预算管理

-- [REVIEW] MED015287 广告素材测试

-- [REVIEW] MED015288 定向人群策略

-- [REVIEW] SK015289 点击率优化

-- [REVIEW] MED015290 投放数据复盘

-- [REVIEW] MED015291 广告反作弊识别

COMMIT;

-- BATCH: 行业 BOSS-001 互联网/AI × 职位 SEO专员（职位码: FJ-1KRDQ6OSXM）| 2026-11-29 | 编码区间 MED015004~MED015298 | 来源清单 [960000003]MDN Web Docs 开发者文档 [960000020]Google 搜索中心文档(SEO) | 覆盖: 新增 7/复用 14 | 缺口: 见 [REVIEW]

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('MED015292', '关键词研究', '["关键词挖掘"]', 'METHOD', NULL, '["FJ-1KRDQ6OSXM"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015293', '站内优化', '["TDK优化"]', 'METHOD', NULL, '["FJ-1KRDQ6OSXM"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015294', '外链建设', '[]', 'METHOD', NULL, '["FJ-1KRDQ6OSXM"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015295', '搜索引擎收录优化', '["收录优化"]', 'METHOD', NULL, '["FJ-1KRDQ6OSXM"]', 'STANDARD', NULL, 1, 2, '["960000020"]'),

  ('MED015296', '网站结构优化', '[]', 'METHOD', NULL, '["FJ-1KRDQ6OSXM"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015297', 'SEO 效果监测', '[]', 'SKILL', NULL, '["FJ-1KRDQ6OSXM"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015298', '移动SEO优化', '[]', 'METHOD', NULL, '["FJ-1KRDQ6OSXM"]', 'LLM_GEN', NULL, 1, 2, NULL);

-- [REVIEW] MED015292 关键词研究

-- [REVIEW] MED015293 站内优化

-- [REVIEW] MED015294 外链建设

-- [REVIEW] MED015296 网站结构优化

-- [REVIEW] SK015297 SEO 效果监测

-- [REVIEW] MED015298 移动SEO优化

COMMIT;

-- BATCH: 行业 BOSS-001 互联网/AI × 职位 项目经理（职位码: LI-ZS97P3RMF）| 2026-11-29 | 编码区间 MED015008~EXP015306 | 来源清单 [960000011]Scrum 指南 | 覆盖: 新增 8/复用 12 | 缺口: 见 [REVIEW]

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('MED015299', '项目计划制定', '["项目排期","WBS分解"]', 'METHOD', NULL, '["LI-ZS97P3RMF"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015300', '需求变更控制', '[]', 'METHOD', NULL, '["LI-ZS97P3RMF"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015301', '干系人管理', '["干系人沟通"]', 'SKILL', NULL, '["LI-ZS97P3RMF"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015302', '项目进度跟踪', '["进度管理"]', 'SKILL', NULL, '["LI-ZS97P3RMF"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015303', '项目复盘', '["复盘会组织"]', 'METHOD', NULL, '["LI-ZS97P3RMF"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015304', '里程碑管理', '[]', 'METHOD', NULL, '["LI-ZS97P3RMF"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015305', '项目文档管理', '[]', 'METHOD', NULL, '["LI-ZS97P3RMF"]', 'LLM_GEN', NULL, 1, 2, NULL),

-- [REVIEW] MED015299 项目计划制定

-- [REVIEW] MED015300 需求变更控制

-- [REVIEW] SK015301 干系人管理

-- [REVIEW] SK015302 项目进度跟踪

-- [REVIEW] MED015303 项目复盘

-- [REVIEW] MED015304 里程碑管理

-- [REVIEW] MED015305 项目文档管理

-- [REVIEW] EXP015306 三年项目管理经验

COMMIT;

-- BATCH: 行业 BOSS-001 互联网/AI × 职位 售前解决方案经理（职位码: JC-ELRETYUDN）| 2026-11-29 | 编码区间 SK015001~SK015315 | 来源清单 无（LLM_GEN 为主） | 覆盖: 新增 9/复用 11 | 缺口: 见 [REVIEW]

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK015307', '解决方案设计', '[]', 'SKILL', NULL, '["JC-ELRETYUDN"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015308', '投标书撰写', '["标书撰写","投标方案"]', 'SKILL', NULL, '["JC-ELRETYUDN"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015309', '客户需求挖掘', '["销售需求挖掘"]', 'SKILL', NULL, '["JC-ELRETYUDN"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015310', '产品演示讲解', '["产品Demo演示"]', 'SKILL', NULL, '["JC-ELRETYUDN"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015311', '技术方案宣讲', '[]', 'SKILL', NULL, '["JC-ELRETYUDN"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015312', '商务谈判支持', '[]', 'METHOD', NULL, '["JC-ELRETYUDN"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015313', '客户关系维护', '[]', 'SKILL', NULL, '["JC-ELRETYUDN"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015314', '招投标流程管理', '["招投标"]', 'METHOD', NULL, '["JC-ELRETYUDN"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015315', '行业解决方案沉淀', '[]', 'SKILL', NULL, '["JC-ELRETYUDN"]', 'LLM_GEN', NULL, 1, 2, NULL);

-- [REVIEW] SK015307 解决方案设计

-- [REVIEW] SK015308 投标书撰写

-- [REVIEW] SK015309 客户需求挖掘

-- [REVIEW] SK015310 产品演示讲解

-- [REVIEW] SK015311 技术方案宣讲

-- [REVIEW] MED015312 商务谈判支持

-- [REVIEW] SK015313 客户关系维护

-- [REVIEW] MED015314 招投标流程管理

-- [REVIEW] SK015315 行业解决方案沉淀

COMMIT;

-- BATCH: 行业 BOSS-001 互联网/AI × 职位 客服（职位码: 51-K0MDZOS5R）| 2026-11-29 | 编码区间 SK015021~MED015324 | 来源清单 [960000006]MySQL 参考手册 | 覆盖: 新增 9/复用 11 | 缺口: 见 [REVIEW]

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK015316', '在线客服接待', '["在线咨询接待"]', 'SKILL', NULL, '["51-K0MDZOS5R"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015317', '工单系统操作', '["工单处理"]', 'SKILL', NULL, '["51-K0MDZOS5R"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015318', '服务话术规范', '["客服话术"]', 'SKILL', NULL, '["51-K0MDZOS5R"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015319', '情绪安抚技巧', '["客户情绪安抚"]', 'SKILL', NULL, '["51-K0MDZOS5R"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015320', '多任务并行处理', '[]', 'SKILL', NULL, '["51-K0MDZOS5R"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015321', '服务质检标准', '["客服质检"]', 'METHOD', NULL, '["51-K0MDZOS5R"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015322', '客户信息登记', '[]', 'SKILL', NULL, '["51-K0MDZOS5R"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015323', 'FAQ 知识库维护', '["FAQ维护","常见问题库"]', 'SKILL', NULL, '["51-K0MDZOS5R"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015324', '疑难问题升级处理', '["工单升级"]', 'METHOD', NULL, '["51-K0MDZOS5R"]', 'LLM_GEN', NULL, 1, 2, NULL);

-- [REVIEW] SK015316 在线客服接待

-- [REVIEW] SK015317 工单系统操作

-- [REVIEW] SK015318 服务话术规范

-- [REVIEW] SK015319 情绪安抚技巧

-- [REVIEW] SK015320 多任务并行处理

-- [REVIEW] MED015321 服务质检标准

-- [REVIEW] SK015322 客户信息登记

-- [REVIEW] SK015323 FAQ 知识库维护

-- [REVIEW] MED015324 疑难问题升级处理

COMMIT;

-- BATCH: 行业 BOSS-001 互联网/AI × 职位 技术文档工程师（职位码: 51-LSPM8WURI）| 2026-11-29 | 编码区间 MED015015~TOL015332 | 来源清单 [960000003]MDN Web Docs 开发者文档 [960000014]Git 官方文档 | 覆盖: 新增 8/复用 12 | 缺口: 见 [REVIEW]

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK015325', 'API 文档编写', '["接口文档编写"]', 'SKILL', NULL, '["51-LSPM8WURI"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015326', '技术文档撰写规范', '["文档规范"]', 'METHOD', NULL, '["51-LSPM8WURI"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015327', '架构图绘制', '["技术架构图"]', 'SKILL', NULL, '["51-LSPM8WURI"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015328', '文档版本管理', '[]', 'METHOD', NULL, '["51-LSPM8WURI"]', 'STANDARD', NULL, 1, 2, '["960000014"]'),

  ('MED015329', '术语表维护', '[]', 'METHOD', NULL, '["51-LSPM8WURI"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015330', '文档国际化', '["文档多语言"]', 'SKILL', NULL, '["51-LSPM8WURI"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015331', '发布说明编写', '["Release Notes"]', 'SKILL', NULL, '["51-LSPM8WURI"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('TOL015332', 'Markdown 排版', '["Markdown"]', 'TOOL', NULL, '["51-LSPM8WURI"]', 'LLM_GEN', NULL, 1, 2, NULL);

-- [REVIEW] SK015325 API 文档编写

-- [REVIEW] MED015326 技术文档撰写规范

-- [REVIEW] SK015327 架构图绘制

-- [REVIEW] MED015329 术语表维护

-- [REVIEW] SK015330 文档国际化

-- [REVIEW] SK015331 发布说明编写

-- [REVIEW] TOL015332 Markdown 排版

COMMIT;


-- BATCH: 行业 改名修正 | 2026-11-30 | 修复波第5步违规通用词统一改名 | 本批为战役层授权的唯一「改写」例外：违规通用词按第3步⑥命名约束改名（码不变，仅 concept_name 替换），原行已删除，新行如下 | 覆盖: 违规改名 | 缺口: 无
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('EXP015039', '十年产品管理经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"10年以上产品经验并管理过20人以上产品团队"}', '["FJ-25R00CZQ82"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('EXP015081', '三年后端开发经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"3年以上Java后端开发经验并支撑过高并发线上系统"}', '["JC-20MWZD6KNE"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('EXP015184', '两年算法研究经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"2年以上机器学习算法落地经验并有论文或专利成果"}', '["LI-ECBDJSEUX"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('EXP015213', '八年技术管理经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"8年以上研发经验且管理过30人以上研发团队"}', '["51-1BS4KC2QWH"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('EXP015227', '三年UI设计经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"3年以上UI设计经验并有已上线App作品"}', '["51-1NIIXNWLFX"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('EXP015306', '三年项目管理经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"3年以上互联网项目管理经验，主导过10人以上跨职能项目"}', '["LI-ZS97P3RMF"]', 'LLM_GEN', NULL, 1, 2, NULL);
COMMIT;
-- [改名修正] 2026-11-30 修复波：本树 6 条违规通用词已按建议限定名改名（码/别名/关联不变），清单见修复波验收记录。

-- 来源登记: [998000001] BOSS直聘互联网·AI行业树职位JD经验语料 | 本仓库 | file:docs/知识库/技能库/BOSS/
-- BATCH: 行业 BOSS-001 互联网·AI × 经验标签补建 | 2026-11-30 | 编码区间 EXP210001~EXP210012 | 新增 12 条 | 来源清单 [998000001] | 覆盖: 12 个职位各1条行业限定L2(带行业/场景限定) | 缺口: 每职位3-8条目标留待后续波次
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('EXP210001', '互联网内容运营与爆款打造经验', '[]', 'EXPERIENCE', '{"scope":"任职于互联网/AI行业相关职位","evidence_criteria":["简历任职记录覆盖互联网内容运营与爆款打造核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["51-268I3M8IKN"]', 'MINED', NULL, 1, 2, '[998000001]'),
  ('EXP210002', '互联网新媒体矩阵运营经验', '[]', 'EXPERIENCE', '{"scope":"任职于互联网/AI行业相关职位","evidence_criteria":["简历任职记录覆盖互联网新媒体矩阵运营核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["51-HZBGBKHUP"]', 'MINED', NULL, 1, 2, '[998000001]'),
  ('EXP210003', '互联网平台用户客服与投诉处理经验', '[]', 'EXPERIENCE', '{"scope":"任职于互联网/AI行业相关职位","evidence_criteria":["简历任职记录覆盖互联网平台用户客服与投诉处理核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["51-K0MDZOS5R"]', 'MINED', NULL, 1, 2, '[998000001]'),
  ('EXP210004', '互联网大型系统架构设计经验', '[]', 'EXPERIENCE', '{"scope":"任职于互联网/AI行业相关职位","evidence_criteria":["简历任职记录覆盖互联网大型系统架构设计核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["51-M9BMN9CI5"]', 'MINED', NULL, 1, 2, '[998000001]'),
  ('EXP210005', '互联网搜索引擎优化SEO获客经验', '[]', 'EXPERIENCE', '{"scope":"任职于互联网/AI行业相关职位","evidence_criteria":["简历任职记录覆盖互联网搜索引擎优化SEO获客核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["FJ-1KRDQ6OSXM"]', 'MINED', NULL, 1, 2, '[998000001]'),
  ('EXP210006', '互联网用户增长与裂变获客经验', '[]', 'EXPERIENCE', '{"scope":"任职于互联网/AI行业相关职位","evidence_criteria":["简历任职记录覆盖互联网用户增长与裂变获客核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-10VF8KD6OY"]', 'MINED', NULL, 1, 2, '[998000001]'),
  ('EXP210007', '互联网广告投放优化经验', '[]', 'EXPERIENCE', '{"scope":"任职于互联网/AI行业相关职位","evidence_criteria":["简历任职记录覆盖互联网广告投放优化核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-1P1YGMP50"]', 'MINED', NULL, 1, 2, '[998000001]'),
  ('EXP210008', '互联网大数据平台开发经验', '[]', 'EXPERIENCE', '{"scope":"任职于互联网/AI行业相关职位","evidence_criteria":["简历任职记录覆盖互联网大数据平台开发核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-1UDWX7TBPV"]', 'MINED', NULL, 1, 2, '[998000001]'),
  ('EXP210009', '互联网Web前端开发经验', '[]', 'EXPERIENCE', '{"scope":"任职于互联网/AI行业相关职位","evidence_criteria":["简历任职记录覆盖互联网Web前端开发核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-2FWOWX0FOB"]', 'MINED', NULL, 1, 2, '[998000001]'),
  ('EXP210010', '互联网产品运营与数据复盘经验', '[]', 'EXPERIENCE', '{"scope":"任职于互联网/AI行业相关职位","evidence_criteria":["简历任职记录覆盖互联网产品运营与数据复盘核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-2IBHTVJFV"]', 'MINED', NULL, 1, 2, '[998000001]'),
  ('EXP210011', '互联网业务数据分析与洞察经验', '[]', 'EXPERIENCE', '{"scope":"任职于互联网/AI行业相关职位","evidence_criteria":["简历任职记录覆盖互联网业务数据分析与洞察核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["LI-PQ7J0E2GB"]', 'MINED', NULL, 1, 2, '[998000001]'),
  ('EXP210012', '互联网用户研究与人因测试经验', '[]', 'EXPERIENCE', '{"scope":"任职于互联网/AI行业相关职位","evidence_criteria":["简历任职记录覆盖互联网用户研究与人因测试核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-UDVSTDPFV"]', 'MINED', NULL, 1, 2, '[998000001]');
COMMIT;
-- [REVIEW] EXP210001 互联网内容运营与爆款打造经验 待人工复核
-- [REVIEW] EXP210002 互联网新媒体矩阵运营经验 待人工复核
-- [REVIEW] EXP210003 互联网平台用户客服与投诉处理经验 待人工复核
-- [REVIEW] EXP210004 互联网大型系统架构设计经验 待人工复核
-- [REVIEW] EXP210005 互联网搜索引擎优化SEO获客经验 待人工复核
-- [REVIEW] EXP210006 互联网用户增长与裂变获客经验 待人工复核
-- [REVIEW] EXP210007 互联网广告投放优化经验 待人工复核
-- [REVIEW] EXP210008 互联网大数据平台开发经验 待人工复核
-- [REVIEW] EXP210009 互联网Web前端开发经验 待人工复核
-- [REVIEW] EXP210010 互联网产品运营与数据复盘经验 待人工复核
-- [REVIEW] EXP210011 互联网业务数据分析与洞察经验 待人工复核
-- [REVIEW] EXP210012 互联网用户研究与人因测试经验 待人工复核
