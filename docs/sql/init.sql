-- 人才推荐系统 init.sql：仅初始化“不生效”的知识草稿和岗位推荐策略模板。
-- 前置：schema.sql已在指定新库执行；由单执行器运行。遇错误须停止并ROLLBACK。
-- 可重复执行：唯一稳定键存在即跳过，不更新已被运营人员维护的记录。
-- 不创建人才、简历、职位、身份范围、当前索引代或runtime_binding；不启用自动归人。
-- 草稿不是已审核知识；规则编译、有效scope派生、评测、发布、激活仍需按技术方案执行。
SET NAMES utf8mb4;
SET time_zone = '+00:00';
START TRANSACTION;

-- 01 空知识包草稿：不插入演示词条，不伪造来源许可与回归结论。
-- 初始checksum是规范JSON({sourceManifest,terms:[],relations:[]})的UTF-8 SHA256。
-- 编辑草稿后必须按09知识方案重算完整包摘要，不能继续使用此初始值。

INSERT INTO knowledge_release (release_key,scope_key,source_manifest_json,checksum,state,created_by,updated_by)
SELECT 'bootstrap-empty-draft-v1','GLOBAL',CAST('{"activationMetadata":{"allowed":false},"baseReleaseId":null,"kind":"EMPTY_BOOTSTRAP_DRAFT","licenseReviewStatus":"PENDING","normalizerVersion":"UNASSIGNED","owner":"UNASSIGNED","packageObjectRef":null,"regressionReportRef":null,"relationPolicyVersion":"UNASSIGNED","reviewRecords":[],"schemaVersion":"knowledge-manifest-v1","sources":[]}' AS JSON),'f4e60c02bea216fad315483ce40afe79aef7262516d91a204377377af51a2aaa',1,'bootstrap','bootstrap'
WHERE NOT EXISTS (SELECT 1 FROM knowledge_release WHERE release_key='bootstrap-empty-draft-v1');

-- 02 以岗找人策略模板：数值为待评测初值；state=1不可用于正式推荐。

INSERT INTO match_policy (policy_key,version_no,rule_tree_json,weight_json,recall_budget_json,knowledge_release_id,state,created_by,updated_by)
SELECT 'BOOTSTRAP_J2T_DRAFT',1,CAST('{"compiled":false,"hardRules":null,"owner":{"kind":"BOOTSTRAP_TEMPLATE","scopeKey":"GLOBAL"},"requiresRecruiterConfirmation":true,"schemaVersion":"match-rule-template-v1","status":"UNCOMPILED"}' AS JSON),CAST('{"dimensions":{"experience":0.15,"industry":0.15,"intent":0.1,"location":0.05,"recency":0.05,"skill":0.3,"title":0.2},"minCoverage":0.6,"normalization":"APPLICABLE_DIMENSIONS_ONLY","rankingFormula":"KNOWN_TIMES_COVERAGE","schemaVersion":"match-weight-v1","unknownPolicy":"REDUCE_COVERAGE"}' AS JSON),CAST('{"EQUIVALENT":300,"FRESH":200,"LEXICAL":500,"RELATED":300,"SCOPE_SCAN":{"batchSize":500,"completion":"ASYNC_MANIFEST"},"SEMANTIC":500,"STRUCTURED":500,"minUniquePerNonEmptyRoute":20,"schemaVersion":"recall-budget-v1","unit":"TALENT"}' AS JSON),r.id,1,'bootstrap','bootstrap'
FROM knowledge_release r WHERE r.release_key='bootstrap-empty-draft-v1' AND r.state=1 AND r.is_deleted=0
AND NOT EXISTS (SELECT 1 FROM match_policy p WHERE p.policy_key='BOOTSTRAP_J2T_DRAFT' AND p.version_no=1);

COMMIT;

-- 03 只读核对：新空库首次初始化预期1个空知识草稿、1个策略草稿。
-- 若已有记录被维护或退役，重复执行只展示当前状态，不强制改回草稿。
SELECT release_key,scope_key,state,checksum FROM knowledge_release WHERE release_key='bootstrap-empty-draft-v1';
SELECT policy_key,version_no,state FROM match_policy
WHERE policy_key='BOOTSTRAP_J2T_DRAFT';
-- 不以空表查询结果证明业务或模型效果已通过；runtime_binding由正式激活命令建立。
