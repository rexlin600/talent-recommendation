-- kb_skill 技能词表批量数据，由词表构建 Agent 追加
SET NAMES utf8mb4;
-- =============================================================
-- 行业 BOSS-004 计算机软件 技能树 | 2026-11-29 | 新架构 Agent N2 按职位驱动抽取
-- 结构：抽取单元=04具体职位，每职位独立批次；job_families_json=04职位码数组；跨职位共享概念共用 SK 码
-- =============================================================
-- BATCH: 行业 BOSS-004 计算机软件 × 职位 前端开发工程师（职位码: JC-C70WY30AC）| 2026-11-29 | 编码区间 SK032001~SK032004 | 来源清单 [970000005] 计算机程序设计员国家职业技能标准（2022年版） | 人力资源社会保障部办公厅 工业和信息化部办公厅 | https://www.softline.org.cn/Attachment/Files?p=2022/10/28/0e247094-23fc-429b-a00b-87228a018892.pdf | 覆盖: 新建23词复用2词，页面开发与前端工程化 | 缺口: 客户端原生与3D方向留专岗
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
  ('SK032002', '小程序开发', '["轻应用开发","小程序"]', 'SKILL', NULL, '["JC-C70WY30AC"]', 'LLM_GEN', 'SK032001', 2, 2, NULL),
  ('SK032009', '浏览器开发者工具使用', '["页面调试工具"]', 'TOOL', NULL, '["JC-C70WY30AC"]', 'LLM_GEN', 'SK032001', 2, 2, NULL),
  ('SK032010', 'TypeScript类型开发', '["类型系统开发"]', 'SKILL', NULL, '["JC-C70WY30AC"]', 'LLM_GEN', 'SK032001', 2, 2, NULL),
  ('SK032011', '跨端方案开发', '["混合开发","跨端框架"]', 'SKILL', NULL, '["JC-C70WY30AC"]', 'LLM_GEN', 'SK032001', 2, 2, NULL),
  ('SK032012', '埋点接入与前端监控', '["前端埋点","监控接入"]', 'SKILL', NULL, '["JC-C70WY30AC"]', 'LLM_GEN', 'SK032001', 2, 2, NULL),
  ('SK032013', '组件库建设与维护', '["公共组件","组件库"]', 'SKILL', NULL, '["JC-C70WY30AC"]', 'LLM_GEN', 'SK032001', 2, 2, NULL),
  ('SK032014', 'UI还原度核对', '["视觉还原","设计稿核对"]', 'SKILL', NULL, '["JC-C70WY30AC"]', 'LLM_GEN', 'SK032001', 2, 2, NULL),
  ('SK032015', '状态管理与数据流设计', '["状态管理","数据流"]', 'SKILL', NULL, '["JC-C70WY30AC"]', 'LLM_GEN', 'SK032001', 2, 2, NULL),
  ('SK032016', '前端安全防护(XSS-CSRF)', '["前端安全","注入防护"]', 'SKILL', NULL, '["JC-C70WY30AC"]', 'LLM_GEN', 'SK032001', 2, 2, NULL),
  ('SK032003', '软件开发工程', '[]', 'SKILL', NULL, '["JC-C70WY30AC"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK032018', 'Git版本管理', '["代码版本管理","分支管理"]', 'TOOL', NULL, '["JC-C70WY30AC"]', 'LLM_GEN', 'SK032003', 2, 2, NULL),
  ('SK032019', '单元测试编写', '["单测编写"]', 'SKILL', NULL, '["JC-C70WY30AC"]', 'LLM_GEN', 'SK032003', 2, 2, NULL),
  ('SK032020', '需求分析与技术方案设计', '["技术方案设计"]', 'SKILL', NULL, '["JC-C70WY30AC"]', 'LLM_GEN', 'SK032003', 2, 2, NULL),
  ('SK032004', '敏捷开发协作', '["迭代协作","站会协作"]', 'SKILL', NULL, '["JC-C70WY30AC"]', 'LLM_GEN', 'SK032003', 2, 2, NULL),
  ('SK032021', '有前端项目从开发到上线完整经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["独立完成页面模块开发与上线","有性能优化前后对比案例"]}', '["JC-C70WY30AC"]', 'LLM_GEN', 'SK032003', 2, 2, NULL));
COMMIT;
-- [REVIEW] SK032001 前端与客户端技术 | 结构根节点 LLM_GEN 待人工补充来源
-- [REVIEW] SK032005 前端框架应用 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032006 浏览器兼容与适配调试 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032007 前端工程化与打包构建 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032008 接口联调与数据对接 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032002 小程序开发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032009 浏览器开发者工具使用 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032010 TypeScript类型开发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032011 跨端方案开发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032012 埋点接入与前端监控 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032013 组件库建设与维护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032014 UI还原度核对 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032015 状态管理与数据流设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032016 前端安全防护(XSS-CSRF) | LLM_GEN 待人工补充来源
-- [REVIEW] SK032003 软件开发工程 | 结构根节点 LLM_GEN 待人工补充来源
-- [REVIEW] SK032018 Git版本管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032019 单元测试编写 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032020 需求分析与技术方案设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032004 敏捷开发协作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032021 有前端项目从开发到上线完整经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-004 计算机软件 × 职位 后端开发工程师（职位码: JC-19OYZUX68L）| 2026-11-29 | 编码区间 SK032005~SK032005 | 来源清单 [970000005] 计算机程序设计员国家职业技能标准（2022年版） | 人力资源社会保障部办公厅 工业和信息化部办公厅 | https://www.softline.org.cn/Attachment/Files?p=2022/10/28/0e247094-23fc-429b-a00b-87228a018892.pdf | 覆盖: 新建20词复用3词，服务端业务与高并发 | 缺口: 特定语言深度留语言专岗
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK032005', '服务端与数据库技术', '[]', 'SKILL', NULL, '["JC-19OYZUX68L"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK032023', '服务端业务逻辑开发', '["后端开发","业务逻辑实现"]', 'SKILL', NULL, '["JC-19OYZUX68L"]', 'STANDARD', 'SK032005', 2, 2, '[970000005]'),
  ('SK032024', 'RESTful接口设计', '["API设计","REST接口"]', 'SKILL', NULL, '["JC-19OYZUX68L"]', 'LLM_GEN', 'SK032005', 2, 2, NULL),
  ('SK032025', '数据库建模与SQL优化', '["数据库设计","慢查询优化"]', 'SKILL', NULL, '["JC-19OYZUX68L"]', 'LLM_GEN', 'SK032005', 2, 2, NULL),
  ('SK032026', '缓存设计与使用', '["缓存架构","缓存穿透处理"]', 'SKILL', NULL, '["JC-19OYZUX68L"]', 'LLM_GEN', 'SK032005', 2, 2, NULL),
  ('SK032027', '消息队列与异步处理', '["异步任务","消息队列"]', 'SKILL', NULL, '["JC-19OYZUX68L"]', 'LLM_GEN', 'SK032005', 2, 2, NULL),
  ('SK032028', '分布式服务与微服务治理', '["微服务","服务治理"]', 'SKILL', NULL, '["JC-19OYZUX68L"]', 'LLM_GEN', 'SK032005', 2, 2, NULL),
  ('SK032029', '高并发与限流设计', '["限流降级","高并发处理"]', 'SKILL', NULL, '["JC-19OYZUX68L"]', 'LLM_GEN', 'SK032005', 2, 2, NULL),
  ('SK032030', '事务与数据一致性保障', '["事务控制","一致性保障"]', 'SKILL', NULL, '["JC-19OYZUX68L"]', 'LLM_GEN', 'SK032005', 2, 2, NULL),
  ('SK032031', '权限与认证体系开发', '["鉴权","权限控制"]', 'SKILL', NULL, '["JC-19OYZUX68L"]', 'LLM_GEN', 'SK032005', 2, 2, NULL),
  ('SK032032', '定时任务与调度开发', '["调度任务"]', 'SKILL', NULL, '["JC-19OYZUX68L"]', 'LLM_GEN', 'SK032005', 2, 2, NULL),
  ('SK032033', '服务压测与容量评估', '["压测评估","容量评估"]', 'SKILL', NULL, '["JC-19OYZUX68L"]', 'LLM_GEN', 'SK032005', 2, 2, NULL),
  ('SK032034', '中间件使用与调优', '["中间件调优"]', 'SKILL', NULL, '["JC-19OYZUX68L"]', 'LLM_GEN', 'SK032005', 2, 2, NULL),
  ('SK032035', '数据库连接池与ORM使用', '["ORM使用","连接池配置"]', 'SKILL', NULL, '["JC-19OYZUX68L"]', 'LLM_GEN', 'SK032005', 2, 2, NULL),
  ('SK032036', '性能优化', '["性能调优"]', 'SKILL', NULL, '["JC-19OYZUX68L"]', 'LLM_GEN', 'SK032003', 2, 2, NULL),
  ('SK032037', '日志排查与故障定位', '["日志分析","故障排查"]', 'SKILL', NULL, '["JC-19OYZUX68L"]', 'LLM_GEN', 'SK032003', 2, 2, NULL),
  ('TOL032038', 'SQL编写与优化', '["SQL开发"]', 'TOOL', NULL, '["JC-19OYZUX68L"]', 'LLM_GEN', 'SK032003', 2, 2, NULL),
  ('TOL032039', 'Linux常用操作', '["Linux命令","Shell基础"]', 'TOOL', NULL, '["JC-19OYZUX68L"]', 'LLM_GEN', 'SK032003', 2, 2, NULL),
  ('SK032040', '接口设计与开发', '["接口开发"]', 'SKILL', NULL, '["JC-19OYZUX68L"]', 'LLM_GEN', 'SK032003', 2, 2, NULL),
  ('EXP032041', '有高并发服务端模块独立开发经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["独立负责过高并发模块","有线上故障处置案例"]}', '["JC-19OYZUX68L"]', 'LLM_GEN', 'SK032005', 2, 2, NULL));
COMMIT;
-- [REVIEW] SK032005 服务端与数据库技术 | 结构根节点 LLM_GEN 待人工补充来源
-- [REVIEW] SK032024 RESTful接口设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032025 数据库建模与SQL优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032026 缓存设计与使用 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032027 消息队列与异步处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032028 分布式服务与微服务治理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032029 高并发与限流设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032030 事务与数据一致性保障 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032031 权限与认证体系开发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032032 定时任务与调度开发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032033 服务压测与容量评估 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032034 中间件使用与调优 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032035 数据库连接池与ORM使用 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032036 性能优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032037 日志排查与故障定位 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL032038 SQL编写与优化 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL032039 Linux常用操作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032040 接口设计与开发 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP032041 有高并发服务端模块独立开发经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-004 计算机软件 × 职位 全栈工程师（职位码: JC-14SO5YRG5E）| 2026-11-29 | 编码区间 SK032006~SK032006 | 来源清单 - | 覆盖: 新建7词复用14词，前后端一体化与部署 | 缺口: 大型分布式深度留架构批次
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK032042', '前后端一体化开发', '["全栈开发","端到端实现"]', 'SKILL', NULL, '["JC-14SO5YRG5E"]', 'LLM_GEN', 'SK032003', 2, 2, NULL),
  ('SK032043', '小型项目技术选型', '["技术选型"]', 'SKILL', NULL, '["JC-14SO5YRG5E"]', 'LLM_GEN', 'SK032003', 2, 2, NULL),
  ('SK032044', 'Nginx与反向代理配置', '["反向代理","网关配置"]', 'SKILL', NULL, '["JC-14SO5YRG5E"]', 'LLM_GEN', 'SK032005', 2, 2, NULL),
  ('SK032006', '运维与基础设施', '[]', 'SKILL', NULL, '["JC-14SO5YRG5E"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('TOL032046', '容器化部署工具', '["容器编排","镜像管理"]', 'TOOL', NULL, '["51-LP8H8AWAR"]', 'LLM_GEN', 'SK032006', 2, 2, NULL),
  ('TOL032047', 'CI-CD流水线工具', '["持续集成","流水线"]', 'TOOL', NULL, '["51-I3WMVI9VH"]', 'LLM_GEN', 'SK032006', 2, 2, NULL),
  ('EXP032048', '有独立交付全栈功能模块经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["独立交付过前后端完整功能","含部署与上线环节"]}', '["JC-14SO5YRG5E"]', 'LLM_GEN', 'SK032003', 2, 2, NULL));
COMMIT;
-- [REVIEW] SK032042 前后端一体化开发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032043 小型项目技术选型 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032044 Nginx与反向代理配置 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032006 运维与基础设施 | 结构根节点 LLM_GEN 待人工补充来源
-- [REVIEW] TOL032046 容器化部署工具 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL032047 CI-CD流水线工具 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP032048 有独立交付全栈功能模块经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-004 计算机软件 × 职位 Java开发工程师（职位码: JC-Q66K0A9IR）| 2026-11-29 | 编码区间 无新建（全量复用） | 来源清单 [970000005] 计算机程序设计员国家职业技能标准（2022年版） | 人力资源社会保障部办公厅 工业和信息化部办公厅 | https://www.softline.org.cn/Attachment/Files?p=2022/10/28/0e247094-23fc-429b-a00b-87228a018892.pdf | 覆盖: 新建9词复用12词，Java技术栈与JVM调优 | 缺口: 大数据组件留数据批次
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK032049', 'Java语言与JVM调优', '["JVM调优","Java开发"]', 'SKILL', NULL, '["JC-Q66K0A9IR"]', 'LLM_GEN', 'SK032005', 2, 2, NULL),
  ('SK032050', 'Spring框架开发', '["主流Java框架","依赖注入"]', 'SKILL', NULL, '["JC-Q66K0A9IR"]', 'LLM_GEN', 'SK032005', 2, 2, NULL),
  ('SK032051', '多线程与并发编程', '["并发编程","线程池"]', 'SKILL', NULL, '["JC-Q66K0A9IR"]', 'STANDARD', 'SK032005', 2, 2, '[970000005]'),
  ('SK032052', '集合框架与数据结构应用', '["集合框架应用"]', 'SKILL', NULL, '["JC-Q66K0A9IR"]', 'LLM_GEN', 'SK032005', 2, 2, NULL),
  ('SK032053', 'MyBatis与ORM映射', '["ORM映射"]', 'SKILL', NULL, '["JC-Q66K0A9IR"]', 'LLM_GEN', 'SK032005', 2, 2, NULL),
  ('SK032054', '微服务框架开发', '["微服务框架","注册中心"]', 'SKILL', NULL, '["JC-Q66K0A9IR"]', 'LLM_GEN', 'SK032005', 2, 2, NULL),
  ('SK032055', 'JVM内存模型与GC分析', '["GC分析","内存模型"]', 'SKILL', NULL, '["JC-Q66K0A9IR"]', 'LLM_GEN', 'SK032005', 2, 2, NULL),
  ('TOL032056', '依赖管理与构建工具', '["Maven构建","依赖管理"]', 'TOOL', NULL, '["JC-Q66K0A9IR"]', 'LLM_GEN', 'SK032005', 2, 2, NULL),
  ('EXP032057', '有Java后端模块独立开发与调优经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["独立负责Java模块开发","有JVM或SQL调优案例"]}', '["JC-Q66K0A9IR"]', 'LLM_GEN', 'SK032005', 2, 2, NULL));
COMMIT;
-- [REVIEW] SK032049 Java语言与JVM调优 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032050 Spring框架开发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032052 集合框架与数据结构应用 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032053 MyBatis与ORM映射 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032054 微服务框架开发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032055 JVM内存模型与GC分析 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL032056 依赖管理与构建工具 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP032057 有Java后端模块独立开发与调优经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-004 计算机软件 × 职位 Golang（职位码: FJ-MRVUBSQMV）| 2026-11-29 | 编码区间 无新建（全量复用） | 来源清单 - | 覆盖: 新建11词复用9词，Go高并发服务与云原生 | 缺口: 底层内核贡献留专岗
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK032058', 'Go语言并发编程', '["协程并发","channel通信"]', 'SKILL', NULL, '["FJ-MRVUBSQMV"]', 'LLM_GEN', 'SK032005', 2, 2, NULL),
  ('SK032059', 'Go微服务与RPC开发', '["远程调用开发","微服务"]', 'SKILL', NULL, '["FJ-MRVUBSQMV"]', 'LLM_GEN', 'SK032005', 2, 2, NULL),
  ('SK032060', 'Go性能剖析与调优', '["性能剖析"]', 'SKILL', NULL, '["FJ-MRVUBSQMV"]', 'LLM_GEN', 'SK032005', 2, 2, NULL),
  ('SK032061', '内存管理与垃圾回收调优', '["内存调优"]', 'SKILL', NULL, '["FJ-MRVUBSQMV"]', 'LLM_GEN', 'SK032005', 2, 2, NULL),
  ('SK032062', '高并发网络编程', '["网络编程","长连接服务"]', 'SKILL', NULL, '["FJ-MRVUBSQMV"]', 'LLM_GEN', 'SK032005', 2, 2, NULL),
  ('SK032063', '云原生后端服务开发', '["云原生开发"]', 'SKILL', NULL, '["FJ-MRVUBSQMV"]', 'LLM_GEN', 'SK032005', 2, 2, NULL),
  ('SK032064', '协程池与资源复用设计', '["协程池设计"]', 'SKILL', NULL, '["FJ-MRVUBSQMV"]', 'LLM_GEN', 'SK032005', 2, 2, NULL),
  ('SK032065', '服务网关与负载均衡', '["负载均衡","网关路由"]', 'SKILL', NULL, '["FJ-MRVUBSQMV"]', 'LLM_GEN', 'SK032005', 2, 2, NULL),
  ('SK032066', '性能基准测试编写', '["基准测试"]', 'SKILL', NULL, '["FJ-MRVUBSQMV"]', 'LLM_GEN', 'SK032005', 2, 2, NULL),
  ('SK032067', '跨平台编译与交付', '["交叉编译"]', 'SKILL', NULL, '["FJ-MRVUBSQMV"]', 'LLM_GEN', 'SK032005', 2, 2, NULL),
  ('EXP032068', '有Go高并发服务开发上线经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["独立开发Go服务并上线","有内存或性能调优案例"]}', '["FJ-MRVUBSQMV"]', 'LLM_GEN', 'SK032005', 2, 2, NULL));
COMMIT;
-- [REVIEW] SK032058 Go语言并发编程 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032059 Go微服务与RPC开发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032060 Go性能剖析与调优 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032061 内存管理与垃圾回收调优 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032062 高并发网络编程 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032063 云原生后端服务开发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032064 协程池与资源复用设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032065 服务网关与负载均衡 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032066 性能基准测试编写 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032067 跨平台编译与交付 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP032068 有Go高并发服务开发上线经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-004 计算机软件 × 职位 Android工程师（职位码: ZT-8WVNK9XC）| 2026-11-29 | 编码区间 无新建（全量复用） | 来源清单 - | 覆盖: 新建15词复用5词，安卓应用开发与性能 | 缺口: 系统级ROM定制留专岗
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK032069', 'Android应用开发', '["安卓开发"]', 'SKILL', NULL, '["ZT-8WVNK9XC"]', 'LLM_GEN', 'SK032001', 2, 2, NULL),
  ('SK032070', 'Android四大组件与生命周期', '["组件生命周期"]', 'SKILL', NULL, '["ZT-8WVNK9XC"]', 'LLM_GEN', 'SK032001', 2, 2, NULL),
  ('SK032071', 'UI适配与Material设计实现', '["UI适配"]', 'SKILL', NULL, '["ZT-8WVNK9XC"]', 'LLM_GEN', 'SK032001', 2, 2, NULL),
  ('SK032072', 'Android性能优化', '["内存优化","卡顿优化"]', 'SKILL', NULL, '["ZT-8WVNK9XC"]', 'LLM_GEN', 'SK032001', 2, 2, NULL),
  ('SK032073', '网络请求与数据缓存', '["网络库封装"]', 'SKILL', NULL, '["ZT-8WVNK9XC"]', 'LLM_GEN', 'SK032001', 2, 2, NULL),
  ('SK032074', '应用打包与签名发布', '["打包签名","应用上架"]', 'SKILL', NULL, '["ZT-8WVNK9XC"]', 'LLM_GEN', 'SK032001', 2, 2, NULL),
  ('SK032075', '兼容性适配与机型调试', '["机型适配"]', 'SKILL', NULL, '["ZT-8WVNK9XC"]', 'LLM_GEN', 'SK032001', 2, 2, NULL),
  ('SK032076', 'Android音视频与相机调用', '["音视频调用"]', 'SKILL', NULL, '["ZT-8WVNK9XC"]', 'LLM_GEN', 'SK032001', 2, 2, NULL),
  ('SK032077', '推送与后台任务开发', '["推送开发"]', 'SKILL', NULL, '["ZT-8WVNK9XC"]', 'LLM_GEN', 'SK032001', 2, 2, NULL),
  ('SK032078', '崩溃收集与ANR分析', '["崩溃分析","ANR分析"]', 'SKILL', NULL, '["ZT-8WVNK9XC"]', 'LLM_GEN', 'SK032001', 2, 2, NULL),
  ('SK032079', 'Java-Kotlin混合开发', '["Kotlin开发"]', 'SKILL', NULL, '["ZT-8WVNK9XC"]', 'LLM_GEN', 'SK032001', 2, 2, NULL),
  ('SK032080', '热修复与动态化方案', '["热修复"]', 'SKILL', NULL, '["ZT-8WVNK9XC"]', 'LLM_GEN', 'SK032001', 2, 2, NULL),
  ('SK032081', '应用权限与隐私合规适配', '["隐私合规适配"]', 'SKILL', NULL, '["ZT-8WVNK9XC"]', 'LLM_GEN', 'SK032001', 2, 2, NULL),
  ('SK032082', '本地存储与数据库应用', '["本地存储","移动数据库"]', 'SKILL', NULL, '["ZT-8WVNK9XC"]', 'LLM_GEN', 'SK032001', 2, 2, NULL),
  ('EXP032083', '有Android应用独立开发与上架经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["独立开发安卓应用并上架","有性能优化案例"]}', '["ZT-8WVNK9XC"]', 'LLM_GEN', 'SK032001', 2, 2, NULL));
COMMIT;
-- [REVIEW] SK032069 Android应用开发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032070 Android四大组件与生命周期 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032071 UI适配与Material设计实现 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032072 Android性能优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032073 网络请求与数据缓存 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032074 应用打包与签名发布 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032075 兼容性适配与机型调试 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032076 Android音视频与相机调用 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032077 推送与后台任务开发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032078 崩溃收集与ANR分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032079 Java-Kotlin混合开发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032080 热修复与动态化方案 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032081 应用权限与隐私合规适配 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032082 本地存储与数据库应用 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP032083 有Android应用独立开发与上架经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-004 计算机软件 × 职位 iOS开发（职位码: NK-22OV377C85）| 2026-11-29 | 编码区间 无新建（全量复用） | 来源清单 - | 覆盖: 新建14词复用6词，苹果端开发与上架 | 缺口: macOS与/watchOS留专岗
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK032084', 'iOS应用开发', '["苹果端开发"]', 'SKILL', NULL, '["NK-22OV377C85"]', 'LLM_GEN', 'SK032001', 2, 2, NULL),
  ('SK032085', 'SwiftUI与界面搭建', '["界面搭建","自动布局"]', 'SKILL', NULL, '["NK-22OV377C85"]', 'LLM_GEN', 'SK032001', 2, 2, NULL),
  ('SK032086', '内存管理与ARC机制', '["ARC内存管理"]', 'SKILL', NULL, '["NK-22OV377C85"]', 'LLM_GEN', 'SK032001', 2, 2, NULL),
  ('SK032087', 'App Store发布与审核应对', '["应用上架","审核应对"]', 'SKILL', NULL, '["NK-22OV377C85"]', 'LLM_GEN', 'SK032001', 2, 2, NULL),
  ('SK032088', 'iOS性能与电量优化', '["电量优化"]', 'SKILL', NULL, '["NK-22OV377C85"]', 'LLM_GEN', 'SK032001', 2, 2, NULL),
  ('SK032089', 'iOS推送与后台刷新', '["消息推送","后台刷新"]', 'SKILL', NULL, '["NK-22OV377C85"]', 'LLM_GEN', 'SK032001', 2, 2, NULL),
  ('SK032090', '混合开发与WebView桥接', '["WebView桥接","混合开发"]', 'SKILL', NULL, '["NK-22OV377C85"]', 'LLM_GEN', 'SK032001', 2, 2, NULL),
  ('SK032091', '证书与签名管理', '["证书签名管理"]', 'SKILL', NULL, '["NK-22OV377C85"]', 'LLM_GEN', 'SK032001', 2, 2, NULL),
  ('SK032092', '崩溃与卡顿监控分析', '["崩溃监控"]', 'SKILL', NULL, '["NK-22OV377C85"]', 'LLM_GEN', 'SK032001', 2, 2, NULL),
  ('SK032093', 'Objective-C与Swift混编', '["Swift混编"]', 'SKILL', NULL, '["NK-22OV377C85"]', 'LLM_GEN', 'SK032001', 2, 2, NULL),
  ('SK032094', '数据持久化与沙箱管理', '["持久化存储"]', 'SKILL', NULL, '["NK-22OV377C85"]', 'LLM_GEN', 'SK032001', 2, 2, NULL),
  ('SK032095', '多线程与GCD应用', '["GCD多线程"]', 'SKILL', NULL, '["NK-22OV377C85"]', 'LLM_GEN', 'SK032001', 2, 2, NULL),
  ('SK032096', '应用内购与支付接入', '["内购接入"]', 'SKILL', NULL, '["NK-22OV377C85"]', 'LLM_GEN', 'SK032001', 2, 2, NULL),
  ('EXP032097', '有iOS应用独立开发与上架经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["独立开发iOS应用并过审上架","有崩溃率治理案例"]}', '["NK-22OV377C85"]', 'LLM_GEN', 'SK032001', 2, 2, NULL));
COMMIT;
-- [REVIEW] SK032084 iOS应用开发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032085 SwiftUI与界面搭建 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032086 内存管理与ARC机制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032087 App Store发布与审核应对 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032088 iOS性能与电量优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032089 iOS推送与后台刷新 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032090 混合开发与WebView桥接 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032091 证书与签名管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032092 崩溃与卡顿监控分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032093 Objective-C与Swift混编 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032094 数据持久化与沙箱管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032095 多线程与GCD应用 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032096 应用内购与支付接入 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP032097 有iOS应用独立开发与上架经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-004 计算机软件 × 职位 软件工程师（职位码: LI-1Q7HMDEV37）| 2026-11-29 | 编码区间 无新建（全量复用） | 来源清单 [970000005] 计算机程序设计员国家职业技能标准（2022年版） | 人力资源社会保障部办公厅 工业和信息化部办公厅 | https://www.softline.org.cn/Attachment/Files?p=2022/10/28/0e247094-23fc-429b-a00b-87228a018892.pdf | 覆盖: 新建13词复用8词，通用软件模块设计与交付 | 缺口: 特定技术栈深度留专岗
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK032098', '软件模块设计与编码', '["模块设计","编码实现"]', 'SKILL', NULL, '["LI-1Q7HMDEV37"]', 'STANDARD', 'SK032003', 2, 2, '[970000005]'),
  ('SK032099', '软件调试与问题修复', '["调试排错"]', 'SKILL', NULL, '["LI-1Q7HMDEV37"]', 'STANDARD', 'SK032003', 2, 2, '[970000005]'),
  ('SK032100', '面向对象设计与重构', '["面向对象设计","代码重构"]', 'SKILL', NULL, '["LI-1Q7HMDEV37"]', 'STANDARD', 'SK032003', 2, 2, '[970000005]'),
  ('SK032101', '软件工程规范执行', '["工程规范","过程规范"]', 'SKILL', NULL, '["LI-1Q7HMDEV37"]', 'STANDARD', 'SK032003', 2, 2, '[970000005]'),
  ('SK032102', '技术方案文档撰写', '["方案文档","设计文档"]', 'SKILL', NULL, '["51-LSPM8WURI"]', 'LLM_GEN', 'SK032003', 2, 2, NULL),
  ('SK032103', '数据结构与算法基础', '["数据结构","算法基础"]', 'SKILL', NULL, '["LI-ECBDJSEUX"]', 'LLM_GEN', 'SK032003', 2, 2, NULL),
  ('SK032104', '软件配置与构建管理', '["构建管理"]', 'SKILL', NULL, '["LI-1Q7HMDEV37"]', 'LLM_GEN', 'SK032003', 2, 2, NULL),
  ('SK032105', '缺陷修复与回归验证', '["缺陷修复","回归验证"]', 'SKILL', NULL, '["LI-1Q7HMDEV37"]', 'LLM_GEN', 'SK032003', 2, 2, NULL),
  ('SK032106', '技术调研与预研', '["技术预研"]', 'SKILL', NULL, '["LI-1Q7HMDEV37"]', 'LLM_GEN', 'SK032003', 2, 2, NULL),
  ('SK032107', '编码规范与静态检查', '["静态检查","编码规范"]', 'SKILL', NULL, '["LI-1Q7HMDEV37"]', 'LLM_GEN', 'SK032003', 2, 2, NULL),
  ('SK032108', '系统联调与集成', '["系统联调"]', 'SKILL', NULL, '["LI-1Q7HMDEV37"]', 'LLM_GEN', 'SK032003', 2, 2, NULL),
  ('SK032109', '版本发布与变更说明', '["发布说明","变更管理"]', 'SKILL', NULL, '["LI-1Q7HMDEV37"]', 'LLM_GEN', 'SK032003', 2, 2, NULL),
  ('EXP032110', '有软件功能模块设计与交付经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["独立完成模块设计到交付","有跨模块联调经历"]}', '["LI-1Q7HMDEV37"]', 'LLM_GEN', 'SK032003', 2, 2, NULL));
COMMIT;
-- [REVIEW] SK032102 技术方案文档撰写 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032103 数据结构与算法基础 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032104 软件配置与构建管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032105 缺陷修复与回归验证 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032106 技术调研与预研 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032107 编码规范与静态检查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032108 系统联调与集成 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032109 版本发布与变更说明 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP032110 有软件功能模块设计与交付经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-004 计算机软件 × 职位 嵌入式软件工程师（职位码: JC-2050Z9J8RB）| 2026-11-29 | 编码区间 SK032007~SK032008 | 来源清单 - | 覆盖: 新建18词复用4词，嵌入式固件与外设开发 | 缺口: 车规与安全认证留专岗
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK032007', '嵌入式与系统底层', '[]', 'SKILL', NULL, '["JC-2050Z9J8RB"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK032112', '嵌入式C语言开发', '["嵌入式C开发"]', 'SKILL', NULL, '["JC-2050Z9J8RB"]', 'LLM_GEN', 'SK032007', 2, 2, NULL),
  ('SK032113', '单片机与外设驱动开发', '["单片机开发","外设驱动"]', 'SKILL', NULL, '["JC-2050Z9J8RB"]', 'LLM_GEN', 'SK032007', 2, 2, NULL),
  ('SK032114', 'RTOS实时系统开发', '["实时操作系统"]', 'SKILL', NULL, '["JC-2050Z9J8RB"]', 'LLM_GEN', 'SK032007', 2, 2, NULL),
  ('SK032115', '串口与总线协议调试', '["串口调试","总线调试"]', 'SKILL', NULL, '["JC-2050Z9J8RB"]', 'LLM_GEN', 'SK032007', 2, 2, NULL),
  ('SK032116', '交叉编译与固件烧录', '["固件烧录"]', 'SKILL', NULL, '["JC-2050Z9J8RB"]', 'LLM_GEN', 'SK032007', 2, 2, NULL),
  ('SK032117', '低功耗设计优化', '["低功耗优化"]', 'SKILL', NULL, '["JC-2050Z9J8RB"]', 'LLM_GEN', 'SK032007', 2, 2, NULL),
  ('SK032118', 'Bootloader与系统移植', '["系统移植"]', 'SKILL', NULL, '["JC-2050Z9J8RB"]', 'LLM_GEN', 'SK032007', 2, 2, NULL),
  ('SK032119', '硬件原理图与数据手册阅读', '["原理图阅读"]', 'SKILL', NULL, '["JC-2050Z9J8RB"]', 'LLM_GEN', 'SK032007', 2, 2, NULL),
  ('TOL032120', '示波器与逻辑分析仪使用', '["示波器调试"]', 'TOOL', NULL, '["JC-2050Z9J8RB"]', 'LLM_GEN', 'SK032007', 2, 2, NULL),
  ('SK032121', '嵌入式内存与资源优化', '["内存资源优化"]', 'SKILL', NULL, '["JC-2050Z9J8RB"]', 'LLM_GEN', 'SK032007', 2, 2, NULL),
  ('SK032122', '工业通信协议开发', '["Modbus协议","自定义协议"]', 'SKILL', NULL, '["JC-2050Z9J8RB"]', 'LLM_GEN', 'SK032007', 2, 2, NULL),
  ('SK032123', '固件升级与OTA方案', '["OTA升级"]', 'SKILL', NULL, '["JC-2050Z9J8RB"]', 'LLM_GEN', 'SK032007', 2, 2, NULL),
  ('SK032124', '中断与定时器编程', '["中断编程"]', 'SKILL', NULL, '["JC-2050Z9J8RB"]', 'LLM_GEN', 'SK032007', 2, 2, NULL),
  ('SK032125', '传感器数据采集与校准', '["传感器采集"]', 'SKILL', NULL, '["JC-2050Z9J8RB"]', 'LLM_GEN', 'SK032007', 2, 2, NULL),
  ('SK032008', 'Linux驱动开发', '["内核驱动","字符设备驱动"]', 'SKILL', NULL, '["JC-2050Z9J8RB"]', 'LLM_GEN', 'SK032007', 2, 2, NULL),
  ('TOL032126', '调试器与仿真器使用', '["JTAG调试","仿真器"]', 'TOOL', NULL, '["JC-2050Z9J8RB"]', 'LLM_GEN', 'SK032007', 2, 2, NULL),
  ('EXP032127', '有嵌入式产品从开发到量产经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["参与过量产嵌入式产品","有量产问题攻关案例"]}', '["JC-2050Z9J8RB"]', 'LLM_GEN', 'SK032007', 2, 2, NULL));
COMMIT;
-- [REVIEW] SK032007 嵌入式与系统底层 | 结构根节点 LLM_GEN 待人工补充来源
-- [REVIEW] SK032112 嵌入式C语言开发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032113 单片机与外设驱动开发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032114 RTOS实时系统开发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032115 串口与总线协议调试 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032116 交叉编译与固件烧录 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032117 低功耗设计优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032118 Bootloader与系统移植 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032119 硬件原理图与数据手册阅读 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL032120 示波器与逻辑分析仪使用 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032121 嵌入式内存与资源优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032122 工业通信协议开发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032123 固件升级与OTA方案 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032124 中断与定时器编程 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032125 传感器数据采集与校准 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032008 Linux驱动开发 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL032126 调试器与仿真器使用 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP032127 有嵌入式产品从开发到量产经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-004 计算机软件 × 职位 驱动工程师（职位码: HB-9W2QQ2BY5）| 2026-11-29 | 编码区间 无新建（全量复用） | 来源清单 - | 覆盖: 新建12词复用9词，内核驱动与板级支持 | 缺口: GPU等复杂外设留专岗
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK032128', '字符块与网络驱动框架', '["驱动框架"]', 'SKILL', NULL, '["HB-9W2QQ2BY5"]', 'LLM_GEN', 'SK032007', 2, 2, NULL),
  ('SK032129', '设备树与内核配置', '["设备树配置"]', 'SKILL', NULL, '["HB-9W2QQ2BY5"]', 'LLM_GEN', 'SK032007', 2, 2, NULL),
  ('SK032130', '内核调试与Oops分析', '["内核调试","Oops分析"]', 'SKILL', NULL, '["HB-9W2QQ2BY5"]', 'LLM_GEN', 'SK032007', 2, 2, NULL),
  ('SK032131', '中断与DMA编程', '["DMA编程"]', 'SKILL', NULL, '["HB-9W2QQ2BY5"]', 'LLM_GEN', 'SK032007', 2, 2, NULL),
  ('SK032132', '板级支持包开发', '["BSP开发"]', 'SKILL', NULL, '["HB-9W2QQ2BY5"]', 'LLM_GEN', 'SK032007', 2, 2, NULL),
  ('SK032133', '电源管理与休眠唤醒', '["电源管理"]', 'SKILL', NULL, '["HB-9W2QQ2BY5"]', 'LLM_GEN', 'SK032007', 2, 2, NULL),
  ('SK032134', '外设芯片手册研读', '["datasheet研读"]', 'SKILL', NULL, '["HB-9W2QQ2BY5"]', 'LLM_GEN', 'SK032007', 2, 2, NULL),
  ('SK032135', '驱动稳定性与压力测试', '["驱动压测"]', 'SKILL', NULL, '["HB-9W2QQ2BY5"]', 'LLM_GEN', 'SK032007', 2, 2, NULL),
  ('SK032136', '内核补丁管理', '["补丁管理"]', 'SKILL', NULL, '["HB-9W2QQ2BY5"]', 'LLM_GEN', 'SK032007', 2, 2, NULL),
  ('SK032137', '硬件信号测量与联调', '["硬件联调"]', 'SKILL', NULL, '["HB-9W2QQ2BY5"]', 'LLM_GEN', 'SK032007', 2, 2, NULL),
  ('SK032138', 'C语言与汇编调试', '["汇编调试"]', 'SKILL', NULL, '["HB-9W2QQ2BY5"]', 'LLM_GEN', 'SK032007', 2, 2, NULL),
  ('EXP032139', '有量产设备驱动交付与稳定性经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["交付过量产设备驱动","有稳定性专项经验"]}', '["HB-9W2QQ2BY5"]', 'LLM_GEN', 'SK032007', 2, 2, NULL));
COMMIT;
-- [REVIEW] SK032128 字符块与网络驱动框架 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032129 设备树与内核配置 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032130 内核调试与Oops分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032131 中断与DMA编程 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032132 板级支持包开发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032133 电源管理与休眠唤醒 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032134 外设芯片手册研读 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032135 驱动稳定性与压力测试 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032136 内核补丁管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032137 硬件信号测量与联调 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032138 C语言与汇编调试 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP032139 有量产设备驱动交付与稳定性经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-004 计算机软件 × 职位 算法工程师（职位码: LI-ECBDJSEUX）| 2026-11-29 | 编码区间 SK032009~SK032009 | 来源清单 - | 覆盖: 新建16词复用5词，算法建模与工程化落地 | 缺口: 细分方向深钻留专岗
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK032009', '算法与模型工程', '[]', 'SKILL', NULL, '["LI-ECBDJSEUX"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK032141', '算法设计与复杂度优化', '["算法设计"]', 'SKILL', NULL, '["LI-ECBDJSEUX"]', 'LLM_GEN', 'SK032009', 2, 2, NULL),
  ('SK032142', '机器学习建模', '["建模训练"]', 'SKILL', NULL, '["LI-ECBDJSEUX"]', 'LLM_GEN', 'SK032009', 2, 2, NULL),
  ('SK032143', '模型训练与调参', '["调参","模型训练"]', 'SKILL', NULL, '["LI-ECBDJSEUX"]', 'LLM_GEN', 'SK032009', 2, 2, NULL),
  ('SK032144', '离线评估与在线AB验证', '["模型评估","AB验证"]', 'SKILL', NULL, '["LI-ECBDJSEUX"]', 'LLM_GEN', 'SK032009', 2, 2, NULL),
  ('SK032145', '模型部署与推理服务化', '["模型部署","推理服务"]', 'SKILL', NULL, '["LI-ECBDJSEUX"]', 'LLM_GEN', 'SK032009', 2, 2, NULL),
  ('TOL032146', 'Python科学计算生态', '["数据分析库","科学计算"]', 'TOOL', NULL, '["LI-ECBDJSEUX"]', 'LLM_GEN', 'SK032009', 2, 2, NULL),
  ('SK032147', '数据清洗与样本构建', '["样本构建","数据清洗"]', 'SKILL', NULL, '["LI-ECBDJSEUX"]', 'LLM_GEN', 'SK032009', 2, 2, NULL),
  ('SK032148', '线上指标监控与模型迭代', '["指标监控","模型迭代"]', 'SKILL', NULL, '["LI-ECBDJSEUX"]', 'LLM_GEN', 'SK032009', 2, 2, NULL),
  ('SK032149', '论文与前沿方法复现', '["方法复现"]', 'SKILL', NULL, '["LI-ECBDJSEUX"]', 'LLM_GEN', 'SK032009', 2, 2, NULL),
  ('SK032150', '大规模数据并行训练', '["分布式训练"]', 'SKILL', NULL, '["LI-ECBDJSEUX"]', 'LLM_GEN', 'SK032009', 2, 2, NULL),
  ('SK032151', '模型压缩与加速', '["模型压缩","量化加速"]', 'SKILL', NULL, '["LI-ECBDJSEUX"]', 'LLM_GEN', 'SK032009', 2, 2, NULL),
  ('EXP032152', '有算法模型上线并带来业务提升经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["模型上线带来可量化业务提升","能说明评估口径"]}', '["LI-ECBDJSEUX"]', 'LLM_GEN', 'SK032009', 2, 2, NULL),
  ('SK032153', '算法优化专题攻坚', '["专题攻坚"]', 'SKILL', NULL, '["LI-ECBDJSEUX"]', 'LLM_GEN', 'SK032009', 2, 2, NULL),
  ('SK032154', '业务指标与算法目标对齐', '["目标对齐"]', 'SKILL', NULL, '["LI-ECBDJSEUX"]', 'LLM_GEN', 'SK032009', 2, 2, NULL),
  ('SK032155', '推理资源与成本核算', '["推理成本核算"]', 'SKILL', NULL, '["LI-ECBDJSEUX"]', 'LLM_GEN', 'SK032009', 2, 2, NULL));
COMMIT;
-- [REVIEW] SK032009 算法与模型工程 | 结构根节点 LLM_GEN 待人工补充来源
-- [REVIEW] SK032141 算法设计与复杂度优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032142 机器学习建模 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032143 模型训练与调参 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032144 离线评估与在线AB验证 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032145 模型部署与推理服务化 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL032146 Python科学计算生态 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032147 数据清洗与样本构建 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032148 线上指标监控与模型迭代 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032149 论文与前沿方法复现 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032150 大规模数据并行训练 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032151 模型压缩与加速 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP032152 有算法模型上线并带来业务提升经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032153 算法优化专题攻坚 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032154 业务指标与算法目标对齐 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032155 推理资源与成本核算 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-004 计算机软件 × 职位 机器学习（职位码: FJ-19F8WAK1T9）| 2026-11-29 | 编码区间 无新建（全量复用） | 来源清单 - | 覆盖: 新建11词复用9词，机器学习建模与流水线 | 缺口: 强化学习方向留专岗
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK032156', '监督与无监督算法应用', '["监督学习","无监督学习"]', 'SKILL', NULL, '["FJ-19F8WAK1T9"]', 'LLM_GEN', 'SK032009', 2, 2, NULL),
  ('SK032157', '交叉验证与过拟合防治', '["交叉验证"]', 'SKILL', NULL, '["FJ-19F8WAK1T9"]', 'LLM_GEN', 'SK032009', 2, 2, NULL),
  ('SK032158', '分类回归与排序模型', '["排序模型"]', 'SKILL', NULL, '["FJ-19F8WAK1T9"]', 'LLM_GEN', 'SK032009', 2, 2, NULL),
  ('SK032159', '样本不均衡处理', '["样本不均衡"]', 'SKILL', NULL, '["FJ-19F8WAK1T9"]', 'LLM_GEN', 'SK032009', 2, 2, NULL),
  ('SK032160', '模型可解释性分析', '["可解释性"]', 'SKILL', NULL, '["FJ-19F8WAK1T9"]', 'LLM_GEN', 'SK032009', 2, 2, NULL),
  ('SK032161', '机器学习流水线搭建', '["ML流水线"]', 'SKILL', NULL, '["FJ-19F8WAK1T9"]', 'LLM_GEN', 'SK032009', 2, 2, NULL),
  ('SK032162', '特征存储与特征复用', '["特征库"]', 'SKILL', NULL, '["FJ-19F8WAK1T9"]', 'LLM_GEN', 'SK032009', 2, 2, NULL),
  ('SK032163', '模型版本与实验管理', '["实验管理"]', 'SKILL', NULL, '["FJ-19F8WAK1T9"]', 'LLM_GEN', 'SK032009', 2, 2, NULL),
  ('EXP032164', '有机器学习模型业务落地经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["有模型业务落地与效果追踪经历"]}', '["FJ-19F8WAK1T9"]', 'LLM_GEN', 'SK032009', 2, 2, NULL),
  ('SK032165', '模型上线监控与告警', '["上线监控"]', 'SKILL', NULL, '["FJ-19F8WAK1T9"]', 'LLM_GEN', 'SK032009', 2, 2, NULL),
  ('SK032166', '标注需求提出与验收', '["标注验收"]', 'SKILL', NULL, '["FJ-19F8WAK1T9"]', 'LLM_GEN', 'SK032009', 2, 2, NULL));
COMMIT;
-- [REVIEW] SK032156 监督与无监督算法应用 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032157 交叉验证与过拟合防治 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032158 分类回归与排序模型 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032159 样本不均衡处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032160 模型可解释性分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032161 机器学习流水线搭建 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032162 特征存储与特征复用 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032163 模型版本与实验管理 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP032164 有机器学习模型业务落地经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032165 模型上线监控与告警 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032166 标注需求提出与验收 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-004 计算机软件 × 职位 自然语言处理（职位码: FJ-1JS00JJ6Z0）| 2026-11-29 | 编码区间 SK032010~SK032010 | 来源清单 - | 覆盖: 新建14词复用6词，NLP建模与语义应用 | 缺口: 低资源语言方向留专岗
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK032167', '文本预处理与分词', '["分词","文本预处理"]', 'SKILL', NULL, '["FJ-1JS00JJ6Z0"]', 'LLM_GEN', 'SK032009', 2, 2, NULL),
  ('SK032168', '词向量与语义表示', '["词向量","语义表示"]', 'SKILL', NULL, '["FJ-1JS00JJ6Z0"]', 'LLM_GEN', 'SK032009', 2, 2, NULL),
  ('SK032169', '文本分类与情感分析', '["文本分类","情感分析"]', 'SKILL', NULL, '["FJ-1JS00JJ6Z0"]', 'LLM_GEN', 'SK032009', 2, 2, NULL),
  ('SK032010', '命名实体识别', '["实体识别"]', 'SKILL', NULL, '["FJ-1JS00JJ6Z0"]', 'LLM_GEN', 'SK032009', 2, 2, NULL),
  ('SK032170', '序列标注与信息抽取', '["信息抽取"]', 'SKILL', NULL, '["FJ-1JS00JJ6Z0"]', 'LLM_GEN', 'SK032009', 2, 2, NULL),
  ('SK032171', '预训练语言模型微调', '["模型微调"]', 'SKILL', NULL, '["FJ-1JS00JJ6Z0"]', 'LLM_GEN', 'SK032009', 2, 2, NULL),
  ('SK032172', '对话系统与意图识别', '["意图识别","对话管理"]', 'SKILL', NULL, '["FJ-1JS00JJ6Z0"]', 'LLM_GEN', 'SK032009', 2, 2, NULL),
  ('SK032173', '机器翻译与文本生成', '["文本生成"]', 'SKILL', NULL, '["FJ-1JS00JJ6Z0"]', 'LLM_GEN', 'SK032009', 2, 2, NULL),
  ('SK032174', '大规模语料处理', '["语料处理"]', 'SKILL', NULL, '["FJ-1JS00JJ6Z0"]', 'LLM_GEN', 'SK032009', 2, 2, NULL),
  ('SK032175', 'RAG检索增强应用', '["检索增强","知识库问答"]', 'SKILL', NULL, '["FJ-1JS00JJ6Z0"]', 'LLM_GEN', 'SK032009', 2, 2, NULL),
  ('SK032176', 'Prompt设计与效果评估', '["Prompt设计"]', 'SKILL', NULL, '["FJ-1JS00JJ6Z0"]', 'LLM_GEN', 'SK032009', 2, 2, NULL),
  ('SK032177', '模型评测指标设计', '["评测指标设计"]', 'SKILL', NULL, '["FJ-1JS00JJ6Z0"]', 'LLM_GEN', 'SK032009', 2, 2, NULL),
  ('EXP032178', '有NLP模型上线应用经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["有NLP模型上线应用","能说明效果指标"]}', '["FJ-1JS00JJ6Z0"]', 'LLM_GEN', 'SK032009', 2, 2, NULL),
  ('SK032179', '多语言处理与翻译质量评估', '["多语言处理"]', 'SKILL', NULL, '["FJ-1JS00JJ6Z0"]', 'LLM_GEN', 'SK032009', 2, 2, NULL));
COMMIT;
-- [REVIEW] SK032167 文本预处理与分词 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032168 词向量与语义表示 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032169 文本分类与情感分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032010 命名实体识别 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032170 序列标注与信息抽取 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032171 预训练语言模型微调 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032172 对话系统与意图识别 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032173 机器翻译与文本生成 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032174 大规模语料处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032175 RAG检索增强应用 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032176 Prompt设计与效果评估 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032177 模型评测指标设计 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP032178 有NLP模型上线应用经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032179 多语言处理与翻译质量评估 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-004 计算机软件 × 职位 搜索算法（职位码: FJ-1O1SC0V8PV）| 2026-11-29 | 编码区间 SK032011~SK032012 | 来源清单 - | 覆盖: 新建13词复用7词，搜索排序与相关性 | 缺口: 电商搜索场景留行业批次
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK032011', '搜索排序算法', '["搜索排序"]', 'SKILL', NULL, '["FJ-1O1SC0V8PV"]', 'LLM_GEN', 'SK032009', 2, 2, NULL),
  ('SK032180', '查询理解与纠错', '["查询理解","纠错"]', 'SKILL', NULL, '["FJ-1O1SC0V8PV"]', 'LLM_GEN', 'SK032009', 2, 2, NULL),
  ('SK032181', '倒排索引与检索引擎', '["倒排索引","检索引擎使用"]', 'SKILL', NULL, '["FJ-1O1SC0V8PV"]', 'LLM_GEN', 'SK032009', 2, 2, NULL),
  ('SK032182', '相关性模型优化', '["相关性优化"]', 'SKILL', NULL, '["FJ-1O1SC0V8PV"]', 'LLM_GEN', 'SK032009', 2, 2, NULL),
  ('SK032183', '语义召回与向量检索', '["向量检索","语义召回"]', 'SKILL', NULL, '["FJ-1O1SC0V8PV"]', 'LLM_GEN', 'SK032009', 2, 2, NULL),
  ('SK032184', '搜索结果多样性调控', '["多样性调控"]', 'SKILL', NULL, '["FJ-1O1SC0V8PV"]', 'LLM_GEN', 'SK032009', 2, 2, NULL),
  ('SK032185', '点击日志与行为数据挖掘', '["点击日志分析"]', 'SKILL', NULL, '["FJ-1O1SC0V8PV"]', 'LLM_GEN', 'SK032009', 2, 2, NULL),
  ('SK032186', '搜索AB实验设计与分析', '["搜索AB实验"]', 'SKILL', NULL, '["FJ-1O1SC0V8PV"]', 'LLM_GEN', 'SK032009', 2, 2, NULL),
  ('SK032187', '索引更新与时效性保障', '["索引时效"]', 'SKILL', NULL, '["FJ-1O1SC0V8PV"]', 'LLM_GEN', 'SK032009', 2, 2, NULL),
  ('SK032188', '搜索质量评估体系', '["质量评估"]', 'SKILL', NULL, '["FJ-1O1SC0V8PV"]', 'LLM_GEN', 'SK032009', 2, 2, NULL),
  ('EXP032189', '有搜索排序优化上线经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["有搜索核心指标优化上线经历"]}', '["FJ-1O1SC0V8PV"]', 'LLM_GEN', 'SK032009', 2, 2, NULL),
  ('SK032190', '搜索词表与运营配置', '["词表配置"]', 'SKILL', NULL, '["FJ-1O1SC0V8PV"]', 'LLM_GEN', 'SK032009', 2, 2, NULL),
  ('SK032012', '搜索无结果优化', '["无结果优化"]', 'SKILL', NULL, '["FJ-1O1SC0V8PV"]', 'LLM_GEN', 'SK032009', 2, 2, NULL));
COMMIT;
-- [REVIEW] SK032011 搜索排序算法 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032180 查询理解与纠错 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032181 倒排索引与检索引擎 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032182 相关性模型优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032183 语义召回与向量检索 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032184 搜索结果多样性调控 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032185 点击日志与行为数据挖掘 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032186 搜索AB实验设计与分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032187 索引更新与时效性保障 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032188 搜索质量评估体系 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP032189 有搜索排序优化上线经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032190 搜索词表与运营配置 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032012 搜索无结果优化 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-004 计算机软件 × 职位 推荐算法（职位码: FJ-1E4T0UDO6D）| 2026-11-29 | 编码区间 SK032013~SK032013 | 来源清单 - | 覆盖: 新建15词复用6词，推荐召回排序与用户建模 | 缺口: 广告竞价机制留广告批次
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK032191', '推荐系统架构与召回排序', '["召回排序","推荐架构"]', 'SKILL', NULL, '["FJ-1E4T0UDO6D"]', 'LLM_GEN', 'SK032009', 2, 2, NULL),
  ('SK032192', '协同过滤与矩阵分解', '["协同过滤"]', 'SKILL', NULL, '["FJ-1E4T0UDO6D"]', 'LLM_GEN', 'SK032009', 2, 2, NULL),
  ('SK032193', '深度学习推荐模型', '["深度推荐模型"]', 'SKILL', NULL, '["FJ-1E4T0UDO6D"]', 'LLM_GEN', 'SK032009', 2, 2, NULL),
  ('SK032194', '用户画像与兴趣建模', '["用户画像"]', 'SKILL', NULL, '["FJ-1E4T0UDO6D"]', 'LLM_GEN', 'SK032009', 2, 2, NULL),
  ('SK032195', '实时特征与在线学习', '["在线学习"]', 'SKILL', NULL, '["FJ-1E4T0UDO6D"]', 'LLM_GEN', 'SK032009', 2, 2, NULL),
  ('SK032196', '冷启动与探索利用', '["冷启动策略"]', 'SKILL', NULL, '["FJ-1E4T0UDO6D"]', 'LLM_GEN', 'SK032009', 2, 2, NULL),
  ('SK032197', '推荐多样性调控', '["推荐多样性"]', 'SKILL', NULL, '["FJ-1E4T0UDO6D"]', 'LLM_GEN', 'SK032009', 2, 2, NULL),
  ('SK032198', '推荐效果指标与AB验证', '["推荐指标"]', 'SKILL', NULL, '["FJ-1E4T0UDO6D"]', 'LLM_GEN', 'SK032009', 2, 2, NULL),
  ('SK032199', '流式数据处理', '["流式计算"]', 'SKILL', NULL, '["FJ-1E4T0UDO6D"]', 'LLM_GEN', 'SK032009', 2, 2, NULL),
  ('SK032013', '数据分析与生意诊断', '[]', 'SKILL', NULL, '["FJ-1E4T0UDO6D"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK032201', '用户行为路径分析', '["行为路径","漏斗路径"]', 'SKILL', NULL, '["FJ-1E4T0UDO6D"]', 'LLM_GEN', 'SK032013', 2, 2, NULL),
  ('EXP032202', '有推荐系统核心模块迭代经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["主导过召回或排序模块迭代","有指标提升记录"]}', '["FJ-1E4T0UDO6D"]', 'LLM_GEN', 'SK032009', 2, 2, NULL),
  ('SK032203', '推荐位策略与频控', '["频控策略"]', 'SKILL', NULL, '["FJ-1E4T0UDO6D"]', 'LLM_GEN', 'SK032009', 2, 2, NULL),
  ('SK032204', '推荐场景拓展与适配', '["场景适配"]', 'SKILL', NULL, '["FJ-1E4T0UDO6D"]', 'LLM_GEN', 'SK032009', 2, 2, NULL),
  ('SK032205', '特征服务延迟优化', '["特征延迟优化"]', 'SKILL', NULL, '["FJ-1E4T0UDO6D"]', 'LLM_GEN', 'SK032009', 2, 2, NULL));
COMMIT;
-- [REVIEW] SK032191 推荐系统架构与召回排序 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032192 协同过滤与矩阵分解 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032193 深度学习推荐模型 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032194 用户画像与兴趣建模 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032195 实时特征与在线学习 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032196 冷启动与探索利用 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032197 推荐多样性调控 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032198 推荐效果指标与AB验证 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032199 流式数据处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032013 数据分析与生意诊断 | 结构根节点 LLM_GEN 待人工补充来源
-- [REVIEW] SK032201 用户行为路径分析 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP032202 有推荐系统核心模块迭代经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032203 推荐位策略与频控 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032204 推荐场景拓展与适配 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032205 特征服务延迟优化 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-004 计算机软件 × 职位 图像算法（职位码: BS-1SO60MVBUN）| 2026-11-29 | 编码区间 SK032014~SK032014 | 来源清单 - | 覆盖: 新建15词复用5词，视觉算法与端侧部署 | 缺口: 3D重建方向留专岗
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK032206', '图像预处理与增强', '["图像增强"]', 'SKILL', NULL, '["BS-1SO60MVBUN"]', 'LLM_GEN', 'SK032009', 2, 2, NULL),
  ('SK032207', '目标检测与识别', '["目标检测"]', 'SKILL', NULL, '["BS-1SO60MVBUN"]', 'LLM_GEN', 'SK032009', 2, 2, NULL),
  ('SK032014', '图像分割', '[]', 'SKILL', NULL, '["BS-1SO60MVBUN"]', 'LLM_GEN', 'SK032009', 2, 2, NULL),
  ('SK032208', 'OCR文字识别', '["OCR识别"]', 'SKILL', NULL, '["BS-1SO60MVBUN"]', 'LLM_GEN', 'SK032009', 2, 2, NULL),
  ('SK032209', '人脸检测与比对', '["人脸识别"]', 'SKILL', NULL, '["BS-1SO60MVBUN"]', 'LLM_GEN', 'SK032009', 2, 2, NULL),
  ('SK032210', '图像分类模型训练', '["图像分类"]', 'SKILL', NULL, '["BS-1SO60MVBUN"]', 'LLM_GEN', 'SK032009', 2, 2, NULL),
  ('SK032211', '模型轻量化与端侧部署', '["端侧部署"]', 'SKILL', NULL, '["BS-1SO60MVBUN"]', 'LLM_GEN', 'SK032009', 2, 2, NULL),
  ('SK032212', '数据标注与标注规范', '["数据标注"]', 'SKILL', NULL, '["BS-1SO60MVBUN"]', 'LLM_GEN', 'SK032009', 2, 2, NULL),
  ('TOL032213', 'OpenCV图像处理工具', '["图像处理库"]', 'TOOL', NULL, '["BS-1SO60MVBUN"]', 'LLM_GEN', 'SK032009', 2, 2, NULL),
  ('SK032214', '视频流处理与分析', '["视频流分析"]', 'SKILL', NULL, '["BS-1SO60MVBUN"]', 'LLM_GEN', 'SK032009', 2, 2, NULL),
  ('SK032215', '三维视觉与点云处理', '["点云处理"]', 'SKILL', NULL, '["BS-1SO60MVBUN"]', 'LLM_GEN', 'SK032009', 2, 2, NULL),
  ('EXP032216', '有图像算法在业务场景落地经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["有图像算法业务落地","能说明精度与性能权衡"]}', '["BS-1SO60MVBUN"]', 'LLM_GEN', 'SK032009', 2, 2, NULL),
  ('SK032217', '图像质量评估', '[]', 'SKILL', NULL, '["BS-1SO60MVBUN"]', 'LLM_GEN', 'SK032009', 2, 2, NULL),
  ('SK032218', '难例挖掘与闭环迭代', '["难例挖掘"]', 'SKILL', NULL, '["BS-1SO60MVBUN"]', 'LLM_GEN', 'SK032009', 2, 2, NULL),
  ('SK032219', '检测框与业务规则后处理', '["后处理规则"]', 'SKILL', NULL, '["BS-1SO60MVBUN"]', 'LLM_GEN', 'SK032009', 2, 2, NULL));
COMMIT;
-- [REVIEW] SK032206 图像预处理与增强 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032207 目标检测与识别 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032014 图像分割 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032208 OCR文字识别 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032209 人脸检测与比对 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032210 图像分类模型训练 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032211 模型轻量化与端侧部署 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032212 数据标注与标注规范 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL032213 OpenCV图像处理工具 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032214 视频流处理与分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032215 三维视觉与点云处理 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP032216 有图像算法在业务场景落地经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032217 图像质量评估 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032218 难例挖掘与闭环迭代 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032219 检测框与业务规则后处理 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-004 计算机软件 × 职位 大模型算法（职位码: 51-1XVWLKW9G5）| 2026-11-29 | 编码区间 无新建（全量复用） | 来源清单 - | 覆盖: 新建14词复用6词，大模型训练与对齐 | 缺口: 多模态细分留专岗
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK032220', '大模型预训练与继续训练', '["预训练","继续训练"]', 'SKILL', NULL, '["51-1XVWLKW9G5"]', 'LLM_GEN', 'SK032009', 2, 2, NULL),
  ('SK032221', '指令微调与对齐', '["指令微调","对齐训练"]', 'SKILL', NULL, '["51-1XVWLKW9G5"]', 'LLM_GEN', 'SK032009', 2, 2, NULL),
  ('SK032222', 'RLHF与偏好优化', '["偏好优化"]', 'SKILL', NULL, '["51-1XVWLKW9G5"]', 'LLM_GEN', 'SK032009', 2, 2, NULL),
  ('SK032223', '大模型评测体系建设', '["模型评测"]', 'SKILL', NULL, '["51-1XVWLKW9G5"]', 'LLM_GEN', 'SK032009', 2, 2, NULL),
  ('SK032224', '长文本与上下文优化', '["长上下文优化"]', 'SKILL', NULL, '["51-1XVWLKW9G5"]', 'LLM_GEN', 'SK032009', 2, 2, NULL),
  ('SK032225', '多模态模型训练', '["多模态训练"]', 'SKILL', NULL, '["51-1XVWLKW9G5"]', 'LLM_GEN', 'SK032009', 2, 2, NULL),
  ('SK032226', '大模型推理加速', '["推理加速"]', 'SKILL', NULL, '["51-1XVWLKW9G5"]', 'LLM_GEN', 'SK032009', 2, 2, NULL),
  ('SK032227', '数据配比与清洗管线', '["数据配比"]', 'SKILL', NULL, '["51-1XVWLKW9G5"]', 'LLM_GEN', 'SK032009', 2, 2, NULL),
  ('SK032228', 'GPU资源与训练调度', '["GPU调度"]', 'SKILL', NULL, '["51-1XVWLKW9G5"]', 'LLM_GEN', 'SK032009', 2, 2, NULL),
  ('SK032229', '模型安全与幻觉抑制', '["幻觉抑制","内容安全"]', 'SKILL', NULL, '["51-1XVWLKW9G5"]', 'LLM_GEN', 'SK032009', 2, 2, NULL),
  ('EXP032230', '有大模型训练或微调项目经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["参与过大模型训练或微调","能说明算力与数据规模"]}', '["51-1XVWLKW9G5"]', 'LLM_GEN', 'SK032009', 2, 2, NULL),
  ('SK032231', '合成数据与自举训练', '["合成数据训练"]', 'SKILL', NULL, '["51-1XVWLKW9G5"]', 'LLM_GEN', 'SK032009', 2, 2, NULL),
  ('SK032232', '评测集构建与人工评审', '["评测集构建"]', 'SKILL', NULL, '["51-1XVWLKW9G5"]', 'LLM_GEN', 'SK032009', 2, 2, NULL),
  ('SK032233', '训练稳定性诊断', '["训练诊断"]', 'SKILL', NULL, '["51-1XVWLKW9G5"]', 'LLM_GEN', 'SK032009', 2, 2, NULL));
COMMIT;
-- [REVIEW] SK032220 大模型预训练与继续训练 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032221 指令微调与对齐 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032222 RLHF与偏好优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032223 大模型评测体系建设 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032224 长文本与上下文优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032225 多模态模型训练 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032226 大模型推理加速 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032227 数据配比与清洗管线 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032228 GPU资源与训练调度 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032229 模型安全与幻觉抑制 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP032230 有大模型训练或微调项目经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032231 合成数据与自举训练 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032232 评测集构建与人工评审 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032233 训练稳定性诊断 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-004 计算机软件 × 职位 大模型应用工程师（职位码: 51-11QDFCE66M）| 2026-11-29 | 编码区间 SK032015~SK032015 | 来源清单 - | 覆盖: 新建14词复用6词，大模型应用集成与编排 | 缺口: 私有化交付细节留专岗
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK032234', '大模型API集成开发', '["大模型集成","API封装"]', 'SKILL', NULL, '["51-11QDFCE66M"]', 'LLM_GEN', 'SK032009', 2, 2, NULL),
  ('SK032235', 'Prompt工程与模板管理', '["Prompt管理"]', 'SKILL', NULL, '["51-11QDFCE66M"]', 'LLM_GEN', 'SK032009', 2, 2, NULL),
  ('SK032236', 'Agent工作流编排', '["Agent编排","工具调用"]', 'SKILL', NULL, '["51-11QDFCE66M"]', 'LLM_GEN', 'SK032009', 2, 2, NULL),
  ('SK032015', '向量数据库应用', '["向量库","语义索引"]', 'SKILL', NULL, '["51-11QDFCE66M"]', 'LLM_GEN', 'SK032009', 2, 2, NULL),
  ('SK032237', '大模型应用效果评估', '["应用评估"]', 'SKILL', NULL, '["51-11QDFCE66M"]', 'LLM_GEN', 'SK032009', 2, 2, NULL),
  ('SK032238', '知识库构建与切分策略', '["知识库构建"]', 'SKILL', NULL, '["51-11QDFCE66M"]', 'LLM_GEN', 'SK032009', 2, 2, NULL),
  ('SK032239', '应用护栏与内容审核', '["护栏配置"]', 'SKILL', NULL, '["51-11QDFCE66M"]', 'LLM_GEN', 'SK032009', 2, 2, NULL),
  ('SK032240', '成本与Token优化', '["Token优化"]', 'SKILL', NULL, '["51-11QDFCE66M"]', 'LLM_GEN', 'SK032009', 2, 2, NULL),
  ('SK032241', '微调小模型与业务定制', '["业务定制微调"]', 'SKILL', NULL, '["51-11QDFCE66M"]', 'LLM_GEN', 'SK032009', 2, 2, NULL),
  ('SK032242', '多轮对话与记忆管理', '["会话记忆管理"]', 'SKILL', NULL, '["51-11QDFCE66M"]', 'LLM_GEN', 'SK032009', 2, 2, NULL),
  ('SK032243', '后端接口开发', '["业务接口开发"]', 'SKILL', NULL, '["51-11QDFCE66M"]', 'LLM_GEN', 'SK032005', 2, 2, NULL),
  ('EXP032244', '有大模型应用从原型到上线经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["有大模型应用上线案例","含评估与迭代过程"]}', '["51-11QDFCE66M"]', 'LLM_GEN', 'SK032009', 2, 2, NULL),
  ('SK032245', '多模型路由与降级策略', '["模型路由"]', 'SKILL', NULL, '["51-11QDFCE66M"]', 'LLM_GEN', 'SK032009', 2, 2, NULL),
  ('SK032246', '应用日志与调用链追踪', '["调用链追踪"]', 'SKILL', NULL, '["51-11QDFCE66M"]', 'LLM_GEN', 'SK032009', 2, 2, NULL));
COMMIT;
-- [REVIEW] SK032234 大模型API集成开发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032235 Prompt工程与模板管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032236 Agent工作流编排 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032015 向量数据库应用 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032237 大模型应用效果评估 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032238 知识库构建与切分策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032239 应用护栏与内容审核 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032240 成本与Token优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032241 微调小模型与业务定制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032242 多轮对话与记忆管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032243 后端接口开发 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP032244 有大模型应用从原型到上线经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032245 多模型路由与降级策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032246 应用日志与调用链追踪 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-004 计算机软件 × 职位 测试工程师（职位码: LI-1X44GVCR9F）| 2026-11-29 | 编码区间 SK032016~SK032019 | 来源清单 [970000004] 计算机软件测试员国家职业标准 | 中国就业培训技术指导中心 | https://www.osta.org.cn/zcwj/attachment/20240325_12.pdf | 覆盖: 新建19词复用3词，测试全流程与质量把关 | 缺口: 专项测试留专岗
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK032016', '质量与测试工程', '[]', 'SKILL', NULL, '["LI-1X44GVCR9F"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK032248', '测试计划与用例设计', '["用例设计","测试计划"]', 'SKILL', NULL, '["LI-1X44GVCR9F"]', 'STANDARD', 'SK032016', 2, 2, '[970000004]'),
  ('SK032249', '功能测试执行', '[]', 'SKILL', NULL, '["LI-1X44GVCR9F"]', 'STANDARD', 'SK032016', 2, 2, '[970000004]'),
  ('SK032250', '缺陷提交与跟踪', '["缺陷跟踪","缺陷管理"]', 'SKILL', NULL, '["LI-1X44GVCR9F"]', 'STANDARD', 'SK032016', 2, 2, '[970000004]'),
  ('SK032251', '回归测试组织', '["回归测试"]', 'SKILL', NULL, '["LI-1X44GVCR9F"]', 'STANDARD', 'SK032016', 2, 2, '[970000004]'),
  ('SK032017', '冒烟测试', '[]', 'SKILL', NULL, '["LI-1X44GVCR9F"]', 'STANDARD', 'SK032016', 2, 2, '[970000004]'),
  ('SK032252', '测试环境搭建与维护', '["测试环境管理"]', 'SKILL', NULL, '["LI-1X44GVCR9F"]', 'LLM_GEN', 'SK032016', 2, 2, NULL),
  ('SK032253', '需求评审与可测性分析', '["可测性分析"]', 'SKILL', NULL, '["LI-1X44GVCR9F"]', 'LLM_GEN', 'SK032016', 2, 2, NULL),
  ('SK032254', '接口测试基础', '["接口测试"]', 'SKILL', NULL, '["LI-1X44GVCR9F"]', 'LLM_GEN', 'SK032016', 2, 2, NULL),
  ('TOL032255', '抓包工具使用', '["抓包分析工具"]', 'TOOL', NULL, '["LI-1X44GVCR9F"]', 'LLM_GEN', 'SK032016', 2, 2, NULL),
  ('TOL032256', '缺陷管理工具', '["缺陷管理平台"]', 'TOOL', NULL, '["LI-1X44GVCR9F"]', 'LLM_GEN', 'SK032016', 2, 2, NULL),
  ('SK032257', '测试用例评审', '["用例评审"]', 'SKILL', NULL, '["LI-1X44GVCR9F"]', 'LLM_GEN', 'SK032016', 2, 2, NULL),
  ('SK032018', '探索性测试', '[]', 'SKILL', NULL, '["LI-1X44GVCR9F"]', 'LLM_GEN', 'SK032016', 2, 2, NULL),
  ('SK032258', '测试左移与需求澄清', '["测试左移"]', 'SKILL', NULL, '["LI-1X44GVCR9F"]', 'LLM_GEN', 'SK032016', 2, 2, NULL),
  ('SK032259', '数据准备与测试造数', '["测试造数"]', 'SKILL', NULL, '["LI-1X44GVCR9F"]', 'LLM_GEN', 'SK032016', 2, 2, NULL),
  ('SK032260', '版本发布验证', '["上线验证"]', 'SKILL', NULL, '["LI-1X44GVCR9F"]', 'LLM_GEN', 'SK032016', 2, 2, NULL),
  ('SK032019', '缺陷根因分析', '[]', 'SKILL', NULL, '["LI-1X44GVCR9F"]', 'LLM_GEN', 'SK032016', 2, 2, NULL),
  ('SK032261', '需求变更影响分析', '["影响面分析"]', 'SKILL', NULL, '["LI-1X44GVCR9F"]', 'LLM_GEN', 'SK032016', 2, 2, NULL),
  ('EXP032262', '有完整版本测试与上线把关经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["独立负责版本测试","有上线后质量回顾"]}', '["LI-1X44GVCR9F"]', 'LLM_GEN', 'SK032016', 2, 2, NULL));
COMMIT;
-- [REVIEW] SK032016 质量与测试工程 | 结构根节点 LLM_GEN 待人工补充来源
-- [REVIEW] SK032252 测试环境搭建与维护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032253 需求评审与可测性分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032254 接口测试基础 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL032255 抓包工具使用 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL032256 缺陷管理工具 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032257 测试用例评审 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032018 探索性测试 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032258 测试左移与需求澄清 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032259 数据准备与测试造数 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032260 版本发布验证 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032019 缺陷根因分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032261 需求变更影响分析 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP032262 有完整版本测试与上线把关经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-004 计算机软件 × 职位 功能测试（职位码: 51-5DTSZ9PIF）| 2026-11-29 | 编码区间 无新建（全量复用） | 来源清单 [970000004] 计算机软件测试员国家职业标准 | 中国就业培训技术指导中心 | https://www.osta.org.cn/zcwj/attachment/20240325_12.pdf | 覆盖: 新建5词复用15词，功能验证与场景覆盖 | 缺口: 性能与自动化留专岗
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK032263', '边界值与等价类设计', '["边界值分析","等价类"]', 'SKILL', NULL, '["51-5DTSZ9PIF"]', 'STANDARD', 'SK032016', 2, 2, '[970000004]'),
  ('SK032264', '业务流程测试场景设计', '["业务场景测试"]', 'SKILL', NULL, '["51-5DTSZ9PIF"]', 'LLM_GEN', 'SK032016', 2, 2, NULL),
  ('SK032265', 'UI界面测试', '["界面测试"]', 'SKILL', NULL, '["51-5DTSZ9PIF"]', 'LLM_GEN', 'SK032016', 2, 2, NULL),
  ('SK032266', '易用性测试', '[]', 'SKILL', NULL, '["51-5DTSZ9PIF"]', 'LLM_GEN', 'SK032016', 2, 2, NULL),
  ('EXP032267', '有功能测试独立负责模块经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["独立负责功能模块测试","有版本质量交付记录"]}', '["51-5DTSZ9PIF"]', 'LLM_GEN', 'SK032016', 2, 2, NULL));
COMMIT;
-- [REVIEW] SK032264 业务流程测试场景设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032265 UI界面测试 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032266 易用性测试 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP032267 有功能测试独立负责模块经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-004 计算机软件 × 职位 性能测试（职位码: 51-BF3U15YBQ）| 2026-11-29 | 编码区间 无新建（全量复用） | 来源清单 [970000004] 计算机软件测试员国家职业标准 | 中国就业培训技术指导中心 | https://www.osta.org.cn/zcwj/attachment/20240325_12.pdf | 覆盖: 新建14词复用6词，性能压测与瓶颈分析 | 缺口: 端侧性能留专岗
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK032268', '性能测试方案设计', '["性能方案"]', 'SKILL', NULL, '["51-BF3U15YBQ"]', 'LLM_GEN', 'SK032016', 2, 2, NULL),
  ('SK032269', '压力测试与负载测试', '["压力测试","负载测试"]', 'SKILL', NULL, '["51-BF3U15YBQ"]', 'STANDARD', 'SK032016', 2, 2, '[970000004]'),
  ('SK032270', '性能监控与瓶颈分析', '["瓶颈分析"]', 'SKILL', NULL, '["51-BF3U15YBQ"]', 'LLM_GEN', 'SK032016', 2, 2, NULL),
  ('SK032271', '并发场景与压测脚本开发', '["压测脚本"]', 'SKILL', NULL, '["51-BF3U15YBQ"]', 'LLM_GEN', 'SK032016', 2, 2, NULL),
  ('SK032272', '性能调优建议与验证', '["调优验证"]', 'SKILL', NULL, '["51-BF3U15YBQ"]', 'LLM_GEN', 'SK032016', 2, 2, NULL),
  ('SK032273', '稳定性测试与疲劳测试', '["稳定性测试"]', 'SKILL', NULL, '["51-BF3U15YBQ"]', 'STANDARD', 'SK032016', 2, 2, '[970000004]'),
  ('SK032274', '基准测试与容量规划', '["容量规划"]', 'SKILL', NULL, '["51-BF3U15YBQ"]', 'LLM_GEN', 'SK032016', 2, 2, NULL),
  ('TOL032275', '性能测试工具', '["压测工具"]', 'TOOL', NULL, '["51-BF3U15YBQ"]', 'LLM_GEN', 'SK032016', 2, 2, NULL),
  ('SK032276', '服务端指标分析', '["TPS分析","响应时间分析"]', 'SKILL', NULL, '["51-BF3U15YBQ"]', 'LLM_GEN', 'SK032016', 2, 2, NULL),
  ('SK032277', '全链路压测组织', '["全链路压测"]', 'SKILL', NULL, '["51-BF3U15YBQ"]', 'LLM_GEN', 'SK032016', 2, 2, NULL),
  ('SK032278', '前端性能测试', '[]', 'SKILL', NULL, '["51-BF3U15YBQ"]', 'LLM_GEN', 'SK032016', 2, 2, NULL),
  ('SK032279', '数据库性能分析', '["数据库压力分析"]', 'SKILL', NULL, '["51-BF3U15YBQ"]', 'LLM_GEN', 'SK032016', 2, 2, NULL),
  ('SK032280', '压测数据管理与隔离', '["压测数据隔离"]', 'SKILL', NULL, '["51-BF3U15YBQ"]', 'LLM_GEN', 'SK032016', 2, 2, NULL),
  ('EXP032281', '有大促级高并发压测经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["主导过大促级压测","有瓶颈定位与调优闭环案例"]}', '["51-BF3U15YBQ"]', 'LLM_GEN', 'SK032016', 2, 2, NULL));
COMMIT;
-- [REVIEW] SK032268 性能测试方案设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032270 性能监控与瓶颈分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032271 并发场景与压测脚本开发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032272 性能调优建议与验证 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032274 基准测试与容量规划 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL032275 性能测试工具 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032276 服务端指标分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032277 全链路压测组织 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032278 前端性能测试 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032279 数据库性能分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032280 压测数据管理与隔离 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP032281 有大促级高并发压测经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-004 计算机软件 × 职位 自动化测试（职位码: 51-22WTQUHWRW）| 2026-11-29 | 编码区间 无新建（全量复用） | 来源清单 - | 覆盖: 新建12词复用8词，自动化框架与脚本工程 | 缺口: AI测试方向留专岗
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK032282', '自动化测试框架搭建', '["自动化框架"]', 'SKILL', NULL, '["51-22WTQUHWRW"]', 'LLM_GEN', 'SK032016', 2, 2, NULL),
  ('SK032283', 'UI自动化脚本开发', '["UI自动化"]', 'SKILL', NULL, '["51-22WTQUHWRW"]', 'LLM_GEN', 'SK032016', 2, 2, NULL),
  ('SK032284', '接口自动化测试开发', '["接口自动化"]', 'SKILL', NULL, '["51-22WTQUHWRW"]', 'LLM_GEN', 'SK032016', 2, 2, NULL),
  ('SK032285', '自动化用例维护与持续集成', '["用例维护","持续集成"]', 'SKILL', NULL, '["51-22WTQUHWRW"]', 'LLM_GEN', 'SK032016', 2, 2, NULL),
  ('SK032286', '测试脚本编程', '["测试脚本开发"]', 'SKILL', NULL, '["51-22WTQUHWRW"]', 'LLM_GEN', 'SK032016', 2, 2, NULL),
  ('SK032287', '数据驱动与关键字驱动', '["数据驱动测试"]', 'SKILL', NULL, '["51-22WTQUHWRW"]', 'LLM_GEN', 'SK032016', 2, 2, NULL),
  ('SK032288', '移动端自动化测试', '["移动自动化"]', 'SKILL', NULL, '["51-22WTQUHWRW"]', 'LLM_GEN', 'SK032016', 2, 2, NULL),
  ('SK032289', '自动化测试报告与度量', '["自动化度量"]', 'SKILL', NULL, '["51-22WTQUHWRW"]', 'LLM_GEN', 'SK032016', 2, 2, NULL),
  ('SK032290', '元素定位与等待策略', '["元素定位"]', 'SKILL', NULL, '["51-22WTQUHWRW"]', 'LLM_GEN', 'SK032016', 2, 2, NULL),
  ('SK032291', '失败重试与截图取证', '["失败取证"]', 'SKILL', NULL, '["51-22WTQUHWRW"]', 'LLM_GEN', 'SK032016', 2, 2, NULL),
  ('SK032292', '编程语言基础', '["脚本语言","编程基础"]', 'SKILL', NULL, '["51-22WTQUHWRW"]', 'LLM_GEN', 'SK032016', 2, 2, NULL),
  ('EXP032293', '有自动化测试体系建设经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["从0搭建过自动化体系","有执行率与效率提升数据"]}', '["51-22WTQUHWRW"]', 'LLM_GEN', 'SK032016', 2, 2, NULL));
COMMIT;
-- [REVIEW] SK032282 自动化测试框架搭建 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032283 UI自动化脚本开发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032284 接口自动化测试开发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032285 自动化用例维护与持续集成 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032286 测试脚本编程 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032287 数据驱动与关键字驱动 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032288 移动端自动化测试 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032289 自动化测试报告与度量 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032290 元素定位与等待策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032291 失败重试与截图取证 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032292 编程语言基础 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP032293 有自动化测试体系建设经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-004 计算机软件 × 职位 测试开发工程师（职位码: JC-8G8MBPL3Y）| 2026-11-29 | 编码区间 无新建（全量复用） | 来源清单 - | 覆盖: 新建12词复用9词，测试平台与效能工程 | 缺口: 算法测试方向留专岗
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK032294', '测试平台与工具开发', '["测试平台开发"]', 'SKILL', NULL, '["JC-8G8MBPL3Y"]', 'LLM_GEN', 'SK032016', 2, 2, NULL),
  ('SK032295', '测试框架二次开发', '["框架二次开发"]', 'SKILL', NULL, '["JC-8G8MBPL3Y"]', 'LLM_GEN', 'SK032016', 2, 2, NULL),
  ('SK032296', '持续集成与流水线集成', '["CI集成"]', 'SKILL', NULL, '["JC-8G8MBPL3Y"]', 'LLM_GEN', 'SK032016', 2, 2, NULL),
  ('SK032297', '精准测试与覆盖率分析', '["覆盖率分析"]', 'SKILL', NULL, '["JC-8G8MBPL3Y"]', 'LLM_GEN', 'SK032016', 2, 2, NULL),
  ('SK032298', 'Mock服务与测试桩开发', '["Mock服务"]', 'SKILL', NULL, '["JC-8G8MBPL3Y"]', 'LLM_GEN', 'SK032016', 2, 2, NULL),
  ('SK032299', '测试数据平台建设', '["测试数据平台"]', 'SKILL', NULL, '["JC-8G8MBPL3Y"]', 'LLM_GEN', 'SK032016', 2, 2, NULL),
  ('SK032300', '流量录制与回放', '["流量回放"]', 'SKILL', NULL, '["JC-8G8MBPL3Y"]', 'LLM_GEN', 'SK032016', 2, 2, NULL),
  ('SK032301', '分布式压测调度开发', '["压测调度开发"]', 'SKILL', NULL, '["JC-8G8MBPL3Y"]', 'LLM_GEN', 'SK032016', 2, 2, NULL),
  ('SK032302', '质量度量与效能看板', '["质量度量"]', 'SKILL', NULL, '["JC-8G8MBPL3Y"]', 'LLM_GEN', 'SK032016', 2, 2, NULL),
  ('SK032303', '用例失败自动归因', '["失败归因"]', 'SKILL', NULL, '["JC-8G8MBPL3Y"]', 'LLM_GEN', 'SK032016', 2, 2, NULL),
  ('SK032304', '测试左移工具支撑', '["左移工具支撑"]', 'SKILL', NULL, '["JC-8G8MBPL3Y"]', 'LLM_GEN', 'SK032016', 2, 2, NULL),
  ('EXP032305', '有测试效能平台建设经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["主导过测试平台或效能工具建设","有度量改善数据"]}', '["JC-8G8MBPL3Y"]', 'LLM_GEN', 'SK032016', 2, 2, NULL));
COMMIT;
-- [REVIEW] SK032294 测试平台与工具开发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032295 测试框架二次开发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032296 持续集成与流水线集成 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032297 精准测试与覆盖率分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032298 Mock服务与测试桩开发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032299 测试数据平台建设 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032300 流量录制与回放 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032301 分布式压测调度开发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032302 质量度量与效能看板 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032303 用例失败自动归因 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032304 测试左移工具支撑 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP032305 有测试效能平台建设经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-004 计算机软件 × 职位 运维工程师（职位码: 51-LP8H8AWAR）| 2026-11-29 | 编码区间 无新建（全量复用） | 来源清单 - | 覆盖: 新建15词复用5词，生产环境部署与稳定性 | 缺口: SRE体系深度留专岗
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK032306', '服务器部署与配置管理', '["服务器配置"]', 'SKILL', NULL, '["51-LP8H8AWAR"]', 'LLM_GEN', 'SK032006', 2, 2, NULL),
  ('SK032307', 'Linux系统管理', '["系统管理","Shell脚本"]', 'SKILL', NULL, '["51-LP8H8AWAR"]', 'LLM_GEN', 'SK032006', 2, 2, NULL),
  ('SK032308', '监控告警体系搭建', '["监控告警"]', 'SKILL', NULL, '["51-LP8H8AWAR"]', 'LLM_GEN', 'SK032006', 2, 2, NULL),
  ('SK032309', '故障应急响应与恢复', '["应急响应"]', 'SKILL', NULL, '["51-LP8H8AWAR"]', 'LLM_GEN', 'SK032006', 2, 2, NULL),
  ('SK032310', '集群编排管理', '["集群调度","容器编排"]', 'SKILL', NULL, '["51-LP8H8AWAR"]', 'LLM_GEN', 'SK032006', 2, 2, NULL),
  ('SK032311', '数据库备份与恢复', '["备份恢复"]', 'SKILL', NULL, '["51-LP8H8AWAR"]', 'LLM_GEN', 'SK032006', 2, 2, NULL),
  ('SK032312', '日志采集与分析平台', '["日志平台"]', 'SKILL', NULL, '["51-LP8H8AWAR"]', 'LLM_GEN', 'SK032006', 2, 2, NULL),
  ('SK032313', '网络配置与排障', '["网络排障"]', 'SKILL', NULL, '["51-LP8H8AWAR"]', 'LLM_GEN', 'SK032006', 2, 2, NULL),
  ('SK032314', '自动化运维脚本开发', '["自动化运维"]', 'SKILL', NULL, '["51-LP8H8AWAR"]', 'LLM_GEN', 'SK032006', 2, 2, NULL),
  ('SK032315', '变更管理与发布窗口', '["变更管理"]', 'SKILL', NULL, '["51-LP8H8AWAR"]', 'LLM_GEN', 'SK032006', 2, 2, NULL),
  ('SK032316', '容量规划与成本优化', '["成本优化"]', 'SKILL', NULL, '["51-LP8H8AWAR"]', 'LLM_GEN', 'SK032006', 2, 2, NULL),
  ('SK032317', '安全加固与漏洞修复', '["安全加固"]', 'SKILL', NULL, '["51-LP8H8AWAR"]', 'LLM_GEN', 'SK032006', 2, 2, NULL),
  ('SK032318', '混合云与多云管理', '["多云管理"]', 'SKILL', NULL, '["51-LP8H8AWAR"]', 'LLM_GEN', 'SK032006', 2, 2, NULL),
  ('SK032319', '定时巡检与报表', '["巡检报表"]', 'SKILL', NULL, '["51-LP8H8AWAR"]', 'LLM_GEN', 'SK032006', 2, 2, NULL),
  ('EXP032320', '有生产环境7x24稳定性保障经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["参与过7x24值班与故障处置","有稳定性改善案例"]}', '["51-LP8H8AWAR"]', 'LLM_GEN', 'SK032006', 2, 2, NULL));
COMMIT;
-- [REVIEW] SK032306 服务器部署与配置管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032307 Linux系统管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032308 监控告警体系搭建 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032309 故障应急响应与恢复 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032310 集群编排管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032311 数据库备份与恢复 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032312 日志采集与分析平台 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032313 网络配置与排障 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032314 自动化运维脚本开发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032315 变更管理与发布窗口 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032316 容量规划与成本优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032317 安全加固与漏洞修复 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032318 混合云与多云管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032319 定时巡检与报表 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP032320 有生产环境7x24稳定性保障经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-004 计算机软件 × 职位 运维开发（职位码: 51-I3WMVI9VH）| 2026-11-29 | 编码区间 SK032020~SK032020 | 来源清单 - | 覆盖: 新建12词复用9词，运维平台与自动化工程 | 缺口: SRE工具链深度留专岗
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK032321', '运维平台与工具开发', '["运维平台开发"]', 'SKILL', NULL, '["51-I3WMVI9VH"]', 'LLM_GEN', 'SK032006', 2, 2, NULL),
  ('SK032322', '自动化发布系统开发', '["发布系统"]', 'SKILL', NULL, '["51-I3WMVI9VH"]', 'LLM_GEN', 'SK032006', 2, 2, NULL),
  ('SK032323', '监控系统二次开发', '["监控二次开发"]', 'SKILL', NULL, '["51-I3WMVI9VH"]', 'LLM_GEN', 'SK032006', 2, 2, NULL),
  ('SK032324', 'CMDB与资产管理系统', '["CMDB建设"]', 'SKILL', NULL, '["51-I3WMVI9VH"]', 'LLM_GEN', 'SK032006', 2, 2, NULL),
  ('SK032020', '基础设施即代码', '["IaC","编排模板"]', 'SKILL', NULL, '["51-I3WMVI9VH"]', 'LLM_GEN', 'SK032006', 2, 2, NULL),
  ('SK032325', 'ChatOps与工单集成', '["工单集成"]', 'SKILL', NULL, '["51-I3WMVI9VH"]', 'LLM_GEN', 'SK032006', 2, 2, NULL),
  ('SK032326', 'Python脚本开发', '["脚本开发"]', 'SKILL', NULL, '["51-I3WMVI9VH"]', 'LLM_GEN', 'SK032006', 2, 2, NULL),
  ('SK032327', 'DNS与域名解析管理', '["域名解析管理"]', 'SKILL', NULL, '["51-I3WMVI9VH"]', 'LLM_GEN', 'SK032006', 2, 2, NULL),
  ('SK032328', '证书管理与HTTPS配置', '["证书管理"]', 'SKILL', NULL, '["51-I3WMVI9VH"]', 'LLM_GEN', 'SK032006', 2, 2, NULL),
  ('SK032329', '多云API对接', '["云厂商API对接"]', 'SKILL', NULL, '["51-I3WMVI9VH"]', 'LLM_GEN', 'SK032006', 2, 2, NULL),
  ('SK032330', '变更自动化审批流', '["审批流自动化"]', 'SKILL', NULL, '["51-I3WMVI9VH"]', 'LLM_GEN', 'SK032006', 2, 2, NULL),
  ('EXP032331', '有运维自动化平台落地经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["主导过运维平台模块落地","有人效提升数据"]}', '["51-I3WMVI9VH"]', 'LLM_GEN', 'SK032006', 2, 2, NULL));
COMMIT;
-- [REVIEW] SK032321 运维平台与工具开发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032322 自动化发布系统开发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032323 监控系统二次开发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032324 CMDB与资产管理系统 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032020 基础设施即代码 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032325 ChatOps与工单集成 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032326 Python脚本开发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032327 DNS与域名解析管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032328 证书管理与HTTPS配置 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032329 多云API对接 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032330 变更自动化审批流 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP032331 有运维自动化平台落地经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-004 计算机软件 × 职位 DBA（职位码: FJ-29ULRA2HMT）| 2026-11-29 | 编码区间 无新建（全量复用） | 来源清单 - | 覆盖: 新建18词复用3词，数据库高可用与治理 | 缺口: 新型数据库留专岗
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK032332', '数据库安装与版本升级', '["数据库升级"]', 'SKILL', NULL, '["FJ-29ULRA2HMT"]', 'LLM_GEN', 'SK032005', 2, 2, NULL),
  ('SK032333', 'SQL审核与慢查询治理', '["SQL审核"]', 'SKILL', NULL, '["FJ-29ULRA2HMT"]', 'LLM_GEN', 'SK032005', 2, 2, NULL),
  ('SK032334', '数据库备份恢复与演练', '["备份演练"]', 'SKILL', NULL, '["FJ-29ULRA2HMT"]', 'LLM_GEN', 'SK032005', 2, 2, NULL),
  ('SK032335', '主从复制与高可用架构', '["主从复制","高可用"]', 'SKILL', NULL, '["FJ-29ULRA2HMT"]', 'LLM_GEN', 'SK032005', 2, 2, NULL),
  ('SK032336', '分库分表与数据迁移', '["分库分表"]', 'SKILL', NULL, '["FJ-29ULRA2HMT"]', 'LLM_GEN', 'SK032005', 2, 2, NULL),
  ('SK032337', '数据库权限与安全管控', '["数据库安全"]', 'SKILL', NULL, '["FJ-29ULRA2HMT"]', 'LLM_GEN', 'SK032005', 2, 2, NULL),
  ('SK032338', '容量与性能监控调优', '["容量监控"]', 'SKILL', NULL, '["FJ-29ULRA2HMT"]', 'LLM_GEN', 'SK032005', 2, 2, NULL),
  ('SK032339', '数据归档与清理策略', '["数据归档"]', 'SKILL', NULL, '["FJ-29ULRA2HMT"]', 'LLM_GEN', 'SK032005', 2, 2, NULL),
  ('SK032340', '索引设计与优化', '["索引设计"]', 'SKILL', NULL, '["FJ-29ULRA2HMT"]', 'LLM_GEN', 'SK032005', 2, 2, NULL),
  ('SK032341', '数据库故障应急处理', '["数据库应急"]', 'SKILL', NULL, '["FJ-29ULRA2HMT"]', 'LLM_GEN', 'SK032005', 2, 2, NULL),
  ('SK032342', '慢日志分析', '["慢查询日志分析"]', 'SKILL', NULL, '["FJ-29ULRA2HMT"]', 'LLM_GEN', 'SK032005', 2, 2, NULL),
  ('SK032343', '数据订正操作', '["数据订正"]', 'SKILL', NULL, '["FJ-29ULRA2HMT"]', 'LLM_GEN', 'SK032005', 2, 2, NULL),
  ('SK032344', '库表结构变更管控', '["DDL变更管控"]', 'SKILL', NULL, '["FJ-29ULRA2HMT"]', 'LLM_GEN', 'SK032005', 2, 2, NULL),
  ('SK032345', '读写分离路由配置', '["读写分离"]', 'SKILL', NULL, '["FJ-29ULRA2HMT"]', 'LLM_GEN', 'SK032005', 2, 2, NULL),
  ('SK032346', '双活与容灾建设', '["容灾建设"]', 'SKILL', NULL, '["FJ-29ULRA2HMT"]', 'LLM_GEN', 'SK032005', 2, 2, NULL),
  ('SK032347', '数据变更窗口与审批', '["变更审批"]', 'SKILL', NULL, '["FJ-29ULRA2HMT"]', 'LLM_GEN', 'SK032005', 2, 2, NULL),
  ('SK032348', 'Shell自动化脚本', '["运维脚本"]', 'SKILL', NULL, '["FJ-29ULRA2HMT"]', 'LLM_GEN', 'SK032006', 2, 2, NULL),
  ('EXP032349', '有核心库高可用运维经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["维护过核心生产库","有故障应急与恢复案例"]}', '["FJ-29ULRA2HMT"]', 'LLM_GEN', 'SK032005', 2, 2, NULL));
COMMIT;
-- [REVIEW] SK032332 数据库安装与版本升级 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032333 SQL审核与慢查询治理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032334 数据库备份恢复与演练 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032335 主从复制与高可用架构 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032336 分库分表与数据迁移 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032337 数据库权限与安全管控 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032338 容量与性能监控调优 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032339 数据归档与清理策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032340 索引设计与优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032341 数据库故障应急处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032342 慢日志分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032343 数据订正操作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032344 库表结构变更管控 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032345 读写分离路由配置 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032346 双活与容灾建设 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032347 数据变更窗口与审批 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032348 Shell自动化脚本 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP032349 有核心库高可用运维经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-004 计算机软件 × 职位 数据开发（职位码: 51-EFFTP1NLQ）| 2026-11-29 | 编码区间 SK032021~SK032022 | 来源清单 - | 覆盖: 新建17词复用4词，数仓与大数据管道 | 缺口: 湖仓一体深度留专岗
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK032021', '数据工程与分析', '[]', 'SKILL', NULL, '["51-EFFTP1NLQ"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK032351', 'ETL流程开发', '["ETL开发"]', 'SKILL', NULL, '["51-EFFTP1NLQ"]', 'LLM_GEN', 'SK032021', 2, 2, NULL),
  ('SK032022', '数据仓库建模', '["数仓建模","维度建模"]', 'SKILL', NULL, '["51-EFFTP1NLQ"]', 'LLM_GEN', 'SK032021', 2, 2, NULL),
  ('SK032352', '调度任务开发与运维', '["调度开发"]', 'SKILL', NULL, '["51-EFFTP1NLQ"]', 'LLM_GEN', 'SK032021', 2, 2, NULL),
  ('SK032353', 'Hive与大数据SQL开发', '["大数据SQL"]', 'SKILL', NULL, '["51-EFFTP1NLQ"]', 'LLM_GEN', 'SK032021', 2, 2, NULL),
  ('SK032354', '数据质量校验与治理', '["数据质量治理"]', 'SKILL', NULL, '["51-EFFTP1NLQ"]', 'LLM_GEN', 'SK032021', 2, 2, NULL),
  ('SK032355', '实时数据管道开发', '["实时管道"]', 'SKILL', NULL, '["51-EFFTP1NLQ"]', 'LLM_GEN', 'SK032021', 2, 2, NULL),
  ('SK032356', '数据集市与指标口径管理', '["指标口径"]', 'SKILL', NULL, '["51-EFFTP1NLQ"]', 'LLM_GEN', 'SK032021', 2, 2, NULL),
  ('SK032357', '元数据与血缘管理', '["血缘管理"]', 'SKILL', NULL, '["51-EFFTP1NLQ"]', 'LLM_GEN', 'SK032021', 2, 2, NULL),
  ('SK032358', 'Spark作业开发与调优', '["Spark调优"]', 'SKILL', NULL, '["51-EFFTP1NLQ"]', 'LLM_GEN', 'SK032021', 2, 2, NULL),
  ('SK032359', '维度表与事实表设计', '["维度表设计","事实表设计"]', 'SKILL', NULL, '["51-EFFTP1NLQ"]', 'LLM_GEN', 'SK032021', 2, 2, NULL),
  ('SK032360', '任务依赖与基线保障', '["基线保障"]', 'SKILL', NULL, '["51-EFFTP1NLQ"]', 'LLM_GEN', 'SK032021', 2, 2, NULL),
  ('SK032361', '数据回刷与补数', '["补数回刷"]', 'SKILL', NULL, '["51-EFFTP1NLQ"]', 'LLM_GEN', 'SK032021', 2, 2, NULL),
  ('SK032362', 'OLAP引擎查询优化', '["OLAP优化"]', 'SKILL', NULL, '["51-EFFTP1NLQ"]', 'LLM_GEN', 'SK032021', 2, 2, NULL),
  ('TOL032363', '数据同步工具使用', '["数据集成工具"]', 'TOOL', NULL, '["51-EFFTP1NLQ"]', 'LLM_GEN', 'SK032021', 2, 2, NULL),
  ('TOL032364', '调度平台工具', '["任务调度平台"]', 'TOOL', NULL, '["51-EFFTP1NLQ"]', 'LLM_GEN', 'SK032021', 2, 2, NULL),
  ('EXP032365', '有数仓分层建设与指标交付经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["参与过数仓分层建设","有核心指标交付记录"]}', '["51-EFFTP1NLQ"]', 'LLM_GEN', 'SK032021', 2, 2, NULL));
COMMIT;
-- [REVIEW] SK032021 数据工程与分析 | 结构根节点 LLM_GEN 待人工补充来源
-- [REVIEW] SK032351 ETL流程开发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032022 数据仓库建模 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032352 调度任务开发与运维 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032353 Hive与大数据SQL开发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032354 数据质量校验与治理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032355 实时数据管道开发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032356 数据集市与指标口径管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032357 元数据与血缘管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032358 Spark作业开发与调优 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032359 维度表与事实表设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032360 任务依赖与基线保障 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032361 数据回刷与补数 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032362 OLAP引擎查询优化 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL032363 数据同步工具使用 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL032364 调度平台工具 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP032365 有数仓分层建设与指标交付经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-004 计算机软件 × 职位 数据挖掘（职位码: 51-1FU67BHELW）| 2026-11-29 | 编码区间 无新建（全量复用） | 来源清单 - | 覆盖: 新建16词复用4词，挖掘建模与专题分析 | 缺口: 图挖掘方向留专岗
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK032366', '数据挖掘建模', '["挖掘建模"]', 'SKILL', NULL, '["51-1FU67BHELW"]', 'LLM_GEN', 'SK032021', 2, 2, NULL),
  ('SK032367', '用户分群与标签体系', '["标签体系"]', 'SKILL', NULL, '["51-1FU67BHELW"]', 'LLM_GEN', 'SK032021', 2, 2, NULL),
  ('SK032368', '关联规则与频繁模式挖掘', '["关联规则"]', 'SKILL', NULL, '["51-1FU67BHELW"]', 'LLM_GEN', 'SK032021', 2, 2, NULL),
  ('SK032369', '异常检测', '[]', 'SKILL', NULL, '["51-1FU67BHELW"]', 'LLM_GEN', 'SK032021', 2, 2, NULL),
  ('SK032370', '预测模型与时间序列', '["时间序列预测"]', 'SKILL', NULL, '["51-1FU67BHELW"]', 'LLM_GEN', 'SK032021', 2, 2, NULL),
  ('SK032371', '数据探索与可视化分析', '["探索分析"]', 'SKILL', NULL, '["51-1FU67BHELW"]', 'LLM_GEN', 'SK032021', 2, 2, NULL),
  ('SK032372', '挖掘专题立项与汇报', '["专题汇报"]', 'SKILL', NULL, '["51-1FU67BHELW"]', 'LLM_GEN', 'SK032021', 2, 2, NULL),
  ('SK032373', '采样与模拟数据生成', '["采样设计"]', 'SKILL', NULL, '["51-1FU67BHELW"]', 'LLM_GEN', 'SK032021', 2, 2, NULL),
  ('SK032374', '特征筛选与稳定性监控', '["特征稳定性"]', 'SKILL', NULL, '["51-1FU67BHELW"]', 'LLM_GEN', 'SK032021', 2, 2, NULL),
  ('SK032375', '挖掘结果可视化交付', '["可视化交付"]', 'SKILL', NULL, '["51-1FU67BHELW"]', 'LLM_GEN', 'SK032021', 2, 2, NULL),
  ('SK032376', '数据隐私与合规处理', '["数据合规处理"]', 'SKILL', NULL, '["51-1FU67BHELW"]', 'LLM_GEN', 'SK032021', 2, 2, NULL),
  ('TOL032377', 'BI看板搭建', '["BI看板","数据看板"]', 'TOOL', NULL, '["51-1FU67BHELW"]', 'LLM_GEN', 'SK032013', 2, 2, NULL),
  ('TOL032378', 'Excel数据透视分析', '["透视表","Excel"]', 'TOOL', NULL, '["51-1FU67BHELW"]', 'LLM_GEN', 'SK032013', 2, 2, NULL),
  ('EXP032379', '有数据挖掘专题驱动业务经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["有挖掘专题落地并带来业务价值"]}', '["51-1FU67BHELW"]', 'LLM_GEN', 'SK032021', 2, 2, NULL),
  ('SK032380', '假设检验与显著性判断', '["假设检验"]', 'SKILL', NULL, '["51-1FU67BHELW"]', 'LLM_GEN', 'SK032021', 2, 2, NULL),
  ('SK032381', '挖掘流程文档沉淀', '["流程沉淀"]', 'SKILL', NULL, '["51-1FU67BHELW"]', 'LLM_GEN', 'SK032021', 2, 2, NULL));
COMMIT;
-- [REVIEW] SK032366 数据挖掘建模 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032367 用户分群与标签体系 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032368 关联规则与频繁模式挖掘 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032369 异常检测 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032370 预测模型与时间序列 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032371 数据探索与可视化分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032372 挖掘专题立项与汇报 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032373 采样与模拟数据生成 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032374 特征筛选与稳定性监控 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032375 挖掘结果可视化交付 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032376 数据隐私与合规处理 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL032377 BI看板搭建 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL032378 Excel数据透视分析 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP032379 有数据挖掘专题驱动业务经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032380 假设检验与显著性判断 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032381 挖掘流程文档沉淀 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-004 计算机软件 × 职位 架构师（职位码: 51-M9BMN9CI5）| 2026-11-29 | 编码区间 SK032023~SK032025 | 来源清单 - | 覆盖: 新建22词复用0词，系统架构设计与治理 | 缺口: 行业架构细节留专岗
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK032023', '技术管理与协同', '[]', 'SKILL', NULL, '["51-M9BMN9CI5"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK032383', '系统架构设计与技术选型', '["架构设计","技术选型"]', 'SKILL', NULL, '["51-M9BMN9CI5"]', 'LLM_GEN', 'SK032023', 2, 2, NULL),
  ('SK032384', '高可用与容灾架构设计', '["高可用架构"]', 'SKILL', NULL, '["51-M9BMN9CI5"]', 'LLM_GEN', 'SK032023', 2, 2, NULL),
  ('SK032385', '微服务拆分与边界设计', '["服务拆分"]', 'SKILL', NULL, '["51-M9BMN9CI5"]', 'LLM_GEN', 'SK032023', 2, 2, NULL),
  ('SK032386', '架构容量规划', '[]', 'SKILL', NULL, '["51-M9BMN9CI5"]', 'LLM_GEN', 'SK032023', 2, 2, NULL),
  ('SK032387', '数据架构与存储选型', '["存储选型"]', 'SKILL', NULL, '["51-M9BMN9CI5"]', 'LLM_GEN', 'SK032023', 2, 2, NULL),
  ('SK032388', '架构评审与技术债务管理', '["架构评审","技术债"]', 'SKILL', NULL, '["51-M9BMN9CI5"]', 'LLM_GEN', 'SK032023', 2, 2, NULL),
  ('SK032389', '安全架构设计', '["安全架构"]', 'SKILL', NULL, '["51-M9BMN9CI5"]', 'LLM_GEN', 'SK032023', 2, 2, NULL),
  ('SK032390', '技术标准与规范制定', '["规范制定"]', 'SKILL', NULL, '["51-M9BMN9CI5"]', 'LLM_GEN', 'SK032023', 2, 2, NULL),
  ('SK032391', '核心疑难问题攻关', '["技术攻关"]', 'SKILL', NULL, '["51-M9BMN9CI5"]', 'LLM_GEN', 'SK032023', 2, 2, NULL),
  ('SK032392', '新技术调研与引入决策', '["技术引入"]', 'SKILL', NULL, '["51-M9BMN9CI5"]', 'LLM_GEN', 'SK032023', 2, 2, NULL),
  ('SK032393', '架构文档与方案宣讲', '["方案宣讲"]', 'SKILL', NULL, '["51-M9BMN9CI5"]', 'LLM_GEN', 'SK032023', 2, 2, NULL),
  ('SK032394', '高并发架构设计', '["高并发架构"]', 'SKILL', NULL, '["51-M9BMN9CI5"]', 'LLM_GEN', 'SK032023', 2, 2, NULL),
  ('SK032024', '领域驱动设计', '[]', 'SKILL', NULL, '["51-M9BMN9CI5"]', 'LLM_GEN', 'SK032023', 2, 2, NULL),
  ('SK032395', '接口契约与开放平台设计', '["开放平台设计"]', 'SKILL', NULL, '["51-M9BMN9CI5"]', 'LLM_GEN', 'SK032023', 2, 2, NULL),
  ('SK032396', '多租户架构设计', '["多租户架构"]', 'SKILL', NULL, '["51-M9BMN9CI5"]', 'LLM_GEN', 'SK032023', 2, 2, NULL),
  ('SK032397', '升级与平滑迁移方案', '["平滑迁移方案"]', 'SKILL', NULL, '["51-M9BMN9CI5"]', 'LLM_GEN', 'SK032023', 2, 2, NULL),
  ('SK032398', '成本与资源效率架构', '["资源效率"]', 'SKILL', NULL, '["51-M9BMN9CI5"]', 'LLM_GEN', 'SK032023', 2, 2, NULL),
  ('SK032399', '中间件选型与治理', '["中间件治理"]', 'SKILL', NULL, '["51-M9BMN9CI5"]', 'LLM_GEN', 'SK032023', 2, 2, NULL),
  ('SK032025', '电商技术与系统', '[]', 'SKILL', NULL, '["51-M9BMN9CI5"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK032401', '跨团队技术协同', '["技术协同","联调排期"]', 'SKILL', NULL, '["51-M9BMN9CI5"]', 'LLM_GEN', 'SK032025', 2, 2, NULL),
  ('EXP032402', '有大型系统架构主导经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["主导过大型系统架构设计","有落地与演进案例"]}', '["51-M9BMN9CI5"]', 'LLM_GEN', 'SK032023', 2, 2, NULL));
COMMIT;
-- [REVIEW] SK032023 技术管理与协同 | 结构根节点 LLM_GEN 待人工补充来源
-- [REVIEW] SK032383 系统架构设计与技术选型 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032384 高可用与容灾架构设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032385 微服务拆分与边界设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032386 架构容量规划 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032387 数据架构与存储选型 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032388 架构评审与技术债务管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032389 安全架构设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032390 技术标准与规范制定 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032391 核心疑难问题攻关 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032392 新技术调研与引入决策 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032393 架构文档与方案宣讲 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032394 高并发架构设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032024 领域驱动设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032395 接口契约与开放平台设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032396 多租户架构设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032397 升级与平滑迁移方案 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032398 成本与资源效率架构 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032399 中间件选型与治理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032025 电商技术与系统 | 结构根节点 LLM_GEN 待人工补充来源
-- [REVIEW] SK032401 跨团队技术协同 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP032402 有大型系统架构主导经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-004 计算机软件 × 职位 配置管理（职位码: CZ-FNK6M3A3T）| 2026-11-29 | 编码区间 无新建（全量复用） | 来源清单 - | 覆盖: 新建14词复用6词，配置管理与构建发布 | 缺口: 多端构建矩阵留专岗
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK032403', '代码分支与合并策略管理', '["分支管理"]', 'SKILL', NULL, '["CZ-FNK6M3A3T"]', 'LLM_GEN', 'SK032003', 2, 2, NULL),
  ('SK032404', '构建与发布流水线维护', '["构建发布维护"]', 'SKILL', NULL, '["CZ-FNK6M3A3T"]', 'LLM_GEN', 'SK032003', 2, 2, NULL),
  ('SK032405', '版本基线与标签管理', '["基线管理"]', 'SKILL', NULL, '["CZ-FNK6M3A3T"]', 'LLM_GEN', 'SK032003', 2, 2, NULL),
  ('SK032406', '配置项与参数管理', '["参数配置"]', 'SKILL', NULL, '["CZ-FNK6M3A3T"]', 'LLM_GEN', 'SK032003', 2, 2, NULL),
  ('SK032407', '构建故障排查与修复', '["构建排障"]', 'SKILL', NULL, '["CZ-FNK6M3A3T"]', 'LLM_GEN', 'SK032003', 2, 2, NULL),
  ('SK032408', '制品库与依赖源管理', '["制品库管理"]', 'SKILL', NULL, '["CZ-FNK6M3A3T"]', 'LLM_GEN', 'SK032003', 2, 2, NULL),
  ('SK032409', '环境隔离与多环境发布', '["多环境发布"]', 'SKILL', NULL, '["CZ-FNK6M3A3T"]', 'LLM_GEN', 'SK032003', 2, 2, NULL),
  ('SK032410', '发布回滚与应急', '["发布回滚"]', 'SKILL', NULL, '["CZ-FNK6M3A3T"]', 'LLM_GEN', 'SK032003', 2, 2, NULL),
  ('SK032411', '多仓库代码同步', '["多仓库同步"]', 'SKILL', NULL, '["CZ-FNK6M3A3T"]', 'LLM_GEN', 'SK032003', 2, 2, NULL),
  ('SK032412', '环境基线快照', '["基线快照"]', 'SKILL', NULL, '["CZ-FNK6M3A3T"]', 'LLM_GEN', 'SK032003', 2, 2, NULL),
  ('SK032413', '制品版本追溯', '["版本追溯"]', 'SKILL', NULL, '["CZ-FNK6M3A3T"]', 'LLM_GEN', 'SK032003', 2, 2, NULL),
  ('SK032414', '构建加速与缓存优化', '["构建加速"]', 'SKILL', NULL, '["CZ-FNK6M3A3T"]', 'LLM_GEN', 'SK032003', 2, 2, NULL),
  ('SK032415', '配置审计与合规检查', '["配置审计"]', 'SKILL', NULL, '["CZ-FNK6M3A3T"]', 'LLM_GEN', 'SK032003', 2, 2, NULL),
  ('EXP032416', '有大型团队配置管理与发布支撑经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["支撑过50人以上团队构建发布","有流程改进案例"]}', '["CZ-FNK6M3A3T"]', 'LLM_GEN', 'SK032003', 2, 2, NULL));
COMMIT;
-- [REVIEW] SK032403 代码分支与合并策略管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032404 构建与发布流水线维护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032405 版本基线与标签管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032406 配置项与参数管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032407 构建故障排查与修复 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032408 制品库与依赖源管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032409 环境隔离与多环境发布 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032410 发布回滚与应急 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032411 多仓库代码同步 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032412 环境基线快照 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032413 制品版本追溯 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032414 构建加速与缓存优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032415 配置审计与合规检查 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP032416 有大型团队配置管理与发布支撑经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-004 计算机软件 × 职位 技术文档工程师（职位码: 51-LSPM8WURI）| 2026-11-29 | 编码区间 无新建（全量复用） | 来源清单 [970000005] 计算机程序设计员国家职业技能标准（2022年版） | 人力资源社会保障部办公厅 工业和信息化部办公厅 | https://www.softline.org.cn/Attachment/Files?p=2022/10/28/0e247094-23fc-429b-a00b-87228a018892.pdf | 覆盖: 新建16词复用4词，开发者与产品文档体系 | 缺口: 国际化本地化留专岗
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK032417', '技术文档编写与结构化', '["文档编写"]', 'SKILL', NULL, '["51-LSPM8WURI"]', 'STANDARD', 'SK032003', 2, 2, '[970000005]'),
  ('SK032418', 'API文档与示例维护', '["API文档"]', 'SKILL', NULL, '["51-LSPM8WURI"]', 'LLM_GEN', 'SK032003', 2, 2, NULL),
  ('SK032419', '产品手册与帮助中心内容', '["产品手册"]', 'SKILL', NULL, '["51-LSPM8WURI"]', 'LLM_GEN', 'SK032003', 2, 2, NULL),
  ('SK032420', '图表与流程图绘制', '["流程图绘制"]', 'SKILL', NULL, '["51-LSPM8WURI"]', 'LLM_GEN', 'SK032003', 2, 2, NULL),
  ('SK032421', '文档版本与评审流程', '["文档评审"]', 'SKILL', NULL, '["51-LSPM8WURI"]', 'LLM_GEN', 'SK032003', 2, 2, NULL),
  ('SK032422', '术语表与写作规范', '["术语管理"]', 'SKILL', NULL, '["51-LSPM8WURI"]', 'LLM_GEN', 'SK032003', 2, 2, NULL),
  ('SK032423', '面向开发者的接入指南', '["接入指南"]', 'SKILL', NULL, '["51-LSPM8WURI"]', 'LLM_GEN', 'SK032003', 2, 2, NULL),
  ('TOL032424', '文档站点与发布工具', '["文档站点工具"]', 'TOOL', NULL, '["51-LSPM8WURI"]', 'LLM_GEN', 'SK032003', 2, 2, NULL),
  ('SK032425', '用户反馈收集与文档改进', '["文档改进"]', 'SKILL', NULL, '["51-LSPM8WURI"]', 'LLM_GEN', 'SK032003', 2, 2, NULL),
  ('SK032426', '文档信息架构设计', '["信息架构设计"]', 'SKILL', NULL, '["51-LSPM8WURI"]', 'LLM_GEN', 'SK032003', 2, 2, NULL),
  ('SK032427', '帮助内容搜索优化', '["帮助内容优化"]', 'SKILL', NULL, '["51-LSPM8WURI"]', 'LLM_GEN', 'SK032003', 2, 2, NULL),
  ('SK032428', '视频教程脚本编写', '["教程脚本"]', 'SKILL', NULL, '["51-LSPM8WURI"]', 'LLM_GEN', 'SK032003', 2, 2, NULL),
  ('SK032429', '社区问答运营支持', '["问答运营支持"]', 'SKILL', NULL, '["51-LSPM8WURI"]', 'LLM_GEN', 'SK032003', 2, 2, NULL),
  ('SK032430', '文档满意度调研', '["满意度调研"]', 'SKILL', NULL, '["51-LSPM8WURI"]', 'LLM_GEN', 'SK032003', 2, 2, NULL),
  ('EXP032431', '有开发者文档体系搭建经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["从0搭建过开发者文档体系","有使用率或满意度数据"]}', '["51-LSPM8WURI"]', 'LLM_GEN', 'SK032003', 2, 2, NULL),
  ('SK032432', '发版说明与变更记录维护', '["发版说明"]', 'SKILL', NULL, '["51-LSPM8WURI"]', 'LLM_GEN', 'SK032003', 2, 2, NULL));
COMMIT;
-- [REVIEW] SK032418 API文档与示例维护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032419 产品手册与帮助中心内容 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032420 图表与流程图绘制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032421 文档版本与评审流程 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032422 术语表与写作规范 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032423 面向开发者的接入指南 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL032424 文档站点与发布工具 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032425 用户反馈收集与文档改进 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032426 文档信息架构设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032427 帮助内容搜索优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032428 视频教程脚本编写 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032429 社区问答运营支持 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032430 文档满意度调研 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP032431 有开发者文档体系搭建经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032432 发版说明与变更记录维护 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-004 计算机软件 × 职位 技术支持工程师（职位码: LI-19TJILTM13）| 2026-11-29 | 编码区间 SK032026~SK032028 | 来源清单 - | 覆盖: 新建18词复用4词，客户技术问题受理与攻坚 | 缺口: 硬件支持留专岗
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK032026', '客户交付与支持', '[]', 'SKILL', NULL, '["LI-19TJILTM13"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK032434', '客户技术问题受理与诊断', '["问题诊断"]', 'SKILL', NULL, '["LI-19TJILTM13"]', 'LLM_GEN', 'SK032026', 2, 2, NULL),
  ('SK032435', '远程支持与现场支持', '["远程支持"]', 'SKILL', NULL, '["LI-19TJILTM13"]', 'LLM_GEN', 'SK032026', 2, 2, NULL),
  ('SK032436', '工单记录与SLA跟进', '["SLA跟进"]', 'SKILL', NULL, '["LI-19TJILTM13"]', 'LLM_GEN', 'SK032026', 2, 2, NULL),
  ('SK032437', '故障复现与升级研发', '["问题升级"]', 'SKILL', NULL, '["LI-19TJILTM13"]', 'LLM_GEN', 'SK032026', 2, 2, NULL),
  ('SK032438', '版本升级与补丁部署', '["补丁部署"]', 'SKILL', NULL, '["LI-19TJILTM13"]', 'LLM_GEN', 'SK032026', 2, 2, NULL),
  ('SK032439', '客户培训与使用指导', '["客户培训"]', 'SKILL', NULL, '["LI-19TJILTM13"]', 'LLM_GEN', 'SK032026', 2, 2, NULL),
  ('SK032440', '二线问题攻坚', '["二线攻坚"]', 'SKILL', NULL, '["LI-19TJILTM13"]', 'LLM_GEN', 'SK032026', 2, 2, NULL),
  ('SK032441', '客户巡检与健康报告', '["健康报告"]', 'SKILL', NULL, '["LI-19TJILTM13"]', 'LLM_GEN', 'SK032026', 2, 2, NULL),
  ('SK032442', '应急工单调度', '["工单调度"]', 'SKILL', NULL, '["LI-19TJILTM13"]', 'LLM_GEN', 'SK032026', 2, 2, NULL),
  ('SK032443', '部署脚本编写', '["部署脚本"]', 'SKILL', NULL, '["LI-19TJILTM13"]', 'LLM_GEN', 'SK032026', 2, 2, NULL),
  ('SK032444', '常见问题话术沉淀', '["话术沉淀"]', 'SKILL', NULL, '["LI-19TJILTM13"]', 'LLM_GEN', 'SK032026', 2, 2, NULL),
  ('SK032027', '服务满意度回访', '["满意度回访"]', 'SKILL', NULL, '["LI-19TJILTM13"]', 'LLM_GEN', 'SK032026', 2, 2, NULL),
  ('SK032445', '服务报告与复盘输出', '["服务报告"]', 'SKILL', NULL, '["LI-19TJILTM13"]', 'LLM_GEN', 'SK032026', 2, 2, NULL),
  ('SK032446', '客户环境配置核查', '["环境核查"]', 'SKILL', NULL, '["LI-19TJILTM13"]', 'LLM_GEN', 'SK032026', 2, 2, NULL),
  ('SK032028', '客户服务与售后', '[]', 'SKILL', NULL, '["LI-19TJILTM13"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK032448', '知识库与FAQ维护', '["FAQ维护","知识库"]', 'SKILL', NULL, '["LI-19TJILTM13"]', 'LLM_GEN', 'SK032028', 2, 2, NULL),
  ('EXP032449', '有客户现场排障与交付验收经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["有客户现场排障经历","有SLA达标记录"]}', '["LI-19TJILTM13"]', 'LLM_GEN', 'SK032026', 2, 2, NULL));
COMMIT;
-- [REVIEW] SK032026 客户交付与支持 | 结构根节点 LLM_GEN 待人工补充来源
-- [REVIEW] SK032434 客户技术问题受理与诊断 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032435 远程支持与现场支持 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032436 工单记录与SLA跟进 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032437 故障复现与升级研发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032438 版本升级与补丁部署 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032439 客户培训与使用指导 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032440 二线问题攻坚 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032441 客户巡检与健康报告 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032442 应急工单调度 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032443 部署脚本编写 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032444 常见问题话术沉淀 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032027 服务满意度回访 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032445 服务报告与复盘输出 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032446 客户环境配置核查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032028 客户服务与售后 | 结构根节点 LLM_GEN 待人工补充来源
-- [REVIEW] SK032448 知识库与FAQ维护 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP032449 有客户现场排障与交付验收经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-004 计算机软件 × 职位 售前技术支持（职位码: FJ-WMQ81XR4Q）| 2026-11-29 | 编码区间 SK032029~SK032029 | 来源清单 - | 覆盖: 新建19词复用2词，售前方案与POC验证 | 缺口: 行业解决方案深钻留专岗
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK032450', '技术方案与标书编写', '["标书编写"]', 'SKILL', NULL, '["FJ-WMQ81XR4Q"]', 'LLM_GEN', 'SK032026', 2, 2, NULL),
  ('SK032451', '产品演示与POC测试', '["POC测试"]', 'SKILL', NULL, '["FJ-WMQ81XR4Q"]', 'LLM_GEN', 'SK032026', 2, 2, NULL),
  ('SK032452', '客户需求调研与方案匹配', '["需求调研"]', 'SKILL', NULL, '["FJ-WMQ81XR4Q"]', 'LLM_GEN', 'SK032026', 2, 2, NULL),
  ('SK032453', '投标答疑与技术澄清', '["技术澄清"]', 'SKILL', NULL, '["FJ-WMQ81XR4Q"]', 'LLM_GEN', 'SK032026', 2, 2, NULL),
  ('SK032454', '竞品技术对比分析', '["竞品对比"]', 'SKILL', NULL, '["FJ-WMQ81XR4Q"]', 'LLM_GEN', 'SK032026', 2, 2, NULL),
  ('SK032455', '报价配合与工作量评估', '["工作量评估"]', 'SKILL', NULL, '["FJ-WMQ81XR4Q"]', 'LLM_GEN', 'SK032026', 2, 2, NULL),
  ('SK032456', '与研发的可行性评估', '["可行性评估"]', 'SKILL', NULL, '["FJ-WMQ81XR4Q"]', 'LLM_GEN', 'SK032026', 2, 2, NULL),
  ('SK032457', '演示环境准备', '["演示环境"]', 'SKILL', NULL, '["FJ-WMQ81XR4Q"]', 'LLM_GEN', 'SK032026', 2, 2, NULL),
  ('SK032458', '行业解决方案讲解', '["方案讲解"]', 'SKILL', NULL, '["FJ-WMQ81XR4Q"]', 'LLM_GEN', 'SK032026', 2, 2, NULL),
  ('SK032459', '需求范围与边界界定', '["范围界定"]', 'SKILL', NULL, '["FJ-WMQ81XR4Q"]', 'LLM_GEN', 'SK032026', 2, 2, NULL),
  ('SK032460', '竞标技术方案答辩', '["方案答辩"]', 'SKILL', NULL, '["FJ-WMQ81XR4Q"]', 'LLM_GEN', 'SK032026', 2, 2, NULL),
  ('SK032461', '产品路线沟通', '[]', 'SKILL', NULL, '["FJ-WMQ81XR4Q"]', 'LLM_GEN', 'SK032026', 2, 2, NULL),
  ('SK032462', '试点项目跟进', '["试点跟进"]', 'SKILL', NULL, '["FJ-WMQ81XR4Q"]', 'LLM_GEN', 'SK032026', 2, 2, NULL),
  ('SK032463', '商机技术支持协同', '["商机协同"]', 'SKILL', NULL, '["FJ-WMQ81XR4Q"]', 'LLM_GEN', 'SK032026', 2, 2, NULL),
  ('SK032029', '渠道分销与B端销售', '[]', 'SKILL', NULL, '["FJ-WMQ81XR4Q"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK032465', '大客户销售话术与方案', '["大客户方案"]', 'SKILL', NULL, '["FJ-WMQ81XR4Q"]', 'LLM_GEN', 'SK032029', 2, 2, NULL),
  ('SK032466', 'B端客户需求诊断', '["需求诊断"]', 'SKILL', NULL, '["FJ-WMQ81XR4Q"]', 'LLM_GEN', 'SK032029', 2, 2, NULL),
  ('EXP032467', '有售前方案中标与POC经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["有售前中标项目","有POC交付经历"]}', '["FJ-WMQ81XR4Q"]', 'LLM_GEN', 'SK032026', 2, 2, NULL),
  ('SK032468', '客户高层汇报支持', '["高层汇报支持"]', 'SKILL', NULL, '["FJ-WMQ81XR4Q"]', 'LLM_GEN', 'SK032026', 2, 2, NULL));
COMMIT;
-- [REVIEW] SK032450 技术方案与标书编写 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032451 产品演示与POC测试 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032452 客户需求调研与方案匹配 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032453 投标答疑与技术澄清 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032454 竞品技术对比分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032455 报价配合与工作量评估 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032456 与研发的可行性评估 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032457 演示环境准备 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032458 行业解决方案讲解 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032459 需求范围与边界界定 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032460 竞标技术方案答辩 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032461 产品路线沟通 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032462 试点项目跟进 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032463 商机技术支持协同 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032029 渠道分销与B端销售 | 结构根节点 LLM_GEN 待人工补充来源
-- [REVIEW] SK032465 大客户销售话术与方案 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032466 B端客户需求诊断 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP032467 有售前方案中标与POC经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032468 客户高层汇报支持 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-004 计算机软件 × 职位 实施工程师（职位码: FJ-9VTOBXUS8）| 2026-11-29 | 编码区间 无新建（全量复用） | 来源清单 - | 覆盖: 新建16词复用4词，客户现场交付与上线 | 缺口: 复杂集成留专岗
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK032469', '系统安装部署与初始化', '["系统部署"]', 'SKILL', NULL, '["FJ-9VTOBXUS8"]', 'LLM_GEN', 'SK032026', 2, 2, NULL),
  ('SK032470', '客户数据迁移与核对', '["数据迁移核对"]', 'SKILL', NULL, '["FJ-9VTOBXUS8"]', 'LLM_GEN', 'SK032026', 2, 2, NULL),
  ('SK032471', '参数配置与流程适配', '["参数适配"]', 'SKILL', NULL, '["FJ-9VTOBXUS8"]', 'LLM_GEN', 'SK032026', 2, 2, NULL),
  ('SK032472', '用户培训与上线陪跑', '["上线陪跑"]', 'SKILL', NULL, '["FJ-9VTOBXUS8"]', 'LLM_GEN', 'SK032026', 2, 2, NULL),
  ('SK032473', '验收文档与签字交付', '["验收交付"]', 'SKILL', NULL, '["FJ-9VTOBXUS8"]', 'LLM_GEN', 'SK032026', 2, 2, NULL),
  ('SK032474', '二次配置与个性化调整', '["个性化配置"]', 'SKILL', NULL, '["FJ-9VTOBXUS8"]', 'LLM_GEN', 'SK032026', 2, 2, NULL),
  ('SK032475', '现场问题收集与反馈', '["问题收集"]', 'SKILL', NULL, '["FJ-9VTOBXUS8"]', 'LLM_GEN', 'SK032026', 2, 2, NULL),
  ('SK032476', '与项目经理的进度协同', '["进度协同"]', 'SKILL', NULL, '["FJ-9VTOBXUS8"]', 'LLM_GEN', 'SK032026', 2, 2, NULL),
  ('SK032477', '客户环境网络检查', '["网络检查"]', 'SKILL', NULL, '["FJ-9VTOBXUS8"]', 'LLM_GEN', 'SK032026', 2, 2, NULL),
  ('SK032478', '分支机构批量部署', '["批量部署"]', 'SKILL', NULL, '["FJ-9VTOBXUS8"]', 'LLM_GEN', 'SK032026', 2, 2, NULL),
  ('SK032479', '用户权限初始化', '["权限初始化"]', 'SKILL', NULL, '["FJ-9VTOBXUS8"]', 'LLM_GEN', 'SK032026', 2, 2, NULL),
  ('SK032480', '报表配置与模板导入', '["报表配置"]', 'SKILL', NULL, '["FJ-9VTOBXUS8"]', 'LLM_GEN', 'SK032026', 2, 2, NULL),
  ('SK032481', '第三方接口对接联调', '["接口对接联调"]', 'SKILL', NULL, '["FJ-9VTOBXUS8"]', 'LLM_GEN', 'SK032026', 2, 2, NULL),
  ('SK032482', '交付验收测试组织', '["验收测试组织"]', 'SKILL', NULL, '["FJ-9VTOBXUS8"]', 'LLM_GEN', 'SK032026', 2, 2, NULL),
  ('SK032483', '客户数据脱敏处理', '["数据脱敏"]', 'SKILL', NULL, '["FJ-9VTOBXUS8"]', 'LLM_GEN', 'SK032026', 2, 2, NULL),
  ('EXP032484', '有多个客户现场交付上线经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["独立完成多个客户现场交付","有验收通过记录"]}', '["FJ-9VTOBXUS8"]', 'LLM_GEN', 'SK032026', 2, 2, NULL));
COMMIT;
-- [REVIEW] SK032469 系统安装部署与初始化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032470 客户数据迁移与核对 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032471 参数配置与流程适配 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032472 用户培训与上线陪跑 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032473 验收文档与签字交付 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032474 二次配置与个性化调整 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032475 现场问题收集与反馈 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032476 与项目经理的进度协同 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032477 客户环境网络检查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032478 分支机构批量部署 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032479 用户权限初始化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032480 报表配置与模板导入 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032481 第三方接口对接联调 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032482 交付验收测试组织 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032483 客户数据脱敏处理 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP032484 有多个客户现场交付上线经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-004 计算机软件 × 职位 技术经理（职位码: 51-1NC9MPNEQN）| 2026-11-29 | 编码区间 无新建（全量复用） | 来源清单 - | 覆盖: 新建18词复用2词，研发团队与交付管理 | 缺口: 多团队治理留总监批次
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK032485', '研发团队目标与任务拆解', '["任务拆解"]', 'SKILL', NULL, '["51-1NC9MPNEQN"]', 'LLM_GEN', 'SK032023', 2, 2, NULL),
  ('SK032486', '技术排期与资源协调', '["技术排期"]', 'SKILL', NULL, '["51-1NC9MPNEQN"]', 'LLM_GEN', 'SK032023', 2, 2, NULL),
  ('SK032487', '代码质量管控与规范落地', '["质量管控"]', 'SKILL', NULL, '["51-1NC9MPNEQN"]', 'LLM_GEN', 'SK032023', 2, 2, NULL),
  ('SK032488', '研发流程与效能改进', '["效能改进"]', 'SKILL', NULL, '["51-1NC9MPNEQN"]', 'LLM_GEN', 'SK032023', 2, 2, NULL),
  ('SK032489', '招聘面试与技术评估', '["技术评估"]', 'SKILL', NULL, '["51-1NC9MPNEQN"]', 'LLM_GEN', 'SK032023', 2, 2, NULL),
  ('SK032490', '团队培养与梯队建设', '["梯队建设"]', 'SKILL', NULL, '["51-1NC9MPNEQN"]', 'LLM_GEN', 'SK032023', 2, 2, NULL),
  ('SK032491', '跨部门需求沟通与承诺管理', '["承诺管理"]', 'SKILL', NULL, '["51-1NC9MPNEQN"]', 'LLM_GEN', 'SK032023', 2, 2, NULL),
  ('SK032492', '风险识别与预案管理', '["风险预案"]', 'SKILL', NULL, '["51-1NC9MPNEQN"]', 'LLM_GEN', 'SK032023', 2, 2, NULL),
  ('SK032493', '需求评审与技术评估', '["需求技术评估"]', 'SKILL', NULL, '["51-1NC9MPNEQN"]', 'LLM_GEN', 'SK032023', 2, 2, NULL),
  ('SK032494', '项目进度跟踪与汇报', '["进度汇报"]', 'SKILL', NULL, '["51-1NC9MPNEQN"]', 'LLM_GEN', 'SK032023', 2, 2, NULL),
  ('SK032495', '需求承诺与变更控制', '["变更控制"]', 'SKILL', NULL, '["51-1NC9MPNEQN"]', 'LLM_GEN', 'SK032023', 2, 2, NULL),
  ('SK032496', '代码评审组织', '["评审组织"]', 'SKILL', NULL, '["51-1NC9MPNEQN"]', 'LLM_GEN', 'SK032023', 2, 2, NULL),
  ('SK032497', '线上值班与应急机制', '["应急机制"]', 'SKILL', NULL, '["51-1NC9MPNEQN"]', 'LLM_GEN', 'SK032023', 2, 2, NULL),
  ('SK032498', '技术方案把关', '["方案把关"]', 'SKILL', NULL, '["51-1NC9MPNEQN"]', 'LLM_GEN', 'SK032023', 2, 2, NULL),
  ('SK032499', '绩效评估与反馈', '["绩效反馈"]', 'SKILL', NULL, '["51-1NC9MPNEQN"]', 'LLM_GEN', 'SK032023', 2, 2, NULL),
  ('SK032500', '生产事故复盘与改进', '["事故复盘"]', 'SKILL', NULL, '["51-1NC9MPNEQN"]', 'LLM_GEN', 'SK032023', 2, 2, NULL),
  ('SK032501', '预算与外包协同', '["外包协同"]', 'SKILL', NULL, '["51-1NC9MPNEQN"]', 'LLM_GEN', 'SK032023', 2, 2, NULL),
  ('EXP032502', '有10人以上研发团队管理经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["管理过10人以上研发团队","有交付与质量改善记录"]}', '["51-1NC9MPNEQN"]', 'LLM_GEN', 'SK032023', 2, 2, NULL));
COMMIT;
-- [REVIEW] SK032485 研发团队目标与任务拆解 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032486 技术排期与资源协调 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032487 代码质量管控与规范落地 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032488 研发流程与效能改进 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032489 招聘面试与技术评估 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032490 团队培养与梯队建设 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032491 跨部门需求沟通与承诺管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032492 风险识别与预案管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032493 需求评审与技术评估 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032494 项目进度跟踪与汇报 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032495 需求承诺与变更控制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032496 代码评审组织 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032497 线上值班与应急机制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032498 技术方案把关 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032499 绩效评估与反馈 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032500 生产事故复盘与改进 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032501 预算与外包协同 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP032502 有10人以上研发团队管理经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-004 计算机软件 × 职位 技术总监（职位码: 51-1BS4KC2QWH）| 2026-11-29 | 编码区间 无新建（全量复用） | 来源清单 - | 覆盖: 新建16词复用4词，技术战略与组织治理 | 缺口: 集团级治理留CTO批次
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK032503', '技术战略与路线图规划', '["技术路线图"]', 'SKILL', NULL, '["51-1BS4KC2QWH"]', 'LLM_GEN', 'SK032023', 2, 2, NULL),
  ('SK032504', '研发组织设计与编制规划', '["组织设计"]', 'SKILL', NULL, '["51-1BS4KC2QWH"]', 'LLM_GEN', 'SK032023', 2, 2, NULL),
  ('SK032505', '架构治理与技术委员会', '["架构治理"]', 'SKILL', NULL, '["51-1BS4KC2QWH"]', 'LLM_GEN', 'SK032023', 2, 2, NULL),
  ('SK032506', '研发预算与投入产出管理', '["研发预算"]', 'SKILL', NULL, '["51-1BS4KC2QWH"]', 'LLM_GEN', 'SK032023', 2, 2, NULL),
  ('SK032507', '核心人才引进与保留', '["人才引进"]', 'SKILL', NULL, '["51-1BS4KC2QWH"]', 'LLM_GEN', 'SK032023', 2, 2, NULL),
  ('SK032508', '技术品牌与对外分享', '["技术品牌"]', 'SKILL', NULL, '["51-1BS4KC2QWH"]', 'LLM_GEN', 'SK032023', 2, 2, NULL),
  ('SK032509', '知识产权与专利布局', '["专利布局"]', 'SKILL', NULL, '["51-1BS4KC2QWH"]', 'LLM_GEN', 'SK032023', 2, 2, NULL),
  ('SK032510', '安全合规与数据合规管理', '["数据合规管理"]', 'SKILL', NULL, '["51-1BS4KC2QWH"]', 'LLM_GEN', 'SK032023', 2, 2, NULL),
  ('SK032511', '供应商与外购技术评估', '["外购评估"]', 'SKILL', NULL, '["51-1BS4KC2QWH"]', 'LLM_GEN', 'SK032023', 2, 2, NULL),
  ('SK032512', '并购技术整合', '["技术整合"]', 'SKILL', NULL, '["51-1BS4KC2QWH"]', 'LLM_GEN', 'SK032023', 2, 2, NULL),
  ('SK032513', '多团队协同研发机制', '["协同机制"]', 'SKILL', NULL, '["51-1BS4KC2QWH"]', 'LLM_GEN', 'SK032023', 2, 2, NULL),
  ('SK032514', '行业合规应对策略', '["合规应对策略"]', 'SKILL', NULL, '["51-1BS4KC2QWH"]', 'LLM_GEN', 'SK032023', 2, 2, NULL),
  ('SK032515', '技术债清理规划', '["技术债规划"]', 'SKILL', NULL, '["51-1BS4KC2QWH"]', 'LLM_GEN', 'SK032023', 2, 2, NULL),
  ('SK032516', '研发效能度量体系', '["效能度量体系"]', 'SKILL', NULL, '["51-1BS4KC2QWH"]', 'LLM_GEN', 'SK032023', 2, 2, NULL),
  ('EXP032517', '有百人级或事业部技术管理经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["管理过百人级或事业部研发","有组织建设案例"]}', '["51-1BS4KC2QWH"]', 'LLM_GEN', 'SK032023', 2, 2, NULL),
  ('SK032518', '跨区域研发协同', '["跨区域协同"]', 'SKILL', NULL, '["51-1BS4KC2QWH"]', 'LLM_GEN', 'SK032023', 2, 2, NULL));
COMMIT;
-- [REVIEW] SK032503 技术战略与路线图规划 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032504 研发组织设计与编制规划 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032505 架构治理与技术委员会 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032506 研发预算与投入产出管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032507 核心人才引进与保留 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032508 技术品牌与对外分享 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032509 知识产权与专利布局 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032510 安全合规与数据合规管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032511 供应商与外购技术评估 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032512 并购技术整合 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032513 多团队协同研发机制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032514 行业合规应对策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032515 技术债清理规划 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032516 研发效能度量体系 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP032517 有百人级或事业部技术管理经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032518 跨区域研发协同 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-004 计算机软件 × 职位 CTO（职位码: FJ-28V2K88R0N）| 2026-11-29 | 编码区间 无新建（全量复用） | 来源清单 - | 覆盖: 新建16词复用4词，公司级技术决策与生态 | 缺口: 上市公司治理留专岗
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK032519', '公司级技术愿景与战略', '["技术愿景"]', 'SKILL', NULL, '["FJ-28V2K88R0N"]', 'LLM_GEN', 'SK032023', 2, 2, NULL),
  ('SK032520', '产品技术融合决策', '["产品技术融合"]', 'SKILL', NULL, '["FJ-28V2K88R0N"]', 'LLM_GEN', 'SK032023', 2, 2, NULL),
  ('SK032521', '融资技术尽调支持', '["技术尽调"]', 'SKILL', NULL, '["FJ-28V2K88R0N"]', 'LLM_GEN', 'SK032023', 2, 2, NULL),
  ('SK032522', '技术合伙人级对外合作', '["对外技术合作"]', 'SKILL', NULL, '["FJ-28V2K88R0N"]', 'LLM_GEN', 'SK032023', 2, 2, NULL),
  ('SK032523', '创新技术引入与预研投入', '["预研投入"]', 'SKILL', NULL, '["FJ-28V2K88R0N"]', 'LLM_GEN', 'SK032023', 2, 2, NULL),
  ('SK032524', '核心系统稳定性问责与治理', '["稳定性治理"]', 'SKILL', NULL, '["FJ-28V2K88R0N"]', 'LLM_GEN', 'SK032023', 2, 2, NULL),
  ('SK032525', '数据资产与AI战略', '["AI战略"]', 'SKILL', NULL, '["FJ-28V2K88R0N"]', 'LLM_GEN', 'SK032023', 2, 2, NULL),
  ('SK032526', '高管层技术沟通与汇报', '["高层汇报"]', 'SKILL', NULL, '["FJ-28V2K88R0N"]', 'LLM_GEN', 'SK032023', 2, 2, NULL),
  ('SK032527', '董事会技术汇报', '["董事会汇报"]', 'SKILL', NULL, '["FJ-28V2K88R0N"]', 'LLM_GEN', 'SK032023', 2, 2, NULL),
  ('SK032528', '技术生态合作布局', '["生态合作布局"]', 'SKILL', NULL, '["FJ-28V2K88R0N"]', 'LLM_GEN', 'SK032023', 2, 2, NULL),
  ('SK032529', '安全事件危机处置', '["危机处置"]', 'SKILL', NULL, '["FJ-28V2K88R0N"]', 'LLM_GEN', 'SK032023', 2, 2, NULL),
  ('SK032530', '组织级OKR与执行跟踪', '["OKR跟踪"]', 'SKILL', NULL, '["FJ-28V2K88R0N"]', 'LLM_GEN', 'SK032023', 2, 2, NULL),
  ('SK032531', '技术布道与行业发声', '["行业发声"]', 'SKILL', NULL, '["FJ-28V2K88R0N"]', 'LLM_GEN', 'SK032023', 2, 2, NULL),
  ('SK032532', '行业趋势与赛道判断', '["赛道判断"]', 'SKILL', NULL, '["FJ-28V2K88R0N"]', 'LLM_GEN', 'SK032023', 2, 2, NULL),
  ('SK032533', '技术文化与方法论建设', '["技术文化"]', 'SKILL', NULL, '["FJ-28V2K88R0N"]', 'LLM_GEN', 'SK032023', 2, 2, NULL),
  ('EXP032534', '有公司级技术决策与团队扩展经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["有公司级技术决策经历","经历过团队规模化扩张"]}', '["FJ-28V2K88R0N"]', 'LLM_GEN', 'SK032023', 2, 2, NULL));
COMMIT;
-- [REVIEW] SK032519 公司级技术愿景与战略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032520 产品技术融合决策 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032521 融资技术尽调支持 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032522 技术合伙人级对外合作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032523 创新技术引入与预研投入 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032524 核心系统稳定性问责与治理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032525 数据资产与AI战略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032526 高管层技术沟通与汇报 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032527 董事会技术汇报 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032528 技术生态合作布局 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032529 安全事件危机处置 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032530 组织级OKR与执行跟踪 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032531 技术布道与行业发声 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032532 行业趋势与赛道判断 | LLM_GEN 待人工补充来源
-- [REVIEW] SK032533 技术文化与方法论建设 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP032534 有公司级技术决策与团队扩展经验 | LLM_GEN 待人工补充来源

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
