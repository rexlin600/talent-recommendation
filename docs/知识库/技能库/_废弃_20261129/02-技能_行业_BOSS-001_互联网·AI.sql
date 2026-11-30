-- kb_skill 技能词表批量数据，由词表构建 Agent 追加
SET NAMES utf8mb4;
-- =============================================================
-- 行业 BOSS-001 互联网/AI 技能树 | 2026-11-29 | 由 G1 行业×职能矩阵 Agent G1 构建
-- 结构：行业根节点(1) × 职能格(2) × 技能域(3) × 叶子技能(4)；已对主索引 25087 词条查重，命中即跳过不重复建词
-- 行业码: BOSS-001 | 国标等价: GB-64、GB-65
-- =============================================================
-- BATCH: 行业 BOSS-001 互联网/AI × 职能 行业根节点 | 2026-11-29 | 行业码: BOSS-001、GB-64、GB-65 | 编码区间 SK004814~SK004814 | 来源清单 | 覆盖: 行业技能树根节点 | 缺口: 无
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK004814', '互联网/AI 行业技能域', '["互联网行业技能"]', 'SKILL', NULL, '["研发/技术","产品","运营"]', 'LLM_GEN', NULL, 1, 2, NULL);
COMMIT;
-- [REVIEW] SK004814 互联网/AI 行业技能域 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-001 互联网/AI × 职能 研发-后端与服务端 | 2026-11-29 | 行业码: BOSS-001、GB-64、GB-65 | 编码区间 SK004815~SK004942 | 来源清单
-- [910000093] Alibaba Java 开发手册（P3C 项目） | 阿里巴巴集团 | https://github.com/alibaba/p3c
-- [910000095] Google SRE Book | Google | https://sre.google/sre-book/table-of-contents/ | 覆盖: 服务端语言与运行时/接口协议/存储缓存/消息与调度/微服务治理/高并发稳定性/业务系统模块约150词 | 缺口: JVM 深层调优与特定云厂商专有服务已由批次A覆盖，不重复建词
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK004815', '研发-后端与服务端', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK004814', 2, 2, NULL),
  ('SK004816', '服务端架构与治理', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK004815', 3, 2, NULL),
  ('SK004817', '单体到微服务拆分', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK004816', 4, 2, NULL),
  ('SK004818', '微服务边界划分', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK004816', 4, 2, NULL),
  ('SK004819', '服务网格接入', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK004816', 4, 2, NULL),
  ('SK004820', 'API 网关路由', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK004816', 4, 2, NULL),
  ('SK004821', '统一接入层设计', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK004816', 4, 2, NULL),
  ('SK004822', '负载均衡策略', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK004816', 4, 2, NULL),
  ('SK004823', '服务熔断降级', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK004816', 4, 2, NULL),
  ('SK004824', '舱壁隔离', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK004816', 4, 2, NULL),
  ('SK004825', '优雅停机', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK004816', 4, 2, NULL),
  ('SK004826', '灰度路由', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK004816', 4, 2, NULL),
  ('SK004827', '容量评估', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK004816', 4, 2, NULL),
  ('SK004828', '分布式事务协调', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK004816', 4, 2, NULL),
  ('SK004829', '最终一致性保障', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK004816', 4, 2, NULL),
  ('SK004830', '补偿事务', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK004816', 4, 2, NULL),
  ('SK004831', 'Saga 编排', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK004816', 4, 2, NULL),
  ('SK004832', '配置中心接入', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK004816', 4, 2, NULL),
  ('SK004833', '服务雪崩防护', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK004816', 4, 2, NULL),
  ('SK004834', '超时重试策略', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK004816', 4, 2, NULL),
  ('SK004835', '请求限流算法', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK004816', 4, 2, NULL),
  ('SK004836', '令牌桶限流', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK004816', 4, 2, NULL),
  ('SK004837', '滑动窗口计数', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK004816', 4, 2, NULL),
  ('SK004838', '分布式链路追踪实操', '[]', 'EXPERIENCE', '{"scope":"微服务全链路追踪与问题定位","evidence_criteria":["搭建过 Tracing 体系并接入核心服务","依托链路数据定位过跨服务性能瓶颈"],"exclusions":["仅安装组件未实际使用"],"auto_apply":false}', '["研发/技术"]', 'LLM_GEN', 'SK004816', 4, 2, NULL),
  ('SK004839', '接口协议与服务通信', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK004815', 3, 2, NULL),
  ('SK004840', 'RESTful 接口规范', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK004839', 4, 2, NULL),
  ('SK004841', '接口版本管理', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK004839', 4, 2, NULL),
  ('SK004842', 'OpenAPI 文档化', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK004839', 4, 2, NULL),
  ('SK004843', 'GraphQL 接口聚合', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK004839', 4, 2, NULL),
  ('SK004844', 'gRPC 服务通信', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK004839', 4, 2, NULL),
  ('SK004845', 'Thrift 协议接入', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK004839', 4, 2, NULL),
  ('SK004846', 'Dubbo 服务治理', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK004839', 4, 2, NULL),
  ('SK004847', 'HTTP/2 服务端推送', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK004839', 4, 2, NULL),
  ('SK004848', 'WebSocket 长连接服务', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK004839', 4, 2, NULL),
  ('SK004849', 'Server-Sent Events 推流', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK004839', 4, 2, NULL),
  ('SK004850', '接口幂等令牌', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK004839', 4, 2, NULL),
  ('SK004851', '接口防重提交', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK004839', 4, 2, NULL),
  ('SK004852', '签名鉴权机制', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK004839', 4, 2, NULL),
  ('SK004853', '接口防刷限制', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK004839', 4, 2, NULL),
  ('SK004854', '批量接口合并', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK004839', 4, 2, NULL),
  ('SK004855', '接口字段裁剪', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK004839', 4, 2, NULL),
  ('SK004856', '存储与缓存业务化', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK004815', 3, 2, NULL),
  ('SK004857', '缓存雪崩预防', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK004856', 4, 2, NULL),
  ('SK004858', '热点key探测', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK004856', 4, 2, NULL),
  ('SK004859', '本地缓存与远程缓存混布', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK004856', 4, 2, NULL),
  ('SK004860', '多级缓存一致性', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK004856', 4, 2, NULL),
  ('SK004861', '缓存预热策略', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK004856', 4, 2, NULL),
  ('SK004862', '布隆过滤器拦截', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK004856', 4, 2, NULL),
  ('SK004863', '读写分离路由', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK004856', 4, 2, NULL),
  ('SK004864', '分片键选型', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK004856', 4, 2, NULL);
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK004865', '数据迁移双写', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK004856', 4, 2, NULL),
  ('SK004866', '对象存储分片上传', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK004856', 4, 2, NULL),
  ('SK004867', 'Redis 集群扩容', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK004856', 4, 2, NULL),
  ('SK004868', '慢查询治理论', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK004856', 4, 2, NULL),
  ('SK004869', '索引优化评审', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK004856', 4, 2, NULL),
  ('SK004870', '主从延迟治理', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK004856', 4, 2, NULL),
  ('SK004871', 'Binlog 订阅同步', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK004856', 4, 2, NULL),
  ('SK004872', '单元化改造', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK004856', 4, 2, NULL),
  ('SK004873', 'TTL 策略设计', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK004856', 4, 2, NULL),
  ('SK004874', '大key拆分', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK004856', 4, 2, NULL),
  ('SK004875', '缓存命中率优化', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK004856', 4, 2, NULL),
  ('SK004876', '消息与异步任务', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK004815', 3, 2, NULL),
  ('SK004877', '消息削峰填谷', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK004876', 4, 2, NULL),
  ('SK004878', '死信队列处理', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK004876', 4, 2, NULL),
  ('SK004879', '顺序消息保障', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK004876', 4, 2, NULL),
  ('SK004880', '事务消息回查', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK004876', 4, 2, NULL),
  ('SK004881', '延迟消息投递', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK004876', 4, 2, NULL),
  ('SK004882', '消息积压治理', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK004876', 4, 2, NULL),
  ('SK004883', '消费组再均衡', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK004876', 4, 2, NULL),
  ('SK004884', '分布式定时任务', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK004876', 4, 2, NULL),
  ('SK004885', '任务分片执行', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK004876', 4, 2, NULL),
  ('SK004886', '工作流引擎接入', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK004876', 4, 2, NULL),
  ('SK004887', '异步编排设计', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK004876', 4, 2, NULL),
  ('SK004888', '失败重试策略', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK004876', 4, 2, NULL),
  ('SK004889', '互联网业务服务端模块', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK004815', 3, 2, NULL),
  ('SK004890', '用户中心服务', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK004889', 4, 2, NULL),
  ('SK004891', '账号体系打通', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK004889', 4, 2, NULL),
  ('SK004892', '一站式登录服务', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK004889', 4, 2, NULL),
  ('SK004893', '会员权益服务', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK004889', 4, 2, NULL),
  ('SK004894', '订单中心拆分', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK004889', 4, 2, NULL),
  ('SK004895', '购物车服务', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK004889', 4, 2, NULL),
  ('SK004896', '库存中心服务', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK004889', 4, 2, NULL),
  ('SK004897', '支付回调处理', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK004889', 4, 2, NULL),
  ('SK004898', '对账系统建设', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK004889', 4, 2, NULL),
  ('SK004899', '清结算系统', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK004889', 4, 2, NULL),
  ('SK004900', '优惠券服务', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK004889', 4, 2, NULL),
  ('SK004901', '营销活动引擎', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK004889', 4, 2, NULL),
  ('SK004902', '搜索服务化', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK004889', 4, 2, NULL),
  ('SK004903', '推荐服务化', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK004889', 4, 2, NULL),
  ('SK004904', 'IM 消息服务', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK004889', 4, 2, NULL),
  ('SK004905', '推送服务网关', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK004889', 4, 2, NULL),
  ('SK004906', '短链服务', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK004889', 4, 2, NULL),
  ('SK004907', '二维码服务', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK004889', 4, 2, NULL),
  ('SK004908', '文件服务', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK004889', 4, 2, NULL),
  ('SK004909', '实名认证接入', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK004889', 4, 2, NULL),
  ('SK004910', '风控接口对接', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK004889', 4, 2, NULL),
  ('SK004911', '开放平台接口', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK004889', 4, 2, NULL),
  ('SK004912', 'Webhook 事件推送', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK004889', 4, 2, NULL),
  ('SK004913', 'SaaS 化改造', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK004889', 4, 2, NULL),
  ('SK004914', '白标化输出', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK004889', 4, 2, NULL);
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK004915', '计费系统开发', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK004889', 4, 2, NULL),
  ('SK004916', '配额管理服务', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK004889', 4, 2, NULL),
  ('SK004917', '账户余额体系', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK004889', 4, 2, NULL),
  ('SK004918', '账单分期服务', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK004889', 4, 2, NULL),
  ('SK004919', '资金对账平台', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK004889', 4, 2, NULL),
  ('SK004920', '清分结算规则', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK004889', 4, 2, NULL),
  ('SK004921', '会员等级服务', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK004889', 4, 2, NULL),
  ('SK004922', '成长值体系', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK004889', 4, 2, NULL),
  ('SK004923', '任务积分服务', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK004889', 4, 2, NULL),
  ('SK004924', '签到系统', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK004889', 4, 2, NULL),
  ('SK004925', '服务端性能工程', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK004815', 3, 2, NULL),
  ('SK004926', '接口性能预算', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK004925', 4, 2, NULL),
  ('SK004927', '响应耗时分解', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK004925', 4, 2, NULL),
  ('SK004928', '慢接口定位', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK004925', 4, 2, NULL),
  ('SK004929', '线程池参数调优', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK004925', 4, 2, NULL),
  ('SK004930', '连接池配置优化', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK004925', 4, 2, NULL),
  ('SK004931', '序列化开销优化', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK004925', 4, 2, NULL),
  ('SK004932', 'CPU 热点分析', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK004925', 4, 2, NULL),
  ('SK004933', 'GC 停顿优化', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK004925', 4, 2, NULL),
  ('SK004934', '锁竞争分析', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK004925', 4, 2, NULL),
  ('SK004935', '伪共享规避', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK004925', 4, 2, NULL),
  ('SK004936', '性能回归基线', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK004925', 4, 2, NULL),
  ('SK004937', '全链路耗时监控', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK004925', 4, 2, NULL),
  ('SK004938', '容量水位管理', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK004925', 4, 2, NULL),
  ('SK004939', '弹性扩缩容联动', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK004925', 4, 2, NULL),
  ('SK004940', '压测场景建模', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK004925', 4, 2, NULL),
  ('SK004941', '峰值流量预估', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK004925', 4, 2, NULL),
  ('SK004942', '降级预案演练', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK004925', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK004815 研发-后端与服务端 | LLM_GEN 待人工补充来源
-- [REVIEW] SK004816 服务端架构与治理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK004817 单体到微服务拆分 | LLM_GEN 待人工补充来源
-- [REVIEW] SK004818 微服务边界划分 | LLM_GEN 待人工补充来源
-- [REVIEW] SK004819 服务网格接入 | LLM_GEN 待人工补充来源
-- [REVIEW] SK004820 API 网关路由 | LLM_GEN 待人工补充来源
-- [REVIEW] SK004821 统一接入层设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK004822 负载均衡策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK004823 服务熔断降级 | LLM_GEN 待人工补充来源
-- [REVIEW] SK004824 舱壁隔离 | LLM_GEN 待人工补充来源
-- [REVIEW] SK004825 优雅停机 | LLM_GEN 待人工补充来源
-- [REVIEW] SK004826 灰度路由 | LLM_GEN 待人工补充来源
-- [REVIEW] SK004827 容量评估 | LLM_GEN 待人工补充来源
-- [REVIEW] SK004828 分布式事务协调 | LLM_GEN 待人工补充来源
-- [REVIEW] SK004829 最终一致性保障 | LLM_GEN 待人工补充来源
-- [REVIEW] SK004830 补偿事务 | LLM_GEN 待人工补充来源
-- [REVIEW] SK004831 Saga 编排 | LLM_GEN 待人工补充来源
-- [REVIEW] SK004832 配置中心接入 | LLM_GEN 待人工补充来源
-- [REVIEW] SK004833 服务雪崩防护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK004834 超时重试策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK004835 请求限流算法 | LLM_GEN 待人工补充来源
-- [REVIEW] SK004836 令牌桶限流 | LLM_GEN 待人工补充来源
-- [REVIEW] SK004837 滑动窗口计数 | LLM_GEN 待人工补充来源
-- [REVIEW] SK004838 分布式链路追踪实操 | LLM_GEN 待人工补充来源
-- [REVIEW] SK004839 接口协议与服务通信 | LLM_GEN 待人工补充来源
-- [REVIEW] SK004840 RESTful 接口规范 | LLM_GEN 待人工补充来源
-- [REVIEW] SK004841 接口版本管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK004842 OpenAPI 文档化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK004843 GraphQL 接口聚合 | LLM_GEN 待人工补充来源
-- [REVIEW] SK004844 gRPC 服务通信 | LLM_GEN 待人工补充来源
-- [REVIEW] SK004845 Thrift 协议接入 | LLM_GEN 待人工补充来源
-- [REVIEW] SK004846 Dubbo 服务治理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK004847 HTTP/2 服务端推送 | LLM_GEN 待人工补充来源
-- [REVIEW] SK004848 WebSocket 长连接服务 | LLM_GEN 待人工补充来源
-- [REVIEW] SK004849 Server-Sent Events 推流 | LLM_GEN 待人工补充来源
-- [REVIEW] SK004850 接口幂等令牌 | LLM_GEN 待人工补充来源
-- [REVIEW] SK004851 接口防重提交 | LLM_GEN 待人工补充来源
-- [REVIEW] SK004852 签名鉴权机制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK004853 接口防刷限制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK004854 批量接口合并 | LLM_GEN 待人工补充来源
-- [REVIEW] SK004855 接口字段裁剪 | LLM_GEN 待人工补充来源
-- [REVIEW] SK004856 存储与缓存业务化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK004857 缓存雪崩预防 | LLM_GEN 待人工补充来源
-- [REVIEW] SK004858 热点key探测 | LLM_GEN 待人工补充来源
-- [REVIEW] SK004859 本地缓存与远程缓存混布 | LLM_GEN 待人工补充来源
-- [REVIEW] SK004860 多级缓存一致性 | LLM_GEN 待人工补充来源
-- [REVIEW] SK004861 缓存预热策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK004862 布隆过滤器拦截 | LLM_GEN 待人工补充来源
-- [REVIEW] SK004863 读写分离路由 | LLM_GEN 待人工补充来源
-- [REVIEW] SK004864 分片键选型 | LLM_GEN 待人工补充来源
-- [REVIEW] SK004865 数据迁移双写 | LLM_GEN 待人工补充来源
-- [REVIEW] SK004866 对象存储分片上传 | LLM_GEN 待人工补充来源
-- [REVIEW] SK004867 Redis 集群扩容 | LLM_GEN 待人工补充来源
-- [REVIEW] SK004868 慢查询治理论 | LLM_GEN 待人工补充来源
-- [REVIEW] SK004869 索引优化评审 | LLM_GEN 待人工补充来源
-- [REVIEW] SK004870 主从延迟治理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK004871 Binlog 订阅同步 | LLM_GEN 待人工补充来源
-- [REVIEW] SK004872 单元化改造 | LLM_GEN 待人工补充来源
-- [REVIEW] SK004873 TTL 策略设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK004874 大key拆分 | LLM_GEN 待人工补充来源
-- [REVIEW] SK004875 缓存命中率优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK004876 消息与异步任务 | LLM_GEN 待人工补充来源
-- [REVIEW] SK004877 消息削峰填谷 | LLM_GEN 待人工补充来源
-- [REVIEW] SK004878 死信队列处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK004879 顺序消息保障 | LLM_GEN 待人工补充来源
-- [REVIEW] SK004880 事务消息回查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK004881 延迟消息投递 | LLM_GEN 待人工补充来源
-- [REVIEW] SK004882 消息积压治理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK004883 消费组再均衡 | LLM_GEN 待人工补充来源
-- [REVIEW] SK004884 分布式定时任务 | LLM_GEN 待人工补充来源
-- [REVIEW] SK004885 任务分片执行 | LLM_GEN 待人工补充来源
-- [REVIEW] SK004886 工作流引擎接入 | LLM_GEN 待人工补充来源
-- [REVIEW] SK004887 异步编排设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK004888 失败重试策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK004889 互联网业务服务端模块 | LLM_GEN 待人工补充来源
-- [REVIEW] SK004890 用户中心服务 | LLM_GEN 待人工补充来源
-- [REVIEW] SK004891 账号体系打通 | LLM_GEN 待人工补充来源
-- [REVIEW] SK004892 一站式登录服务 | LLM_GEN 待人工补充来源
-- [REVIEW] SK004893 会员权益服务 | LLM_GEN 待人工补充来源
-- [REVIEW] SK004894 订单中心拆分 | LLM_GEN 待人工补充来源
-- [REVIEW] SK004895 购物车服务 | LLM_GEN 待人工补充来源
-- [REVIEW] SK004896 库存中心服务 | LLM_GEN 待人工补充来源
-- [REVIEW] SK004897 支付回调处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK004898 对账系统建设 | LLM_GEN 待人工补充来源
-- [REVIEW] SK004899 清结算系统 | LLM_GEN 待人工补充来源
-- [REVIEW] SK004900 优惠券服务 | LLM_GEN 待人工补充来源
-- [REVIEW] SK004901 营销活动引擎 | LLM_GEN 待人工补充来源
-- [REVIEW] SK004902 搜索服务化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK004903 推荐服务化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK004904 IM 消息服务 | LLM_GEN 待人工补充来源
-- [REVIEW] SK004905 推送服务网关 | LLM_GEN 待人工补充来源
-- [REVIEW] SK004906 短链服务 | LLM_GEN 待人工补充来源
-- [REVIEW] SK004907 二维码服务 | LLM_GEN 待人工补充来源
-- [REVIEW] SK004908 文件服务 | LLM_GEN 待人工补充来源
-- [REVIEW] SK004909 实名认证接入 | LLM_GEN 待人工补充来源
-- [REVIEW] SK004910 风控接口对接 | LLM_GEN 待人工补充来源
-- [REVIEW] SK004911 开放平台接口 | LLM_GEN 待人工补充来源
-- [REVIEW] SK004912 Webhook 事件推送 | LLM_GEN 待人工补充来源
-- [REVIEW] SK004913 SaaS 化改造 | LLM_GEN 待人工补充来源
-- [REVIEW] SK004914 白标化输出 | LLM_GEN 待人工补充来源
-- [REVIEW] SK004915 计费系统开发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK004916 配额管理服务 | LLM_GEN 待人工补充来源
-- [REVIEW] SK004917 账户余额体系 | LLM_GEN 待人工补充来源
-- [REVIEW] SK004918 账单分期服务 | LLM_GEN 待人工补充来源
-- [REVIEW] SK004919 资金对账平台 | LLM_GEN 待人工补充来源
-- [REVIEW] SK004920 清分结算规则 | LLM_GEN 待人工补充来源
-- [REVIEW] SK004921 会员等级服务 | LLM_GEN 待人工补充来源
-- [REVIEW] SK004922 成长值体系 | LLM_GEN 待人工补充来源
-- [REVIEW] SK004923 任务积分服务 | LLM_GEN 待人工补充来源
-- [REVIEW] SK004924 签到系统 | LLM_GEN 待人工补充来源
-- [REVIEW] SK004925 服务端性能工程 | LLM_GEN 待人工补充来源
-- [REVIEW] SK004926 接口性能预算 | LLM_GEN 待人工补充来源
-- [REVIEW] SK004927 响应耗时分解 | LLM_GEN 待人工补充来源
-- [REVIEW] SK004928 慢接口定位 | LLM_GEN 待人工补充来源
-- [REVIEW] SK004929 线程池参数调优 | LLM_GEN 待人工补充来源
-- [REVIEW] SK004930 连接池配置优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK004931 序列化开销优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK004932 CPU 热点分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK004933 GC 停顿优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK004934 锁竞争分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK004935 伪共享规避 | LLM_GEN 待人工补充来源
-- [REVIEW] SK004936 性能回归基线 | LLM_GEN 待人工补充来源
-- [REVIEW] SK004937 全链路耗时监控 | LLM_GEN 待人工补充来源
-- [REVIEW] SK004938 容量水位管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK004939 弹性扩缩容联动 | LLM_GEN 待人工补充来源
-- [REVIEW] SK004940 压测场景建模 | LLM_GEN 待人工补充来源
-- [REVIEW] SK004941 峰值流量预估 | LLM_GEN 待人工补充来源
-- [REVIEW] SK004942 降级预案演练 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-001 互联网/AI × 职能 研发-前端与Web工程 | 2026-11-29 | 行业码: BOSS-001、GB-64、GB-65 | 编码区间 SK004943~SK005048 | 来源清单
-- [910000094] MDN Web Docs 中文站 Web 技术文档 | Mozilla | https://developer.mozilla.org/zh-CN/docs/Web | 覆盖: Web 平台能力/工程化链路/性能与体验度量/可视化与跨端容器约140词，术语对齐 MDN Web 文档 | 缺口: HTML/CSS/JS 语言基础与无障碍细节已由批次A与 MDN 覆盖，本批聚焦业务工程层
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK004943', '研发-前端与Web工程', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK004814', 2, 2, NULL),
  ('SK004944', '前端工程化链路', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK004943', 3, 2, '[910000094]'),
  ('SK004945', '模块化规范选型', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK004944', 4, 2, '[910000094]'),
  ('SK004946', '打包构建优化', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK004944', 4, 2, '[910000094]'),
  ('SK004947', '构建产物分析', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK004944', 4, 2, '[910000094]'),
  ('SK004948', '按需加载策略', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK004944', 4, 2, '[910000094]'),
  ('SK004949', '代码分割', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK004944', 4, 2, '[910000094]'),
  ('SK004950', '子应用沙箱', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK004944', 4, 2, '[910000094]'),
  ('SK004951', '前端 monorepo', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK004944', 4, 2, '[910000094]'),
  ('SK004952', '依赖版本治理', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK004944', 4, 2, '[910000094]'),
  ('SK004953', 'npm 私有源维护', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK004944', 4, 2, '[910000094]'),
  ('SK004954', 'CI/CD 前端流水线', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK004944', 4, 2, '[910000094]'),
  ('SK004955', '自动化发布提效', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK004944', 4, 2, '[910000094]'),
  ('SK004956', 'Source Map 管理', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK004944', 4, 2, '[910000094]'),
  ('SK004957', '前端监控告警', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK004944', 4, 2, '[910000094]'),
  ('SK004958', '错误上报体系', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK004944', 4, 2, '[910000094]'),
  ('SK004959', '白屏监控', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK004944', 4, 2, '[910000094]'),
  ('SK004960', '卡顿采样分析', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK004944', 4, 2, '[910000094]'),
  ('SK004961', '性能埋点规范', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK004944', 4, 2, '[910000094]'),
  ('SK004962', '前端容器化部署', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK004944', 4, 2, '[910000094]'),
  ('SK004963', 'Mock 服务搭建', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK004944', 4, 2, '[910000094]'),
  ('SK004964', '接口契约测试', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK004944', 4, 2, '[910000094]'),
  ('SK004965', '前端单元测试', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK004944', 4, 2, '[910000094]'),
  ('SK004966', '组件快照测试', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK004944', 4, 2, '[910000094]'),
  ('SK004967', 'E2E 自动化用例', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK004944', 4, 2, '[910000094]'),
  ('SK004968', '视觉回归测试', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK004944', 4, 2, '[910000094]'),
  ('SK004969', '前端代码规范', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK004944', 4, 2, '[910000094]'),
  ('SK004970', 'ESLint 规则定制', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK004944', 4, 2, '[910000094]'),
  ('SK004971', '代码评审清单', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK004944', 4, 2, '[910000094]'),
  ('SK004972', 'Web 性能与体验优化', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK004943', 3, 2, '[910000094]'),
  ('SK004973', '懒加载策略', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK004972', 4, 2, '[910000094]'),
  ('SK004974', '预加载预测', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK004972', 4, 2, '[910000094]'),
  ('SK004975', '资源预连接', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK004972', 4, 2, '[910000094]'),
  ('SK004976', '关键渲染路径优化', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK004972', 4, 2, '[910000094]'),
  ('SK004977', '关键CSS内联', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK004972', 4, 2, '[910000094]'),
  ('SK004978', '字体加载策略', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK004972', 4, 2, '[910000094]'),
  ('SK004979', '图片格式选型', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK004972', 4, 2, '[910000094]'),
  ('SK004980', '响应式图片', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK004972', 4, 2, '[910000094]'),
  ('SK004981', 'WebP 转换', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK004972', 4, 2, '[910000094]'),
  ('SK004982', '视频起播优化', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK004972', 4, 2, '[910000094]'),
  ('SK004983', '长任务拆分', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK004972', 4, 2, '[910000094]'),
  ('SK004984', '主线程调度优化', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK004972', 4, 2, '[910000094]'),
  ('SK004985', '虚拟列表渲染', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK004972', 4, 2, '[910000094]'),
  ('SK004986', '无限滚动优化', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK004972', 4, 2, '[910000094]'),
  ('SK004987', '防抖节流策略', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK004972', 4, 2, '[910000094]'),
  ('SK004988', '内存占用优化', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK004972', 4, 2, '[910000094]'),
  ('SK004989', 'Core Web Vitals 治理', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK004972', 4, 2, '[910000094]'),
  ('SK004990', 'LCP 优化', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK004972', 4, 2, '[910000094]'),
  ('SK004991', 'FID 优化', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK004972', 4, 2, '[910000094]'),
  ('SK004992', 'CLS 布局抖动治理', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK004972', 4, 2, '[910000094]');
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK004993', 'TTFB 优化', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK004972', 4, 2, '[910000094]'),
  ('SK004994', '缓存策略设计', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK004972', 4, 2, '[910000094]'),
  ('SK004995', 'Service Worker 离线缓存', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK004972', 4, 2, '[910000094]'),
  ('SK004996', 'PWA 桌面化', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK004972', 4, 2, '[910000094]'),
  ('SK004997', 'Http 缓存协商', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK004972', 4, 2, '[910000094]'),
  ('SK004998', 'CDN 静态加速', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK004972', 4, 2, '[910000094]'),
  ('SK004999', '资源压缩与混淆', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK004972', 4, 2, '[910000094]'),
  ('SK005000', '带宽成本优化', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK004972', 4, 2, '[910000094]'),
  ('SK005001', 'Web 平台与业务组件', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK004943', 3, 2, NULL),
  ('SK005002', '表单校验体系', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK005001', 4, 2, NULL),
  ('SK005003', '富文本编辑器', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK005001', 4, 2, NULL),
  ('SK005004', '上传组件封装', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK005001', 4, 2, NULL),
  ('SK005005', '文件切片上传', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK005001', 4, 2, NULL),
  ('SK005006', '大文件直传', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK005001', 4, 2, NULL),
  ('SK005007', '扫码登录', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK005001', 4, 2, NULL),
  ('SK005008', '第三方分享组件', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK005001', 4, 2, NULL),
  ('SK005009', '客服聊天窗口', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK005001', 4, 2, NULL),
  ('SK005010', '悬浮球组件', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK005001', 4, 2, NULL),
  ('SK005011', '引导浮层体系', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK005001', 4, 2, NULL),
  ('SK005012', '动效组件开发', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK005001', 4, 2, NULL),
  ('SK005013', '抽奖转盘组件', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK005001', 4, 2, NULL),
  ('SK005014', '红包雨动效', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK005001', 4, 2, NULL),
  ('SK005015', '瀑布流布局', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK005001', 4, 2, NULL),
  ('SK005016', '轮播组件', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK005001', 4, 2, NULL),
  ('SK005017', '瀑布流吸底播放', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK005001', 4, 2, NULL),
  ('SK005018', '画布绘制', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK005001', 4, 2, NULL),
  ('SK005019', 'Canvas 图表开发', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK005001', 4, 2, NULL),
  ('SK005020', 'SVG 动画', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK005001', 4, 2, NULL),
  ('SK005021', '数据大屏开发', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK005001', 4, 2, NULL),
  ('SK005022', '可视化拖拽搭建', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK005001', 4, 2, NULL),
  ('SK005023', '低代码表单引擎', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK005001', 4, 2, NULL),
  ('SK005024', '低代码页面搭建', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK005001', 4, 2, NULL),
  ('SK005025', '页面配置化渲染', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK005001', 4, 2, NULL),
  ('SK005026', '服务端渲染 SSR', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK005001', 4, 2, NULL),
  ('SK005027', '静态站点生成 SSG', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK005001', 4, 2, NULL),
  ('SK005028', '同构渲染', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK005001', 4, 2, NULL),
  ('SK005029', '客户端水合', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK005001', 4, 2, NULL),
  ('SK005030', 'SEO 语义化改造', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK005001', 4, 2, NULL),
  ('SK005031', '前端基础设施与跨端', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK004943', 3, 2, NULL),
  ('SK005032', '小程序框架开发', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK005031', 4, 2, NULL),
  ('SK005033', '小程序分包加载', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK005031', 4, 2, NULL),
  ('SK005034', '小程序审核适配', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK005031', 4, 2, NULL),
  ('SK005035', 'H5 容器桥接', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK005031', 4, 2, NULL),
  ('SK005036', 'JSBridge 协议设计', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK005031', 4, 2, NULL),
  ('SK005037', '混合开发容器', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK005031', 4, 2, NULL),
  ('SK005038', 'Native 模块桥接', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK005031', 4, 2, NULL),
  ('SK005039', '跨端 UI 一致性', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK005031', 4, 2, NULL),
  ('SK005040', '多端代码复用', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK005031', 4, 2, NULL),
  ('SK005041', '条件编译适配', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK005031', 4, 2, NULL),
  ('SK005042', '终端能力探测', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK005031', 4, 2, NULL);
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK005043', '前端灰度发布', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK005031', 4, 2, NULL),
  ('SK005044', 'AB 实验前端接入', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK005031', 4, 2, NULL),
  ('SK005045', '版本回滚机制', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK005031', 4, 2, NULL),
  ('SK005046', '前端降级方案', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK005031', 4, 2, NULL),
  ('SK005047', '异常兜底页', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK005031', 4, 2, NULL),
  ('SK005048', '首屏骨架屏', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK005031', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK004943 研发-前端与Web工程 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005001 Web 平台与业务组件 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005002 表单校验体系 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005003 富文本编辑器 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005004 上传组件封装 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005005 文件切片上传 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005006 大文件直传 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005007 扫码登录 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005008 第三方分享组件 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005009 客服聊天窗口 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005010 悬浮球组件 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005011 引导浮层体系 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005012 动效组件开发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005013 抽奖转盘组件 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005014 红包雨动效 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005015 瀑布流布局 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005016 轮播组件 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005017 瀑布流吸底播放 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005018 画布绘制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005019 Canvas 图表开发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005020 SVG 动画 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005021 数据大屏开发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005022 可视化拖拽搭建 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005023 低代码表单引擎 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005024 低代码页面搭建 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005025 页面配置化渲染 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005026 服务端渲染 SSR | LLM_GEN 待人工补充来源
-- [REVIEW] SK005027 静态站点生成 SSG | LLM_GEN 待人工补充来源
-- [REVIEW] SK005028 同构渲染 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005029 客户端水合 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005030 SEO 语义化改造 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005031 前端基础设施与跨端 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005032 小程序框架开发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005033 小程序分包加载 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005034 小程序审核适配 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005035 H5 容器桥接 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005036 JSBridge 协议设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005037 混合开发容器 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005038 Native 模块桥接 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005039 跨端 UI 一致性 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005040 多端代码复用 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005041 条件编译适配 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005042 终端能力探测 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005043 前端灰度发布 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005044 AB 实验前端接入 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005045 版本回滚机制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005046 前端降级方案 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005047 异常兜底页 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005048 首屏骨架屏 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-001 互联网/AI × 职能 研发-移动端开发 | 2026-11-29 | 行业码: BOSS-001、GB-64、GB-65 | 编码区间 SK005049~SK005158 | 来源清单
-- [910000092] 第56次中国互联网络发展状况统计报告 | 中国互联网络信息中心 | https://www.cnnic.net.cn/NMediaFile/2025/0730/MAIN1753846666507QEK67ZS9DH.pdf | 覆盖: iOS/Android 工程与框架/性能与包体/推送与音视频/合规适配约130词，口径对齐 CNNIC 移动互联网业务分类 | 缺口: 原生语言语法级内容已由批次A覆盖，本批聚焦移动业务工程与合规
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK005049', '研发-移动端开发', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK004814', 2, 2, NULL),
  ('SK005050', '移动工程与架构', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK005049', 3, 2, NULL),
  ('SK005051', '组件化改造', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK005050', 4, 2, NULL),
  ('SK005052', '模块解耦', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK005050', 4, 2, NULL),
  ('SK005053', '路由框架', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK005050', 4, 2, NULL),
  ('SK005054', '页面路由跳转协议', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK005050', 4, 2, NULL),
  ('SK005055', '热更新机制', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK005050', 4, 2, NULL),
  ('SK005056', '动态化容器', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK005050', 4, 2, NULL),
  ('SK005057', '插件化框架', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK005050', 4, 2, NULL),
  ('SK005058', '混合栈管理', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK005050', 4, 2, NULL),
  ('SK005059', 'WebView 性能调优', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK005050', 4, 2, NULL),
  ('SK005060', 'Native 与 H5 通信', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK005050', 4, 2, NULL),
  ('SK005061', '离线包机制', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK005050', 4, 2, NULL),
  ('SK005062', '预渲染优化', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK005050', 4, 2, NULL),
  ('SK005063', '依赖注入实践', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK005050', 4, 2, NULL),
  ('SK005064', '模块接口下沉', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK005050', 4, 2, NULL),
  ('SK005065', '公共库沉淀', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK005050', 4, 2, NULL),
  ('SK005066', '二方包管理', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK005050', 4, 2, NULL),
  ('SK005067', '崩溃防护 SDK', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK005050', 4, 2, NULL),
  ('SK005068', '单元测试适配', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK005050', 4, 2, NULL),
  ('SK005069', '多渠道打包', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK005050', 4, 2, NULL),
  ('SK005070', '渠道号统计', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK005050', 4, 2, NULL),
  ('SK005071', '内测分发', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK005050', 4, 2, NULL),
  ('SK005072', '灰度放量策略', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK005050', 4, 2, NULL),
  ('SK005073', '强制更新策略', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK005050', 4, 2, NULL),
  ('SK005074', '版本兼容管理', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK005050', 4, 2, NULL),
  ('SK005075', '移动性能与稳定性', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK005049', 3, 2, NULL),
  ('SK005076', '启动耗时优化', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK005075', 4, 2, NULL),
  ('SK005077', '冷启动优化', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK005075', 4, 2, NULL),
  ('SK005078', '首帧渲染优化', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK005075', 4, 2, NULL),
  ('SK005079', '帧率稳定性治理', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK005075', 4, 2, NULL),
  ('SK005080', '掉帧卡顿分析', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK005075', 4, 2, NULL),
  ('SK005081', '内存占用治理', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK005075', 4, 2, NULL),
  ('SK005082', '包体积优化', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK005075', 4, 2, NULL),
  ('SK005083', '资源压缩瘦身', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK005075', 4, 2, NULL),
  ('SK005084', '代码混淆裁剪', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK005075', 4, 2, NULL),
  ('SK005085', '无用资源清理', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK005075', 4, 2, NULL),
  ('SK005086', '动态下发资源', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK005075', 4, 2, NULL),
  ('SK005087', '耗电优化', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK005075', 4, 2, NULL),
  ('SK005088', '网络耗时优化', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK005075', 4, 2, NULL),
  ('SK005089', '弱网优化策略', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK005075', 4, 2, NULL),
  ('SK005090', '请求合并', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK005075', 4, 2, NULL),
  ('SK005091', '图片压缩策略', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK005075', 4, 2, NULL),
  ('SK005092', '崩溃率治理', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK005075', 4, 2, NULL),
  ('SK005093', 'ANR 治理', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK005075', 4, 2, NULL),
  ('SK005094', '卡死监控', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK005075', 4, 2, NULL),
  ('SK005095', '异常上报聚合', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK005075', 4, 2, NULL),
  ('SK005096', '符号表还原', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK005075', 4, 2, NULL),
  ('SK005097', '用户反馈定位', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK005075', 4, 2, NULL),
  ('SK005098', '机型适配矩阵', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK005075', 4, 2, NULL);
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK005099', '系统版本适配', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK005075', 4, 2, NULL),
  ('SK005100', '刘海屏适配', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK005075', 4, 2, NULL),
  ('SK005101', '折叠屏适配', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK005075', 4, 2, NULL),
  ('SK005102', '深色模式适配', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK005075', 4, 2, NULL),
  ('SK005103', '权限最小化适配', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK005075', 4, 2, NULL),
  ('SK005104', '移动业务能力集成', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK005049', 3, 2, NULL),
  ('SK005105', '推送通道集成', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK005104', 4, 2, NULL),
  ('SK005106', '厂商推送适配', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK005104', 4, 2, NULL),
  ('SK005107', '应用内消息', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK005104', 4, 2, NULL),
  ('SK005108', '角标管理', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK005104', 4, 2, NULL),
  ('SK005109', '深链跳转', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK005104', 4, 2, NULL),
  ('SK005110', 'Deferred Deep Link', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK005104', 4, 2, NULL),
  ('SK005111', '应用内购买', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK005104', 4, 2, NULL),
  ('SK005112', '订阅收据校验', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK005104', 4, 2, NULL),
  ('SK005113', '支付 SDK 集成', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK005104', 4, 2, NULL),
  ('SK005114', '登录 SDK 接入', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK005104', 4, 2, NULL),
  ('SK005115', '分享 SDK 接入', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK005104', 4, 2, NULL),
  ('SK005116', '地图定位集成', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK005104', 4, 2, NULL),
  ('SK005117', '蓝牙能力接入', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK005104', 4, 2, NULL),
  ('SK005118', '扫码能力封装', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK005104', 4, 2, NULL),
  ('SK005119', '相机调用封装', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK005104', 4, 2, NULL),
  ('SK005120', '相册权限管理', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK005104', 4, 2, NULL),
  ('SK005121', '生物识别解锁', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK005104', 4, 2, NULL),
  ('SK005122', '安全键盘', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK005104', 4, 2, NULL),
  ('SK005123', '设备指纹采集', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK005104', 4, 2, NULL),
  ('SK005124', 'IDFA 隐私适配', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK005104', 4, 2, NULL),
  ('SK005125', '剪贴板合规', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK005104', 4, 2, NULL),
  ('SK005126', '传感器数据接入', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK005104', 4, 2, NULL),
  ('SK005127', '步数能力接入', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK005104', 4, 2, NULL),
  ('SK005128', '桌面小组件', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK005104', 4, 2, NULL),
  ('SK005129', '快捷方式配置', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK005104', 4, 2, NULL),
  ('SK005130', '语音能力接入', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK005104', 4, 2, NULL),
  ('SK005131', 'AR 能力接入', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK005104', 4, 2, NULL),
  ('SK005132', '直播拉流播放', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK005104', 4, 2, NULL),
  ('SK005133', '连麦互动', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK005104', 4, 2, NULL),
  ('SK005134', '屏幕共享采集', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK005104', 4, 2, NULL),
  ('SK005135', '短视频拍摄', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK005104', 4, 2, NULL),
  ('SK005136', '美颜滤镜集成', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK005104', 4, 2, NULL),
  ('SK005137', '贴纸动效', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK005104', 4, 2, NULL),
  ('SK005138', '音频混音', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK005104', 4, 2, NULL),
  ('SK005139', '卡顿音画同步', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK005104', 4, 2, NULL),
  ('SK005140', '移动合规与商店运营', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK005049', 3, 2, NULL),
  ('SK005141', '隐私政策弹窗', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK005140', 4, 2, NULL),
  ('SK005142', '权限申请话术', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK005140', 4, 2, NULL),
  ('SK005143', '个保法合规适配', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK005140', 4, 2, NULL),
  ('SK005144', '算法备案适配', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK005140', 4, 2, NULL),
  ('SK005145', '应用商店提审', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK005140', 4, 2, NULL),
  ('SK005146', '商店驳回应对', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK005140', 4, 2, NULL),
  ('SK005147', '热更新合规边界', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK005140', 4, 2, NULL),
  ('SK005148', '采集行为说明', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK005140', 4, 2, NULL);
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK005149', 'SDK 清单披露', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK005140', 4, 2, NULL),
  ('SK005150', '账号注销流程', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK005140', 4, 2, NULL),
  ('SK005151', '未成年人模式', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK005140', 4, 2, NULL),
  ('SK005152', '防沉迷适配', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK005140', 4, 2, NULL),
  ('SK005153', '内容分级适配', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK005140', 4, 2, NULL),
  ('SK005154', '支付合规适配', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK005140', 4, 2, NULL),
  ('SK005155', '虚拟货币合规', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK005140', 4, 2, NULL),
  ('SK005156', '订阅取消引导', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK005140', 4, 2, NULL),
  ('SK005157', '评分引导策略', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK005140', 4, 2, NULL),
  ('SK005158', '版本灰度合规', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK005140', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK005049 研发-移动端开发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005050 移动工程与架构 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005051 组件化改造 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005052 模块解耦 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005053 路由框架 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005054 页面路由跳转协议 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005055 热更新机制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005056 动态化容器 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005057 插件化框架 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005058 混合栈管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005059 WebView 性能调优 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005060 Native 与 H5 通信 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005061 离线包机制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005062 预渲染优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005063 依赖注入实践 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005064 模块接口下沉 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005065 公共库沉淀 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005066 二方包管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005067 崩溃防护 SDK | LLM_GEN 待人工补充来源
-- [REVIEW] SK005068 单元测试适配 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005069 多渠道打包 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005070 渠道号统计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005071 内测分发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005072 灰度放量策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005073 强制更新策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005074 版本兼容管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005075 移动性能与稳定性 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005076 启动耗时优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005077 冷启动优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005078 首帧渲染优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005079 帧率稳定性治理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005080 掉帧卡顿分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005081 内存占用治理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005082 包体积优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005083 资源压缩瘦身 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005084 代码混淆裁剪 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005085 无用资源清理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005086 动态下发资源 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005087 耗电优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005088 网络耗时优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005089 弱网优化策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005090 请求合并 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005091 图片压缩策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005092 崩溃率治理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005093 ANR 治理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005094 卡死监控 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005095 异常上报聚合 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005096 符号表还原 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005097 用户反馈定位 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005098 机型适配矩阵 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005099 系统版本适配 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005100 刘海屏适配 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005101 折叠屏适配 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005102 深色模式适配 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005103 权限最小化适配 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005104 移动业务能力集成 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005105 推送通道集成 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005106 厂商推送适配 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005107 应用内消息 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005108 角标管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005109 深链跳转 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005110 Deferred Deep Link | LLM_GEN 待人工补充来源
-- [REVIEW] SK005111 应用内购买 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005112 订阅收据校验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005113 支付 SDK 集成 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005114 登录 SDK 接入 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005115 分享 SDK 接入 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005116 地图定位集成 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005117 蓝牙能力接入 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005118 扫码能力封装 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005119 相机调用封装 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005120 相册权限管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005121 生物识别解锁 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005122 安全键盘 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005123 设备指纹采集 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005124 IDFA 隐私适配 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005125 剪贴板合规 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005126 传感器数据接入 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005127 步数能力接入 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005128 桌面小组件 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005129 快捷方式配置 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005130 语音能力接入 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005131 AR 能力接入 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005132 直播拉流播放 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005133 连麦互动 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005134 屏幕共享采集 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005135 短视频拍摄 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005136 美颜滤镜集成 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005137 贴纸动效 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005138 音频混音 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005139 卡顿音画同步 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005140 移动合规与商店运营 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005141 隐私政策弹窗 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005142 权限申请话术 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005143 个保法合规适配 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005144 算法备案适配 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005145 应用商店提审 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005146 商店驳回应对 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005147 热更新合规边界 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005148 采集行为说明 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005149 SDK 清单披露 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005150 账号注销流程 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005151 未成年人模式 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005152 防沉迷适配 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005153 内容分级适配 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005154 支付合规适配 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005155 虚拟货币合规 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005156 订阅取消引导 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005157 评分引导策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005158 版本灰度合规 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-001 互联网/AI × 职能 研发-测试与质量保障 | 2026-11-29 | 行业码: BOSS-001、GB-64、GB-65 | 编码区间 SK005159~SK005259 | 来源清单
-- [910000092] 第56次中国互联网络发展状况统计报告 | 中国互联网络信息中心 | https://www.cnnic.net.cn/NMediaFile/2025/0730/MAIN1753846666507QEK67ZS9DH.pdf | 覆盖: 测试设计/自动化/接口与性能/专项测试/线上质量约120词 | 缺口: 测试理论基础已由批次A对齐 ISTQB/国家职业标准，本批聚焦互联网业务化测试场景
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK005159', '研发-测试与质量保障', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK004814', 2, 2, NULL),
  ('SK005160', '测试设计与业务用例', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK005159', 3, 2, NULL),
  ('SK005161', '需求可测性评审', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK005160', 4, 2, NULL),
  ('SK005162', '测试点拆解', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK005160', 4, 2, NULL),
  ('SK005163', '业务流程测试', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK005160', 4, 2, NULL),
  ('SK005164', '状态机测试', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK005160', 4, 2, NULL),
  ('SK005165', '场景法用例', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK005160', 4, 2, NULL),
  ('SK005166', '边界值业务化', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK005160', 4, 2, NULL),
  ('SK005167', '异常流测试', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK005160', 4, 2, NULL),
  ('SK005168', '兼容性测试方案', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK005160', 4, 2, NULL),
  ('SK005169', '机型覆盖策略', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK005160', 4, 2, NULL),
  ('SK005170', '分辨率适配测试', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK005160', 4, 2, NULL),
  ('SK005171', '断网重连测试', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK005160', 4, 2, NULL),
  ('SK005172', '多端一致性测试', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK005160', 4, 2, NULL),
  ('SK005173', '双端行为对比', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK005160', 4, 2, NULL),
  ('SK005174', '回归用例集维护', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK005160', 4, 2, NULL),
  ('SK005175', '冒烟用例筛选', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK005160', 4, 2, NULL),
  ('SK005176', '核心链路用例', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK005160', 4, 2, NULL),
  ('SK005177', '资金安全用例', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK005160', 4, 2, NULL),
  ('SK005178', '营销活动测试', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK005160', 4, 2, NULL),
  ('SK005179', '优惠叠加测试', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK005160', 4, 2, NULL),
  ('SK005180', '并发下单测试', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK005160', 4, 2, NULL),
  ('SK005181', '库存超卖测试', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK005160', 4, 2, NULL),
  ('SK005182', '支付失败补偿测试', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK005160', 4, 2, NULL),
  ('SK005183', '退款流程测试', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK005160', 4, 2, NULL),
  ('SK005184', '账号风控测试', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK005160', 4, 2, NULL),
  ('SK005185', '权限矩阵测试', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK005160', 4, 2, NULL),
  ('SK005186', '内容合规测试', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK005160', 4, 2, NULL),
  ('SK005187', '举报流程测试', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK005160', 4, 2, NULL),
  ('SK005188', '青少年模式测试', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK005160', 4, 2, NULL),
  ('SK005189', '推送触达测试', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK005160', 4, 2, NULL),
  ('SK005190', '自动化与工具链', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK005159', 3, 2, NULL),
  ('SK005191', '断言库封装', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK005190', 4, 2, NULL),
  ('SK005192', '数据工厂构造', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK005190', 4, 2, NULL),
  ('SK005193', '测试环境治理', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK005190', 4, 2, NULL),
  ('SK005194', '测试数据隔离', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK005190', 4, 2, NULL),
  ('SK005195', 'Mock 平台', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK005190', 4, 2, NULL),
  ('SK005196', '录制回放用例', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK005190', 4, 2, NULL),
  ('SK005197', 'UI 自动化框架', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK005190', 4, 2, NULL),
  ('SK005198', '控件定位策略', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK005190', 4, 2, NULL),
  ('SK005199', '用例分层设计', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK005190', 4, 2, NULL),
  ('SK005200', '并行执行调度', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK005190', 4, 2, NULL),
  ('SK005201', '失败重跑机制', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK005190', 4, 2, NULL),
  ('SK005202', '用例稳定性治理', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK005190', 4, 2, NULL),
  ('SK005203', '测试报告度量', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK005190', 4, 2, NULL),
  ('SK005204', '自动化覆盖率统计', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK005190', 4, 2, NULL),
  ('SK005205', '变更影响分析', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK005190', 4, 2, NULL),
  ('SK005206', '快照比对', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK005190', 4, 2, NULL),
  ('SK005207', '移动自动化平台', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK005190', 4, 2, NULL),
  ('SK005208', '云真机调度', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK005190', 4, 2, NULL);
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK005209', '群控脚本', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK005190', 4, 2, NULL),
  ('SK005210', '稳定性 Monkey 测试', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK005190', 4, 2, NULL),
  ('SK005211', '专项与性能测试', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK005159', 3, 2, NULL),
  ('SK005212', '性能压测方案', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK005211', 4, 2, NULL),
  ('SK005213', '基准压测', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK005211', 4, 2, NULL),
  ('SK005214', '峰值压测', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK005211', 4, 2, NULL),
  ('SK005215', '浪涌压测', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK005211', 4, 2, NULL),
  ('SK005216', '稳定性长跑', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK005211', 4, 2, NULL),
  ('SK005217', '内存泄漏专项', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK005211', 4, 2, NULL),
  ('SK005218', '耗电专项测试', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK005211', 4, 2, NULL),
  ('SK005219', '流量消耗测试', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK005211', 4, 2, NULL),
  ('SK005220', '启动时长测试', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK005211', 4, 2, NULL),
  ('SK005221', '滑动流畅度测试', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK005211', 4, 2, NULL),
  ('SK005222', '弱网对抗测试', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK005211', 4, 2, NULL),
  ('SK005223', '安全测试用例', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK005211', 4, 2, NULL),
  ('SK005224', '越权测试', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK005211', 4, 2, NULL),
  ('SK005225', 'SQL 注入用例', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK005211', 4, 2, NULL),
  ('SK005226', '接口敏感信息扫描', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK005211', 4, 2, NULL),
  ('SK005227', 'App 加固验证', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK005211', 4, 2, NULL),
  ('SK005228', '防抓包验证', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK005211', 4, 2, NULL),
  ('SK005229', '反外挂测试', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK005211', 4, 2, NULL),
  ('SK005230', '协议破解对抗', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK005211', 4, 2, NULL),
  ('SK005231', '兼容性自动化', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK005211', 4, 2, NULL),
  ('SK005232', '灰度验证方案', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK005211', 4, 2, NULL),
  ('SK005233', 'AB 实验验证', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK005211', 4, 2, NULL),
  ('SK005234', '数据口径校验', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK005211', 4, 2, NULL),
  ('SK005235', '推送链路验证', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK005211', 4, 2, NULL),
  ('SK005236', '直播链路测试', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK005211', 4, 2, NULL),
  ('SK005237', '连麦质量测试', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK005211', 4, 2, NULL),
  ('SK005238', '支付链路测试', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK005211', 4, 2, NULL),
  ('SK005239', '对账一致性验证', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK005211', 4, 2, NULL),
  ('SK005240', '优惠券链路测试', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK005211', 4, 2, NULL),
  ('SK005241', '库存链路测试', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK005211', 4, 2, NULL),
  ('SK005242', '线上质量与召回', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK005159', 3, 2, NULL),
  ('SK005243', '线上问题应急', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK005242', 4, 2, NULL),
  ('SK005244', '故障工单流转', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK005242', 4, 2, NULL),
  ('SK005245', '问题定级定责', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK005242', 4, 2, NULL),
  ('SK005246', '舆情问题响应', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK005242', 4, 2, NULL),
  ('SK005247', '用户反馈归因', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK005242', 4, 2, NULL),
  ('SK005248', '崩溃聚类分析', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK005242', 4, 2, NULL),
  ('SK005249', '灰度问题拦截', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK005242', 4, 2, NULL),
  ('SK005250', '版本回退决策', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK005242', 4, 2, NULL),
  ('SK005251', '热修复验证', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK005242', 4, 2, NULL),
  ('SK005252', '发布准入检查', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK005242', 4, 2, NULL),
  ('SK005253', '用例资产沉淀', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK005242', 4, 2, NULL),
  ('SK005254', '缺陷根因分析', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK005242', 4, 2, NULL),
  ('SK005255', '缺陷逃逸分析', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK005242', 4, 2, NULL),
  ('SK005256', '质量度量看板', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK005242', 4, 2, NULL),
  ('SK005257', '测试左移实践', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK005242', 4, 2, NULL),
  ('SK005258', '研发自测规范', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK005242', 4, 2, NULL);
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK005259', '提测准入标准', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK005242', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK005159 研发-测试与质量保障 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005160 测试设计与业务用例 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005161 需求可测性评审 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005162 测试点拆解 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005163 业务流程测试 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005164 状态机测试 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005165 场景法用例 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005166 边界值业务化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005167 异常流测试 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005168 兼容性测试方案 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005169 机型覆盖策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005170 分辨率适配测试 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005171 断网重连测试 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005172 多端一致性测试 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005173 双端行为对比 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005174 回归用例集维护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005175 冒烟用例筛选 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005176 核心链路用例 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005177 资金安全用例 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005178 营销活动测试 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005179 优惠叠加测试 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005180 并发下单测试 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005181 库存超卖测试 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005182 支付失败补偿测试 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005183 退款流程测试 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005184 账号风控测试 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005185 权限矩阵测试 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005186 内容合规测试 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005187 举报流程测试 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005188 青少年模式测试 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005189 推送触达测试 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005190 自动化与工具链 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005191 断言库封装 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005192 数据工厂构造 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005193 测试环境治理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005194 测试数据隔离 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005195 Mock 平台 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005196 录制回放用例 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005197 UI 自动化框架 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005198 控件定位策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005199 用例分层设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005200 并行执行调度 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005201 失败重跑机制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005202 用例稳定性治理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005203 测试报告度量 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005204 自动化覆盖率统计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005205 变更影响分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005206 快照比对 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005207 移动自动化平台 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005208 云真机调度 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005209 群控脚本 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005210 稳定性 Monkey 测试 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005211 专项与性能测试 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005212 性能压测方案 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005213 基准压测 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005214 峰值压测 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005215 浪涌压测 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005216 稳定性长跑 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005217 内存泄漏专项 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005218 耗电专项测试 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005219 流量消耗测试 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005220 启动时长测试 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005221 滑动流畅度测试 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005222 弱网对抗测试 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005223 安全测试用例 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005224 越权测试 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005225 SQL 注入用例 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005226 接口敏感信息扫描 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005227 App 加固验证 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005228 防抓包验证 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005229 反外挂测试 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005230 协议破解对抗 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005231 兼容性自动化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005232 灰度验证方案 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005233 AB 实验验证 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005234 数据口径校验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005235 推送链路验证 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005236 直播链路测试 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005237 连麦质量测试 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005238 支付链路测试 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005239 对账一致性验证 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005240 优惠券链路测试 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005241 库存链路测试 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005242 线上质量与召回 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005243 线上问题应急 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005244 故障工单流转 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005245 问题定级定责 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005246 舆情问题响应 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005247 用户反馈归因 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005248 崩溃聚类分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005249 灰度问题拦截 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005250 版本回退决策 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005251 热修复验证 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005252 发布准入检查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005253 用例资产沉淀 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005254 缺陷根因分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005255 缺陷逃逸分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005256 质量度量看板 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005257 测试左移实践 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005258 研发自测规范 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005259 提测准入标准 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-001 互联网/AI × 职能 研发-运维与站点可靠性 | 2026-11-29 | 行业码: BOSS-001、GB-64、GB-65 | 编码区间 SK005260~SK005337 | 来源清单
-- [910000095] Google SRE Book | Google | https://sre.google/sre-book/table-of-contents/ | 覆盖: 发布与编排/可观测/稳定性与应急/成本与效率约120词，方法对齐 Google SRE 手册 | 缺口: Linux 基础与脚本语言细节已由批次A覆盖，本批聚焦平台化与稳定性实践
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK005260', '研发-运维与站点可靠性', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK004814', 2, 2, NULL),
  ('SK005261', '发布与变更管理业务域', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK005260', 3, 2, '[910000095]'),
  ('SK005262', '发布流水线编排', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK005261', 4, 2, '[910000095]'),
  ('SK005263', '镜像构建优化', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK005261', 4, 2, '[910000095]'),
  ('SK005264', '分层缓存加速', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK005261', 4, 2, '[910000095]'),
  ('SK005265', '蓝绿发布', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK005261', 4, 2, '[910000095]'),
  ('SK005266', '滚动发布', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK005261', 4, 2, '[910000095]'),
  ('SK005267', '金丝雀发布', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK005261', 4, 2, '[910000095]'),
  ('SK005268', '发布门禁', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK005261', 4, 2, '[910000095]'),
  ('SK005269', '变更封网管理', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK005261', 4, 2, '[910000095]'),
  ('SK005270', '变更审批流', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK005261', 4, 2, '[910000095]'),
  ('SK005271', '回滚预案', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK005261', 4, 2, '[910000095]'),
  ('SK005272', '配置变更管控', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK005261', 4, 2, '[910000095]'),
  ('SK005273', 'SQL 变更审核', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK005261', 4, 2, '[910000095]'),
  ('SK005274', '大表变更策略', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK005261', 4, 2, '[910000095]'),
  ('SK005275', '发布窗口管理', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK005261', 4, 2, '[910000095]'),
  ('SK005276', '发布冲突检测', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK005261', 4, 2, '[910000095]'),
  ('SK005277', '多环境管理', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK005261', 4, 2, '[910000095]'),
  ('SK005278', '可观测体系', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK005260', 3, 2, '[910000095]'),
  ('SK005279', '指标体系设计', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK005278', 4, 2, '[910000095]'),
  ('SK005280', '监控大盘搭建', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK005278', 4, 2, '[910000095]'),
  ('SK005281', '业务大盘', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK005278', 4, 2, '[910000095]'),
  ('SK005282', '黄金指标监控', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK005278', 4, 2, '[910000095]'),
  ('SK005283', '日志采集规范', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK005278', 4, 2, '[910000095]'),
  ('SK005284', '日志结构化', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK005278', 4, 2, '[910000095]'),
  ('SK005285', '采样策略', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK005278', 4, 2, '[910000095]'),
  ('SK005286', '告警规则治理', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK005278', 4, 2, '[910000095]'),
  ('SK005287', '告警收敛', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK005278', 4, 2, '[910000095]'),
  ('SK005288', '告警分级', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK005278', 4, 2, '[910000095]'),
  ('SK005289', '升级机制', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK005278', 4, 2, '[910000095]'),
  ('SK005290', '告警风暴治理', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK005278', 4, 2, '[910000095]'),
  ('SK005291', '智能告警基线', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK005278', 4, 2, '[910000095]'),
  ('SK005292', '多维下钻分析', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK005278', 4, 2, '[910000095]'),
  ('SK005293', '全链路拓扑', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK005278', 4, 2, '[910000095]'),
  ('SK005294', '依赖地图', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK005278', 4, 2, '[910000095]'),
  ('SK005295', '容量水位大盘', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK005278', 4, 2, '[910000095]'),
  ('SK005296', '慢查询大盘', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK005278', 4, 2, '[910000095]'),
  ('SK005297', '错误率监控', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK005278', 4, 2, '[910000095]'),
  ('SK005298', '时序数据库运维', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK005278', 4, 2, '[910000095]'),
  ('SK005299', '稳定性与应急', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK005260', 3, 2, '[910000095]'),
  ('SK005300', 'SLO 制定', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK005299', 4, 2, '[910000095]'),
  ('SK005301', '错误预算管理', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK005299', 4, 2, '[910000095]'),
  ('SK005302', '可用性目标拆解', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK005299', 4, 2, '[910000095]'),
  ('SK005303', '故障演练', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK005299', 4, 2, '[910000095]'),
  ('SK005304', '故障注入', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK005299', 4, 2, '[910000095]'),
  ('SK005305', '依赖降级预案', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK005299', 4, 2, '[910000095]'),
  ('SK005306', '限流预案库', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK005299', 4, 2, '[910000095]'),
  ('SK005307', '应急预案手册', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK005299', 4, 2, '[910000095]'),
  ('SK005308', '应急指挥机制', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK005299', 4, 2, '[910000095]'),
  ('SK005309', '故障复盘会', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK005299', 4, 2, '[910000095]');
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK005310', 'MTTR 缩短实践', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK005299', 4, 2, '[910000095]'),
  ('SK005311', '根因树分析', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK005299', 4, 2, '[910000095]'),
  ('SK005312', '自动扩容策略', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK005299', 4, 2, '[910000095]'),
  ('SK005313', '过载保护', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK005299', 4, 2, '[910000095]'),
  ('SK005314', '队列积压治理', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK005299', 4, 2, '[910000095]'),
  ('SK005315', '机房级容灾', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK005299', 4, 2, '[910000095]'),
  ('SK005316', '同城双活', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK005299', 4, 2, '[910000095]'),
  ('SK005317', '异地多活切换', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK005299', 4, 2, '[910000095]'),
  ('SK005318', '容灾演练', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK005299', 4, 2, '[910000095]'),
  ('SK005319', '数据备份演练', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK005299', 4, 2, '[910000095]'),
  ('SK005320', '恢复点目标', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK005299', 4, 2, '[910000095]'),
  ('SK005321', '资源成本与效能', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK005260', 3, 2, NULL),
  ('SK005322', '云资源盘点', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK005321', 4, 2, NULL),
  ('SK005323', '弹性伸缩策略', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK005321', 4, 2, NULL),
  ('SK005324', '抢占式实例调度', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK005321', 4, 2, NULL),
  ('SK005325', '成本分账模型', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK005321', 4, 2, NULL),
  ('SK005326', '成本优化专项', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK005321', 4, 2, NULL),
  ('SK005327', '资源画像', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK005321', 4, 2, NULL),
  ('SK005328', '容器调度优化', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK005321', 4, 2, NULL),
  ('SK005329', '混部策略', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK005321', 4, 2, NULL),
  ('SK005330', '在离线混部', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK005321', 4, 2, NULL),
  ('SK005331', '机柜功耗治理', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK005321', 4, 2, NULL),
  ('SK005332', 'CDN 成本调优', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK005321', 4, 2, NULL),
  ('SK005333', '存储生命周期策略', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK005321', 4, 2, NULL),
  ('SK005334', '冷备策略', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK005321', 4, 2, NULL),
  ('SK005335', '自动伸缩大盘', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK005321', 4, 2, NULL),
  ('SK005336', 'FinOps 实践', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK005321', 4, 2, NULL),
  ('SK005337', '单位成本核算', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK005321', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK005260 研发-运维与站点可靠性 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005321 资源成本与效能 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005322 云资源盘点 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005323 弹性伸缩策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005324 抢占式实例调度 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005325 成本分账模型 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005326 成本优化专项 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005327 资源画像 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005328 容器调度优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005329 混部策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005330 在离线混部 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005331 机柜功耗治理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005332 CDN 成本调优 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005333 存储生命周期策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005334 冷备策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005335 自动伸缩大盘 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005336 FinOps 实践 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005337 单位成本核算 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-001 互联网/AI × 职能 研发-安全与合规 | 2026-11-29 | 行业码: BOSS-001、GB-64、GB-65 | 编码区间 SK005338~SK005408 | 来源清单
-- [910000097] OWASP Top 10:2021 | OWASP 基金会 | https://top10.owasp.org/ | 覆盖: 应用安全/业务安全/数据合规/隐私工程约110词，风险口径对齐 OWASP Top 10:2021 | 缺口: 密码学与渗透测试底层细节已由批次A覆盖，本批聚焦互联网业务风控与个保合规
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK005338', '研发-安全与合规', '[]', 'SKILL', NULL, '["研发/技术","法务/合规"]', 'LLM_GEN', 'SK004814', 2, 2, NULL),
  ('SK005339', '应用安全工程', '[]', 'SKILL', NULL, '["研发/技术","法务/合规"]', 'MINED', 'SK005338', 3, 2, '[910000097]'),
  ('SK005340', '越权访问防护', '[]', 'SKILL', NULL, '["研发/技术","法务/合规"]', 'MINED', 'SK005339', 4, 2, '[910000097]'),
  ('SK005341', '失效身份验证防护', '[]', 'SKILL', NULL, '["研发/技术","法务/合规"]', 'MINED', 'SK005339', 4, 2, '[910000097]'),
  ('SK005342', '安全失效防护', '[]', 'SKILL', NULL, '["研发/技术","法务/合规"]', 'MINED', 'SK005339', 4, 2, '[910000097]'),
  ('SK005343', '注入类风险防护', '[]', 'SKILL', NULL, '["研发/技术","法务/合规"]', 'MINED', 'SK005339', 4, 2, '[910000097]'),
  ('SK005344', '不安全反序列化治理', '[]', 'SKILL', NULL, '["研发/技术","法务/合规"]', 'MINED', 'SK005339', 4, 2, '[910000097]'),
  ('SK005345', '组件漏洞治理', '[]', 'SKILL', NULL, '["研发/技术","法务/合规"]', 'MINED', 'SK005339', 4, 2, '[910000097]'),
  ('SK005346', '依赖漏洞扫描', '[]', 'SKILL', NULL, '["研发/技术","法务/合规"]', 'MINED', 'SK005339', 4, 2, '[910000097]'),
  ('SK005347', '错误信息脱敏', '[]', 'SKILL', NULL, '["研发/技术","法务/合规"]', 'MINED', 'SK005339', 4, 2, '[910000097]'),
  ('SK005348', '接口数据脱敏', '[]', 'SKILL', NULL, '["研发/技术","法务/合规"]', 'MINED', 'SK005339', 4, 2, '[910000097]'),
  ('SK005349', '日志脱敏', '[]', 'SKILL', NULL, '["研发/技术","法务/合规"]', 'MINED', 'SK005339', 4, 2, '[910000097]'),
  ('SK005350', '代码安全审计', '[]', 'SKILL', NULL, '["研发/技术","法务/合规"]', 'MINED', 'SK005339', 4, 2, '[910000097]'),
  ('SK005351', '上线安全测试', '[]', 'SKILL', NULL, '["研发/技术","法务/合规"]', 'MINED', 'SK005339', 4, 2, '[910000097]'),
  ('SK005352', '漏洞管理流程', '[]', 'SKILL', NULL, '["研发/技术","法务/合规"]', 'MINED', 'SK005339', 4, 2, '[910000097]'),
  ('SK005353', '高危漏洞应急', '[]', 'SKILL', NULL, '["研发/技术","法务/合规"]', 'MINED', 'SK005339', 4, 2, '[910000097]'),
  ('SK005354', 'SDL 流程', '[]', 'SKILL', NULL, '["研发/技术","法务/合规"]', 'MINED', 'SK005339', 4, 2, '[910000097]'),
  ('SK005355', 'API 安全治理', '[]', 'SKILL', NULL, '["研发/技术","法务/合规"]', 'MINED', 'SK005339', 4, 2, '[910000097]'),
  ('SK005356', '网关鉴权加固', '[]', 'SKILL', NULL, '["研发/技术","法务/合规"]', 'MINED', 'SK005339', 4, 2, '[910000097]'),
  ('SK005357', '防重放攻击', '[]', 'SKILL', NULL, '["研发/技术","法务/合规"]', 'MINED', 'SK005339', 4, 2, '[910000097]'),
  ('SK005358', '防篡改签名', '[]', 'SKILL', NULL, '["研发/技术","法务/合规"]', 'MINED', 'SK005339', 4, 2, '[910000097]'),
  ('SK005359', '业务安全与风控', '[]', 'SKILL', NULL, '["研发/技术","法务/合规"]', 'LLM_GEN', 'SK005338', 3, 2, NULL),
  ('SK005360', '反刷单策略', '[]', 'SKILL', NULL, '["研发/技术","法务/合规"]', 'LLM_GEN', 'SK005359', 4, 2, NULL),
  ('SK005361', '反黄牛策略', '[]', 'SKILL', NULL, '["研发/技术","法务/合规"]', 'LLM_GEN', 'SK005359', 4, 2, NULL),
  ('SK005362', '防薅羊毛', '[]', 'SKILL', NULL, '["研发/技术","法务/合规"]', 'LLM_GEN', 'SK005359', 4, 2, NULL),
  ('SK005363', '营销风控规则', '[]', 'SKILL', NULL, '["研发/技术","法务/合规"]', 'LLM_GEN', 'SK005359', 4, 2, NULL),
  ('SK005364', '设备指纹风控', '[]', 'SKILL', NULL, '["研发/技术","法务/合规"]', 'LLM_GEN', 'SK005359', 4, 2, NULL),
  ('SK005365', '黑产对抗', '[]', 'SKILL', NULL, '["研发/技术","法务/合规"]', 'LLM_GEN', 'SK005359', 4, 2, NULL),
  ('SK005366', '团伙识别', '[]', 'SKILL', NULL, '["研发/技术","法务/合规"]', 'LLM_GEN', 'SK005359', 4, 2, NULL),
  ('SK005367', '行为序列分析', '[]', 'SKILL', NULL, '["研发/技术","法务/合规"]', 'LLM_GEN', 'SK005359', 4, 2, NULL),
  ('SK005368', '异常登录检测', '[]', 'SKILL', NULL, '["研发/技术","法务/合规"]', 'LLM_GEN', 'SK005359', 4, 2, NULL),
  ('SK005369', '人机识别', '[]', 'SKILL', NULL, '["研发/技术","法务/合规"]', 'LLM_GEN', 'SK005359', 4, 2, NULL),
  ('SK005370', '滑块验证', '[]', 'SKILL', NULL, '["研发/技术","法务/合规"]', 'LLM_GEN', 'SK005359', 4, 2, NULL),
  ('SK005371', '风控决策引擎', '[]', 'SKILL', NULL, '["研发/技术","法务/合规"]', 'LLM_GEN', 'SK005359', 4, 2, NULL),
  ('SK005372', '风控规则配置', '[]', 'SKILL', NULL, '["研发/技术","法务/合规"]', 'LLM_GEN', 'SK005359', 4, 2, NULL),
  ('SK005373', '风控名单体系', '[]', 'SKILL', NULL, '["研发/技术","法务/合规"]', 'LLM_GEN', 'SK005359', 4, 2, NULL),
  ('SK005374', '信贷风控模型', '[]', 'SKILL', NULL, '["研发/技术","法务/合规"]', 'LLM_GEN', 'SK005359', 4, 2, NULL),
  ('SK005375', '交易反欺诈', '[]', 'SKILL', NULL, '["研发/技术","法务/合规"]', 'LLM_GEN', 'SK005359', 4, 2, NULL),
  ('SK005376', '账户盗用防护', '[]', 'SKILL', NULL, '["研发/技术","法务/合规"]', 'LLM_GEN', 'SK005359', 4, 2, NULL),
  ('SK005377', '支付风控', '[]', 'SKILL', NULL, '["研发/技术","法务/合规"]', 'LLM_GEN', 'SK005359', 4, 2, NULL),
  ('SK005378', '反洗钱监测', '[]', 'SKILL', NULL, '["研发/技术","法务/合规"]', 'LLM_GEN', 'SK005359', 4, 2, NULL),
  ('SK005379', '内容风控', '[]', 'SKILL', NULL, '["研发/技术","法务/合规"]', 'LLM_GEN', 'SK005359', 4, 2, NULL),
  ('SK005380', '涉政识别', '[]', 'SKILL', NULL, '["研发/技术","法务/合规"]', 'LLM_GEN', 'SK005359', 4, 2, NULL),
  ('SK005381', '色情低俗识别', '[]', 'SKILL', NULL, '["研发/技术","法务/合规"]', 'LLM_GEN', 'SK005359', 4, 2, NULL),
  ('SK005382', '广告法违禁词过滤', '[]', 'SKILL', NULL, '["研发/技术","法务/合规"]', 'LLM_GEN', 'SK005359', 4, 2, NULL),
  ('SK005383', '辱骂谩骂识别', '[]', 'SKILL', NULL, '["研发/技术","法务/合规"]', 'LLM_GEN', 'SK005359', 4, 2, NULL),
  ('SK005384', '暴恐识别', '[]', 'SKILL', NULL, '["研发/技术","法务/合规"]', 'LLM_GEN', 'SK005359', 4, 2, NULL),
  ('SK005385', '未成年保护风控', '[]', 'SKILL', NULL, '["研发/技术","法务/合规"]', 'LLM_GEN', 'SK005359', 4, 2, NULL),
  ('SK005386', '直播巡检', '[]', 'SKILL', NULL, '["研发/技术","法务/合规"]', 'LLM_GEN', 'SK005359', 4, 2, NULL),
  ('SK005387', '舆情风控', '[]', 'SKILL', NULL, '["研发/技术","法务/合规"]', 'LLM_GEN', 'SK005359', 4, 2, NULL);
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK005388', '数据合规与隐私工程', '[]', 'SKILL', NULL, '["研发/技术","法务/合规"]', 'LLM_GEN', 'SK005338', 3, 2, NULL),
  ('SK005389', '个保法合规映射', '[]', 'SKILL', NULL, '["研发/技术","法务/合规"]', 'LLM_GEN', 'SK005388', 4, 2, NULL),
  ('SK005390', '数据分类分级', '[]', 'SKILL', NULL, '["研发/技术","法务/合规"]', 'LLM_GEN', 'SK005388', 4, 2, NULL),
  ('SK005391', '最小必要采集', '[]', 'SKILL', NULL, '["研发/技术","法务/合规"]', 'LLM_GEN', 'SK005388', 4, 2, NULL),
  ('SK005392', '告知同意管理', '[]', 'SKILL', NULL, '["研发/技术","法务/合规"]', 'LLM_GEN', 'SK005388', 4, 2, NULL),
  ('SK005393', '隐私政策维护', '[]', 'SKILL', NULL, '["研发/技术","法务/合规"]', 'LLM_GEN', 'SK005388', 4, 2, NULL),
  ('SK005394', 'SDK 合规治理', '[]', 'SKILL', NULL, '["研发/技术","法务/合规"]', 'LLM_GEN', 'SK005388', 4, 2, NULL),
  ('SK005395', '跨境传输评估', '[]', 'SKILL', NULL, '["研发/技术","法务/合规"]', 'LLM_GEN', 'SK005388', 4, 2, NULL),
  ('SK005396', '数据脱敏策略', '[]', 'SKILL', NULL, '["研发/技术","法务/合规"]', 'LLM_GEN', 'SK005388', 4, 2, NULL),
  ('SK005397', '加密存储规划', '[]', 'SKILL', NULL, '["研发/技术","法务/合规"]', 'LLM_GEN', 'SK005388', 4, 2, NULL),
  ('SK005398', '密钥轮换管理', '[]', 'SKILL', NULL, '["研发/技术","法务/合规"]', 'LLM_GEN', 'SK005388', 4, 2, NULL),
  ('SK005399', '数据留存策略', '[]', 'SKILL', NULL, '["研发/技术","法务/合规"]', 'LLM_GEN', 'SK005388', 4, 2, NULL),
  ('SK005400', '删除权响应', '[]', 'SKILL', NULL, '["研发/技术","法务/合规"]', 'LLM_GEN', 'SK005388', 4, 2, NULL),
  ('SK005401', '查询权响应', '[]', 'SKILL', NULL, '["研发/技术","法务/合规"]', 'LLM_GEN', 'SK005388', 4, 2, NULL),
  ('SK005402', 'DPO 对接', '[]', 'SKILL', NULL, '["研发/技术","法务/合规"]', 'LLM_GEN', 'SK005388', 4, 2, NULL),
  ('SK005403', '合规审计支撑', '[]', 'SKILL', NULL, '["研发/技术","法务/合规"]', 'LLM_GEN', 'SK005388', 4, 2, NULL),
  ('SK005404', '算法备案', '[]', 'SKILL', NULL, '["研发/技术","法务/合规"]', 'LLM_GEN', 'SK005388', 4, 2, NULL),
  ('SK005405', '深度合成标识', '[]', 'SKILL', NULL, '["研发/技术","法务/合规"]', 'LLM_GEN', 'SK005388', 4, 2, NULL),
  ('SK005406', '生成内容标识', '[]', 'SKILL', NULL, '["研发/技术","法务/合规"]', 'LLM_GEN', 'SK005388', 4, 2, NULL),
  ('SK005407', '安全评估申报', '[]', 'SKILL', NULL, '["研发/技术","法务/合规"]', 'LLM_GEN', 'SK005388', 4, 2, NULL),
  ('SK005408', '分保要求', '[]', 'SKILL', NULL, '["研发/技术","法务/合规"]', 'LLM_GEN', 'SK005388', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK005338 研发-安全与合规 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005359 业务安全与风控 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005360 反刷单策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005361 反黄牛策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005362 防薅羊毛 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005363 营销风控规则 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005364 设备指纹风控 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005365 黑产对抗 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005366 团伙识别 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005367 行为序列分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005368 异常登录检测 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005369 人机识别 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005370 滑块验证 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005371 风控决策引擎 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005372 风控规则配置 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005373 风控名单体系 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005374 信贷风控模型 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005375 交易反欺诈 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005376 账户盗用防护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005377 支付风控 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005378 反洗钱监测 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005379 内容风控 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005380 涉政识别 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005381 色情低俗识别 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005382 广告法违禁词过滤 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005383 辱骂谩骂识别 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005384 暴恐识别 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005385 未成年保护风控 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005386 直播巡检 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005387 舆情风控 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005388 数据合规与隐私工程 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005389 个保法合规映射 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005390 数据分类分级 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005391 最小必要采集 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005392 告知同意管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005393 隐私政策维护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005394 SDK 合规治理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005395 跨境传输评估 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005396 数据脱敏策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005397 加密存储规划 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005398 密钥轮换管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005399 数据留存策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005400 删除权响应 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005401 查询权响应 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005402 DPO 对接 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005403 合规审计支撑 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005404 算法备案 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005405 深度合成标识 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005406 生成内容标识 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005407 安全评估申报 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005408 分保要求 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-001 互联网/AI × 职能 算法与AI应用工程 | 2026-11-29 | 行业码: BOSS-001、GB-64、GB-65 | 编码区间 SK005409~SK005558 | 来源清单
-- [910000092] 第56次中国互联网络发展状况统计报告 | 中国互联网络信息中心 | https://www.cnnic.net.cn/NMediaFile/2025/0730/MAIN1753846666507QEK67ZS9DH.pdf | 覆盖: 推荐/搜索/广告算法与特征/模型工程/大模型应用约160词，覆盖 CNNIC 互联网核心业务场景算法链路 | 缺口: 数学与深度学习理论细目已由批次A部分覆盖，本批聚焦业务算法工程与大模型应用
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK005409', '算法与AI应用工程', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK004814', 2, 2, NULL),
  ('SK005410', '推荐系统工程', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005409', 3, 2, NULL),
  ('SK005411', '协同过滤召回', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005410', 4, 2, NULL),
  ('SK005412', '向量召回', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005410', 4, 2, NULL),
  ('SK005413', '倒排索引召回', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005410', 4, 2, NULL),
  ('SK005414', '热门兜底策略', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005410', 4, 2, NULL),
  ('SK005415', '排序模型迭代', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005410', 4, 2, NULL),
  ('SK005416', '粗排精排分层', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005410', 4, 2, NULL),
  ('SK005417', '重排策略', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005410', 4, 2, NULL),
  ('SK005418', '打散策略', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005410', 4, 2, NULL),
  ('SK005419', '曝光去重', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005410', 4, 2, NULL),
  ('SK005420', '新颖性加权', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005410', 4, 2, NULL),
  ('SK005421', '冷启动推荐', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005410', 4, 2, NULL),
  ('SK005422', '新用户冷启动', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005410', 4, 2, NULL),
  ('SK005423', '物品冷启动', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005410', 4, 2, NULL),
  ('SK005424', '探索与利用平衡', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005410', 4, 2, NULL),
  ('SK005425', '兴趣探索策略', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005410', 4, 2, NULL),
  ('SK005426', '实时特征更新', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005410', 4, 2, NULL),
  ('SK005427', '推荐场景拆解', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005410', 4, 2, NULL),
  ('SK005428', '信息流推荐', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005410', 4, 2, NULL),
  ('SK005429', '猜你喜欢', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005410', 4, 2, NULL),
  ('SK005430', '相关推荐', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005410', 4, 2, NULL),
  ('SK005431', '购物车推荐', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005410', 4, 2, NULL),
  ('SK005432', '搜索推荐联动', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005410', 4, 2, NULL),
  ('SK005433', '推荐目标设计', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005410', 4, 2, NULL),
  ('SK005434', '停留时长目标', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005410', 4, 2, NULL),
  ('SK005435', '互动率目标', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005410', 4, 2, NULL),
  ('SK005436', '负反馈建模', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005410', 4, 2, NULL),
  ('SK005437', '去重策略', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005410', 4, 2, NULL),
  ('SK005438', '多样性保障', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005410', 4, 2, NULL),
  ('SK005439', '搜索与Query理解', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005409', 3, 2, NULL),
  ('SK005440', 'Query 解析', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005439', 4, 2, NULL),
  ('SK005441', '同义改写', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005439', 4, 2, NULL),
  ('SK005442', '拼写纠错', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005439', 4, 2, NULL),
  ('SK005443', '意图识别', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005439', 4, 2, NULL),
  ('SK005444', '类目预测', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005439', 4, 2, NULL),
  ('SK005445', '搜索召回策略', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005439', 4, 2, NULL),
  ('SK005446', '文本相关性计算', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005439', 4, 2, NULL),
  ('SK005447', '语义向量检索', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005439', 4, 2, NULL),
  ('SK005448', '倒排与向量混合召回', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005439', 4, 2, NULL),
  ('SK005449', '搜索排序特征', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005439', 4, 2, NULL),
  ('SK005450', '点击模型', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005439', 4, 2, NULL),
  ('SK005451', '搜索无结果优化', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005439', 4, 2, NULL),
  ('SK005452', '搜索引导词', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005439', 4, 2, NULL),
  ('SK005453', '热搜榜单', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005439', 4, 2, NULL),
  ('SK005454', '搜索联想词', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005439', 4, 2, NULL),
  ('SK005455', '搜索发现页', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005439', 4, 2, NULL),
  ('SK005456', '搜索埋点分析', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005439', 4, 2, NULL),
  ('SK005457', '以图搜图', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005439', 4, 2, NULL),
  ('SK005458', '语音搜索', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005439', 4, 2, NULL);
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK005459', '多模态检索', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005439', 4, 2, NULL),
  ('SK005460', '电商搜索优化', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005439', 4, 2, NULL),
  ('SK005461', '商品标题优化', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005439', 4, 2, NULL),
  ('SK005462', '店铺搜索', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005439', 4, 2, NULL),
  ('SK005463', '广告算法与投放', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005409', 3, 2, NULL),
  ('SK005464', 'CTR 预估', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005463', 4, 2, NULL),
  ('SK005465', 'CVR 预估', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005463', 4, 2, NULL),
  ('SK005466', '出价策略', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005463', 4, 2, NULL),
  ('SK005467', 'oCPX 调优', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005463', 4, 2, NULL),
  ('SK005468', '预算控制策略', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005463', 4, 2, NULL),
  ('SK005469', '频次控制', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005463', 4, 2, NULL),
  ('SK005470', '创意优选', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005463', 4, 2, NULL),
  ('SK005471', '智能出价', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005463', 4, 2, NULL),
  ('SK005472', '竞得率优化', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005463', 4, 2, NULL),
  ('SK005473', '探索流量分配', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005463', 4, 2, NULL),
  ('SK005474', '广告冷启动', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005463', 4, 2, NULL),
  ('SK005475', '定向策略', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005463', 4, 2, NULL),
  ('SK005476', '人群包圈选', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005463', 4, 2, NULL),
  ('SK005477', '相似人群扩展', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005463', 4, 2, NULL),
  ('SK005478', '排除人群', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005463', 4, 2, NULL),
  ('SK005479', '再营销召回策略', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005463', 4, 2, NULL),
  ('SK005480', '再营销策略', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005463', 4, 2, NULL),
  ('SK005481', '广告归因分析', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005463', 4, 2, NULL),
  ('SK005482', '归因窗口', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005463', 4, 2, NULL),
  ('SK005483', '转化回传', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005463', 4, 2, NULL),
  ('SK005484', 'API 回传对接', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005463', 4, 2, NULL),
  ('SK005485', '素材标签化', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005463', 4, 2, NULL),
  ('SK005486', '动态创意组合', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005463', 4, 2, NULL),
  ('SK005487', 'RTA 策略', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005463', 4, 2, NULL),
  ('SK005488', '品牌专区', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005463', 4, 2, NULL),
  ('SK005489', '开屏投放', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005463', 4, 2, NULL),
  ('SK005490', '激励视频', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005463', 4, 2, NULL),
  ('SK005491', '插屏广告', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005463', 4, 2, NULL),
  ('SK005492', 'Banner 投放', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005463', 4, 2, NULL),
  ('SK005493', '特征与样本工程', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005409', 3, 2, NULL),
  ('SK005494', '特征体系建设', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005493', 4, 2, NULL),
  ('SK005495', '特征字典管理', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005493', 4, 2, NULL),
  ('SK005496', '离线特征生产', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005493', 4, 2, NULL),
  ('SK005497', '样本拼接', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005493', 4, 2, NULL),
  ('SK005498', '延迟反馈处理', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005493', 4, 2, NULL),
  ('SK005499', '样本去噪', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005493', 4, 2, NULL),
  ('SK005500', '负采样策略', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005493', 4, 2, NULL),
  ('SK005501', '样本加权', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005493', 4, 2, NULL),
  ('SK005502', 'Embedding 学习', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005493', 4, 2, NULL),
  ('SK005503', 'Sequence 特征', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005493', 4, 2, NULL),
  ('SK005504', '位置偏差矫正', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005493', 4, 2, NULL),
  ('SK005505', '特征筛选', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005493', 4, 2, NULL),
  ('SK005506', '特征漂移监控', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005493', 4, 2, NULL),
  ('SK005507', '模型工程与实验', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005409', 3, 2, NULL),
  ('SK005508', '离线训练管线', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005507', 4, 2, NULL);
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK005509', '分布式训练调度', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005507', 4, 2, NULL),
  ('SK005510', '超参搜索', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005507', 4, 2, NULL),
  ('SK005511', '模型评估集管理', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005507', 4, 2, NULL),
  ('SK005512', '离线在线一致性', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005507', 4, 2, NULL),
  ('SK005513', 'A/B 实验设计', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005507', 4, 2, NULL),
  ('SK005514', '实验分流平台', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005507', 4, 2, NULL),
  ('SK005515', '实验指标置信度', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005507', 4, 2, NULL),
  ('SK005516', '多重检验校正', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005507', 4, 2, NULL),
  ('SK005517', '反转实验', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005507', 4, 2, NULL),
  ('SK005518', 'Holdout 机制', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005507', 4, 2, NULL),
  ('SK005519', '实验报表体系', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005507', 4, 2, NULL),
  ('SK005520', '模型上线部署', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005507', 4, 2, NULL),
  ('SK005521', '模型服务化', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005507', 4, 2, NULL),
  ('SK005522', '推理加速', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005507', 4, 2, NULL),
  ('SK005523', '模型量化压缩', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005507', 4, 2, NULL),
  ('SK005524', '批量预测作业', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005507', 4, 2, NULL),
  ('SK005525', '模型监控', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005507', 4, 2, NULL),
  ('SK005526', '特征监控', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005507', 4, 2, NULL),
  ('SK005527', '预测偏差监控', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005507', 4, 2, NULL),
  ('SK005528', '模型回滚', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005507', 4, 2, NULL),
  ('SK005529', '模型版本管理', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005507', 4, 2, NULL),
  ('SK005530', '线上效果归因', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005507', 4, 2, NULL),
  ('SK005531', '迭代节奏管理', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005507', 4, 2, NULL),
  ('SK005532', '大模型应用工程业务域', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005409', 3, 2, NULL),
  ('SK005533', '提示词工程', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005532', 4, 2, NULL),
  ('SK005534', '系统提示词设计', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005532', 4, 2, NULL),
  ('SK005535', '少样本提示', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005532', 4, 2, NULL),
  ('SK005536', '提示词版本管理', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005532', 4, 2, NULL),
  ('SK005537', '提示词评测集', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005532', 4, 2, NULL),
  ('SK005538', '检索增强生成', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005532', 4, 2, NULL),
  ('SK005539', '向量库选型', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005532', 4, 2, NULL),
  ('SK005540', '文档切片策略', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005532', 4, 2, NULL),
  ('SK005541', '重排序 RAG', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005532', 4, 2, NULL),
  ('SK005542', '引用溯源', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005532', 4, 2, NULL),
  ('SK005543', '大模型微调', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005532', 4, 2, NULL),
  ('SK005544', '指令微调数据构建', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005532', 4, 2, NULL),
  ('SK005545', '偏好对齐训练', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005532', 4, 2, NULL),
  ('SK005546', '安全对齐评估', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005532', 4, 2, NULL),
  ('SK005547', '模型蒸馏落地', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005532', 4, 2, NULL),
  ('SK005548', '端侧小模型部署', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005532', 4, 2, NULL),
  ('SK005549', 'Agent 编排', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005532', 4, 2, NULL),
  ('SK005550', '工具调用协议', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005532', 4, 2, NULL),
  ('SK005551', '记忆机制设计', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005532', 4, 2, NULL),
  ('SK005552', '工作流编排', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005532', 4, 2, NULL),
  ('SK005553', '人机协同兜底', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005532', 4, 2, NULL),
  ('SK005554', '大模型网关', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005532', 4, 2, NULL),
  ('SK005555', '多模型路由', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005532', 4, 2, NULL),
  ('SK005556', 'Token 成本治理', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005532', 4, 2, NULL),
  ('SK005557', '内容安全护栏', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005532', 4, 2, NULL),
  ('SK005558', '评测基准建设', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005532', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK005409 算法与AI应用工程 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005410 推荐系统工程 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005411 协同过滤召回 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005412 向量召回 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005413 倒排索引召回 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005414 热门兜底策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005415 排序模型迭代 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005416 粗排精排分层 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005417 重排策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005418 打散策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005419 曝光去重 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005420 新颖性加权 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005421 冷启动推荐 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005422 新用户冷启动 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005423 物品冷启动 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005424 探索与利用平衡 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005425 兴趣探索策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005426 实时特征更新 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005427 推荐场景拆解 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005428 信息流推荐 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005429 猜你喜欢 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005430 相关推荐 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005431 购物车推荐 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005432 搜索推荐联动 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005433 推荐目标设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005434 停留时长目标 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005435 互动率目标 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005436 负反馈建模 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005437 去重策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005438 多样性保障 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005439 搜索与Query理解 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005440 Query 解析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005441 同义改写 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005442 拼写纠错 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005443 意图识别 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005444 类目预测 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005445 搜索召回策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005446 文本相关性计算 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005447 语义向量检索 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005448 倒排与向量混合召回 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005449 搜索排序特征 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005450 点击模型 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005451 搜索无结果优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005452 搜索引导词 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005453 热搜榜单 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005454 搜索联想词 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005455 搜索发现页 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005456 搜索埋点分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005457 以图搜图 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005458 语音搜索 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005459 多模态检索 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005460 电商搜索优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005461 商品标题优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005462 店铺搜索 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005463 广告算法与投放 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005464 CTR 预估 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005465 CVR 预估 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005466 出价策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005467 oCPX 调优 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005468 预算控制策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005469 频次控制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005470 创意优选 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005471 智能出价 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005472 竞得率优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005473 探索流量分配 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005474 广告冷启动 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005475 定向策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005476 人群包圈选 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005477 相似人群扩展 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005478 排除人群 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005479 再营销召回策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005480 再营销策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005481 广告归因分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005482 归因窗口 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005483 转化回传 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005484 API 回传对接 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005485 素材标签化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005486 动态创意组合 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005487 RTA 策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005488 品牌专区 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005489 开屏投放 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005490 激励视频 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005491 插屏广告 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005492 Banner 投放 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005493 特征与样本工程 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005494 特征体系建设 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005495 特征字典管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005496 离线特征生产 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005497 样本拼接 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005498 延迟反馈处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005499 样本去噪 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005500 负采样策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005501 样本加权 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005502 Embedding 学习 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005503 Sequence 特征 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005504 位置偏差矫正 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005505 特征筛选 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005506 特征漂移监控 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005507 模型工程与实验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005508 离线训练管线 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005509 分布式训练调度 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005510 超参搜索 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005511 模型评估集管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005512 离线在线一致性 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005513 A/B 实验设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005514 实验分流平台 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005515 实验指标置信度 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005516 多重检验校正 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005517 反转实验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005518 Holdout 机制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005519 实验报表体系 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005520 模型上线部署 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005521 模型服务化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005522 推理加速 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005523 模型量化压缩 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005524 批量预测作业 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005525 模型监控 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005526 特征监控 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005527 预测偏差监控 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005528 模型回滚 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005529 模型版本管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005530 线上效果归因 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005531 迭代节奏管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005532 大模型应用工程业务域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005533 提示词工程 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005534 系统提示词设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005535 少样本提示 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005536 提示词版本管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005537 提示词评测集 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005538 检索增强生成 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005539 向量库选型 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005540 文档切片策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005541 重排序 RAG | LLM_GEN 待人工补充来源
-- [REVIEW] SK005542 引用溯源 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005543 大模型微调 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005544 指令微调数据构建 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005545 偏好对齐训练 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005546 安全对齐评估 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005547 模型蒸馏落地 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005548 端侧小模型部署 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005549 Agent 编排 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005550 工具调用协议 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005551 记忆机制设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005552 工作流编排 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005553 人机协同兜底 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005554 大模型网关 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005555 多模型路由 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005556 Token 成本治理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005557 内容安全护栏 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005558 评测基准建设 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-001 互联网/AI × 职能 数据工程与商业分析 | 2026-11-29 | 行业码: BOSS-001、GB-64、GB-65 | 编码区间 SK005559~SK005635 | 来源清单
-- [910000092] 第56次中国互联网络发展状况统计报告 | 中国互联网络信息中心 | https://www.cnnic.net.cn/NMediaFile/2025/0730/MAIN1753846666507QEK67ZS9DH.pdf | 覆盖: 数仓建模/数据管道/指标体系/BI 分析/增长分析约130词 | 缺口: 数据库内核与 OLAP 引擎原理已由批次A覆盖，本批聚焦业务数仓与分析实践
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK005559', '数据工程与商业分析', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK004814', 2, 2, NULL),
  ('SK005560', '数仓建模与治理', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005559', 3, 2, NULL),
  ('SK005561', '业务过程建模', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005560', 4, 2, NULL),
  ('SK005562', '维度建模', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005560', 4, 2, NULL),
  ('SK005563', '总线矩阵', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005560', 4, 2, NULL),
  ('SK005564', '一致性维度', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005560', 4, 2, NULL),
  ('SK005565', '事实表设计', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005560', 4, 2, NULL),
  ('SK005566', '原子指标定义', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005560', 4, 2, NULL),
  ('SK005567', '派生指标体系', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005560', 4, 2, NULL),
  ('SK005568', '数据分级存储', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005560', 4, 2, NULL),
  ('SK005569', '离线数仓分层', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005560', 4, 2, NULL),
  ('SK005570', '流批一体', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005560', 4, 2, NULL),
  ('SK005571', '湖仓一体', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005560', 4, 2, NULL),
  ('SK005572', '数据回溯重刷', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005560', 4, 2, NULL),
  ('SK005573', '数据质量校验', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005560', 4, 2, NULL),
  ('SK005574', '稽核监控', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005560', 4, 2, NULL),
  ('SK005575', '数据血缘', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005560', 4, 2, NULL),
  ('SK005576', '数据资产地图', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005560', 4, 2, NULL),
  ('SK005577', '数据权限管控', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005560', 4, 2, NULL),
  ('SK005578', '数据脱敏落地', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005560', 4, 2, NULL),
  ('SK005579', '表生命周期治理', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005560', 4, 2, NULL),
  ('SK005580', '数据管道与采集', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005559', 3, 2, NULL),
  ('SK005581', '埋点方案设计', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005580', 4, 2, NULL),
  ('SK005582', '埋点元数据管理', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005580', 4, 2, NULL),
  ('SK005583', '客户端埋点', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005580', 4, 2, NULL),
  ('SK005584', '服务端埋点', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005580', 4, 2, NULL),
  ('SK005585', '可视化埋点', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005580', 4, 2, NULL),
  ('SK005586', '埋点测试验证', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005580', 4, 2, NULL),
  ('SK005587', '数据上报协议', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005580', 4, 2, NULL),
  ('SK005588', '日志采集通道', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005580', 4, 2, NULL),
  ('SK005589', '批量抽取调度', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005580', 4, 2, NULL),
  ('SK005590', '数据延迟监控', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005580', 4, 2, NULL),
  ('SK005591', '断点续传修复', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005580', 4, 2, NULL),
  ('SK005592', 'CDC 同步', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005580', 4, 2, NULL),
  ('SK005593', '消息订阅清洗', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005580', 4, 2, NULL),
  ('SK005594', '数据入仓规范', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005580', 4, 2, NULL),
  ('SK005595', '多源数据合并', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005580', 4, 2, NULL),
  ('SK005596', 'ID-Mapping', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005580', 4, 2, NULL),
  ('SK005597', 'OneID 体系建设', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005580', 4, 2, NULL),
  ('SK005598', '指标体系与BI', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005559', 3, 2, NULL),
  ('SK005599', '北极星指标拆解', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005598', 4, 2, NULL),
  ('SK005600', '指标字典治理', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005598', 4, 2, NULL),
  ('SK005601', '同环比分析', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005598', 4, 2, NULL),
  ('SK005602', '留存分析', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005598', 4, 2, NULL),
  ('SK005603', '分布分析', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005598', 4, 2, NULL),
  ('SK005604', '聚类分群', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005598', 4, 2, NULL),
  ('SK005605', '事件分析', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005598', 4, 2, NULL),
  ('SK005606', '自助分析平台', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005598', 4, 2, NULL),
  ('SK005607', '数据订阅推送', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005598', 4, 2, NULL),
  ('SK005608', '异动归因', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005598', 4, 2, NULL);
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK005609', '维度下钻定位', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005598', 4, 2, NULL),
  ('SK005610', '杜邦拆解', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005598', 4, 2, NULL),
  ('SK005611', '目标管理看板', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005598', 4, 2, NULL),
  ('SK005612', '业务与增长分析', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005559', 3, 2, NULL),
  ('SK005613', 'AARRR 模型分析', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005612', 4, 2, NULL),
  ('SK005614', '获客成本分析', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005612', 4, 2, NULL),
  ('SK005615', '渠道 ROI 分析', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005612', 4, 2, NULL),
  ('SK005616', '渠道归因', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005612', 4, 2, NULL),
  ('SK005617', '作弊流量识别', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005612', 4, 2, NULL),
  ('SK005618', '用户分层运营分析', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005612', 4, 2, NULL),
  ('SK005619', 'RFM 分层', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005612', 4, 2, NULL),
  ('SK005620', '召回效果分析', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005612', 4, 2, NULL),
  ('SK005621', '活跃度分析', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005612', 4, 2, NULL),
  ('SK005622', '使用时长分析', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005612', 4, 2, NULL),
  ('SK005623', '加购转化分析', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005612', 4, 2, NULL),
  ('SK005624', '下单转化分析', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005612', 4, 2, NULL),
  ('SK005625', '客单价分析', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005612', 4, 2, NULL),
  ('SK005626', 'GMV 拆解分析', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005612', 4, 2, NULL),
  ('SK005627', 'AB 实验分析', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005612', 4, 2, NULL),
  ('SK005628', '辛普森悖论校验', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005612', 4, 2, NULL),
  ('SK005629', '幸存者偏差校验', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005612', 4, 2, NULL),
  ('SK005630', '样本量估算', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005612', 4, 2, NULL),
  ('SK005631', '用户调研分析', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005612', 4, 2, NULL),
  ('SK005632', '问卷设计分析', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005612', 4, 2, NULL),
  ('SK005633', '访谈洞察提炼', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005612', 4, 2, NULL),
  ('SK005634', '竞品数据分析', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005612', 4, 2, NULL),
  ('SK005635', '月度经营分析', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK005612', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK005559 数据工程与商业分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005560 数仓建模与治理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005561 业务过程建模 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005562 维度建模 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005563 总线矩阵 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005564 一致性维度 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005565 事实表设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005566 原子指标定义 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005567 派生指标体系 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005568 数据分级存储 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005569 离线数仓分层 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005570 流批一体 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005571 湖仓一体 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005572 数据回溯重刷 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005573 数据质量校验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005574 稽核监控 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005575 数据血缘 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005576 数据资产地图 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005577 数据权限管控 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005578 数据脱敏落地 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005579 表生命周期治理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005580 数据管道与采集 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005581 埋点方案设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005582 埋点元数据管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005583 客户端埋点 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005584 服务端埋点 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005585 可视化埋点 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005586 埋点测试验证 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005587 数据上报协议 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005588 日志采集通道 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005589 批量抽取调度 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005590 数据延迟监控 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005591 断点续传修复 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005592 CDC 同步 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005593 消息订阅清洗 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005594 数据入仓规范 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005595 多源数据合并 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005596 ID-Mapping | LLM_GEN 待人工补充来源
-- [REVIEW] SK005597 OneID 体系建设 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005598 指标体系与BI | LLM_GEN 待人工补充来源
-- [REVIEW] SK005599 北极星指标拆解 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005600 指标字典治理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005601 同环比分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005602 留存分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005603 分布分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005604 聚类分群 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005605 事件分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005606 自助分析平台 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005607 数据订阅推送 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005608 异动归因 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005609 维度下钻定位 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005610 杜邦拆解 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005611 目标管理看板 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005612 业务与增长分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005613 AARRR 模型分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005614 获客成本分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005615 渠道 ROI 分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005616 渠道归因 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005617 作弊流量识别 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005618 用户分层运营分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005619 RFM 分层 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005620 召回效果分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005621 活跃度分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005622 使用时长分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005623 加购转化分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005624 下单转化分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005625 客单价分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005626 GMV 拆解分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005627 AB 实验分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005628 辛普森悖论校验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005629 幸存者偏差校验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005630 样本量估算 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005631 用户调研分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005632 问卷设计分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005633 访谈洞察提炼 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005634 竞品数据分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005635 月度经营分析 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-001 互联网/AI × 职能 产品管理 | 2026-11-29 | 行业码: BOSS-001、GB-64、GB-65 | 编码区间 SK005636~SK005761 | 来源清单
-- [910000092] 第56次中国互联网络发展状况统计报告 | 中国互联网络信息中心 | https://www.cnnic.net.cn/NMediaFile/2025/0730/MAIN1753846666507QEK67ZS9DH.pdf | 覆盖: 需求与规划/PRD 与方案/业务域产品方法/数据驱动产品/商业化产品约150词 | 缺口: 行业垂直产品（金融/医疗）留给对应行业文件，本批聚焦互联网平台通用产品方法
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK005636', '产品管理业务域', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK004814', 2, 2, NULL),
  ('SK005637', '需求与产品规划', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK005636', 3, 2, NULL),
  ('SK005638', '需求收集池管理', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK005637', 4, 2, NULL),
  ('SK005639', '需求池优先级排序', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK005637', 4, 2, NULL),
  ('SK005640', 'RICE 打分', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK005637', 4, 2, NULL),
  ('SK005641', 'KANO 模型分析', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK005637', 4, 2, NULL),
  ('SK005642', 'MVP 方案设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK005637', 4, 2, NULL),
  ('SK005643', '需求评审主持', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK005637', 4, 2, NULL),
  ('SK005644', '技术可行性沟通', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK005637', 4, 2, NULL),
  ('SK005645', 'Roadmap 制定', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK005637', 4, 2, NULL),
  ('SK005646', '产品年度规划', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK005637', 4, 2, NULL),
  ('SK005647', '季度目标拆解', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK005637', 4, 2, NULL),
  ('SK005648', '产品组合管理', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK005637', 4, 2, NULL),
  ('SK005649', '平台化规划', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK005637', 4, 2, NULL),
  ('SK005650', '生态合作规划', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK005637', 4, 2, NULL),
  ('SK005651', '产品竞争分析', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK005637', 4, 2, NULL),
  ('SK005652', '竞品功能拆解', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK005637', 4, 2, NULL),
  ('SK005653', '行业趋势跟踪', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK005637', 4, 2, NULL),
  ('SK005654', '政策合规前置评估', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK005637', 4, 2, NULL),
  ('SK005655', '产品定位重构', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK005637', 4, 2, NULL),
  ('SK005656', '第二曲线探索', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK005637', 4, 2, NULL),
  ('SK005657', '产品方案与协作', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK005636', 3, 2, NULL),
  ('SK005658', '功能流程图', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK005657', 4, 2, NULL),
  ('SK005659', '业务流程建模', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK005657', 4, 2, NULL),
  ('SK005660', '页面原型设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK005657', 4, 2, NULL),
  ('SK005661', '交互说明文档', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK005657', 4, 2, NULL),
  ('SK005662', '数据埋点需求', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK005657', 4, 2, NULL),
  ('SK005663', '异常分支定义', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK005657', 4, 2, NULL),
  ('SK005664', '边界条件梳理', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK005657', 4, 2, NULL),
  ('SK005665', '接口需求定义', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK005657', 4, 2, NULL),
  ('SK005666', '权限方案设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK005657', 4, 2, NULL),
  ('SK005667', '多语言方案', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK005657', 4, 2, NULL),
  ('SK005668', '服务端需求协同', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK005657', 4, 2, NULL),
  ('SK005669', '客户端需求协同', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK005657', 4, 2, NULL),
  ('SK005670', '视觉走查验收', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK005657', 4, 2, NULL),
  ('SK005671', '交互走查验收', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK005657', 4, 2, NULL),
  ('SK005672', '功能验收清单', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK005657', 4, 2, NULL),
  ('SK005673', '灰度发布方案', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK005657', 4, 2, NULL),
  ('SK005674', 'AB 实验方案设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK005657', 4, 2, NULL),
  ('SK005675', '开关配置方案', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK005657', 4, 2, NULL),
  ('SK005676', '降级功能预案', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK005657', 4, 2, NULL),
  ('SK005677', '回滚方案设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK005657', 4, 2, NULL),
  ('SK005678', '平台业务产品方法', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK005636', 3, 2, NULL),
  ('SK005679', '账号产品规划', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK005678', 4, 2, NULL),
  ('SK005680', '会员产品体系', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK005678', 4, 2, NULL),
  ('SK005681', '支付产品方案', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK005678', 4, 2, NULL),
  ('SK005682', '订单产品流程', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK005678', 4, 2, NULL),
  ('SK005683', '履约产品流程', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK005678', 4, 2, NULL),
  ('SK005684', '售后产品流程', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK005678', 4, 2, NULL),
  ('SK005685', '客服工单产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK005678', 4, 2, NULL);
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK005686', '消息通知体系', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK005678', 4, 2, NULL),
  ('SK005687', '推送产品策略', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK005678', 4, 2, NULL),
  ('SK005688', '搜索产品规划', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK005678', 4, 2, NULL),
  ('SK005689', '筛选器设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK005678', 4, 2, NULL),
  ('SK005690', '商品详情页规划', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK005678', 4, 2, NULL),
  ('SK005691', '列表页策略', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK005678', 4, 2, NULL),
  ('SK005692', '下单流程优化', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK005678', 4, 2, NULL),
  ('SK005693', '购物车产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK005678', 4, 2, NULL),
  ('SK005694', '地址管理', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK005678', 4, 2, NULL),
  ('SK005695', '优惠券产品设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK005678', 4, 2, NULL),
  ('SK005696', '拼团玩法设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK005678', 4, 2, NULL),
  ('SK005697', '秒杀产品方案', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK005678', 4, 2, NULL),
  ('SK005698', '预售流程设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK005678', 4, 2, NULL),
  ('SK005699', '直播带货产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK005678', 4, 2, NULL),
  ('SK005700', '内容消费产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK005678', 4, 2, NULL),
  ('SK005701', '创作工具产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK005678', 4, 2, NULL),
  ('SK005702', '创作者激励体系', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK005678', 4, 2, NULL),
  ('SK005703', '社区氛围产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK005678', 4, 2, NULL),
  ('SK005704', '话题产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK005678', 4, 2, NULL),
  ('SK005705', '动态流产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK005678', 4, 2, NULL),
  ('SK005706', '评论体系设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK005678', 4, 2, NULL),
  ('SK005707', '举报产品流程', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK005678', 4, 2, NULL),
  ('SK005708', '地图产品能力', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK005678', 4, 2, NULL),
  ('SK005709', '打车产品流程', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK005678', 4, 2, NULL),
  ('SK005710', '外卖履约产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK005678', 4, 2, NULL),
  ('SK005711', '到店核销产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK005678', 4, 2, NULL),
  ('SK005712', '预约产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK005678', 4, 2, NULL),
  ('SK005713', '排队产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK005678', 4, 2, NULL),
  ('SK005714', '数据驱动与增长产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK005636', 3, 2, NULL),
  ('SK005715', '产品指标体系', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK005714', 4, 2, NULL),
  ('SK005716', '北极星指标定义', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK005714', 4, 2, NULL),
  ('SK005717', 'OKR 产品拆解', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK005714', 4, 2, NULL),
  ('SK005718', '功能渗透率分析', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK005714', 4, 2, NULL),
  ('SK005719', '留存曲线分析', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK005714', 4, 2, NULL),
  ('SK005720', '魔法数字探索', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK005714', 4, 2, NULL),
  ('SK005721', '新增激活留存变现', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK005714', 4, 2, NULL),
  ('SK005722', '裂变机制设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK005714', 4, 2, NULL),
  ('SK005723', '邀请奖励产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK005714', 4, 2, NULL),
  ('SK005724', '任务体系产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK005714', 4, 2, NULL),
  ('SK005725', '签到成长体系', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK005714', 4, 2, NULL),
  ('SK005726', '新手引导优化', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK005714', 4, 2, NULL),
  ('SK005727', '功能引导设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK005714', 4, 2, NULL),
  ('SK005728', '召回产品策略', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK005714', 4, 2, NULL),
  ('SK005729', 'Push 产品策略', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK005714', 4, 2, NULL),
  ('SK005730', '弹窗策略管理', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK005714', 4, 2, NULL),
  ('SK005731', '用户状态分层', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK005714', 4, 2, NULL),
  ('SK005732', '实验结论沉淀', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK005714', 4, 2, NULL),
  ('SK005733', '产品决策复盘', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK005714', 4, 2, NULL),
  ('SK005734', '需求上线效果复盘', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK005714', 4, 2, NULL),
  ('SK005735', '功能下线决策', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK005714', 4, 2, NULL);
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK005736', '产品健康度盘点', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK005714', 4, 2, NULL),
  ('SK005737', '用户之声归纳', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK005714', 4, 2, NULL),
  ('SK005738', '商业化与B端产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK005636', 3, 2, NULL),
  ('SK005739', '商业化产品设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK005738', 4, 2, NULL),
  ('SK005740', '广告产品方案', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK005738', 4, 2, NULL),
  ('SK005741', '会员订阅产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK005738', 4, 2, NULL),
  ('SK005742', '打赏产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK005738', 4, 2, NULL),
  ('SK005743', '虚拟礼物体系', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK005738', 4, 2, NULL),
  ('SK005744', '电商佣金模式', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK005738', 4, 2, NULL),
  ('SK005745', '平台抽佣规则', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK005738', 4, 2, NULL),
  ('SK005746', '供给侧产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK005738', 4, 2, NULL),
  ('SK005747', '商家后台设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK005738', 4, 2, NULL),
  ('SK005748', '商家成长体系', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK005738', 4, 2, NULL),
  ('SK005749', '商家分层运营产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK005738', 4, 2, NULL),
  ('SK005750', '开放平台产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK005738', 4, 2, NULL),
  ('SK005751', 'API 商品化', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK005738', 4, 2, NULL),
  ('SK005752', '开发者生态', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK005738', 4, 2, NULL),
  ('SK005753', 'ISV 合作产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK005738', 4, 2, NULL),
  ('SK005754', '多租户后台', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK005738', 4, 2, NULL),
  ('SK005755', '权限角色产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK005738', 4, 2, NULL),
  ('SK005756', '审计日志产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK005738', 4, 2, NULL),
  ('SK005757', '计费产品方案', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK005738', 4, 2, NULL),
  ('SK005758', '阶梯定价设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK005738', 4, 2, NULL),
  ('SK005759', '试用转化设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK005738', 4, 2, NULL),
  ('SK005760', '发票产品流程', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK005738', 4, 2, NULL),
  ('SK005761', '合同管理产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK005738', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK005636 产品管理业务域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005637 需求与产品规划 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005638 需求收集池管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005639 需求池优先级排序 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005640 RICE 打分 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005641 KANO 模型分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005642 MVP 方案设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005643 需求评审主持 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005644 技术可行性沟通 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005645 Roadmap 制定 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005646 产品年度规划 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005647 季度目标拆解 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005648 产品组合管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005649 平台化规划 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005650 生态合作规划 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005651 产品竞争分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005652 竞品功能拆解 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005653 行业趋势跟踪 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005654 政策合规前置评估 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005655 产品定位重构 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005656 第二曲线探索 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005657 产品方案与协作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005658 功能流程图 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005659 业务流程建模 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005660 页面原型设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005661 交互说明文档 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005662 数据埋点需求 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005663 异常分支定义 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005664 边界条件梳理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005665 接口需求定义 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005666 权限方案设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005667 多语言方案 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005668 服务端需求协同 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005669 客户端需求协同 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005670 视觉走查验收 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005671 交互走查验收 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005672 功能验收清单 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005673 灰度发布方案 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005674 AB 实验方案设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005675 开关配置方案 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005676 降级功能预案 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005677 回滚方案设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005678 平台业务产品方法 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005679 账号产品规划 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005680 会员产品体系 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005681 支付产品方案 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005682 订单产品流程 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005683 履约产品流程 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005684 售后产品流程 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005685 客服工单产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005686 消息通知体系 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005687 推送产品策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005688 搜索产品规划 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005689 筛选器设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005690 商品详情页规划 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005691 列表页策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005692 下单流程优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005693 购物车产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005694 地址管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005695 优惠券产品设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005696 拼团玩法设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005697 秒杀产品方案 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005698 预售流程设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005699 直播带货产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005700 内容消费产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005701 创作工具产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005702 创作者激励体系 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005703 社区氛围产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005704 话题产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005705 动态流产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005706 评论体系设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005707 举报产品流程 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005708 地图产品能力 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005709 打车产品流程 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005710 外卖履约产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005711 到店核销产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005712 预约产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005713 排队产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005714 数据驱动与增长产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005715 产品指标体系 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005716 北极星指标定义 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005717 OKR 产品拆解 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005718 功能渗透率分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005719 留存曲线分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005720 魔法数字探索 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005721 新增激活留存变现 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005722 裂变机制设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005723 邀请奖励产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005724 任务体系产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005725 签到成长体系 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005726 新手引导优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005727 功能引导设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005728 召回产品策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005729 Push 产品策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005730 弹窗策略管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005731 用户状态分层 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005732 实验结论沉淀 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005733 产品决策复盘 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005734 需求上线效果复盘 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005735 功能下线决策 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005736 产品健康度盘点 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005737 用户之声归纳 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005738 商业化与B端产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005739 商业化产品设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005740 广告产品方案 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005741 会员订阅产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005742 打赏产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005743 虚拟礼物体系 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005744 电商佣金模式 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005745 平台抽佣规则 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005746 供给侧产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005747 商家后台设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005748 商家成长体系 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005749 商家分层运营产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005750 开放平台产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005751 API 商品化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005752 开发者生态 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005753 ISV 合作产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005754 多租户后台 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005755 权限角色产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005756 审计日志产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005757 计费产品方案 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005758 阶梯定价设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005759 试用转化设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005760 发票产品流程 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005761 合同管理产品 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-001 互联网/AI × 职能 用户体验设计 | 2026-11-29 | 行业码: BOSS-001、GB-64、GB-65 | 编码区间 SK005762~SK005849 | 来源清单
-- [910000094] MDN Web Docs 中文站 Web 技术文档 | Mozilla | https://developer.mozilla.org/zh-CN/docs/Web | 覆盖: UX 研究/交互设计/视觉与品牌/设计系统/动效与三维约130词 | 缺口: 平面印刷类设计（海报物料）属广告行业文件范围，本批聚焦数字产品体验设计
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK005762', '用户体验设计业务域', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK004814', 2, 2, NULL),
  ('SK005763', '体验研究与洞察', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK005762', 3, 2, NULL),
  ('SK005764', '用户访谈提纲', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK005763', 4, 2, NULL),
  ('SK005765', '可用性测试', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK005763', 4, 2, NULL),
  ('SK005766', '卡片分类法', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK005763', 4, 2, NULL),
  ('SK005767', '用户体验地图', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK005763', 4, 2, NULL),
  ('SK005768', '用户旅程梳理', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK005763', 4, 2, NULL),
  ('SK005769', '痛点机会点归纳', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK005763', 4, 2, NULL),
  ('SK005770', '竞品体验对标', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK005763', 4, 2, NULL),
  ('SK005771', '满意度调研', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK005763', 4, 2, NULL),
  ('SK005772', '可用性指标定义', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK005763', 4, 2, NULL),
  ('SK005773', '行为观察记录', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK005763', 4, 2, NULL),
  ('SK005774', '问卷投放回收', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK005763', 4, 2, NULL),
  ('SK005775', '画像校准更新', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK005763', 4, 2, NULL),
  ('SK005776', '场景故事板', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK005763', 4, 2, NULL),
  ('SK005777', '交互设计', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK005762', 3, 2, NULL),
  ('SK005778', '信息架构设计', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK005777', 4, 2, NULL),
  ('SK005779', '导航体系设计', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK005777', 4, 2, NULL),
  ('SK005780', '任务流设计', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK005777', 4, 2, NULL),
  ('SK005781', '表单体验优化', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK005777', 4, 2, NULL),
  ('SK005782', '错误状态设计', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK005777', 4, 2, NULL),
  ('SK005783', '加载状态设计', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK005777', 4, 2, NULL),
  ('SK005784', '骨架屏设计', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK005777', 4, 2, NULL),
  ('SK005785', '操作反馈设计', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK005777', 4, 2, NULL),
  ('SK005786', '触控热区规范', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK005777', 4, 2, NULL),
  ('SK005787', '无障碍交互', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK005777', 4, 2, NULL),
  ('SK005788', '适老化设计', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK005777', 4, 2, NULL),
  ('SK005789', '多语言版式适配', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK005777', 4, 2, NULL),
  ('SK005790', '车机界面适配', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK005777', 4, 2, NULL),
  ('SK005791', '大屏界面设计', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK005777', 4, 2, NULL),
  ('SK005792', '浮动操作设计', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK005777', 4, 2, NULL),
  ('SK005793', '侧滑操作设计', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK005777', 4, 2, NULL),
  ('SK005794', '下拉刷新模式', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK005777', 4, 2, NULL),
  ('SK005795', '分步引导设计', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK005777', 4, 2, NULL),
  ('SK005796', '新手流程设计', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK005777', 4, 2, NULL),
  ('SK005797', '权限申请时机设计', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK005777', 4, 2, NULL),
  ('SK005798', '视觉与品牌界面', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK005762', 3, 2, NULL),
  ('SK005799', '界面视觉规范', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK005798', 4, 2, NULL),
  ('SK005800', '栅格系统应用', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK005798', 4, 2, NULL),
  ('SK005801', '色彩系统管理', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK005798', 4, 2, NULL),
  ('SK005802', '字体层级规范', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK005798', 4, 2, NULL),
  ('SK005803', '图标体系设计', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK005798', 4, 2, NULL),
  ('SK005804', '插画风格规范', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK005798', 4, 2, NULL),
  ('SK005805', '启动页设计', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK005798', 4, 2, NULL),
  ('SK005806', '节日氛围换肤', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK005798', 4, 2, NULL),
  ('SK005807', '营销活动页视觉', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK005798', 4, 2, NULL),
  ('SK005808', 'Banner 视觉规范', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK005798', 4, 2, NULL),
  ('SK005809', '弹窗视觉规范', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK005798', 4, 2, NULL),
  ('SK005810', '皮肤系统设计', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK005798', 4, 2, NULL),
  ('SK005811', '主题色配置化', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK005798', 4, 2, NULL);
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK005812', '隐私合规视觉提示', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK005798', 4, 2, NULL),
  ('SK005813', '运营位视觉管理', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK005798', 4, 2, NULL),
  ('SK005814', 'Push 配图规范', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK005798', 4, 2, NULL),
  ('SK005815', 'H5 视觉还原', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK005798', 4, 2, NULL),
  ('SK005816', '设计系统与协作', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK005762', 3, 2, NULL),
  ('SK005817', '组件库建设', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK005816', 4, 2, NULL),
  ('SK005818', '设计 Token 管理', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK005816', 4, 2, NULL),
  ('SK005819', '设计标注规范', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK005816', 4, 2, NULL),
  ('SK005820', '切图交付规范', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK005816', 4, 2, NULL),
  ('SK005821', '设计走查流程', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK005816', 4, 2, NULL),
  ('SK005822', '还原度验收', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK005816', 4, 2, NULL),
  ('SK005823', 'Figma 协作', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK005816', 4, 2, NULL),
  ('SK005824', '设计稿版本管理', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK005816', 4, 2, NULL),
  ('SK005825', '设计资产沉淀', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK005816', 4, 2, NULL),
  ('SK005826', '设计模式库', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK005816', 4, 2, NULL),
  ('SK005827', '设计价值度量', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK005816', 4, 2, NULL),
  ('SK005828', '跨端样式统一', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK005816', 4, 2, NULL),
  ('SK005829', '设计稿代码化', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK005816', 4, 2, NULL),
  ('SK005830', '低代码设计规范', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK005816', 4, 2, NULL),
  ('SK005831', '设计系统治理', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK005816', 4, 2, NULL),
  ('SK005832', '组件贡献流程', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK005816', 4, 2, NULL),
  ('SK005833', '设计债治理', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK005816', 4, 2, NULL),
  ('SK005834', '动效与多媒体设计', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK005762', 3, 2, NULL),
  ('SK005835', '微交互动效', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK005834', 4, 2, NULL),
  ('SK005836', 'Lottie 动画制作', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK005834', 4, 2, NULL),
  ('SK005837', 'AE 动效输出', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK005834', 4, 2, NULL),
  ('SK005838', '动效性能权衡', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK005834', 4, 2, NULL),
  ('SK005839', 'Loading 创意设计', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK005834', 4, 2, NULL),
  ('SK005840', '礼物动效设计', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK005834', 4, 2, NULL),
  ('SK005841', '直播贴纸动效', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK005834', 4, 2, NULL),
  ('SK005842', '三维图标设计', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK005834', 4, 2, NULL),
  ('SK005843', '轻量 3D 渲染', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK005834', 4, 2, NULL),
  ('SK005844', 'AR 特效设计', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK005834', 4, 2, NULL),
  ('SK005845', '短视频片头模板', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK005834', 4, 2, NULL),
  ('SK005846', '直播视觉包装', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK005834', 4, 2, NULL),
  ('SK005847', '虚拟形象设计', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK005834', 4, 2, NULL),
  ('SK005848', '表情包体系设计', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK005834', 4, 2, NULL),
  ('SK005849', '像素级还原验收', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK005834', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK005762 用户体验设计业务域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005763 体验研究与洞察 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005764 用户访谈提纲 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005765 可用性测试 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005766 卡片分类法 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005767 用户体验地图 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005768 用户旅程梳理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005769 痛点机会点归纳 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005770 竞品体验对标 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005771 满意度调研 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005772 可用性指标定义 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005773 行为观察记录 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005774 问卷投放回收 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005775 画像校准更新 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005776 场景故事板 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005777 交互设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005778 信息架构设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005779 导航体系设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005780 任务流设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005781 表单体验优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005782 错误状态设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005783 加载状态设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005784 骨架屏设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005785 操作反馈设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005786 触控热区规范 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005787 无障碍交互 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005788 适老化设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005789 多语言版式适配 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005790 车机界面适配 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005791 大屏界面设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005792 浮动操作设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005793 侧滑操作设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005794 下拉刷新模式 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005795 分步引导设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005796 新手流程设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005797 权限申请时机设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005798 视觉与品牌界面 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005799 界面视觉规范 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005800 栅格系统应用 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005801 色彩系统管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005802 字体层级规范 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005803 图标体系设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005804 插画风格规范 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005805 启动页设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005806 节日氛围换肤 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005807 营销活动页视觉 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005808 Banner 视觉规范 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005809 弹窗视觉规范 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005810 皮肤系统设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005811 主题色配置化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005812 隐私合规视觉提示 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005813 运营位视觉管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005814 Push 配图规范 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005815 H5 视觉还原 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005816 设计系统与协作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005817 组件库建设 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005818 设计 Token 管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005819 设计标注规范 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005820 切图交付规范 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005821 设计走查流程 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005822 还原度验收 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005823 Figma 协作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005824 设计稿版本管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005825 设计资产沉淀 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005826 设计模式库 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005827 设计价值度量 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005828 跨端样式统一 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005829 设计稿代码化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005830 低代码设计规范 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005831 设计系统治理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005832 组件贡献流程 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005833 设计债治理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005834 动效与多媒体设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005835 微交互动效 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005836 Lottie 动画制作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005837 AE 动效输出 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005838 动效性能权衡 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005839 Loading 创意设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005840 礼物动效设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005841 直播贴纸动效 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005842 三维图标设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005843 轻量 3D 渲染 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005844 AR 特效设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005845 短视频片头模板 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005846 直播视觉包装 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005847 虚拟形象设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005848 表情包体系设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005849 像素级还原验收 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-001 互联网/AI × 职能 运营与用户增长 | 2026-11-29 | 行业码: BOSS-001、GB-64、GB-65 | 编码区间 SK005850~SK005983 | 来源清单
-- [910000096] 互联网营销师国家职业技能标准（2021年版） | 人力资源社会保障部等三部委 | https://hbsc.org.cn/uploads/allimg/20220126/1-2201261031455T.pdf
-- [910000092] 第56次中国互联网络发展状况统计报告 | 中国互联网络信息中心 | https://www.cnnic.net.cn/NMediaFile/2025/0730/MAIN1753846666507QEK67ZS9DH.pdf | 覆盖: 内容/用户/活动/直播电商/私域/商家运营约180词，方法对齐互联网营销师国标四方向 | 缺口: 线下零售运营归新零售文件，游戏运营归游戏文件，本批聚焦平台通用运营
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK005850', '运营与用户增长', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK004814', 2, 2, NULL),
  ('SK005851', '内容运营与生态', '[]', 'SKILL', NULL, '["运营"]', 'MINED', 'SK005850', 3, 2, '[910000096]'),
  ('SK005852', '内容选题规划', '[]', 'SKILL', NULL, '["运营"]', 'MINED', 'SK005851', 4, 2, '[910000096]'),
  ('SK005853', '热点借势策划', '[]', 'SKILL', NULL, '["运营"]', 'MINED', 'SK005851', 4, 2, '[910000096]'),
  ('SK005854', '内容选题库', '[]', 'SKILL', NULL, '["运营"]', 'MINED', 'SK005851', 4, 2, '[910000096]'),
  ('SK005855', '标题优化技巧', '[]', 'SKILL', NULL, '["运营"]', 'MINED', 'SK005851', 4, 2, '[910000096]'),
  ('SK005856', '封面图策略', '[]', 'SKILL', NULL, '["运营"]', 'MINED', 'SK005851', 4, 2, '[910000096]'),
  ('SK005857', '图文内容生产', '[]', 'SKILL', NULL, '["运营"]', 'MINED', 'SK005851', 4, 2, '[910000096]'),
  ('SK005858', '口播文案撰写', '[]', 'SKILL', NULL, '["运营"]', 'MINED', 'SK005851', 4, 2, '[910000096]'),
  ('SK005859', '混剪二次创作', '[]', 'SKILL', NULL, '["运营"]', 'MINED', 'SK005851', 4, 2, '[910000096]'),
  ('SK005860', '字幕与配乐规范', '[]', 'SKILL', NULL, '["运营"]', 'MINED', 'SK005851', 4, 2, '[910000096]'),
  ('SK005861', '内容审核标准执行', '[]', 'SKILL', NULL, '["运营"]', 'MINED', 'SK005851', 4, 2, '[910000096]'),
  ('SK005862', '违禁词规避', '[]', 'SKILL', NULL, '["运营"]', 'MINED', 'SK005851', 4, 2, '[910000096]'),
  ('SK005863', '内容标签体系', '[]', 'SKILL', NULL, '["运营"]', 'MINED', 'SK005851', 4, 2, '[910000096]'),
  ('SK005864', '栏目化运营', '[]', 'SKILL', NULL, '["运营"]', 'MINED', 'SK005851', 4, 2, '[910000096]'),
  ('SK005865', '流量池机制运用', '[]', 'SKILL', NULL, '["运营"]', 'MINED', 'SK005851', 4, 2, '[910000096]'),
  ('SK005866', '冷启动流量获取', '[]', 'SKILL', NULL, '["运营"]', 'MINED', 'SK005851', 4, 2, '[910000096]'),
  ('SK005867', '互动率提升', '[]', 'SKILL', NULL, '["运营"]', 'MINED', 'SK005851', 4, 2, '[910000096]'),
  ('SK005868', '转粉率优化', '[]', 'SKILL', NULL, '["运营"]', 'MINED', 'SK005851', 4, 2, '[910000096]'),
  ('SK005869', '内容数据复盘', '[]', 'SKILL', NULL, '["运营"]', 'MINED', 'SK005851', 4, 2, '[910000096]'),
  ('SK005870', 'UGC 激励策略', '[]', 'SKILL', NULL, '["运营"]', 'MINED', 'SK005851', 4, 2, '[910000096]'),
  ('SK005871', '创作者分层运营', '[]', 'SKILL', NULL, '["运营"]', 'MINED', 'SK005851', 4, 2, '[910000096]'),
  ('SK005872', '创作者招募', '[]', 'SKILL', NULL, '["运营"]', 'MINED', 'SK005851', 4, 2, '[910000096]'),
  ('SK005873', 'MCN 对接管理', '[]', 'SKILL', NULL, '["运营"]', 'MINED', 'SK005851', 4, 2, '[910000096]'),
  ('SK005874', '版权合规审查', '[]', 'SKILL', NULL, '["运营"]', 'MINED', 'SK005851', 4, 2, '[910000096]'),
  ('SK005875', '内容风险防控', '[]', 'SKILL', NULL, '["运营"]', 'MINED', 'SK005851', 4, 2, '[910000096]'),
  ('SK005876', '用户运营与留存', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK005850', 3, 2, NULL),
  ('SK005877', '用户生命周期运营', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK005876', 4, 2, NULL),
  ('SK005878', '新用户破冰转化', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK005876', 4, 2, NULL),
  ('SK005879', '新手期任务设计', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK005876', 4, 2, NULL),
  ('SK005880', '成长体系运营', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK005876', 4, 2, NULL),
  ('SK005881', '等级权益运营', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK005876', 4, 2, NULL),
  ('SK005882', '签到体系运营', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK005876', 4, 2, NULL),
  ('SK005883', '用户分层策略', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK005876', 4, 2, NULL),
  ('SK005884', '高价值用户维护', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK005876', 4, 2, NULL),
  ('SK005885', '沉睡用户召回', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK005876', 4, 2, NULL),
  ('SK005886', '流失用户召回', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK005876', 4, 2, NULL),
  ('SK005887', '召回文案策略', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK005876', 4, 2, NULL),
  ('SK005888', 'Push 文案优化', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK005876', 4, 2, NULL),
  ('SK005889', 'Push 发送时机', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK005876', 4, 2, NULL),
  ('SK005890', '短信触达运营', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK005876', 4, 2, NULL),
  ('SK005891', '站内信运营', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK005876', 4, 2, NULL),
  ('SK005892', '用户满意度回访', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK005876', 4, 2, NULL),
  ('SK005893', '客诉情绪安抚', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK005876', 4, 2, NULL),
  ('SK005894', '核心用户社群', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK005876', 4, 2, NULL),
  ('SK005895', 'KOC 培育', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK005876', 4, 2, NULL),
  ('SK005896', '用户共创活动', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK005876', 4, 2, NULL),
  ('SK005897', '荣誉体系运营', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK005876', 4, 2, NULL),
  ('SK005898', '勋章体系', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK005876', 4, 2, NULL),
  ('SK005899', '用户行为激励', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK005876', 4, 2, NULL);
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK005900', '活动运营与增长玩法', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK005850', 3, 2, NULL),
  ('SK005901', '活动策划案撰写', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK005900', 4, 2, NULL),
  ('SK005902', '活动目标拆解', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK005900', 4, 2, NULL),
  ('SK005903', '活动排期管理', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK005900', 4, 2, NULL),
  ('SK005904', '裂变活动设计', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK005900', 4, 2, NULL),
  ('SK005905', '邀请有礼', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK005900', 4, 2, NULL),
  ('SK005906', '拼团活动运营', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK005900', 4, 2, NULL),
  ('SK005907', '砍价活动', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK005900', 4, 2, NULL),
  ('SK005908', '秒杀活动运营', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK005900', 4, 2, NULL),
  ('SK005909', '抽奖活动运营', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK005900', 4, 2, NULL),
  ('SK005910', '集卡玩法', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK005900', 4, 2, NULL),
  ('SK005911', '养成类小游戏运营', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK005900', 4, 2, NULL),
  ('SK005912', '节日大促策划', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK005900', 4, 2, NULL),
  ('SK005913', '活动数据复盘', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK005900', 4, 2, NULL),
  ('SK005914', '转化漏斗优化', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK005900', 4, 2, NULL),
  ('SK005915', '分享率提升', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK005900', 4, 2, NULL),
  ('SK005916', '到店核销活动', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK005900', 4, 2, NULL),
  ('SK005917', '跨界联合活动', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK005900', 4, 2, NULL),
  ('SK005918', '异业合作运营', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK005900', 4, 2, NULL),
  ('SK005919', '会员日活动', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK005900', 4, 2, NULL),
  ('SK005920', '品牌日运营', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK005900', 4, 2, NULL),
  ('SK005921', '周年庆活动', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK005900', 4, 2, NULL),
  ('SK005922', '拉新激励策略', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK005900', 4, 2, NULL),
  ('SK005923', '直播与电商运营', '[]', 'SKILL', NULL, '["运营"]', 'MINED', 'SK005850', 3, 2, '[910000096]'),
  ('SK005924', '直播排期规划', '[]', 'SKILL', NULL, '["运营"]', 'MINED', 'SK005923', 4, 2, '[910000096]'),
  ('SK005925', '直播脚本设计', '[]', 'SKILL', NULL, '["运营"]', 'MINED', 'SK005923', 4, 2, '[910000096]'),
  ('SK005926', '选品策略', '[]', 'SKILL', NULL, '["运营"]', 'MINED', 'SK005923', 4, 2, '[910000096]'),
  ('SK005927', '货品组盘', '[]', 'SKILL', NULL, '["运营"]', 'MINED', 'SK005923', 4, 2, '[910000096]'),
  ('SK005928', '排品节奏', '[]', 'SKILL', NULL, '["运营"]', 'MINED', 'SK005923', 4, 2, '[910000096]'),
  ('SK005929', '直播间话术设计', '[]', 'SKILL', NULL, '["运营"]', 'MINED', 'SK005923', 4, 2, '[910000096]'),
  ('SK005930', '直播数据复盘', '[]', 'SKILL', NULL, '["运营"]', 'MINED', 'SK005923', 4, 2, '[910000096]'),
  ('SK005931', '投流配合策略', '[]', 'SKILL', NULL, '["运营"]', 'MINED', 'SK005923', 4, 2, '[910000096]'),
  ('SK005932', '小店运营', '[]', 'SKILL', NULL, '["运营"]', 'MINED', 'SK005923', 4, 2, '[910000096]'),
  ('SK005933', '类目结构优化', '[]', 'SKILL', NULL, '["运营"]', 'MINED', 'SK005923', 4, 2, '[910000096]'),
  ('SK005934', '评价维护策略', '[]', 'SKILL', NULL, '["运营"]', 'MINED', 'SK005923', 4, 2, '[910000096]'),
  ('SK005935', '售后纠纷处理', '[]', 'SKILL', NULL, '["运营"]', 'MINED', 'SK005923', 4, 2, '[910000096]'),
  ('SK005936', '发货履约跟进', '[]', 'SKILL', NULL, '["运营"]', 'MINED', 'SK005923', 4, 2, '[910000096]'),
  ('SK005937', '退换货规则运营', '[]', 'SKILL', NULL, '["运营"]', 'MINED', 'SK005923', 4, 2, '[910000096]'),
  ('SK005938', '大促节奏运营', '[]', 'SKILL', NULL, '["运营"]', 'MINED', 'SK005923', 4, 2, '[910000096]'),
  ('SK005939', '预售机制运营', '[]', 'SKILL', NULL, '["运营"]', 'MINED', 'SK005923', 4, 2, '[910000096]'),
  ('SK005940', '优惠券发放策略', '[]', 'SKILL', NULL, '["运营"]', 'MINED', 'SK005923', 4, 2, '[910000096]'),
  ('SK005941', '满减机制设计', '[]', 'SKILL', NULL, '["运营"]', 'MINED', 'SK005923', 4, 2, '[910000096]'),
  ('SK005942', '跨店满减', '[]', 'SKILL', NULL, '["运营"]', 'MINED', 'SK005923', 4, 2, '[910000096]'),
  ('SK005943', '运费险运营', '[]', 'SKILL', NULL, '["运营"]', 'MINED', 'SK005923', 4, 2, '[910000096]'),
  ('SK005944', '仓储发货协同', '[]', 'SKILL', NULL, '["运营"]', 'MINED', 'SK005923', 4, 2, '[910000096]'),
  ('SK005945', '物流异常跟进', '[]', 'SKILL', NULL, '["运营"]', 'MINED', 'SK005923', 4, 2, '[910000096]'),
  ('SK005946', '缺货调拨协调', '[]', 'SKILL', NULL, '["运营"]', 'MINED', 'SK005923', 4, 2, '[910000096]'),
  ('SK005947', '断码管理', '[]', 'SKILL', NULL, '["运营"]', 'MINED', 'SK005923', 4, 2, '[910000096]'),
  ('SK005948', '退货率治理', '[]', 'SKILL', NULL, '["运营"]', 'MINED', 'SK005923', 4, 2, '[910000096]'),
  ('SK005949', 'DSR 评分维护', '[]', 'SKILL', NULL, '["运营"]', 'MINED', 'SK005923', 4, 2, '[910000096]');
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK005950', '私域与社群运营', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK005850', 3, 2, NULL),
  ('SK005951', '私域引流策略', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK005950', 4, 2, NULL),
  ('SK005952', '加粉转化链路', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK005950', 4, 2, NULL),
  ('SK005953', '企业微信运营', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK005950', 4, 2, NULL),
  ('SK005954', '社群SOP制定', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK005950', 4, 2, NULL),
  ('SK005955', '社群活跃促活', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK005950', 4, 2, NULL),
  ('SK005956', '群发触达策略', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK005950', 4, 2, NULL),
  ('SK005957', '朋友圈运营', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK005950', 4, 2, NULL),
  ('SK005958', '社群转化玩法', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK005950', 4, 2, NULL),
  ('SK005959', '快闪群运营', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK005950', 4, 2, NULL),
  ('SK005960', '会员社群权益', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK005950', 4, 2, NULL),
  ('SK005961', '私域复购提升', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK005950', 4, 2, NULL),
  ('SK005962', '分层触达策略', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK005950', 4, 2, NULL),
  ('SK005963', '话术库管理', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK005950', 4, 2, NULL),
  ('SK005964', '私域数据看板', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK005950', 4, 2, NULL),
  ('SK005965', '私域转介绍', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK005950', 4, 2, NULL),
  ('SK005966', '社群裂变机制', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK005950', 4, 2, NULL),
  ('SK005967', '水军风控清理', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK005950', 4, 2, NULL),
  ('SK005968', '私域合规边界', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK005950', 4, 2, NULL),
  ('SK005969', '渠道与应用运营', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK005850', 3, 2, NULL),
  ('SK005970', '关键词覆盖优化', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK005969', 4, 2, NULL),
  ('SK005971', '应用商店评分管理', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK005969', 4, 2, NULL),
  ('SK005972', '下载落地页优化', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK005969', 4, 2, NULL),
  ('SK005973', '渠道包投放', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK005969', 4, 2, NULL),
  ('SK005974', '渠道质量评估', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK005969', 4, 2, NULL),
  ('SK005975', 'ASO 积分墙监控', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK005969', 4, 2, NULL),
  ('SK005976', '预装渠道合作', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK005969', 4, 2, NULL),
  ('SK005977', '浏览器 push 合作', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK005969', 4, 2, NULL),
  ('SK005978', 'H5 引流落地', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK005969', 4, 2, NULL),
  ('SK005979', '小程序留存优化', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK005969', 4, 2, NULL),
  ('SK005980', '小红书种草运营', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK005969', 4, 2, NULL),
  ('SK005981', '知乎问答运营', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK005969', 4, 2, NULL),
  ('SK005982', 'B站内容运营', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK005969', 4, 2, NULL),
  ('SK005983', '豆瓣小组运营', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK005969', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK005850 运营与用户增长 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005876 用户运营与留存 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005877 用户生命周期运营 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005878 新用户破冰转化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005879 新手期任务设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005880 成长体系运营 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005881 等级权益运营 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005882 签到体系运营 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005883 用户分层策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005884 高价值用户维护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005885 沉睡用户召回 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005886 流失用户召回 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005887 召回文案策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005888 Push 文案优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005889 Push 发送时机 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005890 短信触达运营 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005891 站内信运营 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005892 用户满意度回访 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005893 客诉情绪安抚 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005894 核心用户社群 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005895 KOC 培育 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005896 用户共创活动 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005897 荣誉体系运营 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005898 勋章体系 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005899 用户行为激励 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005900 活动运营与增长玩法 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005901 活动策划案撰写 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005902 活动目标拆解 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005903 活动排期管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005904 裂变活动设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005905 邀请有礼 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005906 拼团活动运营 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005907 砍价活动 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005908 秒杀活动运营 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005909 抽奖活动运营 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005910 集卡玩法 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005911 养成类小游戏运营 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005912 节日大促策划 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005913 活动数据复盘 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005914 转化漏斗优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005915 分享率提升 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005916 到店核销活动 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005917 跨界联合活动 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005918 异业合作运营 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005919 会员日活动 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005920 品牌日运营 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005921 周年庆活动 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005922 拉新激励策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005950 私域与社群运营 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005951 私域引流策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005952 加粉转化链路 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005953 企业微信运营 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005954 社群SOP制定 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005955 社群活跃促活 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005956 群发触达策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005957 朋友圈运营 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005958 社群转化玩法 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005959 快闪群运营 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005960 会员社群权益 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005961 私域复购提升 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005962 分层触达策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005963 话术库管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005964 私域数据看板 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005965 私域转介绍 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005966 社群裂变机制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005967 水军风控清理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005968 私域合规边界 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005969 渠道与应用运营 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005970 关键词覆盖优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005971 应用商店评分管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005972 下载落地页优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005973 渠道包投放 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005974 渠道质量评估 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005975 ASO 积分墙监控 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005976 预装渠道合作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005977 浏览器 push 合作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005978 H5 引流落地 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005979 小程序留存优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005980 小红书种草运营 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005981 知乎问答运营 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005982 B站内容运营 | LLM_GEN 待人工补充来源
-- [REVIEW] SK005983 豆瓣小组运营 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-001 互联网/AI × 职能 市场与商业化营销 | 2026-11-29 | 行业码: BOSS-001、GB-64、GB-65 | 编码区间 SK005984~SK006052 | 来源清单
-- [910000096] 互联网营销师国家职业技能标准（2021年版） | 人力资源社会保障部等三部委 | https://hbsc.org.cn/uploads/allimg/20220126/1-2201261031455T.pdf | 覆盖: 品牌/投放/内容营销/公关/活动约120词，口径对齐互联网营销师国标 | 缺口: 传统快消营销与线下媒介归快消行业文件，本批聚焦数字营销
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK005984', '市场与商业化营销', '[]', 'SKILL', NULL, '["市场/品牌"]', 'LLM_GEN', 'SK004814', 2, 2, NULL),
  ('SK005985', '品牌与整合营销', '[]', 'SKILL', NULL, '["市场/品牌"]', 'MINED', 'SK005984', 3, 2, '[910000096]'),
  ('SK005986', '品牌定位策略', '[]', 'SKILL', NULL, '["市场/品牌"]', 'MINED', 'SK005985', 4, 2, '[910000096]'),
  ('SK005987', '品牌口号提炼', '[]', 'SKILL', NULL, '["市场/品牌"]', 'MINED', 'SK005985', 4, 2, '[910000096]'),
  ('SK005988', '品牌视觉升级', '[]', 'SKILL', NULL, '["市场/品牌"]', 'MINED', 'SK005985', 4, 2, '[910000096]'),
  ('SK005989', '品牌故事策划', '[]', 'SKILL', NULL, '["市场/品牌"]', 'MINED', 'SK005985', 4, 2, '[910000096]'),
  ('SK005990', '品牌联名合作', '[]', 'SKILL', NULL, '["市场/品牌"]', 'MINED', 'SK005985', 4, 2, '[910000096]'),
  ('SK005991', 'IP 联名运营', '[]', 'SKILL', NULL, '["市场/品牌"]', 'MINED', 'SK005985', 4, 2, '[910000096]'),
  ('SK005992', '品牌代言合作', '[]', 'SKILL', NULL, '["市场/品牌"]', 'MINED', 'SK005985', 4, 2, '[910000096]'),
  ('SK005993', '品牌安全审查', '[]', 'SKILL', NULL, '["市场/品牌"]', 'MINED', 'SK005985', 4, 2, '[910000096]'),
  ('SK005994', '品牌健康度追踪', '[]', 'SKILL', NULL, '["市场/品牌"]', 'MINED', 'SK005985', 4, 2, '[910000096]'),
  ('SK005995', '品牌声量监测', '[]', 'SKILL', NULL, '["市场/品牌"]', 'MINED', 'SK005985', 4, 2, '[910000096]'),
  ('SK005996', '品牌搜索指数', '[]', 'SKILL', NULL, '["市场/品牌"]', 'MINED', 'SK005985', 4, 2, '[910000096]'),
  ('SK005997', '品牌危机公关', '[]', 'SKILL', NULL, '["市场/品牌"]', 'MINED', 'SK005985', 4, 2, '[910000096]'),
  ('SK005998', '整合营销方案', '[]', 'SKILL', NULL, '["市场/品牌"]', 'MINED', 'SK005985', 4, 2, '[910000096]'),
  ('SK005999', '营销日历规划', '[]', 'SKILL', NULL, '["市场/品牌"]', 'MINED', 'SK005985', 4, 2, '[910000096]'),
  ('SK006000', 'campaign 全案', '[]', 'SKILL', NULL, '["市场/品牌"]', 'MINED', 'SK005985', 4, 2, '[910000096]'),
  ('SK006001', '营销效果评估', '[]', 'SKILL', NULL, '["市场/品牌"]', 'MINED', 'SK005985', 4, 2, '[910000096]'),
  ('SK006002', '营销预算分配', '[]', 'SKILL', NULL, '["市场/品牌"]', 'MINED', 'SK005985', 4, 2, '[910000096]'),
  ('SK006003', 'CPL 成本核算', '[]', 'SKILL', NULL, '["市场/品牌"]', 'MINED', 'SK005985', 4, 2, '[910000096]'),
  ('SK006004', '数字广告投放', '[]', 'SKILL', NULL, '["市场/品牌"]', 'MINED', 'SK005984', 3, 2, '[910000096]'),
  ('SK006005', '信息流投放', '[]', 'SKILL', NULL, '["市场/品牌"]', 'MINED', 'SK006004', 4, 2, '[910000096]'),
  ('SK006006', '搜索竞价投放', '[]', 'SKILL', NULL, '["市场/品牌"]', 'MINED', 'SK006004', 4, 2, '[910000096]'),
  ('SK006007', 'SEM 账户搭建', '[]', 'SKILL', NULL, '["市场/品牌"]', 'MINED', 'SK006004', 4, 2, '[910000096]'),
  ('SK006008', '关键词分组', '[]', 'SKILL', NULL, '["市场/品牌"]', 'MINED', 'SK006004', 4, 2, '[910000096]'),
  ('SK006009', '创意撰写规范', '[]', 'SKILL', NULL, '["市场/品牌"]', 'MINED', 'SK006004', 4, 2, '[910000096]'),
  ('SK006010', '搜索词报告分析', '[]', 'SKILL', NULL, '["市场/品牌"]', 'MINED', 'SK006004', 4, 2, '[910000096]'),
  ('SK006011', '否定关键词运营', '[]', 'SKILL', NULL, '["市场/品牌"]', 'MINED', 'SK006004', 4, 2, '[910000096]'),
  ('SK006012', '落地页承接优化', '[]', 'SKILL', NULL, '["市场/品牌"]', 'MINED', 'SK006004', 4, 2, '[910000096]'),
  ('SK006013', '出价策略调整', '[]', 'SKILL', NULL, '["市场/品牌"]', 'MINED', 'SK006004', 4, 2, '[910000096]'),
  ('SK006014', '账户结构优化', '[]', 'SKILL', NULL, '["市场/品牌"]', 'MINED', 'SK006004', 4, 2, '[910000096]'),
  ('SK006015', '投放数据复盘', '[]', 'SKILL', NULL, '["市场/品牌"]', 'MINED', 'SK006004', 4, 2, '[910000096]'),
  ('SK006016', 'ROI 核算', '[]', 'SKILL', NULL, '["市场/品牌"]', 'MINED', 'SK006004', 4, 2, '[910000096]'),
  ('SK006017', 'CPA 优化', '[]', 'SKILL', NULL, '["市场/品牌"]', 'MINED', 'SK006004', 4, 2, '[910000096]'),
  ('SK006018', '消耗节奏控制', '[]', 'SKILL', NULL, '["市场/品牌"]', 'MINED', 'SK006004', 4, 2, '[910000096]'),
  ('SK006019', '超成本预警', '[]', 'SKILL', NULL, '["市场/品牌"]', 'MINED', 'SK006004', 4, 2, '[910000096]'),
  ('SK006020', '起量策略', '[]', 'SKILL', NULL, '["市场/品牌"]', 'MINED', 'SK006004', 4, 2, '[910000096]'),
  ('SK006021', '素材AB测试', '[]', 'SKILL', NULL, '["市场/品牌"]', 'MINED', 'SK006004', 4, 2, '[910000096]'),
  ('SK006022', '爆款素材拆解', '[]', 'SKILL', NULL, '["市场/品牌"]', 'MINED', 'SK006004', 4, 2, '[910000096]'),
  ('SK006023', '星图下单', '[]', 'SKILL', NULL, '["市场/品牌"]', 'MINED', 'SK006004', 4, 2, '[910000096]'),
  ('SK006024', '聚星任务', '[]', 'SKILL', NULL, '["市场/品牌"]', 'MINED', 'SK006004', 4, 2, '[910000096]'),
  ('SK006025', '互选广告', '[]', 'SKILL', NULL, '["市场/品牌"]', 'MINED', 'SK006004', 4, 2, '[910000096]'),
  ('SK006026', '原生信息流', '[]', 'SKILL', NULL, '["市场/品牌"]', 'MINED', 'SK006004', 4, 2, '[910000096]'),
  ('SK006027', '开屏合约投放', '[]', 'SKILL', NULL, '["市场/品牌"]', 'MINED', 'SK006004', 4, 2, '[910000096]'),
  ('SK006028', 'SEO 站内优化', '[]', 'SKILL', NULL, '["市场/品牌"]', 'MINED', 'SK006004', 4, 2, '[910000096]'),
  ('SK006029', '外链建设策略', '[]', 'SKILL', NULL, '["市场/品牌"]', 'MINED', 'SK006004', 4, 2, '[910000096]'),
  ('SK006030', '站点地图提交', '[]', 'SKILL', NULL, '["市场/品牌"]', 'MINED', 'SK006004', 4, 2, '[910000096]'),
  ('SK006031', '收录诊断', '[]', 'SKILL', NULL, '["市场/品牌"]', 'MINED', 'SK006004', 4, 2, '[910000096]'),
  ('SK006032', '排名监控', '[]', 'SKILL', NULL, '["市场/品牌"]', 'MINED', 'SK006004', 4, 2, '[910000096]'),
  ('SK006033', '流量降权恢复', '[]', 'SKILL', NULL, '["市场/品牌"]', 'MINED', 'SK006004', 4, 2, '[910000096]');
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK006034', '公关与内容营销', '[]', 'SKILL', NULL, '["市场/品牌"]', 'LLM_GEN', 'SK005984', 3, 2, NULL),
  ('SK006035', '新闻稿撰写', '[]', 'SKILL', NULL, '["市场/品牌"]', 'LLM_GEN', 'SK006034', 4, 2, NULL),
  ('SK006036', '媒体关系维护', '[]', 'SKILL', NULL, '["市场/品牌"]', 'LLM_GEN', 'SK006034', 4, 2, NULL),
  ('SK006037', '媒体资源盘点', '[]', 'SKILL', NULL, '["市场/品牌"]', 'LLM_GEN', 'SK006034', 4, 2, NULL),
  ('SK006038', '发布会策划', '[]', 'SKILL', NULL, '["市场/品牌"]', 'LLM_GEN', 'SK006034', 4, 2, NULL),
  ('SK006039', '媒体邀约执行', '[]', 'SKILL', NULL, '["市场/品牌"]', 'LLM_GEN', 'SK006034', 4, 2, NULL),
  ('SK006040', '专访安排', '[]', 'SKILL', NULL, '["市场/品牌"]', 'LLM_GEN', 'SK006034', 4, 2, NULL),
  ('SK006041', '舆情监测体系', '[]', 'SKILL', NULL, '["市场/品牌"]', 'LLM_GEN', 'SK006034', 4, 2, NULL),
  ('SK006042', '负面舆情应对', '[]', 'SKILL', NULL, '["市场/品牌"]', 'LLM_GEN', 'SK006034', 4, 2, NULL),
  ('SK006043', '危机声明撰写', '[]', 'SKILL', NULL, '["市场/品牌"]', 'LLM_GEN', 'SK006034', 4, 2, NULL),
  ('SK006044', 'KOL 关系维护', '[]', 'SKILL', NULL, '["市场/品牌"]', 'LLM_GEN', 'SK006034', 4, 2, NULL),
  ('SK006045', '白皮书策划', '[]', 'SKILL', NULL, '["市场/品牌"]', 'LLM_GEN', 'SK006034', 4, 2, NULL),
  ('SK006046', '案例营销包装', '[]', 'SKILL', NULL, '["市场/品牌"]', 'LLM_GEN', 'SK006034', 4, 2, NULL),
  ('SK006047', '行业奖项申报', '[]', 'SKILL', NULL, '["市场/品牌"]', 'LLM_GEN', 'SK006034', 4, 2, NULL),
  ('SK006048', '行业峰会参与', '[]', 'SKILL', NULL, '["市场/品牌"]', 'LLM_GEN', 'SK006034', 4, 2, NULL),
  ('SK006049', '赞助合作评估', '[]', 'SKILL', NULL, '["市场/品牌"]', 'LLM_GEN', 'SK006034', 4, 2, NULL),
  ('SK006050', 'ESG 传播', '[]', 'SKILL', NULL, '["市场/品牌"]', 'LLM_GEN', 'SK006034', 4, 2, NULL),
  ('SK006051', '雇主品牌内容', '[]', 'SKILL', NULL, '["市场/品牌"]', 'LLM_GEN', 'SK006034', 4, 2, NULL),
  ('SK006052', '创始人 IP 打造', '[]', 'SKILL', NULL, '["市场/品牌"]', 'LLM_GEN', 'SK006034', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK005984 市场与商业化营销 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006034 公关与内容营销 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006035 新闻稿撰写 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006036 媒体关系维护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006037 媒体资源盘点 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006038 发布会策划 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006039 媒体邀约执行 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006040 专访安排 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006041 舆情监测体系 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006042 负面舆情应对 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006043 危机声明撰写 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006044 KOL 关系维护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006045 白皮书策划 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006046 案例营销包装 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006047 行业奖项申报 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006048 行业峰会参与 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006049 赞助合作评估 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006050 ESG 传播 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006051 雇主品牌内容 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006052 创始人 IP 打造 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-001 互联网/AI × 职能 销售与商务拓展 | 2026-11-29 | 行业码: BOSS-001、GB-64、GB-65 | 编码区间 SK006053~SK006109 | 来源清单
-- [910000092] 第56次中国互联网络发展状况统计报告 | 中国互联网络信息中心 | https://www.cnnic.net.cn/NMediaFile/2025/0730/MAIN1753846666507QEK67ZS9DH.pdf | 覆盖: B端销售/广告销售/渠道商务/商务合同约100词 | 缺口: 零售终端导购归新零售/消费品文件，本批聚焦互联网 toB 与商业化销售
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK006053', '销售与商务拓展', '[]', 'SKILL', NULL, '["销售"]', 'LLM_GEN', 'SK004814', 2, 2, NULL),
  ('SK006054', 'B端销售方法', '[]', 'SKILL', NULL, '["销售"]', 'LLM_GEN', 'SK006053', 3, 2, NULL),
  ('SK006055', '客户线索管理', '[]', 'SKILL', NULL, '["销售"]', 'LLM_GEN', 'SK006054', 4, 2, NULL),
  ('SK006056', '线索清洗分层', '[]', 'SKILL', NULL, '["销售"]', 'LLM_GEN', 'SK006054', 4, 2, NULL),
  ('SK006057', '商机阶段管理', '[]', 'SKILL', NULL, '["销售"]', 'LLM_GEN', 'SK006054', 4, 2, NULL),
  ('SK006058', '客户拜访计划', '[]', 'SKILL', NULL, '["销售"]', 'LLM_GEN', 'SK006054', 4, 2, NULL),
  ('SK006059', '客户需求诊断', '[]', 'SKILL', NULL, '["销售"]', 'LLM_GEN', 'SK006054', 4, 2, NULL),
  ('SK006060', '方案讲标', '[]', 'SKILL', NULL, '["销售"]', 'LLM_GEN', 'SK006054', 4, 2, NULL),
  ('SK006061', 'POC 验证支持', '[]', 'SKILL', NULL, '["销售"]', 'LLM_GEN', 'SK006054', 4, 2, NULL),
  ('SK006062', '招投标文件', '[]', 'SKILL', NULL, '["销售"]', 'LLM_GEN', 'SK006054', 4, 2, NULL),
  ('SK006063', '竞标策略', '[]', 'SKILL', NULL, '["销售"]', 'LLM_GEN', 'SK006054', 4, 2, NULL),
  ('SK006064', '商务谈判策略', '[]', 'SKILL', NULL, '["销售"]', 'LLM_GEN', 'SK006054', 4, 2, NULL),
  ('SK006065', '报价方案设计', '[]', 'SKILL', NULL, '["销售"]', 'LLM_GEN', 'SK006054', 4, 2, NULL),
  ('SK006066', '折扣审批流程', '[]', 'SKILL', NULL, '["销售"]', 'LLM_GEN', 'SK006054', 4, 2, NULL),
  ('SK006067', '合同条款评审', '[]', 'SKILL', NULL, '["销售"]', 'LLM_GEN', 'SK006054', 4, 2, NULL),
  ('SK006068', '回款跟进', '[]', 'SKILL', NULL, '["销售"]', 'LLM_GEN', 'SK006054', 4, 2, NULL),
  ('SK006069', '续约管理', '[]', 'SKILL', NULL, '["销售"]', 'LLM_GEN', 'SK006054', 4, 2, NULL),
  ('SK006070', '客户升单', '[]', 'SKILL', NULL, '["销售"]', 'LLM_GEN', 'SK006054', 4, 2, NULL),
  ('SK006071', '大客户关系维护', '[]', 'SKILL', NULL, '["销售"]', 'LLM_GEN', 'SK006054', 4, 2, NULL),
  ('SK006072', '决策链梳理', '[]', 'SKILL', NULL, '["销售"]', 'LLM_GEN', 'SK006054', 4, 2, NULL),
  ('SK006073', '客户成功协同', '[]', 'SKILL', NULL, '["销售"]', 'LLM_GEN', 'SK006054', 4, 2, NULL),
  ('SK006074', '销售 forecast', '[]', 'SKILL', NULL, '["销售"]', 'LLM_GEN', 'SK006054', 4, 2, NULL),
  ('SK006075', '销售漏斗管理', '[]', 'SKILL', NULL, '["销售"]', 'LLM_GEN', 'SK006054', 4, 2, NULL),
  ('SK006076', 'CRM 系统录入', '[]', 'SKILL', NULL, '["销售"]', 'LLM_GEN', 'SK006054', 4, 2, NULL),
  ('SK006077', '销售话术库', '[]', 'SKILL', NULL, '["销售"]', 'LLM_GEN', 'SK006054', 4, 2, NULL),
  ('SK006078', '异议处理话术', '[]', 'SKILL', NULL, '["销售"]', 'LLM_GEN', 'SK006054', 4, 2, NULL),
  ('SK006079', '广告商业化销售', '[]', 'SKILL', NULL, '["销售"]', 'LLM_GEN', 'SK006053', 3, 2, NULL),
  ('SK006080', '广告刊例报价', '[]', 'SKILL', NULL, '["销售"]', 'LLM_GEN', 'SK006079', 4, 2, NULL),
  ('SK006081', '媒介方案设计', '[]', 'SKILL', NULL, '["销售"]', 'LLM_GEN', 'SK006079', 4, 2, NULL),
  ('SK006082', '排期下单', '[]', 'SKILL', NULL, '["销售"]', 'LLM_GEN', 'SK006079', 4, 2, NULL),
  ('SK006083', '素材需求收集', '[]', 'SKILL', NULL, '["销售"]', 'LLM_GEN', 'SK006079', 4, 2, NULL),
  ('SK006084', '审核合规对接', '[]', 'SKILL', NULL, '["销售"]', 'LLM_GEN', 'SK006079', 4, 2, NULL),
  ('SK006085', '投放效果跟进', '[]', 'SKILL', NULL, '["销售"]', 'LLM_GEN', 'SK006079', 4, 2, NULL),
  ('SK006086', '优化周报输出', '[]', 'SKILL', NULL, '["销售"]', 'LLM_GEN', 'SK006079', 4, 2, NULL),
  ('SK006087', '续投谈判', '[]', 'SKILL', NULL, '["销售"]', 'LLM_GEN', 'SK006079', 4, 2, NULL),
  ('SK006088', '行业代理管理', '[]', 'SKILL', NULL, '["销售"]', 'LLM_GEN', 'SK006079', 4, 2, NULL),
  ('SK006089', '返点政策核算', '[]', 'SKILL', NULL, '["销售"]', 'LLM_GEN', 'SK006079', 4, 2, NULL),
  ('SK006090', '账期管理', '[]', 'SKILL', NULL, '["销售"]', 'LLM_GEN', 'SK006079', 4, 2, NULL),
  ('SK006091', '欠款催收', '[]', 'SKILL', NULL, '["销售"]', 'LLM_GEN', 'SK006079', 4, 2, NULL),
  ('SK006092', 'KA 客户维护', '[]', 'SKILL', NULL, '["销售"]', 'LLM_GEN', 'SK006079', 4, 2, NULL),
  ('SK006093', '行业解决方案包装', '[]', 'SKILL', NULL, '["销售"]', 'LLM_GEN', 'SK006079', 4, 2, NULL),
  ('SK006094', '竞品媒体对比', '[]', 'SKILL', NULL, '["销售"]', 'LLM_GEN', 'SK006079', 4, 2, NULL),
  ('SK006095', '品牌客户提案', '[]', 'SKILL', NULL, '["销售"]', 'LLM_GEN', 'SK006079', 4, 2, NULL),
  ('SK006096', '效果客户运营', '[]', 'SKILL', NULL, '["销售"]', 'LLM_GEN', 'SK006079', 4, 2, NULL),
  ('SK006097', '消耗预警跟进', '[]', 'SKILL', NULL, '["销售"]', 'LLM_GEN', 'SK006079', 4, 2, NULL),
  ('SK006098', '渠道与生态商务', '[]', 'SKILL', NULL, '["销售"]', 'LLM_GEN', 'SK006053', 3, 2, NULL),
  ('SK006099', '渠道招募策略', '[]', 'SKILL', NULL, '["销售"]', 'LLM_GEN', 'SK006098', 4, 2, NULL),
  ('SK006100', '渠道政策设计', '[]', 'SKILL', NULL, '["销售"]', 'LLM_GEN', 'SK006098', 4, 2, NULL),
  ('SK006101', '渠道激励考核', '[]', 'SKILL', NULL, '["销售"]', 'LLM_GEN', 'SK006098', 4, 2, NULL),
  ('SK006102', '渠道冲突协调', '[]', 'SKILL', NULL, '["销售"]', 'LLM_GEN', 'SK006098', 4, 2, NULL);
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK006103', '分销体系管理', '[]', 'SKILL', NULL, '["销售"]', 'LLM_GEN', 'SK006098', 4, 2, NULL),
  ('SK006104', '代理商管理', '[]', 'SKILL', NULL, '["销售"]', 'LLM_GEN', 'SK006098', 4, 2, NULL),
  ('SK006105', '返佣结算', '[]', 'SKILL', NULL, '["销售"]', 'LLM_GEN', 'SK006098', 4, 2, NULL),
  ('SK006106', '生态合作伙伴分级', '[]', 'SKILL', NULL, '["销售"]', 'LLM_GEN', 'SK006098', 4, 2, NULL),
  ('SK006107', '联合解决方案', '[]', 'SKILL', NULL, '["销售"]', 'LLM_GEN', 'SK006098', 4, 2, NULL),
  ('SK006108', '技术伙伴对接', '[]', 'SKILL', NULL, '["销售"]', 'LLM_GEN', 'SK006098', 4, 2, NULL),
  ('SK006109', '市场共拓计划', '[]', 'SKILL', NULL, '["销售"]', 'LLM_GEN', 'SK006098', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK006053 销售与商务拓展 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006054 B端销售方法 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006055 客户线索管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006056 线索清洗分层 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006057 商机阶段管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006058 客户拜访计划 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006059 客户需求诊断 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006060 方案讲标 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006061 POC 验证支持 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006062 招投标文件 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006063 竞标策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006064 商务谈判策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006065 报价方案设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006066 折扣审批流程 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006067 合同条款评审 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006068 回款跟进 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006069 续约管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006070 客户升单 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006071 大客户关系维护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006072 决策链梳理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006073 客户成功协同 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006074 销售 forecast | LLM_GEN 待人工补充来源
-- [REVIEW] SK006075 销售漏斗管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006076 CRM 系统录入 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006077 销售话术库 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006078 异议处理话术 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006079 广告商业化销售 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006080 广告刊例报价 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006081 媒介方案设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006082 排期下单 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006083 素材需求收集 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006084 审核合规对接 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006085 投放效果跟进 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006086 优化周报输出 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006087 续投谈判 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006088 行业代理管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006089 返点政策核算 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006090 账期管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006091 欠款催收 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006092 KA 客户维护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006093 行业解决方案包装 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006094 竞品媒体对比 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006095 品牌客户提案 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006096 效果客户运营 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006097 消耗预警跟进 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006098 渠道与生态商务 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006099 渠道招募策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006100 渠道政策设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006101 渠道激励考核 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006102 渠道冲突协调 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006103 分销体系管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006104 代理商管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006105 返佣结算 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006106 生态合作伙伴分级 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006107 联合解决方案 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006108 技术伙伴对接 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006109 市场共拓计划 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-001 互联网/AI × 职能 客户成功与客户服务 | 2026-11-29 | 行业码: BOSS-001、GB-64、GB-65 | 编码区间 SK006110~SK006153 | 来源清单
-- [910000092] 第56次中国互联网络发展状况统计报告 | 中国互联网络信息中心 | https://www.cnnic.net.cn/NMediaFile/2025/0730/MAIN1753846666507QEK67ZS9DH.pdf | 覆盖: 客户成功/在线客服/智能客服/服务质量管理约90词 | 缺口: 电话外呼型客服细节留 F 板块，本批聚焦互联网平台与SaaS服务场景
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK006110', '客户成功与客户服务', '[]', 'SKILL', NULL, '["客户成功/售后"]', 'LLM_GEN', 'SK004814', 2, 2, NULL),
  ('SK006111', '客户成功管理', '[]', 'SKILL', NULL, '["客户成功/售后"]', 'LLM_GEN', 'SK006110', 3, 2, NULL),
  ('SK006112', '客户 onboarding 设计', '[]', 'SKILL', NULL, '["客户成功/售后"]', 'LLM_GEN', 'SK006111', 4, 2, NULL),
  ('SK006113', '实施交付排期', '[]', 'SKILL', NULL, '["客户成功/售后"]', 'LLM_GEN', 'SK006111', 4, 2, NULL),
  ('SK006114', '客户健康分体系', '[]', 'SKILL', NULL, '["客户成功/售后"]', 'LLM_GEN', 'SK006111', 4, 2, NULL),
  ('SK006115', '活跃度监测', '[]', 'SKILL', NULL, '["客户成功/售后"]', 'LLM_GEN', 'SK006111', 4, 2, NULL),
  ('SK006116', '使用深度分析', '[]', 'SKILL', NULL, '["客户成功/售后"]', 'LLM_GEN', 'SK006111', 4, 2, NULL),
  ('SK006117', '续费预警', '[]', 'SKILL', NULL, '["客户成功/售后"]', 'LLM_GEN', 'SK006111', 4, 2, NULL),
  ('SK006118', '增购机会识别', '[]', 'SKILL', NULL, '["客户成功/售后"]', 'LLM_GEN', 'SK006111', 4, 2, NULL),
  ('SK006119', '客户业务复盘', '[]', 'SKILL', NULL, '["客户成功/售后"]', 'LLM_GEN', 'SK006111', 4, 2, NULL),
  ('SK006120', '最佳实践输出', '[]', 'SKILL', NULL, '["客户成功/售后"]', 'LLM_GEN', 'SK006111', 4, 2, NULL),
  ('SK006121', '客户培训课程', '[]', 'SKILL', NULL, '["客户成功/售后"]', 'LLM_GEN', 'SK006111', 4, 2, NULL),
  ('SK006122', '操作手册编写', '[]', 'SKILL', NULL, '["客户成功/售后"]', 'LLM_GEN', 'SK006111', 4, 2, NULL),
  ('SK006123', 'FAQ 知识库维护', '[]', 'SKILL', NULL, '["客户成功/售后"]', 'LLM_GEN', 'SK006111', 4, 2, NULL),
  ('SK006124', '客户满意度调研', '[]', 'SKILL', NULL, '["客户成功/售后"]', 'LLM_GEN', 'SK006111', 4, 2, NULL),
  ('SK006125', 'NPS 调研执行', '[]', 'SKILL', NULL, '["客户成功/售后"]', 'LLM_GEN', 'SK006111', 4, 2, NULL),
  ('SK006126', '客诉升级处理', '[]', 'SKILL', NULL, '["客户成功/售后"]', 'LLM_GEN', 'SK006111', 4, 2, NULL),
  ('SK006127', '服务 SLA 制定', '[]', 'SKILL', NULL, '["客户成功/售后"]', 'LLM_GEN', 'SK006111', 4, 2, NULL),
  ('SK006128', '服务工单流转', '[]', 'SKILL', NULL, '["客户成功/售后"]', 'LLM_GEN', 'SK006111', 4, 2, NULL),
  ('SK006129', '多层级客户沟通', '[]', 'SKILL', NULL, '["客户成功/售后"]', 'LLM_GEN', 'SK006111', 4, 2, NULL),
  ('SK006130', '在线客服运营', '[]', 'SKILL', NULL, '["客户成功/售后"]', 'LLM_GEN', 'SK006110', 3, 2, NULL),
  ('SK006131', '在线客服话术', '[]', 'SKILL', NULL, '["客户成功/售后"]', 'LLM_GEN', 'SK006130', 4, 2, NULL),
  ('SK006132', '客服排班管理', '[]', 'SKILL', NULL, '["客户成功/售后"]', 'LLM_GEN', 'SK006130', 4, 2, NULL),
  ('SK006133', '会话分配策略', '[]', 'SKILL', NULL, '["客户成功/售后"]', 'LLM_GEN', 'SK006130', 4, 2, NULL),
  ('SK006134', '首次响应时长', '[]', 'SKILL', NULL, '["客户成功/售后"]', 'LLM_GEN', 'SK006130', 4, 2, NULL),
  ('SK006135', '问题一次解决率', '[]', 'SKILL', NULL, '["客户成功/售后"]', 'LLM_GEN', 'SK006130', 4, 2, NULL),
  ('SK006136', '转接规则设计', '[]', 'SKILL', NULL, '["客户成功/售后"]', 'LLM_GEN', 'SK006130', 4, 2, NULL),
  ('SK006137', '工单 SLA 监控', '[]', 'SKILL', NULL, '["客户成功/售后"]', 'LLM_GEN', 'SK006130', 4, 2, NULL),
  ('SK006138', '催单处理流程', '[]', 'SKILL', NULL, '["客户成功/售后"]', 'LLM_GEN', 'SK006130', 4, 2, NULL),
  ('SK006139', '退款审核流程', '[]', 'SKILL', NULL, '["客户成功/售后"]', 'LLM_GEN', 'SK006130', 4, 2, NULL),
  ('SK006140', '赔付规则执行', '[]', 'SKILL', NULL, '["客户成功/售后"]', 'LLM_GEN', 'SK006130', 4, 2, NULL),
  ('SK006141', '纠纷调解', '[]', 'SKILL', NULL, '["客户成功/售后"]', 'LLM_GEN', 'SK006130', 4, 2, NULL),
  ('SK006142', '恶意用户识别', '[]', 'SKILL', NULL, '["客户成功/售后"]', 'LLM_GEN', 'SK006130', 4, 2, NULL),
  ('SK006143', '舆情客诉联动', '[]', 'SKILL', NULL, '["客户成功/售后"]', 'LLM_GEN', 'SK006130', 4, 2, NULL),
  ('SK006144', '服务质检抽样', '[]', 'SKILL', NULL, '["客户成功/售后"]', 'LLM_GEN', 'SK006130', 4, 2, NULL),
  ('SK006145', '客服绩效指标', '[]', 'SKILL', NULL, '["客户成功/售后"]', 'LLM_GEN', 'SK006130', 4, 2, NULL),
  ('SK006146', '客服培训认证', '[]', 'SKILL', NULL, '["客户成功/售后"]', 'LLM_GEN', 'SK006130', 4, 2, NULL),
  ('SK006147', '情绪劳动辅导', '[]', 'SKILL', NULL, '["客户成功/售后"]', 'LLM_GEN', 'SK006130', 4, 2, NULL),
  ('SK006148', '智能客服机器人', '[]', 'SKILL', NULL, '["客户成功/售后"]', 'LLM_GEN', 'SK006130', 4, 2, NULL),
  ('SK006149', '意图知识库维护', '[]', 'SKILL', NULL, '["客户成功/售后"]', 'LLM_GEN', 'SK006130', 4, 2, NULL),
  ('SK006150', '机器人转人工策略', '[]', 'SKILL', NULL, '["客户成功/售后"]', 'LLM_GEN', 'SK006130', 4, 2, NULL),
  ('SK006151', '答案命中率优化', '[]', 'SKILL', NULL, '["客户成功/售后"]', 'LLM_GEN', 'SK006130', 4, 2, NULL),
  ('SK006152', '多轮对话设计', '[]', 'SKILL', NULL, '["客户成功/售后"]', 'LLM_GEN', 'SK006130', 4, 2, NULL),
  ('SK006153', '语音客服质检', '[]', 'SKILL', NULL, '["客户成功/售后"]', 'LLM_GEN', 'SK006130', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK006110 客户成功与客户服务 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006111 客户成功管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006112 客户 onboarding 设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006113 实施交付排期 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006114 客户健康分体系 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006115 活跃度监测 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006116 使用深度分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006117 续费预警 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006118 增购机会识别 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006119 客户业务复盘 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006120 最佳实践输出 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006121 客户培训课程 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006122 操作手册编写 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006123 FAQ 知识库维护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006124 客户满意度调研 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006125 NPS 调研执行 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006126 客诉升级处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006127 服务 SLA 制定 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006128 服务工单流转 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006129 多层级客户沟通 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006130 在线客服运营 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006131 在线客服话术 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006132 客服排班管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006133 会话分配策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006134 首次响应时长 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006135 问题一次解决率 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006136 转接规则设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006137 工单 SLA 监控 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006138 催单处理流程 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006139 退款审核流程 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006140 赔付规则执行 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006141 纠纷调解 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006142 恶意用户识别 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006143 舆情客诉联动 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006144 服务质检抽样 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006145 客服绩效指标 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006146 客服培训认证 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006147 情绪劳动辅导 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006148 智能客服机器人 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006149 意图知识库维护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006150 机器人转人工策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006151 答案命中率优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006152 多轮对话设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006153 语音客服质检 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-001 互联网/AI × 职能 项目管理与技术管理 | 2026-11-29 | 行业码: BOSS-001、GB-64、GB-65 | 编码区间 SK006154~SK006200 | 来源清单
-- [910000092] 第56次中国互联网络发展状况统计报告 | 中国互联网络信息中心 | https://www.cnnic.net.cn/NMediaFile/2025/0730/MAIN1753846666507QEK67ZS9DH.pdf | 覆盖: 敏捷交付/项目治理/技术管理/组织效能约90词 | 缺口: 制造业项目管理归 B 板块，本批聚焦互联网研发交付管理
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK006154', '项目管理与技术管理', '[]', 'SKILL', NULL, '["项目管理","管理层/高管"]', 'LLM_GEN', 'SK004814', 2, 2, NULL),
  ('SK006155', '敏捷交付与协作', '[]', 'SKILL', NULL, '["项目管理","管理层/高管"]', 'LLM_GEN', 'SK006154', 3, 2, NULL),
  ('SK006156', 'Scrum 流程主持', '[]', 'SKILL', NULL, '["项目管理","管理层/高管"]', 'LLM_GEN', 'SK006155', 4, 2, NULL),
  ('SK006157', '迭代计划会', '[]', 'SKILL', NULL, '["项目管理","管理层/高管"]', 'LLM_GEN', 'SK006155', 4, 2, NULL),
  ('SK006158', '每日站会组织', '[]', 'SKILL', NULL, '["项目管理","管理层/高管"]', 'LLM_GEN', 'SK006155', 4, 2, NULL),
  ('SK006159', '迭代评审会', '[]', 'SKILL', NULL, '["项目管理","管理层/高管"]', 'LLM_GEN', 'SK006155', 4, 2, NULL),
  ('SK006160', '回顾会引导', '[]', 'SKILL', NULL, '["项目管理","管理层/高管"]', 'LLM_GEN', 'SK006155', 4, 2, NULL),
  ('SK006161', '看板方法实践', '[]', 'SKILL', NULL, '["项目管理","管理层/高管"]', 'LLM_GEN', 'SK006155', 4, 2, NULL),
  ('SK006162', 'WIP 限制管理', '[]', 'SKILL', NULL, '["项目管理","管理层/高管"]', 'LLM_GEN', 'SK006155', 4, 2, NULL),
  ('SK006163', '需求切片拆分', '[]', 'SKILL', NULL, '["项目管理","管理层/高管"]', 'LLM_GEN', 'SK006155', 4, 2, NULL),
  ('SK006164', '速率基线管理', '[]', 'SKILL', NULL, '["项目管理","管理层/高管"]', 'LLM_GEN', 'SK006155', 4, 2, NULL),
  ('SK006165', '跨团队依赖协调', '[]', 'SKILL', NULL, '["项目管理","管理层/高管"]', 'LLM_GEN', 'SK006155', 4, 2, NULL),
  ('SK006166', '接口联调排期', '[]', 'SKILL', NULL, '["项目管理","管理层/高管"]', 'LLM_GEN', 'SK006155', 4, 2, NULL),
  ('SK006167', '关键路径识别', '[]', 'SKILL', NULL, '["项目管理","管理层/高管"]', 'LLM_GEN', 'SK006155', 4, 2, NULL),
  ('SK006168', '延期风险预警', '[]', 'SKILL', NULL, '["项目管理","管理层/高管"]', 'LLM_GEN', 'SK006155', 4, 2, NULL),
  ('SK006169', '资源冲突协调', '[]', 'SKILL', NULL, '["项目管理","管理层/高管"]', 'LLM_GEN', 'SK006155', 4, 2, NULL),
  ('SK006170', '外包协作管理', '[]', 'SKILL', NULL, '["项目管理","管理层/高管"]', 'LLM_GEN', 'SK006155', 4, 2, NULL),
  ('SK006171', '远程协作规范', '[]', 'SKILL', NULL, '["项目管理","管理层/高管"]', 'LLM_GEN', 'SK006155', 4, 2, NULL),
  ('SK006172', '异步沟通机制', '[]', 'SKILL', NULL, '["项目管理","管理层/高管"]', 'LLM_GEN', 'SK006155', 4, 2, NULL),
  ('SK006173', '文档沉淀文化', '[]', 'SKILL', NULL, '["项目管理","管理层/高管"]', 'LLM_GEN', 'SK006155', 4, 2, NULL),
  ('SK006174', '会议纪要跟进', '[]', 'SKILL', NULL, '["项目管理","管理层/高管"]', 'LLM_GEN', 'SK006155', 4, 2, NULL),
  ('SK006175', '决策记录管理', '[]', 'SKILL', NULL, '["项目管理","管理层/高管"]', 'LLM_GEN', 'SK006155', 4, 2, NULL),
  ('SK006176', '技术管理与组织', '[]', 'SKILL', NULL, '["项目管理","管理层/高管"]', 'LLM_GEN', 'SK006154', 3, 2, NULL),
  ('SK006177', '技术团队梯队建设', '[]', 'SKILL', NULL, '["项目管理","管理层/高管"]', 'LLM_GEN', 'SK006176', 4, 2, NULL),
  ('SK006178', '招聘面试官协作', '[]', 'SKILL', NULL, '["项目管理","管理层/高管"]', 'LLM_GEN', 'SK006176', 4, 2, NULL),
  ('SK006179', '技术人才盘点', '[]', 'SKILL', NULL, '["项目管理","管理层/高管"]', 'LLM_GEN', 'SK006176', 4, 2, NULL),
  ('SK006180', '绩效面谈执行', '[]', 'SKILL', NULL, '["项目管理","管理层/高管"]', 'LLM_GEN', 'SK006176', 4, 2, NULL),
  ('SK006181', '技术晋升评审', '[]', 'SKILL', NULL, '["项目管理","管理层/高管"]', 'LLM_GEN', 'SK006176', 4, 2, NULL),
  ('SK006182', '代码文化营造', '[]', 'SKILL', NULL, '["项目管理","管理层/高管"]', 'LLM_GEN', 'SK006176', 4, 2, NULL),
  ('SK006183', '技术债治理规划', '[]', 'SKILL', NULL, '["项目管理","管理层/高管"]', 'LLM_GEN', 'SK006176', 4, 2, NULL),
  ('SK006184', '架构评审组织', '[]', 'SKILL', NULL, '["项目管理","管理层/高管"]', 'LLM_GEN', 'SK006176', 4, 2, NULL),
  ('SK006185', '技术选型决策', '[]', 'SKILL', NULL, '["项目管理","管理层/高管"]', 'LLM_GEN', 'SK006176', 4, 2, NULL),
  ('SK006186', '技术 radar 维护', '[]', 'SKILL', NULL, '["项目管理","管理层/高管"]', 'LLM_GEN', 'SK006176', 4, 2, NULL),
  ('SK006187', '跨部门技术协同', '[]', 'SKILL', NULL, '["项目管理","管理层/高管"]', 'LLM_GEN', 'SK006176', 4, 2, NULL),
  ('SK006188', '事故管理机制', '[]', 'SKILL', NULL, '["项目管理","管理层/高管"]', 'LLM_GEN', 'SK006176', 4, 2, NULL),
  ('SK006189', 'On-call 机制管理', '[]', 'SKILL', NULL, '["项目管理","管理层/高管"]', 'LLM_GEN', 'SK006176', 4, 2, NULL),
  ('SK006190', '团队容量规划', '[]', 'SKILL', NULL, '["项目管理","管理层/高管"]', 'LLM_GEN', 'SK006176', 4, 2, NULL),
  ('SK006191', 'OKR 制定拆解', '[]', 'SKILL', NULL, '["项目管理","管理层/高管"]', 'LLM_GEN', 'SK006176', 4, 2, NULL),
  ('SK006192', '1on1 沟通实践', '[]', 'SKILL', NULL, '["项目管理","管理层/高管"]', 'LLM_GEN', 'SK006176', 4, 2, NULL),
  ('SK006193', '新人导师机制', '[]', 'SKILL', NULL, '["项目管理","管理层/高管"]', 'LLM_GEN', 'SK006176', 4, 2, NULL),
  ('SK006194', '知识分享机制', '[]', 'SKILL', NULL, '["项目管理","管理层/高管"]', 'LLM_GEN', 'SK006176', 4, 2, NULL),
  ('SK006195', '创新提案机制', '[]', 'SKILL', NULL, '["项目管理","管理层/高管"]', 'LLM_GEN', 'SK006176', 4, 2, NULL),
  ('SK006196', '技术品牌建设', '[]', 'SKILL', NULL, '["项目管理","管理层/高管"]', 'LLM_GEN', 'SK006176', 4, 2, NULL),
  ('SK006197', '团队能力地图', '[]', 'SKILL', NULL, '["项目管理","管理层/高管"]', 'LLM_GEN', 'SK006176', 4, 2, NULL),
  ('SK006198', '交接管理', '[]', 'SKILL', NULL, '["项目管理","管理层/高管"]', 'LLM_GEN', 'SK006176', 4, 2, NULL),
  ('SK006199', '人才保留策略', '[]', 'SKILL', NULL, '["项目管理","管理层/高管"]', 'LLM_GEN', 'SK006176', 4, 2, NULL),
  ('SK006200', '组织架构调整', '[]', 'SKILL', NULL, '["项目管理","管理层/高管"]', 'LLM_GEN', 'SK006176', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK006154 项目管理与技术管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006155 敏捷交付与协作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006156 Scrum 流程主持 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006157 迭代计划会 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006158 每日站会组织 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006159 迭代评审会 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006160 回顾会引导 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006161 看板方法实践 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006162 WIP 限制管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006163 需求切片拆分 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006164 速率基线管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006165 跨团队依赖协调 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006166 接口联调排期 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006167 关键路径识别 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006168 延期风险预警 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006169 资源冲突协调 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006170 外包协作管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006171 远程协作规范 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006172 异步沟通机制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006173 文档沉淀文化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006174 会议纪要跟进 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006175 决策记录管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006176 技术管理与组织 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006177 技术团队梯队建设 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006178 招聘面试官协作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006179 技术人才盘点 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006180 绩效面谈执行 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006181 技术晋升评审 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006182 代码文化营造 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006183 技术债治理规划 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006184 架构评审组织 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006185 技术选型决策 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006186 技术 radar 维护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006187 跨部门技术协同 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006188 事故管理机制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006189 On-call 机制管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006190 团队容量规划 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006191 OKR 制定拆解 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006192 1on1 沟通实践 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006193 新人导师机制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006194 知识分享机制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006195 创新提案机制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006196 技术品牌建设 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006197 团队能力地图 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006198 交接管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006199 人才保留策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006200 组织架构调整 | LLM_GEN 待人工补充来源
