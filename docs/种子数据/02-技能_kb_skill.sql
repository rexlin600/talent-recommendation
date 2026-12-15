-- 知识库初始化：每张表一条批量 INSERT，只用于空表。
-- 仅包含已启用的基础工具和通用技能；不包含岗位专属扩写或待审核词。
SET NAMES utf8mb4;
INSERT INTO `kb_skill` (`concept_code`, `concept_name`, `description`, `aliases`, `skill_kind`, `implies_json`, `related_json`, `origin`, `parent_code`, `level_no`, `state`) VALUES
('SK2JHR6YJGIK', 'ERP', '用于整合财务、采购、库存等企业资源信息的管理系统类别。', '["企业资源计划","enterprise resource planning"]', 'TOOL', NULL, NULL, 3, NULL, 1, 1),
('SK4FQBS5KRX4', '数据统计', '按明确口径对数据进行统计汇总，并核对结果。', NULL, 'SKILL', NULL, '["SKLWHMN5RABH"]', 3, NULL, 1, 1),
('SK7K5B4AFPRZ', 'Excel', 'Microsoft 的电子表格软件，支持数据整理、计算和图表制作。', '["Microsoft Excel","MS Excel"]', 'TOOL', NULL, '["SKKGRU4ZJXL4"]', 3, 'SKFV4LZFHCU7', 3, 1),
('SKEYYK2X23A5', 'Python', '用于自动化、数据处理与应用开发等工作的通用编程语言。', '[]', 'SKILL', NULL, '[]', 1, NULL, 1, 1),
('SKFG74RAHD23', 'WPS', '金山的办公软件套件，支持文档、表格和演示等办公任务。', NULL, 'TOOL', NULL, NULL, 3, 'SKJFDX4THO37', 2, 1),
('SKFV4LZFHCU7', 'Microsoft Office', 'Microsoft 提供的办公软件套件。', '["Office","ms office"]', 'TOOL', NULL, NULL, 1, 'SKJFDX4THO37', 2, 1),
('SKIJXQV2XDDC', '客户回访', '在服务或业务动作完成后联系客户收集反馈，并记录、跟进有关事项。', NULL, 'SKILL', NULL, '[]', 3, 'SKTTZ7OEUFNV', 2, 1),
('SKJ3D4KMRCZC', 'SQL', '用于定义、查询及操作关系数据库数据的结构化查询语言。', '["结构化查询语言","structured query language"]', 'SKILL', NULL, '[]', 3, NULL, 1, 1),
('SKJFDX4THO37', '办公自动化软件', '支持文档、流程协作及日常办公任务的软件类别。', NULL, 'TOOL', NULL, NULL, 3, NULL, 1, 1),
('SKKGRU4ZJXL4', '报表制作', '按口径收集和整理数据，设计或生成便于使用的报表。', '["报表编制"]', 'SKILL', NULL, '["SKLWHMN5RABH","SK7K5B4AFPRZ"]', 3, NULL, 1, 1),
('SKLWHMN5RABH', '数据分析', '从数据中检验问题、发现规律并形成可说明的结论。', NULL, 'SKILL', NULL, '["SK4FQBS5KRX4","SKKGRU4ZJXL4"]', 3, NULL, 1, 1),
('SKNMTG6B53AY', '物资采购', '按需求采购物资，跟进比价、订单、交付与记录。', NULL, 'METHOD', NULL, '["SKPVSSFGBUIJ"]', 3, NULL, 1, 1),
('SKOUH5U63U4N', 'PowerPoint', 'Microsoft 用于创建和展示演示文稿的软件。', '["PPT","Microsoft PowerPoint","MS PowerPoint"]', 'TOOL', NULL, NULL, 3, 'SKFV4LZFHCU7', 3, 1),
('SKPVSSFGBUIJ', '库存管理', '管理库存水平、记录和差异，协调补货、盘点和库存处置。', NULL, 'METHOD', NULL, '["SKNMTG6B53AY"]', 3, NULL, 1, 1),
('SKQJQAK347NF', 'Java', '用于开发和运行应用程序的通用编程语言。', '[]', 'SKILL', NULL, '[]', 1, NULL, 1, 1),
('SKQTHBX64N43', '档案管理', '收集、分类、保存档案并按要求提供查询或使用。', NULL, 'METHOD', NULL, NULL, 3, NULL, 1, 1),
('SKTDA6WTXJGR', 'Word', 'Microsoft 的文字处理软件，用于编辑、排版与交付文档。', '["Microsoft Word","MS Word"]', 'TOOL', NULL, NULL, 3, 'SKFV4LZFHCU7', 3, 1),
('SKTKCUWONGGF', '投诉处理', '接收、核实并按权限处理投诉，必要时升级，记录处理结果。', NULL, 'SKILL', NULL, '[]', 3, NULL, 1, 1),
('SKTKEBXG47EO', 'GIT', '用于追踪文件更改和支持协作的软件分布式版本控制系统。', '[]', 'TOOL', NULL, NULL, 3, NULL, 1, 1),
('SKTTZ7OEUFNV', '客户沟通', '围绕客户需求进行说明、确认及进度反馈，减少信息误解。', NULL, 'SKILL', NULL, NULL, 3, NULL, 1, 1);
