-- kb_skill 技能词表批量数据，由词表构建 Agent 追加
SET NAMES utf8mb4;
-- 编码口径: 数值段，行前缀按 skill_kind（SKILL=SK TOOL=TOL METHOD=MED EXPERIENCE=EXP）；旧码数值=新码数值
-- =============================================================
-- 行业 BOSS-073 新闻·出版 技能树 | 2026-11-29 | N8 按职位驱动抽取
-- 结构：行业根(1) × 职位域(2) × 技能(3)；概念全局去重，主索引/前文件命中即复用链接
-- job_families_json=04职位码数组 | 号段 SK180001~SK210000
-- =============================================================
-- BATCH: 行业 BOSS-073 新闻·出版 × 职位 行业根与职位域初始化（职位码: 全部）| 2026-11-29 | 编码区间 SK182531~SK182534 | 来源清单 | 覆盖: 4个(根+域) | 缺口: 无
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK182531', '新闻出版行业技能域', '[]', 'SKILL', NULL, '["JC-18BI7DLOCN", "JC-1L9TCF8AYG", "JC-UHKMRA39E"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK182532', '新闻采编技能域', '[]', 'SKILL', NULL, '["JC-18BI7DLOCN", "JC-1KRVD9FO1T", "JC-1AKHHLPVN3"]', 'LLM_GEN', 'SK182531', 2, 2, NULL),
  ('SK182533', '期刊与学术出版技能域', '[]', 'SKILL', NULL, '["JC-1L9TCF8AYG", "JC-2N4Y5GZBR6", "JC-1IC95L24WX"]', 'LLM_GEN', 'SK182531', 2, 2, NULL),
  ('SK182534', '图书出版与发行技能域', '[]', 'SKILL', NULL, '["JC-UHKMRA39E", "JC-5KMWTG8PH", "JC-1IV8XIM3H8"]', 'LLM_GEN', 'SK182531', 2, 2, NULL)
COMMIT;
-- [REVIEW] SK182531 新闻出版行业技能域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182532 新闻采编技能域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182533 期刊与学术出版技能域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182534 图书出版与发行技能域 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-073 新闻·出版 × 职位 全媒体编辑（职位码: JC-18BI7DLOCN）| 2026-11-29 | 编码区间 EXP182535~SK182539 | 来源清单 [994000016] 出版管理条例 | 国务院 | https://www.gov.cn/ [994000017] 新闻记者证管理办法 | 国家新闻出版署 | https://www.nppa.gov.cn/ | 覆盖: 23条(新5+复用18) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('EXP182535', '有编辑采编经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明编辑记者或采编经验"}', '["JC-18BI7DLOCN"]', 'LLM_GEN', 'SK182532', 3, 2, NULL),
  ('SK182536', '新闻时效抢发安排', '[]', 'SKILL', NULL, '["JC-18BI7DLOCN"]', 'LLM_GEN', 'SK182532', 3, 2, NULL),
  ('SK182537', '消息源多渠道交叉验证', '[]', 'SKILL', NULL, '["JC-18BI7DLOCN"]', 'LLM_GEN', 'SK182532', 3, 2, NULL),
  ('SK182538', '纠错更正与撤稿流程', '[]', 'SKILL', NULL, '["JC-18BI7DLOCN"]', 'LLM_GEN', 'SK182532', 3, 2, NULL),
  ('SK182539', '读者画像与栏目数据复盘', '[]', 'SKILL', NULL, '["JC-18BI7DLOCN"]', 'LLM_GEN', 'SK182532', 3, 2, NULL)
COMMIT;
-- [REVIEW] EXP182535 有编辑采编经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182536 新闻时效抢发安排 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182537 消息源多渠道交叉验证 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182538 纠错更正与撤稿流程 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182539 读者画像与栏目数据复盘 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-073 新闻·出版 × 职位 原创汽车编辑（职位码: JC-1KRVD9FO1T）| 2026-11-29 | 编码区间 SK182540~SK182552 | 来源清单 [994000016] 出版管理条例 | 国务院 | https://www.gov.cn/ [994000017] 新闻记者证管理办法 | 国家新闻出版署 | https://www.nppa.gov.cn/ | 覆盖: 20条(新13+复用7) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK182540', '车型解析文章撰写', '[]', 'SKILL', NULL, '["JC-1KRVD9FO1T"]', 'LLM_GEN', 'SK182532', 3, 2, NULL),
  ('SK182541', '新车首发报道策划', '[]', 'SKILL', NULL, '["JC-1KRVD9FO1T"]', 'LLM_GEN', 'SK182532', 3, 2, NULL),
  ('SK182542', '车展现场报道执行', '[]', 'SKILL', NULL, '["JC-1KRVD9FO1T"]', 'LLM_GEN', 'SK182532', 3, 2, NULL),
  ('SK182543', '试驾报告撰写', '[]', 'SKILL', NULL, '["JC-1KRVD9FO1T"]', 'LLM_GEN', 'SK182532', 3, 2, NULL),
  ('SK182544', '参数配置表核对', '[]', 'SKILL', NULL, '["JC-1KRVD9FO1T"]', 'LLM_GEN', 'SK182532', 3, 2, NULL),
  ('SK182545', '长测栏目运营', '[]', 'SKILL', NULL, '["JC-1KRVD9FO1T"]', 'LLM_GEN', 'SK182532', 3, 2, NULL),
  ('SK182546', '车型竞品对比内容', '[]', 'SKILL', NULL, '["JC-1KRVD9FO1T"]', 'LLM_GEN', 'SK182532', 3, 2, NULL),
  ('SK182547', '技术原理解读能力', '[]', 'SKILL', NULL, '["JC-1KRVD9FO1T"]', 'LLM_GEN', 'SK182532', 3, 2, NULL),
  ('EXP182548', '有汽车媒体经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明汽车媒体或垂直编辑经验"}', '["JC-1KRVD9FO1T"]', 'LLM_GEN', 'SK182532', 3, 2, NULL),
  ('SK182549', '厂商公关稿识别改写', '[]', 'SKILL', NULL, '["JC-1KRVD9FO1T"]', 'LLM_GEN', 'SK182532', 3, 2, NULL),
  ('SK182550', '续航油耗测试方法设计', '[]', 'SKILL', NULL, '["JC-1KRVD9FO1T"]', 'LLM_GEN', 'SK182532', 3, 2, NULL),
  ('SK182551', '读者购车咨询回复', '[]', 'SKILL', NULL, '["JC-1KRVD9FO1T"]', 'LLM_GEN', 'SK182532', 3, 2, NULL),
  ('SK182552', '二手车行情内容跟进', '[]', 'SKILL', NULL, '["JC-1KRVD9FO1T"]', 'LLM_GEN', 'SK182532', 3, 2, NULL)
COMMIT;
-- [REVIEW] SK182540 车型解析文章撰写 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182541 新车首发报道策划 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182542 车展现场报道执行 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182543 试驾报告撰写 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182544 参数配置表核对 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182545 长测栏目运营 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182546 车型竞品对比内容 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182547 技术原理解读能力 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP182548 有汽车媒体经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182549 厂商公关稿识别改写 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182550 续航油耗测试方法设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182551 读者购车咨询回复 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182552 二手车行情内容跟进 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-073 新闻·出版 × 职位 汽车节目专业编辑（职位码: JC-1AKHHLPVN3）| 2026-11-29 | 编码区间 SK182553~SK182569 | 来源清单 [994000016] 出版管理条例 | 国务院 | https://www.gov.cn/ [994000017] 新闻记者证管理办法 | 国家新闻出版署 | https://www.nppa.gov.cn/ | 覆盖: 20条(新17+复用3) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK182553', '节目选题策划', '[]', 'SKILL', NULL, '["JC-1AKHHLPVN3"]', 'LLM_GEN', 'SK182532', 3, 2, NULL),
  ('SK182554', '节目脚本撰写', '[]', 'SKILL', NULL, '["JC-1AKHHLPVN3"]', 'LLM_GEN', 'SK182532', 3, 2, NULL),
  ('SK182555', '嘉宾与车手联络', '[]', 'SKILL', NULL, '["JC-1AKHHLPVN3"]', 'LLM_GEN', 'SK182532', 3, 2, NULL),
  ('SK182556', '外景拍摄执行配合', '[]', 'SKILL', NULL, '["JC-1AKHHLPVN3"]', 'LLM_GEN', 'SK182532', 3, 2, NULL),
  ('SK182557', '节目分镜设计', '[]', 'SKILL', NULL, '["JC-1AKHHLPVN3"]', 'LLM_GEN', 'SK182532', 3, 2, NULL),
  ('SK182558', '解说词撰写', '[]', 'SKILL', NULL, '["JC-1AKHHLPVN3"]', 'LLM_GEN', 'SK182532', 3, 2, NULL),
  ('SK182559', '赛事与新车热点跟进', '[]', 'SKILL', NULL, '["JC-1AKHHLPVN3"]', 'LLM_GEN', 'SK182532', 3, 2, NULL),
  ('SK182560', '栏目录制排期协调', '[]', 'SKILL', NULL, '["JC-1AKHHLPVN3"]', 'LLM_GEN', 'SK182532', 3, 2, NULL),
  ('SK182561', '短视频切片规划', '[]', 'SKILL', NULL, '["JC-1AKHHLPVN3"]', 'LLM_GEN', 'SK182532', 3, 2, NULL),
  ('SK182562', '字幕专业术语校对', '[]', 'SKILL', NULL, '["JC-1AKHHLPVN3"]', 'LLM_GEN', 'SK182532', 3, 2, NULL),
  ('SK182563', '厂商资料核实引用', '[]', 'SKILL', NULL, '["JC-1AKHHLPVN3"]', 'LLM_GEN', 'SK182532', 3, 2, NULL),
  ('EXP182564', '有汽车节目经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明汽车节目或视频栏目经验"}', '["JC-1AKHHLPVN3"]', 'LLM_GEN', 'SK182532', 3, 2, NULL),
  ('SK182565', '试驾安全流程设计', '[]', 'SKILL', NULL, '["JC-1AKHHLPVN3"]', 'LLM_GEN', 'SK182532', 3, 2, NULL),
  ('SK182566', '演播室与外景机位规划', '[]', 'SKILL', NULL, '["JC-1AKHHLPVN3"]', 'LLM_GEN', 'SK182532', 3, 2, NULL),
  ('SK182567', '节目数据复盘优化', '[]', 'SKILL', NULL, '["JC-1AKHHLPVN3"]', 'LLM_GEN', 'SK182532', 3, 2, NULL),
  ('SK182568', '合作品牌内容边界', '[]', 'SKILL', NULL, '["JC-1AKHHLPVN3"]', 'LLM_GEN', 'SK182532', 3, 2, NULL),
  ('SK182569', '观众互动话题设计', '[]', 'SKILL', NULL, '["JC-1AKHHLPVN3"]', 'LLM_GEN', 'SK182532', 3, 2, NULL)
COMMIT;
-- [REVIEW] SK182553 节目选题策划 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182554 节目脚本撰写 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182555 嘉宾与车手联络 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182556 外景拍摄执行配合 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182557 节目分镜设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182558 解说词撰写 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182559 赛事与新车热点跟进 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182560 栏目录制排期协调 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182561 短视频切片规划 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182562 字幕专业术语校对 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182563 厂商资料核实引用 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP182564 有汽车节目经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182565 试驾安全流程设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182566 演播室与外景机位规划 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182567 节目数据复盘优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182568 合作品牌内容边界 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182569 观众互动话题设计 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-073 新闻·出版 × 职位 宣传策划专员(综合新闻宣传)（职位码: JC-2OUGPF11BR）| 2026-11-29 | 编码区间 SK182570~SK182585 | 来源清单 [994000016] 出版管理条例 | 国务院 | https://www.gov.cn/ [994000017] 新闻记者证管理办法 | 国家新闻出版署 | https://www.nppa.gov.cn/ | 覆盖: 20条(新16+复用4) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK182570', '新闻通稿撰写', '[]', 'SKILL', NULL, '["JC-2OUGPF11BR"]', 'LLM_GEN', 'SK182532', 3, 2, NULL),
  ('SK182571', '宣传方案策划', '[]', 'SKILL', NULL, '["JC-2OUGPF11BR"]', 'LLM_GEN', 'SK182532', 3, 2, NULL),
  ('SK182572', '企业公众号运营', '[]', 'SKILL', NULL, '["JC-2OUGPF11BR"]', 'LLM_GEN', 'SK182532', 3, 2, NULL),
  ('SK182573', '内刊与简报编辑', '[]', 'SKILL', NULL, '["JC-2OUGPF11BR"]', 'LLM_GEN', 'SK182532', 3, 2, NULL),
  ('SK182574', '先进典型采访报道', '[]', 'SKILL', NULL, '["JC-2OUGPF11BR"]', 'LLM_GEN', 'SK182532', 3, 2, NULL),
  ('SK182575', '图片新闻拍摄组织', '[]', 'SKILL', NULL, '["JC-2OUGPF11BR"]', 'LLM_GEN', 'SK182532', 3, 2, NULL),
  ('SK182576', '宣传口径审核', '[]', 'SKILL', NULL, '["JC-2OUGPF11BR"]', 'LLM_GEN', 'SK182532', 3, 2, NULL),
  ('SK182577', '重大节点宣传排期', '[]', 'SKILL', NULL, '["JC-2OUGPF11BR"]', 'LLM_GEN', 'SK182532', 3, 2, NULL),
  ('SK182578', '上级单位信息报送', '[]', 'SKILL', NULL, '["JC-2OUGPF11BR"]', 'LLM_GEN', 'SK182532', 3, 2, NULL),
  ('SK182579', '宣传栏与展板更新', '[]', 'SKILL', NULL, '["JC-2OUGPF11BR"]', 'LLM_GEN', 'SK182532', 3, 2, NULL),
  ('EXP182580', '有新闻宣传经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明企业或单位新闻宣传经验"}', '["JC-2OUGPF11BR"]', 'LLM_GEN', 'SK182532', 3, 2, NULL),
  ('SK182581', '微视频与H5宣传制作', '[]', 'SKILL', NULL, '["JC-2OUGPF11BR"]', 'LLM_GEN', 'SK182532', 3, 2, NULL),
  ('SK182582', '媒体对接与投稿跟进', '[]', 'SKILL', NULL, '["JC-2OUGPF11BR"]', 'LLM_GEN', 'SK182532', 3, 2, NULL),
  ('SK182583', '宣讲活动组织执行', '[]', 'SKILL', NULL, '["JC-2OUGPF11BR"]', 'LLM_GEN', 'SK182532', 3, 2, NULL),
  ('SK182584', '保密审查与敏感信息把关', '[]', 'SKILL', NULL, '["JC-2OUGPF11BR"]', 'LLM_GEN', 'SK182532', 3, 2, NULL),
  ('SK182585', '宣传台账与归档', '[]', 'SKILL', NULL, '["JC-2OUGPF11BR"]', 'LLM_GEN', 'SK182532', 3, 2, NULL)
COMMIT;
-- [REVIEW] SK182570 新闻通稿撰写 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182571 宣传方案策划 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182572 企业公众号运营 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182573 内刊与简报编辑 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182574 先进典型采访报道 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182575 图片新闻拍摄组织 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182576 宣传口径审核 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182577 重大节点宣传排期 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182578 上级单位信息报送 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182579 宣传栏与展板更新 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP182580 有新闻宣传经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182581 微视频与H5宣传制作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182582 媒体对接与投稿跟进 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182583 宣讲活动组织执行 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182584 保密审查与敏感信息把关 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182585 宣传台账与归档 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-073 新闻·出版 × 职位 矿冶工程杂志编辑（职位码: JC-1L9TCF8AYG）| 2026-11-29 | 编码区间 SK182586~SK182607 | 来源清单 [994000016] 出版管理条例 | 国务院 | https://www.gov.cn/ [994000017] 新闻记者证管理办法 | 国家新闻出版署 | https://www.nppa.gov.cn/ | 覆盖: 22条(新22+复用0) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK182586', '学术来稿初审', '[]', 'SKILL', NULL, '["JC-1L9TCF8AYG"]', 'LLM_GEN', 'SK182533', 3, 2, NULL),
  ('SK182587', '同行评议邀约组织', '[]', 'SKILL', NULL, '["JC-1L9TCF8AYG"]', 'LLM_GEN', 'SK182533', 3, 2, NULL),
  ('SK182588', '退修意见撰写', '[]', 'SKILL', NULL, '["JC-1L9TCF8AYG"]', 'LLM_GEN', 'SK182533', 3, 2, NULL),
  ('SK182589', '录用定稿会组织', '[]', 'SKILL', NULL, '["JC-1L9TCF8AYG"]', 'LLM_GEN', 'SK182533', 3, 2, NULL),
  ('SK182590', '学术规范与查重审核', '[]', 'SKILL', NULL, '["JC-1L9TCF8AYG"]', 'LLM_GEN', 'SK182533', 3, 2, NULL),
  ('SK182591', '期刊编校规范执行', '[]', 'SKILL', NULL, '["JC-1L9TCF8AYG"]', 'LLM_GEN', 'SK182533', 3, 2, NULL),
  ('SK182592', '图表公式规范审校', '[]', 'SKILL', NULL, '["JC-1L9TCF8AYG"]', 'LLM_GEN', 'SK182533', 3, 2, NULL),
  ('SK182593', '参考文献格式核查', '[]', 'SKILL', NULL, '["JC-1L9TCF8AYG"]', 'LLM_GEN', 'SK182533', 3, 2, NULL),
  ('SK182594', '中英文摘要审校', '[]', 'SKILL', NULL, '["JC-1L9TCF8AYG"]', 'LLM_GEN', 'SK182533', 3, 2, NULL),
  ('TOL182595', '采编系统操作', '[]', 'TOOL', NULL, '["JC-1L9TCF8AYG"]', 'LLM_GEN', 'SK182533', 3, 2, NULL),
  ('SK182596', '栏目专题策划', '[]', 'SKILL', NULL, '["JC-1L9TCF8AYG"]', 'LLM_GEN', 'SK182533', 3, 2, NULL),
  ('SK182597', '组稿与约稿', '[]', 'SKILL', NULL, '["JC-1L9TCF8AYG"]', 'LLM_GEN', 'SK182533', 3, 2, NULL),
  ('SK182598', '审稿专家库维护', '[]', 'SKILL', NULL, '["JC-1L9TCF8AYG"]', 'LLM_GEN', 'SK182533', 3, 2, NULL),
  ('SK182599', '期刊影响因子跟踪', '[]', 'SKILL', NULL, '["JC-1L9TCF8AYG"]', 'LLM_GEN', 'SK182533', 3, 2, NULL),
  ('SK182600', '出版伦理与不端处理', '[]', 'SKILL', NULL, '["JC-1L9TCF8AYG"]', 'LLM_GEN', 'SK182533', 3, 2, NULL),
  ('SK182601', '编委会议材料准备', '[]', 'SKILL', NULL, '["JC-1L9TCF8AYG"]', 'LLM_GEN', 'SK182533', 3, 2, NULL),
  ('EXP182602', '有学术期刊编辑经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明学术期刊编辑或理工科背景"}', '["JC-1L9TCF8AYG"]', 'LLM_GEN', 'SK182533', 3, 2, NULL),
  ('SK182603', '矿冶行业前沿跟踪', '[]', 'SKILL', NULL, '["JC-1L9TCF8AYG"]', 'LLM_GEN', 'SK182533', 3, 2, NULL),
  ('SK182604', '英文长摘要润色', '[]', 'SKILL', NULL, '["JC-1L9TCF8AYG"]', 'LLM_GEN', 'SK182533', 3, 2, NULL),
  ('SK182605', '优先出版与网络首发流程', '[]', 'SKILL', NULL, '["JC-1L9TCF8AYG"]', 'LLM_GEN', 'SK182533', 3, 2, NULL),
  ('SK182606', '期刊年检与报送材料', '[]', 'SKILL', NULL, '["JC-1L9TCF8AYG"]', 'LLM_GEN', 'SK182533', 3, 2, NULL),
  ('SK182607', '作者学术不端调查配合', '[]', 'SKILL', NULL, '["JC-1L9TCF8AYG"]', 'LLM_GEN', 'SK182533', 3, 2, NULL)
COMMIT;
-- [REVIEW] SK182586 学术来稿初审 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182587 同行评议邀约组织 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182588 退修意见撰写 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182589 录用定稿会组织 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182590 学术规范与查重审核 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182591 期刊编校规范执行 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182592 图表公式规范审校 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182593 参考文献格式核查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182594 中英文摘要审校 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL182595 采编系统操作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182596 栏目专题策划 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182597 组稿与约稿 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182598 审稿专家库维护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182599 期刊影响因子跟踪 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182600 出版伦理与不端处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182601 编委会议材料准备 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP182602 有学术期刊编辑经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182603 矿冶行业前沿跟踪 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182604 英文长摘要润色 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182605 优先出版与网络首发流程 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182606 期刊年检与报送材料 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182607 作者学术不端调查配合 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-073 新闻·出版 × 职位 文献编辑（职位码: JC-2N4Y5GZBR6）| 2026-11-29 | 编码区间 SK182608~SK182626 | 来源清单 [994000016] 出版管理条例 | 国务院 | https://www.gov.cn/ [994000017] 新闻记者证管理办法 | 国家新闻出版署 | https://www.nppa.gov.cn/ | 覆盖: 20条(新19+复用1) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK182608', '古籍文献整理校勘', '[]', 'SKILL', NULL, '["JC-2N4Y5GZBR6"]', 'LLM_GEN', 'SK182533', 3, 2, NULL),
  ('SK182609', '标点与释文审校', '[]', 'SKILL', NULL, '["JC-2N4Y5GZBR6"]', 'LLM_GEN', 'SK182533', 3, 2, NULL),
  ('SK182610', '版本比对与源流考辨', '[]', 'SKILL', NULL, '["JC-2N4Y5GZBR6"]', 'LLM_GEN', 'SK182533', 3, 2, NULL),
  ('SK182611', '编目与分类著录', '[]', 'SKILL', NULL, '["JC-2N4Y5GZBR6"]', 'LLM_GEN', 'SK182533', 3, 2, NULL),
  ('SK182612', '索引编制', '[]', 'SKILL', NULL, '["JC-2N4Y5GZBR6"]', 'LLM_GEN', 'SK182533', 3, 2, NULL),
  ('SK182613', '注释体例统一', '[]', 'SKILL', NULL, '["JC-2N4Y5GZBR6"]', 'LLM_GEN', 'SK182533', 3, 2, NULL),
  ('SK182614', '繁简转换与异体字处理', '[]', 'SKILL', NULL, '["JC-2N4Y5GZBR6"]', 'LLM_GEN', 'SK182533', 3, 2, NULL),
  ('SK182615', '引文出处核查', '[]', 'SKILL', NULL, '["JC-2N4Y5GZBR6"]', 'LLM_GEN', 'SK182533', 3, 2, NULL),
  ('SK182616', '图像扫描与清晰度把关', '[]', 'SKILL', NULL, '["JC-2N4Y5GZBR6"]', 'LLM_GEN', 'SK182533', 3, 2, NULL),
  ('SK182617', '数字化文本校对', '[]', 'SKILL', NULL, '["JC-2N4Y5GZBR6"]', 'LLM_GEN', 'SK182533', 3, 2, NULL),
  ('SK182618', '专题文献汇编策划', '[]', 'SKILL', NULL, '["JC-2N4Y5GZBR6"]', 'LLM_GEN', 'SK182533', 3, 2, NULL),
  ('SK182619', '版权与底本授权确认', '[]', 'SKILL', NULL, '["JC-2N4Y5GZBR6"]', 'LLM_GEN', 'SK182533', 3, 2, NULL),
  ('SK182620', '稿件档案管理', '[]', 'SKILL', NULL, '["JC-2N4Y5GZBR6"]', 'LLM_GEN', 'SK182533', 3, 2, NULL),
  ('EXP182621', '有文献整理经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明文献整理或古文献专业背景"}', '["JC-2N4Y5GZBR6"]', 'LLM_GEN', 'SK182533', 3, 2, NULL),
  ('TOL182622', '工具书与数据库检索', '[]', 'TOOL', NULL, '["JC-2N4Y5GZBR6"]', 'LLM_GEN', 'SK182533', 3, 2, NULL),
  ('SK182623', '甲骨金石等专类文献辨识基础', '[]', 'SKILL', NULL, '["JC-2N4Y5GZBR6"]', 'LLM_GEN', 'SK182533', 3, 2, NULL),
  ('SK182624', '错字漏字质检抽查', '[]', 'SKILL', NULL, '["JC-2N4Y5GZBR6"]', 'LLM_GEN', 'SK182533', 3, 2, NULL),
  ('SK182625', '学术会议论文集编务', '[]', 'SKILL', NULL, '["JC-2N4Y5GZBR6"]', 'LLM_GEN', 'SK182533', 3, 2, NULL),
  ('SK182626', '读者勘误受理与修订', '[]', 'SKILL', NULL, '["JC-2N4Y5GZBR6"]', 'LLM_GEN', 'SK182533', 3, 2, NULL)
COMMIT;
-- [REVIEW] SK182608 古籍文献整理校勘 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182609 标点与释文审校 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182610 版本比对与源流考辨 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182611 编目与分类著录 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182612 索引编制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182613 注释体例统一 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182614 繁简转换与异体字处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182615 引文出处核查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182616 图像扫描与清晰度把关 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182617 数字化文本校对 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182618 专题文献汇编策划 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182619 版权与底本授权确认 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182620 稿件档案管理 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP182621 有文献整理经验 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL182622 工具书与数据库检索 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182623 甲骨金石等专类文献辨识基础 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182624 错字漏字质检抽查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182625 学术会议论文集编务 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182626 读者勘误受理与修订 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-073 新闻·出版 × 职位 期刊与会务运营（职位码: JC-1IC95L24WX）| 2026-11-29 | 编码区间 SK182627~SK182645 | 来源清单 [994000016] 出版管理条例 | 国务院 | https://www.gov.cn/ [994000017] 新闻记者证管理办法 | 国家新闻出版署 | https://www.nppa.gov.cn/ | 覆盖: 20条(新19+复用1) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK182627', '期刊排期与组稿跟进', '[]', 'SKILL', NULL, '["JC-1IC95L24WX"]', 'LLM_GEN', 'SK182533', 3, 2, NULL),
  ('SK182628', '学术会议征稿组织', '[]', 'SKILL', NULL, '["JC-1IC95L24WX"]', 'LLM_GEN', 'SK182533', 3, 2, NULL),
  ('SK182629', '会务手册编制', '[]', 'SKILL', NULL, '["JC-1IC95L24WX"]', 'LLM_GEN', 'SK182533', 3, 2, NULL),
  ('SK182630', '会场布置与签到执行', '[]', 'SKILL', NULL, '["JC-1IC95L24WX"]', 'LLM_GEN', 'SK182533', 3, 2, NULL),
  ('SK182631', '报告幻灯收集审核', '[]', 'SKILL', NULL, '["JC-1IC95L24WX"]', 'LLM_GEN', 'SK182533', 3, 2, NULL),
  ('SK182632', '会议论文集编辑', '[]', 'SKILL', NULL, '["JC-1IC95L24WX"]', 'LLM_GEN', 'SK182533', 3, 2, NULL),
  ('SK182633', '会议注册与收费管理', '[]', 'SKILL', NULL, '["JC-1IC95L24WX"]', 'LLM_GEN', 'SK182533', 3, 2, NULL),
  ('SK182634', '线上直播会议执行', '[]', 'SKILL', NULL, '["JC-1IC95L24WX"]', 'LLM_GEN', 'SK182533', 3, 2, NULL),
  ('SK182635', '学术平台内容更新', '[]', 'SKILL', NULL, '["JC-1IC95L24WX"]', 'LLM_GEN', 'SK182533', 3, 2, NULL),
  ('SK182636', '会员单位联络维护', '[]', 'SKILL', NULL, '["JC-1IC95L24WX"]', 'LLM_GEN', 'SK182533', 3, 2, NULL),
  ('SK182637', '会议赞助洽谈', '[]', 'SKILL', NULL, '["JC-1IC95L24WX"]', 'LLM_GEN', 'SK182533', 3, 2, NULL),
  ('SK182638', '会后纪要与新闻稿', '[]', 'SKILL', NULL, '["JC-1IC95L24WX"]', 'LLM_GEN', 'SK182533', 3, 2, NULL),
  ('SK182639', '会议影像资料归档', '[]', 'SKILL', NULL, '["JC-1IC95L24WX"]', 'LLM_GEN', 'SK182533', 3, 2, NULL),
  ('EXP182640', '有期刊会务经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明期刊运营或学术会务经验"}', '["JC-1IC95L24WX"]', 'LLM_GEN', 'SK182533', 3, 2, NULL),
  ('SK182641', '卫星会与分会场统筹', '[]', 'SKILL', NULL, '["JC-1IC95L24WX"]', 'LLM_GEN', 'SK182533', 3, 2, NULL),
  ('TOL182642', '投稿系统后台维护', '[]', 'TOOL', NULL, '["JC-1IC95L24WX"]', 'LLM_GEN', 'SK182533', 3, 2, NULL),
  ('SK182643', '审稿费与劳务结算', '[]', 'SKILL', NULL, '["JC-1IC95L24WX"]', 'LLM_GEN', 'SK182533', 3, 2, NULL),
  ('SK182644', '会议预算编制执行', '[]', 'SKILL', NULL, '["JC-1IC95L24WX"]', 'LLM_GEN', 'SK182533', 3, 2, NULL),
  ('SK182645', '参会代表满意度调研', '[]', 'SKILL', NULL, '["JC-1IC95L24WX"]', 'LLM_GEN', 'SK182533', 3, 2, NULL)
COMMIT;
-- [REVIEW] SK182627 期刊排期与组稿跟进 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182628 学术会议征稿组织 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182629 会务手册编制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182630 会场布置与签到执行 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182631 报告幻灯收集审核 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182632 会议论文集编辑 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182633 会议注册与收费管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182634 线上直播会议执行 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182635 学术平台内容更新 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182636 会员单位联络维护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182637 会议赞助洽谈 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182638 会后纪要与新闻稿 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182639 会议影像资料归档 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP182640 有期刊会务经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182641 卫星会与分会场统筹 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL182642 投稿系统后台维护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182643 审稿费与劳务结算 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182644 会议预算编制执行 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182645 参会代表满意度调研 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-073 新闻·出版 × 职位 编辑岗（职位码: JC-PNAS1TNKG）| 2026-11-29 | 编码区间 SK182646~SK182660 | 来源清单 [994000016] 出版管理条例 | 国务院 | https://www.gov.cn/ [994000017] 新闻记者证管理办法 | 国家新闻出版署 | https://www.nppa.gov.cn/ | 覆盖: 20条(新15+复用5) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK182646', '稿件初审与退改', '[]', 'SKILL', NULL, '["JC-PNAS1TNKG"]', 'LLM_GEN', 'SK182533', 3, 2, NULL),
  ('SK182647', '编校质量自查', '[]', 'SKILL', NULL, '["JC-PNAS1TNKG"]', 'LLM_GEN', 'SK182533', 3, 2, NULL),
  ('SK182648', '内容导向与合规审核', '[]', 'SKILL', NULL, '["JC-PNAS1TNKG"]', 'LLM_GEN', 'SK182533', 3, 2, NULL),
  ('SK182649', '作者沟通与改稿指导', '[]', 'SKILL', NULL, '["JC-PNAS1TNKG"]', 'LLM_GEN', 'SK182533', 3, 2, NULL),
  ('SK182650', '标题与版式建议', '[]', 'SKILL', NULL, '["JC-PNAS1TNKG"]', 'LLM_GEN', 'SK182533', 3, 2, NULL),
  ('SK182651', '图片图表审校', '[]', 'SKILL', NULL, '["JC-PNAS1TNKG"]', 'LLM_GEN', 'SK182533', 3, 2, NULL),
  ('SK182652', '出版进度跟进', '[]', 'SKILL', NULL, '["JC-PNAS1TNKG"]', 'LLM_GEN', 'SK182533', 3, 2, NULL),
  ('SK182653', '编务档案管理', '[]', 'SKILL', NULL, '["JC-PNAS1TNKG"]', 'LLM_GEN', 'SK182533', 3, 2, NULL),
  ('SK182654', '读者来信与勘误处理', '[]', 'SKILL', NULL, '["JC-PNAS1TNKG"]', 'LLM_GEN', 'SK182533', 3, 2, NULL),
  ('EXP182655', '有编辑岗位经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明编辑岗位或出版经验"}', '["JC-PNAS1TNKG"]', 'LLM_GEN', 'SK182533', 3, 2, NULL),
  ('SK182656', '出版资质与书号流程了解', '[]', 'SKILL', NULL, '["JC-PNAS1TNKG"]', 'LLM_GEN', 'SK182533', 3, 2, NULL),
  ('SK182657', '质量抽检与差错率控制', '[]', 'SKILL', NULL, '["JC-PNAS1TNKG"]', 'LLM_GEN', 'SK182533', 3, 2, NULL),
  ('SK182658', '新媒体端内容改编', '[]', 'SKILL', NULL, '["JC-PNAS1TNKG"]', 'LLM_GEN', 'SK182533', 3, 2, NULL),
  ('SK182659', '印前文件核对与下厂盯印', '[]', 'SKILL', NULL, '["JC-PNAS1TNKG"]', 'LLM_GEN', 'SK182533', 3, 2, NULL),
  ('SK182660', '样书登记与寄送', '[]', 'SKILL', NULL, '["JC-PNAS1TNKG"]', 'LLM_GEN', 'SK182533', 3, 2, NULL)
COMMIT;
-- [REVIEW] SK182646 稿件初审与退改 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182647 编校质量自查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182648 内容导向与合规审核 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182649 作者沟通与改稿指导 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182650 标题与版式建议 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182651 图片图表审校 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182652 出版进度跟进 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182653 编务档案管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182654 读者来信与勘误处理 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP182655 有编辑岗位经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182656 出版资质与书号流程了解 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182657 质量抽检与差错率控制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182658 新媒体端内容改编 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182659 印前文件核对与下厂盯印 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182660 样书登记与寄送 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-073 新闻·出版 × 职位 图书发行总监（职位码: JC-UHKMRA39E）| 2026-11-29 | 编码区间 SK182661~SK182680 | 来源清单 [994000016] 出版管理条例 | 国务院 | https://www.gov.cn/ [994000017] 新闻记者证管理办法 | 国家新闻出版署 | https://www.nppa.gov.cn/ | 覆盖: 20条(新20+复用0) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK182661', '发行渠道规划管理', '[]', 'SKILL', NULL, '["JC-UHKMRA39E"]', 'LLM_GEN', 'SK182534', 3, 2, NULL),
  ('SK182662', '经销商政策制定', '[]', 'SKILL', NULL, '["JC-UHKMRA39E"]', 'LLM_GEN', 'SK182534', 3, 2, NULL),
  ('SK182663', '铺货与上架谈判', '[]', 'SKILL', NULL, '["JC-UHKMRA39E"]', 'LLM_GEN', 'SK182534', 3, 2, NULL),
  ('SK182664', '退货率与库存周转管控', '[]', 'SKILL', NULL, '["JC-UHKMRA39E"]', 'LLM_GEN', 'SK182534', 3, 2, NULL),
  ('SK182665', '订货会与书展组织', '[]', 'SKILL', NULL, '["JC-UHKMRA39E"]', 'LLM_GEN', 'SK182534', 3, 2, NULL),
  ('SK182666', '电商与直播渠道开拓', '[]', 'SKILL', NULL, '["JC-UHKMRA39E"]', 'LLM_GEN', 'SK182534', 3, 2, NULL),
  ('SK182667', '发行数据与动销分析', '[]', 'SKILL', NULL, '["JC-UHKMRA39E"]', 'LLM_GEN', 'SK182534', 3, 2, NULL),
  ('SK182668', '区域市场差异策略', '[]', 'SKILL', NULL, '["JC-UHKMRA39E"]', 'LLM_GEN', 'SK182534', 3, 2, NULL),
  ('SK182669', '应收账款与信用管理', '[]', 'SKILL', NULL, '["JC-UHKMRA39E"]', 'LLM_GEN', 'SK182534', 3, 2, NULL),
  ('SK182670', '团队目标与考核', '[]', 'SKILL', NULL, '["JC-UHKMRA39E"]', 'LLM_GEN', 'SK182534', 3, 2, NULL),
  ('SK182671', '重点书营销联动', '[]', 'SKILL', NULL, '["JC-UHKMRA39E"]', 'LLM_GEN', 'SK182534', 3, 2, NULL),
  ('SK182672', '馆配与团购渠道拓展', '[]', 'SKILL', NULL, '["JC-UHKMRA39E"]', 'LLM_GEN', 'SK182534', 3, 2, NULL),
  ('SK182673', '价格与窜货管控', '[]', 'SKILL', NULL, '["JC-UHKMRA39E"]', 'LLM_GEN', 'SK182534', 3, 2, NULL),
  ('SK182674', '年度发行计划编制', '[]', 'SKILL', NULL, '["JC-UHKMRA39E"]', 'LLM_GEN', 'SK182534', 3, 2, NULL),
  ('EXP182675', '有图书发行管理经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明图书发行或渠道管理经验"}', '["JC-UHKMRA39E"]', 'LLM_GEN', 'SK182534', 3, 2, NULL),
  ('SK182676', '书店终端客情维护', '[]', 'SKILL', NULL, '["JC-UHKMRA39E"]', 'LLM_GEN', 'SK182534', 3, 2, NULL),
  ('SK182677', '绝版与再印决策支持', '[]', 'SKILL', NULL, '["JC-UHKMRA39E"]', 'LLM_GEN', 'SK182534', 3, 2, NULL),
  ('SK182678', '物流仓储协调', '[]', 'SKILL', NULL, '["JC-UHKMRA39E"]', 'LLM_GEN', 'SK182534', 3, 2, NULL),
  ('SK182679', '教材教辅征订季作战', '[]', 'SKILL', NULL, '["JC-UHKMRA39E"]', 'LLM_GEN', 'SK182534', 3, 2, NULL),
  ('SK182680', '行业奖项与榜单申报', '[]', 'SKILL', NULL, '["JC-UHKMRA39E"]', 'LLM_GEN', 'SK182534', 3, 2, NULL)
COMMIT;
-- [REVIEW] SK182661 发行渠道规划管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182662 经销商政策制定 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182663 铺货与上架谈判 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182664 退货率与库存周转管控 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182665 订货会与书展组织 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182666 电商与直播渠道开拓 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182667 发行数据与动销分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182668 区域市场差异策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182669 应收账款与信用管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182670 团队目标与考核 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182671 重点书营销联动 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182672 馆配与团购渠道拓展 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182673 价格与窜货管控 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182674 年度发行计划编制 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP182675 有图书发行管理经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182676 书店终端客情维护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182677 绝版与再印决策支持 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182678 物流仓储协调 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182679 教材教辅征订季作战 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182680 行业奖项与榜单申报 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-073 新闻·出版 × 职位 发行岗（职位码: JC-5KMWTG8PH）| 2026-11-29 | 编码区间 SK182681~SK182700 | 来源清单 [994000016] 出版管理条例 | 国务院 | https://www.gov.cn/ [994000017] 新闻记者证管理办法 | 国家新闻出版署 | https://www.nppa.gov.cn/ | 覆盖: 20条(新20+复用0) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK182681', '经销商日常对接', '[]', 'SKILL', NULL, '["JC-5KMWTG8PH"]', 'LLM_GEN', 'SK182534', 3, 2, NULL),
  ('SK182682', '订单处理与发货跟进', '[]', 'SKILL', NULL, '["JC-5KMWTG8PH"]', 'LLM_GEN', 'SK182534', 3, 2, NULL),
  ('SK182683', '铺货上架执行', '[]', 'SKILL', NULL, '["JC-5KMWTG8PH"]', 'LLM_GEN', 'SK182534', 3, 2, NULL),
  ('SK182684', '库存盘点与调拨', '[]', 'SKILL', NULL, '["JC-5KMWTG8PH"]', 'LLM_GEN', 'SK182534', 3, 2, NULL),
  ('SK182685', '退货核对与处理', '[]', 'SKILL', NULL, '["JC-5KMWTG8PH"]', 'LLM_GEN', 'SK182534', 3, 2, NULL),
  ('SK182686', '动销数据统计上报', '[]', 'SKILL', NULL, '["JC-5KMWTG8PH"]', 'LLM_GEN', 'SK182534', 3, 2, NULL),
  ('SK182687', '终端书店巡访', '[]', 'SKILL', NULL, '["JC-5KMWTG8PH"]', 'LLM_GEN', 'SK182534', 3, 2, NULL),
  ('SK182688', '陈列与堆头协调', '[]', 'SKILL', NULL, '["JC-5KMWTG8PH"]', 'LLM_GEN', 'SK182534', 3, 2, NULL),
  ('SK182689', '销售对账与开票', '[]', 'SKILL', NULL, '["JC-5KMWTG8PH"]', 'LLM_GEN', 'SK182534', 3, 2, NULL),
  ('SK182690', '新书上市铺市方案执行', '[]', 'SKILL', NULL, '["JC-5KMWTG8PH"]', 'LLM_GEN', 'SK182534', 3, 2, NULL),
  ('SK182691', '区域促销活动执行', '[]', 'SKILL', NULL, '["JC-5KMWTG8PH"]', 'LLM_GEN', 'SK182534', 3, 2, NULL),
  ('SK182692', '物流异常跟踪处理', '[]', 'SKILL', NULL, '["JC-5KMWTG8PH"]', 'LLM_GEN', 'SK182534', 3, 2, NULL),
  ('SK182693', '客户回款催收跟进', '[]', 'SKILL', NULL, '["JC-5KMWTG8PH"]', 'LLM_GEN', 'SK182534', 3, 2, NULL),
  ('SK182694', '竞品动销情报收集', '[]', 'SKILL', NULL, '["JC-5KMWTG8PH"]', 'LLM_GEN', 'SK182534', 3, 2, NULL),
  ('EXP182695', '有发行或渠道经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明图书发行或快消渠道经验"}', '["JC-5KMWTG8PH"]', 'LLM_GEN', 'SK182534', 3, 2, NULL),
  ('SK182696', '样书与赠品管理', '[]', 'SKILL', NULL, '["JC-5KMWTG8PH"]', 'LLM_GEN', 'SK182534', 3, 2, NULL),
  ('SK182697', '仓储单据规范流转', '[]', 'SKILL', NULL, '["JC-5KMWTG8PH"]', 'LLM_GEN', 'SK182534', 3, 2, NULL),
  ('SK182698', '订货会现场支持', '[]', 'SKILL', NULL, '["JC-5KMWTG8PH"]', 'LLM_GEN', 'SK182534', 3, 2, NULL),
  ('SK182699', '客户档案维护更新', '[]', 'SKILL', NULL, '["JC-5KMWTG8PH"]', 'LLM_GEN', 'SK182534', 3, 2, NULL),
  ('SK182700', '月度销售报表编制', '[]', 'SKILL', NULL, '["JC-5KMWTG8PH"]', 'LLM_GEN', 'SK182534', 3, 2, NULL)
COMMIT;
-- [REVIEW] SK182681 经销商日常对接 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182682 订单处理与发货跟进 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182683 铺货上架执行 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182684 库存盘点与调拨 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182685 退货核对与处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182686 动销数据统计上报 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182687 终端书店巡访 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182688 陈列与堆头协调 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182689 销售对账与开票 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182690 新书上市铺市方案执行 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182691 区域促销活动执行 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182692 物流异常跟踪处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182693 客户回款催收跟进 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182694 竞品动销情报收集 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP182695 有发行或渠道经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182696 样书与赠品管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182697 仓储单据规范流转 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182698 订货会现场支持 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182699 客户档案维护更新 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182700 月度销售报表编制 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-073 新闻·出版 × 职位 版权商务助理（职位码: JC-1IV8XIM3H8）| 2026-11-29 | 编码区间 SK182701~SK182720 | 来源清单 [994000016] 出版管理条例 | 国务院 | https://www.gov.cn/ [994000017] 新闻记者证管理办法 | 国家新闻出版署 | https://www.nppa.gov.cn/ | 覆盖: 20条(新20+复用0) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK182701', '版权书目信息整理', '[]', 'SKILL', NULL, '["JC-1IV8XIM3H8"]', 'LLM_GEN', 'SK182534', 3, 2, NULL),
  ('SK182702', '版权引进洽谈跟进', '[]', 'SKILL', NULL, '["JC-1IV8XIM3H8"]', 'LLM_GEN', 'SK182534', 3, 2, NULL),
  ('SK182703', '授权合同流程协助', '[]', 'SKILL', NULL, '["JC-1IV8XIM3H8"]', 'LLM_GEN', 'SK182534', 3, 2, NULL),
  ('SK182704', '版税结算核对', '[]', 'SKILL', NULL, '["JC-1IV8XIM3H8"]', 'LLM_GEN', 'SK182534', 3, 2, NULL),
  ('SK182705', '样书寄送与签收跟踪', '[]', 'SKILL', NULL, '["JC-1IV8XIM3H8"]', 'LLM_GEN', 'SK182534', 3, 2, NULL),
  ('SK182706', '外方邮件沟通翻译', '[]', 'SKILL', NULL, '["JC-1IV8XIM3H8"]', 'LLM_GEN', 'SK182534', 3, 2, NULL),
  ('SK182707', '书展版权谈判支持', '[]', 'SKILL', NULL, '["JC-1IV8XIM3H8"]', 'LLM_GEN', 'SK182534', 3, 2, NULL),
  ('SK182708', '输出书目推荐材料制作', '[]', 'SKILL', NULL, '["JC-1IV8XIM3H8"]', 'LLM_GEN', 'SK182534', 3, 2, NULL),
  ('SK182709', '版权到期预警台账', '[]', 'SKILL', NULL, '["JC-1IV8XIM3H8"]', 'LLM_GEN', 'SK182534', 3, 2, NULL),
  ('SK182710', '衍生授权(影视有声)跟进', '[]', 'SKILL', NULL, '["JC-1IV8XIM3H8"]', 'LLM_GEN', 'SK182534', 3, 2, NULL),
  ('SK182711', '合同档案管理', '[]', 'SKILL', NULL, '["JC-1IV8XIM3H8"]', 'LLM_GEN', 'SK182534', 3, 2, NULL),
  ('SK182712', '市场销量数据收集', '[]', 'SKILL', NULL, '["JC-1IV8XIM3H8"]', 'LLM_GEN', 'SK182534', 3, 2, NULL),
  ('SK182713', '选题引进可行性初筛', '[]', 'SKILL', NULL, '["JC-1IV8XIM3H8"]', 'LLM_GEN', 'SK182534', 3, 2, NULL),
  ('SK182714', '代理公司与外社联络', '[]', 'SKILL', NULL, '["JC-1IV8XIM3H8"]', 'LLM_GEN', 'SK182534', 3, 2, NULL),
  ('EXP182715', '有版权助理经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明版权助理或国际部经验"}', '["JC-1IV8XIM3H8"]', 'LLM_GEN', 'SK182534', 3, 2, NULL),
  ('SK182716', '英语合同关键条款识别', '[]', 'SKILL', NULL, '["JC-1IV8XIM3H8"]', 'LLM_GEN', 'SK182534', 3, 2, NULL),
  ('SK182717', '国际书展参展执行', '[]', 'SKILL', NULL, '["JC-1IV8XIM3H8"]', 'LLM_GEN', 'SK182534', 3, 2, NULL),
  ('SK182718', '盗版监测线索上报', '[]', 'SKILL', NULL, '["JC-1IV8XIM3H8"]', 'LLM_GEN', 'SK182534', 3, 2, NULL),
  ('TOL182719', '开卷等数据工具查询', '[]', 'TOOL', NULL, '["JC-1IV8XIM3H8"]', 'LLM_GEN', 'SK182534', 3, 2, NULL),
  ('SK182720', '版权页与CIP信息核对', '[]', 'SKILL', NULL, '["JC-1IV8XIM3H8"]', 'LLM_GEN', 'SK182534', 3, 2, NULL)
COMMIT;
-- [REVIEW] SK182701 版权书目信息整理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182702 版权引进洽谈跟进 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182703 授权合同流程协助 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182704 版税结算核对 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182705 样书寄送与签收跟踪 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182706 外方邮件沟通翻译 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182707 书展版权谈判支持 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182708 输出书目推荐材料制作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182709 版权到期预警台账 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182710 衍生授权(影视有声)跟进 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182711 合同档案管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182712 市场销量数据收集 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182713 选题引进可行性初筛 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182714 代理公司与外社联络 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP182715 有版权助理经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182716 英语合同关键条款识别 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182717 国际书展参展执行 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182718 盗版监测线索上报 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL182719 开卷等数据工具查询 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182720 版权页与CIP信息核对 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-073 新闻·出版 × 职位 排版设计师（职位码: JC-1KDXLGRKC7）| 2026-11-29 | 编码区间 SK182721~SK182740 | 来源清单 [994000016] 出版管理条例 | 国务院 | https://www.gov.cn/ [994000017] 新闻记者证管理办法 | 国家新闻出版署 | https://www.nppa.gov.cn/ | 覆盖: 20条(新20+复用0) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK182721', '版式设计规范制定', '[]', 'SKILL', NULL, '["JC-1KDXLGRKC7"]', 'LLM_GEN', 'SK182534', 3, 2, NULL),
  ('SK182722', '正文排版与页码编制', '[]', 'SKILL', NULL, '["JC-1KDXLGRKC7"]', 'LLM_GEN', 'SK182534', 3, 2, NULL),
  ('SK182723', '封面与装帧设计', '[]', 'SKILL', NULL, '["JC-1KDXLGRKC7"]', 'LLM_GEN', 'SK182534', 3, 2, NULL),
  ('SK182724', '开本与印张测算', '[]', 'SKILL', NULL, '["JC-1KDXLGRKC7"]', 'LLM_GEN', 'SK182534', 3, 2, NULL),
  ('SK182725', '图表公式排版', '[]', 'SKILL', NULL, '["JC-1KDXLGRKC7"]', 'LLM_GEN', 'SK182534', 3, 2, NULL),
  ('SK182726', '目录与书眉页脚处理', '[]', 'SKILL', NULL, '["JC-1KDXLGRKC7"]', 'LLM_GEN', 'SK182534', 3, 2, NULL),
  ('SK182727', '字体字号层级设计', '[]', 'SKILL', NULL, '["JC-1KDXLGRKC7"]', 'LLM_GEN', 'SK182534', 3, 2, NULL),
  ('SK182728', '色彩与印刷适性把关', '[]', 'SKILL', NULL, '["JC-1KDXLGRKC7"]', 'LLM_GEN', 'SK182534', 3, 2, NULL),
  ('SK182729', '印前文件检查', '[]', 'SKILL', NULL, '["JC-1KDXLGRKC7"]', 'LLM_GEN', 'SK182534', 3, 2, NULL),
  ('SK182730', '拼大版与出血设置', '[]', 'SKILL', NULL, '["JC-1KDXLGRKC7"]', 'LLM_GEN', 'SK182534', 3, 2, NULL),
  ('SK182731', '校样标注与往返修改', '[]', 'SKILL', NULL, '["JC-1KDXLGRKC7"]', 'LLM_GEN', 'SK182534', 3, 2, NULL),
  ('SK182732', '成书效果盯样', '[]', 'SKILL', NULL, '["JC-1KDXLGRKC7"]', 'LLM_GEN', 'SK182534', 3, 2, NULL),
  ('TOL182733', '排版软件熟练运用', '[]', 'TOOL', NULL, '["JC-1KDXLGRKC7"]', 'LLM_GEN', 'SK182534', 3, 2, NULL),
  ('SK182734', '多书同时排期管理', '[]', 'SKILL', NULL, '["JC-1KDXLGRKC7"]', 'LLM_GEN', 'SK182534', 3, 2, NULL),
  ('EXP182735', '有书刊排版经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明图书期刊排版经验"}', '["JC-1KDXLGRKC7"]', 'LLM_GEN', 'SK182534', 3, 2, NULL),
  ('SK182736', '教材版式国标遵循', '[]', 'SKILL', NULL, '["JC-1KDXLGRKC7"]', 'LLM_GEN', 'SK182534', 3, 2, NULL),
  ('SK182737', '纸质与电子书双版本输出', '[]', 'SKILL', NULL, '["JC-1KDXLGRKC7"]', 'LLM_GEN', 'SK182534', 3, 2, NULL),
  ('SK182738', '纸张克重与装订工艺建议', '[]', 'SKILL', NULL, '["JC-1KDXLGRKC7"]', 'LLM_GEN', 'SK182534', 3, 2, NULL),
  ('SK182739', '源文件归档与版本管理', '[]', 'SKILL', NULL, '["JC-1KDXLGRKC7"]', 'LLM_GEN', 'SK182534', 3, 2, NULL),
  ('SK182740', '封面打样与专色核对', '[]', 'SKILL', NULL, '["JC-1KDXLGRKC7"]', 'LLM_GEN', 'SK182534', 3, 2, NULL)
COMMIT;
-- [REVIEW] SK182721 版式设计规范制定 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182722 正文排版与页码编制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182723 封面与装帧设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182724 开本与印张测算 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182725 图表公式排版 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182726 目录与书眉页脚处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182727 字体字号层级设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182728 色彩与印刷适性把关 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182729 印前文件检查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182730 拼大版与出血设置 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182731 校样标注与往返修改 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182732 成书效果盯样 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL182733 排版软件熟练运用 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182734 多书同时排期管理 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP182735 有书刊排版经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182736 教材版式国标遵循 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182737 纸质与电子书双版本输出 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182738 纸张克重与装订工艺建议 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182739 源文件归档与版本管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182740 封面打样与专色核对 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-073 新闻·出版 × 职位 图书点读策划师（职位码: JC-PX1E0R1SU）| 2026-11-29 | 编码区间 SK182741~SK182760 | 来源清单 [994000016] 出版管理条例 | 国务院 | https://www.gov.cn/ [994000017] 新闻记者证管理办法 | 国家新闻出版署 | https://www.nppa.gov.cn/ | 覆盖: 20条(新20+复用0) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK182741', '点读内容策划', '[]', 'SKILL', NULL, '["JC-PX1E0R1SU"]', 'LLM_GEN', 'SK182534', 3, 2, NULL),
  ('SK182742', '音频脚本撰写', '[]', 'SKILL', NULL, '["JC-PX1E0R1SU"]', 'LLM_GEN', 'SK182534', 3, 2, NULL),
  ('SK182743', '配音演员挑选与试音', '[]', 'SKILL', NULL, '["JC-PX1E0R1SU"]', 'LLM_GEN', 'SK182534', 3, 2, NULL),
  ('SK182744', '录音与后期音质把控', '[]', 'SKILL', NULL, '["JC-PX1E0R1SU"]', 'LLM_GEN', 'SK182534', 3, 2, NULL),
  ('SK182745', '点读贴标定坐标核对', '[]', 'SKILL', NULL, '["JC-PX1E0R1SU"]', 'LLM_GEN', 'SK182534', 3, 2, NULL),
  ('SK182746', '点读笔机型适配调试', '[]', 'SKILL', NULL, '["JC-PX1E0R1SU"]', 'LLM_GEN', 'SK182534', 3, 2, NULL),
  ('SK182747', '多语言音频版本管理', '[]', 'SKILL', NULL, '["JC-PX1E0R1SU"]', 'LLM_GEN', 'SK182534', 3, 2, NULL),
  ('SK182748', '音效与背景音设计', '[]', 'SKILL', NULL, '["JC-PX1E0R1SU"]', 'LLM_GEN', 'SK182534', 3, 2, NULL),
  ('SK182749', '童书互动玩法设计', '[]', 'SKILL', NULL, '["JC-PX1E0R1SU"]', 'LLM_GEN', 'SK182534', 3, 2, NULL),
  ('SK182750', '样笔全册测试验收', '[]', 'SKILL', NULL, '["JC-PX1E0R1SU"]', 'LLM_GEN', 'SK182534', 3, 2, NULL),
  ('SK182751', '用户反馈问题定位修复', '[]', 'SKILL', NULL, '["JC-PX1E0R1SU"]', 'LLM_GEN', 'SK182534', 3, 2, NULL),
  ('SK182752', '内容适龄性审核', '[]', 'SKILL', NULL, '["JC-PX1E0R1SU"]', 'LLM_GEN', 'SK182534', 3, 2, NULL),
  ('SK182753', '音频版权与授权确认', '[]', 'SKILL', NULL, '["JC-PX1E0R1SU"]', 'LLM_GEN', 'SK182534', 3, 2, NULL),
  ('SK182754', '配套APP资源同步', '[]', 'SKILL', NULL, '["JC-PX1E0R1SU"]', 'LLM_GEN', 'SK182534', 3, 2, NULL),
  ('EXP182755', '有点读产品经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明点读笔或童书音频策划经验"}', '["JC-PX1E0R1SU"]', 'LLM_GEN', 'SK182534', 3, 2, NULL),
  ('SK182756', '录音棚排期与成本控制', '[]', 'SKILL', NULL, '["JC-PX1E0R1SU"]', 'LLM_GEN', 'SK182534', 3, 2, NULL),
  ('SK182757', '儿童语音语速适配调整', '[]', 'SKILL', NULL, '["JC-PX1E0R1SU"]', 'LLM_GEN', 'SK182534', 3, 2, NULL),
  ('SK182758', '批量音频命名与交付规范', '[]', 'SKILL', NULL, '["JC-PX1E0R1SU"]', 'LLM_GEN', 'SK182534', 3, 2, NULL),
  ('SK182759', '更新包与固件升级配合', '[]', 'SKILL', NULL, '["JC-PX1E0R1SU"]', 'LLM_GEN', 'SK182534', 3, 2, NULL),
  ('SK182760', '售后常见问题手册编写', '[]', 'SKILL', NULL, '["JC-PX1E0R1SU"]', 'LLM_GEN', 'SK182534', 3, 2, NULL)
COMMIT;
-- [REVIEW] SK182741 点读内容策划 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182742 音频脚本撰写 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182743 配音演员挑选与试音 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182744 录音与后期音质把控 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182745 点读贴标定坐标核对 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182746 点读笔机型适配调试 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182747 多语言音频版本管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182748 音效与背景音设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182749 童书互动玩法设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182750 样笔全册测试验收 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182751 用户反馈问题定位修复 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182752 内容适龄性审核 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182753 音频版权与授权确认 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182754 配套APP资源同步 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP182755 有点读产品经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182756 录音棚排期与成本控制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182757 儿童语音语速适配调整 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182758 批量音频命名与交付规范 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182759 更新包与固件升级配合 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182760 售后常见问题手册编写 | LLM_GEN 待人工补充来源
-- kb_skill 技能词表批量数据，由词表构建 Agent 追加

SET NAMES utf8mb4;

-- 编码口径: 数值段，行前缀按 skill_kind（SKILL=SK TOOL=TOL METHOD=MED EXPERIENCE=EXP）；旧码数值=新码数值

-- =============================================================

-- 行业 BOSS-073 新闻·出版 技能树 | 2026-11-29 | N8 按职位驱动抽取

-- 结构：行业根(1) × 职位域(2) × 技能(3)；概念全局去重，主索引/前文件命中即复用链接

-- job_families_json=04职位码数组 | 号段 SK180001~SK210000

-- =============================================================

-- BATCH: 行业 BOSS-073 新闻·出版 × 职位 行业根与职位域初始化（职位码: 全部）| 2026-11-29 | 编码区间 SK182531~SK182534 | 来源清单 | 覆盖: 4个(根+域) | 缺口: 无

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES


  ('SK182532', '新闻采编技能域', '[]', 'SKILL', NULL, '["JC-18BI7DLOCN", "JC-1KRVD9FO1T", "JC-1AKHHLPVN3"]', 'LLM_GEN', 'SK182531', 2, 2, NULL),
  ('SK182533', '期刊与学术出版技能域', '[]', 'SKILL', NULL, '["JC-1L9TCF8AYG", "JC-2N4Y5GZBR6", "JC-1IC95L24WX"]', 'LLM_GEN', 'SK182531', 2, 2, NULL),


COMMIT;
-- [REVIEW] SK182531 新闻出版行业技能域 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182532 新闻采编技能域 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182533 期刊与学术出版技能域 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182534 图书出版与发行技能域 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-073 新闻·出版 × 职位 全媒体编辑（职位码: JC-18BI7DLOCN）| 2026-11-29 | 编码区间 EXP182535~SK182539 | 来源清单 [994000016] 出版管理条例 | 国务院 | https://www.gov.cn/ [994000017] 新闻记者证管理办法 | 国家新闻出版署 | https://www.nppa.gov.cn/ | 覆盖: 23条(新5+复用18) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK182536', '新闻时效抢发安排', '[]', 'SKILL', NULL, '["JC-18BI7DLOCN"]', 'LLM_GEN', 'SK182532', 3, 2, NULL),

  ('SK182537', '消息源多渠道交叉验证', '[]', 'SKILL', NULL, '["JC-18BI7DLOCN"]', 'LLM_GEN', 'SK182532', 3, 2, NULL),


  ('SK182539', '读者画像与栏目数据复盘', '[]', 'SKILL', NULL, '["JC-18BI7DLOCN"]', 'LLM_GEN', 'SK182532', 3, 2, NULL)
COMMIT;


-- [REVIEW] SK182536 新闻时效抢发安排 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182537 消息源多渠道交叉验证 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182538 纠错更正与撤稿流程 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182539 读者画像与栏目数据复盘 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-073 新闻·出版 × 职位 原创汽车编辑（职位码: JC-1KRVD9FO1T）| 2026-11-29 | 编码区间 SK182540~SK182552 | 来源清单 [994000016] 出版管理条例 | 国务院 | https://www.gov.cn/ [994000017] 新闻记者证管理办法 | 国家新闻出版署 | https://www.nppa.gov.cn/ | 覆盖: 20条(新13+复用7) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK182540', '车型解析文章撰写', '[]', 'SKILL', NULL, '["JC-1KRVD9FO1T"]', 'LLM_GEN', 'SK182532', 3, 2, NULL),

  ('SK182541', '新车首发报道策划', '[]', 'SKILL', NULL, '["JC-1KRVD9FO1T"]', 'LLM_GEN', 'SK182532', 3, 2, NULL),

  ('SK182542', '车展现场报道执行', '[]', 'SKILL', NULL, '["JC-1KRVD9FO1T"]', 'LLM_GEN', 'SK182532', 3, 2, NULL),

  ('SK182543', '试驾报告撰写', '[]', 'SKILL', NULL, '["JC-1KRVD9FO1T"]', 'LLM_GEN', 'SK182532', 3, 2, NULL),


  ('SK182545', '长测栏目运营', '[]', 'SKILL', NULL, '["JC-1KRVD9FO1T"]', 'LLM_GEN', 'SK182532', 3, 2, NULL),
  ('SK182546', '车型竞品对比内容', '[]', 'SKILL', NULL, '["JC-1KRVD9FO1T"]', 'LLM_GEN', 'SK182532', 3, 2, NULL),


  ('EXP182548', '有汽车媒体经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明汽车媒体或垂直编辑经验"}', '["JC-1KRVD9FO1T"]', 'LLM_GEN', 'SK182532', 3, 2, NULL),
  ('SK182549', '厂商公关稿识别改写', '[]', 'SKILL', NULL, '["JC-1KRVD9FO1T"]', 'LLM_GEN', 'SK182532', 3, 2, NULL),


  ('SK182551', '读者购车咨询回复', '[]', 'SKILL', NULL, '["JC-1KRVD9FO1T"]', 'LLM_GEN', 'SK182532', 3, 2, NULL),
  ('SK182552', '二手车行情内容跟进', '[]', 'SKILL', NULL, '["JC-1KRVD9FO1T"]', 'LLM_GEN', 'SK182532', 3, 2, NULL)


-- [REVIEW] SK182540 车型解析文章撰写 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182541 新车首发报道策划 | LLM_GEN 待人工补充来源


-- [REVIEW] SK182543 试驾报告撰写 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182544 参数配置表核对 | LLM_GEN 待人工补充来源


-- [REVIEW] SK182546 车型竞品对比内容 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182547 技术原理解读能力 | LLM_GEN 待人工补充来源


-- [REVIEW] SK182549 厂商公关稿识别改写 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182550 续航油耗测试方法设计 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182551 读者购车咨询回复 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182552 二手车行情内容跟进 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-073 新闻·出版 × 职位 汽车节目专业编辑（职位码: JC-1AKHHLPVN3）| 2026-11-29 | 编码区间 SK182553~SK182569 | 来源清单 [994000016] 出版管理条例 | 国务院 | https://www.gov.cn/ [994000017] 新闻记者证管理办法 | 国家新闻出版署 | https://www.nppa.gov.cn/ | 覆盖: 20条(新17+复用3) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK182553', '节目选题策划', '[]', 'SKILL', NULL, '["JC-1AKHHLPVN3"]', 'LLM_GEN', 'SK182532', 3, 2, NULL),

  ('SK182554', '节目脚本撰写', '[]', 'SKILL', NULL, '["JC-1AKHHLPVN3"]', 'LLM_GEN', 'SK182532', 3, 2, NULL),

  ('SK182555', '嘉宾与车手联络', '[]', 'SKILL', NULL, '["JC-1AKHHLPVN3"]', 'LLM_GEN', 'SK182532', 3, 2, NULL),

  ('SK182556', '外景拍摄执行配合', '[]', 'SKILL', NULL, '["JC-1AKHHLPVN3"]', 'LLM_GEN', 'SK182532', 3, 2, NULL),

  ('SK182557', '节目分镜设计', '[]', 'SKILL', NULL, '["JC-1AKHHLPVN3"]', 'LLM_GEN', 'SK182532', 3, 2, NULL),

  ('SK182558', '解说词撰写', '[]', 'SKILL', NULL, '["JC-1AKHHLPVN3"]', 'LLM_GEN', 'SK182532', 3, 2, NULL),

  ('SK182559', '赛事与新车热点跟进', '[]', 'SKILL', NULL, '["JC-1AKHHLPVN3"]', 'LLM_GEN', 'SK182532', 3, 2, NULL),

  ('SK182560', '栏目录制排期协调', '[]', 'SKILL', NULL, '["JC-1AKHHLPVN3"]', 'LLM_GEN', 'SK182532', 3, 2, NULL),

  ('SK182561', '短视频切片规划', '[]', 'SKILL', NULL, '["JC-1AKHHLPVN3"]', 'LLM_GEN', 'SK182532', 3, 2, NULL),

  ('SK182562', '字幕专业术语校对', '[]', 'SKILL', NULL, '["JC-1AKHHLPVN3"]', 'LLM_GEN', 'SK182532', 3, 2, NULL),

  ('SK182563', '厂商资料核实引用', '[]', 'SKILL', NULL, '["JC-1AKHHLPVN3"]', 'LLM_GEN', 'SK182532', 3, 2, NULL),
  ('EXP182564', '有汽车节目经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明汽车节目或视频栏目经验"}', '["JC-1AKHHLPVN3"]', 'LLM_GEN', 'SK182532', 3, 2, NULL),


  ('SK182566', '演播室与外景机位规划', '[]', 'SKILL', NULL, '["JC-1AKHHLPVN3"]', 'LLM_GEN', 'SK182532', 3, 2, NULL),
  ('SK182567', '节目数据复盘优化', '[]', 'SKILL', NULL, '["JC-1AKHHLPVN3"]', 'LLM_GEN', 'SK182532', 3, 2, NULL),


  ('SK182569', '观众互动话题设计', '[]', 'SKILL', NULL, '["JC-1AKHHLPVN3"]', 'LLM_GEN', 'SK182532', 3, 2, NULL)
COMMIT;


-- [REVIEW] SK182554 节目脚本撰写 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182555 嘉宾与车手联络 | LLM_GEN 待人工补充来源


-- [REVIEW] SK182557 节目分镜设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182558 解说词撰写 | LLM_GEN 待人工补充来源


-- [REVIEW] SK182560 栏目录制排期协调 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182561 短视频切片规划 | LLM_GEN 待人工补充来源


-- [REVIEW] SK182563 厂商资料核实引用 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP182564 有汽车节目经验 | LLM_GEN 待人工补充来源


-- [REVIEW] SK182566 演播室与外景机位规划 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182567 节目数据复盘优化 | LLM_GEN 待人工补充来源


-- [REVIEW] SK182569 观众互动话题设计 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-073 新闻·出版 × 职位 宣传策划专员(综合新闻宣传)（职位码: JC-2OUGPF11BR）| 2026-11-29 | 编码区间 SK182570~SK182585 | 来源清单 [994000016] 出版管理条例 | 国务院 | https://www.gov.cn/ [994000017] 新闻记者证管理办法 | 国家新闻出版署 | https://www.nppa.gov.cn/ | 覆盖: 20条(新16+复用4) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK182570', '新闻通稿撰写', '[]', 'SKILL', NULL, '["JC-2OUGPF11BR"]', 'LLM_GEN', 'SK182532', 3, 2, NULL),

  ('SK182571', '宣传方案策划', '[]', 'SKILL', NULL, '["JC-2OUGPF11BR"]', 'LLM_GEN', 'SK182532', 3, 2, NULL),

  ('SK182572', '企业公众号运营', '[]', 'SKILL', NULL, '["JC-2OUGPF11BR"]', 'LLM_GEN', 'SK182532', 3, 2, NULL),

  ('SK182573', '内刊与简报编辑', '[]', 'SKILL', NULL, '["JC-2OUGPF11BR"]', 'LLM_GEN', 'SK182532', 3, 2, NULL),

  ('SK182574', '先进典型采访报道', '[]', 'SKILL', NULL, '["JC-2OUGPF11BR"]', 'LLM_GEN', 'SK182532', 3, 2, NULL),

  ('SK182575', '图片新闻拍摄组织', '[]', 'SKILL', NULL, '["JC-2OUGPF11BR"]', 'LLM_GEN', 'SK182532', 3, 2, NULL),

  ('SK182576', '宣传口径审核', '[]', 'SKILL', NULL, '["JC-2OUGPF11BR"]', 'LLM_GEN', 'SK182532', 3, 2, NULL),

  ('SK182577', '重大节点宣传排期', '[]', 'SKILL', NULL, '["JC-2OUGPF11BR"]', 'LLM_GEN', 'SK182532', 3, 2, NULL),

  ('SK182578', '上级单位信息报送', '[]', 'SKILL', NULL, '["JC-2OUGPF11BR"]', 'LLM_GEN', 'SK182532', 3, 2, NULL),

  ('SK182579', '宣传栏与展板更新', '[]', 'SKILL', NULL, '["JC-2OUGPF11BR"]', 'LLM_GEN', 'SK182532', 3, 2, NULL),

  ('EXP182580', '有新闻宣传经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明企业或单位新闻宣传经验"}', '["JC-2OUGPF11BR"]', 'LLM_GEN', 'SK182532', 3, 2, NULL),

  ('SK182581', '微视频与H5宣传制作', '[]', 'SKILL', NULL, '["JC-2OUGPF11BR"]', 'LLM_GEN', 'SK182532', 3, 2, NULL),

  ('SK182582', '媒体对接与投稿跟进', '[]', 'SKILL', NULL, '["JC-2OUGPF11BR"]', 'LLM_GEN', 'SK182532', 3, 2, NULL),

  ('SK182583', '宣讲活动组织执行', '[]', 'SKILL', NULL, '["JC-2OUGPF11BR"]', 'LLM_GEN', 'SK182532', 3, 2, NULL),

  ('SK182584', '保密审查与敏感信息把关', '[]', 'SKILL', NULL, '["JC-2OUGPF11BR"]', 'LLM_GEN', 'SK182532', 3, 2, NULL),

  ('SK182585', '宣传台账与归档', '[]', 'SKILL', NULL, '["JC-2OUGPF11BR"]', 'LLM_GEN', 'SK182532', 3, 2, NULL)

COMMIT;

-- [REVIEW] SK182570 新闻通稿撰写 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182571 宣传方案策划 | LLM_GEN 待人工补充来源


-- [REVIEW] SK182573 内刊与简报编辑 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182574 先进典型采访报道 | LLM_GEN 待人工补充来源


-- [REVIEW] SK182576 宣传口径审核 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182577 重大节点宣传排期 | LLM_GEN 待人工补充来源


-- [REVIEW] SK182579 宣传栏与展板更新 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP182580 有新闻宣传经验 | LLM_GEN 待人工补充来源


-- [REVIEW] SK182582 媒体对接与投稿跟进 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182583 宣讲活动组织执行 | LLM_GEN 待人工补充来源


-- [REVIEW] SK182585 宣传台账与归档 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-073 新闻·出版 × 职位 矿冶工程杂志编辑（职位码: JC-1L9TCF8AYG）| 2026-11-29 | 编码区间 SK182586~SK182607 | 来源清单 [994000016] 出版管理条例 | 国务院 | https://www.gov.cn/ [994000017] 新闻记者证管理办法 | 国家新闻出版署 | https://www.nppa.gov.cn/ | 覆盖: 22条(新22+复用0) | 缺口: 见树内标注


INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)


  ('SK182586', '学术来稿初审', '[]', 'SKILL', NULL, '["JC-1L9TCF8AYG"]', 'LLM_GEN', 'SK182533', 3, 2, NULL),
  ('SK182587', '同行评议邀约组织', '[]', 'SKILL', NULL, '["JC-1L9TCF8AYG"]', 'LLM_GEN', 'SK182533', 3, 2, NULL),


  ('SK182589', '录用定稿会组织', '[]', 'SKILL', NULL, '["JC-1L9TCF8AYG"]', 'LLM_GEN', 'SK182533', 3, 2, NULL),
  ('SK182590', '学术规范与查重审核', '[]', 'SKILL', NULL, '["JC-1L9TCF8AYG"]', 'LLM_GEN', 'SK182533', 3, 2, NULL),

  ('SK182591', '期刊编校规范执行', '[]', 'SKILL', NULL, '["JC-1L9TCF8AYG"]', 'LLM_GEN', 'SK182533', 3, 2, NULL),

  ('SK182592', '图表公式规范审校', '[]', 'SKILL', NULL, '["JC-1L9TCF8AYG"]', 'LLM_GEN', 'SK182533', 3, 2, NULL),

  ('SK182593', '参考文献格式核查', '[]', 'SKILL', NULL, '["JC-1L9TCF8AYG"]', 'LLM_GEN', 'SK182533', 3, 2, NULL),

  ('SK182594', '中英文摘要审校', '[]', 'SKILL', NULL, '["JC-1L9TCF8AYG"]', 'LLM_GEN', 'SK182533', 3, 2, NULL),

  ('TOL182595', '采编系统操作', '[]', 'TOOL', NULL, '["JC-1L9TCF8AYG"]', 'LLM_GEN', 'SK182533', 3, 2, NULL),

  ('SK182596', '栏目专题策划', '[]', 'SKILL', NULL, '["JC-1L9TCF8AYG"]', 'LLM_GEN', 'SK182533', 3, 2, NULL),

  ('SK182597', '组稿与约稿', '[]', 'SKILL', NULL, '["JC-1L9TCF8AYG"]', 'LLM_GEN', 'SK182533', 3, 2, NULL),

  ('SK182598', '审稿专家库维护', '[]', 'SKILL', NULL, '["JC-1L9TCF8AYG"]', 'LLM_GEN', 'SK182533', 3, 2, NULL),

  ('SK182599', '期刊影响因子跟踪', '[]', 'SKILL', NULL, '["JC-1L9TCF8AYG"]', 'LLM_GEN', 'SK182533', 3, 2, NULL),

  ('SK182600', '出版伦理与不端处理', '[]', 'SKILL', NULL, '["JC-1L9TCF8AYG"]', 'LLM_GEN', 'SK182533', 3, 2, NULL),

  ('SK182601', '编委会议材料准备', '[]', 'SKILL', NULL, '["JC-1L9TCF8AYG"]', 'LLM_GEN', 'SK182533', 3, 2, NULL),

  ('EXP182602', '有学术期刊编辑经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明学术期刊编辑或理工科背景"}', '["JC-1L9TCF8AYG"]', 'LLM_GEN', 'SK182533', 3, 2, NULL),

  ('SK182603', '矿冶行业前沿跟踪', '[]', 'SKILL', NULL, '["JC-1L9TCF8AYG"]', 'LLM_GEN', 'SK182533', 3, 2, NULL),

  ('SK182604', '英文长摘要润色', '[]', 'SKILL', NULL, '["JC-1L9TCF8AYG"]', 'LLM_GEN', 'SK182533', 3, 2, NULL),

  ('SK182605', '优先出版与网络首发流程', '[]', 'SKILL', NULL, '["JC-1L9TCF8AYG"]', 'LLM_GEN', 'SK182533', 3, 2, NULL),

  ('SK182606', '期刊年检与报送材料', '[]', 'SKILL', NULL, '["JC-1L9TCF8AYG"]', 'LLM_GEN', 'SK182533', 3, 2, NULL),

  ('SK182607', '作者学术不端调查配合', '[]', 'SKILL', NULL, '["JC-1L9TCF8AYG"]', 'LLM_GEN', 'SK182533', 3, 2, NULL)

COMMIT;

-- [REVIEW] SK182586 学术来稿初审 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182587 同行评议邀约组织 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182588 退修意见撰写 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182589 录用定稿会组织 | LLM_GEN 待人工补充来源


-- [REVIEW] SK182591 期刊编校规范执行 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182592 图表公式规范审校 | LLM_GEN 待人工补充来源


-- [REVIEW] SK182594 中英文摘要审校 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL182595 采编系统操作 | LLM_GEN 待人工补充来源


-- [REVIEW] SK182597 组稿与约稿 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182598 审稿专家库维护 | LLM_GEN 待人工补充来源


-- [REVIEW] SK182600 出版伦理与不端处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182601 编委会议材料准备 | LLM_GEN 待人工补充来源


-- [REVIEW] SK182603 矿冶行业前沿跟踪 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182604 英文长摘要润色 | LLM_GEN 待人工补充来源


-- [REVIEW] SK182606 期刊年检与报送材料 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182607 作者学术不端调查配合 | LLM_GEN 待人工补充来源


START TRANSACTION;
INSERT INTO kb_skill


VALUES
  ('SK182608', '古籍文献整理校勘', '[]', 'SKILL', NULL, '["JC-2N4Y5GZBR6"]', 'LLM_GEN', 'SK182533', 3, 2, NULL),


  ('SK182610', '版本比对与源流考辨', '[]', 'SKILL', NULL, '["JC-2N4Y5GZBR6"]', 'LLM_GEN', 'SK182533', 3, 2, NULL),
  ('SK182611', '编目与分类著录', '[]', 'SKILL', NULL, '["JC-2N4Y5GZBR6"]', 'LLM_GEN', 'SK182533', 3, 2, NULL),


  ('SK182613', '注释体例统一', '[]', 'SKILL', NULL, '["JC-2N4Y5GZBR6"]', 'LLM_GEN', 'SK182533', 3, 2, NULL),
  ('SK182614', '繁简转换与异体字处理', '[]', 'SKILL', NULL, '["JC-2N4Y5GZBR6"]', 'LLM_GEN', 'SK182533', 3, 2, NULL),


  ('SK182616', '图像扫描与清晰度把关', '[]', 'SKILL', NULL, '["JC-2N4Y5GZBR6"]', 'LLM_GEN', 'SK182533', 3, 2, NULL),
  ('SK182617', '数字化文本校对', '[]', 'SKILL', NULL, '["JC-2N4Y5GZBR6"]', 'LLM_GEN', 'SK182533', 3, 2, NULL),

  ('SK182618', '专题文献汇编策划', '[]', 'SKILL', NULL, '["JC-2N4Y5GZBR6"]', 'LLM_GEN', 'SK182533', 3, 2, NULL),

  ('SK182619', '版权与底本授权确认', '[]', 'SKILL', NULL, '["JC-2N4Y5GZBR6"]', 'LLM_GEN', 'SK182533', 3, 2, NULL),

  ('SK182620', '稿件档案管理', '[]', 'SKILL', NULL, '["JC-2N4Y5GZBR6"]', 'LLM_GEN', 'SK182533', 3, 2, NULL),

  ('EXP182621', '有文献整理经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明文献整理或古文献专业背景"}', '["JC-2N4Y5GZBR6"]', 'LLM_GEN', 'SK182533', 3, 2, NULL),

  ('TOL182622', '工具书与数据库检索', '[]', 'TOOL', NULL, '["JC-2N4Y5GZBR6"]', 'LLM_GEN', 'SK182533', 3, 2, NULL),

  ('SK182623', '甲骨金石等专类文献辨识基础', '[]', 'SKILL', NULL, '["JC-2N4Y5GZBR6"]', 'LLM_GEN', 'SK182533', 3, 2, NULL),

  ('SK182624', '错字漏字质检抽查', '[]', 'SKILL', NULL, '["JC-2N4Y5GZBR6"]', 'LLM_GEN', 'SK182533', 3, 2, NULL),

  ('SK182625', '学术会议论文集编务', '[]', 'SKILL', NULL, '["JC-2N4Y5GZBR6"]', 'LLM_GEN', 'SK182533', 3, 2, NULL),

  ('SK182626', '读者勘误受理与修订', '[]', 'SKILL', NULL, '["JC-2N4Y5GZBR6"]', 'LLM_GEN', 'SK182533', 3, 2, NULL)

COMMIT;

-- [REVIEW] SK182608 古籍文献整理校勘 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182609 标点与释文审校 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182610 版本比对与源流考辨 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182611 编目与分类著录 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182612 索引编制 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182613 注释体例统一 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182614 繁简转换与异体字处理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182615 引文出处核查 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182616 图像扫描与清晰度把关 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182617 数字化文本校对 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182618 专题文献汇编策划 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182619 版权与底本授权确认 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182620 稿件档案管理 | LLM_GEN 待人工补充来源

-- [REVIEW] EXP182621 有文献整理经验 | LLM_GEN 待人工补充来源

-- [REVIEW] TOL182622 工具书与数据库检索 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182623 甲骨金石等专类文献辨识基础 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182624 错字漏字质检抽查 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182625 学术会议论文集编务 | LLM_GEN 待人工补充来源


-- BATCH: 行业 BOSS-073 新闻·出版 × 职位 期刊与会务运营（职位码: JC-1IC95L24WX）| 2026-11-29 | 编码区间 SK182627~SK182645 | 来源清单 [994000016] 出版管理条例 | 国务院 | https://www.gov.cn/ [994000017] 新闻记者证管理办法 | 国家新闻出版署 | https://www.nppa.gov.cn/ | 覆盖: 20条(新19+复用1) | 缺口: 见树内标注
START TRANSACTION;


  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES


  ('SK182628', '学术会议征稿组织', '[]', 'SKILL', NULL, '["JC-1IC95L24WX"]', 'LLM_GEN', 'SK182533', 3, 2, NULL),
  ('SK182629', '会务手册编制', '[]', 'SKILL', NULL, '["JC-1IC95L24WX"]', 'LLM_GEN', 'SK182533', 3, 2, NULL),


  ('SK182631', '报告幻灯收集审核', '[]', 'SKILL', NULL, '["JC-1IC95L24WX"]', 'LLM_GEN', 'SK182533', 3, 2, NULL),
  ('SK182632', '会议论文集编辑', '[]', 'SKILL', NULL, '["JC-1IC95L24WX"]', 'LLM_GEN', 'SK182533', 3, 2, NULL),


  ('SK182634', '线上直播会议执行', '[]', 'SKILL', NULL, '["JC-1IC95L24WX"]', 'LLM_GEN', 'SK182533', 3, 2, NULL),
  ('SK182635', '学术平台内容更新', '[]', 'SKILL', NULL, '["JC-1IC95L24WX"]', 'LLM_GEN', 'SK182533', 3, 2, NULL),


  ('SK182637', '会议赞助洽谈', '[]', 'SKILL', NULL, '["JC-1IC95L24WX"]', 'LLM_GEN', 'SK182533', 3, 2, NULL),
  ('SK182638', '会后纪要与新闻稿', '[]', 'SKILL', NULL, '["JC-1IC95L24WX"]', 'LLM_GEN', 'SK182533', 3, 2, NULL),


  ('EXP182640', '有期刊会务经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明期刊运营或学术会务经验"}', '["JC-1IC95L24WX"]', 'LLM_GEN', 'SK182533', 3, 2, NULL),
  ('SK182641', '卫星会与分会场统筹', '[]', 'SKILL', NULL, '["JC-1IC95L24WX"]', 'LLM_GEN', 'SK182533', 3, 2, NULL),


  ('SK182643', '审稿费与劳务结算', '[]', 'SKILL', NULL, '["JC-1IC95L24WX"]', 'LLM_GEN', 'SK182533', 3, 2, NULL),
  ('SK182644', '会议预算编制执行', '[]', 'SKILL', NULL, '["JC-1IC95L24WX"]', 'LLM_GEN', 'SK182533', 3, 2, NULL),


COMMIT;
-- [REVIEW] SK182627 期刊排期与组稿跟进 | LLM_GEN 待人工补充来源


-- [REVIEW] SK182629 会务手册编制 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182630 会场布置与签到执行 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182631 报告幻灯收集审核 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182632 会议论文集编辑 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182633 会议注册与收费管理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182634 线上直播会议执行 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182635 学术平台内容更新 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182636 会员单位联络维护 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182637 会议赞助洽谈 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182638 会后纪要与新闻稿 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182639 会议影像资料归档 | LLM_GEN 待人工补充来源

-- [REVIEW] EXP182640 有期刊会务经验 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182641 卫星会与分会场统筹 | LLM_GEN 待人工补充来源

-- [REVIEW] TOL182642 投稿系统后台维护 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182643 审稿费与劳务结算 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182644 会议预算编制执行 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182645 参会代表满意度调研 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-073 新闻·出版 × 职位 编辑岗（职位码: JC-PNAS1TNKG）| 2026-11-29 | 编码区间 SK182646~SK182660 | 来源清单 [994000016] 出版管理条例 | 国务院 | https://www.gov.cn/ [994000017] 新闻记者证管理办法 | 国家新闻出版署 | https://www.nppa.gov.cn/ | 覆盖: 20条(新15+复用5) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK182646', '稿件初审与退改', '[]', 'SKILL', NULL, '["JC-PNAS1TNKG"]', 'LLM_GEN', 'SK182533', 3, 2, NULL),

  ('SK182647', '编校质量自查', '[]', 'SKILL', NULL, '["JC-PNAS1TNKG"]', 'LLM_GEN', 'SK182533', 3, 2, NULL),

  ('SK182648', '内容导向与合规审核', '[]', 'SKILL', NULL, '["JC-PNAS1TNKG"]', 'LLM_GEN', 'SK182533', 3, 2, NULL),

  ('SK182649', '作者沟通与改稿指导', '[]', 'SKILL', NULL, '["JC-PNAS1TNKG"]', 'LLM_GEN', 'SK182533', 3, 2, NULL),
  ('SK182650', '标题与版式建议', '[]', 'SKILL', NULL, '["JC-PNAS1TNKG"]', 'LLM_GEN', 'SK182533', 3, 2, NULL),


  ('SK182652', '出版进度跟进', '[]', 'SKILL', NULL, '["JC-PNAS1TNKG"]', 'LLM_GEN', 'SK182533', 3, 2, NULL),
  ('SK182653', '编务档案管理', '[]', 'SKILL', NULL, '["JC-PNAS1TNKG"]', 'LLM_GEN', 'SK182533', 3, 2, NULL),


  ('SK182656', '出版资质与书号流程了解', '[]', 'SKILL', NULL, '["JC-PNAS1TNKG"]', 'LLM_GEN', 'SK182533', 3, 2, NULL),
  ('SK182657', '质量抽检与差错率控制', '[]', 'SKILL', NULL, '["JC-PNAS1TNKG"]', 'LLM_GEN', 'SK182533', 3, 2, NULL),


  ('SK182659', '印前文件核对与下厂盯印', '[]', 'SKILL', NULL, '["JC-PNAS1TNKG"]', 'LLM_GEN', 'SK182533', 3, 2, NULL),
  ('SK182660', '样书登记与寄送', '[]', 'SKILL', NULL, '["JC-PNAS1TNKG"]', 'LLM_GEN', 'SK182533', 3, 2, NULL)


-- [REVIEW] SK182646 稿件初审与退改 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182647 编校质量自查 | LLM_GEN 待人工补充来源


-- [REVIEW] SK182649 作者沟通与改稿指导 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182650 标题与版式建议 | LLM_GEN 待人工补充来源


-- [REVIEW] SK182652 出版进度跟进 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182653 编务档案管理 | LLM_GEN 待人工补充来源


-- [REVIEW] EXP182655 有编辑岗位经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182656 出版资质与书号流程了解 | LLM_GEN 待人工补充来源


-- [REVIEW] SK182658 新媒体端内容改编 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182659 印前文件核对与下厂盯印 | LLM_GEN 待人工补充来源


-- BATCH: 行业 BOSS-073 新闻·出版 × 职位 图书发行总监（职位码: JC-UHKMRA39E）| 2026-11-29 | 编码区间 SK182661~SK182680 | 来源清单 [994000016] 出版管理条例 | 国务院 | https://www.gov.cn/ [994000017] 新闻记者证管理办法 | 国家新闻出版署 | https://www.nppa.gov.cn/ | 覆盖: 20条(新20+复用0) | 缺口: 见树内标注
START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK182661', '发行渠道规划管理', '[]', 'SKILL', NULL, '["JC-UHKMRA39E"]', 'LLM_GEN', 'SK182534', 3, 2, NULL),

  ('SK182662', '经销商政策制定', '[]', 'SKILL', NULL, '["JC-UHKMRA39E"]', 'LLM_GEN', 'SK182534', 3, 2, NULL),

  ('SK182663', '铺货与上架谈判', '[]', 'SKILL', NULL, '["JC-UHKMRA39E"]', 'LLM_GEN', 'SK182534', 3, 2, NULL),

  ('SK182664', '退货率与库存周转管控', '[]', 'SKILL', NULL, '["JC-UHKMRA39E"]', 'LLM_GEN', 'SK182534', 3, 2, NULL),

  ('SK182665', '订货会与书展组织', '[]', 'SKILL', NULL, '["JC-UHKMRA39E"]', 'LLM_GEN', 'SK182534', 3, 2, NULL),

  ('SK182666', '电商与直播渠道开拓', '[]', 'SKILL', NULL, '["JC-UHKMRA39E"]', 'LLM_GEN', 'SK182534', 3, 2, NULL),

  ('SK182667', '发行数据与动销分析', '[]', 'SKILL', NULL, '["JC-UHKMRA39E"]', 'LLM_GEN', 'SK182534', 3, 2, NULL),

  ('SK182668', '区域市场差异策略', '[]', 'SKILL', NULL, '["JC-UHKMRA39E"]', 'LLM_GEN', 'SK182534', 3, 2, NULL),

  ('SK182669', '应收账款与信用管理', '[]', 'SKILL', NULL, '["JC-UHKMRA39E"]', 'LLM_GEN', 'SK182534', 3, 2, NULL),

  ('SK182670', '团队目标与考核', '[]', 'SKILL', NULL, '["JC-UHKMRA39E"]', 'LLM_GEN', 'SK182534', 3, 2, NULL),

  ('SK182671', '重点书营销联动', '[]', 'SKILL', NULL, '["JC-UHKMRA39E"]', 'LLM_GEN', 'SK182534', 3, 2, NULL),

  ('SK182672', '馆配与团购渠道拓展', '[]', 'SKILL', NULL, '["JC-UHKMRA39E"]', 'LLM_GEN', 'SK182534', 3, 2, NULL),

  ('SK182673', '价格与窜货管控', '[]', 'SKILL', NULL, '["JC-UHKMRA39E"]', 'LLM_GEN', 'SK182534', 3, 2, NULL),

  ('SK182674', '年度发行计划编制', '[]', 'SKILL', NULL, '["JC-UHKMRA39E"]', 'LLM_GEN', 'SK182534', 3, 2, NULL),

  ('EXP182675', '有图书发行管理经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明图书发行或渠道管理经验"}', '["JC-UHKMRA39E"]', 'LLM_GEN', 'SK182534', 3, 2, NULL),

  ('SK182676', '书店终端客情维护', '[]', 'SKILL', NULL, '["JC-UHKMRA39E"]', 'LLM_GEN', 'SK182534', 3, 2, NULL),

  ('SK182677', '绝版与再印决策支持', '[]', 'SKILL', NULL, '["JC-UHKMRA39E"]', 'LLM_GEN', 'SK182534', 3, 2, NULL),

  ('SK182678', '物流仓储协调', '[]', 'SKILL', NULL, '["JC-UHKMRA39E"]', 'LLM_GEN', 'SK182534', 3, 2, NULL),

  ('SK182679', '教材教辅征订季作战', '[]', 'SKILL', NULL, '["JC-UHKMRA39E"]', 'LLM_GEN', 'SK182534', 3, 2, NULL),

  ('SK182680', '行业奖项与榜单申报', '[]', 'SKILL', NULL, '["JC-UHKMRA39E"]', 'LLM_GEN', 'SK182534', 3, 2, NULL)

COMMIT;

-- [REVIEW] SK182661 发行渠道规划管理 | LLM_GEN 待人工补充来源


-- [REVIEW] SK182663 铺货与上架谈判 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182664 退货率与库存周转管控 | LLM_GEN 待人工补充来源


-- [REVIEW] SK182666 电商与直播渠道开拓 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182667 发行数据与动销分析 | LLM_GEN 待人工补充来源


-- [REVIEW] SK182669 应收账款与信用管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182670 团队目标与考核 | LLM_GEN 待人工补充来源


-- [REVIEW] SK182672 馆配与团购渠道拓展 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182673 价格与窜货管控 | LLM_GEN 待人工补充来源


-- [REVIEW] EXP182675 有图书发行管理经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182676 书店终端客情维护 | LLM_GEN 待人工补充来源


-- [REVIEW] SK182678 物流仓储协调 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182679 教材教辅征订季作战 | LLM_GEN 待人工补充来源


-- BATCH: 行业 BOSS-073 新闻·出版 × 职位 发行岗（职位码: JC-5KMWTG8PH）| 2026-11-29 | 编码区间 SK182681~SK182700 | 来源清单 [994000016] 出版管理条例 | 国务院 | https://www.gov.cn/ [994000017] 新闻记者证管理办法 | 国家新闻出版署 | https://www.nppa.gov.cn/ | 覆盖: 20条(新20+复用0) | 缺口: 见树内标注
START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK182681', '经销商日常对接', '[]', 'SKILL', NULL, '["JC-5KMWTG8PH"]', 'LLM_GEN', 'SK182534', 3, 2, NULL),

  ('SK182682', '订单处理与发货跟进', '[]', 'SKILL', NULL, '["JC-5KMWTG8PH"]', 'LLM_GEN', 'SK182534', 3, 2, NULL),

  ('SK182683', '铺货上架执行', '[]', 'SKILL', NULL, '["JC-5KMWTG8PH"]', 'LLM_GEN', 'SK182534', 3, 2, NULL),

  ('SK182684', '库存盘点与调拨', '[]', 'SKILL', NULL, '["JC-5KMWTG8PH"]', 'LLM_GEN', 'SK182534', 3, 2, NULL),

  ('SK182685', '退货核对与处理', '[]', 'SKILL', NULL, '["JC-5KMWTG8PH"]', 'LLM_GEN', 'SK182534', 3, 2, NULL),

  ('SK182686', '动销数据统计上报', '[]', 'SKILL', NULL, '["JC-5KMWTG8PH"]', 'LLM_GEN', 'SK182534', 3, 2, NULL),

  ('SK182687', '终端书店巡访', '[]', 'SKILL', NULL, '["JC-5KMWTG8PH"]', 'LLM_GEN', 'SK182534', 3, 2, NULL),

  ('SK182688', '陈列与堆头协调', '[]', 'SKILL', NULL, '["JC-5KMWTG8PH"]', 'LLM_GEN', 'SK182534', 3, 2, NULL),

  ('SK182689', '销售对账与开票', '[]', 'SKILL', NULL, '["JC-5KMWTG8PH"]', 'LLM_GEN', 'SK182534', 3, 2, NULL),

  ('SK182690', '新书上市铺市方案执行', '[]', 'SKILL', NULL, '["JC-5KMWTG8PH"]', 'LLM_GEN', 'SK182534', 3, 2, NULL),

  ('SK182691', '区域促销活动执行', '[]', 'SKILL', NULL, '["JC-5KMWTG8PH"]', 'LLM_GEN', 'SK182534', 3, 2, NULL),

  ('SK182692', '物流异常跟踪处理', '[]', 'SKILL', NULL, '["JC-5KMWTG8PH"]', 'LLM_GEN', 'SK182534', 3, 2, NULL),

  ('SK182693', '客户回款催收跟进', '[]', 'SKILL', NULL, '["JC-5KMWTG8PH"]', 'LLM_GEN', 'SK182534', 3, 2, NULL),

  ('SK182694', '竞品动销情报收集', '[]', 'SKILL', NULL, '["JC-5KMWTG8PH"]', 'LLM_GEN', 'SK182534', 3, 2, NULL),

  ('SK182696', '样书与赠品管理', '[]', 'SKILL', NULL, '["JC-5KMWTG8PH"]', 'LLM_GEN', 'SK182534', 3, 2, NULL),

  ('SK182697', '仓储单据规范流转', '[]', 'SKILL', NULL, '["JC-5KMWTG8PH"]', 'LLM_GEN', 'SK182534', 3, 2, NULL),

  ('SK182698', '订货会现场支持', '[]', 'SKILL', NULL, '["JC-5KMWTG8PH"]', 'LLM_GEN', 'SK182534', 3, 2, NULL),

  ('SK182699', '客户档案维护更新', '[]', 'SKILL', NULL, '["JC-5KMWTG8PH"]', 'LLM_GEN', 'SK182534', 3, 2, NULL),


COMMIT;
-- [REVIEW] SK182681 经销商日常对接 | LLM_GEN 待人工补充来源


-- [REVIEW] SK182683 铺货上架执行 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182684 库存盘点与调拨 | LLM_GEN 待人工补充来源


-- [REVIEW] SK182686 动销数据统计上报 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182687 终端书店巡访 | LLM_GEN 待人工补充来源


-- [REVIEW] SK182689 销售对账与开票 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182690 新书上市铺市方案执行 | LLM_GEN 待人工补充来源


-- [REVIEW] SK182692 物流异常跟踪处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182693 客户回款催收跟进 | LLM_GEN 待人工补充来源


-- [REVIEW] EXP182695 有发行或渠道经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182696 样书与赠品管理 | LLM_GEN 待人工补充来源


-- [REVIEW] SK182698 订货会现场支持 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182699 客户档案维护更新 | LLM_GEN 待人工补充来源


-- BATCH: 行业 BOSS-073 新闻·出版 × 职位 版权商务助理（职位码: JC-1IV8XIM3H8）| 2026-11-29 | 编码区间 SK182701~SK182720 | 来源清单 [994000016] 出版管理条例 | 国务院 | https://www.gov.cn/ [994000017] 新闻记者证管理办法 | 国家新闻出版署 | https://www.nppa.gov.cn/ | 覆盖: 20条(新20+复用0) | 缺口: 见树内标注
START TRANSACTION;


  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES


  ('SK182702', '版权引进洽谈跟进', '[]', 'SKILL', NULL, '["JC-1IV8XIM3H8"]', 'LLM_GEN', 'SK182534', 3, 2, NULL),
  ('SK182703', '授权合同流程协助', '[]', 'SKILL', NULL, '["JC-1IV8XIM3H8"]', 'LLM_GEN', 'SK182534', 3, 2, NULL),

  ('SK182704', '版税结算核对', '[]', 'SKILL', NULL, '["JC-1IV8XIM3H8"]', 'LLM_GEN', 'SK182534', 3, 2, NULL),

  ('SK182705', '样书寄送与签收跟踪', '[]', 'SKILL', NULL, '["JC-1IV8XIM3H8"]', 'LLM_GEN', 'SK182534', 3, 2, NULL),

  ('SK182706', '外方邮件沟通翻译', '[]', 'SKILL', NULL, '["JC-1IV8XIM3H8"]', 'LLM_GEN', 'SK182534', 3, 2, NULL),

  ('SK182707', '书展版权谈判支持', '[]', 'SKILL', NULL, '["JC-1IV8XIM3H8"]', 'LLM_GEN', 'SK182534', 3, 2, NULL),

  ('SK182708', '输出书目推荐材料制作', '[]', 'SKILL', NULL, '["JC-1IV8XIM3H8"]', 'LLM_GEN', 'SK182534', 3, 2, NULL),

  ('SK182709', '版权到期预警台账', '[]', 'SKILL', NULL, '["JC-1IV8XIM3H8"]', 'LLM_GEN', 'SK182534', 3, 2, NULL),

  ('SK182710', '衍生授权(影视有声)跟进', '[]', 'SKILL', NULL, '["JC-1IV8XIM3H8"]', 'LLM_GEN', 'SK182534', 3, 2, NULL),

  ('SK182711', '合同档案管理', '[]', 'SKILL', NULL, '["JC-1IV8XIM3H8"]', 'LLM_GEN', 'SK182534', 3, 2, NULL),

  ('SK182712', '市场销量数据收集', '[]', 'SKILL', NULL, '["JC-1IV8XIM3H8"]', 'LLM_GEN', 'SK182534', 3, 2, NULL),

  ('SK182713', '选题引进可行性初筛', '[]', 'SKILL', NULL, '["JC-1IV8XIM3H8"]', 'LLM_GEN', 'SK182534', 3, 2, NULL),

  ('SK182714', '代理公司与外社联络', '[]', 'SKILL', NULL, '["JC-1IV8XIM3H8"]', 'LLM_GEN', 'SK182534', 3, 2, NULL),

  ('EXP182715', '有版权助理经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明版权助理或国际部经验"}', '["JC-1IV8XIM3H8"]', 'LLM_GEN', 'SK182534', 3, 2, NULL),

  ('SK182716', '英语合同关键条款识别', '[]', 'SKILL', NULL, '["JC-1IV8XIM3H8"]', 'LLM_GEN', 'SK182534', 3, 2, NULL),

  ('SK182717', '国际书展参展执行', '[]', 'SKILL', NULL, '["JC-1IV8XIM3H8"]', 'LLM_GEN', 'SK182534', 3, 2, NULL),

  ('SK182718', '盗版监测线索上报', '[]', 'SKILL', NULL, '["JC-1IV8XIM3H8"]', 'LLM_GEN', 'SK182534', 3, 2, NULL),

  ('TOL182719', '开卷等数据工具查询', '[]', 'TOOL', NULL, '["JC-1IV8XIM3H8"]', 'LLM_GEN', 'SK182534', 3, 2, NULL),

  ('SK182720', '版权页与CIP信息核对', '[]', 'SKILL', NULL, '["JC-1IV8XIM3H8"]', 'LLM_GEN', 'SK182534', 3, 2, NULL)

COMMIT;

-- [REVIEW] SK182701 版权书目信息整理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182702 版权引进洽谈跟进 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182703 授权合同流程协助 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182704 版税结算核对 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182705 样书寄送与签收跟踪 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182706 外方邮件沟通翻译 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182707 书展版权谈判支持 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182708 输出书目推荐材料制作 | LLM_GEN 待人工补充来源


-- [REVIEW] SK182710 衍生授权(影视有声)跟进 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182711 合同档案管理 | LLM_GEN 待人工补充来源


-- [REVIEW] SK182713 选题引进可行性初筛 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182714 代理公司与外社联络 | LLM_GEN 待人工补充来源


-- [REVIEW] SK182716 英语合同关键条款识别 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182717 国际书展参展执行 | LLM_GEN 待人工补充来源


-- [REVIEW] TOL182719 开卷等数据工具查询 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182720 版权页与CIP信息核对 | LLM_GEN 待人工补充来源


START TRANSACTION;
INSERT INTO kb_skill


VALUES
  ('SK182721', '版式设计规范制定', '[]', 'SKILL', NULL, '["JC-1KDXLGRKC7"]', 'LLM_GEN', 'SK182534', 3, 2, NULL),


  ('SK182723', '封面与装帧设计', '[]', 'SKILL', NULL, '["JC-1KDXLGRKC7"]', 'LLM_GEN', 'SK182534', 3, 2, NULL),
  ('SK182724', '开本与印张测算', '[]', 'SKILL', NULL, '["JC-1KDXLGRKC7"]', 'LLM_GEN', 'SK182534', 3, 2, NULL),


  ('SK182726', '目录与书眉页脚处理', '[]', 'SKILL', NULL, '["JC-1KDXLGRKC7"]', 'LLM_GEN', 'SK182534', 3, 2, NULL),
  ('SK182727', '字体字号层级设计', '[]', 'SKILL', NULL, '["JC-1KDXLGRKC7"]', 'LLM_GEN', 'SK182534', 3, 2, NULL),


  ('SK182729', '印前文件检查', '[]', 'SKILL', NULL, '["JC-1KDXLGRKC7"]', 'LLM_GEN', 'SK182534', 3, 2, NULL),
  ('SK182730', '拼大版与出血设置', '[]', 'SKILL', NULL, '["JC-1KDXLGRKC7"]', 'LLM_GEN', 'SK182534', 3, 2, NULL),


  ('SK182732', '成书效果盯样', '[]', 'SKILL', NULL, '["JC-1KDXLGRKC7"]', 'LLM_GEN', 'SK182534', 3, 2, NULL),

  ('TOL182733', '排版软件熟练运用', '[]', 'TOOL', NULL, '["JC-1KDXLGRKC7"]', 'LLM_GEN', 'SK182534', 3, 2, NULL),

  ('SK182734', '多书同时排期管理', '[]', 'SKILL', NULL, '["JC-1KDXLGRKC7"]', 'LLM_GEN', 'SK182534', 3, 2, NULL),

  ('EXP182735', '有书刊排版经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明图书期刊排版经验"}', '["JC-1KDXLGRKC7"]', 'LLM_GEN', 'SK182534', 3, 2, NULL),

  ('SK182736', '教材版式国标遵循', '[]', 'SKILL', NULL, '["JC-1KDXLGRKC7"]', 'LLM_GEN', 'SK182534', 3, 2, NULL),

  ('SK182737', '纸质与电子书双版本输出', '[]', 'SKILL', NULL, '["JC-1KDXLGRKC7"]', 'LLM_GEN', 'SK182534', 3, 2, NULL),

  ('SK182738', '纸张克重与装订工艺建议', '[]', 'SKILL', NULL, '["JC-1KDXLGRKC7"]', 'LLM_GEN', 'SK182534', 3, 2, NULL),

  ('SK182739', '源文件归档与版本管理', '[]', 'SKILL', NULL, '["JC-1KDXLGRKC7"]', 'LLM_GEN', 'SK182534', 3, 2, NULL),

  ('SK182740', '封面打样与专色核对', '[]', 'SKILL', NULL, '["JC-1KDXLGRKC7"]', 'LLM_GEN', 'SK182534', 3, 2, NULL)

COMMIT;

-- [REVIEW] SK182721 版式设计规范制定 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182722 正文排版与页码编制 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182723 封面与装帧设计 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182724 开本与印张测算 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182725 图表公式排版 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182726 目录与书眉页脚处理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182727 字体字号层级设计 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182728 色彩与印刷适性把关 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182729 印前文件检查 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182730 拼大版与出血设置 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182731 校样标注与往返修改 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182732 成书效果盯样 | LLM_GEN 待人工补充来源

-- [REVIEW] TOL182733 排版软件熟练运用 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182734 多书同时排期管理 | LLM_GEN 待人工补充来源

-- [REVIEW] EXP182735 有书刊排版经验 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182736 教材版式国标遵循 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182737 纸质与电子书双版本输出 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182738 纸张克重与装订工艺建议 | LLM_GEN 待人工补充来源


-- [REVIEW] SK182740 封面打样与专色核对 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-073 新闻·出版 × 职位 图书点读策划师（职位码: JC-PX1E0R1SU）| 2026-11-29 | 编码区间 SK182741~SK182760 | 来源清单 [994000016] 出版管理条例 | 国务院 | https://www.gov.cn/ [994000017] 新闻记者证管理办法 | 国家新闻出版署 | https://www.nppa.gov.cn/ | 覆盖: 20条(新20+复用0) | 缺口: 见树内标注


INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)


  ('SK182741', '点读内容策划', '[]', 'SKILL', NULL, '["JC-PX1E0R1SU"]', 'LLM_GEN', 'SK182534', 3, 2, NULL),
  ('SK182742', '音频脚本撰写', '[]', 'SKILL', NULL, '["JC-PX1E0R1SU"]', 'LLM_GEN', 'SK182534', 3, 2, NULL),


  ('SK182744', '录音与后期音质把控', '[]', 'SKILL', NULL, '["JC-PX1E0R1SU"]', 'LLM_GEN', 'SK182534', 3, 2, NULL),
  ('SK182745', '点读贴标定坐标核对', '[]', 'SKILL', NULL, '["JC-PX1E0R1SU"]', 'LLM_GEN', 'SK182534', 3, 2, NULL),


  ('SK182747', '多语言音频版本管理', '[]', 'SKILL', NULL, '["JC-PX1E0R1SU"]', 'LLM_GEN', 'SK182534', 3, 2, NULL),
  ('SK182748', '音效与背景音设计', '[]', 'SKILL', NULL, '["JC-PX1E0R1SU"]', 'LLM_GEN', 'SK182534', 3, 2, NULL),


  ('SK182750', '样笔全册测试验收', '[]', 'SKILL', NULL, '["JC-PX1E0R1SU"]', 'LLM_GEN', 'SK182534', 3, 2, NULL),
  ('SK182751', '用户反馈问题定位修复', '[]', 'SKILL', NULL, '["JC-PX1E0R1SU"]', 'LLM_GEN', 'SK182534', 3, 2, NULL),


  ('SK182753', '音频版权与授权确认', '[]', 'SKILL', NULL, '["JC-PX1E0R1SU"]', 'LLM_GEN', 'SK182534', 3, 2, NULL),
  ('SK182754', '配套APP资源同步', '[]', 'SKILL', NULL, '["JC-PX1E0R1SU"]', 'LLM_GEN', 'SK182534', 3, 2, NULL),


  ('SK182756', '录音棚排期与成本控制', '[]', 'SKILL', NULL, '["JC-PX1E0R1SU"]', 'LLM_GEN', 'SK182534', 3, 2, NULL),
  ('SK182757', '儿童语音语速适配调整', '[]', 'SKILL', NULL, '["JC-PX1E0R1SU"]', 'LLM_GEN', 'SK182534', 3, 2, NULL),


  ('SK182759', '更新包与固件升级配合', '[]', 'SKILL', NULL, '["JC-PX1E0R1SU"]', 'LLM_GEN', 'SK182534', 3, 2, NULL),
  ('SK182760', '售后常见问题手册编写', '[]', 'SKILL', NULL, '["JC-PX1E0R1SU"]', 'LLM_GEN', 'SK182534', 3, 2, NULL)


-- [REVIEW] SK182741 点读内容策划 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182742 音频脚本撰写 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182743 配音演员挑选与试音 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182744 录音与后期音质把控 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182745 点读贴标定坐标核对 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182746 点读笔机型适配调试 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182747 多语言音频版本管理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182748 音效与背景音设计 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182749 童书互动玩法设计 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182750 样笔全册测试验收 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182751 用户反馈问题定位修复 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182752 内容适龄性审核 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182753 音频版权与授权确认 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182754 配套APP资源同步 | LLM_GEN 待人工补充来源

-- [REVIEW] EXP182755 有点读产品经验 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182756 录音棚排期与成本控制 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182757 儿童语音语速适配调整 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182758 批量音频命名与交付规范 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182759 更新包与固件升级配合 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182760 售后常见问题手册编写 | LLM_GEN 待人工补充来源


-- BATCH: 行业 改名修正 | 2026-11-30 | 修复波第5步违规通用词统一改名 | 本批为战役层授权的唯一「改写」例外：违规通用词按第3步⑥命名约束改名（码不变，仅 concept_name 替换），原行已删除，新行如下 | 覆盖: 违规改名 | 缺口: 无
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('EXP182535', '有编辑采编经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明编辑记者或采编经验"}', '["JC-18BI7DLOCN"]', 'LLM_GEN', 'SK182532', 3, 2, NULL),
  ('EXP182655', '有编辑岗位经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明编辑岗位或出版经验"}', '["JC-PNAS1TNKG"]', 'LLM_GEN', 'SK182533', 3, 2, NULL),
  ('EXP182695', '有发行或渠道经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明图书发行或快消渠道经验"}', '["JC-5KMWTG8PH"]', 'LLM_GEN', 'SK182534', 3, 2, NULL);
COMMIT;
