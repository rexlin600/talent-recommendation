# 业务表字段与页面状态

新库在目标 MySQL 业务库内依次执行 [简历](<1. schema_resume.sql>)、[人才](<2. schema_talent.sql>)、[岗位](<3. schema_job.sql>)、[推荐](<4. schema_recommend.sql>)、[知识库](<5. schema_kb.sql>) 和 [共用业务](<6. common.sql>) 的 DDL。

基准 DDL 以当前本机开发库为准，保留表约束、索引、默认值及 MySQL 注释；不保存自增计数。此目录不再维护增量迁移脚本；基准只用于空库，不可拿来覆盖已有业务库。开发环境需要更新结构时，使用空业务库执行最新基准 DDL，再按 [README 中的步骤](../../README.md#公共数据与知识库)导入种子数据。

枚举字段的列注释逐项列出实际存储值和业务含义，包含布尔标记、字符串枚举和适用的 `NULL` 语义。未定义的历史值或预留值不推断含义；开放分类不当作封闭枚举。

业务表通过主键和唯一键保证记录唯一性。下表说明状态字段的业务取值和页面文案。

| 库表字段 | 存储取值与页面用词 | 用途 |
| --- | --- | --- |
| `resume.status` | 1 待解析、2 解析中、3 解析成功、4 解析失败 | 状态 3 有当前有效 `talent_resume` 关系时展示「已关联人才」，其余展示「待核实身份」。无效简历在解析失败中展示原因。 |
| `parse_task.batch_type`、`parse_snapshot.batch_type` | 1 简历、2 岗位 | 同一个任务表和快照表按类型区分；实例 ID 仅在该类型下解释。 |
| `parse_task.batch_status` | 1 已提交、2 处理中、3 全部成功、4 全部失败、5 部分成功或有取消、6 全部取消 | 对批次内每份输入取最近一次有效尝试。取消不计入失败。 |
| `parse_task.batch_type`、`batch_status` | 类型 1 简历、2 岗位；批次 1 待执行、2 执行中、3 成功、4 失败、5 部分成功、6 已取消。 | 批次计数按同一输入的最新有效尝试计算，不重复累计重试。 |
| `parse_snapshot.status` | 1 待执行、2 执行中、3 成功、4 失败、5 已取消 | 对应一次解析尝试，显示在处理日志。简历已入库后重解析失败，保留原档案和入库状态，失败原因记在该次尝试。 |
| `parse_snapshot.quality_status`（岗位） | 1 通过、2 待复核、3 阻断、NULL 尚未判定 | 展示在岗位导入和解析记录。历史值 2 仍可用于发布，发布时继续校验当前档案和来源。 |
| `job.status` | 1 草稿、2 招聘中、3 暂停、4 已关闭、5 已满员、6 待解析、7 解析中、8 解析失败 | 新岗位默认待解析。解析通过后进入草稿，只有符合发布条件的草稿可勾选和发布。暂停、已关闭可重新开启，已满员为终态。 |
| `job_portrait.state` | 1 排队、2 推理中、3 可用、4 失败、NULL 未开始 | 当前生成任务的状态。生成或校准成功后写入 `change_token`，匹配时用它检测条件是否已变化。 |
| `job_portrait_requirement.enabled`、`job_portrait_requirement.priority` | 启用状态为 0 已停用、1 启用。优先级为 1 补充、2 常规、3 高。 | 已停用条件保留原文和校准记录。当前资格核验和召回按生效画像版本读取启用条件及其用途。 |
| `talent.state` | 1 正常、2 停用、3 已归档、4 已合并 | 人才档案状态，供列表筛选及详情显示。 |
| `talent.job_search_status` | 0 未知、1 求职中、2 在看机会、3 暂不考虑 | 求职状态独立于档案状态。 |
| `talent_portrait.state` | 1 待生成、2 可用、3 已撤下、4 生成失败、5 生成中、6 待更新 | 5 保留给历史或接口兼容。读取时会校验已发布画像的来源和修订。 |
| `talent_match_candidate.status`、`bind_type` | 状态：0 待审核、1 已绑定、3 已拒绝；方式：0 手动、1 自动。 | 只记录实际的人才候选和绑定。无候选时不写占位行。 |
| `ops_kb_mapping_occurrence.status` | `pending` 待自动处理、`manual` / `deferred` 待人工决策、`mapped` 已归一、`ignored` 已忽略 | 状态事实源；界面还会将待处理但受人工编辑保护的有效来源引导到待人工决策。 |
| `recommend_window_item.decision` | `eligible` 正式、`reserve` 候补、`review` 待核、`gap` 关键差异、`excluded` 未通过、`incomplete` 缺件 | 仅正式席位分配 position，历史 unknown 状态保留 |
| `recommend_match_item.verdict` | `supported` 满足、`partial` 部分满足、`gap` 明确不满足、`unknown` 资料不足 | 逐条保存岗位条件、人才事实及双方证据快照。 |
| `recommend_match.status` | 1 待查看、2 已查看、3 已采纳、4 已忽略、5 已过期 | 记录匹配被提供后的运营处理状态。人工评价结果另存于 `fit_verdict`。 |

「以岗找人」的项目身份为 `job.id`，不独立建项目表。项目可能正在招聘但未具备可推荐画像。窗口恢复键为岗位和事实版本，而非岗位名称或公司名称；同一窗口中用 `(window_id, talent_id)` 去重。参见[工作台设计](<../02 功能设计/以岗找人/README.md>)。

岗位画像接口提供 `hard`、`preferred`、`tag` 三个业务层级。岗位条件、子项与证据按 `job_portrait.change_token` 发布，使用 `facet_code` 表达核验口径。

简历的来源渠道和平台分别存入 `resume.channel_code` 和 `resume.platform_code`。手动导入、其他类渠道或平台未知时使用平台码 500。岗位画像最低学历的 1 表示高中门槛，简历学历层次的 1 表示「高中及以下」。人才对照遇到缺少具体学历的「高中及以下」记录时，保留待核验结果。

### 档案、绑定与统一解析

字段归属与验证要点见[档案与解析存储边界](档案与解析存储边界.md)。

### 以岗找人规则版

新库按现有六份基准顺序安装，共 58 张表。已使用第四版的库扩展三张推荐表，不另建窗口、评分明细或队列表。升级工具先检查上一版前置结构，随后检查窗口及退役目录。先在隔离副本验证备份恢复、旧唯一键、索引列和迁移影响范围。切换期间暂停旧写入和发布。MySQL DDL 可能分步提交，回退需使用一致备份及对应代码和索引。

以下命令在 `backend/` 目录执行。第一条只预检。第二条包含删除退役表及简历派生列的操作，只用于已确认切换的实例。第三条应没有待升级项。

```sh
uv run --locked python -m tools.upgrade_rule_windows
uv run --locked python -m tools.upgrade_rule_windows --apply --retire-catalog
uv run --locked python -m tools.upgrade_rule_windows
```

只传 `--apply` 时仅补结构。完整迁移将依赖职能词库的条件改为可追溯的业务条件或待核提示，保留原文、复合逻辑和历史自定义分值，要求重新确认受影响的画像。旧来源引用失活，旧信号退出有效集。完整迁移也修正旧版的目录、资格和融合分字段说明，预检结果 `comment_alters` 按涉及的表计数。曾经完成结构切换的库可以重复执行完整迁移，保留历史审核回执。切换后重建受影响的画像和简历、岗位、人才三种检索索引，停用旧版本写入。仅重建岗位和人才将遗留简历映射。操作和回退见[检索升级步骤](<../02 功能设计/以岗找人/ES推荐索引与验收.md#升级步骤>)。原始客户资料和审计依据不作为可用目录继续召回。

| 变更 | 写入和读取 |
|---|---|
| `job_portrait_requirement.rule_spec` 可空 JSON | 原句、父子关系及原出处沿用既有列。新列只存受控检索与核实说明。历史越界硬条件逐岗预览确认 |
| `job_recommend_policy` | 按 `job_id + policy_version` 追加。记录画像令牌、岗位事实版本、父版本、匹配度满分、规则摘要和请求去重键。每一版只有一份 `items` JSON，优先与加分小计从各项求和。未定制时由当前画像生成版本 0 |
| `talent_fact_review` | 按人和候选事实摘要去重。`candidate_json` 保存独立陈述和核准属性，`evidence_refs` 绑定已采纳来源修订，`actions` 记录带请求 ID 的操作。核准后重放至 `talent_portrait_signal` 与 `talent_portrait_evidence`，待 ES 确认发布。失效、撤回和拒绝的原文停止展示 |
| `recommend_window` | 按范围、岗位和请求键幂等。每个 `scope_hash + job_id` 同时只有一个 `active_slot=1`，非活动行取 NULL。目标修订、租约、下次检查、有效期、内容摘要和版号独立保存。运行进度、各路统计和缺件使用 JSON |
| `recommend_window_item` | 每批每人一条。保留完整名次、可空的正式席位、路内命中、核实摘要和证据摘要。按人才 ID 反查受影响窗口，按活动版与位置分页 |
| `recommend_match` | `check_digest` 绑定人岗核实依据，`calc_key` 另含政策版本及分值。生成列 `calc_slot` 使同日改分能保留前一版。未完成核实的技术缺件留在成员摘要。完整条目和按组实得留在 `score_detail` |

发布和回退步骤见[检索索引与验收](<../02 功能设计/以岗找人/ES推荐索引与验收.md#升级步骤>)。实际代码见[增量迁移工具](../../backend/tools/upgrade_rule_windows.py)、[岗位表](<3. schema_job.sql>)和[人才表](<2. schema_talent.sql>)。

### 推荐字段与民族

[推荐字段定义](../../backend/app/common/facets.py)集中维护字段、比较方式和适用范围。[民族枚举](../../backend/app/common/enums/ethnicity.py)保存代码、名称和规范化写法。两者随代码发布，无需导入种子。

### 知识库自动审核与发布

六份基准 DDL 中，知识库主表 10 张、映射出现项及审核事件各 1 张、推荐 5 张。独立调度库不计入业务库。新部署只执行基准脚本和种子，不要追加旧版的队列、倒排和治理迁移。

仅迁移旧实例时，把原兼容投影保留为 `kb_mapping_projection_archive`。它不属于清洁安装，不参与线上查询、写入、统计或授权，仅供授权历史对账。旧实例升级必须以迁移脚本为准，不向已运行数据库重复执行基准 DDL。

| 存储位置 | 当前职责 |
| --- | --- |
| 各目录 `aliases` | 仅接收通过唯一性、范围及类型检查的同义写法。 |
| `kb_skill` | 1 启用、2 停用、3 候选。保留名称、类型、来源与相关概念；审核说明在运营回执，不存技能主表。 |
| `ops_kb_mapping_occurrence` | 映射事实源：来源定位和版本、活动状态、当前生效引用和决定快照。`review_id` 仍只表示人工审核关系；`effective_review_id` 关联生成当前决定的审核事件，可为空。 |
| `ops_kb_mapping_review_event` | 审核和维护事件：自动尝试、人工决定、局部或全局范围以及幂等回执。`judge_attempt` 仅记录尝试，不表示模型结论已应用。 |
| `kb_school`、`kb_company` | 院校直接保存 QS 年份和名次，企业分别保存《财富》中国和世界 500 强的年度与名次。各项只保留最新结果。 |
| 各目录 `catalog_revision` | 词条生效、改名、编辑关系、启停或别名变更时，在同一事务中递增所属目录的修订号。词库版本等于 1 加上 9 个目录各自最大修订号之和，民族枚举不计入。 |
| 词条关系 | `standard_code` 表示同库等价，不能与 `parent_code` 的层级混用。职位词库以 `parent_code` 表达职位层级、以 `industry_json` 表达辅助召回的行业关联，不维护弱关联字段。职位的 `description` 描述该职位的工作性质，不是候选人的事实证据，不代替来源核对或职位层级审核。证书以主键 `id` 作为绑定引用，保留正式名称、发证机构、类别、行业和别名，不维护同库等价、弱关联或关系规则。其余目录保留各自现有关系字段；技能的 `implies_json` 按目录校验。 |
| 推荐展开 | 按修订号从已启用词条展开，进程缓存当前结果，岗位检索文档保留发布输入。仅关联不能通过硬性条件。 |
| `resume_archive_state`、`job_portrait`、`talent_portrait` | 按档案快照 `skill_refresh` 和画像 `lexicon_version` 识别待刷对象。 |

#### 迁入 B 批审清单（本地）

先停止旧版本应用连写或后台调度，并保留可恢复的备份。对已经使用现行定位/回执表的本机库执行：

```bash
uv --directory backend run --locked python -m tools.migrate_kb_term_operations --schema talent_recommendation
uv --directory backend run --locked python -m tools.migrate_kb_term_operations --schema talent_recommendation --apply
```

第二条执行旧版「增量建表」脚本（不随当前基准提供）、分批回填并对比出现项 ID、有效标志、状态和目标引用；不会删除或改写旧表。旧定位若只保存了脱敏片段，不能还原原文；旧决定无法辨别动作时保持为空。部署配套代码后，简历/人才/岗位定位变化与审核决定在同一事务内更新运营记录。保留兼容表用于修订校验、下游字段回写与幂等回执，不在这次迁移中清理。B 清单只提交选中同义组，不允许合并不同词义。新库只执行基准 DDL，无需增量脚本。

#### 历史版本升级参考

1. 先确认当前库所处版本，停止写入与调度，完成全库备份和恢复演练。新库直接使用最新基准 DDL 和种子。旧版仍有榜单或发布表时，先按依赖顺序完成词条审核与旧版「知识库结果迁移」脚本（不随当前基准提供）。该步骤仅保留最新排名，需保留历史时请先导出。
2. 升级已完成 kb-results 的库时，核对 `DATABASE_URL` 后，从仓库根目录运行以下[迁移工具](../../backend/tools/migrate_knowledge_management.py)。无参数检查现状。工具会按九类现用目录分别识别字段，已完成迁移的库无需补回旧版关系字段。`--apply` 在旧库执行[历史增量 DDL](../../backend/tools/legacy_schema_sql/2026-12-14-knowledge-management.sql)，迁移关系并对比最新旧版扩展的双向键集、匹配等级和硬条件权限。MySQL 的 DDL 会独立提交。
3. 确认备份可恢复、比对通过后才执行最后一行。它会再次校验并删除 `kb_concept_edge`、`kb_concept_expansion`、`kb_ethnicity` 和 `kb_facet`。旧版历史扩展只保留在备份中。

```bash
uv --directory backend run --locked python -m tools.migrate_knowledge_management
uv --directory backend run --locked python -m tools.migrate_knowledge_management --apply
uv --directory backend run --locked python -m tools.migrate_knowledge_management --apply --retire
```

4. 部署配套应用，恢复知识刷新、画像构建和检索同步，检查版本、待处理来源和推荐回归。旧系统未记录的直接命中会在简历重投影和两侧画像重新发布时补入。旧数据无法还原当时的别名清单。回滚时先停写，恢复配套旧版应用和整库备份，再重建对应版本索引。

旧版「2026-12-14 词条审核迁移」脚本（不随当前基准提供）仅适用已部署上一版治理、技能来源及检索队列的实例。本次迁移会移除 12 张表和 36 个推荐触发器，原模型调用、过程证据、撤销快照及过程批次不会复制。历史迁移只用于识别旧版本。

1. 暂停旧写入和执行器，确认没有其他进程自动拉起。在 `backend/` 运行 `python -m tools.audit_governance --check-bindings --originals` 对比启用词及别名。仅本地 MySQL、MinIO 支持原件检查。若旧绑定没有目录对应项，先补齐。
2. 对目标业务库用 MySQL 客户端依次执行词条审核迁移和知识库结果迁移。需要修改表和过程、移除触发器的权限。先检查独立语境规则、未完成的刷新与异常定位，校验迁入引文数量、原文与来源后再删旧表。DDL 有隐式提交，出错时根据已完成步骤修复，不能用 `--force` 跳过或整份重复运行。
3. 部署匹配版本的 Web 与 Task，运行 `python -m app.apps.task.install_resume_jobs` 清理下线的五个旧处理器，保留现有任务的启停状态和参数。对齐历史词条和索引后恢复调度，核对 `knowledgeAutoReview`、`knowledgeRefresh`、`talentProfileBuild`、`talentSearchRefresh`。
4. 复查 [知识库 ER 图](../ER图/知识库ER图.svg)、[推荐 ER 图](../ER图/人才推荐ER图.svg) 和[实测与运行说明](<../02 功能设计/知识库运营/plan/05-词条审核重构与实测.md>)。

### 岗位招聘状态迁移

新库使用岗位基准 DDL。旧库先备份并暂停旧版 Web 和 Task 的写入。已有五种状态的 `job.status` 直接执行下方的「补齐解析阶段」。仅有 `job_basic.status` 的旧库先迁移原五种状态，保留原更新时间。

```sql
ALTER TABLE job
  ADD COLUMN status tinyint unsigned NOT NULL DEFAULT 1
    COMMENT '招聘状态 1 草稿、2 招聘中、3 暂停、4 已关闭、5 已满员' AFTER id,
  ADD INDEX idx_job_status (status, is_deleted, id);
UPDATE job j JOIN job_basic b ON b.job_id = j.id
SET j.status = b.status, j.updated_at = j.updated_at
WHERE j.status <> b.status;
SELECT COUNT(*) AS mismatches FROM job_basic b LEFT JOIN job j ON j.id = b.job_id
WHERE j.id IS NULL OR b.status NOT BETWEEN 1 AND 5 OR j.status <> b.status;
```

确认 `mismatches` 为 0，核对各状态数量并确认所有服务已切换到新字段后，再清理旧列。两个字段并存期间，新版只读写 `job.status`。恢复写入后不要重复回填。

```sql
ALTER TABLE job_basic DROP INDEX idx_job_basic_status, DROP COLUMN status;
```

#### 补齐解析阶段

保留原编码 1 至 5。只处理当前来源的最新有效岗位快照，不改动招聘中、已满员或已正常完成解析的岗位。更新前先核对未绑定有效快照的旧记录，单独补齐来源。质量阻断、失败或取消统一进入「解析失败」，具体原因仍在快照中。

```sql
ALTER TABLE job MODIFY COLUMN status tinyint unsigned NOT NULL DEFAULT 6
  COMMENT '岗位状态 1 草稿、2 招聘中、3 暂停、4 已关闭、5 已满员、6 待解析、7 解析中、8 解析失败',
  ALGORITHM=INPLACE, LOCK=NONE;

UPDATE job j JOIN parse_snapshot s ON s.id = (
  SELECT p.id FROM parse_snapshot p
  JOIN parse_task b ON b.id = p.parse_task_id AND b.batch_type = 2 AND b.is_deleted = 0
  WHERE p.batch_type = 2 AND p.instance_id = j.id AND p.input_id = j.current_input_id
    AND p.input_id > 0 AND p.is_deleted = 0
  ORDER BY p.attempt_no DESC LIMIT 1
)
SET j.status = CASE s.status WHEN 1 THEN 6 WHEN 2 THEN 7 ELSE 8 END,
    j.change_token = j.change_token + 1, j.updated_at = j.updated_at
WHERE j.is_deleted = 0 AND j.status IN (1, 3, 4)
  AND (s.status IN (1, 2, 4, 5) OR (s.status = 3 AND COALESCE(s.quality_status, 0) NOT IN (1, 2)));
```

### 工作经历确认时间升级

新库直接使用基准 DDL。旧库先备份，暂停旧版画像构建与索引同步，在业务库执行一次以下 SQL。历史简历以原有确认日为基准。若有更晚的、可追溯的工作经历确认记录，应按记录修正该时间。普通编辑时间、索引重建日期均不能证明仍在职。

```sql
ALTER TABLE resume_archive_state
  ADD COLUMN work_confirmed_at datetime(3) DEFAULT NULL
  COMMENT '工作经历最近确认时间，累计工龄的计算截止时间' AFTER confirmed_at;
UPDATE resume_archive_state
SET work_confirmed_at = confirmed_at
WHERE confirmed_at IS NOT NULL AND work_confirmed_at IS NULL;
ALTER TABLE resume_basic
  MODIFY COLUMN total_work_months smallint unsigned DEFAULT NULL
  COMMENT '截至工作经历最近确认日，合并有效任职区间后的累计整月数';
ALTER TABLE talent_portrait
  MODIFY COLUMN total_work_months int unsigned DEFAULT NULL
  COMMENT '截至工作经历确认日的累计工作整月数，重叠任职区间去重';
```

部署新版本后，先发布使用 `portrait-rules-33` 的人才画像，再重建 ES 推荐索引。按[集合升级步骤](<../02 功能设计/以岗找人/ES推荐索引与验收.md#升级步骤>)切换人才集合并核对已有向量。旧集合存在相同模型及文本的向量时可直接复用。岗位集合结构不变。

### 简历自动入库升级

使用统一解析表并已有 `work_confirmed_at` 的旧库，先备份涉及的表、停止旧版写入，再执行以下 SQL。状态 5 中已有档案或可追溯到成功解析的记录转为已入库。其余记录和旧状态 6 归入解析失败，保留原有原因。迁移不创建人才，保留真实的候选关系、历史证据和原有的入库时间。

```sql
ALTER TABLE resume
  MODIFY COLUMN status tinyint unsigned NOT NULL DEFAULT 1
  COMMENT '简历解析状态 1 待解析、2 解析中、3 解析成功、4 解析失败',
  ALGORITHM=INPLACE, LOCK=NONE;

START TRANSACTION;
UPDATE resume r
JOIN resume_archive_state s ON s.resume_id = r.id
LEFT JOIN parse_snapshot p ON p.id = s.profile_parse_task_id
  AND p.batch_type = 1 AND p.instance_id = r.id AND p.is_deleted = 0 AND p.status = 3
SET r.status = 3, r.invalid_reason = NULL,
    s.work_confirmed_at = COALESCE(s.work_confirmed_at, s.confirmed_at, p.finished_at, p.created_at),
    s.confirmed_at = COALESCE(s.confirmed_at, p.finished_at, p.created_at),
    s.backfill_review_task_id = NULL
WHERE r.status = 5 AND (s.confirmed_at IS NOT NULL OR
  (p.id IS NOT NULL AND JSON_EXTRACT(p.parsed_json, '$.profile') IS NOT NULL
   AND JSON_SEARCH(p.parsed_json, 'one', '%疑似非简历%', NULL, '$.warnings') IS NULL));

UPDATE resume r
LEFT JOIN resume_archive_state s ON s.resume_id = r.id
SET r.invalid_reason = COALESCE(NULLIF(TRIM(r.invalid_reason), ''),
      IF(r.status = 6, '历史记录标记为无效，未提供原因', '未找到可用的成功解析结果，请重新解析')),
    r.status = 4, s.confirmed_at = NULL, s.work_confirmed_at = NULL,
    s.backfill_review_task_id = NULL
WHERE r.status IN (5, 6);

UPDATE talent_match_candidate SET is_deleted = id
WHERE talent_id IS NULL AND status = 0 AND is_deleted = 0 AND rule_version = 'review';
COMMIT;
```

核对 `resume.status` 只包含 1–4，已入库记录都有入库时间。无有效归属的档案可按简历检索，不能作为人才画像来源。

### ES 增量同步与重建

已有实例更换业务前缀时，先暂停旧版写入和同步任务，备份索引及 Redis 消息流。核实目标名称未被占用后，将原别名当前指向的三个索引和两个推荐记录索引设为只读并克隆到新名称。核对映射、文档 ID 和内容，确认新索引可写，再一次性发布三个新别名。两个推荐记录索引保存历史，单独运行重建无法恢复这些记录。

在同一 Redis 实例中，将原前缀下的 `search:job`、`search:talent` 流及存在的 `:retry-cursor` 键一起改名，保留消费组和待确认消息。随后修改 `RECOMMENDATION_ES_PREFIX`，重载 Web 和 Task。确认推荐记录完整、任务已恢复且旧前缀没有新增写入后，再清理旧索引。

- 新库执行[公共 DDL](<6. common.sql>)。检索任务从 MySQL 业务版本、ES 文档的 `sync_meta` 和 Milvus 实际记录判断差异。Redis Streams 用于加快同步，无须在 MySQL 保存同步状态。
- Web 和 Task 使用相同的 `REDIS_URL`、`RECOMMENDATION_ES_PREFIX` 与索引配置。默认业务前缀为 `tr`，不同环境使用独立的 ES 和 Redis 实例。事务提交后写入 `<prefix>:search:talent` 或 `<prefix>:search:job`，仅含 `id`，每条流近似保留最多 10 万条。消费者组 `projection` 从已有消息开始消费。任务重读业务数据，ES 刷新可见且启用的向量交付成功后确认并删除消息。未确认消息空闲 60 秒后可重新领取。Redis 不可用时，业务提交不回滚，独立对账任务继续工作。
- 升级时先更新 Web 和 Task，确认旧程序停止写入。在仓库根目录运行 `uv --directory backend run --locked python -m app.apps.task.install_resume_jobs` 安装 `searchStreamConsume`。新装默认每 5 秒按域消费，每域每次最多 50 条。已有任务保留原 Cron 和启停状态。建议将 `talentSearchRefresh`、`jobSearchRefresh`、`vectorSearchRefresh` 分别核对为 `10 0/5 * * * ?`、`25 0/5 * * * ?`、`7 1/10 * * * ?`。三个任务分页扫描全部主体，`limit` 是批大小。用实际数据量评估扫描时间和超时设置。
- 当前聚合索引可直接增量升级，首次对账会补充映射并重发缺少摘要的文档。依次运行 ES 对账、向量对账和只读审计。确认所有旧版进程退出且对账通过后，执行旧版「移除旧检索状态表」脚本（不随当前基准提供）。旧版应用仍依赖这些表，回退前需恢复对应结构并重建索引。
- 简历索引按确认档案独立对账。岗位与人才在 MySQL 一致性快照下构建包含职责、条件或经历的聚合文档，核对数量后同时切换两个别名，解除旧的经历和条款别名。每次重建按北京时间分配 `<别名>-YYYYMMDD-NNN` 物理名，同批岗位和人才共用序号，未完成的批次也占用序号。重建保留 `tr_recommend_window` 和 `tr_recommend_feedback`。索引与集合结构见[检索数据结构](<../02 功能设计/以岗找人/ES推荐索引与验收.md>)。
- 从旧版分段索引升级时按[切换步骤](<../02 功能设计/以岗找人/ES推荐索引与验收.md#升级步骤>)先初始化 `talent_vector` 和 `job_vector`，再在 `backend/` 执行 `uv run --locked python -m tools.sync_recommendation_es --rebuild`。日常对账去掉 `--rebuild`。启用投递后，等待 `vectorSearchRefresh`，也可用 `uv run --locked python -m tools.sync_vectors --batches 10` 处理待投递记录。
- 向量投递前后检查 ES 代次，审计时核对来源、输入、预筛条件和有效行数。向量投递失败不回滚 ES。旧版同名 Milvus 集合需按[升级步骤](<../02 功能设计/以岗找人/ES推荐索引与验收.md#升级步骤>)单独切换。

在 `backend/` 目录下运行以下命令。向量投递停用时只执行第一条。向量投递可能调用配置的嵌入服务。

```sh
uv run --locked python -m tools.sync_recommendation_es
uv run --locked python -m tools.sync_vectors --limit 32 --batches 10
uv run --locked python -m tools.audit_vectors
```

审计直接比对 ES 和 Milvus。若本次批次未覆盖所有变化，可继续运行投递或等待定时补偿。通过 Redis 的 `XPENDING <stream> projection` 检查待重试消息，结合任务日志的 `failed` 和 `deferred` 检查持续失败。

较早版本若缺少工作地点与差旅条件，先核对旧版「地点与差旅字段迁移」脚本（不随当前基准提供）的适用条件。已包含对应字段的新库跳过。

### MySQL 历史推荐窗口与迁移

旧窗口保留原席位及历史核验、评价引用，不参与当前范围的活动位选择。旧的 `recall_score` 只供兼容，新版写 0。明细表 `recommend_match_item` 和 `recommend_match_feedback` 保留历史用途。当前服务的核实结果、成员及窗口读写见[规则版](#以岗找人规则版)。当页展示凭证、已读版号与反馈保存在独立的 ES 记录索引，重建岗位与人才索引不会覆盖它们。

### 历史知识库编码迁移（仅旧三表）

新库直接使用最新 DDL 与种子；已使用两表运营结构的库不运行本节命令。仅仍处在旧三表且尚有旧编码的库才使用[迁移工具](../../backend/tools/migrate_kb_codes.py)。请先停止写入、完整备份数据库并核对目标库。在 `backend/` 目录执行以下命令。第一次只读预检，确认涉及的表和行数后执行更新。对照文件应使用尚未占用的路径，妥善保管。

```sh
mkdir -p .runtime/db-backups
uv run --locked python -m tools.migrate_kb_codes
uv run --locked python -m tools.migrate_kb_codes --apply --mapping .runtime/db-backups/kb-codes.json
uv run --locked python -m tools.migrate_kb_codes
```

工具按[知识库前缀](../../README.md#公共数据与知识库)生成 12 位编码。旧词条用原编码生成稳定的键，抽取技能按规范化名称生成，证书按名称和颁发机构生成。已有合规编码保留。工具同步更新父子层级、等价与关联关系、简历和岗位引用、画像、审核记录及历史快照。学校、地区和企业的原编码保留，企业关联的行业编码同步更新。

同一次迁移的数据更新在一个事务内完成。MySQL 表结构变更会独立提交。若中断，检查报错和备份后可用新的对照文件路径重跑 `--apply` 补齐结构和约束。末次预检应显示编码更新与待改记录均为零。恢复服务前运行 `uv run --locked python -m tools.sync_recommendation_es --rebuild`，向量投递启用时再做向量对账和审计。如需回退，恢复迁移前的完整备份及对应应用版本，重新构建检索索引。

### 职位、证书及技能关系字段调整

新库直接使用基准 DDL。已有本地库按顺序先迁移职位描述与旧关联字段，再移除职位 `standard_code`；证书和技能独立迁移。使用 `tools.migrate_kb_position_relations`、`tools.migrate_kb_position_standard_code`、`tools.migrate_kb_certificate_relations` 和 `tools.migrate_kb_skill_relations` 先预检，只对目标库执行，应用时保留备份。技能脚本默认不会删除非空关系；核对是历史仅召回链接后才使用 `--retire-soft-recall-links`，不把旧弱关联转换为上位关系。最新技能库用 `tools.migrate_kb_skill_catalog_fields` 备份后移除 `review_note`、`popularity` 与历史 `industry_json`，并恢复只用于辅助召回的 `related_json`。已完成新迁移的库不应再运行旧删关系列的 SQL。

已有职位库在上述迁移后执行 `2026-12-15-kb-position-source.sql`，回填空来源并设为非空，默认 `100`（其他）。行业库执行 `2026-12-15-kb-industry-source.sql`，同样将空来源回填为 `100` 并设为非空，保留现有渠道编码。移除行业的 `standard_code` 前，务必预检该列无数据。保留 `parent_code`，`related_json` 和 `relation_rules` 的行业关联只用于召回，不用于硬条件。

职位、技能的描述是目录说明，不证明候选人实际从事过相关工作。无明确上级的根节点保留空值。证书有效期为颁发规则的常见期限，实际个人到期日以证件为准。

### 知识库运营表统一为 `ops_` 前缀

新库直接执行基准 DDL。尚处在旧三表版本的数据库，先用
[`migrate_kb_mapping_storage.py`](../../backend/tools/migrate_kb_mapping_storage.py)
完成并验收前一轮迁移；该工具的物理表名和校验清单保留历史版本语义。

已经使用 `kb_mapping_occurrence`、`kb_mapping_review_event` 的库，
先确认两张目标表不存在、备份，并停止写入这些表的 API 和执行器。
将[`rename_kb_mapping_ops.sql`](../../backend/tools/rename_kb_mapping_ops.sql)
对目标库执行一次，同时部署匹配的新代码。核对两表行数、主键及生效事件关联后，
再恢复写入与调度。改名本身不处理历史归档 `kb_mapping_projection_archive`；若明确要清理归档，先将备份在独立库恢复并核对行数和校验值，再删除该归档表，不影响两张运营表。

如果必须回退命名，停写后原子执行如下语句，同时切回改名前的应用。
这一步只回退名称，不回退期间的业务数据，不能用来回退前一轮三表收敛。

```sql
RENAME TABLE
  `ops_kb_mapping_occurrence` TO `kb_mapping_occurrence`,
  `ops_kb_mapping_review_event` TO `kb_mapping_review_event`;
```
