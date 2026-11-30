-- kb_skill 技能词表批量数据，由词表构建 Agent 追加
SET NAMES utf8mb4;
-- =============================================================
-- 行业 BOSS-004 计算机软件 技能树 | 2026-11-29 | 新架构 Agent N2 按职位驱动抽取
-- 结构：抽取单元=04具体职位，每职位独立批次；job_families_json=04职位码数组；跨职位共享概念共用 SK 码
-- =============================================================
-- BATCH: 行业 BOSS-004 计算机软件 × 职位 前端开发工程师（职位码: JC-C70WY30AC）| 2026-11-29 | 编码区间 SK032001~EXP032024 | 来源清单 [970000005] 计算机程序设计员国家职业技能标准（2022年版） | 人力资源社会保障部办公厅 工业和信息化部办公厅 | https://www.softline.org.cn/Attachment/Files?p=2022/10/28/0e247094-23fc-429b-a00b-87228a018892.pdf | 覆盖: 新建24词复用1词，页面开发与前端工程化 | 缺口: 客户端原生与3D方向留专岗
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK032001', '前端与客户端技术', '[]', 'SKILL', NULL, '["JC-C70WY30AC"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK032002', '网页页面开发与还原', '["页面还原","切图开发"]', 'SKILL', NULL, '["JC-C70WY30AC"]', 'STANDARD', 'SK032001', 2, 2, '[970000005]'),
  ('SK032003', 'HTML-CSS布局与样式开发', '["页面布局","样式开发"]', 'SKILL', NULL, '["JC-C70WY30AC"]', 'STANDARD', 'SK032001', 2, 2, '[970000005]'),
  ('SK032004', 'JavaScript交互开发', '["交互逻辑","JS开发"]', 'SKILL', NULL, '["JC-C70WY30AC"]', 'STANDARD', 'SK032001', 2, 2, '[970000005]'),
  ('SK032005', '前端框架应用', '["组件化开发","主流框架"]', 'SKILL', NULL, '["JC-C70WY30AC"]', 'LLM_GEN', 'SK032001', 2, 2, NULL),
  ('SK032006', '浏览器兼容与适配调试', '["兼容调试","响应式适配"]', 'SKILL', NULL, '["JC-C70WY30AC"]', 'LLM_GEN', 'SK032001', 2, 2, NULL),
  ('SK032007', '前端工程化与打包构建', '["打包构建","前端工程化"]', 'SKILL', NULL, '["JC-C70WY30AC"]', 'LLM_GEN', 'SK032001', 2, 2, NULL),
  ('SK032008', '接口联调与数据对接', '["接口联调"]', 'SKILL', NULL, '["JC-C70WY30AC"]', 'LLM_GEN', 'SK032001', 2, 2, NULL),
  ('SK032009', '小程序开发', '["轻应用开发","小程序"]', 'SKILL', NULL, '["JC-C70WY30AC"]', 'LLM_GEN', 'SK032001', 2, 2, NULL),
  ('TOL032010', '浏览器开发者工具使用', '["页面调试工具"]', 'TOOL', NULL, '["JC-C70WY30AC"]', 'LLM_GEN', 'SK032001', 2, 2, NULL),
  ('SK032011', 'TypeScript类型开发', '["类型系统开发"]', 'SKILL', NULL, '["JC-C70WY30AC"]', 'LLM_GEN', 'SK032001', 2, 2, NULL),
  ('SK032012', '跨端方案开发', '["混合开发","跨端框架"]', 'SKILL', NULL, '["JC-C70WY30AC"]', 'LLM_GEN', 'SK032001', 2, 2, NULL),
  ('SK032013', '埋点接入与前端监控', '["前端埋点","监控接入"]', 'SKILL', NULL, '["JC-C70WY30AC"]', 'LLM_GEN', 'SK032001', 2, 2, NULL),
  ('SK032014', '组件库建设与维护', '["公共组件","组件库"]', 'SKILL', NULL, '["JC-C70WY30AC"]', 'LLM_GEN', 'SK032001', 2, 2, NULL),
  ('SK032015', 'UI还原度核对', '["视觉还原","设计稿核对"]', 'SKILL', NULL, '["JC-C70WY30AC"]', 'LLM_GEN', 'SK032001', 2, 2, NULL),
  ('SK032016', '状态管理与数据流设计', '["状态管理","数据流"]', 'SKILL', NULL, '["JC-C70WY30AC"]', 'LLM_GEN', 'SK032001', 2, 2, NULL),
  ('SK032017', '前端安全防护(XSS-CSRF)', '["前端安全","注入防护"]', 'SKILL', NULL, '["JC-C70WY30AC"]', 'LLM_GEN', 'SK032001', 2, 2, NULL),
  ('SK032018', '软件开发工程', '[]', 'SKILL', NULL, '["JC-C70WY30AC"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK032019', '代码评审', '["代码走查"]', 'SKILL', NULL, '["JC-C70WY30AC"]', 'LLM_GEN', 'SK032018', 2, 2, NULL),
  ('TOL032020', 'Git版本管理', '["代码版本管理","分支管理"]', 'TOOL', NULL, '["JC-C70WY30AC"]', 'LLM_GEN', 'SK032018', 2, 2, NULL),
  ('SK032021', '单元测试编写', '["单测编写"]', 'SKILL', NULL, '["JC-C70WY30AC"]', 'LLM_GEN', 'SK032018', 2, 2, NULL),
  ('SK032022', '需求分析与技术方案设计', '["技术方案设计"]', 'SKILL', NULL, '["JC-C70WY30AC"]', 'LLM_GEN', 'SK032018', 2, 2, NULL),
  ('SK032023', '敏捷开发协作', '["迭代协作","站会协作"]', 'SKILL', NULL, '["JC-C70WY30AC"]', 'LLM_GEN', 'SK032018', 2, 2, NULL),
  ('EXP032024', '有前端项目从开发到上线完整经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["独立完成页面模块开发与上线","有性能优化前后对比案例"]}', '["JC-C70WY30AC"]', 'LLM_GEN', 'SK032018', 2, 2, NULL));
COMMIT;
-- [REVIEW] SK032001 前端与客户端技术 | 结构根节点 LLM_GEN 待人工补充来源
-- [REVIEW] SK032005 前端框架应用 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032006 浏览器兼容与适配调试 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032007 前端工程化与打包构建 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032008 接口联调与数据对接 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032009 小程序开发 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL032010 浏览器开发者工具使用 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032011 TypeScript类型开发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032012 跨端方案开发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032013 埋点接入与前端监控 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032014 组件库建设与维护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032015 UI还原度核对 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032016 状态管理与数据流设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032017 前端安全防护(XSS-CSRF) | LLM_GEN 待人工补充来源
-- [REVIEW] SK032018 软件开发工程 | 结构根节点 LLM_GEN 待人工补充来源
-- [REVIEW] SK032019 代码评审 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL032020 Git版本管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032021 单元测试编写 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032022 需求分析与技术方案设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032023 敏捷开发协作 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP032024 有前端项目从开发到上线完整经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-004 计算机软件 × 职位 后端开发工程师（职位码: JC-19OYZUX68L）| 2026-11-29 | 编码区间 SK032025~EXP032044 | 来源清单 [970000005] 计算机程序设计员国家职业技能标准（2022年版） | 人力资源社会保障部办公厅 工业和信息化部办公厅 | https://www.softline.org.cn/Attachment/Files?p=2022/10/28/0e247094-23fc-429b-a00b-87228a018892.pdf | 覆盖: 新建20词复用3词，服务端业务与高并发 | 缺口: 特定语言深度留语言专岗
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK032025', '服务端与数据库技术', '[]', 'SKILL', NULL, '["JC-19OYZUX68L"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK032026', '服务端业务逻辑开发', '["后端开发","业务逻辑实现"]', 'SKILL', NULL, '["JC-19OYZUX68L"]', 'STANDARD', 'SK032025', 2, 2, '[970000005]'),
  ('SK032027', 'RESTful接口设计', '["API设计","REST接口"]', 'SKILL', NULL, '["JC-19OYZUX68L"]', 'LLM_GEN', 'SK032025', 2, 2, NULL),
  ('SK032028', '数据库建模与SQL优化', '["数据库设计","慢查询优化"]', 'SKILL', NULL, '["JC-19OYZUX68L"]', 'LLM_GEN', 'SK032025', 2, 2, NULL),
  ('SK032029', '缓存设计与使用', '["缓存架构","缓存穿透处理"]', 'SKILL', NULL, '["JC-19OYZUX68L"]', 'LLM_GEN', 'SK032025', 2, 2, NULL),
  ('SK032030', '消息队列与异步处理', '["异步任务","消息队列"]', 'SKILL', NULL, '["JC-19OYZUX68L"]', 'LLM_GEN', 'SK032025', 2, 2, NULL),
  ('SK032031', '分布式服务与微服务治理', '["微服务","服务治理"]', 'SKILL', NULL, '["JC-19OYZUX68L"]', 'LLM_GEN', 'SK032025', 2, 2, NULL),
  ('SK032032', '高并发与限流设计', '["限流降级","高并发处理"]', 'SKILL', NULL, '["JC-19OYZUX68L"]', 'LLM_GEN', 'SK032025', 2, 2, NULL),
  ('SK032033', '事务与数据一致性保障', '["事务控制","一致性保障"]', 'SKILL', NULL, '["JC-19OYZUX68L"]', 'LLM_GEN', 'SK032025', 2, 2, NULL),
  ('SK032034', '权限与认证体系开发', '["鉴权","权限控制"]', 'SKILL', NULL, '["JC-19OYZUX68L"]', 'LLM_GEN', 'SK032025', 2, 2, NULL),
  ('SK032035', '定时任务与调度开发', '["调度任务"]', 'SKILL', NULL, '["JC-19OYZUX68L"]', 'LLM_GEN', 'SK032025', 2, 2, NULL),
  ('SK032036', '服务压测与容量评估', '["压测评估","容量评估"]', 'SKILL', NULL, '["JC-19OYZUX68L"]', 'LLM_GEN', 'SK032025', 2, 2, NULL),
  ('SK032037', '中间件使用与调优', '["中间件调优"]', 'SKILL', NULL, '["JC-19OYZUX68L"]', 'LLM_GEN', 'SK032025', 2, 2, NULL),
  ('SK032038', '数据库连接池与ORM使用', '["ORM使用","连接池配置"]', 'SKILL', NULL, '["JC-19OYZUX68L"]', 'LLM_GEN', 'SK032025', 2, 2, NULL),
  ('SK032039', '性能优化', '["性能调优"]', 'SKILL', NULL, '["JC-19OYZUX68L"]', 'LLM_GEN', 'SK032018', 2, 2, NULL),
  ('SK032040', '日志排查与故障定位', '["日志分析","故障排查"]', 'SKILL', NULL, '["JC-19OYZUX68L"]', 'LLM_GEN', 'SK032018', 2, 2, NULL),
  ('TOL032041', 'SQL编写与优化', '["SQL开发"]', 'TOOL', NULL, '["JC-19OYZUX68L"]', 'LLM_GEN', 'SK032018', 2, 2, NULL),
  ('TOL032042', 'Linux常用操作', '["Linux命令","Shell基础"]', 'TOOL', NULL, '["JC-19OYZUX68L"]', 'LLM_GEN', 'SK032018', 2, 2, NULL),
  ('SK032043', '接口设计与开发', '["接口开发"]', 'SKILL', NULL, '["JC-19OYZUX68L"]', 'LLM_GEN', 'SK032018', 2, 2, NULL),
  ('EXP032044', '有高并发服务端模块独立开发经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["独立负责过高并发模块","有线上故障处置案例"]}', '["JC-19OYZUX68L"]', 'LLM_GEN', 'SK032025', 2, 2, NULL));
COMMIT;
-- [REVIEW] SK032025 服务端与数据库技术 | 结构根节点 LLM_GEN 待人工补充来源
-- [REVIEW] SK032027 RESTful接口设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032028 数据库建模与SQL优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032029 缓存设计与使用 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032030 消息队列与异步处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032031 分布式服务与微服务治理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032032 高并发与限流设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032033 事务与数据一致性保障 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032034 权限与认证体系开发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032035 定时任务与调度开发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032036 服务压测与容量评估 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032037 中间件使用与调优 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032038 数据库连接池与ORM使用 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032039 性能优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032040 日志排查与故障定位 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL032041 SQL编写与优化 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL032042 Linux常用操作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032043 接口设计与开发 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP032044 有高并发服务端模块独立开发经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-004 计算机软件 × 职位 全栈工程师（职位码: JC-14SO5YRG5E）| 2026-11-29 | 编码区间 SK032045~EXP032051 | 来源清单 - | 覆盖: 新建7词复用14词，前后端一体化与部署 | 缺口: 大型分布式深度留架构批次
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK032045', '前后端一体化开发', '["全栈开发","端到端实现"]', 'SKILL', NULL, '["JC-14SO5YRG5E"]', 'LLM_GEN', 'SK032018', 2, 2, NULL),
  ('SK032046', '小型项目技术选型', '["技术选型"]', 'SKILL', NULL, '["JC-14SO5YRG5E"]', 'LLM_GEN', 'SK032018', 2, 2, NULL),
  ('SK032047', 'Nginx与反向代理配置', '["反向代理","网关配置"]', 'SKILL', NULL, '["JC-14SO5YRG5E"]', 'LLM_GEN', 'SK032025', 2, 2, NULL),
  ('SK032048', '运维与基础设施', '[]', 'SKILL', NULL, '["JC-14SO5YRG5E"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('TOL032049', '容器化部署工具', '["容器编排","镜像管理"]', 'TOOL', NULL, '["51-LP8H8AWAR"]', 'LLM_GEN', 'SK032048', 2, 2, NULL),
  ('TOL032050', 'CI-CD流水线工具', '["持续集成","流水线"]', 'TOOL', NULL, '["51-I3WMVI9VH"]', 'LLM_GEN', 'SK032048', 2, 2, NULL),
  ('EXP032051', '有独立交付全栈功能模块经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["独立交付过前后端完整功能","含部署与上线环节"]}', '["JC-14SO5YRG5E"]', 'LLM_GEN', 'SK032018', 2, 2, NULL));
COMMIT;
-- [REVIEW] SK032045 前后端一体化开发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032046 小型项目技术选型 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032047 Nginx与反向代理配置 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032048 运维与基础设施 | 结构根节点 LLM_GEN 待人工补充来源
-- [REVIEW] TOL032049 容器化部署工具 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL032050 CI-CD流水线工具 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP032051 有独立交付全栈功能模块经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-004 计算机软件 × 职位 Java开发工程师（职位码: JC-Q66K0A9IR）| 2026-11-29 | 编码区间 SK032052~EXP032061 | 来源清单 [970000005] 计算机程序设计员国家职业技能标准（2022年版） | 人力资源社会保障部办公厅 工业和信息化部办公厅 | https://www.softline.org.cn/Attachment/Files?p=2022/10/28/0e247094-23fc-429b-a00b-87228a018892.pdf | 覆盖: 新建10词复用11词，Java技术栈与JVM调优 | 缺口: 大数据组件留数据批次
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK032052', 'Java语言与JVM调优', '["JVM调优","Java开发"]', 'SKILL', NULL, '["JC-Q66K0A9IR"]', 'LLM_GEN', 'SK032025', 2, 2, NULL),
  ('SK032053', 'Spring框架开发', '["主流Java框架","依赖注入"]', 'SKILL', NULL, '["JC-Q66K0A9IR"]', 'LLM_GEN', 'SK032025', 2, 2, NULL),
  ('SK032054', '多线程与并发编程', '["并发编程","线程池"]', 'SKILL', NULL, '["JC-Q66K0A9IR"]', 'STANDARD', 'SK032025', 2, 2, '[970000005]'),
  ('SK032055', '集合框架与数据结构应用', '["集合框架应用"]', 'SKILL', NULL, '["JC-Q66K0A9IR"]', 'LLM_GEN', 'SK032025', 2, 2, NULL),
  ('SK032056', 'MyBatis与ORM映射', '["ORM映射"]', 'SKILL', NULL, '["JC-Q66K0A9IR"]', 'LLM_GEN', 'SK032025', 2, 2, NULL),
  ('SK032057', '微服务框架开发', '["微服务框架","注册中心"]', 'SKILL', NULL, '["JC-Q66K0A9IR"]', 'LLM_GEN', 'SK032025', 2, 2, NULL),
  ('SK032058', '分布式事务处理', '["分布式事务"]', 'SKILL', NULL, '["JC-Q66K0A9IR"]', 'LLM_GEN', 'SK032025', 2, 2, NULL),
  ('SK032059', 'JVM内存模型与GC分析', '["GC分析","内存模型"]', 'SKILL', NULL, '["JC-Q66K0A9IR"]', 'LLM_GEN', 'SK032025', 2, 2, NULL),
  ('TOL032060', '依赖管理与构建工具', '["Maven构建","依赖管理"]', 'TOOL', NULL, '["JC-Q66K0A9IR"]', 'LLM_GEN', 'SK032025', 2, 2, NULL),
  ('EXP032061', '有Java后端模块独立开发与调优经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["独立负责Java模块开发","有JVM或SQL调优案例"]}', '["JC-Q66K0A9IR"]', 'LLM_GEN', 'SK032025', 2, 2, NULL));
COMMIT;
-- [REVIEW] SK032052 Java语言与JVM调优 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032053 Spring框架开发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032055 集合框架与数据结构应用 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032056 MyBatis与ORM映射 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032057 微服务框架开发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032058 分布式事务处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032059 JVM内存模型与GC分析 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL032060 依赖管理与构建工具 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP032061 有Java后端模块独立开发与调优经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-004 计算机软件 × 职位 Golang（职位码: FJ-MRVUBSQMV）| 2026-11-29 | 编码区间 SK032062~EXP032072 | 来源清单 - | 覆盖: 新建11词复用9词，Go高并发服务与云原生 | 缺口: 底层内核贡献留专岗
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK032062', 'Go语言并发编程', '["协程并发","channel通信"]', 'SKILL', NULL, '["FJ-MRVUBSQMV"]', 'LLM_GEN', 'SK032025', 2, 2, NULL),
  ('SK032063', 'Go微服务与RPC开发', '["远程调用开发","微服务"]', 'SKILL', NULL, '["FJ-MRVUBSQMV"]', 'LLM_GEN', 'SK032025', 2, 2, NULL),
  ('SK032064', 'Go性能剖析与调优', '["性能剖析"]', 'SKILL', NULL, '["FJ-MRVUBSQMV"]', 'LLM_GEN', 'SK032025', 2, 2, NULL),
  ('SK032065', '内存管理与垃圾回收调优', '["内存调优"]', 'SKILL', NULL, '["FJ-MRVUBSQMV"]', 'LLM_GEN', 'SK032025', 2, 2, NULL),
  ('SK032066', '高并发网络编程', '["网络编程","长连接服务"]', 'SKILL', NULL, '["FJ-MRVUBSQMV"]', 'LLM_GEN', 'SK032025', 2, 2, NULL),
  ('SK032067', '云原生后端服务开发', '["云原生开发"]', 'SKILL', NULL, '["FJ-MRVUBSQMV"]', 'LLM_GEN', 'SK032025', 2, 2, NULL),
  ('SK032068', '协程池与资源复用设计', '["协程池设计"]', 'SKILL', NULL, '["FJ-MRVUBSQMV"]', 'LLM_GEN', 'SK032025', 2, 2, NULL),
  ('SK032069', '服务网关与负载均衡', '["负载均衡","网关路由"]', 'SKILL', NULL, '["FJ-MRVUBSQMV"]', 'LLM_GEN', 'SK032025', 2, 2, NULL),
  ('SK032070', '性能基准测试编写', '["基准测试"]', 'SKILL', NULL, '["FJ-MRVUBSQMV"]', 'LLM_GEN', 'SK032025', 2, 2, NULL),
  ('SK032071', '跨平台编译与交付', '["交叉编译"]', 'SKILL', NULL, '["FJ-MRVUBSQMV"]', 'LLM_GEN', 'SK032025', 2, 2, NULL),
  ('EXP032072', '有Go高并发服务开发上线经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["独立开发Go服务并上线","有内存或性能调优案例"]}', '["FJ-MRVUBSQMV"]', 'LLM_GEN', 'SK032025', 2, 2, NULL));
COMMIT;
-- [REVIEW] SK032062 Go语言并发编程 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032063 Go微服务与RPC开发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032064 Go性能剖析与调优 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032065 内存管理与垃圾回收调优 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032066 高并发网络编程 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032067 云原生后端服务开发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032068 协程池与资源复用设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032069 服务网关与负载均衡 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032070 性能基准测试编写 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032071 跨平台编译与交付 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP032072 有Go高并发服务开发上线经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-004 计算机软件 × 职位 Android工程师（职位码: ZT-8WVNK9XC）| 2026-11-29 | 编码区间 SK032073~EXP032087 | 来源清单 - | 覆盖: 新建15词复用5词，安卓应用开发与性能 | 缺口: 系统级ROM定制留专岗
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK032073', 'Android应用开发', '["安卓开发"]', 'SKILL', NULL, '["ZT-8WVNK9XC"]', 'LLM_GEN', 'SK032001', 2, 2, NULL),
  ('SK032074', 'Android四大组件与生命周期', '["组件生命周期"]', 'SKILL', NULL, '["ZT-8WVNK9XC"]', 'LLM_GEN', 'SK032001', 2, 2, NULL),
  ('SK032075', 'UI适配与Material设计实现', '["UI适配"]', 'SKILL', NULL, '["ZT-8WVNK9XC"]', 'LLM_GEN', 'SK032001', 2, 2, NULL),
  ('SK032076', 'Android性能优化', '["内存优化","卡顿优化"]', 'SKILL', NULL, '["ZT-8WVNK9XC"]', 'LLM_GEN', 'SK032001', 2, 2, NULL),
  ('SK032077', '网络请求与数据缓存', '["网络库封装"]', 'SKILL', NULL, '["ZT-8WVNK9XC"]', 'LLM_GEN', 'SK032001', 2, 2, NULL),
  ('SK032078', '应用打包与签名发布', '["打包签名","应用上架"]', 'SKILL', NULL, '["ZT-8WVNK9XC"]', 'LLM_GEN', 'SK032001', 2, 2, NULL),
  ('SK032079', '兼容性适配与机型调试', '["机型适配"]', 'SKILL', NULL, '["ZT-8WVNK9XC"]', 'LLM_GEN', 'SK032001', 2, 2, NULL),
  ('SK032080', 'Android音视频与相机调用', '["音视频调用"]', 'SKILL', NULL, '["ZT-8WVNK9XC"]', 'LLM_GEN', 'SK032001', 2, 2, NULL),
  ('SK032081', '推送与后台任务开发', '["推送开发"]', 'SKILL', NULL, '["ZT-8WVNK9XC"]', 'LLM_GEN', 'SK032001', 2, 2, NULL),
  ('SK032082', '崩溃收集与ANR分析', '["崩溃分析","ANR分析"]', 'SKILL', NULL, '["ZT-8WVNK9XC"]', 'LLM_GEN', 'SK032001', 2, 2, NULL),
  ('SK032083', 'Java-Kotlin混合开发', '["Kotlin开发"]', 'SKILL', NULL, '["ZT-8WVNK9XC"]', 'LLM_GEN', 'SK032001', 2, 2, NULL),
  ('SK032084', '热修复与动态化方案', '["热修复"]', 'SKILL', NULL, '["ZT-8WVNK9XC"]', 'LLM_GEN', 'SK032001', 2, 2, NULL),
  ('SK032085', '应用权限与隐私合规适配', '["隐私合规适配"]', 'SKILL', NULL, '["ZT-8WVNK9XC"]', 'LLM_GEN', 'SK032001', 2, 2, NULL),
  ('SK032086', '本地存储与数据库应用', '["本地存储","移动数据库"]', 'SKILL', NULL, '["ZT-8WVNK9XC"]', 'LLM_GEN', 'SK032001', 2, 2, NULL),
  ('EXP032087', '有Android应用独立开发与上架经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["独立开发安卓应用并上架","有性能优化案例"]}', '["ZT-8WVNK9XC"]', 'LLM_GEN', 'SK032001', 2, 2, NULL));
COMMIT;
-- [REVIEW] SK032073 Android应用开发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032074 Android四大组件与生命周期 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032075 UI适配与Material设计实现 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032076 Android性能优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032077 网络请求与数据缓存 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032078 应用打包与签名发布 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032079 兼容性适配与机型调试 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032080 Android音视频与相机调用 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032081 推送与后台任务开发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032082 崩溃收集与ANR分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032083 Java-Kotlin混合开发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032084 热修复与动态化方案 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032085 应用权限与隐私合规适配 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032086 本地存储与数据库应用 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP032087 有Android应用独立开发与上架经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-004 计算机软件 × 职位 iOS开发（职位码: NK-22OV377C85）| 2026-11-29 | 编码区间 SK032088~EXP032101 | 来源清单 - | 覆盖: 新建14词复用6词，苹果端开发与上架 | 缺口: macOS与/watchOS留专岗
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK032088', 'iOS应用开发', '["苹果端开发"]', 'SKILL', NULL, '["NK-22OV377C85"]', 'LLM_GEN', 'SK032001', 2, 2, NULL),
  ('SK032089', 'SwiftUI与界面搭建', '["界面搭建","自动布局"]', 'SKILL', NULL, '["NK-22OV377C85"]', 'LLM_GEN', 'SK032001', 2, 2, NULL),
  ('SK032090', '内存管理与ARC机制', '["ARC内存管理"]', 'SKILL', NULL, '["NK-22OV377C85"]', 'LLM_GEN', 'SK032001', 2, 2, NULL),
  ('SK032091', 'App Store发布与审核应对', '["应用上架","审核应对"]', 'SKILL', NULL, '["NK-22OV377C85"]', 'LLM_GEN', 'SK032001', 2, 2, NULL),
  ('SK032092', 'iOS性能与电量优化', '["电量优化"]', 'SKILL', NULL, '["NK-22OV377C85"]', 'LLM_GEN', 'SK032001', 2, 2, NULL),
  ('SK032093', 'iOS推送与后台刷新', '["消息推送","后台刷新"]', 'SKILL', NULL, '["NK-22OV377C85"]', 'LLM_GEN', 'SK032001', 2, 2, NULL),
  ('SK032094', '混合开发与WebView桥接', '["WebView桥接","混合开发"]', 'SKILL', NULL, '["NK-22OV377C85"]', 'LLM_GEN', 'SK032001', 2, 2, NULL),
  ('SK032095', '证书与签名管理', '["证书签名管理"]', 'SKILL', NULL, '["NK-22OV377C85"]', 'LLM_GEN', 'SK032001', 2, 2, NULL),
  ('SK032096', '崩溃与卡顿监控分析', '["崩溃监控"]', 'SKILL', NULL, '["NK-22OV377C85"]', 'LLM_GEN', 'SK032001', 2, 2, NULL),
  ('SK032097', 'Objective-C与Swift混编', '["Swift混编"]', 'SKILL', NULL, '["NK-22OV377C85"]', 'LLM_GEN', 'SK032001', 2, 2, NULL),
  ('SK032098', '数据持久化与沙箱管理', '["持久化存储"]', 'SKILL', NULL, '["NK-22OV377C85"]', 'LLM_GEN', 'SK032001', 2, 2, NULL),
  ('SK032099', '多线程与GCD应用', '["GCD多线程"]', 'SKILL', NULL, '["NK-22OV377C85"]', 'LLM_GEN', 'SK032001', 2, 2, NULL),
  ('SK032100', '应用内购与支付接入', '["内购接入"]', 'SKILL', NULL, '["NK-22OV377C85"]', 'LLM_GEN', 'SK032001', 2, 2, NULL),
  ('EXP032101', '有iOS应用独立开发与上架经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["独立开发iOS应用并过审上架","有崩溃率治理案例"]}', '["NK-22OV377C85"]', 'LLM_GEN', 'SK032001', 2, 2, NULL));
COMMIT;
-- [REVIEW] SK032088 iOS应用开发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032089 SwiftUI与界面搭建 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032090 内存管理与ARC机制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032091 App Store发布与审核应对 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032092 iOS性能与电量优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032093 iOS推送与后台刷新 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032094 混合开发与WebView桥接 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032095 证书与签名管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032096 崩溃与卡顿监控分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032097 Objective-C与Swift混编 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032098 数据持久化与沙箱管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032099 多线程与GCD应用 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032100 应用内购与支付接入 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP032101 有iOS应用独立开发与上架经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-004 计算机软件 × 职位 软件工程师（职位码: LI-1Q7HMDEV37）| 2026-11-29 | 编码区间 SK032102~EXP032114 | 来源清单 [970000005] 计算机程序设计员国家职业技能标准（2022年版） | 人力资源社会保障部办公厅 工业和信息化部办公厅 | https://www.softline.org.cn/Attachment/Files?p=2022/10/28/0e247094-23fc-429b-a00b-87228a018892.pdf | 覆盖: 新建13词复用8词，通用软件模块设计与交付 | 缺口: 特定技术栈深度留专岗
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK032102', '软件模块设计与编码', '["模块设计","编码实现"]', 'SKILL', NULL, '["LI-1Q7HMDEV37"]', 'STANDARD', 'SK032018', 2, 2, '[970000005]'),
  ('SK032103', '软件调试与问题修复', '["调试排错"]', 'SKILL', NULL, '["LI-1Q7HMDEV37"]', 'STANDARD', 'SK032018', 2, 2, '[970000005]'),
  ('SK032104', '面向对象设计与重构', '["面向对象设计","代码重构"]', 'SKILL', NULL, '["LI-1Q7HMDEV37"]', 'STANDARD', 'SK032018', 2, 2, '[970000005]'),
  ('SK032105', '软件工程规范执行', '["工程规范","过程规范"]', 'SKILL', NULL, '["LI-1Q7HMDEV37"]', 'STANDARD', 'SK032018', 2, 2, '[970000005]'),
  ('SK032106', '技术方案文档撰写', '["方案文档","设计文档"]', 'SKILL', NULL, '["51-LSPM8WURI"]', 'LLM_GEN', 'SK032018', 2, 2, NULL),
  ('SK032107', '数据结构与算法基础', '["数据结构","算法基础"]', 'SKILL', NULL, '["LI-ECBDJSEUX"]', 'LLM_GEN', 'SK032018', 2, 2, NULL),
  ('SK032108', '软件配置与构建管理', '["构建管理"]', 'SKILL', NULL, '["LI-1Q7HMDEV37"]', 'LLM_GEN', 'SK032018', 2, 2, NULL),
  ('SK032109', '缺陷修复与回归验证', '["缺陷修复","回归验证"]', 'SKILL', NULL, '["LI-1Q7HMDEV37"]', 'LLM_GEN', 'SK032018', 2, 2, NULL),
  ('SK032110', '技术调研与预研', '["技术预研"]', 'SKILL', NULL, '["LI-1Q7HMDEV37"]', 'LLM_GEN', 'SK032018', 2, 2, NULL),
  ('SK032111', '编码规范与静态检查', '["静态检查","编码规范"]', 'SKILL', NULL, '["LI-1Q7HMDEV37"]', 'LLM_GEN', 'SK032018', 2, 2, NULL),
  ('SK032112', '系统联调与集成', '["系统联调"]', 'SKILL', NULL, '["LI-1Q7HMDEV37"]', 'LLM_GEN', 'SK032018', 2, 2, NULL),
  ('SK032113', '版本发布与变更说明', '["发布说明","变更管理"]', 'SKILL', NULL, '["LI-1Q7HMDEV37"]', 'LLM_GEN', 'SK032018', 2, 2, NULL),
  ('EXP032114', '有软件功能模块设计与交付经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["独立完成模块设计到交付","有跨模块联调经历"]}', '["LI-1Q7HMDEV37"]', 'LLM_GEN', 'SK032018', 2, 2, NULL));
COMMIT;
-- [REVIEW] SK032106 技术方案文档撰写 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032107 数据结构与算法基础 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032108 软件配置与构建管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032109 缺陷修复与回归验证 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032110 技术调研与预研 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032111 编码规范与静态检查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032112 系统联调与集成 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032113 版本发布与变更说明 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP032114 有软件功能模块设计与交付经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-004 计算机软件 × 职位 嵌入式软件工程师（职位码: JC-2050Z9J8RB）| 2026-11-29 | 编码区间 SK032115~EXP032132 | 来源清单 - | 覆盖: 新建18词复用4词，嵌入式固件与外设开发 | 缺口: 车规与安全认证留专岗
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK032115', '嵌入式与系统底层', '[]', 'SKILL', NULL, '["JC-2050Z9J8RB"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK032116', '嵌入式C语言开发', '["嵌入式C开发"]', 'SKILL', NULL, '["JC-2050Z9J8RB"]', 'LLM_GEN', 'SK032115', 2, 2, NULL),
  ('SK032117', '单片机与外设驱动开发', '["单片机开发","外设驱动"]', 'SKILL', NULL, '["JC-2050Z9J8RB"]', 'LLM_GEN', 'SK032115', 2, 2, NULL),
  ('SK032118', 'RTOS实时系统开发', '["实时操作系统"]', 'SKILL', NULL, '["JC-2050Z9J8RB"]', 'LLM_GEN', 'SK032115', 2, 2, NULL),
  ('SK032119', '串口与总线协议调试', '["串口调试","总线调试"]', 'SKILL', NULL, '["JC-2050Z9J8RB"]', 'LLM_GEN', 'SK032115', 2, 2, NULL),
  ('SK032120', '交叉编译与固件烧录', '["固件烧录"]', 'SKILL', NULL, '["JC-2050Z9J8RB"]', 'LLM_GEN', 'SK032115', 2, 2, NULL),
  ('SK032121', '低功耗设计优化', '["低功耗优化"]', 'SKILL', NULL, '["JC-2050Z9J8RB"]', 'LLM_GEN', 'SK032115', 2, 2, NULL),
  ('SK032122', 'Bootloader与系统移植', '["系统移植"]', 'SKILL', NULL, '["JC-2050Z9J8RB"]', 'LLM_GEN', 'SK032115', 2, 2, NULL),
  ('SK032123', '硬件原理图与数据手册阅读', '["原理图阅读"]', 'SKILL', NULL, '["JC-2050Z9J8RB"]', 'LLM_GEN', 'SK032115', 2, 2, NULL),
  ('TOL032124', '示波器与逻辑分析仪使用', '["示波器调试"]', 'TOOL', NULL, '["JC-2050Z9J8RB"]', 'LLM_GEN', 'SK032115', 2, 2, NULL),
  ('SK032125', '嵌入式内存与资源优化', '["内存资源优化"]', 'SKILL', NULL, '["JC-2050Z9J8RB"]', 'LLM_GEN', 'SK032115', 2, 2, NULL),
  ('SK032126', '工业通信协议开发', '["Modbus协议","自定义协议"]', 'SKILL', NULL, '["JC-2050Z9J8RB"]', 'LLM_GEN', 'SK032115', 2, 2, NULL),
  ('SK032127', '固件升级与OTA方案', '["OTA升级"]', 'SKILL', NULL, '["JC-2050Z9J8RB"]', 'LLM_GEN', 'SK032115', 2, 2, NULL),
  ('SK032128', '中断与定时器编程', '["中断编程"]', 'SKILL', NULL, '["JC-2050Z9J8RB"]', 'LLM_GEN', 'SK032115', 2, 2, NULL),
  ('SK032129', '传感器数据采集与校准', '["传感器采集"]', 'SKILL', NULL, '["JC-2050Z9J8RB"]', 'LLM_GEN', 'SK032115', 2, 2, NULL),
  ('SK032130', 'Linux驱动开发', '["内核驱动","字符设备驱动"]', 'SKILL', NULL, '["JC-2050Z9J8RB"]', 'LLM_GEN', 'SK032115', 2, 2, NULL),
  ('TOL032131', '调试器与仿真器使用', '["JTAG调试","仿真器"]', 'TOOL', NULL, '["JC-2050Z9J8RB"]', 'LLM_GEN', 'SK032115', 2, 2, NULL),
  ('EXP032132', '有嵌入式产品从开发到量产经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["参与过量产嵌入式产品","有量产问题攻关案例"]}', '["JC-2050Z9J8RB"]', 'LLM_GEN', 'SK032115', 2, 2, NULL));
COMMIT;
-- [REVIEW] SK032115 嵌入式与系统底层 | 结构根节点 LLM_GEN 待人工补充来源
-- [REVIEW] SK032116 嵌入式C语言开发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032117 单片机与外设驱动开发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032118 RTOS实时系统开发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032119 串口与总线协议调试 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032120 交叉编译与固件烧录 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032121 低功耗设计优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032122 Bootloader与系统移植 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032123 硬件原理图与数据手册阅读 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL032124 示波器与逻辑分析仪使用 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032125 嵌入式内存与资源优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032126 工业通信协议开发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032127 固件升级与OTA方案 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032128 中断与定时器编程 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032129 传感器数据采集与校准 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032130 Linux驱动开发 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL032131 调试器与仿真器使用 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP032132 有嵌入式产品从开发到量产经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-004 计算机软件 × 职位 驱动工程师（职位码: HB-9W2QQ2BY5）| 2026-11-29 | 编码区间 SK032133~EXP032144 | 来源清单 - | 覆盖: 新建12词复用9词，内核驱动与板级支持 | 缺口: GPU等复杂外设留专岗
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK032133', '字符块与网络驱动框架', '["驱动框架"]', 'SKILL', NULL, '["HB-9W2QQ2BY5"]', 'LLM_GEN', 'SK032115', 2, 2, NULL),
  ('SK032134', '设备树与内核配置', '["设备树配置"]', 'SKILL', NULL, '["HB-9W2QQ2BY5"]', 'LLM_GEN', 'SK032115', 2, 2, NULL),
  ('SK032135', '内核调试与Oops分析', '["内核调试","Oops分析"]', 'SKILL', NULL, '["HB-9W2QQ2BY5"]', 'LLM_GEN', 'SK032115', 2, 2, NULL),
  ('SK032136', '中断与DMA编程', '["DMA编程"]', 'SKILL', NULL, '["HB-9W2QQ2BY5"]', 'LLM_GEN', 'SK032115', 2, 2, NULL),
  ('SK032137', '板级支持包开发', '["BSP开发"]', 'SKILL', NULL, '["HB-9W2QQ2BY5"]', 'LLM_GEN', 'SK032115', 2, 2, NULL),
  ('SK032138', '电源管理与休眠唤醒', '["电源管理"]', 'SKILL', NULL, '["HB-9W2QQ2BY5"]', 'LLM_GEN', 'SK032115', 2, 2, NULL),
  ('SK032139', '外设芯片手册研读', '["datasheet研读"]', 'SKILL', NULL, '["HB-9W2QQ2BY5"]', 'LLM_GEN', 'SK032115', 2, 2, NULL),
  ('SK032140', '驱动稳定性与压力测试', '["驱动压测"]', 'SKILL', NULL, '["HB-9W2QQ2BY5"]', 'LLM_GEN', 'SK032115', 2, 2, NULL),
  ('SK032141', '内核补丁管理', '["补丁管理"]', 'SKILL', NULL, '["HB-9W2QQ2BY5"]', 'LLM_GEN', 'SK032115', 2, 2, NULL),
  ('SK032142', '硬件信号测量与联调', '["硬件联调"]', 'SKILL', NULL, '["HB-9W2QQ2BY5"]', 'LLM_GEN', 'SK032115', 2, 2, NULL),
  ('SK032143', 'C语言与汇编调试', '["汇编调试"]', 'SKILL', NULL, '["HB-9W2QQ2BY5"]', 'LLM_GEN', 'SK032115', 2, 2, NULL),
  ('EXP032144', '有量产设备驱动交付与稳定性经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["交付过量产设备驱动","有稳定性专项经验"]}', '["HB-9W2QQ2BY5"]', 'LLM_GEN', 'SK032115', 2, 2, NULL));
COMMIT;
-- [REVIEW] SK032133 字符块与网络驱动框架 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032134 设备树与内核配置 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032135 内核调试与Oops分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032136 中断与DMA编程 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032137 板级支持包开发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032138 电源管理与休眠唤醒 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032139 外设芯片手册研读 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032140 驱动稳定性与压力测试 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032141 内核补丁管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032142 硬件信号测量与联调 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032143 C语言与汇编调试 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP032144 有量产设备驱动交付与稳定性经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-004 计算机软件 × 职位 算法工程师（职位码: LI-ECBDJSEUX）| 2026-11-29 | 编码区间 SK032145~SK032161 | 来源清单 - | 覆盖: 新建17词复用4词，算法建模与工程化落地 | 缺口: 细分方向深钻留专岗
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK032145', '算法与模型工程', '[]', 'SKILL', NULL, '["LI-ECBDJSEUX"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK032146', '算法设计与复杂度优化', '["算法设计"]', 'SKILL', NULL, '["LI-ECBDJSEUX"]', 'LLM_GEN', 'SK032145', 2, 2, NULL),
  ('SK032147', '机器学习建模', '["建模训练"]', 'SKILL', NULL, '["LI-ECBDJSEUX"]', 'LLM_GEN', 'SK032145', 2, 2, NULL),
  ('SK032148', '特征工程', '["特征构造"]', 'SKILL', NULL, '["LI-ECBDJSEUX"]', 'LLM_GEN', 'SK032145', 2, 2, NULL),
  ('SK032149', '模型训练与调参', '["调参","模型训练"]', 'SKILL', NULL, '["LI-ECBDJSEUX"]', 'LLM_GEN', 'SK032145', 2, 2, NULL),
  ('SK032150', '离线评估与在线AB验证', '["模型评估","AB验证"]', 'SKILL', NULL, '["LI-ECBDJSEUX"]', 'LLM_GEN', 'SK032145', 2, 2, NULL),
  ('SK032151', '模型部署与推理服务化', '["模型部署","推理服务"]', 'SKILL', NULL, '["LI-ECBDJSEUX"]', 'LLM_GEN', 'SK032145', 2, 2, NULL),
  ('TOL032152', 'Python科学计算生态', '["数据分析库","科学计算"]', 'TOOL', NULL, '["LI-ECBDJSEUX"]', 'LLM_GEN', 'SK032145', 2, 2, NULL),
  ('SK032153', '数据清洗与样本构建', '["样本构建","数据清洗"]', 'SKILL', NULL, '["LI-ECBDJSEUX"]', 'LLM_GEN', 'SK032145', 2, 2, NULL),
  ('SK032154', '线上指标监控与模型迭代', '["指标监控","模型迭代"]', 'SKILL', NULL, '["LI-ECBDJSEUX"]', 'LLM_GEN', 'SK032145', 2, 2, NULL),
  ('SK032155', '论文与前沿方法复现', '["方法复现"]', 'SKILL', NULL, '["LI-ECBDJSEUX"]', 'LLM_GEN', 'SK032145', 2, 2, NULL),
  ('SK032156', '大规模数据并行训练', '["分布式训练"]', 'SKILL', NULL, '["LI-ECBDJSEUX"]', 'LLM_GEN', 'SK032145', 2, 2, NULL),
  ('SK032157', '模型压缩与加速', '["模型压缩","量化加速"]', 'SKILL', NULL, '["LI-ECBDJSEUX"]', 'LLM_GEN', 'SK032145', 2, 2, NULL),
  ('EXP032158', '有算法模型上线并带来业务提升经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["模型上线带来可量化业务提升","能说明评估口径"]}', '["LI-ECBDJSEUX"]', 'LLM_GEN', 'SK032145', 2, 2, NULL),
  ('SK032159', '算法优化专题攻坚', '["专题攻坚"]', 'SKILL', NULL, '["LI-ECBDJSEUX"]', 'LLM_GEN', 'SK032145', 2, 2, NULL),
  ('SK032160', '业务指标与算法目标对齐', '["目标对齐"]', 'SKILL', NULL, '["LI-ECBDJSEUX"]', 'LLM_GEN', 'SK032145', 2, 2, NULL),
  ('SK032161', '推理资源与成本核算', '["推理成本核算"]', 'SKILL', NULL, '["LI-ECBDJSEUX"]', 'LLM_GEN', 'SK032145', 2, 2, NULL));
COMMIT;
-- [REVIEW] SK032145 算法与模型工程 | 结构根节点 LLM_GEN 待人工补充来源
-- [REVIEW] SK032146 算法设计与复杂度优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032147 机器学习建模 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032148 特征工程 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032149 模型训练与调参 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032150 离线评估与在线AB验证 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032151 模型部署与推理服务化 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL032152 Python科学计算生态 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032153 数据清洗与样本构建 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032154 线上指标监控与模型迭代 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032155 论文与前沿方法复现 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032156 大规模数据并行训练 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032157 模型压缩与加速 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP032158 有算法模型上线并带来业务提升经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032159 算法优化专题攻坚 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032160 业务指标与算法目标对齐 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032161 推理资源与成本核算 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-004 计算机软件 × 职位 机器学习（职位码: FJ-19F8WAK1T9）| 2026-11-29 | 编码区间 SK032162~SK032172 | 来源清单 - | 覆盖: 新建11词复用9词，机器学习建模与流水线 | 缺口: 强化学习方向留专岗
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK032162', '监督与无监督算法应用', '["监督学习","无监督学习"]', 'SKILL', NULL, '["FJ-19F8WAK1T9"]', 'LLM_GEN', 'SK032145', 2, 2, NULL),
  ('SK032163', '交叉验证与过拟合防治', '["交叉验证"]', 'SKILL', NULL, '["FJ-19F8WAK1T9"]', 'LLM_GEN', 'SK032145', 2, 2, NULL),
  ('SK032164', '分类回归与排序模型', '["排序模型"]', 'SKILL', NULL, '["FJ-19F8WAK1T9"]', 'LLM_GEN', 'SK032145', 2, 2, NULL),
  ('SK032165', '样本不均衡处理', '["样本不均衡"]', 'SKILL', NULL, '["FJ-19F8WAK1T9"]', 'LLM_GEN', 'SK032145', 2, 2, NULL),
  ('SK032166', '模型可解释性分析', '["可解释性"]', 'SKILL', NULL, '["FJ-19F8WAK1T9"]', 'LLM_GEN', 'SK032145', 2, 2, NULL),
  ('SK032167', '机器学习流水线搭建', '["ML流水线"]', 'SKILL', NULL, '["FJ-19F8WAK1T9"]', 'LLM_GEN', 'SK032145', 2, 2, NULL),
  ('SK032168', '特征存储与特征复用', '["特征库"]', 'SKILL', NULL, '["FJ-19F8WAK1T9"]', 'LLM_GEN', 'SK032145', 2, 2, NULL),
  ('SK032169', '模型版本与实验管理', '["实验管理"]', 'SKILL', NULL, '["FJ-19F8WAK1T9"]', 'LLM_GEN', 'SK032145', 2, 2, NULL),
  ('EXP032170', '有机器学习模型业务落地经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["有模型业务落地与效果追踪经历"]}', '["FJ-19F8WAK1T9"]', 'LLM_GEN', 'SK032145', 2, 2, NULL),
  ('SK032171', '模型上线监控与告警', '["上线监控"]', 'SKILL', NULL, '["FJ-19F8WAK1T9"]', 'LLM_GEN', 'SK032145', 2, 2, NULL),
  ('SK032172', '标注需求提出与验收', '["标注验收"]', 'SKILL', NULL, '["FJ-19F8WAK1T9"]', 'LLM_GEN', 'SK032145', 2, 2, NULL));
COMMIT;
-- [REVIEW] SK032162 监督与无监督算法应用 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032163 交叉验证与过拟合防治 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032164 分类回归与排序模型 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032165 样本不均衡处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032166 模型可解释性分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032167 机器学习流水线搭建 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032168 特征存储与特征复用 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032169 模型版本与实验管理 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP032170 有机器学习模型业务落地经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032171 模型上线监控与告警 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032172 标注需求提出与验收 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-004 计算机软件 × 职位 自然语言处理（职位码: FJ-1JS00JJ6Z0）| 2026-11-29 | 编码区间 SK032173~SK032186 | 来源清单 - | 覆盖: 新建14词复用6词，NLP建模与语义应用 | 缺口: 低资源语言方向留专岗
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK032173', '文本预处理与分词', '["分词","文本预处理"]', 'SKILL', NULL, '["FJ-1JS00JJ6Z0"]', 'LLM_GEN', 'SK032145', 2, 2, NULL),
  ('SK032174', '词向量与语义表示', '["词向量","语义表示"]', 'SKILL', NULL, '["FJ-1JS00JJ6Z0"]', 'LLM_GEN', 'SK032145', 2, 2, NULL),
  ('SK032175', '文本分类与情感分析', '["文本分类","情感分析"]', 'SKILL', NULL, '["FJ-1JS00JJ6Z0"]', 'LLM_GEN', 'SK032145', 2, 2, NULL),
  ('SK032176', '命名实体识别', '["实体识别"]', 'SKILL', NULL, '["FJ-1JS00JJ6Z0"]', 'LLM_GEN', 'SK032145', 2, 2, NULL),
  ('SK032177', '序列标注与信息抽取', '["信息抽取"]', 'SKILL', NULL, '["FJ-1JS00JJ6Z0"]', 'LLM_GEN', 'SK032145', 2, 2, NULL),
  ('SK032178', '预训练语言模型微调', '["模型微调"]', 'SKILL', NULL, '["FJ-1JS00JJ6Z0"]', 'LLM_GEN', 'SK032145', 2, 2, NULL),
  ('SK032179', '对话系统与意图识别', '["意图识别","对话管理"]', 'SKILL', NULL, '["FJ-1JS00JJ6Z0"]', 'LLM_GEN', 'SK032145', 2, 2, NULL),
  ('SK032180', '机器翻译与文本生成', '["文本生成"]', 'SKILL', NULL, '["FJ-1JS00JJ6Z0"]', 'LLM_GEN', 'SK032145', 2, 2, NULL),
  ('SK032181', '大规模语料处理', '["语料处理"]', 'SKILL', NULL, '["FJ-1JS00JJ6Z0"]', 'LLM_GEN', 'SK032145', 2, 2, NULL),
  ('SK032182', 'RAG检索增强应用', '["检索增强","知识库问答"]', 'SKILL', NULL, '["FJ-1JS00JJ6Z0"]', 'LLM_GEN', 'SK032145', 2, 2, NULL),
  ('SK032183', 'Prompt设计与效果评估', '["Prompt设计"]', 'SKILL', NULL, '["FJ-1JS00JJ6Z0"]', 'LLM_GEN', 'SK032145', 2, 2, NULL),
  ('SK032184', '模型评测指标设计', '["评测指标设计"]', 'SKILL', NULL, '["FJ-1JS00JJ6Z0"]', 'LLM_GEN', 'SK032145', 2, 2, NULL),
  ('EXP032185', '有NLP模型上线应用经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["有NLP模型上线应用","能说明效果指标"]}', '["FJ-1JS00JJ6Z0"]', 'LLM_GEN', 'SK032145', 2, 2, NULL),
  ('SK032186', '多语言处理与翻译质量评估', '["多语言处理"]', 'SKILL', NULL, '["FJ-1JS00JJ6Z0"]', 'LLM_GEN', 'SK032145', 2, 2, NULL));
COMMIT;
-- [REVIEW] SK032173 文本预处理与分词 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032174 词向量与语义表示 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032175 文本分类与情感分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032176 命名实体识别 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032177 序列标注与信息抽取 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032178 预训练语言模型微调 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032179 对话系统与意图识别 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032180 机器翻译与文本生成 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032181 大规模语料处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032182 RAG检索增强应用 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032183 Prompt设计与效果评估 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032184 模型评测指标设计 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP032185 有NLP模型上线应用经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032186 多语言处理与翻译质量评估 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-004 计算机软件 × 职位 搜索算法（职位码: FJ-1O1SC0V8PV）| 2026-11-29 | 编码区间 SK032187~SK032199 | 来源清单 - | 覆盖: 新建13词复用7词，搜索排序与相关性 | 缺口: 电商搜索场景留行业批次
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK032187', '搜索排序算法', '["搜索排序"]', 'SKILL', NULL, '["FJ-1O1SC0V8PV"]', 'LLM_GEN', 'SK032145', 2, 2, NULL),
  ('SK032188', '查询理解与纠错', '["查询理解","纠错"]', 'SKILL', NULL, '["FJ-1O1SC0V8PV"]', 'LLM_GEN', 'SK032145', 2, 2, NULL),
  ('SK032189', '倒排索引与检索引擎', '["倒排索引","检索引擎使用"]', 'SKILL', NULL, '["FJ-1O1SC0V8PV"]', 'LLM_GEN', 'SK032145', 2, 2, NULL),
  ('SK032190', '相关性模型优化', '["相关性优化"]', 'SKILL', NULL, '["FJ-1O1SC0V8PV"]', 'LLM_GEN', 'SK032145', 2, 2, NULL),
  ('SK032191', '语义召回与向量检索', '["向量检索","语义召回"]', 'SKILL', NULL, '["FJ-1O1SC0V8PV"]', 'LLM_GEN', 'SK032145', 2, 2, NULL),
  ('SK032192', '搜索结果多样性调控', '["多样性调控"]', 'SKILL', NULL, '["FJ-1O1SC0V8PV"]', 'LLM_GEN', 'SK032145', 2, 2, NULL),
  ('SK032193', '点击日志与行为数据挖掘', '["点击日志分析"]', 'SKILL', NULL, '["FJ-1O1SC0V8PV"]', 'LLM_GEN', 'SK032145', 2, 2, NULL),
  ('SK032194', '搜索AB实验设计与分析', '["搜索AB实验"]', 'SKILL', NULL, '["FJ-1O1SC0V8PV"]', 'LLM_GEN', 'SK032145', 2, 2, NULL),
  ('SK032195', '索引更新与时效性保障', '["索引时效"]', 'SKILL', NULL, '["FJ-1O1SC0V8PV"]', 'LLM_GEN', 'SK032145', 2, 2, NULL),
  ('SK032196', '搜索质量评估体系', '["质量评估"]', 'SKILL', NULL, '["FJ-1O1SC0V8PV"]', 'LLM_GEN', 'SK032145', 2, 2, NULL),
  ('EXP032197', '有搜索排序优化上线经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["有搜索核心指标优化上线经历"]}', '["FJ-1O1SC0V8PV"]', 'LLM_GEN', 'SK032145', 2, 2, NULL),
  ('SK032198', '搜索词表与运营配置', '["词表配置"]', 'SKILL', NULL, '["FJ-1O1SC0V8PV"]', 'LLM_GEN', 'SK032145', 2, 2, NULL),
  ('SK032199', '搜索无结果优化', '["无结果优化"]', 'SKILL', NULL, '["FJ-1O1SC0V8PV"]', 'LLM_GEN', 'SK032145', 2, 2, NULL));
COMMIT;
-- [REVIEW] SK032187 搜索排序算法 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032188 查询理解与纠错 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032189 倒排索引与检索引擎 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032190 相关性模型优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032191 语义召回与向量检索 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032192 搜索结果多样性调控 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032193 点击日志与行为数据挖掘 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032194 搜索AB实验设计与分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032195 索引更新与时效性保障 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032196 搜索质量评估体系 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP032197 有搜索排序优化上线经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032198 搜索词表与运营配置 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032199 搜索无结果优化 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-004 计算机软件 × 职位 推荐算法（职位码: FJ-1E4T0UDO6D）| 2026-11-29 | 编码区间 SK032200~SK032214 | 来源清单 - | 覆盖: 新建15词复用6词，推荐召回排序与用户建模 | 缺口: 广告竞价机制留广告批次
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK032200', '推荐系统架构与召回排序', '["召回排序","推荐架构"]', 'SKILL', NULL, '["FJ-1E4T0UDO6D"]', 'LLM_GEN', 'SK032145', 2, 2, NULL),
  ('SK032201', '协同过滤与矩阵分解', '["协同过滤"]', 'SKILL', NULL, '["FJ-1E4T0UDO6D"]', 'LLM_GEN', 'SK032145', 2, 2, NULL),
  ('SK032202', '深度学习推荐模型', '["深度推荐模型"]', 'SKILL', NULL, '["FJ-1E4T0UDO6D"]', 'LLM_GEN', 'SK032145', 2, 2, NULL),
  ('SK032203', '用户画像与兴趣建模', '["用户画像"]', 'SKILL', NULL, '["FJ-1E4T0UDO6D"]', 'LLM_GEN', 'SK032145', 2, 2, NULL),
  ('SK032204', '实时特征与在线学习', '["在线学习"]', 'SKILL', NULL, '["FJ-1E4T0UDO6D"]', 'LLM_GEN', 'SK032145', 2, 2, NULL),
  ('SK032205', '冷启动与探索利用', '["冷启动策略"]', 'SKILL', NULL, '["FJ-1E4T0UDO6D"]', 'LLM_GEN', 'SK032145', 2, 2, NULL),
  ('SK032206', '推荐多样性调控', '["推荐多样性"]', 'SKILL', NULL, '["FJ-1E4T0UDO6D"]', 'LLM_GEN', 'SK032145', 2, 2, NULL),
  ('SK032207', '推荐效果指标与AB验证', '["推荐指标"]', 'SKILL', NULL, '["FJ-1E4T0UDO6D"]', 'LLM_GEN', 'SK032145', 2, 2, NULL),
  ('SK032208', '流式数据处理', '["流式计算"]', 'SKILL', NULL, '["FJ-1E4T0UDO6D"]', 'LLM_GEN', 'SK032145', 2, 2, NULL),
  ('SK032209', '数据分析与生意诊断', '[]', 'SKILL', NULL, '["FJ-1E4T0UDO6D"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK032210', '用户行为路径分析', '["行为路径","漏斗路径"]', 'SKILL', NULL, '["FJ-1E4T0UDO6D"]', 'LLM_GEN', 'SK032209', 2, 2, NULL),
  ('EXP032211', '有推荐系统核心模块迭代经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["主导过召回或排序模块迭代","有指标提升记录"]}', '["FJ-1E4T0UDO6D"]', 'LLM_GEN', 'SK032145', 2, 2, NULL),
  ('SK032212', '推荐位策略与频控', '["频控策略"]', 'SKILL', NULL, '["FJ-1E4T0UDO6D"]', 'LLM_GEN', 'SK032145', 2, 2, NULL),
  ('SK032213', '推荐场景拓展与适配', '["场景适配"]', 'SKILL', NULL, '["FJ-1E4T0UDO6D"]', 'LLM_GEN', 'SK032145', 2, 2, NULL),
  ('SK032214', '特征服务延迟优化', '["特征延迟优化"]', 'SKILL', NULL, '["FJ-1E4T0UDO6D"]', 'LLM_GEN', 'SK032145', 2, 2, NULL));
COMMIT;
-- [REVIEW] SK032200 推荐系统架构与召回排序 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032201 协同过滤与矩阵分解 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032202 深度学习推荐模型 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032203 用户画像与兴趣建模 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032204 实时特征与在线学习 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032205 冷启动与探索利用 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032206 推荐多样性调控 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032207 推荐效果指标与AB验证 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032208 流式数据处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032209 数据分析与生意诊断 | 结构根节点 LLM_GEN 待人工补充来源
-- [REVIEW] SK032210 用户行为路径分析 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP032211 有推荐系统核心模块迭代经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032212 推荐位策略与频控 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032213 推荐场景拓展与适配 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032214 特征服务延迟优化 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-004 计算机软件 × 职位 图像算法（职位码: BS-1SO60MVBUN）| 2026-11-29 | 编码区间 SK032215~SK032229 | 来源清单 - | 覆盖: 新建15词复用5词，视觉算法与端侧部署 | 缺口: 3D重建方向留专岗
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK032215', '图像预处理与增强', '["图像增强"]', 'SKILL', NULL, '["BS-1SO60MVBUN"]', 'LLM_GEN', 'SK032145', 2, 2, NULL),
  ('SK032216', '目标检测与识别', '["目标检测"]', 'SKILL', NULL, '["BS-1SO60MVBUN"]', 'LLM_GEN', 'SK032145', 2, 2, NULL),
  ('SK032217', '图像分割', '[]', 'SKILL', NULL, '["BS-1SO60MVBUN"]', 'LLM_GEN', 'SK032145', 2, 2, NULL),
  ('SK032218', 'OCR文字识别', '["OCR识别"]', 'SKILL', NULL, '["BS-1SO60MVBUN"]', 'LLM_GEN', 'SK032145', 2, 2, NULL),
  ('SK032219', '人脸检测与比对', '["人脸识别"]', 'SKILL', NULL, '["BS-1SO60MVBUN"]', 'LLM_GEN', 'SK032145', 2, 2, NULL),
  ('SK032220', '图像分类模型训练', '["图像分类"]', 'SKILL', NULL, '["BS-1SO60MVBUN"]', 'LLM_GEN', 'SK032145', 2, 2, NULL),
  ('SK032221', '模型轻量化与端侧部署', '["端侧部署"]', 'SKILL', NULL, '["BS-1SO60MVBUN"]', 'LLM_GEN', 'SK032145', 2, 2, NULL),
  ('SK032222', '数据标注与标注规范', '["数据标注"]', 'SKILL', NULL, '["BS-1SO60MVBUN"]', 'LLM_GEN', 'SK032145', 2, 2, NULL),
  ('TOL032223', 'OpenCV图像处理工具', '["图像处理库"]', 'TOOL', NULL, '["BS-1SO60MVBUN"]', 'LLM_GEN', 'SK032145', 2, 2, NULL),
  ('SK032224', '视频流处理与分析', '["视频流分析"]', 'SKILL', NULL, '["BS-1SO60MVBUN"]', 'LLM_GEN', 'SK032145', 2, 2, NULL),
  ('SK032225', '三维视觉与点云处理', '["点云处理"]', 'SKILL', NULL, '["BS-1SO60MVBUN"]', 'LLM_GEN', 'SK032145', 2, 2, NULL),
  ('EXP032226', '有图像算法在业务场景落地经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["有图像算法业务落地","能说明精度与性能权衡"]}', '["BS-1SO60MVBUN"]', 'LLM_GEN', 'SK032145', 2, 2, NULL),
  ('SK032227', '图像质量评估', '[]', 'SKILL', NULL, '["BS-1SO60MVBUN"]', 'LLM_GEN', 'SK032145', 2, 2, NULL),
  ('SK032228', '难例挖掘与闭环迭代', '["难例挖掘"]', 'SKILL', NULL, '["BS-1SO60MVBUN"]', 'LLM_GEN', 'SK032145', 2, 2, NULL),
  ('SK032229', '检测框与业务规则后处理', '["后处理规则"]', 'SKILL', NULL, '["BS-1SO60MVBUN"]', 'LLM_GEN', 'SK032145', 2, 2, NULL));
COMMIT;
-- [REVIEW] SK032215 图像预处理与增强 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032216 目标检测与识别 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032217 图像分割 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032218 OCR文字识别 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032219 人脸检测与比对 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032220 图像分类模型训练 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032221 模型轻量化与端侧部署 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032222 数据标注与标注规范 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL032223 OpenCV图像处理工具 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032224 视频流处理与分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032225 三维视觉与点云处理 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP032226 有图像算法在业务场景落地经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032227 图像质量评估 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032228 难例挖掘与闭环迭代 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032229 检测框与业务规则后处理 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-004 计算机软件 × 职位 大模型算法（职位码: 51-1XVWLKW9G5）| 2026-11-29 | 编码区间 SK032230~SK032243 | 来源清单 - | 覆盖: 新建14词复用6词，大模型训练与对齐 | 缺口: 多模态细分留专岗
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK032230', '大模型预训练与继续训练', '["预训练","继续训练"]', 'SKILL', NULL, '["51-1XVWLKW9G5"]', 'LLM_GEN', 'SK032145', 2, 2, NULL),
  ('SK032231', '指令微调与对齐', '["指令微调","对齐训练"]', 'SKILL', NULL, '["51-1XVWLKW9G5"]', 'LLM_GEN', 'SK032145', 2, 2, NULL),
  ('SK032232', 'RLHF与偏好优化', '["偏好优化"]', 'SKILL', NULL, '["51-1XVWLKW9G5"]', 'LLM_GEN', 'SK032145', 2, 2, NULL),
  ('SK032233', '大模型评测体系建设', '["模型评测"]', 'SKILL', NULL, '["51-1XVWLKW9G5"]', 'LLM_GEN', 'SK032145', 2, 2, NULL),
  ('SK032234', '长文本与上下文优化', '["长上下文优化"]', 'SKILL', NULL, '["51-1XVWLKW9G5"]', 'LLM_GEN', 'SK032145', 2, 2, NULL),
  ('SK032235', '多模态模型训练', '["多模态训练"]', 'SKILL', NULL, '["51-1XVWLKW9G5"]', 'LLM_GEN', 'SK032145', 2, 2, NULL),
  ('SK032236', '大模型推理加速', '["推理加速"]', 'SKILL', NULL, '["51-1XVWLKW9G5"]', 'LLM_GEN', 'SK032145', 2, 2, NULL),
  ('SK032237', '数据配比与清洗管线', '["数据配比"]', 'SKILL', NULL, '["51-1XVWLKW9G5"]', 'LLM_GEN', 'SK032145', 2, 2, NULL),
  ('SK032238', 'GPU资源与训练调度', '["GPU调度"]', 'SKILL', NULL, '["51-1XVWLKW9G5"]', 'LLM_GEN', 'SK032145', 2, 2, NULL),
  ('SK032239', '模型安全与幻觉抑制', '["幻觉抑制","内容安全"]', 'SKILL', NULL, '["51-1XVWLKW9G5"]', 'LLM_GEN', 'SK032145', 2, 2, NULL),
  ('EXP032240', '有大模型训练或微调项目经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["参与过大模型训练或微调","能说明算力与数据规模"]}', '["51-1XVWLKW9G5"]', 'LLM_GEN', 'SK032145', 2, 2, NULL),
  ('SK032241', '合成数据与自举训练', '["合成数据训练"]', 'SKILL', NULL, '["51-1XVWLKW9G5"]', 'LLM_GEN', 'SK032145', 2, 2, NULL),
  ('SK032242', '评测集构建与人工评审', '["评测集构建"]', 'SKILL', NULL, '["51-1XVWLKW9G5"]', 'LLM_GEN', 'SK032145', 2, 2, NULL),
  ('SK032243', '训练稳定性诊断', '["训练诊断"]', 'SKILL', NULL, '["51-1XVWLKW9G5"]', 'LLM_GEN', 'SK032145', 2, 2, NULL));
COMMIT;
-- [REVIEW] SK032230 大模型预训练与继续训练 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032231 指令微调与对齐 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032232 RLHF与偏好优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032233 大模型评测体系建设 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032234 长文本与上下文优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032235 多模态模型训练 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032236 大模型推理加速 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032237 数据配比与清洗管线 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032238 GPU资源与训练调度 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032239 模型安全与幻觉抑制 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP032240 有大模型训练或微调项目经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032241 合成数据与自举训练 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032242 评测集构建与人工评审 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032243 训练稳定性诊断 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-004 计算机软件 × 职位 大模型应用工程师（职位码: 51-11QDFCE66M）| 2026-11-29 | 编码区间 SK032244~SK032257 | 来源清单 - | 覆盖: 新建14词复用6词，大模型应用集成与编排 | 缺口: 私有化交付细节留专岗
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK032244', '大模型API集成开发', '["大模型集成","API封装"]', 'SKILL', NULL, '["51-11QDFCE66M"]', 'LLM_GEN', 'SK032145', 2, 2, NULL),
  ('SK032245', 'Prompt工程与模板管理', '["Prompt管理"]', 'SKILL', NULL, '["51-11QDFCE66M"]', 'LLM_GEN', 'SK032145', 2, 2, NULL),
  ('SK032246', 'Agent工作流编排', '["Agent编排","工具调用"]', 'SKILL', NULL, '["51-11QDFCE66M"]', 'LLM_GEN', 'SK032145', 2, 2, NULL),
  ('SK032247', '向量数据库应用', '["向量库","语义索引"]', 'SKILL', NULL, '["51-11QDFCE66M"]', 'LLM_GEN', 'SK032145', 2, 2, NULL),
  ('SK032248', '大模型应用效果评估', '["应用评估"]', 'SKILL', NULL, '["51-11QDFCE66M"]', 'LLM_GEN', 'SK032145', 2, 2, NULL),
  ('SK032249', '知识库构建与切分策略', '["知识库构建"]', 'SKILL', NULL, '["51-11QDFCE66M"]', 'LLM_GEN', 'SK032145', 2, 2, NULL),
  ('SK032250', '应用护栏与内容审核', '["护栏配置"]', 'SKILL', NULL, '["51-11QDFCE66M"]', 'LLM_GEN', 'SK032145', 2, 2, NULL),
  ('SK032251', '成本与Token优化', '["Token优化"]', 'SKILL', NULL, '["51-11QDFCE66M"]', 'LLM_GEN', 'SK032145', 2, 2, NULL),
  ('SK032252', '微调小模型与业务定制', '["业务定制微调"]', 'SKILL', NULL, '["51-11QDFCE66M"]', 'LLM_GEN', 'SK032145', 2, 2, NULL),
  ('SK032253', '多轮对话与记忆管理', '["会话记忆管理"]', 'SKILL', NULL, '["51-11QDFCE66M"]', 'LLM_GEN', 'SK032145', 2, 2, NULL),
  ('SK032254', '后端接口开发', '["业务接口开发"]', 'SKILL', NULL, '["51-11QDFCE66M"]', 'LLM_GEN', 'SK032025', 2, 2, NULL),
  ('EXP032255', '有大模型应用从原型到上线经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["有大模型应用上线案例","含评估与迭代过程"]}', '["51-11QDFCE66M"]', 'LLM_GEN', 'SK032145', 2, 2, NULL),
  ('SK032256', '多模型路由与降级策略', '["模型路由"]', 'SKILL', NULL, '["51-11QDFCE66M"]', 'LLM_GEN', 'SK032145', 2, 2, NULL),
  ('SK032257', '应用日志与调用链追踪', '["调用链追踪"]', 'SKILL', NULL, '["51-11QDFCE66M"]', 'LLM_GEN', 'SK032145', 2, 2, NULL));
COMMIT;
-- [REVIEW] SK032244 大模型API集成开发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032245 Prompt工程与模板管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032246 Agent工作流编排 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032247 向量数据库应用 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032248 大模型应用效果评估 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032249 知识库构建与切分策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032250 应用护栏与内容审核 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032251 成本与Token优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032252 微调小模型与业务定制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032253 多轮对话与记忆管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032254 后端接口开发 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP032255 有大模型应用从原型到上线经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032256 多模型路由与降级策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032257 应用日志与调用链追踪 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-004 计算机软件 × 职位 测试工程师（职位码: LI-1X44GVCR9F）| 2026-11-29 | 编码区间 SK032258~EXP032277 | 来源清单 [970000004] 计算机软件测试员国家职业标准 | 中国就业培训技术指导中心 | https://www.osta.org.cn/zcwj/attachment/20240325_12.pdf | 覆盖: 新建20词复用2词，测试全流程与质量把关 | 缺口: 专项测试留专岗
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK032258', '质量与测试工程', '[]', 'SKILL', NULL, '["LI-1X44GVCR9F"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK032259', '测试计划与用例设计', '["用例设计","测试计划"]', 'SKILL', NULL, '["LI-1X44GVCR9F"]', 'STANDARD', 'SK032258', 2, 2, '[970000004]'),
  ('SK032260', '功能测试执行', '[]', 'SKILL', NULL, '["LI-1X44GVCR9F"]', 'STANDARD', 'SK032258', 2, 2, '[970000004]'),
  ('SK032261', '缺陷提交与跟踪', '["缺陷跟踪","缺陷管理"]', 'SKILL', NULL, '["LI-1X44GVCR9F"]', 'STANDARD', 'SK032258', 2, 2, '[970000004]'),
  ('SK032262', '兼容性测试', '[]', 'SKILL', NULL, '["LI-1X44GVCR9F"]', 'STANDARD', 'SK032258', 2, 2, '[970000004]'),
  ('SK032263', '回归测试组织', '["回归测试"]', 'SKILL', NULL, '["LI-1X44GVCR9F"]', 'STANDARD', 'SK032258', 2, 2, '[970000004]'),
  ('SK032264', '冒烟测试', '[]', 'SKILL', NULL, '["LI-1X44GVCR9F"]', 'STANDARD', 'SK032258', 2, 2, '[970000004]'),
  ('SK032265', '测试环境搭建与维护', '["测试环境管理"]', 'SKILL', NULL, '["LI-1X44GVCR9F"]', 'LLM_GEN', 'SK032258', 2, 2, NULL),
  ('SK032266', '需求评审与可测性分析', '["可测性分析"]', 'SKILL', NULL, '["LI-1X44GVCR9F"]', 'LLM_GEN', 'SK032258', 2, 2, NULL),
  ('SK032267', '接口测试基础', '["接口测试"]', 'SKILL', NULL, '["LI-1X44GVCR9F"]', 'LLM_GEN', 'SK032258', 2, 2, NULL),
  ('TOL032268', '抓包工具使用', '["抓包分析工具"]', 'TOOL', NULL, '["LI-1X44GVCR9F"]', 'LLM_GEN', 'SK032258', 2, 2, NULL),
  ('TOL032269', '缺陷管理工具', '["缺陷管理平台"]', 'TOOL', NULL, '["LI-1X44GVCR9F"]', 'LLM_GEN', 'SK032258', 2, 2, NULL),
  ('SK032270', '测试用例评审', '["用例评审"]', 'SKILL', NULL, '["LI-1X44GVCR9F"]', 'LLM_GEN', 'SK032258', 2, 2, NULL),
  ('SK032271', '探索性测试', '[]', 'SKILL', NULL, '["LI-1X44GVCR9F"]', 'LLM_GEN', 'SK032258', 2, 2, NULL),
  ('SK032272', '测试左移与需求澄清', '["测试左移"]', 'SKILL', NULL, '["LI-1X44GVCR9F"]', 'LLM_GEN', 'SK032258', 2, 2, NULL),
  ('SK032273', '数据准备与测试造数', '["测试造数"]', 'SKILL', NULL, '["LI-1X44GVCR9F"]', 'LLM_GEN', 'SK032258', 2, 2, NULL),
  ('SK032274', '版本发布验证', '["上线验证"]', 'SKILL', NULL, '["LI-1X44GVCR9F"]', 'LLM_GEN', 'SK032258', 2, 2, NULL),
  ('SK032275', '缺陷根因分析', '[]', 'SKILL', NULL, '["LI-1X44GVCR9F"]', 'LLM_GEN', 'SK032258', 2, 2, NULL),
  ('SK032276', '需求变更影响分析', '["影响面分析"]', 'SKILL', NULL, '["LI-1X44GVCR9F"]', 'LLM_GEN', 'SK032258', 2, 2, NULL),
  ('EXP032277', '有完整版本测试与上线把关经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["独立负责版本测试","有上线后质量回顾"]}', '["LI-1X44GVCR9F"]', 'LLM_GEN', 'SK032258', 2, 2, NULL));
COMMIT;
-- [REVIEW] SK032258 质量与测试工程 | 结构根节点 LLM_GEN 待人工补充来源
-- [REVIEW] SK032265 测试环境搭建与维护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032266 需求评审与可测性分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032267 接口测试基础 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL032268 抓包工具使用 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL032269 缺陷管理工具 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032270 测试用例评审 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032271 探索性测试 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032272 测试左移与需求澄清 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032273 数据准备与测试造数 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032274 版本发布验证 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032275 缺陷根因分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032276 需求变更影响分析 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP032277 有完整版本测试与上线把关经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-004 计算机软件 × 职位 功能测试（职位码: 51-5DTSZ9PIF）| 2026-11-29 | 编码区间 SK032278~EXP032282 | 来源清单 [970000004] 计算机软件测试员国家职业标准 | 中国就业培训技术指导中心 | https://www.osta.org.cn/zcwj/attachment/20240325_12.pdf | 覆盖: 新建5词复用15词，功能验证与场景覆盖 | 缺口: 性能与自动化留专岗
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK032278', '边界值与等价类设计', '["边界值分析","等价类"]', 'SKILL', NULL, '["51-5DTSZ9PIF"]', 'STANDARD', 'SK032258', 2, 2, '[970000004]'),
  ('SK032279', '业务流程测试场景设计', '["业务场景测试"]', 'SKILL', NULL, '["51-5DTSZ9PIF"]', 'LLM_GEN', 'SK032258', 2, 2, NULL),
  ('SK032280', 'UI界面测试', '["界面测试"]', 'SKILL', NULL, '["51-5DTSZ9PIF"]', 'LLM_GEN', 'SK032258', 2, 2, NULL),
  ('SK032281', '易用性测试', '[]', 'SKILL', NULL, '["51-5DTSZ9PIF"]', 'LLM_GEN', 'SK032258', 2, 2, NULL),
  ('EXP032282', '有功能测试独立负责模块经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["独立负责功能模块测试","有版本质量交付记录"]}', '["51-5DTSZ9PIF"]', 'LLM_GEN', 'SK032258', 2, 2, NULL));
COMMIT;
-- [REVIEW] SK032279 业务流程测试场景设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032280 UI界面测试 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032281 易用性测试 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP032282 有功能测试独立负责模块经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-004 计算机软件 × 职位 性能测试（职位码: 51-BF3U15YBQ）| 2026-11-29 | 编码区间 SK032283~EXP032296 | 来源清单 [970000004] 计算机软件测试员国家职业标准 | 中国就业培训技术指导中心 | https://www.osta.org.cn/zcwj/attachment/20240325_12.pdf | 覆盖: 新建14词复用6词，性能压测与瓶颈分析 | 缺口: 端侧性能留专岗
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK032283', '性能测试方案设计', '["性能方案"]', 'SKILL', NULL, '["51-BF3U15YBQ"]', 'LLM_GEN', 'SK032258', 2, 2, NULL),
  ('SK032284', '压力测试与负载测试', '["压力测试","负载测试"]', 'SKILL', NULL, '["51-BF3U15YBQ"]', 'STANDARD', 'SK032258', 2, 2, '[970000004]'),
  ('SK032285', '性能监控与瓶颈分析', '["瓶颈分析"]', 'SKILL', NULL, '["51-BF3U15YBQ"]', 'LLM_GEN', 'SK032258', 2, 2, NULL),
  ('SK032286', '并发场景与压测脚本开发', '["压测脚本"]', 'SKILL', NULL, '["51-BF3U15YBQ"]', 'LLM_GEN', 'SK032258', 2, 2, NULL),
  ('SK032287', '性能调优建议与验证', '["调优验证"]', 'SKILL', NULL, '["51-BF3U15YBQ"]', 'LLM_GEN', 'SK032258', 2, 2, NULL),
  ('SK032288', '稳定性测试与疲劳测试', '["稳定性测试"]', 'SKILL', NULL, '["51-BF3U15YBQ"]', 'STANDARD', 'SK032258', 2, 2, '[970000004]'),
  ('SK032289', '基准测试与容量规划', '["容量规划"]', 'SKILL', NULL, '["51-BF3U15YBQ"]', 'LLM_GEN', 'SK032258', 2, 2, NULL),
  ('TOL032290', '性能测试工具', '["压测工具"]', 'TOOL', NULL, '["51-BF3U15YBQ"]', 'LLM_GEN', 'SK032258', 2, 2, NULL),
  ('SK032291', '服务端指标分析', '["TPS分析","响应时间分析"]', 'SKILL', NULL, '["51-BF3U15YBQ"]', 'LLM_GEN', 'SK032258', 2, 2, NULL),
  ('SK032292', '全链路压测组织', '["全链路压测"]', 'SKILL', NULL, '["51-BF3U15YBQ"]', 'LLM_GEN', 'SK032258', 2, 2, NULL),
  ('SK032293', '前端性能测试', '[]', 'SKILL', NULL, '["51-BF3U15YBQ"]', 'LLM_GEN', 'SK032258', 2, 2, NULL),
  ('SK032294', '数据库性能分析', '["数据库压力分析"]', 'SKILL', NULL, '["51-BF3U15YBQ"]', 'LLM_GEN', 'SK032258', 2, 2, NULL),
  ('SK032295', '压测数据管理与隔离', '["压测数据隔离"]', 'SKILL', NULL, '["51-BF3U15YBQ"]', 'LLM_GEN', 'SK032258', 2, 2, NULL),
  ('EXP032296', '有大促级高并发压测经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["主导过大促级压测","有瓶颈定位与调优闭环案例"]}', '["51-BF3U15YBQ"]', 'LLM_GEN', 'SK032258', 2, 2, NULL));
COMMIT;
-- [REVIEW] SK032283 性能测试方案设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032285 性能监控与瓶颈分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032286 并发场景与压测脚本开发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032287 性能调优建议与验证 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032289 基准测试与容量规划 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL032290 性能测试工具 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032291 服务端指标分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032292 全链路压测组织 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032293 前端性能测试 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032294 数据库性能分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032295 压测数据管理与隔离 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP032296 有大促级高并发压测经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-004 计算机软件 × 职位 自动化测试（职位码: 51-22WTQUHWRW）| 2026-11-29 | 编码区间 SK032297~EXP032308 | 来源清单 - | 覆盖: 新建12词复用8词，自动化框架与脚本工程 | 缺口: AI测试方向留专岗
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK032297', '自动化测试框架搭建', '["自动化框架"]', 'SKILL', NULL, '["51-22WTQUHWRW"]', 'LLM_GEN', 'SK032258', 2, 2, NULL),
  ('SK032298', 'UI自动化脚本开发', '["UI自动化"]', 'SKILL', NULL, '["51-22WTQUHWRW"]', 'LLM_GEN', 'SK032258', 2, 2, NULL),
  ('SK032299', '接口自动化测试开发', '["接口自动化"]', 'SKILL', NULL, '["51-22WTQUHWRW"]', 'LLM_GEN', 'SK032258', 2, 2, NULL),
  ('SK032300', '自动化用例维护与持续集成', '["用例维护","持续集成"]', 'SKILL', NULL, '["51-22WTQUHWRW"]', 'LLM_GEN', 'SK032258', 2, 2, NULL),
  ('SK032301', '测试脚本编程', '["测试脚本开发"]', 'SKILL', NULL, '["51-22WTQUHWRW"]', 'LLM_GEN', 'SK032258', 2, 2, NULL),
  ('SK032302', '数据驱动与关键字驱动', '["数据驱动测试"]', 'SKILL', NULL, '["51-22WTQUHWRW"]', 'LLM_GEN', 'SK032258', 2, 2, NULL),
  ('SK032303', '移动端自动化测试', '["移动自动化"]', 'SKILL', NULL, '["51-22WTQUHWRW"]', 'LLM_GEN', 'SK032258', 2, 2, NULL),
  ('SK032304', '自动化测试报告与度量', '["自动化度量"]', 'SKILL', NULL, '["51-22WTQUHWRW"]', 'LLM_GEN', 'SK032258', 2, 2, NULL),
  ('SK032305', '元素定位与等待策略', '["元素定位"]', 'SKILL', NULL, '["51-22WTQUHWRW"]', 'LLM_GEN', 'SK032258', 2, 2, NULL),
  ('SK032306', '失败重试与截图取证', '["失败取证"]', 'SKILL', NULL, '["51-22WTQUHWRW"]', 'LLM_GEN', 'SK032258', 2, 2, NULL),
  ('SK032307', '编程语言基础', '["脚本语言","编程基础"]', 'SKILL', NULL, '["51-22WTQUHWRW"]', 'LLM_GEN', 'SK032258', 2, 2, NULL),
  ('EXP032308', '有自动化测试体系建设经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["从0搭建过自动化体系","有执行率与效率提升数据"]}', '["51-22WTQUHWRW"]', 'LLM_GEN', 'SK032258', 2, 2, NULL));
COMMIT;
-- [REVIEW] SK032297 自动化测试框架搭建 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032298 UI自动化脚本开发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032299 接口自动化测试开发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032300 自动化用例维护与持续集成 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032301 测试脚本编程 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032302 数据驱动与关键字驱动 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032303 移动端自动化测试 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032304 自动化测试报告与度量 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032305 元素定位与等待策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032306 失败重试与截图取证 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032307 编程语言基础 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP032308 有自动化测试体系建设经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-004 计算机软件 × 职位 测试开发工程师（职位码: JC-8G8MBPL3Y）| 2026-11-29 | 编码区间 SK032309~EXP032320 | 来源清单 - | 覆盖: 新建12词复用9词，测试平台与效能工程 | 缺口: 算法测试方向留专岗
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK032309', '测试平台与工具开发', '["测试平台开发"]', 'SKILL', NULL, '["JC-8G8MBPL3Y"]', 'LLM_GEN', 'SK032258', 2, 2, NULL),
  ('SK032310', '测试框架二次开发', '["框架二次开发"]', 'SKILL', NULL, '["JC-8G8MBPL3Y"]', 'LLM_GEN', 'SK032258', 2, 2, NULL),
  ('SK032311', '持续集成与流水线集成', '["CI集成"]', 'SKILL', NULL, '["JC-8G8MBPL3Y"]', 'LLM_GEN', 'SK032258', 2, 2, NULL),
  ('SK032312', '精准测试与覆盖率分析', '["覆盖率分析"]', 'SKILL', NULL, '["JC-8G8MBPL3Y"]', 'LLM_GEN', 'SK032258', 2, 2, NULL),
  ('SK032313', 'Mock服务与测试桩开发', '["Mock服务"]', 'SKILL', NULL, '["JC-8G8MBPL3Y"]', 'LLM_GEN', 'SK032258', 2, 2, NULL),
  ('SK032314', '测试数据平台建设', '["测试数据平台"]', 'SKILL', NULL, '["JC-8G8MBPL3Y"]', 'LLM_GEN', 'SK032258', 2, 2, NULL),
  ('SK032315', '流量录制与回放', '["流量回放"]', 'SKILL', NULL, '["JC-8G8MBPL3Y"]', 'LLM_GEN', 'SK032258', 2, 2, NULL),
  ('SK032316', '分布式压测调度开发', '["压测调度开发"]', 'SKILL', NULL, '["JC-8G8MBPL3Y"]', 'LLM_GEN', 'SK032258', 2, 2, NULL),
  ('SK032317', '质量度量与效能看板', '["质量度量"]', 'SKILL', NULL, '["JC-8G8MBPL3Y"]', 'LLM_GEN', 'SK032258', 2, 2, NULL),
  ('SK032318', '用例失败自动归因', '["失败归因"]', 'SKILL', NULL, '["JC-8G8MBPL3Y"]', 'LLM_GEN', 'SK032258', 2, 2, NULL),
  ('SK032319', '测试左移工具支撑', '["左移工具支撑"]', 'SKILL', NULL, '["JC-8G8MBPL3Y"]', 'LLM_GEN', 'SK032258', 2, 2, NULL),
  ('EXP032320', '有测试效能平台建设经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["主导过测试平台或效能工具建设","有度量改善数据"]}', '["JC-8G8MBPL3Y"]', 'LLM_GEN', 'SK032258', 2, 2, NULL));
COMMIT;
-- [REVIEW] SK032309 测试平台与工具开发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032310 测试框架二次开发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032311 持续集成与流水线集成 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032312 精准测试与覆盖率分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032313 Mock服务与测试桩开发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032314 测试数据平台建设 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032315 流量录制与回放 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032316 分布式压测调度开发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032317 质量度量与效能看板 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032318 用例失败自动归因 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032319 测试左移工具支撑 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP032320 有测试效能平台建设经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-004 计算机软件 × 职位 运维工程师（职位码: 51-LP8H8AWAR）| 2026-11-29 | 编码区间 SK032321~EXP032335 | 来源清单 - | 覆盖: 新建15词复用5词，生产环境部署与稳定性 | 缺口: SRE体系深度留专岗
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK032321', '服务器部署与配置管理', '["服务器配置"]', 'SKILL', NULL, '["51-LP8H8AWAR"]', 'LLM_GEN', 'SK032048', 2, 2, NULL),
  ('SK032322', 'Linux系统管理', '["系统管理","Shell脚本"]', 'SKILL', NULL, '["51-LP8H8AWAR"]', 'LLM_GEN', 'SK032048', 2, 2, NULL),
  ('SK032323', '监控告警体系搭建', '["监控告警"]', 'SKILL', NULL, '["51-LP8H8AWAR"]', 'LLM_GEN', 'SK032048', 2, 2, NULL),
  ('SK032324', '故障应急响应与恢复', '["应急响应"]', 'SKILL', NULL, '["51-LP8H8AWAR"]', 'LLM_GEN', 'SK032048', 2, 2, NULL),
  ('SK032325', '集群编排管理', '["集群调度","容器编排"]', 'SKILL', NULL, '["51-LP8H8AWAR"]', 'LLM_GEN', 'SK032048', 2, 2, NULL),
  ('SK032326', '数据库备份与恢复', '["备份恢复"]', 'SKILL', NULL, '["51-LP8H8AWAR"]', 'LLM_GEN', 'SK032048', 2, 2, NULL),
  ('SK032327', '日志采集与分析平台', '["日志平台"]', 'SKILL', NULL, '["51-LP8H8AWAR"]', 'LLM_GEN', 'SK032048', 2, 2, NULL),
  ('SK032328', '网络配置与排障', '["网络排障"]', 'SKILL', NULL, '["51-LP8H8AWAR"]', 'LLM_GEN', 'SK032048', 2, 2, NULL),
  ('SK032329', '自动化运维脚本开发', '["自动化运维"]', 'SKILL', NULL, '["51-LP8H8AWAR"]', 'LLM_GEN', 'SK032048', 2, 2, NULL),
  ('SK032330', '变更管理与发布窗口', '["变更管理"]', 'SKILL', NULL, '["51-LP8H8AWAR"]', 'LLM_GEN', 'SK032048', 2, 2, NULL),
  ('SK032331', '容量规划与成本优化', '["成本优化"]', 'SKILL', NULL, '["51-LP8H8AWAR"]', 'LLM_GEN', 'SK032048', 2, 2, NULL),
  ('SK032332', '安全加固与漏洞修复', '["安全加固"]', 'SKILL', NULL, '["51-LP8H8AWAR"]', 'LLM_GEN', 'SK032048', 2, 2, NULL),
  ('SK032333', '混合云与多云管理', '["多云管理"]', 'SKILL', NULL, '["51-LP8H8AWAR"]', 'LLM_GEN', 'SK032048', 2, 2, NULL),
  ('SK032334', '定时巡检与报表', '["巡检报表"]', 'SKILL', NULL, '["51-LP8H8AWAR"]', 'LLM_GEN', 'SK032048', 2, 2, NULL),
  ('EXP032335', '有生产环境7x24稳定性保障经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["参与过7x24值班与故障处置","有稳定性改善案例"]}', '["51-LP8H8AWAR"]', 'LLM_GEN', 'SK032048', 2, 2, NULL));
COMMIT;
-- [REVIEW] SK032321 服务器部署与配置管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032322 Linux系统管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032323 监控告警体系搭建 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032324 故障应急响应与恢复 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032325 集群编排管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032326 数据库备份与恢复 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032327 日志采集与分析平台 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032328 网络配置与排障 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032329 自动化运维脚本开发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032330 变更管理与发布窗口 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032331 容量规划与成本优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032332 安全加固与漏洞修复 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032333 混合云与多云管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032334 定时巡检与报表 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP032335 有生产环境7x24稳定性保障经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-004 计算机软件 × 职位 运维开发（职位码: 51-I3WMVI9VH）| 2026-11-29 | 编码区间 SK032336~EXP032347 | 来源清单 - | 覆盖: 新建12词复用9词，运维平台与自动化工程 | 缺口: SRE工具链深度留专岗
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK032336', '运维平台与工具开发', '["运维平台开发"]', 'SKILL', NULL, '["51-I3WMVI9VH"]', 'LLM_GEN', 'SK032048', 2, 2, NULL),
  ('SK032337', '自动化发布系统开发', '["发布系统"]', 'SKILL', NULL, '["51-I3WMVI9VH"]', 'LLM_GEN', 'SK032048', 2, 2, NULL),
  ('SK032338', '监控系统二次开发', '["监控二次开发"]', 'SKILL', NULL, '["51-I3WMVI9VH"]', 'LLM_GEN', 'SK032048', 2, 2, NULL),
  ('SK032339', 'CMDB与资产管理系统', '["CMDB建设"]', 'SKILL', NULL, '["51-I3WMVI9VH"]', 'LLM_GEN', 'SK032048', 2, 2, NULL),
  ('SK032340', '基础设施即代码', '["IaC","编排模板"]', 'SKILL', NULL, '["51-I3WMVI9VH"]', 'LLM_GEN', 'SK032048', 2, 2, NULL),
  ('SK032341', 'ChatOps与工单集成', '["工单集成"]', 'SKILL', NULL, '["51-I3WMVI9VH"]', 'LLM_GEN', 'SK032048', 2, 2, NULL),
  ('SK032342', 'Python脚本开发', '["脚本开发"]', 'SKILL', NULL, '["51-I3WMVI9VH"]', 'LLM_GEN', 'SK032048', 2, 2, NULL),
  ('SK032343', 'DNS与域名解析管理', '["域名解析管理"]', 'SKILL', NULL, '["51-I3WMVI9VH"]', 'LLM_GEN', 'SK032048', 2, 2, NULL),
  ('SK032344', '证书管理与HTTPS配置', '["证书管理"]', 'SKILL', NULL, '["51-I3WMVI9VH"]', 'LLM_GEN', 'SK032048', 2, 2, NULL),
  ('SK032345', '多云API对接', '["云厂商API对接"]', 'SKILL', NULL, '["51-I3WMVI9VH"]', 'LLM_GEN', 'SK032048', 2, 2, NULL),
  ('SK032346', '变更自动化审批流', '["审批流自动化"]', 'SKILL', NULL, '["51-I3WMVI9VH"]', 'LLM_GEN', 'SK032048', 2, 2, NULL),
  ('EXP032347', '有运维自动化平台落地经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["主导过运维平台模块落地","有人效提升数据"]}', '["51-I3WMVI9VH"]', 'LLM_GEN', 'SK032048', 2, 2, NULL));
COMMIT;
-- [REVIEW] SK032336 运维平台与工具开发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032337 自动化发布系统开发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032338 监控系统二次开发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032339 CMDB与资产管理系统 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032340 基础设施即代码 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032341 ChatOps与工单集成 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032342 Python脚本开发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032343 DNS与域名解析管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032344 证书管理与HTTPS配置 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032345 多云API对接 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032346 变更自动化审批流 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP032347 有运维自动化平台落地经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-004 计算机软件 × 职位 DBA（职位码: FJ-29ULRA2HMT）| 2026-11-29 | 编码区间 SK032348~EXP032365 | 来源清单 - | 覆盖: 新建18词复用3词，数据库高可用与治理 | 缺口: 新型数据库留专岗
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK032348', '数据库安装与版本升级', '["数据库升级"]', 'SKILL', NULL, '["FJ-29ULRA2HMT"]', 'LLM_GEN', 'SK032025', 2, 2, NULL),
  ('SK032349', 'SQL审核与慢查询治理', '["SQL审核"]', 'SKILL', NULL, '["FJ-29ULRA2HMT"]', 'LLM_GEN', 'SK032025', 2, 2, NULL),
  ('SK032350', '数据库备份恢复与演练', '["备份演练"]', 'SKILL', NULL, '["FJ-29ULRA2HMT"]', 'LLM_GEN', 'SK032025', 2, 2, NULL),
  ('SK032351', '主从复制与高可用架构', '["主从复制","高可用"]', 'SKILL', NULL, '["FJ-29ULRA2HMT"]', 'LLM_GEN', 'SK032025', 2, 2, NULL),
  ('SK032352', '分库分表与数据迁移', '["分库分表"]', 'SKILL', NULL, '["FJ-29ULRA2HMT"]', 'LLM_GEN', 'SK032025', 2, 2, NULL),
  ('SK032353', '数据库权限与安全管控', '["数据库安全"]', 'SKILL', NULL, '["FJ-29ULRA2HMT"]', 'LLM_GEN', 'SK032025', 2, 2, NULL),
  ('SK032354', '容量与性能监控调优', '["容量监控"]', 'SKILL', NULL, '["FJ-29ULRA2HMT"]', 'LLM_GEN', 'SK032025', 2, 2, NULL),
  ('SK032355', '数据归档与清理策略', '["数据归档"]', 'SKILL', NULL, '["FJ-29ULRA2HMT"]', 'LLM_GEN', 'SK032025', 2, 2, NULL),
  ('SK032356', '索引设计与优化', '["索引设计"]', 'SKILL', NULL, '["FJ-29ULRA2HMT"]', 'LLM_GEN', 'SK032025', 2, 2, NULL),
  ('SK032357', '数据库故障应急处理', '["数据库应急"]', 'SKILL', NULL, '["FJ-29ULRA2HMT"]', 'LLM_GEN', 'SK032025', 2, 2, NULL),
  ('SK032358', '慢日志分析', '["慢查询日志分析"]', 'SKILL', NULL, '["FJ-29ULRA2HMT"]', 'LLM_GEN', 'SK032025', 2, 2, NULL),
  ('SK032359', '数据订正操作', '["数据订正"]', 'SKILL', NULL, '["FJ-29ULRA2HMT"]', 'LLM_GEN', 'SK032025', 2, 2, NULL),
  ('SK032360', '库表结构变更管控', '["DDL变更管控"]', 'SKILL', NULL, '["FJ-29ULRA2HMT"]', 'LLM_GEN', 'SK032025', 2, 2, NULL),
  ('SK032361', '读写分离路由配置', '["读写分离"]', 'SKILL', NULL, '["FJ-29ULRA2HMT"]', 'LLM_GEN', 'SK032025', 2, 2, NULL),
  ('SK032362', '双活与容灾建设', '["容灾建设"]', 'SKILL', NULL, '["FJ-29ULRA2HMT"]', 'LLM_GEN', 'SK032025', 2, 2, NULL),
  ('SK032363', '数据变更窗口与审批', '["变更审批"]', 'SKILL', NULL, '["FJ-29ULRA2HMT"]', 'LLM_GEN', 'SK032025', 2, 2, NULL),
  ('SK032364', 'Shell自动化脚本', '["运维脚本"]', 'SKILL', NULL, '["FJ-29ULRA2HMT"]', 'LLM_GEN', 'SK032048', 2, 2, NULL),
  ('EXP032365', '有核心库高可用运维经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["维护过核心生产库","有故障应急与恢复案例"]}', '["FJ-29ULRA2HMT"]', 'LLM_GEN', 'SK032025', 2, 2, NULL));
COMMIT;
-- [REVIEW] SK032348 数据库安装与版本升级 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032349 SQL审核与慢查询治理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032350 数据库备份恢复与演练 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032351 主从复制与高可用架构 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032352 分库分表与数据迁移 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032353 数据库权限与安全管控 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032354 容量与性能监控调优 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032355 数据归档与清理策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032356 索引设计与优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032357 数据库故障应急处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032358 慢日志分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032359 数据订正操作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032360 库表结构变更管控 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032361 读写分离路由配置 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032362 双活与容灾建设 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032363 数据变更窗口与审批 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032364 Shell自动化脚本 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP032365 有核心库高可用运维经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-004 计算机软件 × 职位 数据开发（职位码: 51-EFFTP1NLQ）| 2026-11-29 | 编码区间 SK032366~EXP032382 | 来源清单 - | 覆盖: 新建17词复用4词，数仓与大数据管道 | 缺口: 湖仓一体深度留专岗
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK032366', '数据工程与分析', '[]', 'SKILL', NULL, '["51-EFFTP1NLQ"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK032367', 'ETL流程开发', '["ETL开发"]', 'SKILL', NULL, '["51-EFFTP1NLQ"]', 'LLM_GEN', 'SK032366', 2, 2, NULL),
  ('SK032368', '数据仓库建模', '["数仓建模","维度建模"]', 'SKILL', NULL, '["51-EFFTP1NLQ"]', 'LLM_GEN', 'SK032366', 2, 2, NULL),
  ('SK032369', '调度任务开发与运维', '["调度开发"]', 'SKILL', NULL, '["51-EFFTP1NLQ"]', 'LLM_GEN', 'SK032366', 2, 2, NULL),
  ('SK032370', 'Hive与大数据SQL开发', '["大数据SQL"]', 'SKILL', NULL, '["51-EFFTP1NLQ"]', 'LLM_GEN', 'SK032366', 2, 2, NULL),
  ('SK032371', '数据质量校验与治理', '["数据质量治理"]', 'SKILL', NULL, '["51-EFFTP1NLQ"]', 'LLM_GEN', 'SK032366', 2, 2, NULL),
  ('SK032372', '实时数据管道开发', '["实时管道"]', 'SKILL', NULL, '["51-EFFTP1NLQ"]', 'LLM_GEN', 'SK032366', 2, 2, NULL),
  ('SK032373', '数据集市与指标口径管理', '["指标口径"]', 'SKILL', NULL, '["51-EFFTP1NLQ"]', 'LLM_GEN', 'SK032366', 2, 2, NULL),
  ('SK032374', '元数据与血缘管理', '["血缘管理"]', 'SKILL', NULL, '["51-EFFTP1NLQ"]', 'LLM_GEN', 'SK032366', 2, 2, NULL),
  ('SK032375', 'Spark作业开发与调优', '["Spark调优"]', 'SKILL', NULL, '["51-EFFTP1NLQ"]', 'LLM_GEN', 'SK032366', 2, 2, NULL),
  ('SK032376', '维度表与事实表设计', '["维度表设计","事实表设计"]', 'SKILL', NULL, '["51-EFFTP1NLQ"]', 'LLM_GEN', 'SK032366', 2, 2, NULL),
  ('SK032377', '任务依赖与基线保障', '["基线保障"]', 'SKILL', NULL, '["51-EFFTP1NLQ"]', 'LLM_GEN', 'SK032366', 2, 2, NULL),
  ('SK032378', '数据回刷与补数', '["补数回刷"]', 'SKILL', NULL, '["51-EFFTP1NLQ"]', 'LLM_GEN', 'SK032366', 2, 2, NULL),
  ('SK032379', 'OLAP引擎查询优化', '["OLAP优化"]', 'SKILL', NULL, '["51-EFFTP1NLQ"]', 'LLM_GEN', 'SK032366', 2, 2, NULL),
  ('TOL032380', '数据同步工具使用', '["数据集成工具"]', 'TOOL', NULL, '["51-EFFTP1NLQ"]', 'LLM_GEN', 'SK032366', 2, 2, NULL),
  ('TOL032381', '调度平台工具', '["任务调度平台"]', 'TOOL', NULL, '["51-EFFTP1NLQ"]', 'LLM_GEN', 'SK032366', 2, 2, NULL),
  ('EXP032382', '有数仓分层建设与指标交付经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["参与过数仓分层建设","有核心指标交付记录"]}', '["51-EFFTP1NLQ"]', 'LLM_GEN', 'SK032366', 2, 2, NULL));
COMMIT;
-- [REVIEW] SK032366 数据工程与分析 | 结构根节点 LLM_GEN 待人工补充来源
-- [REVIEW] SK032367 ETL流程开发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032368 数据仓库建模 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032369 调度任务开发与运维 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032370 Hive与大数据SQL开发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032371 数据质量校验与治理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032372 实时数据管道开发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032373 数据集市与指标口径管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032374 元数据与血缘管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032375 Spark作业开发与调优 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032376 维度表与事实表设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032377 任务依赖与基线保障 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032378 数据回刷与补数 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032379 OLAP引擎查询优化 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL032380 数据同步工具使用 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL032381 调度平台工具 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP032382 有数仓分层建设与指标交付经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-004 计算机软件 × 职位 数据挖掘（职位码: 51-1FU67BHELW）| 2026-11-29 | 编码区间 SK032383~SK032398 | 来源清单 - | 覆盖: 新建16词复用4词，挖掘建模与专题分析 | 缺口: 图挖掘方向留专岗
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK032383', '数据挖掘建模', '["挖掘建模"]', 'SKILL', NULL, '["51-1FU67BHELW"]', 'LLM_GEN', 'SK032366', 2, 2, NULL),
  ('SK032384', '用户分群与标签体系', '["标签体系"]', 'SKILL', NULL, '["51-1FU67BHELW"]', 'LLM_GEN', 'SK032366', 2, 2, NULL),
  ('SK032385', '关联规则与频繁模式挖掘', '["关联规则"]', 'SKILL', NULL, '["51-1FU67BHELW"]', 'LLM_GEN', 'SK032366', 2, 2, NULL),
  ('SK032386', '异常检测', '[]', 'SKILL', NULL, '["51-1FU67BHELW"]', 'LLM_GEN', 'SK032366', 2, 2, NULL),
  ('SK032387', '预测模型与时间序列', '["时间序列预测"]', 'SKILL', NULL, '["51-1FU67BHELW"]', 'LLM_GEN', 'SK032366', 2, 2, NULL),
  ('SK032388', '数据探索与可视化分析', '["探索分析"]', 'SKILL', NULL, '["51-1FU67BHELW"]', 'LLM_GEN', 'SK032366', 2, 2, NULL),
  ('SK032389', '挖掘专题立项与汇报', '["专题汇报"]', 'SKILL', NULL, '["51-1FU67BHELW"]', 'LLM_GEN', 'SK032366', 2, 2, NULL),
  ('SK032390', '采样与模拟数据生成', '["采样设计"]', 'SKILL', NULL, '["51-1FU67BHELW"]', 'LLM_GEN', 'SK032366', 2, 2, NULL),
  ('SK032391', '特征筛选与稳定性监控', '["特征稳定性"]', 'SKILL', NULL, '["51-1FU67BHELW"]', 'LLM_GEN', 'SK032366', 2, 2, NULL),
  ('SK032392', '挖掘结果可视化交付', '["可视化交付"]', 'SKILL', NULL, '["51-1FU67BHELW"]', 'LLM_GEN', 'SK032366', 2, 2, NULL),
  ('SK032393', '数据隐私与合规处理', '["数据合规处理"]', 'SKILL', NULL, '["51-1FU67BHELW"]', 'LLM_GEN', 'SK032366', 2, 2, NULL),
  ('TOL032394', 'BI看板搭建', '["BI看板","数据看板"]', 'TOOL', NULL, '["51-1FU67BHELW"]', 'LLM_GEN', 'SK032209', 2, 2, NULL),
  ('TOL032395', 'Excel数据透视分析', '["透视表","Excel"]', 'TOOL', NULL, '["51-1FU67BHELW"]', 'LLM_GEN', 'SK032209', 2, 2, NULL),
  ('EXP032396', '有数据挖掘专题驱动业务经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["有挖掘专题落地并带来业务价值"]}', '["51-1FU67BHELW"]', 'LLM_GEN', 'SK032366', 2, 2, NULL),
  ('SK032397', '假设检验与显著性判断', '["假设检验"]', 'SKILL', NULL, '["51-1FU67BHELW"]', 'LLM_GEN', 'SK032366', 2, 2, NULL),
  ('SK032398', '挖掘流程文档沉淀', '["流程沉淀"]', 'SKILL', NULL, '["51-1FU67BHELW"]', 'LLM_GEN', 'SK032366', 2, 2, NULL));
COMMIT;
-- [REVIEW] SK032383 数据挖掘建模 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032384 用户分群与标签体系 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032385 关联规则与频繁模式挖掘 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032386 异常检测 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032387 预测模型与时间序列 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032388 数据探索与可视化分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032389 挖掘专题立项与汇报 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032390 采样与模拟数据生成 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032391 特征筛选与稳定性监控 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032392 挖掘结果可视化交付 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032393 数据隐私与合规处理 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL032394 BI看板搭建 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL032395 Excel数据透视分析 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP032396 有数据挖掘专题驱动业务经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032397 假设检验与显著性判断 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032398 挖掘流程文档沉淀 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-004 计算机软件 × 职位 架构师（职位码: 51-M9BMN9CI5）| 2026-11-29 | 编码区间 SK032399~EXP032420 | 来源清单 - | 覆盖: 新建22词复用0词，系统架构设计与治理 | 缺口: 行业架构细节留专岗
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK032399', '技术管理与协同', '[]', 'SKILL', NULL, '["51-M9BMN9CI5"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK032400', '系统架构设计与技术选型', '["架构设计","技术选型"]', 'SKILL', NULL, '["51-M9BMN9CI5"]', 'LLM_GEN', 'SK032399', 2, 2, NULL),
  ('SK032401', '高可用与容灾架构设计', '["高可用架构"]', 'SKILL', NULL, '["51-M9BMN9CI5"]', 'LLM_GEN', 'SK032399', 2, 2, NULL),
  ('SK032402', '微服务拆分与边界设计', '["服务拆分"]', 'SKILL', NULL, '["51-M9BMN9CI5"]', 'LLM_GEN', 'SK032399', 2, 2, NULL),
  ('SK032403', '架构容量规划', '[]', 'SKILL', NULL, '["51-M9BMN9CI5"]', 'LLM_GEN', 'SK032399', 2, 2, NULL),
  ('SK032404', '数据架构与存储选型', '["存储选型"]', 'SKILL', NULL, '["51-M9BMN9CI5"]', 'LLM_GEN', 'SK032399', 2, 2, NULL),
  ('SK032405', '架构评审与技术债务管理', '["架构评审","技术债"]', 'SKILL', NULL, '["51-M9BMN9CI5"]', 'LLM_GEN', 'SK032399', 2, 2, NULL),
  ('SK032406', '安全架构设计', '["安全架构"]', 'SKILL', NULL, '["51-M9BMN9CI5"]', 'LLM_GEN', 'SK032399', 2, 2, NULL),
  ('SK032407', '技术标准与规范制定', '["规范制定"]', 'SKILL', NULL, '["51-M9BMN9CI5"]', 'LLM_GEN', 'SK032399', 2, 2, NULL),
  ('SK032408', '核心疑难问题攻关', '["技术攻关"]', 'SKILL', NULL, '["51-M9BMN9CI5"]', 'LLM_GEN', 'SK032399', 2, 2, NULL),
  ('SK032409', '新技术调研与引入决策', '["技术引入"]', 'SKILL', NULL, '["51-M9BMN9CI5"]', 'LLM_GEN', 'SK032399', 2, 2, NULL),
  ('SK032410', '架构文档与方案宣讲', '["方案宣讲"]', 'SKILL', NULL, '["51-M9BMN9CI5"]', 'LLM_GEN', 'SK032399', 2, 2, NULL),
  ('SK032411', '高并发架构设计', '["高并发架构"]', 'SKILL', NULL, '["51-M9BMN9CI5"]', 'LLM_GEN', 'SK032399', 2, 2, NULL),
  ('SK032412', '领域驱动设计', '[]', 'SKILL', NULL, '["51-M9BMN9CI5"]', 'LLM_GEN', 'SK032399', 2, 2, NULL),
  ('SK032413', '接口契约与开放平台设计', '["开放平台设计"]', 'SKILL', NULL, '["51-M9BMN9CI5"]', 'LLM_GEN', 'SK032399', 2, 2, NULL),
  ('SK032414', '多租户架构设计', '["多租户架构"]', 'SKILL', NULL, '["51-M9BMN9CI5"]', 'LLM_GEN', 'SK032399', 2, 2, NULL),
  ('SK032415', '升级与平滑迁移方案', '["平滑迁移方案"]', 'SKILL', NULL, '["51-M9BMN9CI5"]', 'LLM_GEN', 'SK032399', 2, 2, NULL),
  ('SK032416', '成本与资源效率架构', '["资源效率"]', 'SKILL', NULL, '["51-M9BMN9CI5"]', 'LLM_GEN', 'SK032399', 2, 2, NULL),
  ('SK032417', '中间件选型与治理', '["中间件治理"]', 'SKILL', NULL, '["51-M9BMN9CI5"]', 'LLM_GEN', 'SK032399', 2, 2, NULL),
  ('SK032418', '电商技术与系统', '[]', 'SKILL', NULL, '["51-M9BMN9CI5"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK032419', '跨团队技术协同', '["技术协同","联调排期"]', 'SKILL', NULL, '["51-M9BMN9CI5"]', 'LLM_GEN', 'SK032418', 2, 2, NULL),
  ('EXP032420', '有大型系统架构主导经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["主导过大型系统架构设计","有落地与演进案例"]}', '["51-M9BMN9CI5"]', 'LLM_GEN', 'SK032399', 2, 2, NULL));
COMMIT;
-- [REVIEW] SK032399 技术管理与协同 | 结构根节点 LLM_GEN 待人工补充来源
-- [REVIEW] SK032400 系统架构设计与技术选型 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032401 高可用与容灾架构设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032402 微服务拆分与边界设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032403 架构容量规划 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032404 数据架构与存储选型 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032405 架构评审与技术债务管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032406 安全架构设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032407 技术标准与规范制定 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032408 核心疑难问题攻关 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032409 新技术调研与引入决策 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032410 架构文档与方案宣讲 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032411 高并发架构设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032412 领域驱动设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032413 接口契约与开放平台设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032414 多租户架构设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032415 升级与平滑迁移方案 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032416 成本与资源效率架构 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032417 中间件选型与治理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032418 电商技术与系统 | 结构根节点 LLM_GEN 待人工补充来源
-- [REVIEW] SK032419 跨团队技术协同 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP032420 有大型系统架构主导经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-004 计算机软件 × 职位 配置管理（职位码: CZ-FNK6M3A3T）| 2026-11-29 | 编码区间 SK032421~EXP032434 | 来源清单 - | 覆盖: 新建14词复用6词，配置管理与构建发布 | 缺口: 多端构建矩阵留专岗
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK032421', '代码分支与合并策略管理', '["分支管理"]', 'SKILL', NULL, '["CZ-FNK6M3A3T"]', 'LLM_GEN', 'SK032018', 2, 2, NULL),
  ('SK032422', '构建与发布流水线维护', '["构建发布维护"]', 'SKILL', NULL, '["CZ-FNK6M3A3T"]', 'LLM_GEN', 'SK032018', 2, 2, NULL),
  ('SK032423', '版本基线与标签管理', '["基线管理"]', 'SKILL', NULL, '["CZ-FNK6M3A3T"]', 'LLM_GEN', 'SK032018', 2, 2, NULL),
  ('SK032424', '配置项与参数管理', '["参数配置"]', 'SKILL', NULL, '["CZ-FNK6M3A3T"]', 'LLM_GEN', 'SK032018', 2, 2, NULL),
  ('SK032425', '构建故障排查与修复', '["构建排障"]', 'SKILL', NULL, '["CZ-FNK6M3A3T"]', 'LLM_GEN', 'SK032018', 2, 2, NULL),
  ('SK032426', '制品库与依赖源管理', '["制品库管理"]', 'SKILL', NULL, '["CZ-FNK6M3A3T"]', 'LLM_GEN', 'SK032018', 2, 2, NULL),
  ('SK032427', '环境隔离与多环境发布', '["多环境发布"]', 'SKILL', NULL, '["CZ-FNK6M3A3T"]', 'LLM_GEN', 'SK032018', 2, 2, NULL),
  ('SK032428', '发布回滚与应急', '["发布回滚"]', 'SKILL', NULL, '["CZ-FNK6M3A3T"]', 'LLM_GEN', 'SK032018', 2, 2, NULL),
  ('SK032429', '多仓库代码同步', '["多仓库同步"]', 'SKILL', NULL, '["CZ-FNK6M3A3T"]', 'LLM_GEN', 'SK032018', 2, 2, NULL),
  ('SK032430', '环境基线快照', '["基线快照"]', 'SKILL', NULL, '["CZ-FNK6M3A3T"]', 'LLM_GEN', 'SK032018', 2, 2, NULL),
  ('SK032431', '制品版本追溯', '["版本追溯"]', 'SKILL', NULL, '["CZ-FNK6M3A3T"]', 'LLM_GEN', 'SK032018', 2, 2, NULL),
  ('SK032432', '构建加速与缓存优化', '["构建加速"]', 'SKILL', NULL, '["CZ-FNK6M3A3T"]', 'LLM_GEN', 'SK032018', 2, 2, NULL),
  ('SK032433', '配置审计与合规检查', '["配置审计"]', 'SKILL', NULL, '["CZ-FNK6M3A3T"]', 'LLM_GEN', 'SK032018', 2, 2, NULL),
  ('EXP032434', '有大型团队配置管理与发布支撑经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["支撑过50人以上团队构建发布","有流程改进案例"]}', '["CZ-FNK6M3A3T"]', 'LLM_GEN', 'SK032018', 2, 2, NULL));
COMMIT;
-- [REVIEW] SK032421 代码分支与合并策略管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032422 构建与发布流水线维护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032423 版本基线与标签管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032424 配置项与参数管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032425 构建故障排查与修复 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032426 制品库与依赖源管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032427 环境隔离与多环境发布 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032428 发布回滚与应急 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032429 多仓库代码同步 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032430 环境基线快照 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032431 制品版本追溯 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032432 构建加速与缓存优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032433 配置审计与合规检查 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP032434 有大型团队配置管理与发布支撑经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-004 计算机软件 × 职位 技术文档工程师（职位码: 51-LSPM8WURI）| 2026-11-29 | 编码区间 SK032435~SK032450 | 来源清单 [970000005] 计算机程序设计员国家职业技能标准（2022年版） | 人力资源社会保障部办公厅 工业和信息化部办公厅 | https://www.softline.org.cn/Attachment/Files?p=2022/10/28/0e247094-23fc-429b-a00b-87228a018892.pdf | 覆盖: 新建16词复用4词，开发者与产品文档体系 | 缺口: 国际化本地化留专岗
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK032435', '技术文档编写与结构化', '["文档编写"]', 'SKILL', NULL, '["51-LSPM8WURI"]', 'STANDARD', 'SK032018', 2, 2, '[970000005]'),
  ('SK032436', 'API文档与示例维护', '["API文档"]', 'SKILL', NULL, '["51-LSPM8WURI"]', 'LLM_GEN', 'SK032018', 2, 2, NULL),
  ('SK032437', '产品手册与帮助中心内容', '["产品手册"]', 'SKILL', NULL, '["51-LSPM8WURI"]', 'LLM_GEN', 'SK032018', 2, 2, NULL),
  ('SK032438', '图表与流程图绘制', '["流程图绘制"]', 'SKILL', NULL, '["51-LSPM8WURI"]', 'LLM_GEN', 'SK032018', 2, 2, NULL),
  ('SK032439', '文档版本与评审流程', '["文档评审"]', 'SKILL', NULL, '["51-LSPM8WURI"]', 'LLM_GEN', 'SK032018', 2, 2, NULL),
  ('SK032440', '术语表与写作规范', '["术语管理"]', 'SKILL', NULL, '["51-LSPM8WURI"]', 'LLM_GEN', 'SK032018', 2, 2, NULL),
  ('SK032441', '面向开发者的接入指南', '["接入指南"]', 'SKILL', NULL, '["51-LSPM8WURI"]', 'LLM_GEN', 'SK032018', 2, 2, NULL),
  ('TOL032442', '文档站点与发布工具', '["文档站点工具"]', 'TOOL', NULL, '["51-LSPM8WURI"]', 'LLM_GEN', 'SK032018', 2, 2, NULL),
  ('SK032443', '用户反馈收集与文档改进', '["文档改进"]', 'SKILL', NULL, '["51-LSPM8WURI"]', 'LLM_GEN', 'SK032018', 2, 2, NULL),
  ('SK032444', '文档信息架构设计', '["信息架构设计"]', 'SKILL', NULL, '["51-LSPM8WURI"]', 'LLM_GEN', 'SK032018', 2, 2, NULL),
  ('SK032445', '帮助内容搜索优化', '["帮助内容优化"]', 'SKILL', NULL, '["51-LSPM8WURI"]', 'LLM_GEN', 'SK032018', 2, 2, NULL),
  ('SK032446', '视频教程脚本编写', '["教程脚本"]', 'SKILL', NULL, '["51-LSPM8WURI"]', 'LLM_GEN', 'SK032018', 2, 2, NULL),
  ('SK032447', '社区问答运营支持', '["问答运营支持"]', 'SKILL', NULL, '["51-LSPM8WURI"]', 'LLM_GEN', 'SK032018', 2, 2, NULL),
  ('SK032448', '文档满意度调研', '["满意度调研"]', 'SKILL', NULL, '["51-LSPM8WURI"]', 'LLM_GEN', 'SK032018', 2, 2, NULL),
  ('EXP032449', '有开发者文档体系搭建经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["从0搭建过开发者文档体系","有使用率或满意度数据"]}', '["51-LSPM8WURI"]', 'LLM_GEN', 'SK032018', 2, 2, NULL),
  ('SK032450', '发版说明与变更记录维护', '["发版说明"]', 'SKILL', NULL, '["51-LSPM8WURI"]', 'LLM_GEN', 'SK032018', 2, 2, NULL));
COMMIT;
-- [REVIEW] SK032436 API文档与示例维护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032437 产品手册与帮助中心内容 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032438 图表与流程图绘制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032439 文档版本与评审流程 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032440 术语表与写作规范 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032441 面向开发者的接入指南 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL032442 文档站点与发布工具 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032443 用户反馈收集与文档改进 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032444 文档信息架构设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032445 帮助内容搜索优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032446 视频教程脚本编写 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032447 社区问答运营支持 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032448 文档满意度调研 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP032449 有开发者文档体系搭建经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032450 发版说明与变更记录维护 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-004 计算机软件 × 职位 技术支持工程师（职位码: LI-19TJILTM13）| 2026-11-29 | 编码区间 SK032451~EXP032468 | 来源清单 - | 覆盖: 新建18词复用4词，客户技术问题受理与攻坚 | 缺口: 硬件支持留专岗
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK032451', '客户交付与支持', '[]', 'SKILL', NULL, '["LI-19TJILTM13"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK032452', '客户技术问题受理与诊断', '["问题诊断"]', 'SKILL', NULL, '["LI-19TJILTM13"]', 'LLM_GEN', 'SK032451', 2, 2, NULL),
  ('SK032453', '远程支持与现场支持', '["远程支持"]', 'SKILL', NULL, '["LI-19TJILTM13"]', 'LLM_GEN', 'SK032451', 2, 2, NULL),
  ('SK032454', '工单记录与SLA跟进', '["SLA跟进"]', 'SKILL', NULL, '["LI-19TJILTM13"]', 'LLM_GEN', 'SK032451', 2, 2, NULL),
  ('SK032455', '故障复现与升级研发', '["问题升级"]', 'SKILL', NULL, '["LI-19TJILTM13"]', 'LLM_GEN', 'SK032451', 2, 2, NULL),
  ('SK032456', '版本升级与补丁部署', '["补丁部署"]', 'SKILL', NULL, '["LI-19TJILTM13"]', 'LLM_GEN', 'SK032451', 2, 2, NULL),
  ('SK032457', '客户培训与使用指导', '["客户培训"]', 'SKILL', NULL, '["LI-19TJILTM13"]', 'LLM_GEN', 'SK032451', 2, 2, NULL),
  ('SK032458', '二线问题攻坚', '["二线攻坚"]', 'SKILL', NULL, '["LI-19TJILTM13"]', 'LLM_GEN', 'SK032451', 2, 2, NULL),
  ('SK032459', '客户巡检与健康报告', '["健康报告"]', 'SKILL', NULL, '["LI-19TJILTM13"]', 'LLM_GEN', 'SK032451', 2, 2, NULL),
  ('SK032460', '应急工单调度', '["工单调度"]', 'SKILL', NULL, '["LI-19TJILTM13"]', 'LLM_GEN', 'SK032451', 2, 2, NULL),
  ('SK032461', '部署脚本编写', '["部署脚本"]', 'SKILL', NULL, '["LI-19TJILTM13"]', 'LLM_GEN', 'SK032451', 2, 2, NULL),
  ('SK032462', '常见问题话术沉淀', '["话术沉淀"]', 'SKILL', NULL, '["LI-19TJILTM13"]', 'LLM_GEN', 'SK032451', 2, 2, NULL),
  ('SK032463', '服务满意度回访', '["满意度回访"]', 'SKILL', NULL, '["LI-19TJILTM13"]', 'LLM_GEN', 'SK032451', 2, 2, NULL),
  ('SK032464', '服务报告与复盘输出', '["服务报告"]', 'SKILL', NULL, '["LI-19TJILTM13"]', 'LLM_GEN', 'SK032451', 2, 2, NULL),
  ('SK032465', '客户环境配置核查', '["环境核查"]', 'SKILL', NULL, '["LI-19TJILTM13"]', 'LLM_GEN', 'SK032451', 2, 2, NULL),
  ('SK032466', '客户服务与售后', '[]', 'SKILL', NULL, '["LI-19TJILTM13"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK032467', '知识库与FAQ维护', '["FAQ维护","知识库"]', 'SKILL', NULL, '["LI-19TJILTM13"]', 'LLM_GEN', 'SK032466', 2, 2, NULL),
  ('EXP032468', '有客户现场排障与交付验收经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["有客户现场排障经历","有SLA达标记录"]}', '["LI-19TJILTM13"]', 'LLM_GEN', 'SK032451', 2, 2, NULL));
COMMIT;
-- [REVIEW] SK032451 客户交付与支持 | 结构根节点 LLM_GEN 待人工补充来源
-- [REVIEW] SK032452 客户技术问题受理与诊断 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032453 远程支持与现场支持 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032454 工单记录与SLA跟进 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032455 故障复现与升级研发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032456 版本升级与补丁部署 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032457 客户培训与使用指导 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032458 二线问题攻坚 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032459 客户巡检与健康报告 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032460 应急工单调度 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032461 部署脚本编写 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032462 常见问题话术沉淀 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032463 服务满意度回访 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032464 服务报告与复盘输出 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032465 客户环境配置核查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032466 客户服务与售后 | 结构根节点 LLM_GEN 待人工补充来源
-- [REVIEW] SK032467 知识库与FAQ维护 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP032468 有客户现场排障与交付验收经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-004 计算机软件 × 职位 售前技术支持（职位码: FJ-WMQ81XR4Q）| 2026-11-29 | 编码区间 SK032469~SK032487 | 来源清单 - | 覆盖: 新建19词复用2词，售前方案与POC验证 | 缺口: 行业解决方案深钻留专岗
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK032469', '技术方案与标书编写', '["标书编写"]', 'SKILL', NULL, '["FJ-WMQ81XR4Q"]', 'LLM_GEN', 'SK032451', 2, 2, NULL),
  ('SK032470', '产品演示与POC测试', '["POC测试"]', 'SKILL', NULL, '["FJ-WMQ81XR4Q"]', 'LLM_GEN', 'SK032451', 2, 2, NULL),
  ('SK032471', '客户需求调研与方案匹配', '["需求调研"]', 'SKILL', NULL, '["FJ-WMQ81XR4Q"]', 'LLM_GEN', 'SK032451', 2, 2, NULL),
  ('SK032472', '投标答疑与技术澄清', '["技术澄清"]', 'SKILL', NULL, '["FJ-WMQ81XR4Q"]', 'LLM_GEN', 'SK032451', 2, 2, NULL),
  ('SK032473', '竞品技术对比分析', '["竞品对比"]', 'SKILL', NULL, '["FJ-WMQ81XR4Q"]', 'LLM_GEN', 'SK032451', 2, 2, NULL),
  ('SK032474', '报价配合与工作量评估', '["工作量评估"]', 'SKILL', NULL, '["FJ-WMQ81XR4Q"]', 'LLM_GEN', 'SK032451', 2, 2, NULL),
  ('SK032475', '与研发的可行性评估', '["可行性评估"]', 'SKILL', NULL, '["FJ-WMQ81XR4Q"]', 'LLM_GEN', 'SK032451', 2, 2, NULL),
  ('SK032476', '演示环境准备', '["演示环境"]', 'SKILL', NULL, '["FJ-WMQ81XR4Q"]', 'LLM_GEN', 'SK032451', 2, 2, NULL),
  ('SK032477', '行业解决方案讲解', '["方案讲解"]', 'SKILL', NULL, '["FJ-WMQ81XR4Q"]', 'LLM_GEN', 'SK032451', 2, 2, NULL),
  ('SK032478', '需求范围与边界界定', '["范围界定"]', 'SKILL', NULL, '["FJ-WMQ81XR4Q"]', 'LLM_GEN', 'SK032451', 2, 2, NULL),
  ('SK032479', '竞标技术方案答辩', '["方案答辩"]', 'SKILL', NULL, '["FJ-WMQ81XR4Q"]', 'LLM_GEN', 'SK032451', 2, 2, NULL),
  ('SK032480', '产品路线沟通', '[]', 'SKILL', NULL, '["FJ-WMQ81XR4Q"]', 'LLM_GEN', 'SK032451', 2, 2, NULL),
  ('SK032481', '试点项目跟进', '["试点跟进"]', 'SKILL', NULL, '["FJ-WMQ81XR4Q"]', 'LLM_GEN', 'SK032451', 2, 2, NULL),
  ('SK032482', '商机技术支持协同', '["商机协同"]', 'SKILL', NULL, '["FJ-WMQ81XR4Q"]', 'LLM_GEN', 'SK032451', 2, 2, NULL),
  ('SK032483', '渠道分销与B端销售', '[]', 'SKILL', NULL, '["FJ-WMQ81XR4Q"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK032484', '大客户销售话术与方案', '["大客户方案"]', 'SKILL', NULL, '["FJ-WMQ81XR4Q"]', 'LLM_GEN', 'SK032483', 2, 2, NULL),
  ('SK032485', 'B端客户需求诊断', '["需求诊断"]', 'SKILL', NULL, '["FJ-WMQ81XR4Q"]', 'LLM_GEN', 'SK032483', 2, 2, NULL),
  ('EXP032486', '有售前方案中标与POC经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["有售前中标项目","有POC交付经历"]}', '["FJ-WMQ81XR4Q"]', 'LLM_GEN', 'SK032451', 2, 2, NULL),
  ('SK032487', '客户高层汇报支持', '["高层汇报支持"]', 'SKILL', NULL, '["FJ-WMQ81XR4Q"]', 'LLM_GEN', 'SK032451', 2, 2, NULL));
COMMIT;
-- [REVIEW] SK032469 技术方案与标书编写 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032470 产品演示与POC测试 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032471 客户需求调研与方案匹配 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032472 投标答疑与技术澄清 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032473 竞品技术对比分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032474 报价配合与工作量评估 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032475 与研发的可行性评估 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032476 演示环境准备 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032477 行业解决方案讲解 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032478 需求范围与边界界定 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032479 竞标技术方案答辩 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032480 产品路线沟通 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032481 试点项目跟进 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032482 商机技术支持协同 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032483 渠道分销与B端销售 | 结构根节点 LLM_GEN 待人工补充来源
-- [REVIEW] SK032484 大客户销售话术与方案 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032485 B端客户需求诊断 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP032486 有售前方案中标与POC经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032487 客户高层汇报支持 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-004 计算机软件 × 职位 实施工程师（职位码: FJ-9VTOBXUS8）| 2026-11-29 | 编码区间 SK032488~EXP032503 | 来源清单 - | 覆盖: 新建16词复用4词，客户现场交付与上线 | 缺口: 复杂集成留专岗
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK032488', '系统安装部署与初始化', '["系统部署"]', 'SKILL', NULL, '["FJ-9VTOBXUS8"]', 'LLM_GEN', 'SK032451', 2, 2, NULL),
  ('SK032489', '客户数据迁移与核对', '["数据迁移核对"]', 'SKILL', NULL, '["FJ-9VTOBXUS8"]', 'LLM_GEN', 'SK032451', 2, 2, NULL),
  ('SK032490', '参数配置与流程适配', '["参数适配"]', 'SKILL', NULL, '["FJ-9VTOBXUS8"]', 'LLM_GEN', 'SK032451', 2, 2, NULL),
  ('SK032491', '用户培训与上线陪跑', '["上线陪跑"]', 'SKILL', NULL, '["FJ-9VTOBXUS8"]', 'LLM_GEN', 'SK032451', 2, 2, NULL),
  ('SK032492', '验收文档与签字交付', '["验收交付"]', 'SKILL', NULL, '["FJ-9VTOBXUS8"]', 'LLM_GEN', 'SK032451', 2, 2, NULL),
  ('SK032493', '二次配置与个性化调整', '["个性化配置"]', 'SKILL', NULL, '["FJ-9VTOBXUS8"]', 'LLM_GEN', 'SK032451', 2, 2, NULL),
  ('SK032494', '现场问题收集与反馈', '["问题收集"]', 'SKILL', NULL, '["FJ-9VTOBXUS8"]', 'LLM_GEN', 'SK032451', 2, 2, NULL),
  ('SK032495', '与项目经理的进度协同', '["进度协同"]', 'SKILL', NULL, '["FJ-9VTOBXUS8"]', 'LLM_GEN', 'SK032451', 2, 2, NULL),
  ('SK032496', '客户环境网络检查', '["网络检查"]', 'SKILL', NULL, '["FJ-9VTOBXUS8"]', 'LLM_GEN', 'SK032451', 2, 2, NULL),
  ('SK032497', '分支机构批量部署', '["批量部署"]', 'SKILL', NULL, '["FJ-9VTOBXUS8"]', 'LLM_GEN', 'SK032451', 2, 2, NULL),
  ('SK032498', '用户权限初始化', '["权限初始化"]', 'SKILL', NULL, '["FJ-9VTOBXUS8"]', 'LLM_GEN', 'SK032451', 2, 2, NULL),
  ('SK032499', '报表配置与模板导入', '["报表配置"]', 'SKILL', NULL, '["FJ-9VTOBXUS8"]', 'LLM_GEN', 'SK032451', 2, 2, NULL),
  ('SK032500', '第三方接口对接联调', '["接口对接联调"]', 'SKILL', NULL, '["FJ-9VTOBXUS8"]', 'LLM_GEN', 'SK032451', 2, 2, NULL),
  ('SK032501', '交付验收测试组织', '["验收测试组织"]', 'SKILL', NULL, '["FJ-9VTOBXUS8"]', 'LLM_GEN', 'SK032451', 2, 2, NULL),
  ('SK032502', '客户数据脱敏处理', '["数据脱敏"]', 'SKILL', NULL, '["FJ-9VTOBXUS8"]', 'LLM_GEN', 'SK032451', 2, 2, NULL),
  ('EXP032503', '有多个客户现场交付上线经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["独立完成多个客户现场交付","有验收通过记录"]}', '["FJ-9VTOBXUS8"]', 'LLM_GEN', 'SK032451', 2, 2, NULL));
COMMIT;
-- [REVIEW] SK032488 系统安装部署与初始化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032489 客户数据迁移与核对 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032490 参数配置与流程适配 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032491 用户培训与上线陪跑 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032492 验收文档与签字交付 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032493 二次配置与个性化调整 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032494 现场问题收集与反馈 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032495 与项目经理的进度协同 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032496 客户环境网络检查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032497 分支机构批量部署 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032498 用户权限初始化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032499 报表配置与模板导入 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032500 第三方接口对接联调 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032501 交付验收测试组织 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032502 客户数据脱敏处理 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP032503 有多个客户现场交付上线经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-004 计算机软件 × 职位 技术经理（职位码: 51-1NC9MPNEQN）| 2026-11-29 | 编码区间 SK032504~EXP032521 | 来源清单 - | 覆盖: 新建18词复用2词，研发团队与交付管理 | 缺口: 多团队治理留总监批次
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK032504', '研发团队目标与任务拆解', '["任务拆解"]', 'SKILL', NULL, '["51-1NC9MPNEQN"]', 'LLM_GEN', 'SK032399', 2, 2, NULL),
  ('SK032505', '技术排期与资源协调', '["技术排期"]', 'SKILL', NULL, '["51-1NC9MPNEQN"]', 'LLM_GEN', 'SK032399', 2, 2, NULL),
  ('SK032506', '代码质量管控与规范落地', '["质量管控"]', 'SKILL', NULL, '["51-1NC9MPNEQN"]', 'LLM_GEN', 'SK032399', 2, 2, NULL),
  ('SK032507', '研发流程与效能改进', '["效能改进"]', 'SKILL', NULL, '["51-1NC9MPNEQN"]', 'LLM_GEN', 'SK032399', 2, 2, NULL),
  ('SK032508', '招聘面试与技术评估', '["技术评估"]', 'SKILL', NULL, '["51-1NC9MPNEQN"]', 'LLM_GEN', 'SK032399', 2, 2, NULL),
  ('SK032509', '团队培养与梯队建设', '["梯队建设"]', 'SKILL', NULL, '["51-1NC9MPNEQN"]', 'LLM_GEN', 'SK032399', 2, 2, NULL),
  ('SK032510', '跨部门需求沟通与承诺管理', '["承诺管理"]', 'SKILL', NULL, '["51-1NC9MPNEQN"]', 'LLM_GEN', 'SK032399', 2, 2, NULL),
  ('SK032511', '风险识别与预案管理', '["风险预案"]', 'SKILL', NULL, '["51-1NC9MPNEQN"]', 'LLM_GEN', 'SK032399', 2, 2, NULL),
  ('SK032512', '需求评审与技术评估', '["需求技术评估"]', 'SKILL', NULL, '["51-1NC9MPNEQN"]', 'LLM_GEN', 'SK032399', 2, 2, NULL),
  ('SK032513', '项目进度跟踪与汇报', '["进度汇报"]', 'SKILL', NULL, '["51-1NC9MPNEQN"]', 'LLM_GEN', 'SK032399', 2, 2, NULL),
  ('SK032514', '需求承诺与变更控制', '["变更控制"]', 'SKILL', NULL, '["51-1NC9MPNEQN"]', 'LLM_GEN', 'SK032399', 2, 2, NULL),
  ('SK032515', '代码评审组织', '["评审组织"]', 'SKILL', NULL, '["51-1NC9MPNEQN"]', 'LLM_GEN', 'SK032399', 2, 2, NULL),
  ('SK032516', '线上值班与应急机制', '["应急机制"]', 'SKILL', NULL, '["51-1NC9MPNEQN"]', 'LLM_GEN', 'SK032399', 2, 2, NULL),
  ('SK032517', '技术方案把关', '["方案把关"]', 'SKILL', NULL, '["51-1NC9MPNEQN"]', 'LLM_GEN', 'SK032399', 2, 2, NULL),
  ('SK032518', '绩效评估与反馈', '["绩效反馈"]', 'SKILL', NULL, '["51-1NC9MPNEQN"]', 'LLM_GEN', 'SK032399', 2, 2, NULL),
  ('SK032519', '生产事故复盘与改进', '["事故复盘"]', 'SKILL', NULL, '["51-1NC9MPNEQN"]', 'LLM_GEN', 'SK032399', 2, 2, NULL),
  ('SK032520', '预算与外包协同', '["外包协同"]', 'SKILL', NULL, '["51-1NC9MPNEQN"]', 'LLM_GEN', 'SK032399', 2, 2, NULL),
  ('EXP032521', '有10人以上研发团队管理经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["管理过10人以上研发团队","有交付与质量改善记录"]}', '["51-1NC9MPNEQN"]', 'LLM_GEN', 'SK032399', 2, 2, NULL));
COMMIT;
-- [REVIEW] SK032504 研发团队目标与任务拆解 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032505 技术排期与资源协调 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032506 代码质量管控与规范落地 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032507 研发流程与效能改进 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032508 招聘面试与技术评估 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032509 团队培养与梯队建设 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032510 跨部门需求沟通与承诺管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032511 风险识别与预案管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032512 需求评审与技术评估 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032513 项目进度跟踪与汇报 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032514 需求承诺与变更控制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032515 代码评审组织 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032516 线上值班与应急机制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032517 技术方案把关 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032518 绩效评估与反馈 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032519 生产事故复盘与改进 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032520 预算与外包协同 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP032521 有10人以上研发团队管理经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-004 计算机软件 × 职位 技术总监（职位码: 51-1BS4KC2QWH）| 2026-11-29 | 编码区间 SK032522~SK032537 | 来源清单 - | 覆盖: 新建16词复用4词，技术战略与组织治理 | 缺口: 集团级治理留CTO批次
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK032522', '技术战略与路线图规划', '["技术路线图"]', 'SKILL', NULL, '["51-1BS4KC2QWH"]', 'LLM_GEN', 'SK032399', 2, 2, NULL),
  ('SK032523', '研发组织设计与编制规划', '["组织设计"]', 'SKILL', NULL, '["51-1BS4KC2QWH"]', 'LLM_GEN', 'SK032399', 2, 2, NULL),
  ('SK032524', '架构治理与技术委员会', '["架构治理"]', 'SKILL', NULL, '["51-1BS4KC2QWH"]', 'LLM_GEN', 'SK032399', 2, 2, NULL),
  ('SK032525', '研发预算与投入产出管理', '["研发预算"]', 'SKILL', NULL, '["51-1BS4KC2QWH"]', 'LLM_GEN', 'SK032399', 2, 2, NULL),
  ('SK032526', '核心人才引进与保留', '["人才引进"]', 'SKILL', NULL, '["51-1BS4KC2QWH"]', 'LLM_GEN', 'SK032399', 2, 2, NULL),
  ('SK032527', '技术品牌与对外分享', '["技术品牌"]', 'SKILL', NULL, '["51-1BS4KC2QWH"]', 'LLM_GEN', 'SK032399', 2, 2, NULL),
  ('SK032528', '知识产权与专利布局', '["专利布局"]', 'SKILL', NULL, '["51-1BS4KC2QWH"]', 'LLM_GEN', 'SK032399', 2, 2, NULL),
  ('SK032529', '安全合规与数据合规管理', '["数据合规管理"]', 'SKILL', NULL, '["51-1BS4KC2QWH"]', 'LLM_GEN', 'SK032399', 2, 2, NULL),
  ('SK032530', '供应商与外购技术评估', '["外购评估"]', 'SKILL', NULL, '["51-1BS4KC2QWH"]', 'LLM_GEN', 'SK032399', 2, 2, NULL),
  ('SK032531', '并购技术整合', '["技术整合"]', 'SKILL', NULL, '["51-1BS4KC2QWH"]', 'LLM_GEN', 'SK032399', 2, 2, NULL),
  ('SK032532', '多团队协同研发机制', '["协同机制"]', 'SKILL', NULL, '["51-1BS4KC2QWH"]', 'LLM_GEN', 'SK032399', 2, 2, NULL),
  ('SK032533', '行业合规应对策略', '["合规应对策略"]', 'SKILL', NULL, '["51-1BS4KC2QWH"]', 'LLM_GEN', 'SK032399', 2, 2, NULL),
  ('SK032534', '技术债清理规划', '["技术债规划"]', 'SKILL', NULL, '["51-1BS4KC2QWH"]', 'LLM_GEN', 'SK032399', 2, 2, NULL),
  ('SK032535', '研发效能度量体系', '["效能度量体系"]', 'SKILL', NULL, '["51-1BS4KC2QWH"]', 'LLM_GEN', 'SK032399', 2, 2, NULL),
  ('EXP032536', '有百人级或事业部技术管理经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["管理过百人级或事业部研发","有组织建设案例"]}', '["51-1BS4KC2QWH"]', 'LLM_GEN', 'SK032399', 2, 2, NULL),
  ('SK032537', '跨区域研发协同', '["跨区域协同"]', 'SKILL', NULL, '["51-1BS4KC2QWH"]', 'LLM_GEN', 'SK032399', 2, 2, NULL));
COMMIT;
-- [REVIEW] SK032522 技术战略与路线图规划 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032523 研发组织设计与编制规划 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032524 架构治理与技术委员会 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032525 研发预算与投入产出管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032526 核心人才引进与保留 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032527 技术品牌与对外分享 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032528 知识产权与专利布局 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032529 安全合规与数据合规管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032530 供应商与外购技术评估 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032531 并购技术整合 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032532 多团队协同研发机制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032533 行业合规应对策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032534 技术债清理规划 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032535 研发效能度量体系 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP032536 有百人级或事业部技术管理经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032537 跨区域研发协同 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-004 计算机软件 × 职位 CTO（职位码: FJ-28V2K88R0N）| 2026-11-29 | 编码区间 SK032538~EXP032553 | 来源清单 - | 覆盖: 新建16词复用4词，公司级技术决策与生态 | 缺口: 上市公司治理留专岗
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK032538', '公司级技术愿景与战略', '["技术愿景"]', 'SKILL', NULL, '["FJ-28V2K88R0N"]', 'LLM_GEN', 'SK032399', 2, 2, NULL),
  ('SK032539', '产品技术融合决策', '["产品技术融合"]', 'SKILL', NULL, '["FJ-28V2K88R0N"]', 'LLM_GEN', 'SK032399', 2, 2, NULL),
  ('SK032540', '融资技术尽调支持', '["技术尽调"]', 'SKILL', NULL, '["FJ-28V2K88R0N"]', 'LLM_GEN', 'SK032399', 2, 2, NULL),
  ('SK032541', '技术合伙人级对外合作', '["对外技术合作"]', 'SKILL', NULL, '["FJ-28V2K88R0N"]', 'LLM_GEN', 'SK032399', 2, 2, NULL),
  ('SK032542', '创新技术引入与预研投入', '["预研投入"]', 'SKILL', NULL, '["FJ-28V2K88R0N"]', 'LLM_GEN', 'SK032399', 2, 2, NULL),
  ('SK032543', '核心系统稳定性问责与治理', '["稳定性治理"]', 'SKILL', NULL, '["FJ-28V2K88R0N"]', 'LLM_GEN', 'SK032399', 2, 2, NULL),
  ('SK032544', '数据资产与AI战略', '["AI战略"]', 'SKILL', NULL, '["FJ-28V2K88R0N"]', 'LLM_GEN', 'SK032399', 2, 2, NULL),
  ('SK032545', '高管层技术沟通与汇报', '["高层汇报"]', 'SKILL', NULL, '["FJ-28V2K88R0N"]', 'LLM_GEN', 'SK032399', 2, 2, NULL),
  ('SK032546', '董事会技术汇报', '["董事会汇报"]', 'SKILL', NULL, '["FJ-28V2K88R0N"]', 'LLM_GEN', 'SK032399', 2, 2, NULL),
  ('SK032547', '技术生态合作布局', '["生态合作布局"]', 'SKILL', NULL, '["FJ-28V2K88R0N"]', 'LLM_GEN', 'SK032399', 2, 2, NULL),
  ('SK032548', '安全事件危机处置', '["危机处置"]', 'SKILL', NULL, '["FJ-28V2K88R0N"]', 'LLM_GEN', 'SK032399', 2, 2, NULL),
  ('SK032549', '组织级OKR与执行跟踪', '["OKR跟踪"]', 'SKILL', NULL, '["FJ-28V2K88R0N"]', 'LLM_GEN', 'SK032399', 2, 2, NULL),
  ('SK032550', '技术布道与行业发声', '["行业发声"]', 'SKILL', NULL, '["FJ-28V2K88R0N"]', 'LLM_GEN', 'SK032399', 2, 2, NULL),
  ('SK032551', '行业趋势与赛道判断', '["赛道判断"]', 'SKILL', NULL, '["FJ-28V2K88R0N"]', 'LLM_GEN', 'SK032399', 2, 2, NULL),
  ('SK032552', '技术文化与方法论建设', '["技术文化"]', 'SKILL', NULL, '["FJ-28V2K88R0N"]', 'LLM_GEN', 'SK032399', 2, 2, NULL),
  ('EXP032553', '有公司级技术决策与团队扩展经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["有公司级技术决策经历","经历过团队规模化扩张"]}', '["FJ-28V2K88R0N"]', 'LLM_GEN', 'SK032399', 2, 2, NULL));
COMMIT;
-- [REVIEW] SK032538 公司级技术愿景与战略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032539 产品技术融合决策 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032540 融资技术尽调支持 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032541 技术合伙人级对外合作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032542 创新技术引入与预研投入 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032543 核心系统稳定性问责与治理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032544 数据资产与AI战略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032545 高管层技术沟通与汇报 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032546 董事会技术汇报 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032547 技术生态合作布局 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032548 安全事件危机处置 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032549 组织级OKR与执行跟踪 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032550 技术布道与行业发声 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032551 行业趋势与赛道判断 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032552 技术文化与方法论建设 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP032553 有公司级技术决策与团队扩展经验 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-004 计算机软件 × 修正批次（补足被外科移除行后的职位关联至20行）| 2026-11-29 | 编码区间 SK032990~SK032992 | 来源清单 - | 覆盖: 追加修正3词 | 缺口: 无
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK032990', '算法效果看板维护', '["效果看板"]', 'SKILL', NULL, '["LI-ECBDJSEUX"]', 'LLM_GEN', 'SK032001', 2, 2, NULL);
COMMIT;
-- [REVIEW] SK032990 算法效果看板维护 | LLM_GEN 待人工补充来源
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK032991', '算法服务降级预案', '["降级预案"]', 'SKILL', NULL, '["LI-ECBDJSEUX"]', 'LLM_GEN', 'SK032001', 2, 2, NULL);
COMMIT;
-- [REVIEW] SK032991 算法服务降级预案 | LLM_GEN 待人工补充来源
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK032992', '应用崩溃率专项治理', '["崩溃率治理"]', 'SKILL', NULL, '["NK-22OV377C85"]', 'LLM_GEN', 'SK032001', 2, 2, NULL);
COMMIT;
-- [REVIEW] SK032992 应用崩溃率专项治理 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-004 计算机软件 × 修正批次（补足关联移除后职位至20行）| 2026-11-29 | 编码区间 SK044988~SK044999 | 来源清单 - | 覆盖: 追加修正12词 | 缺口: 无
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK044999', '自动化用例健康度巡检', '[]', 'SKILL', NULL, '["51-22WTQUHWRW"]', 'LLM_GEN', 'SK032001', 2, 2, NULL),
  ('SK044998', '业务规则核对清单执行', '[]', 'SKILL', NULL, '["51-5DTSZ9PIF"]', 'LLM_GEN', 'SK032001', 2, 2, NULL),
  ('SK044997', '数据口径变更通知机制', '[]', 'SKILL', NULL, '["51-EFFTP1NLQ"]', 'LLM_GEN', 'SK032001', 2, 2, NULL),
  ('SK044996', '架构决策记录管理', '[]', 'SKILL', NULL, '["51-M9BMN9CI5"]', 'LLM_GEN', 'SK032001', 2, 2, NULL),
  ('SK044995', '语料授权与合规审查', '[]', 'SKILL', NULL, '["FJ-1JS00JJ6Z0"]', 'LLM_GEN', 'SK032001', 2, 2, NULL),
  ('SK044994', '搜索无结果率监控', '[]', 'SKILL', NULL, '["FJ-1O1SC0V8PV"]', 'LLM_GEN', 'SK032001', 2, 2, NULL),
  ('SK044993', '热门查询运营', '[]', 'SKILL', NULL, '["FJ-1O1SC0V8PV"]', 'LLM_GEN', 'SK032001', 2, 2, NULL),
  ('SK044992', '二线问题知识沉淀', '[]', 'SKILL', NULL, '["LI-19TJILTM13"]', 'LLM_GEN', 'SK032001', 2, 2, NULL),
  ('SK044991', '测试风险清单维护', '[]', 'SKILL', NULL, '["LI-1X44GVCR9F"]', 'LLM_GEN', 'SK032001', 2, 2, NULL),
  ('SK044990', '缺陷分布统计分析', '[]', 'SKILL', NULL, '["LI-1X44GVCR9F"]', 'LLM_GEN', 'SK032001', 2, 2, NULL),
  ('SK044989', '用例复用率统计', '[]', 'SKILL', NULL, '["LI-1X44GVCR9F"]', 'LLM_GEN', 'SK032001', 2, 2, NULL),
  ('SK044988', '测试资产版本管理', '[]', 'SKILL', NULL, '["LI-1X44GVCR9F"]', 'LLM_GEN', 'SK032001', 2, 2, NULL));
COMMIT;
-- [REVIEW] SK044999 自动化用例健康度巡检 | LLM_GEN 待人工补充来源
-- [REVIEW] SK044998 业务规则核对清单执行 | LLM_GEN 待人工补充来源
-- [REVIEW] SK044997 数据口径变更通知机制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK044996 架构决策记录管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK044995 语料授权与合规审查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK044994 搜索无结果率监控 | LLM_GEN 待人工补充来源
-- [REVIEW] SK044993 热门查询运营 | LLM_GEN 待人工补充来源
-- [REVIEW] SK044992 二线问题知识沉淀 | LLM_GEN 待人工补充来源
-- [REVIEW] SK044991 测试风险清单维护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK044990 缺陷分布统计分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK044989 用例复用率统计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK044988 测试资产版本管理 | LLM_GEN 待人工补充来源
