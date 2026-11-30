-- kb_skill 技能词表批量数据，由词表构建 Agent 追加
SET NAMES utf8mb4;
-- =============================================================
-- 行业 BOSS-004 计算机软件 技能树 | 2026-11-29 | 由 G1 行业×职能矩阵 Agent G1 构建
-- 结构：行业根节点(1) × 职能格(2) × 技能域(3) × 叶子技能(4)；已对主索引 30393 词条查重，命中即跳过不重复建词
-- 行业码: BOSS-004 | 国标等价: GB-65
-- =============================================================
-- BATCH: 行业 BOSS-004 计算机软件 × 职能 行业根节点 | 2026-11-29 | 行业码: BOSS-004、GB-65 | 编码区间 SK009223~SK009223 | 来源清单 | 覆盖: 行业技能树根节点 | 缺口: 无
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK009223', '计算机软件行业技能域', '["软件行业技能"]', 'SKILL', NULL, '["研发/技术","客户成功/售后","项目管理"]', 'LLM_GEN', NULL, 1, 2, NULL);
COMMIT;
-- [REVIEW] SK009223 计算机软件行业技能域 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-004 计算机软件 × 职能 需求与软件工程 | 2026-11-29 | 行业码: BOSS-004、GB-65 | 编码区间 SK009224~SK009268 | 来源清单
-- [910000093] Alibaba Java 开发手册（P3C 项目） | 阿里巴巴集团 | https://github.com/alibaba/p3c | 覆盖: 需求调研/规格与评审/配置与文档/研发规范约90词，编码规范对齐 P3C 手册口径 | 缺口: 敏捷 Scrum 仪式细节归 BOSS-001 项目管理格
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK009224', '需求与软件工程', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009223', 2, 2, NULL),
  ('SK009225', '需求调研与规格', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK009224', 3, 2, '[910000093]'),
  ('SK009226', '客户需求调研', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK009225', 4, 2, '[910000093]'),
  ('SK009227', '访谈纪要整理', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK009225', 4, 2, '[910000093]'),
  ('SK009228', '业务流程调研', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK009225', 4, 2, '[910000093]'),
  ('SK009229', '现场观察调研', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK009225', 4, 2, '[910000093]'),
  ('SK009230', '问卷调研分析', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK009225', 4, 2, '[910000093]'),
  ('SK009231', '需求清单整理', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK009225', 4, 2, '[910000093]'),
  ('SK009232', '需求分类分级', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK009225', 4, 2, '[910000093]'),
  ('SK009233', '需求冲突协调', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK009225', 4, 2, '[910000093]'),
  ('SK009234', '需求跟踪矩阵', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK009225', 4, 2, '[910000093]'),
  ('SK009235', '变更影响评估', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK009225', 4, 2, '[910000093]'),
  ('SK009236', '软件需求规格说明书', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK009225', 4, 2, '[910000093]'),
  ('SK009237', '用例图绘制', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK009225', 4, 2, '[910000093]'),
  ('SK009238', '时序图设计', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK009225', 4, 2, '[910000093]'),
  ('SK009239', '状态图建模', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK009225', 4, 2, '[910000093]'),
  ('SK009240', '数据流图绘制', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK009225', 4, 2, '[910000093]'),
  ('SK009241', '接口规格定义', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK009225', 4, 2, '[910000093]'),
  ('SK009242', '数据库设计评审', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK009225', 4, 2, '[910000093]'),
  ('SK009243', '表结构设计规范', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK009225', 4, 2, '[910000093]'),
  ('SK009244', '字段字典维护', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK009225', 4, 2, '[910000093]'),
  ('SK009245', '原型确认评审', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK009225', 4, 2, '[910000093]'),
  ('SK009246', '签字确认流程', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK009225', 4, 2, '[910000093]'),
  ('SK009247', '需求冻结管理', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK009225', 4, 2, '[910000093]'),
  ('SK009248', '配置管理与文档', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK009224', 3, 2, '[910000093]'),
  ('SK009249', '主干开发模式', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK009248', 4, 2, '[910000093]'),
  ('SK009250', '版本号命名规范', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK009248', 4, 2, '[910000093]'),
  ('SK009251', '代码合并审查', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK009248', 4, 2, '[910000093]'),
  ('SK009252', '冲突解决协调', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK009248', 4, 2, '[910000093]'),
  ('SK009253', 'Tag 发布标记', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK009248', 4, 2, '[910000093]'),
  ('SK009254', '代码库权限管理', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK009248', 4, 2, '[910000093]'),
  ('SK009255', '仓库迁移维护', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK009248', 4, 2, '[910000093]'),
  ('SK009256', '构建版本归档', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK009248', 4, 2, '[910000093]'),
  ('SK009257', '补丁版本管理', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK009248', 4, 2, '[910000093]'),
  ('SK009258', '历史版本追溯', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK009248', 4, 2, '[910000093]'),
  ('SK009259', '接口文档维护', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK009248', 4, 2, '[910000093]'),
  ('SK009260', '部署文档编写', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK009248', 4, 2, '[910000093]'),
  ('SK009261', '变更记录维护', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK009248', 4, 2, '[910000093]'),
  ('SK009262', '知识库沉淀', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK009248', 4, 2, '[910000093]'),
  ('SK009263', '代码规范检查', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK009248', 4, 2, '[910000093]'),
  ('SK009264', '静态代码扫描', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK009248', 4, 2, '[910000093]'),
  ('SK009265', '重复代码检测', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK009248', 4, 2, '[910000093]'),
  ('SK009266', '圈复杂度治理', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK009248', 4, 2, '[910000093]'),
  ('SK009267', '命名规范检查', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK009248', 4, 2, '[910000093]'),
  ('SK009268', '注释规范检查', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK009248', 4, 2, '[910000093]');
COMMIT;
-- [REVIEW] SK009224 需求与软件工程 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-004 计算机软件 × 职能 桌面端与客户端研发 | 2026-11-29 | 行业码: BOSS-004、GB-65 | 编码区间 SK009269~SK009355 | 来源清单
-- [910000093] Alibaba Java 开发手册（P3C 项目） | 阿里巴巴集团 | https://github.com/alibaba/p3c | 覆盖: Windows/WPF/Qt/Electron/安装打包约90词 | 缺口: 移动端与 Web 前端归 BOSS-001 对应格
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK009269', '桌面端与客户端研发', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009223', 2, 2, NULL),
  ('SK009270', 'Windows 桌面开发', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009269', 3, 2, NULL),
  ('SK009271', 'WPF 界面开发', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009270', 4, 2, NULL),
  ('SK009272', 'XAML 布局设计', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009270', 4, 2, NULL),
  ('SK009273', 'MVVM 模式实践', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009270', 4, 2, NULL),
  ('SK009274', '数据绑定调试', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009270', 4, 2, NULL),
  ('SK009275', '样式模板定制', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009270', 4, 2, NULL),
  ('SK009276', 'WinForms 开发', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009270', 4, 2, NULL),
  ('SK009277', 'GDI 绘图编程', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009270', 4, 2, NULL),
  ('SK009278', '消息循环机制', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009270', 4, 2, NULL),
  ('SK009279', '句柄资源管理', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009270', 4, 2, NULL),
  ('SK009280', 'COM 组件调用', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009270', 4, 2, NULL),
  ('SK009281', 'ActiveX 控件嵌入', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009270', 4, 2, NULL),
  ('SK009282', '注册表读写管理', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009270', 4, 2, NULL),
  ('SK009283', 'Windows 服务开发', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009270', 4, 2, NULL),
  ('SK009284', '系统托盘程序', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009270', 4, 2, NULL),
  ('SK009285', '开机自启动配置', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009270', 4, 2, NULL),
  ('SK009286', '权限提升处理', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009270', 4, 2, NULL),
  ('SK009287', 'UAC 兼容适配', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009270', 4, 2, NULL),
  ('SK009288', 'DLL 依赖管理', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009270', 4, 2, NULL),
  ('SK009289', '动态库加载调试', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009270', 4, 2, NULL),
  ('SK009290', '句柄泄漏排查', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009270', 4, 2, NULL),
  ('SK009291', '多线程界面刷新', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009270', 4, 2, NULL),
  ('SK009292', '委托线程安全', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009270', 4, 2, NULL),
  ('SK009293', '异步界面更新', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009270', 4, 2, NULL),
  ('SK009294', '打印机驱动适配', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009270', 4, 2, NULL),
  ('SK009295', '扫描仪接口对接', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009270', 4, 2, NULL),
  ('SK009296', 'USB 设备通信', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009270', 4, 2, NULL),
  ('SK009297', '串口通信编程', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009270', 4, 2, NULL),
  ('SK009298', '读卡器对接', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009270', 4, 2, NULL),
  ('SK009299', '加密狗驱动安装', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009270', 4, 2, NULL),
  ('SK009300', 'Qt 与跨平台桌面', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009269', 3, 2, NULL),
  ('SK009301', 'Qt 界面开发', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009300', 4, 2, NULL),
  ('SK009302', '信号槽机制使用', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009300', 4, 2, NULL),
  ('SK009303', 'QSS 样式定制', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009300', 4, 2, NULL),
  ('SK009304', '布局管理器应用', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009300', 4, 2, NULL),
  ('SK009305', '模型视图框架', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009300', 4, 2, NULL),
  ('SK009306', 'Qt 多线程实践', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009300', 4, 2, NULL),
  ('SK009307', '事件过滤器使用', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009300', 4, 2, NULL),
  ('SK009308', '自定义控件开发', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009300', 4, 2, NULL),
  ('SK009309', '国际化翻译文件', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009300', 4, 2, NULL),
  ('SK009310', 'Qt 安装包制作', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009300', 4, 2, NULL),
  ('SK009311', 'Linux 桌面适配', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009300', 4, 2, NULL),
  ('SK009312', '麒麟系统适配', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009300', 4, 2, NULL),
  ('SK009313', '统信 UOS 适配', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009300', 4, 2, NULL),
  ('SK009314', '国产化迁移改造', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009300', 4, 2, NULL),
  ('SK009315', '信创目录适配', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009300', 4, 2, NULL),
  ('SK009316', '龙芯平台编译', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009300', 4, 2, NULL),
  ('SK009317', '飞腾平台适配', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009300', 4, 2, NULL),
  ('SK009318', 'arm64 交叉编译', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009300', 4, 2, NULL);
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK009319', 'Electron 开发', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009300', 4, 2, NULL),
  ('SK009320', '主进程渲染进程', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009300', 4, 2, NULL),
  ('SK009321', 'IPC 通信机制', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009300', 4, 2, NULL),
  ('SK009322', 'Electron 打包发布', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009300', 4, 2, NULL),
  ('SK009323', '自动更新组件', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009300', 4, 2, NULL),
  ('SK009324', '原生模块桥接', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009300', 4, 2, NULL),
  ('SK009325', '浏览器内核嵌入', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009300', 4, 2, NULL),
  ('SK009326', 'CEF 集成开发', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009300', 4, 2, NULL),
  ('SK009327', '网页与本地交互', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009300', 4, 2, NULL),
  ('SK009328', '混合架构设计', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009300', 4, 2, NULL),
  ('SK009329', '性能内存权衡', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009300', 4, 2, NULL),
  ('SK009330', '崩溃转储分析', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009300', 4, 2, NULL),
  ('SK009331', '安装打包与升级', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009269', 3, 2, NULL),
  ('SK009332', '安装包制作规范', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009331', 4, 2, NULL),
  ('SK009333', 'NSIS 打包脚本', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009331', 4, 2, NULL),
  ('SK009334', 'MSI 安装包制作', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009331', 4, 2, NULL),
  ('SK009335', '安装界面定制', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009331', 4, 2, NULL),
  ('SK009336', '安装路径策略', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009331', 4, 2, NULL),
  ('SK009337', '环境依赖检测', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009331', 4, 2, NULL),
  ('SK009338', '运行库安装引导', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009331', 4, 2, NULL),
  ('SK009339', '静默安装参数', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009331', 4, 2, NULL),
  ('SK009340', '卸载残留清理', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009331', 4, 2, NULL),
  ('SK009341', '注册信息写入', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009331', 4, 2, NULL),
  ('SK009342', '数字签名签署', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009331', 4, 2, NULL),
  ('SK009343', '签名证书管理', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009331', 4, 2, NULL),
  ('SK009344', '杀软误报申诉', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009331', 4, 2, NULL),
  ('SK009345', '白名单申请流程', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009331', 4, 2, NULL),
  ('SK009346', '增量升级包', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009331', 4, 2, NULL),
  ('SK009347', '差分升级算法', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009331', 4, 2, NULL),
  ('SK009348', '升级包校验', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009331', 4, 2, NULL),
  ('SK009349', '版本回退机制', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009331', 4, 2, NULL),
  ('SK009350', '灰度升级发布', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009331', 4, 2, NULL),
  ('SK009351', '强制升级策略', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009331', 4, 2, NULL),
  ('SK009352', '升级失败兜底', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009331', 4, 2, NULL),
  ('SK009353', '多语言安装界面', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009331', 4, 2, NULL),
  ('SK009354', '企业静默部署', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009331', 4, 2, NULL),
  ('SK009355', '域控推送安装', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009331', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK009269 桌面端与客户端研发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009270 Windows 桌面开发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009271 WPF 界面开发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009272 XAML 布局设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009273 MVVM 模式实践 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009274 数据绑定调试 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009275 样式模板定制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009276 WinForms 开发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009277 GDI 绘图编程 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009278 消息循环机制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009279 句柄资源管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009280 COM 组件调用 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009281 ActiveX 控件嵌入 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009282 注册表读写管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009283 Windows 服务开发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009284 系统托盘程序 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009285 开机自启动配置 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009286 权限提升处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009287 UAC 兼容适配 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009288 DLL 依赖管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009289 动态库加载调试 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009290 句柄泄漏排查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009291 多线程界面刷新 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009292 委托线程安全 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009293 异步界面更新 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009294 打印机驱动适配 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009295 扫描仪接口对接 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009296 USB 设备通信 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009297 串口通信编程 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009298 读卡器对接 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009299 加密狗驱动安装 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009300 Qt 与跨平台桌面 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009301 Qt 界面开发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009302 信号槽机制使用 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009303 QSS 样式定制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009304 布局管理器应用 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009305 模型视图框架 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009306 Qt 多线程实践 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009307 事件过滤器使用 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009308 自定义控件开发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009309 国际化翻译文件 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009310 Qt 安装包制作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009311 Linux 桌面适配 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009312 麒麟系统适配 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009313 统信 UOS 适配 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009314 国产化迁移改造 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009315 信创目录适配 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009316 龙芯平台编译 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009317 飞腾平台适配 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009318 arm64 交叉编译 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009319 Electron 开发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009320 主进程渲染进程 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009321 IPC 通信机制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009322 Electron 打包发布 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009323 自动更新组件 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009324 原生模块桥接 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009325 浏览器内核嵌入 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009326 CEF 集成开发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009327 网页与本地交互 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009328 混合架构设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009329 性能内存权衡 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009330 崩溃转储分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009331 安装打包与升级 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009332 安装包制作规范 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009333 NSIS 打包脚本 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009334 MSI 安装包制作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009335 安装界面定制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009336 安装路径策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009337 环境依赖检测 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009338 运行库安装引导 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009339 静默安装参数 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009340 卸载残留清理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009341 注册信息写入 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009342 数字签名签署 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009343 签名证书管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009344 杀软误报申诉 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009345 白名单申请流程 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009346 增量升级包 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009347 差分升级算法 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009348 升级包校验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009349 版本回退机制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009350 灰度升级发布 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009351 强制升级策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009352 升级失败兜底 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009353 多语言安装界面 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009354 企业静默部署 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009355 域控推送安装 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-004 计算机软件 × 职能 授权与版本商业化 | 2026-11-29 | 行业码: BOSS-004、GB-65 | 编码区间 SK009356~SK009400 | 来源清单
-- [910000093] Alibaba Java 开发手册（P3C 项目） | 阿里巴巴集团 | https://github.com/alibaba/p3c | 覆盖: License/加密/激活/订阅计费约70词 | 缺口: 盗版取证法务细节归 BOSS-018 信息安全文件
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK009356', '授权与版本商业化', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009223', 2, 2, NULL),
  ('SK009357', '授权与加密', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009356', 3, 2, NULL),
  ('SK009358', 'License 授权设计', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009357', 4, 2, NULL),
  ('SK009359', '机器码绑定', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009357', 4, 2, NULL),
  ('SK009360', '激活码生成', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009357', 4, 2, NULL),
  ('SK009361', '在线激活服务', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009357', 4, 2, NULL),
  ('SK009362', '离线激活方案', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009357', 4, 2, NULL),
  ('SK009363', '激活码防重放', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009357', 4, 2, NULL),
  ('SK009364', '试用期控制', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009357', 4, 2, NULL),
  ('SK009365', '功能模块授权', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009357', 4, 2, NULL),
  ('SK009366', '并发数限制', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009357', 4, 2, NULL),
  ('SK009367', '用户数限制', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009357', 4, 2, NULL),
  ('SK009368', '授权到期提醒', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009357', 4, 2, NULL),
  ('SK009369', '续费授权流程', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009357', 4, 2, NULL),
  ('SK009370', '加密狗方案', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009357', 4, 2, NULL),
  ('SK009371', '加密狗移植检测', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009357', 4, 2, NULL),
  ('SK009372', '代码混淆保护', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009357', 4, 2, NULL),
  ('SK009373', '加壳保护方案', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009357', 4, 2, NULL),
  ('SK009374', '反调试技术', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009357', 4, 2, NULL),
  ('SK009375', '内存校验保护', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009357', 4, 2, NULL),
  ('SK009376', '授权服务器部署', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009357', 4, 2, NULL),
  ('SK009377', '高可用授权服务', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009357', 4, 2, NULL),
  ('SK009378', '授权日志审计', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009357', 4, 2, NULL),
  ('SK009379', '异常激活监测', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009357', 4, 2, NULL),
  ('SK009380', '盗版序列号追踪', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009357', 4, 2, NULL),
  ('SK009381', '批量授权管理', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009357', 4, 2, NULL),
  ('SK009382', '订阅与计费', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009356', 3, 2, NULL),
  ('SK009383', '订阅制转型设计', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009382', 4, 2, NULL),
  ('SK009384', '按年订阅计费', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009382', 4, 2, NULL),
  ('SK009385', '按月订阅计费', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009382', 4, 2, NULL),
  ('SK009386', '买断转订阅策略', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009382', 4, 2, NULL),
  ('SK009387', '到期降级策略', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009382', 4, 2, NULL),
  ('SK009388', '续费优惠设计', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009382', 4, 2, NULL),
  ('SK009389', 'License 数量弹性', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009382', 4, 2, NULL),
  ('SK009390', '扩容补差价', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009382', 4, 2, NULL),
  ('SK009391', '缩容退费规则', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009382', 4, 2, NULL),
  ('SK009392', '试用转正流程', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009382', 4, 2, NULL),
  ('SK009393', '订单激活联动', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009382', 4, 2, NULL),
  ('SK009394', '渠道授权分发', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009382', 4, 2, NULL),
  ('SK009395', '代理商授权体系', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009382', 4, 2, NULL),
  ('SK009396', '授权下发给导', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009382', 4, 2, NULL),
  ('SK009397', '分销授权审计', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009382', 4, 2, NULL),
  ('SK009398', 'OEM 合作授权', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009382', 4, 2, NULL),
  ('SK009399', '定制开发计价', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009382', 4, 2, NULL),
  ('SK009400', '源码交付策略', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009382', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK009356 授权与版本商业化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009357 授权与加密 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009358 License 授权设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009359 机器码绑定 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009360 激活码生成 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009361 在线激活服务 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009362 离线激活方案 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009363 激活码防重放 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009364 试用期控制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009365 功能模块授权 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009366 并发数限制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009367 用户数限制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009368 授权到期提醒 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009369 续费授权流程 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009370 加密狗方案 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009371 加密狗移植检测 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009372 代码混淆保护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009373 加壳保护方案 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009374 反调试技术 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009375 内存校验保护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009376 授权服务器部署 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009377 高可用授权服务 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009378 授权日志审计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009379 异常激活监测 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009380 盗版序列号追踪 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009381 批量授权管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009382 订阅与计费 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009383 订阅制转型设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009384 按年订阅计费 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009385 按月订阅计费 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009386 买断转订阅策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009387 到期降级策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009388 续费优惠设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009389 License 数量弹性 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009390 扩容补差价 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009391 缩容退费规则 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009392 试用转正流程 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009393 订单激活联动 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009394 渠道授权分发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009395 代理商授权体系 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009396 授权下发给导 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009397 分销授权审计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009398 OEM 合作授权 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009399 定制开发计价 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009400 源码交付策略 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-004 计算机软件 × 职能 项目实施与交付 | 2026-11-29 | 行业码: BOSS-004、GB-65 | 编码区间 SK009401~SK009469 | 来源清单
-- [910000095] Google SRE Book | Google | https://sre.google/sre-book/table-of-contents/ | 覆盖: 部署实施/初始化配置/数据迁移/验收培训约90词 | 缺口: SaaS 多租户改造归 BOSS-006 企业服务文件
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK009401', '项目实施与交付', '[]', 'SKILL', NULL, '["客户成功/售后","项目管理"]', 'LLM_GEN', 'SK009223', 2, 2, NULL),
  ('SK009402', '部署与环境', '[]', 'SKILL', NULL, '["客户成功/售后","项目管理"]', 'LLM_GEN', 'SK009401', 3, 2, NULL),
  ('SK009403', '部署方案设计', '[]', 'SKILL', NULL, '["客户成功/售后","项目管理"]', 'LLM_GEN', 'SK009402', 4, 2, NULL),
  ('SK009404', '服务器选型建议', '[]', 'SKILL', NULL, '["客户成功/售后","项目管理"]', 'LLM_GEN', 'SK009402', 4, 2, NULL),
  ('SK009405', '操作系统初始化', '[]', 'SKILL', NULL, '["客户成功/售后","项目管理"]', 'LLM_GEN', 'SK009402', 4, 2, NULL),
  ('SK009406', '数据库安装调优', '[]', 'SKILL', NULL, '["客户成功/售后","项目管理"]', 'LLM_GEN', 'SK009402', 4, 2, NULL),
  ('SK009407', '中间件部署配置', '[]', 'SKILL', NULL, '["客户成功/售后","项目管理"]', 'LLM_GEN', 'SK009402', 4, 2, NULL),
  ('SK009408', '网络策略开通', '[]', 'SKILL', NULL, '["客户成功/售后","项目管理"]', 'LLM_GEN', 'SK009402', 4, 2, NULL),
  ('SK009409', '端口规划申请', '[]', 'SKILL', NULL, '["客户成功/售后","项目管理"]', 'LLM_GEN', 'SK009402', 4, 2, NULL),
  ('SK009410', '防火墙策略配置', '[]', 'SKILL', NULL, '["客户成功/售后","项目管理"]', 'LLM_GEN', 'SK009402', 4, 2, NULL),
  ('SK009411', '负载均衡部署', '[]', 'SKILL', NULL, '["客户成功/售后","项目管理"]', 'LLM_GEN', 'SK009402', 4, 2, NULL),
  ('SK009412', '集群部署方案', '[]', 'SKILL', NULL, '["客户成功/售后","项目管理"]', 'LLM_GEN', 'SK009402', 4, 2, NULL),
  ('SK009413', '双机热备部署', '[]', 'SKILL', NULL, '["客户成功/售后","项目管理"]', 'LLM_GEN', 'SK009402', 4, 2, NULL),
  ('SK009414', '容灾备份方案', '[]', 'SKILL', NULL, '["客户成功/售后","项目管理"]', 'LLM_GEN', 'SK009402', 4, 2, NULL),
  ('SK009415', '内网部署适配', '[]', 'SKILL', NULL, '["客户成功/售后","项目管理"]', 'LLM_GEN', 'SK009402', 4, 2, NULL),
  ('SK009416', '离线部署包制作', '[]', 'SKILL', NULL, '["客户成功/售后","项目管理"]', 'LLM_GEN', 'SK009402', 4, 2, NULL),
  ('SK009417', '依赖包离线化', '[]', 'SKILL', NULL, '["客户成功/售后","项目管理"]', 'LLM_GEN', 'SK009402', 4, 2, NULL),
  ('SK009418', '国产数据库适配', '[]', 'SKILL', NULL, '["客户成功/售后","项目管理"]', 'LLM_GEN', 'SK009402', 4, 2, NULL),
  ('SK009419', '达梦数据库适配', '[]', 'SKILL', NULL, '["客户成功/售后","项目管理"]', 'LLM_GEN', 'SK009402', 4, 2, NULL),
  ('SK009420', '人大金仓适配', '[]', 'SKILL', NULL, '["客户成功/售后","项目管理"]', 'LLM_GEN', 'SK009402', 4, 2, NULL),
  ('SK009421', '部署检查清单', '[]', 'SKILL', NULL, '["客户成功/售后","项目管理"]', 'LLM_GEN', 'SK009402', 4, 2, NULL),
  ('SK009422', '环境验证测试', '[]', 'SKILL', NULL, '["客户成功/售后","项目管理"]', 'LLM_GEN', 'SK009402', 4, 2, NULL),
  ('SK009423', '上线切换方案', '[]', 'SKILL', NULL, '["客户成功/售后","项目管理"]', 'LLM_GEN', 'SK009402', 4, 2, NULL),
  ('SK009424', '回退方案准备', '[]', 'SKILL', NULL, '["客户成功/售后","项目管理"]', 'LLM_GEN', 'SK009402', 4, 2, NULL),
  ('SK009425', '切换演练执行', '[]', 'SKILL', NULL, '["客户成功/售后","项目管理"]', 'LLM_GEN', 'SK009402', 4, 2, NULL),
  ('SK009426', '上线确认签字', '[]', 'SKILL', NULL, '["客户成功/售后","项目管理"]', 'LLM_GEN', 'SK009402', 4, 2, NULL),
  ('SK009427', '初始化与数据迁移', '[]', 'SKILL', NULL, '["客户成功/售后","项目管理"]', 'LLM_GEN', 'SK009401', 3, 2, NULL),
  ('SK009428', '系统参数初始化', '[]', 'SKILL', NULL, '["客户成功/售后","项目管理"]', 'LLM_GEN', 'SK009427', 4, 2, NULL),
  ('SK009429', '组织架构导入', '[]', 'SKILL', NULL, '["客户成功/售后","项目管理"]', 'LLM_GEN', 'SK009427', 4, 2, NULL),
  ('SK009430', '用户角色初始化', '[]', 'SKILL', NULL, '["客户成功/售后","项目管理"]', 'LLM_GEN', 'SK009427', 4, 2, NULL),
  ('SK009431', '权限矩阵配置', '[]', 'SKILL', NULL, '["客户成功/售后","项目管理"]', 'LLM_GEN', 'SK009427', 4, 2, NULL),
  ('SK009432', '基础数据导入', '[]', 'SKILL', NULL, '["客户成功/售后","项目管理"]', 'LLM_GEN', 'SK009427', 4, 2, NULL),
  ('SK009433', '编码规则设置', '[]', 'SKILL', NULL, '["客户成功/售后","项目管理"]', 'LLM_GEN', 'SK009427', 4, 2, NULL),
  ('SK009434', '表单自定义配置', '[]', 'SKILL', NULL, '["客户成功/售后","项目管理"]', 'LLM_GEN', 'SK009427', 4, 2, NULL),
  ('SK009435', '报表模板配置', '[]', 'SKILL', NULL, '["客户成功/售后","项目管理"]', 'LLM_GEN', 'SK009427', 4, 2, NULL),
  ('SK009436', '打印模板调整', '[]', 'SKILL', NULL, '["客户成功/售后","项目管理"]', 'LLM_GEN', 'SK009427', 4, 2, NULL),
  ('SK009437', '门户页面配置', '[]', 'SKILL', NULL, '["客户成功/售后","项目管理"]', 'LLM_GEN', 'SK009427', 4, 2, NULL),
  ('SK009438', '首页布局定制', '[]', 'SKILL', NULL, '["客户成功/售后","项目管理"]', 'LLM_GEN', 'SK009427', 4, 2, NULL),
  ('SK009439', '历史数据迁移', '[]', 'SKILL', NULL, '["客户成功/售后","项目管理"]', 'LLM_GEN', 'SK009427', 4, 2, NULL),
  ('SK009440', '迁移方案评审', '[]', 'SKILL', NULL, '["客户成功/售后","项目管理"]', 'LLM_GEN', 'SK009427', 4, 2, NULL),
  ('SK009441', '字段映射设计', '[]', 'SKILL', NULL, '["客户成功/售后","项目管理"]', 'LLM_GEN', 'SK009427', 4, 2, NULL),
  ('SK009442', '数据清洗规则', '[]', 'SKILL', NULL, '["客户成功/售后","项目管理"]', 'LLM_GEN', 'SK009427', 4, 2, NULL),
  ('SK009443', '去重合并策略', '[]', 'SKILL', NULL, '["客户成功/售后","项目管理"]', 'LLM_GEN', 'SK009427', 4, 2, NULL),
  ('SK009444', '迁移试跑验证', '[]', 'SKILL', NULL, '["客户成功/售后","项目管理"]', 'LLM_GEN', 'SK009427', 4, 2, NULL),
  ('SK009445', '差异核对报告', '[]', 'SKILL', NULL, '["客户成功/售后","项目管理"]', 'LLM_GEN', 'SK009427', 4, 2, NULL),
  ('SK009446', '增量补数方案', '[]', 'SKILL', NULL, '["客户成功/售后","项目管理"]', 'LLM_GEN', 'SK009427', 4, 2, NULL),
  ('SK009447', '迁移割接窗口', '[]', 'SKILL', NULL, '["客户成功/售后","项目管理"]', 'LLM_GEN', 'SK009427', 4, 2, NULL),
  ('SK009448', '旧系统只读切换', '[]', 'SKILL', NULL, '["客户成功/售后","项目管理"]', 'LLM_GEN', 'SK009427', 4, 2, NULL),
  ('SK009449', '新系统并行期', '[]', 'SKILL', NULL, '["客户成功/售后","项目管理"]', 'LLM_GEN', 'SK009427', 4, 2, NULL),
  ('SK009450', '数据回补机制', '[]', 'SKILL', NULL, '["客户成功/售后","项目管理"]', 'LLM_GEN', 'SK009427', 4, 2, NULL);
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK009451', '验收与培训', '[]', 'SKILL', NULL, '["客户成功/售后","项目管理"]', 'LLM_GEN', 'SK009401', 3, 2, NULL),
  ('SK009452', '验收测试方案', '[]', 'SKILL', NULL, '["客户成功/售后","项目管理"]', 'LLM_GEN', 'SK009451', 4, 2, NULL),
  ('SK009453', '验收用例评审', '[]', 'SKILL', NULL, '["客户成功/售后","项目管理"]', 'LLM_GEN', 'SK009451', 4, 2, NULL),
  ('SK009454', '功能演示准备', '[]', 'SKILL', NULL, '["客户成功/售后","项目管理"]', 'LLM_GEN', 'SK009451', 4, 2, NULL),
  ('SK009455', '问题清单跟踪', '[]', 'SKILL', NULL, '["客户成功/售后","项目管理"]', 'LLM_GEN', 'SK009451', 4, 2, NULL),
  ('SK009456', '遗留问题闭环', '[]', 'SKILL', NULL, '["客户成功/售后","项目管理"]', 'LLM_GEN', 'SK009451', 4, 2, NULL),
  ('SK009457', '初验报告编写', '[]', 'SKILL', NULL, '["客户成功/售后","项目管理"]', 'LLM_GEN', 'SK009451', 4, 2, NULL),
  ('SK009458', '试运行期管理', '[]', 'SKILL', NULL, '["客户成功/售后","项目管理"]', 'LLM_GEN', 'SK009451', 4, 2, NULL),
  ('SK009459', '终验材料准备', '[]', 'SKILL', NULL, '["客户成功/售后","项目管理"]', 'LLM_GEN', 'SK009451', 4, 2, NULL),
  ('SK009460', '验收签字流程', '[]', 'SKILL', NULL, '["客户成功/售后","项目管理"]', 'LLM_GEN', 'SK009451', 4, 2, NULL),
  ('SK009461', '项目总结报告', '[]', 'SKILL', NULL, '["客户成功/售后","项目管理"]', 'LLM_GEN', 'SK009451', 4, 2, NULL),
  ('SK009462', '用户操作培训', '[]', 'SKILL', NULL, '["客户成功/售后","项目管理"]', 'LLM_GEN', 'SK009451', 4, 2, NULL),
  ('SK009463', '管理员进阶培训', '[]', 'SKILL', NULL, '["客户成功/售后","项目管理"]', 'LLM_GEN', 'SK009451', 4, 2, NULL),
  ('SK009464', '培训课件制作', '[]', 'SKILL', NULL, '["客户成功/售后","项目管理"]', 'LLM_GEN', 'SK009451', 4, 2, NULL),
  ('SK009465', '培训场次安排', '[]', 'SKILL', NULL, '["客户成功/售后","项目管理"]', 'LLM_GEN', 'SK009451', 4, 2, NULL),
  ('SK009466', '培训效果考核', '[]', 'SKILL', NULL, '["客户成功/售后","项目管理"]', 'LLM_GEN', 'SK009451', 4, 2, NULL),
  ('SK009467', '操作视频录制', '[]', 'SKILL', NULL, '["客户成功/售后","项目管理"]', 'LLM_GEN', 'SK009451', 4, 2, NULL),
  ('SK009468', 'FAQ 手册交付', '[]', 'SKILL', NULL, '["客户成功/售后","项目管理"]', 'LLM_GEN', 'SK009451', 4, 2, NULL),
  ('SK009469', '运维交接培训', '[]', 'SKILL', NULL, '["客户成功/售后","项目管理"]', 'LLM_GEN', 'SK009451', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK009401 项目实施与交付 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009402 部署与环境 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009403 部署方案设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009404 服务器选型建议 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009405 操作系统初始化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009406 数据库安装调优 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009407 中间件部署配置 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009408 网络策略开通 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009409 端口规划申请 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009410 防火墙策略配置 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009411 负载均衡部署 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009412 集群部署方案 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009413 双机热备部署 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009414 容灾备份方案 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009415 内网部署适配 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009416 离线部署包制作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009417 依赖包离线化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009418 国产数据库适配 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009419 达梦数据库适配 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009420 人大金仓适配 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009421 部署检查清单 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009422 环境验证测试 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009423 上线切换方案 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009424 回退方案准备 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009425 切换演练执行 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009426 上线确认签字 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009427 初始化与数据迁移 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009428 系统参数初始化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009429 组织架构导入 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009430 用户角色初始化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009431 权限矩阵配置 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009432 基础数据导入 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009433 编码规则设置 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009434 表单自定义配置 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009435 报表模板配置 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009436 打印模板调整 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009437 门户页面配置 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009438 首页布局定制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009439 历史数据迁移 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009440 迁移方案评审 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009441 字段映射设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009442 数据清洗规则 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009443 去重合并策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009444 迁移试跑验证 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009445 差异核对报告 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009446 增量补数方案 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009447 迁移割接窗口 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009448 旧系统只读切换 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009449 新系统并行期 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009450 数据回补机制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009451 验收与培训 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009452 验收测试方案 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009453 验收用例评审 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009454 功能演示准备 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009455 问题清单跟踪 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009456 遗留问题闭环 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009457 初验报告编写 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009458 试运行期管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009459 终验材料准备 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009460 验收签字流程 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009461 项目总结报告 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009462 用户操作培训 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009463 管理员进阶培训 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009464 培训课件制作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009465 培训场次安排 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009466 培训效果考核 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009467 操作视频录制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009468 FAQ 手册交付 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009469 运维交接培训 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-004 计算机软件 × 职能 技术支持与运维服务 | 2026-11-29 | 行业码: BOSS-004、GB-65 | 编码区间 SK009470~SK009513 | 来源清单
-- [910000095] Google SRE Book | Google | https://sre.google/sre-book/table-of-contents/ | 覆盖: 工单支持/远程诊断/驻场服务/健康巡检约80词 | 缺口: 云平台监控体系归 BOSS-011 云计算文件
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK009470', '技术支持与运维服务', '[]', 'SKILL', NULL, '["客户成功/售后"]', 'LLM_GEN', 'SK009223', 2, 2, NULL),
  ('SK009471', '工单与响应', '[]', 'SKILL', NULL, '["客户成功/售后"]', 'LLM_GEN', 'SK009470', 3, 2, NULL),
  ('SK009472', '工单受理分级', '[]', 'SKILL', NULL, '["客户成功/售后"]', 'LLM_GEN', 'SK009471', 4, 2, NULL),
  ('SK009473', '优先级评定标准', '[]', 'SKILL', NULL, '["客户成功/售后"]', 'LLM_GEN', 'SK009471', 4, 2, NULL),
  ('SK009474', '响应时效承诺', '[]', 'SKILL', NULL, '["客户成功/售后"]', 'LLM_GEN', 'SK009471', 4, 2, NULL),
  ('SK009475', '一线支持处理', '[]', 'SKILL', NULL, '["客户成功/售后"]', 'LLM_GEN', 'SK009471', 4, 2, NULL),
  ('SK009476', '疑难二线升级', '[]', 'SKILL', NULL, '["客户成功/售后"]', 'LLM_GEN', 'SK009471', 4, 2, NULL),
  ('SK009477', '三线研发联动', '[]', 'SKILL', NULL, '["客户成功/售后"]', 'LLM_GEN', 'SK009471', 4, 2, NULL),
  ('SK009478', '工单流转规范', '[]', 'SKILL', NULL, '["客户成功/售后"]', 'LLM_GEN', 'SK009471', 4, 2, NULL),
  ('SK009479', '处理过程记录', '[]', 'SKILL', NULL, '["客户成功/售后"]', 'LLM_GEN', 'SK009471', 4, 2, NULL),
  ('SK009480', '知识库检索支持', '[]', 'SKILL', NULL, '["客户成功/售后"]', 'LLM_GEN', 'SK009471', 4, 2, NULL),
  ('SK009481', '常见问题话术', '[]', 'SKILL', NULL, '["客户成功/售后"]', 'LLM_GEN', 'SK009471', 4, 2, NULL),
  ('SK009482', '远程协助工具', '[]', 'SKILL', NULL, '["客户成功/售后"]', 'LLM_GEN', 'SK009471', 4, 2, NULL),
  ('SK009483', '远程诊断流程', '[]', 'SKILL', NULL, '["客户成功/售后"]', 'LLM_GEN', 'SK009471', 4, 2, NULL),
  ('SK009484', '日志收集规范', '[]', 'SKILL', NULL, '["客户成功/售后"]', 'LLM_GEN', 'SK009471', 4, 2, NULL),
  ('SK009485', '日志脱敏上传', '[]', 'SKILL', NULL, '["客户成功/售后"]', 'LLM_GEN', 'SK009471', 4, 2, NULL),
  ('SK009486', '版本信息采集', '[]', 'SKILL', NULL, '["客户成功/售后"]', 'LLM_GEN', 'SK009471', 4, 2, NULL),
  ('SK009487', '复现步骤确认', '[]', 'SKILL', NULL, '["客户成功/售后"]', 'LLM_GEN', 'SK009471', 4, 2, NULL),
  ('SK009488', '问题定界方法', '[]', 'SKILL', NULL, '["客户成功/售后"]', 'LLM_GEN', 'SK009471', 4, 2, NULL),
  ('SK009489', '环境差异排查', '[]', 'SKILL', NULL, '["客户成功/售后"]', 'LLM_GEN', 'SK009471', 4, 2, NULL),
  ('SK009490', '紧急故障响应', '[]', 'SKILL', NULL, '["客户成功/售后"]', 'LLM_GEN', 'SK009471', 4, 2, NULL),
  ('SK009491', '重大故障上报', '[]', 'SKILL', NULL, '["客户成功/售后"]', 'LLM_GEN', 'SK009471', 4, 2, NULL),
  ('SK009492', '临时解决方案', '[]', 'SKILL', NULL, '["客户成功/售后"]', 'LLM_GEN', 'SK009471', 4, 2, NULL),
  ('SK009493', '补丁修复验证', '[]', 'SKILL', NULL, '["客户成功/售后"]', 'LLM_GEN', 'SK009471', 4, 2, NULL),
  ('SK009494', '故障复盘报告', '[]', 'SKILL', NULL, '["客户成功/售后"]', 'LLM_GEN', 'SK009471', 4, 2, NULL),
  ('SK009495', '驻场与巡检', '[]', 'SKILL', NULL, '["客户成功/售后"]', 'LLM_GEN', 'SK009470', 3, 2, NULL),
  ('SK009496', '驻场服务规范', '[]', 'SKILL', NULL, '["客户成功/售后"]', 'LLM_GEN', 'SK009495', 4, 2, NULL),
  ('SK009497', '驻场考勤管理', '[]', 'SKILL', NULL, '["客户成功/售后"]', 'LLM_GEN', 'SK009495', 4, 2, NULL),
  ('SK009498', '现场问题受理', '[]', 'SKILL', NULL, '["客户成功/售后"]', 'LLM_GEN', 'SK009495', 4, 2, NULL),
  ('SK009499', '现场变更执行', '[]', 'SKILL', NULL, '["客户成功/售后"]', 'LLM_GEN', 'SK009495', 4, 2, NULL),
  ('SK009500', '陪同操作指导', '[]', 'SKILL', NULL, '["客户成功/售后"]', 'LLM_GEN', 'SK009495', 4, 2, NULL),
  ('SK009501', '巡检计划制定', '[]', 'SKILL', NULL, '["客户成功/售后"]', 'LLM_GEN', 'SK009495', 4, 2, NULL),
  ('SK009502', '巡检检查清单', '[]', 'SKILL', NULL, '["客户成功/售后"]', 'LLM_GEN', 'SK009495', 4, 2, NULL),
  ('SK009503', '性能巡检项', '[]', 'SKILL', NULL, '["客户成功/售后"]', 'LLM_GEN', 'SK009495', 4, 2, NULL),
  ('SK009504', '容量水位巡检', '[]', 'SKILL', NULL, '["客户成功/售后"]', 'LLM_GEN', 'SK009495', 4, 2, NULL),
  ('SK009505', '备份有效性巡检', '[]', 'SKILL', NULL, '["客户成功/售后"]', 'LLM_GEN', 'SK009495', 4, 2, NULL),
  ('SK009506', '安全补丁巡检', '[]', 'SKILL', NULL, '["客户成功/售后"]', 'LLM_GEN', 'SK009495', 4, 2, NULL),
  ('SK009507', '证书到期巡检', '[]', 'SKILL', NULL, '["客户成功/售后"]', 'LLM_GEN', 'SK009495', 4, 2, NULL),
  ('SK009508', '巡检报告输出', '[]', 'SKILL', NULL, '["客户成功/售后"]', 'LLM_GEN', 'SK009495', 4, 2, NULL),
  ('SK009509', '隐患整改跟踪', '[]', 'SKILL', NULL, '["客户成功/售后"]', 'LLM_GEN', 'SK009495', 4, 2, NULL),
  ('SK009510', '优化建议输出', '[]', 'SKILL', NULL, '["客户成功/售后"]', 'LLM_GEN', 'SK009495', 4, 2, NULL),
  ('SK009511', '健康度评分', '[]', 'SKILL', NULL, '["客户成功/售后"]', 'LLM_GEN', 'SK009495', 4, 2, NULL),
  ('SK009512', '服务月报编写', '[]', 'SKILL', NULL, '["客户成功/售后"]', 'LLM_GEN', 'SK009495', 4, 2, NULL),
  ('SK009513', '客户满意度调查', '[]', 'SKILL', NULL, '["客户成功/售后"]', 'LLM_GEN', 'SK009495', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK009470 技术支持与运维服务 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009471 工单与响应 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009472 工单受理分级 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009473 优先级评定标准 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009474 响应时效承诺 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009475 一线支持处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009476 疑难二线升级 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009477 三线研发联动 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009478 工单流转规范 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009479 处理过程记录 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009480 知识库检索支持 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009481 常见问题话术 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009482 远程协助工具 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009483 远程诊断流程 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009484 日志收集规范 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009485 日志脱敏上传 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009486 版本信息采集 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009487 复现步骤确认 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009488 问题定界方法 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009489 环境差异排查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009490 紧急故障响应 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009491 重大故障上报 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009492 临时解决方案 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009493 补丁修复验证 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009494 故障复盘报告 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009495 驻场与巡检 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009496 驻场服务规范 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009497 驻场考勤管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009498 现场问题受理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009499 现场变更执行 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009500 陪同操作指导 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009501 巡检计划制定 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009502 巡检检查清单 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009503 性能巡检项 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009504 容量水位巡检 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009505 备份有效性巡检 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009506 安全补丁巡检 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009507 证书到期巡检 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009508 巡检报告输出 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009509 隐患整改跟踪 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009510 优化建议输出 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009511 健康度评分 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009512 服务月报编写 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009513 客户满意度调查 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-004 计算机软件 × 职能 国际化与本地化 | 2026-11-29 | 行业码: BOSS-004、GB-65 | 编码区间 SK009514~SK009545 | 来源清单
-- [910000093] Alibaba Java 开发手册（P3C 项目） | 阿里巴巴集团 | https://github.com/alibaba/p3c | 覆盖: i18n 工程/翻译管理/合规适配约60词 | 缺口: 海外市场投放归 BOSS-015 广告营销文件
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK009514', '国际化与本地化', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009223', 2, 2, NULL),
  ('SK009515', '国际化工程', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009514', 3, 2, NULL),
  ('SK009516', '字符串外置管理', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009515', 4, 2, NULL),
  ('SK009517', '资源文件组织', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009515', 4, 2, NULL),
  ('SK009518', '字符编码统一', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009515', 4, 2, NULL),
  ('SK009519', 'UTF-8 兼容处理', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009515', 4, 2, NULL),
  ('SK009520', '时区处理规范', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009515', 4, 2, NULL),
  ('SK009521', '夏令时适配', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009515', 4, 2, NULL),
  ('SK009522', '日期格式本地化', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009515', 4, 2, NULL),
  ('SK009523', '数字千分位适配', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009515', 4, 2, NULL),
  ('SK009524', '货币符号适配', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009515', 4, 2, NULL),
  ('SK009525', '度量单位换算', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009515', 4, 2, NULL),
  ('SK009526', '姓名顺序本地化', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009515', 4, 2, NULL),
  ('SK009527', '地址格式适配', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009515', 4, 2, NULL),
  ('SK009528', 'RTL 布局适配', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009515', 4, 2, NULL),
  ('SK009529', '从右向左镜像', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009515', 4, 2, NULL),
  ('SK009530', '字体回退策略', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009515', 4, 2, NULL),
  ('SK009531', '字符截断处理', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009515', 4, 2, NULL),
  ('SK009532', '动态长度布局', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009515', 4, 2, NULL),
  ('SK009533', '翻译占位符规范', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009515', 4, 2, NULL),
  ('SK009534', '伪本地化测试', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009515', 4, 2, NULL),
  ('SK009535', '截断溢出检查', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009515', 4, 2, NULL),
  ('SK009536', '翻译记忆库', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009515', 4, 2, NULL),
  ('SK009537', '术语表统一', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009515', 4, 2, NULL),
  ('SK009538', '机器翻译后编辑', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009515', 4, 2, NULL),
  ('SK009539', '译员协作流程', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009515', 4, 2, NULL),
  ('SK009540', '语境截图翻译', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009515', 4, 2, NULL),
  ('SK009541', 'LQA 语言质检', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009515', 4, 2, NULL),
  ('SK009542', '本地化版本回归', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009515', 4, 2, NULL),
  ('SK009543', '多语言灰度验证', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009515', 4, 2, NULL),
  ('SK009544', '语言切换热生效', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009515', 4, 2, NULL),
  ('SK009545', '缺失翻译兜底', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009515', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK009514 国际化与本地化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009515 国际化工程 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009516 字符串外置管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009517 资源文件组织 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009518 字符编码统一 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009519 UTF-8 兼容处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009520 时区处理规范 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009521 夏令时适配 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009522 日期格式本地化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009523 数字千分位适配 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009524 货币符号适配 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009525 度量单位换算 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009526 姓名顺序本地化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009527 地址格式适配 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009528 RTL 布局适配 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009529 从右向左镜像 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009530 字体回退策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009531 字符截断处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009532 动态长度布局 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009533 翻译占位符规范 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009534 伪本地化测试 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009535 截断溢出检查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009536 翻译记忆库 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009537 术语表统一 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009538 机器翻译后编辑 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009539 译员协作流程 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009540 语境截图翻译 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009541 LQA 语言质检 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009542 本地化版本回归 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009543 多语言灰度验证 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009544 语言切换热生效 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009545 缺失翻译兜底 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-004 计算机软件 × 职能 软件测试与质量 | 2026-11-29 | 行业码: BOSS-004、GB-65 | 编码区间 SK009546~SK009576 | 来源清单
-- [910000093] Alibaba Java 开发手册（P3C 项目） | 阿里巴巴集团 | https://github.com/alibaba/p3c | 覆盖: 系统测试/安装部署测试/兼容回归约70词 | 缺口: 自动化框架与性能压测细节归 BOSS-001 测试格
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK009546', '软件测试与质量', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK009223', 2, 2, NULL),
  ('SK009547', '系统与集成测试', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK009546', 3, 2, NULL),
  ('SK009548', '系统测试方案', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK009547', 4, 2, NULL),
  ('SK009549', '测试环境申请', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK009547', 4, 2, NULL),
  ('SK009550', '测试数据准备', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK009547', 4, 2, NULL),
  ('SK009551', '功能遍历测试', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK009547', 4, 2, NULL),
  ('SK009552', '业务流程贯通', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK009547', 4, 2, NULL),
  ('SK009553', '模块集成测试', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK009547', 4, 2, NULL),
  ('SK009554', '接口联调测试', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK009547', 4, 2, NULL),
  ('SK009555', '第三方对接测试', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK009547', 4, 2, NULL),
  ('SK009556', '单点登录集成', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK009547', 4, 2, NULL),
  ('SK009557', '消息推送验证', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK009547', 4, 2, NULL),
  ('SK009558', '报表导出验证', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK009547', 4, 2, NULL),
  ('SK009559', '打印功能验证', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK009547', 4, 2, NULL),
  ('SK009560', '升级安装测试', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK009547', 4, 2, NULL),
  ('SK009561', '全新安装测试', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK009547', 4, 2, NULL),
  ('SK009562', '覆盖安装测试', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK009547', 4, 2, NULL),
  ('SK009563', '卸载重装测试', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK009547', 4, 2, NULL),
  ('SK009564', '补丁升级回归', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK009547', 4, 2, NULL),
  ('SK009565', '数据库升级脚本', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK009547', 4, 2, NULL),
  ('SK009566', '配置项兼容测试', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK009547', 4, 2, NULL),
  ('SK009567', '浏览器兼容矩阵', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK009547', 4, 2, NULL),
  ('SK009568', '操作系统兼容', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK009547', 4, 2, NULL),
  ('SK009569', '数据库版本兼容', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK009547', 4, 2, NULL),
  ('SK009570', '打印机型号适配', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK009547', 4, 2, NULL),
  ('SK009571', '回归测试策略', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK009547', 4, 2, NULL),
  ('SK009572', '自动化回归接入', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK009547', 4, 2, NULL),
  ('SK009573', '缺陷回归验证', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK009547', 4, 2, NULL),
  ('SK009574', '版本发布测试', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK009547', 4, 2, NULL),
  ('SK009575', '发布检查单', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK009547', 4, 2, NULL),
  ('SK009576', '版本说明编写', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK009547', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK009546 软件测试与质量 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009547 系统与集成测试 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009548 系统测试方案 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009549 测试环境申请 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009550 测试数据准备 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009551 功能遍历测试 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009552 业务流程贯通 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009553 模块集成测试 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009554 接口联调测试 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009555 第三方对接测试 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009556 单点登录集成 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009557 消息推送验证 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009558 报表导出验证 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009559 打印功能验证 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009560 升级安装测试 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009561 全新安装测试 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009562 覆盖安装测试 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009563 卸载重装测试 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009564 补丁升级回归 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009565 数据库升级脚本 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009566 配置项兼容测试 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009567 浏览器兼容矩阵 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009568 操作系统兼容 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009569 数据库版本兼容 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009570 打印机型号适配 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009571 回归测试策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009572 自动化回归接入 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009573 缺陷回归验证 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009574 版本发布测试 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009575 发布检查单 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009576 版本说明编写 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-004 计算机软件 × 职能 软件研发管理 | 2026-11-29 | 行业码: BOSS-004、GB-65 | 编码区间 SK009577~SK009614 | 来源清单
-- [910000095] Google SRE Book | Google | https://sre.google/sre-book/table-of-contents/ | 覆盖: 版本火车/发布治理/研发度量/团队管理约70词 | 缺口: OKR 与绩效细节归 BOSS-001 技术管理格
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK009577', '软件研发管理', '[]', 'SKILL', NULL, '["管理层/高管","项目管理"]', 'LLM_GEN', 'SK009223', 2, 2, NULL),
  ('SK009578', '版本与发布治理', '[]', 'SKILL', NULL, '["管理层/高管","项目管理"]', 'LLM_GEN', 'SK009577', 3, 2, NULL),
  ('SK009579', '版本火车规划', '[]', 'SKILL', NULL, '["管理层/高管","项目管理"]', 'LLM_GEN', 'SK009578', 4, 2, NULL),
  ('SK009580', '版本需求准入', '[]', 'SKILL', NULL, '["管理层/高管","项目管理"]', 'LLM_GEN', 'SK009578', 4, 2, NULL),
  ('SK009581', '发布日历管理', '[]', 'SKILL', NULL, '["管理层/高管","项目管理"]', 'LLM_GEN', 'SK009578', 4, 2, NULL),
  ('SK009582', '发布评审会', '[]', 'SKILL', NULL, '["管理层/高管","项目管理"]', 'LLM_GEN', 'SK009578', 4, 2, NULL),
  ('SK009583', '发布检查清单', '[]', 'SKILL', NULL, '["管理层/高管","项目管理"]', 'LLM_GEN', 'SK009578', 4, 2, NULL),
  ('SK009584', '发布窗口协调', '[]', 'SKILL', NULL, '["管理层/高管","项目管理"]', 'LLM_GEN', 'SK009578', 4, 2, NULL),
  ('SK009585', '客户升级排期', '[]', 'SKILL', NULL, '["管理层/高管","项目管理"]', 'LLM_GEN', 'SK009578', 4, 2, NULL),
  ('SK009586', '升级包分批推送', '[]', 'SKILL', NULL, '["管理层/高管","项目管理"]', 'LLM_GEN', 'SK009578', 4, 2, NULL),
  ('SK009587', '升级失败应急', '[]', 'SKILL', NULL, '["管理层/高管","项目管理"]', 'LLM_GEN', 'SK009578', 4, 2, NULL),
  ('SK009588', '线上问题热修', '[]', 'SKILL', NULL, '["管理层/高管","项目管理"]', 'LLM_GEN', 'SK009578', 4, 2, NULL),
  ('SK009589', '补丁分级发布', '[]', 'SKILL', NULL, '["管理层/高管","项目管理"]', 'LLM_GEN', 'SK009578', 4, 2, NULL),
  ('SK009590', '发布后观察期', '[]', 'SKILL', NULL, '["管理层/高管","项目管理"]', 'LLM_GEN', 'SK009578', 4, 2, NULL),
  ('SK009591', '监控告警值守', '[]', 'SKILL', NULL, '["管理层/高管","项目管理"]', 'LLM_GEN', 'SK009578', 4, 2, NULL),
  ('SK009592', '客户反馈收集', '[]', 'SKILL', NULL, '["管理层/高管","项目管理"]', 'LLM_GEN', 'SK009578', 4, 2, NULL),
  ('SK009593', '问题快速响应', '[]', 'SKILL', NULL, '["管理层/高管","项目管理"]', 'LLM_GEN', 'SK009578', 4, 2, NULL),
  ('SK009594', '版本说明公告', '[]', 'SKILL', NULL, '["管理层/高管","项目管理"]', 'LLM_GEN', 'SK009578', 4, 2, NULL),
  ('SK009595', '升级完成确认', '[]', 'SKILL', NULL, '["管理层/高管","项目管理"]', 'LLM_GEN', 'SK009578', 4, 2, NULL),
  ('SK009596', '研发效能度量业务域', '[]', 'SKILL', NULL, '["管理层/高管","项目管理"]', 'LLM_GEN', 'SK009577', 3, 2, NULL),
  ('SK009597', '交付周期度量', '[]', 'SKILL', NULL, '["管理层/高管","项目管理"]', 'LLM_GEN', 'SK009596', 4, 2, NULL),
  ('SK009598', '需求吞吐统计', '[]', 'SKILL', NULL, '["管理层/高管","项目管理"]', 'LLM_GEN', 'SK009596', 4, 2, NULL),
  ('SK009599', '缺陷密度统计', '[]', 'SKILL', NULL, '["管理层/高管","项目管理"]', 'LLM_GEN', 'SK009596', 4, 2, NULL),
  ('SK009600', '缺陷收敛趋势', '[]', 'SKILL', NULL, '["管理层/高管","项目管理"]', 'LLM_GEN', 'SK009596', 4, 2, NULL),
  ('SK009601', '逃逸缺陷分析', '[]', 'SKILL', NULL, '["管理层/高管","项目管理"]', 'LLM_GEN', 'SK009596', 4, 2, NULL),
  ('SK009602', '代码评审覆盖率', '[]', 'SKILL', NULL, '["管理层/高管","项目管理"]', 'LLM_GEN', 'SK009596', 4, 2, NULL),
  ('SK009603', '测试覆盖率度量', '[]', 'SKILL', NULL, '["管理层/高管","项目管理"]', 'LLM_GEN', 'SK009596', 4, 2, NULL),
  ('SK009604', '构建成功率', '[]', 'SKILL', NULL, '["管理层/高管","项目管理"]', 'LLM_GEN', 'SK009596', 4, 2, NULL),
  ('SK009605', '自动化比例', '[]', 'SKILL', NULL, '["管理层/高管","项目管理"]', 'LLM_GEN', 'SK009596', 4, 2, NULL),
  ('SK009606', '环境可用率', '[]', 'SKILL', NULL, '["管理层/高管","项目管理"]', 'LLM_GEN', 'SK009596', 4, 2, NULL),
  ('SK009607', '返工率分析', '[]', 'SKILL', NULL, '["管理层/高管","项目管理"]', 'LLM_GEN', 'SK009596', 4, 2, NULL),
  ('SK009608', '工时投入分析', '[]', 'SKILL', NULL, '["管理层/高管","项目管理"]', 'LLM_GEN', 'SK009596', 4, 2, NULL),
  ('SK009609', '研发效能看板', '[]', 'SKILL', NULL, '["管理层/高管","项目管理"]', 'LLM_GEN', 'SK009596', 4, 2, NULL),
  ('SK009610', '季度效能复盘', '[]', 'SKILL', NULL, '["管理层/高管","项目管理"]', 'LLM_GEN', 'SK009596', 4, 2, NULL),
  ('SK009611', '瓶颈识别改进', '[]', 'SKILL', NULL, '["管理层/高管","项目管理"]', 'LLM_GEN', 'SK009596', 4, 2, NULL),
  ('SK009612', '流程裁剪优化', '[]', 'SKILL', NULL, '["管理层/高管","项目管理"]', 'LLM_GEN', 'SK009596', 4, 2, NULL),
  ('SK009613', '工具链整合', '[]', 'SKILL', NULL, '["管理层/高管","项目管理"]', 'LLM_GEN', 'SK009596', 4, 2, NULL),
  ('SK009614', '度量指标治理', '[]', 'SKILL', NULL, '["管理层/高管","项目管理"]', 'LLM_GEN', 'SK009596', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK009577 软件研发管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009578 版本与发布治理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009579 版本火车规划 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009580 版本需求准入 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009581 发布日历管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009582 发布评审会 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009583 发布检查清单 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009584 发布窗口协调 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009585 客户升级排期 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009586 升级包分批推送 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009587 升级失败应急 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009588 线上问题热修 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009589 补丁分级发布 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009590 发布后观察期 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009591 监控告警值守 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009592 客户反馈收集 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009593 问题快速响应 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009594 版本说明公告 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009595 升级完成确认 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009596 研发效能度量业务域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009597 交付周期度量 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009598 需求吞吐统计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009599 缺陷密度统计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009600 缺陷收敛趋势 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009601 逃逸缺陷分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009602 代码评审覆盖率 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009603 测试覆盖率度量 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009604 构建成功率 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009605 自动化比例 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009606 环境可用率 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009607 返工率分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009608 工时投入分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009609 研发效能看板 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009610 季度效能复盘 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009611 瓶颈识别改进 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009612 流程裁剪优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009613 工具链整合 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009614 度量指标治理 | LLM_GEN 待人工补充来源
