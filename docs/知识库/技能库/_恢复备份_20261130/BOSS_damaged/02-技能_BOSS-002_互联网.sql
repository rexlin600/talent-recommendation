-- kb_skill 技能词表批量数据，由词表构建 Agent 追加
SET NAMES utf8mb4;
-- 编码口径: 数值段，行前缀按 skill_kind（SKILL=SK TOOL=TOL METHOD=MED EXPERIENCE=EXP）；旧码数值=新码数值
-- 行业: BOSS-002 互联网 | Agent N1 | 2026-11-29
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
-- 来源登记: [960000021] Elasticsearch 官方文档 | Elastic | https://www.elastic.co/guide/index.html
-- 来源登记: [960000022] FFmpeg 官方文档 | FFmpeg 项目组 | https://ffmpeg.org/documentation.html
-- 来源登记: [960000023] WebRTC 官方文档 | W3C/Google | https://www.w3.org/TR/webrtc/
-- 来源登记: [960000024] Ethereum 开发者文档 | Ethereum Foundation | https://ethereum.org/zh/developers/docs/
-- 来源登记: [960000025] Go 官方文档 | Google | https://go.dev/doc/
-- BATCH: 行业 BOSS-002 互联网 × 职位 数据产品经理（职位码: 51-2RLZ9GZLK0）| 2026-11-29 | 编码区间 SK015001~MED015458 | 来源清单 [960000006]MySQL 参考手册 | 覆盖: 新增 3/复用 18 | 缺口: 见 [REVIEW]
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK015457', '数据产品设计', '[]', 'SKILL', NULL, '["51-2RLZ9GZLK0"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015458', '指标字典管理', '[]', 'METHOD', NULL, '["51-2RLZ9GZLK0"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('EXP015333', '两年数据产品经验', '[]', 'EXPERIENCE', '{"auto_apply":false}', '["51-2RLZ9GZLK0"]', 'LLM_GEN', NULL, 1, 2, NULL);
-- [REVIEW] SK015457 数据产品设计
-- [REVIEW] MED015458 指标字典管理
-- [REVIEW] EXP015333 两年数据产品经验
COMMIT;
-- BATCH: 行业 BOSS-002 互联网 × 职位 产品助理（职位码: 51-SH24542F1）| 2026-11-29 | 编码区间 SK015001~SK015334 | 来源清单 [960000017]Figma 帮助中心 | 覆盖: 新增 1/复用 19 | 缺口: 见 [REVIEW]
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK015334', '会议纪要与跟进', '[]', 'SKILL', NULL, '["51-SH24542F1"]', 'LLM_GEN', NULL, 1, 2, NULL);
-- [REVIEW] SK015334 会议纪要与跟进
COMMIT;
-- BATCH: 行业 BOSS-002 互联网 × 职位 全栈工程师（职位码: LI-1VQZL6UMBI）| 2026-11-29 | 编码区间 SK015058~SK015194 | 来源清单 [960000002]计算机程序设计员国家职业技能标准(职业代码4-04-05-01) [960000003]MDN Web Docs 开发者文档 [960000006]MySQL 参考手册 [960000007]Docker 官方文档 [960000009]Redis 官方文档 [960000014]Git 官方文档 [960000015]Linux man 手册 | 覆盖: 新增 0/复用 22 | 缺口: 见 [REVIEW]
START TRANSACTION;
COMMIT;
-- BATCH: 行业 BOSS-002 互联网 × 职位 数据库管理员（职位码: LI-1FX1ZMBXYV）| 2026-11-29 | 编码区间 TOL015061~EXP015341 | 来源清单 [960000006]MySQL 参考手册 [960000009]Redis 官方文档 [960000015]Linux man 手册 | 覆盖: 新增 7/复用 13 | 缺口: 见 [REVIEW]
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK015335', '数据库高可用架构', '[]', 'SKILL', NULL, '["LI-1FX1ZMBXYV"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015336', '慢查询治理', '[]', 'METHOD', NULL, '["LI-1FX1ZMBXYV"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015337', '数据迁移与升级', '[]', 'SKILL', NULL, '["LI-1FX1ZMBXYV"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015338', '主从复制管理', '[]', 'SKILL', NULL, '["LI-1FX1ZMBXYV"]', 'STANDARD', NULL, 1, 2, '["960000006"]'),
  ('SK015339', '索引优化', '[]', 'SKILL', NULL, '["LI-1FX1ZMBXYV"]', 'STANDARD', NULL, 1, 2, '["960000006"]'),
  ('SK015340', '数据安全权限管理', '[]', 'SKILL', NULL, '["LI-1FX1ZMBXYV"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('EXP015341', '三年数据库管理经验', '[]', 'EXPERIENCE', '{"auto_apply":false}', '["LI-1FX1ZMBXYV"]', 'LLM_GEN', NULL, 1, 2, NULL);
-- [REVIEW] SK015335 数据库高可用架构
-- [REVIEW] MED015336 慢查询治理
-- [REVIEW] SK015337 数据迁移与升级
-- [REVIEW] SK015340 数据安全权限管理
-- [REVIEW] EXP015341 三年数据库管理经验
COMMIT;
-- BATCH: 行业 BOSS-002 互联网 × 职位 音视频开发工程师（职位码: JC-E0GSJBCBE）| 2026-11-29 | 编码区间 TOL015067~MED015348 | 来源清单 [960000002]计算机程序设计员国家职业技能标准(职业代码4-04-05-01) [960000003]MDN Web Docs 开发者文档 [960000004]Android Developers 官方文档 [960000014]Git 官方文档 [960000016]Apple Developer 官方文档 [960000022]FFmpeg 官方文档 [960000023]WebRTC 官方文档 | 覆盖: 新增 7/复用 13 | 缺口: 见 [REVIEW]
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK015342', '音视频编解码', '[]', 'SKILL', NULL, '["JC-E0GSJBCBE"]', 'STANDARD', NULL, 1, 2, '["960000022"]'),
  ('SK015343', 'WebRTC 实时通信', '[]', 'SKILL', NULL, '["JC-E0GSJBCBE"]', 'STANDARD', NULL, 1, 2, '["960000023"]'),
  ('SK015344', '流媒体协议', '["RTMP","HLS"]', 'SKILL', NULL, '["JC-E0GSJBCBE"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('TOL015345', 'FFmpeg 工具链', '[]', 'TOOL', NULL, '["JC-E0GSJBCBE"]', 'STANDARD', NULL, 1, 2, '["960000022"]'),
  ('SK015346', 'C++ 开发', '[]', 'SKILL', NULL, '["JC-E0GSJBCBE"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015347', '弱网优化', '[]', 'SKILL', NULL, '["JC-E0GSJBCBE"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015348', '音视频质量评估', '[]', 'METHOD', NULL, '["JC-E0GSJBCBE"]', 'LLM_GEN', NULL, 1, 2, NULL);
-- [REVIEW] SK015344 流媒体协议
-- [REVIEW] SK015346 C++ 开发
-- [REVIEW] SK015347 弱网优化
-- [REVIEW] MED015348 音视频质量评估
COMMIT;
-- BATCH: 行业 BOSS-002 互联网 × 职位 搜索开发工程师（职位码: LG-9TVLBMFZW）| 2026-11-29 | 编码区间 MED015017~MED015351 | 来源清单 [960000002]计算机程序设计员国家职业技能标准(职业代码4-04-05-01) [960000005]Java SE 官方文档 [960000006]MySQL 参考手册 [960000009]Redis 官方文档 [960000012]Apache Kafka 官方文档 [960000014]Git 官方文档 [960000015]Linux man 手册 [960000021]Elasticsearch 官方文档 | 覆盖: 新增 3/复用 17 | 缺口: 见 [REVIEW]
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('TOL015349', 'Elasticsearch 应用', '[]', 'TOOL', NULL, '["LG-9TVLBMFZW"]', 'STANDARD', NULL, 1, 2, '["960000021"]'),
  ('SK015350', '全文检索开发', '[]', 'SKILL', NULL, '["LG-9TVLBMFZW"]', 'STANDARD', NULL, 1, 2, '["960000021"]'),
  ('MED015351', '搜索召回策略', '[]', 'METHOD', NULL, '["LG-9TVLBMFZW","JC-1MG9K2ZU39"]', 'LLM_GEN', NULL, 1, 2, NULL);
-- [REVIEW] MED015351 搜索召回策略
COMMIT;
-- BATCH: 行业 BOSS-002 互联网 × 职位 区块链开发工程师（职位码: HB-1ENAR77IPW）| 2026-11-29 | 编码区间 SK015056~EXP015363 | 来源清单 [960000002]计算机程序设计员国家职业技能标准(职业代码4-04-05-01) [960000003]MDN Web Docs 开发者文档 [960000005]Java SE 官方文档 [960000014]Git 官方文档 [960000024]Ethereum 开发者文档 [960000025]Go 官方文档 | 覆盖: 新增 12/复用 7 | 缺口: 见 [REVIEW]
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK015352', '智能合约开发', '[]', 'SKILL', NULL, '["HB-1ENAR77IPW"]', 'STANDARD', NULL, 1, 2, '["960000024"]'),
  ('SK015353', '密码学基础', '[]', 'SKILL', NULL, '["HB-1ENAR77IPW"]', 'STANDARD', NULL, 1, 2, '["960000024"]'),
  ('SK015354', '共识机制', '[]', 'SKILL', NULL, '["HB-1ENAR77IPW"]', 'STANDARD', NULL, 1, 2, '["960000024"]'),
  ('SK015355', '区块链架构原理', '[]', 'SKILL', NULL, '["HB-1ENAR77IPW"]', 'STANDARD', NULL, 1, 2, '["960000024"]'),
  ('SK015356', 'Web3 应用开发', '[]', 'SKILL', NULL, '["HB-1ENAR77IPW"]', 'STANDARD', NULL, 1, 2, '["960000024"]'),
  ('SK015357', '链上数据分析', '[]', 'SKILL', NULL, '["HB-1ENAR77IPW"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015358', 'Golang 开发', '["Go"]', 'SKILL', NULL, '["HB-1ENAR77IPW"]', 'STANDARD', NULL, 1, 2, '["960000025"]'),
  ('SK015359', '数字钱包安全', '[]', 'SKILL', NULL, '["HB-1ENAR77IPW"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015360', '跨链技术', '[]', 'SKILL', NULL, '["HB-1ENAR77IPW"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015361', '智能合约安全审计', '[]', 'SKILL', NULL, '["HB-1ENAR77IPW"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015362', 'Token 经济模型', '[]', 'METHOD', NULL, '["HB-1ENAR77IPW"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('EXP015363', '两年区块链开发经验', '[]', 'EXPERIENCE', '{"auto_apply":false}', '["HB-1ENAR77IPW"]', 'LLM_GEN', NULL, 1, 2, NULL);
-- [REVIEW] SK015357 链上数据分析
-- [REVIEW] SK015359 数字钱包安全
-- [REVIEW] SK015360 跨链技术
-- [REVIEW] SK015361 智能合约安全审计
-- [REVIEW] MED015362 Token 经济模型
-- [REVIEW] EXP015363 两年区块链开发经验
COMMIT;
-- BATCH: 行业 BOSS-002 互联网 × 职位 爬虫工程师（职位码: CZ-CT9N7TN1G）| 2026-11-29 | 编码区间 TOL015061~MED015370 | 来源清单 [960000003]MDN Web Docs 开发者文档 [960000006]MySQL 参考手册 [960000007]Docker 官方文档 [960000009]Redis 官方文档 [960000012]Apache Kafka 官方文档 [960000014]Git 官方文档 [960000015]Linux man 手册 [960000018]Python 官方文档 | 覆盖: 新增 7/复用 13 | 缺口: 见 [REVIEW]
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK015364', '爬虫开发', '[]', 'SKILL', NULL, '["CZ-CT9N7TN1G"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015365', '反爬应对策略', '[]', 'SKILL', NULL, '["CZ-CT9N7TN1G"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015366', '网页解析技术', '[]', 'SKILL', NULL, '["CZ-CT9N7TN1G"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015367', '代理池管理', '[]', 'SKILL', NULL, '["CZ-CT9N7TN1G"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015368', '分布式采集架构', '[]', 'SKILL', NULL, '["CZ-CT9N7TN1G"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015369', 'JS 逆向分析', '[]', 'SKILL', NULL, '["CZ-CT9N7TN1G"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015370', '数据合规采集', '[]', 'METHOD', NULL, '["CZ-CT9N7TN1G"]', 'LLM_GEN', NULL, 1, 2, NULL);
-- [REVIEW] SK015364 爬虫开发
-- [REVIEW] SK015365 反爬应对策略
-- [REVIEW] SK015366 网页解析技术
-- [REVIEW] SK015367 代理池管理
-- [REVIEW] SK015368 分布式采集架构
-- [REVIEW] SK015369 JS 逆向分析
-- [REVIEW] MED015370 数据合规采集
COMMIT;
-- BATCH: 行业 BOSS-002 互联网 × 职位 商业化产品经理（职位码: 51-1NNE5H48TT）| 2026-11-29 | 编码区间 SK015001~MED015373 | 来源清单 无（LLM_GEN 为主） | 覆盖: 新增 3/复用 18 | 缺口: 见 [REVIEW]
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK015371', '广告系统理解', '[]', 'SKILL', NULL, '["51-1NNE5H48TT"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015372', '广告结算与计费', '[]', 'SKILL', NULL, '["51-1NNE5H48TT"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015373', '广告合规审查', '[]', 'METHOD', NULL, '["51-1NNE5H48TT"]', 'LLM_GEN', NULL, 1, 2, NULL);
-- [REVIEW] SK015371 广告系统理解
-- [REVIEW] SK015372 广告结算与计费
-- [REVIEW] MED015373 广告合规审查
COMMIT;
-- BATCH: 行业 BOSS-002 互联网 × 职位 海外产品经理（职位码: JC-1L55I15MUM）| 2026-11-29 | 编码区间 SK015001~EXP015380 | 来源清单 无（LLM_GEN 为主） | 覆盖: 新增 7/复用 13 | 缺口: 见 [REVIEW]
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED015374', '海外市场本地化', '[]', 'METHOD', NULL, '["JC-1L55I15MUM"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015375', '海外合规', '[]', 'METHOD', NULL, '["JC-1L55I15MUM"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015376', '多语言产品设计', '[]', 'METHOD', NULL, '["JC-1L55I15MUM"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015377', '海外用户洞察', '[]', 'METHOD', NULL, '["JC-1L55I15MUM"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015378', '海外支付接入', '[]', 'SKILL', NULL, '["JC-1L55I15MUM"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015379', '跨时区协作', '[]', 'SKILL', NULL, '["JC-1L55I15MUM"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('EXP015380', '出海产品经验', '[]', 'EXPERIENCE', '{"auto_apply":false}', '["JC-1L55I15MUM"]', 'LLM_GEN', NULL, 1, 2, NULL);
-- [REVIEW] MED015374 海外市场本地化
-- [REVIEW] MED015375 海外合规
-- [REVIEW] MED015376 多语言产品设计
-- [REVIEW] MED015377 海外用户洞察
-- [REVIEW] SK015378 海外支付接入
-- [REVIEW] SK015379 跨时区协作
-- [REVIEW] EXP015380 出海产品经验
COMMIT;
-- BATCH: 行业 BOSS-002 互联网 × 职位 搜索产品经理（职位码: JC-1MG9K2ZU39）| 2026-11-29 | 编码区间 SK015001~MED015351 | 来源清单 无（LLM_GEN 为主） | 覆盖: 新增 0/复用 20 | 缺口: 见 [REVIEW]
START TRANSACTION;
COMMIT;
-- BATCH: 行业 BOSS-002 互联网 × 职位 中间件开发工程师（职位码: JC-1HLP1FKKY0）| 2026-11-29 | 编码区间 SK015056~SK015382 | 来源清单 [960000002]计算机程序设计员国家职业技能标准(职业代码4-04-05-01) [960000003]MDN Web Docs 开发者文档 [960000005]Java SE 官方文档 [960000007]Docker 官方文档 [960000009]Redis 官方文档 [960000012]Apache Kafka 官方文档 [960000014]Git 官方文档 [960000015]Linux man 手册 | 覆盖: 新增 2/复用 18 | 缺口: 见 [REVIEW]
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK015381', '中间件设计开发', '[]', 'SKILL', NULL, '["JC-1HLP1FKKY0"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015382', '开源社区贡献', '[]', 'SKILL', NULL, '["JC-1HLP1FKKY0"]', 'LLM_GEN', NULL, 1, 2, NULL);
-- [REVIEW] SK015381 中间件设计开发
-- [REVIEW] SK015382 开源社区贡献
COMMIT;
-- BATCH: 行业 BOSS-002 互联网 × 职位 商业分析师（职位码: JC-24S46GL5UJ）| 2026-11-29 | 编码区间 SK015003~MED015385 | 来源清单 [960000006]MySQL 参考手册 [960000018]Python 官方文档 | 覆盖: 新增 3/复用 17 | 缺口: 见 [REVIEW]
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK015383', '商业模型分析', '[]', 'SKILL', NULL, '["JC-24S46GL5UJ"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015384', '财务建模基础', '[]', 'SKILL', NULL, '["JC-24S46GL5UJ"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015385', '市场规模测算', '[]', 'METHOD', NULL, '["JC-24S46GL5UJ"]', 'LLM_GEN', NULL, 1, 2, NULL);
-- [REVIEW] SK015383 商业模型分析
-- [REVIEW] SK015384 财务建模基础
-- [REVIEW] MED015385 市场规模测算
COMMIT;
-- BATCH: 行业 BOSS-002 互联网 × 职位 风控策略分析师（职位码: JC-1JMK1FRAXH）| 2026-11-29 | 编码区间 MED015016~EXP015392 | 来源清单 [960000006]MySQL 参考手册 [960000018]Python 官方文档 | 覆盖: 新增 7/复用 12 | 缺口: 见 [REVIEW]
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK015386', '风控规则引擎', '[]', 'SKILL', NULL, '["JC-1JMK1FRAXH"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015387', '反欺诈策略', '[]', 'METHOD', NULL, '["JC-1JMK1FRAXH"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015388', '风控模型', '[]', 'SKILL', NULL, '["JC-1JMK1FRAXH"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015389', '黑产对抗分析', '[]', 'METHOD', NULL, '["JC-1JMK1FRAXH"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015390', '设备指纹识别', '[]', 'METHOD', NULL, '["JC-1JMK1FRAXH"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015391', '案件调查分析', '[]', 'METHOD', NULL, '["JC-1JMK1FRAXH"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('EXP015392', '两年风控经验', '[]', 'EXPERIENCE', '{"auto_apply":false}', '["JC-1JMK1FRAXH"]', 'LLM_GEN', NULL, 1, 2, NULL);
-- [REVIEW] SK015386 风控规则引擎
-- [REVIEW] MED015387 反欺诈策略
-- [REVIEW] SK015388 风控模型
-- [REVIEW] MED015389 黑产对抗分析
-- [REVIEW] MED015390 设备指纹识别
-- [REVIEW] MED015391 案件调查分析
-- [REVIEW] EXP015392 两年风控经验
COMMIT;
-- BATCH: 行业 BOSS-002 互联网 × 职位 KA销售（职位码: JC-13X9RAZNYN）| 2026-11-29 | 编码区间 MED015004~EXP015401 | 来源清单 无（LLM_GEN 为主） | 覆盖: 新增 9/复用 10 | 缺口: 见 [REVIEW]
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK015393', '大客户开发', '[]', 'SKILL', NULL, '["JC-13X9RAZNYN"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015394', '商务谈判', '[]', 'SKILL', NULL, '["JC-13X9RAZNYN"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015395', '采购决策链分析', '[]', 'METHOD', NULL, '["JC-13X9RAZNYN"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015396', '合同签订管理', '[]', 'SKILL', NULL, '["JC-13X9RAZNYN"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015397', '销售漏斗管理', '[]', 'METHOD', NULL, '["JC-13X9RAZNYN"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015398', '回款跟踪', '[]', 'SKILL', NULL, '["JC-13X9RAZNYN"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015399', 'CRM 系统操作', '[]', 'SKILL', NULL, '["JC-13X9RAZNYN"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015400', '销售目标管理', '[]', 'METHOD', NULL, '["JC-13X9RAZNYN"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('EXP015401', '三年大客户销售经验', '[]', 'EXPERIENCE', '{"auto_apply":false}', '["JC-13X9RAZNYN"]', 'LLM_GEN', NULL, 1, 2, NULL);
-- [REVIEW] SK015393 大客户开发
-- [REVIEW] SK015394 商务谈判
-- [REVIEW] MED015395 采购决策链分析
-- [REVIEW] SK015396 合同签订管理
-- [REVIEW] MED015397 销售漏斗管理
-- [REVIEW] SK015398 回款跟踪
-- [REVIEW] SK015399 CRM 系统操作
-- [REVIEW] MED015400 销售目标管理
-- [REVIEW] EXP015401 三年大客户销售经验
COMMIT;
-- BATCH: 行业 BOSS-002 互联网 × 职位 品牌营销（职位码: JC-SROYFEQPI）| 2026-11-29 | 编码区间 SK015021~MED015406 | 来源清单 无（LLM_GEN 为主） | 覆盖: 新增 5/复用 15 | 缺口: 见 [REVIEW]
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK015402', '品牌策划', '[]', 'SKILL', NULL, '["JC-SROYFEQPI","LI-1IXULH8O1B"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015403', '市场推广执行', '[]', 'SKILL', NULL, '["JC-SROYFEQPI"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015404', '市场调研分析', '[]', 'METHOD', NULL, '["JC-SROYFEQPI"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015405', '营销预算管理', '[]', 'METHOD', NULL, '["JC-SROYFEQPI"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015406', '品牌健康度调研', '[]', 'METHOD', NULL, '["JC-SROYFEQPI"]', 'LLM_GEN', NULL, 1, 2, NULL);
-- [REVIEW] SK015402 品牌策划
-- [REVIEW] SK015403 市场推广执行
-- [REVIEW] MED015404 市场调研分析
-- [REVIEW] MED015405 营销预算管理
-- [REVIEW] MED015406 品牌健康度调研
COMMIT;
-- BATCH: 行业 BOSS-002 互联网 × 职位 公关专员（职位码: LI-1IXULH8O1B）| 2026-11-29 | 编码区间 SK015021~MED015412 | 来源清单 无（LLM_GEN 为主） | 覆盖: 新增 6/复用 13 | 缺口: 见 [REVIEW]
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK015407', '媒体关系维护', '[]', 'SKILL', NULL, '["LI-1IXULH8O1B"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015408', '公关稿件撰写', '[]', 'SKILL', NULL, '["LI-1IXULH8O1B"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015409', '危机公关处理', '[]', 'METHOD', NULL, '["LI-1IXULH8O1B","51-1SWGSPQL56"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015410', '新闻发布会执行', '[]', 'METHOD', NULL, '["LI-1IXULH8O1B"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015411', '媒体资源库管理', '[]', 'SKILL', NULL, '["LI-1IXULH8O1B"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015412', '发稿排期管理', '[]', 'METHOD', NULL, '["LI-1IXULH8O1B"]', 'LLM_GEN', NULL, 1, 2, NULL);
-- [REVIEW] SK015407 媒体关系维护
-- [REVIEW] SK015408 公关稿件撰写
-- [REVIEW] MED015409 危机公关处理
-- [REVIEW] MED015410 新闻发布会执行
-- [REVIEW] SK015411 媒体资源库管理
-- [REVIEW] MED015412 发稿排期管理
COMMIT;
-- BATCH: 行业 BOSS-002 互联网 × 职位 人事招聘专员（职位码: JC-16LVEU863A）| 2026-11-29 | 编码区间 SK015021~MED015428 | 来源清单 无（LLM_GEN 为主） | 覆盖: 新增 16/复用 4 | 缺口: 见 [REVIEW]
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK015413', '技术人才寻访', '[]', 'SKILL', NULL, '["JC-16LVEU863A"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015414', 'JD撰写与简历筛选', '[]', 'SKILL', NULL, '["JC-16LVEU863A"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015415', '候选人沟通谈判', '[]', 'SKILL', NULL, '["JC-16LVEU863A"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015416', '入离职手续管理', '[]', 'SKILL', NULL, '["JC-16LVEU863A"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015417', '招聘渠道运营', '[]', 'SKILL', NULL, '["JC-16LVEU863A"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015418', '人才库管理', '[]', 'SKILL', NULL, '["JC-16LVEU863A"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015419', '背景调查', '[]', 'METHOD', NULL, '["JC-16LVEU863A"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015420', '雇主品牌传播', '[]', 'SKILL', NULL, '["JC-16LVEU863A"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015421', '面试流程协调', '[]', 'METHOD', NULL, '["JC-16LVEU863A"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015422', '招聘漏斗分析', '[]', 'METHOD', NULL, '["JC-16LVEU863A"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015423', '新员工融入跟进', '[]', 'SKILL', NULL, '["JC-16LVEU863A"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015424', '校园招聘执行', '[]', 'METHOD', NULL, '["JC-16LVEU863A"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015425', '社保公积金办理', '[]', 'SKILL', NULL, '["JC-16LVEU863A"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015426', '劳动合同管理', '[]', 'SKILL', NULL, '["JC-16LVEU863A"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015427', '员工关系维护', '[]', 'SKILL', NULL, '["JC-16LVEU863A"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015428', '人才盘点协助', '[]', 'METHOD', NULL, '["JC-16LVEU863A"]', 'LLM_GEN', NULL, 1, 2, NULL);
-- [REVIEW] SK015413 技术人才寻访
-- [REVIEW] SK015414 JD撰写与简历筛选
-- [REVIEW] SK015415 候选人沟通谈判
-- [REVIEW] SK015416 入离职手续管理
-- [REVIEW] SK015417 招聘渠道运营
-- [REVIEW] SK015418 人才库管理
-- [REVIEW] MED015419 背景调查
-- [REVIEW] SK015420 雇主品牌传播
-- [REVIEW] MED015421 面试流程协调
-- [REVIEW] MED015422 招聘漏斗分析
-- [REVIEW] SK015423 新员工融入跟进
-- [REVIEW] MED015424 校园招聘执行
-- [REVIEW] SK015425 社保公积金办理
-- [REVIEW] SK015426 劳动合同管理
-- [REVIEW] SK015427 员工关系维护
-- [REVIEW] MED015428 人才盘点协助
COMMIT;
-- BATCH: 行业 BOSS-002 互联网 × 职位 法务（职位码: 51-1SWGSPQL56）| 2026-11-29 | 编码区间 SK015021~SK015442 | 来源清单 无（LLM_GEN 为主） | 覆盖: 新增 14/复用 6 | 缺口: 见 [REVIEW]
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK015429', '合同审查', '[]', 'SKILL', NULL, '["51-1SWGSPQL56"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015430', '用户协议起草', '[]', 'SKILL', NULL, '["51-1SWGSPQL56"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015431', '隐私政策合规', '[]', 'SKILL', NULL, '["51-1SWGSPQL56"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015432', '劳动法咨询', '[]', 'SKILL', NULL, '["51-1SWGSPQL56"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015433', '诉讼与仲裁处理', '[]', 'SKILL', NULL, '["51-1SWGSPQL56"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015434', '知识产权保护', '[]', 'SKILL', NULL, '["51-1SWGSPQL56"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015435', '专利申请流程', '[]', 'METHOD', NULL, '["51-1SWGSPQL56"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015436', '合规培训宣导', '[]', 'METHOD', NULL, '["51-1SWGSPQL56"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015437', '数据合规审查', '[]', 'SKILL', NULL, '["51-1SWGSPQL56"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015438', '公司治理合规', '[]', 'SKILL', NULL, '["51-1SWGSPQL56"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015439', '跨境法律协作', '[]', 'SKILL', NULL, '["51-1SWGSPQL56"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015440', '监管应对', '[]', 'SKILL', NULL, '["51-1SWGSPQL56"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015441', '法务档案管理', '[]', 'SKILL', NULL, '["51-1SWGSPQL56"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015442', '证照资质年审', '[]', 'SKILL', NULL, '["51-1SWGSPQL56"]', 'LLM_GEN', NULL, 1, 2, NULL);
-- [REVIEW] SK015429 合同审查
-- [REVIEW] SK015430 用户协议起草
-- [REVIEW] SK015431 隐私政策合规
-- [REVIEW] SK015432 劳动法咨询
-- [REVIEW] SK015433 诉讼与仲裁处理
-- [REVIEW] SK015434 知识产权保护
-- [REVIEW] MED015435 专利申请流程
-- [REVIEW] MED015436 合规培训宣导
-- [REVIEW] SK015437 数据合规审查
-- [REVIEW] SK015438 公司治理合规
-- [REVIEW] SK015439 跨境法律协作
-- [REVIEW] SK015440 监管应对
-- [REVIEW] SK015441 法务档案管理
-- [REVIEW] SK015442 证照资质年审
COMMIT;
-- BATCH: 行业 BOSS-002 互联网 × 职位 技术支持工程师（职位码: LI-19TJILTM13）| 2026-11-29 | 编码区间 SK015021~SK015446 | 来源清单 [960000006]MySQL 参考手册 [960000015]Linux man 手册 | 覆盖: 新增 4/复用 16 | 缺口: 见 [REVIEW]
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK015443', '远程技术支持', '[]', 'SKILL', NULL, '["LI-19TJILTM13"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015444', '系统部署指导', '[]', 'SKILL', NULL, '["LI-19TJILTM13"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015445', '版本升级支持', '[]', 'SKILL', NULL, '["LI-19TJILTM13"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015446', '客户培训交付', '[]', 'SKILL', NULL, '["LI-19TJILTM13"]', 'LLM_GEN', NULL, 1, 2, NULL);
-- [REVIEW] SK015443 远程技术支持
-- [REVIEW] SK015444 系统部署指导
-- [REVIEW] SK015445 版本升级支持
-- [REVIEW] SK015446 客户培训交付
COMMIT;
-- BATCH: 行业 BOSS-002 互联网 × 职位 网络工程师（职位码: LI-JLXFDF9B2）| 2026-11-29 | 编码区间 SK015077~SK015455 | 来源清单 [960000003]MDN Web Docs 开发者文档 [960000013]OWASP Web 安全测试指南 [960000015]Linux man 手册 | 覆盖: 新增 9/复用 11 | 缺口: 见 [REVIEW]
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK015447', '路由交换配置', '[]', 'SKILL', NULL, '["LI-JLXFDF9B2"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015448', '网络故障诊断', '[]', 'SKILL', NULL, '["LI-JLXFDF9B2"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015449', 'VPN 组网', '[]', 'SKILL', NULL, '["LI-JLXFDF9B2"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015450', '防火墙策略', '[]', 'SKILL', NULL, '["LI-JLXFDF9B2"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015451', '无线网络部署', '[]', 'SKILL', NULL, '["LI-JLXFDF9B2"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015452', '网络割接管理', '[]', 'METHOD', NULL, '["LI-JLXFDF9B2"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015453', '带宽流量管理', '[]', 'SKILL', NULL, '["LI-JLXFDF9B2"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015454', '机房管理', '[]', 'SKILL', NULL, '["LI-JLXFDF9B2"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015455', 'IT资产管理', '[]', 'SKILL', NULL, '["LI-JLXFDF9B2"]', 'LLM_GEN', NULL, 1, 2, NULL);
-- [REVIEW] SK015447 路由交换配置
-- [REVIEW] SK015448 网络故障诊断
-- [REVIEW] SK015449 VPN 组网
-- [REVIEW] SK015450 防火墙策略
-- [REVIEW] SK015451 无线网络部署
-- [REVIEW] MED015452 网络割接管理
-- [REVIEW] SK015453 带宽流量管理
-- [REVIEW] SK015454 机房管理
-- [REVIEW] SK015455 IT资产管理
COMMIT;

-- 来源登记: [998000002] BOSS直聘互联网行业树职位JD经验语料 | 本仓库 | file:docs/知识库/技能库/BOSS/
-- BATCH: 行业 BOSS-002 互联网 × 经验标签补建 | 2026-11-30 | 编码区间 EXP210013~EXP210027 | 新增 15 条 | 来源清单 [998000002] | 覆盖: 15 个职位各1条行业限定L2(带行业/场景限定) | 缺口: 每职位3-8条目标留待后续波次
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('EXP210013', '互联网商业化产品变现经验', '[]', 'EXPERIENCE', '{"scope":"任职于互联网行业相关职位","evidence_criteria":["简历任职记录覆盖互联网商业化产品变现核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["51-1NNE5H48TT"]', 'MINED', NULL, 1, 2, '[998000002]'),
  ('EXP210014', '互联网企业法务合规支持经验', '[]', 'EXPERIENCE', '{"scope":"任职于互联网行业相关职位","evidence_criteria":["简历任职记录覆盖互联网企业法务合规支持核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["51-1SWGSPQL56"]', 'MINED', NULL, 1, 2, '[998000002]'),
  ('EXP210015', '互联网产品助理全流程参与经验', '[]', 'EXPERIENCE', '{"scope":"任职于互联网行业相关职位","evidence_criteria":["简历任职记录覆盖互联网产品助理全流程参与核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["51-SH24542F1"]', 'MINED', NULL, 1, 2, '[998000002]'),
  ('EXP210016', '互联网数据采集爬虫开发经验', '[]', 'EXPERIENCE', '{"scope":"任职于互联网行业相关职位","evidence_criteria":["简历任职记录覆盖互联网数据采集爬虫开发核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["CZ-CT9N7TN1G"]', 'MINED', NULL, 1, 2, '[998000002]'),
  ('EXP210017', '互联网招聘与人才甄选经验', '[]', 'EXPERIENCE', '{"scope":"任职于互联网行业相关职位","evidence_criteria":["简历任职记录覆盖互联网招聘与人才甄选核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-16LVEU863A"]', 'MINED', NULL, 1, 2, '[998000002]'),
  ('EXP210018', '互联网中间件开发与调优经验', '[]', 'EXPERIENCE', '{"scope":"任职于互联网行业相关职位","evidence_criteria":["简历任职记录覆盖互联网中间件开发与调优核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-1HLP1FKKY0"]', 'MINED', NULL, 1, 2, '[998000002]'),
  ('EXP210019', '互联网搜索产品策略迭代经验', '[]', 'EXPERIENCE', '{"scope":"任职于互联网行业相关职位","evidence_criteria":["简历任职记录覆盖互联网搜索产品策略迭代核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-1MG9K2ZU39"]', 'MINED', NULL, 1, 2, '[998000002]'),
  ('EXP210020', '互联网商业数据分析与决策支持经验', '[]', 'EXPERIENCE', '{"scope":"任职于互联网行业相关职位","evidence_criteria":["简历任职记录覆盖互联网商业数据分析与决策支持核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-24S46GL5UJ"]', 'MINED', NULL, 1, 2, '[998000002]'),
  ('EXP210021', '互联网音视频实时传输开发经验', '[]', 'EXPERIENCE', '{"scope":"任职于互联网行业相关职位","evidence_criteria":["简历任职记录覆盖互联网音视频实时传输开发核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-E0GSJBCBE"]', 'MINED', NULL, 1, 2, '[998000002]'),
  ('EXP210022', '互联网品牌营销策划经验', '[]', 'EXPERIENCE', '{"scope":"任职于互联网行业相关职位","evidence_criteria":["简历任职记录覆盖互联网品牌营销策划核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-SROYFEQPI"]', 'MINED', NULL, 1, 2, '[998000002]'),
  ('EXP210023', '互联网搜索系统研发经验', '[]', 'EXPERIENCE', '{"scope":"任职于互联网行业相关职位","evidence_criteria":["简历任职记录覆盖互联网搜索系统研发核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["LG-9TVLBMFZW"]', 'MINED', NULL, 1, 2, '[998000002]'),
  ('EXP210024', '互联网客户技术支持与排障经验', '[]', 'EXPERIENCE', '{"scope":"任职于互联网行业相关职位","evidence_criteria":["简历任职记录覆盖互联网客户技术支持与排障核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["LI-19TJILTM13"]', 'MINED', NULL, 1, 2, '[998000002]'),
  ('EXP210025', '互联网品牌公关传播经验', '[]', 'EXPERIENCE', '{"scope":"任职于互联网行业相关职位","evidence_criteria":["简历任职记录覆盖互联网品牌公关传播核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["LI-1IXULH8O1B"]', 'MINED', NULL, 1, 2, '[998000002]'),
  ('EXP210026', '互联网全栈功能模块交付经验', '[]', 'EXPERIENCE', '{"scope":"任职于互联网行业相关职位","evidence_criteria":["简历任职记录覆盖互联网全栈功能模块交付核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["LI-1VQZL6UMBI"]', 'MINED', NULL, 1, 2, '[998000002]'),
  ('EXP210027', '互联网网络架构与运维经验', '[]', 'EXPERIENCE', '{"scope":"任职于互联网行业相关职位","evidence_criteria":["简历任职记录覆盖互联网网络架构与运维核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["LI-JLXFDF9B2"]', 'MINED', NULL, 1, 2, '[998000002]');
COMMIT;
-- [REVIEW] EXP210013 互联网商业化产品变现经验 待人工复核
-- [REVIEW] EXP210014 互联网企业法务合规支持经验 待人工复核
-- [REVIEW] EXP210015 互联网产品助理全流程参与经验 待人工复核
-- [REVIEW] EXP210016 互联网数据采集爬虫开发经验 待人工复核
-- [REVIEW] EXP210017 互联网招聘与人才甄选经验 待人工复核
-- [REVIEW] EXP210018 互联网中间件开发与调优经验 待人工复核
-- [REVIEW] EXP210019 互联网搜索产品策略迭代经验 待人工复核
-- [REVIEW] EXP210020 互联网商业数据分析与决策支持经验 待人工复核
-- [REVIEW] EXP210021 互联网音视频实时传输开发经验 待人工复核
-- [REVIEW] EXP210022 互联网品牌营销策划经验 待人工复核
-- [REVIEW] EXP210023 互联网搜索系统研发经验 待人工复核
-- [REVIEW] EXP210024 互联网客户技术支持与排障经验 待人工复核
-- [REVIEW] EXP210025 互联网品牌公关传播经验 待人工复核
-- [REVIEW] EXP210026 互联网全栈功能模块交付经验 待人工复核
-- [REVIEW] EXP210027 互联网网络架构与运维经验 待人工复核
-- kb_skill 技能词表批量数据，由词表构建 Agent 追加

SET NAMES utf8mb4;

-- 编码口径: 数值段，行前缀按 skill_kind（SKILL=SK TOOL=TOL METHOD=MED EXPERIENCE=EXP）；旧码数值=新码数值

-- 行业: BOSS-002 互联网 | Agent N1 | 2026-11-29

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

-- 来源登记: [960000021] Elasticsearch 官方文档 | Elastic | https://www.elastic.co/guide/index.html

-- 来源登记: [960000022] FFmpeg 官方文档 | FFmpeg 项目组 | https://ffmpeg.org/documentation.html

-- 来源登记: [960000023] WebRTC 官方文档 | W3C/Google | https://www.w3.org/TR/webrtc/

-- 来源登记: [960000024] Ethereum 开发者文档 | Ethereum Foundation | https://ethereum.org/zh/developers/docs/

-- 来源登记: [960000025] Go 官方文档 | Google | https://go.dev/doc/

-- BATCH: 行业 BOSS-002 互联网 × 职位 数据产品经理（职位码: 51-2RLZ9GZLK0）| 2026-11-29 | 编码区间 SK015001~MED015458 | 来源清单 [960000006]MySQL 参考手册 | 覆盖: 新增 3/复用 18 | 缺口: 见 [REVIEW]

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES


  ('MED015458', '指标字典管理', '[]', 'METHOD', NULL, '["51-2RLZ9GZLK0"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('EXP015333', '两年数据产品经验', '[]', 'EXPERIENCE', '{"auto_apply":false}', '["51-2RLZ9GZLK0"]', 'LLM_GEN', NULL, 1, 2, NULL);


-- [REVIEW] MED015458 指标字典管理

-- [REVIEW] EXP015333 两年数据产品经验

COMMIT;

-- BATCH: 行业 BOSS-002 互联网 × 职位 产品助理（职位码: 51-SH24542F1）| 2026-11-29 | 编码区间 SK015001~SK015334 | 来源清单 [960000017]Figma 帮助中心 | 覆盖: 新增 1/复用 19 | 缺口: 见 [REVIEW]

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK015334', '会议纪要与跟进', '[]', 'SKILL', NULL, '["51-SH24542F1"]', 'LLM_GEN', NULL, 1, 2, NULL);

-- [REVIEW] SK015334 会议纪要与跟进
COMMIT;

-- BATCH: 行业 BOSS-002 互联网 × 职位 全栈工程师（职位码: LI-1VQZL6UMBI）| 2026-11-29 | 编码区间 SK015058~SK015194 | 来源清单 [960000002]计算机程序设计员国家职业技能标准(职业代码4-04-05-01) [960000003]MDN Web Docs 开发者文档 [960000006]MySQL 参考手册 [960000007]Docker 官方文档 [960000009]Redis 官方文档 [960000014]Git 官方文档 [960000015]Linux man 手册 | 覆盖: 新增 0/复用 22 | 缺口: 见 [REVIEW]

START TRANSACTION;

COMMIT;

-- BATCH: 行业 BOSS-002 互联网 × 职位 数据库管理员（职位码: LI-1FX1ZMBXYV）| 2026-11-29 | 编码区间 TOL015061~EXP015341 | 来源清单 [960000006]MySQL 参考手册 [960000009]Redis 官方文档 [960000015]Linux man 手册 | 覆盖: 新增 7/复用 13 | 缺口: 见 [REVIEW]

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK015335', '数据库高可用架构', '[]', 'SKILL', NULL, '["LI-1FX1ZMBXYV"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015336', '慢查询治理', '[]', 'METHOD', NULL, '["LI-1FX1ZMBXYV"]', 'LLM_GEN', NULL, 1, 2, NULL),


  ('SK015338', '主从复制管理', '[]', 'SKILL', NULL, '["LI-1FX1ZMBXYV"]', 'STANDARD', NULL, 1, 2, '["960000006"]'),
  ('SK015339', '索引优化', '[]', 'SKILL', NULL, '["LI-1FX1ZMBXYV"]', 'STANDARD', NULL, 1, 2, '["960000006"]'),


  ('EXP015341', '三年数据库管理经验', '[]', 'EXPERIENCE', '{"auto_apply":false}', '["LI-1FX1ZMBXYV"]', 'LLM_GEN', NULL, 1, 2, NULL);
-- [REVIEW] SK015335 数据库高可用架构


-- [REVIEW] SK015337 数据迁移与升级
-- [REVIEW] SK015340 数据安全权限管理


COMMIT;

-- BATCH: 行业 BOSS-002 互联网 × 职位 音视频开发工程师（职位码: JC-E0GSJBCBE）| 2026-11-29 | 编码区间 TOL015067~MED015348 | 来源清单 [960000002]计算机程序设计员国家职业技能标准(职业代码4-04-05-01) [960000003]MDN Web Docs 开发者文档 [960000004]Android Developers 官方文档 [960000014]Git 官方文档 [960000016]Apple Developer 官方文档 [960000022]FFmpeg 官方文档 [960000023]WebRTC 官方文档 | 覆盖: 新增 7/复用 13 | 缺口: 见 [REVIEW]

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK015342', '音视频编解码', '[]', 'SKILL', NULL, '["JC-E0GSJBCBE"]', 'STANDARD', NULL, 1, 2, '["960000022"]'),

  ('SK015343', 'WebRTC 实时通信', '[]', 'SKILL', NULL, '["JC-E0GSJBCBE"]', 'STANDARD', NULL, 1, 2, '["960000023"]'),

  ('SK015344', '流媒体协议', '["RTMP","HLS"]', 'SKILL', NULL, '["JC-E0GSJBCBE"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('TOL015345', 'FFmpeg 工具链', '[]', 'TOOL', NULL, '["JC-E0GSJBCBE"]', 'STANDARD', NULL, 1, 2, '["960000022"]'),

  ('SK015346', 'C++ 开发', '[]', 'SKILL', NULL, '["JC-E0GSJBCBE"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015347', '弱网优化', '[]', 'SKILL', NULL, '["JC-E0GSJBCBE"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015348', '音视频质量评估', '[]', 'METHOD', NULL, '["JC-E0GSJBCBE"]', 'LLM_GEN', NULL, 1, 2, NULL);


-- [REVIEW] SK015346 C++ 开发
-- [REVIEW] SK015347 弱网优化


COMMIT;
-- BATCH: 行业 BOSS-002 互联网 × 职位 搜索开发工程师（职位码: LG-9TVLBMFZW）| 2026-11-29 | 编码区间 MED015017~MED015351 | 来源清单 [960000002]计算机程序设计员国家职业技能标准(职业代码4-04-05-01) [960000005]Java SE 官方文档 [960000006]MySQL 参考手册 [960000009]Redis 官方文档 [960000012]Apache Kafka 官方文档 [960000014]Git 官方文档 [960000015]Linux man 手册 [960000021]Elasticsearch 官方文档 | 覆盖: 新增 3/复用 17 | 缺口: 见 [REVIEW]


INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('TOL015349', 'Elasticsearch 应用', '[]', 'TOOL', NULL, '["LG-9TVLBMFZW"]', 'STANDARD', NULL, 1, 2, '["960000021"]'),

  ('SK015350', '全文检索开发', '[]', 'SKILL', NULL, '["LG-9TVLBMFZW"]', 'STANDARD', NULL, 1, 2, '["960000021"]'),

  ('MED015351', '搜索召回策略', '[]', 'METHOD', NULL, '["LG-9TVLBMFZW","JC-1MG9K2ZU39"]', 'LLM_GEN', NULL, 1, 2, NULL);

-- [REVIEW] MED015351 搜索召回策略

COMMIT;

-- BATCH: 行业 BOSS-002 互联网 × 职位 区块链开发工程师（职位码: HB-1ENAR77IPW）| 2026-11-29 | 编码区间 SK015056~EXP015363 | 来源清单 [960000002]计算机程序设计员国家职业技能标准(职业代码4-04-05-01) [960000003]MDN Web Docs 开发者文档 [960000005]Java SE 官方文档 [960000014]Git 官方文档 [960000024]Ethereum 开发者文档 [960000025]Go 官方文档 | 覆盖: 新增 12/复用 7 | 缺口: 见 [REVIEW]

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)


  ('SK015352', '智能合约开发', '[]', 'SKILL', NULL, '["HB-1ENAR77IPW"]', 'STANDARD', NULL, 1, 2, '["960000024"]'),
  ('SK015353', '密码学基础', '[]', 'SKILL', NULL, '["HB-1ENAR77IPW"]', 'STANDARD', NULL, 1, 2, '["960000024"]'),


  ('SK015355', '区块链架构原理', '[]', 'SKILL', NULL, '["HB-1ENAR77IPW"]', 'STANDARD', NULL, 1, 2, '["960000024"]'),

  ('SK015356', 'Web3 应用开发', '[]', 'SKILL', NULL, '["HB-1ENAR77IPW"]', 'STANDARD', NULL, 1, 2, '["960000024"]'),

  ('SK015357', '链上数据分析', '[]', 'SKILL', NULL, '["HB-1ENAR77IPW"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015358', 'Golang 开发', '["Go"]', 'SKILL', NULL, '["HB-1ENAR77IPW"]', 'STANDARD', NULL, 1, 2, '["960000025"]'),

  ('SK015359', '数字钱包安全', '[]', 'SKILL', NULL, '["HB-1ENAR77IPW"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015360', '跨链技术', '[]', 'SKILL', NULL, '["HB-1ENAR77IPW"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015361', '智能合约安全审计', '[]', 'SKILL', NULL, '["HB-1ENAR77IPW"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015362', 'Token 经济模型', '[]', 'METHOD', NULL, '["HB-1ENAR77IPW"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('EXP015363', '两年区块链开发经验', '[]', 'EXPERIENCE', '{"auto_apply":false}', '["HB-1ENAR77IPW"]', 'LLM_GEN', NULL, 1, 2, NULL);


-- [REVIEW] SK015359 数字钱包安全
-- [REVIEW] SK015360 跨链技术


-- [REVIEW] MED015362 Token 经济模型
-- [REVIEW] EXP015363 两年区块链开发经验


-- BATCH: 行业 BOSS-002 互联网 × 职位 爬虫工程师（职位码: CZ-CT9N7TN1G）| 2026-11-29 | 编码区间 TOL015061~MED015370 | 来源清单 [960000003]MDN Web Docs 开发者文档 [960000006]MySQL 参考手册 [960000007]Docker 官方文档 [960000009]Redis 官方文档 [960000012]Apache Kafka 官方文档 [960000014]Git 官方文档 [960000015]Linux man 手册 [960000018]Python 官方文档 | 覆盖: 新增 7/复用 13 | 缺口: 见 [REVIEW]
START TRANSACTION;


  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES


  ('SK015365', '反爬应对策略', '[]', 'SKILL', NULL, '["CZ-CT9N7TN1G"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015366', '网页解析技术', '[]', 'SKILL', NULL, '["CZ-CT9N7TN1G"]', 'LLM_GEN', NULL, 1, 2, NULL),


  ('SK015368', '分布式采集架构', '[]', 'SKILL', NULL, '["CZ-CT9N7TN1G"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015369', 'JS 逆向分析', '[]', 'SKILL', NULL, '["CZ-CT9N7TN1G"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015370', '数据合规采集', '[]', 'METHOD', NULL, '["CZ-CT9N7TN1G"]', 'LLM_GEN', NULL, 1, 2, NULL);

-- [REVIEW] SK015364 爬虫开发

-- [REVIEW] SK015365 反爬应对策略

-- [REVIEW] SK015366 网页解析技术

-- [REVIEW] SK015367 代理池管理

-- [REVIEW] SK015368 分布式采集架构

-- [REVIEW] SK015369 JS 逆向分析

-- [REVIEW] MED015370 数据合规采集

COMMIT;

-- BATCH: 行业 BOSS-002 互联网 × 职位 商业化产品经理（职位码: 51-1NNE5H48TT）| 2026-11-29 | 编码区间 SK015001~MED015373 | 来源清单 无（LLM_GEN 为主） | 覆盖: 新增 3/复用 18 | 缺口: 见 [REVIEW]

START TRANSACTION;
INSERT INTO kb_skill


VALUES
  ('SK015371', '广告系统理解', '[]', 'SKILL', NULL, '["51-1NNE5H48TT"]', 'LLM_GEN', NULL, 1, 2, NULL),


  ('MED015373', '广告合规审查', '[]', 'METHOD', NULL, '["51-1NNE5H48TT"]', 'LLM_GEN', NULL, 1, 2, NULL);
-- [REVIEW] SK015371 广告系统理解


-- [REVIEW] MED015373 广告合规审查
COMMIT;

-- BATCH: 行业 BOSS-002 互联网 × 职位 海外产品经理（职位码: JC-1L55I15MUM）| 2026-11-29 | 编码区间 SK015001~EXP015380 | 来源清单 无（LLM_GEN 为主） | 覆盖: 新增 7/复用 13 | 缺口: 见 [REVIEW]

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('MED015374', '海外市场本地化', '[]', 'METHOD', NULL, '["JC-1L55I15MUM"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015375', '海外合规', '[]', 'METHOD', NULL, '["JC-1L55I15MUM"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015376', '多语言产品设计', '[]', 'METHOD', NULL, '["JC-1L55I15MUM"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015377', '海外用户洞察', '[]', 'METHOD', NULL, '["JC-1L55I15MUM"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015378', '海外支付接入', '[]', 'SKILL', NULL, '["JC-1L55I15MUM"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015379', '跨时区协作', '[]', 'SKILL', NULL, '["JC-1L55I15MUM"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('EXP015380', '出海产品经验', '[]', 'EXPERIENCE', '{"auto_apply":false}', '["JC-1L55I15MUM"]', 'LLM_GEN', NULL, 1, 2, NULL);

-- [REVIEW] MED015374 海外市场本地化


-- [REVIEW] MED015376 多语言产品设计
-- [REVIEW] MED015377 海外用户洞察


-- [REVIEW] SK015379 跨时区协作

-- [REVIEW] EXP015380 出海产品经验

COMMIT;

-- BATCH: 行业 BOSS-002 互联网 × 职位 搜索产品经理（职位码: JC-1MG9K2ZU39）| 2026-11-29 | 编码区间 SK015001~MED015351 | 来源清单 无（LLM_GEN 为主） | 覆盖: 新增 0/复用 20 | 缺口: 见 [REVIEW]

START TRANSACTION;

COMMIT;

-- BATCH: 行业 BOSS-002 互联网 × 职位 中间件开发工程师（职位码: JC-1HLP1FKKY0）| 2026-11-29 | 编码区间 SK015056~SK015382 | 来源清单 [960000002]计算机程序设计员国家职业技能标准(职业代码4-04-05-01) [960000003]MDN Web Docs 开发者文档 [960000005]Java SE 官方文档 [960000007]Docker 官方文档 [960000009]Redis 官方文档 [960000012]Apache Kafka 官方文档 [960000014]Git 官方文档 [960000015]Linux man 手册 | 覆盖: 新增 2/复用 18 | 缺口: 见 [REVIEW]

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES


  ('SK015382', '开源社区贡献', '[]', 'SKILL', NULL, '["JC-1HLP1FKKY0"]', 'LLM_GEN', NULL, 1, 2, NULL);
-- [REVIEW] SK015381 中间件设计开发


COMMIT;
-- BATCH: 行业 BOSS-002 互联网 × 职位 商业分析师（职位码: JC-24S46GL5UJ）| 2026-11-29 | 编码区间 SK015003~MED015385 | 来源清单 [960000006]MySQL 参考手册 [960000018]Python 官方文档 | 覆盖: 新增 3/复用 17 | 缺口: 见 [REVIEW]


INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK015383', '商业模型分析', '[]', 'SKILL', NULL, '["JC-24S46GL5UJ"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015384', '财务建模基础', '[]', 'SKILL', NULL, '["JC-24S46GL5UJ"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015385', '市场规模测算', '[]', 'METHOD', NULL, '["JC-24S46GL5UJ"]', 'LLM_GEN', NULL, 1, 2, NULL);

-- [REVIEW] SK015383 商业模型分析

-- [REVIEW] SK015384 财务建模基础

-- [REVIEW] MED015385 市场规模测算

COMMIT;

-- BATCH: 行业 BOSS-002 互联网 × 职位 风控策略分析师（职位码: JC-1JMK1FRAXH）| 2026-11-29 | 编码区间 MED015016~EXP015392 | 来源清单 [960000006]MySQL 参考手册 [960000018]Python 官方文档 | 覆盖: 新增 7/复用 12 | 缺口: 见 [REVIEW]

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK015386', '风控规则引擎', '[]', 'SKILL', NULL, '["JC-1JMK1FRAXH"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015387', '反欺诈策略', '[]', 'METHOD', NULL, '["JC-1JMK1FRAXH"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015388', '风控模型', '[]', 'SKILL', NULL, '["JC-1JMK1FRAXH"]', 'LLM_GEN', NULL, 1, 2, NULL),


  ('MED015390', '设备指纹识别', '[]', 'METHOD', NULL, '["JC-1JMK1FRAXH"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015391', '案件调查分析', '[]', 'METHOD', NULL, '["JC-1JMK1FRAXH"]', 'LLM_GEN', NULL, 1, 2, NULL),

-- [REVIEW] SK015386 风控规则引擎

-- [REVIEW] MED015387 反欺诈策略

-- [REVIEW] SK015388 风控模型

-- [REVIEW] MED015389 黑产对抗分析

-- [REVIEW] MED015390 设备指纹识别

-- [REVIEW] MED015391 案件调查分析

-- [REVIEW] EXP015392 两年风控经验

COMMIT;


START TRANSACTION;
INSERT INTO kb_skill


VALUES

  ('SK015393', '大客户开发', '[]', 'SKILL', NULL, '["JC-13X9RAZNYN"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015394', '商务谈判', '[]', 'SKILL', NULL, '["JC-13X9RAZNYN"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015395', '采购决策链分析', '[]', 'METHOD', NULL, '["JC-13X9RAZNYN"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015396', '合同签订管理', '[]', 'SKILL', NULL, '["JC-13X9RAZNYN"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015397', '销售漏斗管理', '[]', 'METHOD', NULL, '["JC-13X9RAZNYN"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015398', '回款跟踪', '[]', 'SKILL', NULL, '["JC-13X9RAZNYN"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015399', 'CRM 系统操作', '[]', 'SKILL', NULL, '["JC-13X9RAZNYN"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015400', '销售目标管理', '[]', 'METHOD', NULL, '["JC-13X9RAZNYN"]', 'LLM_GEN', NULL, 1, 2, NULL),

-- [REVIEW] SK015393 大客户开发
-- [REVIEW] SK015394 商务谈判


-- [REVIEW] SK015396 合同签订管理
-- [REVIEW] MED015397 销售漏斗管理


-- [REVIEW] SK015399 CRM 系统操作
-- [REVIEW] MED015400 销售目标管理


COMMIT;

-- BATCH: 行业 BOSS-002 互联网 × 职位 品牌营销（职位码: JC-SROYFEQPI）| 2026-11-29 | 编码区间 SK015021~MED015406 | 来源清单 无（LLM_GEN 为主） | 覆盖: 新增 5/复用 15 | 缺口: 见 [REVIEW]

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK015402', '品牌策划', '[]', 'SKILL', NULL, '["JC-SROYFEQPI","LI-1IXULH8O1B"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015403', '市场推广执行', '[]', 'SKILL', NULL, '["JC-SROYFEQPI"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015404', '市场调研分析', '[]', 'METHOD', NULL, '["JC-SROYFEQPI"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015405', '营销预算管理', '[]', 'METHOD', NULL, '["JC-SROYFEQPI"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015406', '品牌健康度调研', '[]', 'METHOD', NULL, '["JC-SROYFEQPI"]', 'LLM_GEN', NULL, 1, 2, NULL);

-- [REVIEW] SK015402 品牌策划

-- [REVIEW] SK015403 市场推广执行

-- [REVIEW] MED015404 市场调研分析
-- [REVIEW] MED015405 营销预算管理


COMMIT;
-- BATCH: 行业 BOSS-002 互联网 × 职位 公关专员（职位码: LI-1IXULH8O1B）| 2026-11-29 | 编码区间 SK015021~MED015412 | 来源清单 无（LLM_GEN 为主） | 覆盖: 新增 6/复用 13 | 缺口: 见 [REVIEW]


INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)


  ('SK015407', '媒体关系维护', '[]', 'SKILL', NULL, '["LI-1IXULH8O1B"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015408', '公关稿件撰写', '[]', 'SKILL', NULL, '["LI-1IXULH8O1B"]', 'LLM_GEN', NULL, 1, 2, NULL),


  ('MED015410', '新闻发布会执行', '[]', 'METHOD', NULL, '["LI-1IXULH8O1B"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015411', '媒体资源库管理', '[]', 'SKILL', NULL, '["LI-1IXULH8O1B"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015412', '发稿排期管理', '[]', 'METHOD', NULL, '["LI-1IXULH8O1B"]', 'LLM_GEN', NULL, 1, 2, NULL);

-- [REVIEW] SK015407 媒体关系维护

-- [REVIEW] SK015408 公关稿件撰写

-- [REVIEW] MED015409 危机公关处理

-- [REVIEW] MED015410 新闻发布会执行

-- [REVIEW] SK015411 媒体资源库管理

-- [REVIEW] MED015412 发稿排期管理

COMMIT;

-- BATCH: 行业 BOSS-002 互联网 × 职位 人事招聘专员（职位码: JC-16LVEU863A）| 2026-11-29 | 编码区间 SK015021~MED015428 | 来源清单 无（LLM_GEN 为主） | 覆盖: 新增 16/复用 4 | 缺口: 见 [REVIEW]

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK015413', '技术人才寻访', '[]', 'SKILL', NULL, '["JC-16LVEU863A"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015414', 'JD撰写与简历筛选', '[]', 'SKILL', NULL, '["JC-16LVEU863A"]', 'LLM_GEN', NULL, 1, 2, NULL),


  ('SK015416', '入离职手续管理', '[]', 'SKILL', NULL, '["JC-16LVEU863A"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015417', '招聘渠道运营', '[]', 'SKILL', NULL, '["JC-16LVEU863A"]', 'LLM_GEN', NULL, 1, 2, NULL),


  ('MED015419', '背景调查', '[]', 'METHOD', NULL, '["JC-16LVEU863A"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015420', '雇主品牌传播', '[]', 'SKILL', NULL, '["JC-16LVEU863A"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015421', '面试流程协调', '[]', 'METHOD', NULL, '["JC-16LVEU863A"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015422', '招聘漏斗分析', '[]', 'METHOD', NULL, '["JC-16LVEU863A"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015423', '新员工融入跟进', '[]', 'SKILL', NULL, '["JC-16LVEU863A"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015424', '校园招聘执行', '[]', 'METHOD', NULL, '["JC-16LVEU863A"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015425', '社保公积金办理', '[]', 'SKILL', NULL, '["JC-16LVEU863A"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015426', '劳动合同管理', '[]', 'SKILL', NULL, '["JC-16LVEU863A"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015427', '员工关系维护', '[]', 'SKILL', NULL, '["JC-16LVEU863A"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015428', '人才盘点协助', '[]', 'METHOD', NULL, '["JC-16LVEU863A"]', 'LLM_GEN', NULL, 1, 2, NULL);

-- [REVIEW] SK015413 技术人才寻访

-- [REVIEW] SK015414 JD撰写与简历筛选

-- [REVIEW] SK015415 候选人沟通谈判


-- [REVIEW] SK015417 招聘渠道运营
-- [REVIEW] SK015418 人才库管理


-- [REVIEW] SK015420 雇主品牌传播
-- [REVIEW] MED015421 面试流程协调


-- [REVIEW] SK015423 新员工融入跟进
-- [REVIEW] MED015424 校园招聘执行

-- [REVIEW] SK015425 社保公积金办理

-- [REVIEW] SK015426 劳动合同管理

-- [REVIEW] SK015427 员工关系维护

-- [REVIEW] MED015428 人才盘点协助

COMMIT;

-- BATCH: 行业 BOSS-002 互联网 × 职位 法务（职位码: 51-1SWGSPQL56）| 2026-11-29 | 编码区间 SK015021~SK015442 | 来源清单 无（LLM_GEN 为主） | 覆盖: 新增 14/复用 6 | 缺口: 见 [REVIEW]

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK015429', '合同审查', '[]', 'SKILL', NULL, '["51-1SWGSPQL56"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015430', '用户协议起草', '[]', 'SKILL', NULL, '["51-1SWGSPQL56"]', 'LLM_GEN', NULL, 1, 2, NULL),


  ('SK015432', '劳动法咨询', '[]', 'SKILL', NULL, '["51-1SWGSPQL56"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015433', '诉讼与仲裁处理', '[]', 'SKILL', NULL, '["51-1SWGSPQL56"]', 'LLM_GEN', NULL, 1, 2, NULL),


  ('MED015435', '专利申请流程', '[]', 'METHOD', NULL, '["51-1SWGSPQL56"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015436', '合规培训宣导', '[]', 'METHOD', NULL, '["51-1SWGSPQL56"]', 'LLM_GEN', NULL, 1, 2, NULL),


  ('SK015438', '公司治理合规', '[]', 'SKILL', NULL, '["51-1SWGSPQL56"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015439', '跨境法律协作', '[]', 'SKILL', NULL, '["51-1SWGSPQL56"]', 'LLM_GEN', NULL, 1, 2, NULL),


  ('SK015441', '法务档案管理', '[]', 'SKILL', NULL, '["51-1SWGSPQL56"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015442', '证照资质年审', '[]', 'SKILL', NULL, '["51-1SWGSPQL56"]', 'LLM_GEN', NULL, 1, 2, NULL);


-- [REVIEW] SK015430 用户协议起草
-- [REVIEW] SK015431 隐私政策合规


-- [REVIEW] SK015433 诉讼与仲裁处理
-- [REVIEW] SK015434 知识产权保护


-- [REVIEW] MED015436 合规培训宣导
-- [REVIEW] SK015437 数据合规审查


-- [REVIEW] SK015439 跨境法律协作
-- [REVIEW] SK015440 监管应对

-- [REVIEW] SK015441 法务档案管理

-- [REVIEW] SK015442 证照资质年审

COMMIT;

-- BATCH: 行业 BOSS-002 互联网 × 职位 技术支持工程师（职位码: LI-19TJILTM13）| 2026-11-29 | 编码区间 SK015021~SK015446 | 来源清单 [960000006]MySQL 参考手册 [960000015]Linux man 手册 | 覆盖: 新增 4/复用 16 | 缺口: 见 [REVIEW]

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK015443', '远程技术支持', '[]', 'SKILL', NULL, '["LI-19TJILTM13"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015444', '系统部署指导', '[]', 'SKILL', NULL, '["LI-19TJILTM13"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015445', '版本升级支持', '[]', 'SKILL', NULL, '["LI-19TJILTM13"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015446', '客户培训交付', '[]', 'SKILL', NULL, '["LI-19TJILTM13"]', 'LLM_GEN', NULL, 1, 2, NULL);

-- [REVIEW] SK015443 远程技术支持

-- [REVIEW] SK015444 系统部署指导

-- [REVIEW] SK015445 版本升级支持

-- [REVIEW] SK015446 客户培训交付

COMMIT;

-- BATCH: 行业 BOSS-002 互联网 × 职位 网络工程师（职位码: LI-JLXFDF9B2）| 2026-11-29 | 编码区间 SK015077~SK015455 | 来源清单 [960000003]MDN Web Docs 开发者文档 [960000013]OWASP Web 安全测试指南 [960000015]Linux man 手册 | 覆盖: 新增 9/复用 11 | 缺口: 见 [REVIEW]

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES


  ('SK015448', '网络故障诊断', '[]', 'SKILL', NULL, '["LI-JLXFDF9B2"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015449', 'VPN 组网', '[]', 'SKILL', NULL, '["LI-JLXFDF9B2"]', 'LLM_GEN', NULL, 1, 2, NULL),


  ('SK015451', '无线网络部署', '[]', 'SKILL', NULL, '["LI-JLXFDF9B2"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015452', '网络割接管理', '[]', 'METHOD', NULL, '["LI-JLXFDF9B2"]', 'LLM_GEN', NULL, 1, 2, NULL),


  ('SK015454', '机房管理', '[]', 'SKILL', NULL, '["LI-JLXFDF9B2"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015455', 'IT资产管理', '[]', 'SKILL', NULL, '["LI-JLXFDF9B2"]', 'LLM_GEN', NULL, 1, 2, NULL);


-- [REVIEW] SK015448 网络故障诊断
-- [REVIEW] SK015449 VPN 组网


-- [REVIEW] SK015451 无线网络部署
-- [REVIEW] MED015452 网络割接管理


-- [REVIEW] SK015454 机房管理
-- [REVIEW] SK015455 IT资产管理



-- 来源登记: [998000002] BOSS直聘互联网行业树职位JD经验语料 | 本仓库 | file:docs/知识库/技能库/BOSS/

-- BATCH: 行业 BOSS-002 互联网 × 经验标签补建 | 2026-11-30 | 编码区间 EXP210013~EXP210027 | 新增 15 条 | 来源清单 [998000002] | 覆盖: 15 个职位各1条行业限定L2(带行业/场景限定) | 缺口: 每职位3-8条目标留待后续波次

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('EXP210013', '互联网商业化产品变现经验', '[]', 'EXPERIENCE', '{"scope":"任职于互联网行业相关职位","evidence_criteria":["简历任职记录覆盖互联网商业化产品变现核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["51-1NNE5H48TT"]', 'MINED', NULL, 1, 2, '[998000002]'),

  ('EXP210014', '互联网企业法务合规支持经验', '[]', 'EXPERIENCE', '{"scope":"任职于互联网行业相关职位","evidence_criteria":["简历任职记录覆盖互联网企业法务合规支持核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["51-1SWGSPQL56"]', 'MINED', NULL, 1, 2, '[998000002]'),

  ('EXP210015', '互联网产品助理全流程参与经验', '[]', 'EXPERIENCE', '{"scope":"任职于互联网行业相关职位","evidence_criteria":["简历任职记录覆盖互联网产品助理全流程参与核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["51-SH24542F1"]', 'MINED', NULL, 1, 2, '[998000002]'),

  ('EXP210016', '互联网数据采集爬虫开发经验', '[]', 'EXPERIENCE', '{"scope":"任职于互联网行业相关职位","evidence_criteria":["简历任职记录覆盖互联网数据采集爬虫开发核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["CZ-CT9N7TN1G"]', 'MINED', NULL, 1, 2, '[998000002]'),

  ('EXP210017', '互联网招聘与人才甄选经验', '[]', 'EXPERIENCE', '{"scope":"任职于互联网行业相关职位","evidence_criteria":["简历任职记录覆盖互联网招聘与人才甄选核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-16LVEU863A"]', 'MINED', NULL, 1, 2, '[998000002]'),

  ('EXP210018', '互联网中间件开发与调优经验', '[]', 'EXPERIENCE', '{"scope":"任职于互联网行业相关职位","evidence_criteria":["简历任职记录覆盖互联网中间件开发与调优核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-1HLP1FKKY0"]', 'MINED', NULL, 1, 2, '[998000002]'),

  ('EXP210019', '互联网搜索产品策略迭代经验', '[]', 'EXPERIENCE', '{"scope":"任职于互联网行业相关职位","evidence_criteria":["简历任职记录覆盖互联网搜索产品策略迭代核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-1MG9K2ZU39"]', 'MINED', NULL, 1, 2, '[998000002]'),

  ('EXP210020', '互联网商业数据分析与决策支持经验', '[]', 'EXPERIENCE', '{"scope":"任职于互联网行业相关职位","evidence_criteria":["简历任职记录覆盖互联网商业数据分析与决策支持核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-24S46GL5UJ"]', 'MINED', NULL, 1, 2, '[998000002]'),

  ('EXP210021', '互联网音视频实时传输开发经验', '[]', 'EXPERIENCE', '{"scope":"任职于互联网行业相关职位","evidence_criteria":["简历任职记录覆盖互联网音视频实时传输开发核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-E0GSJBCBE"]', 'MINED', NULL, 1, 2, '[998000002]'),

  ('EXP210022', '互联网品牌营销策划经验', '[]', 'EXPERIENCE', '{"scope":"任职于互联网行业相关职位","evidence_criteria":["简历任职记录覆盖互联网品牌营销策划核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-SROYFEQPI"]', 'MINED', NULL, 1, 2, '[998000002]'),

  ('EXP210023', '互联网搜索系统研发经验', '[]', 'EXPERIENCE', '{"scope":"任职于互联网行业相关职位","evidence_criteria":["简历任职记录覆盖互联网搜索系统研发核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["LG-9TVLBMFZW"]', 'MINED', NULL, 1, 2, '[998000002]'),

  ('EXP210024', '互联网客户技术支持与排障经验', '[]', 'EXPERIENCE', '{"scope":"任职于互联网行业相关职位","evidence_criteria":["简历任职记录覆盖互联网客户技术支持与排障核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["LI-19TJILTM13"]', 'MINED', NULL, 1, 2, '[998000002]'),

  ('EXP210025', '互联网品牌公关传播经验', '[]', 'EXPERIENCE', '{"scope":"任职于互联网行业相关职位","evidence_criteria":["简历任职记录覆盖互联网品牌公关传播核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["LI-1IXULH8O1B"]', 'MINED', NULL, 1, 2, '[998000002]'),

  ('EXP210026', '互联网全栈功能模块交付经验', '[]', 'EXPERIENCE', '{"scope":"任职于互联网行业相关职位","evidence_criteria":["简历任职记录覆盖互联网全栈功能模块交付核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["LI-1VQZL6UMBI"]', 'MINED', NULL, 1, 2, '[998000002]'),

  ('EXP210027', '互联网网络架构与运维经验', '[]', 'EXPERIENCE', '{"scope":"任职于互联网行业相关职位","evidence_criteria":["简历任职记录覆盖互联网网络架构与运维核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["LI-JLXFDF9B2"]', 'MINED', NULL, 1, 2, '[998000002]');


-- [REVIEW] EXP210013 互联网商业化产品变现经验 待人工复核
-- [REVIEW] EXP210014 互联网企业法务合规支持经验 待人工复核


-- [REVIEW] EXP210016 互联网数据采集爬虫开发经验 待人工复核
-- [REVIEW] EXP210017 互联网招聘与人才甄选经验 待人工复核

-- [REVIEW] EXP210018 互联网中间件开发与调优经验 待人工复核

-- [REVIEW] EXP210019 互联网搜索产品策略迭代经验 待人工复核

-- [REVIEW] EXP210020 互联网商业数据分析与决策支持经验 待人工复核

-- [REVIEW] EXP210021 互联网音视频实时传输开发经验 待人工复核

-- [REVIEW] EXP210022 互联网品牌营销策划经验 待人工复核

-- [REVIEW] EXP210023 互联网搜索系统研发经验 待人工复核

-- [REVIEW] EXP210024 互联网客户技术支持与排障经验 待人工复核

-- [REVIEW] EXP210025 互联网品牌公关传播经验 待人工复核

-- [REVIEW] EXP210026 互联网全栈功能模块交付经验 待人工复核

-- [REVIEW] EXP210027 互联网网络架构与运维经验 待人工复核

-- BATCH: 行业 改名修正 | 2026-11-30 | 修复波第5步违规通用词统一改名 | 本批为战役层授权的唯一「改写」例外：违规通用词按第3步⑥命名约束改名（码不变，仅 concept_name 替换），原行已删除，新行如下 | 覆盖: 违规改名 | 缺口: 无
START TRANSACTION;
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('EXP015401', '三年大客户销售经验', '[]', 'EXPERIENCE', '{"auto_apply":false}', '["JC-13X9RAZNYN"]', 'LLM_GEN', NULL, 1, 2, NULL);
COMMIT;
