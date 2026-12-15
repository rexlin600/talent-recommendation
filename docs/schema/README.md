# 业务表字段与页面状态

新库在目标 MySQL 业务库内依次执行 [简历](<1. schema_resume.sql>)、[人才](<2. schema_talent.sql>)、[岗位](<3. schema_job.sql>)、[推荐](<4. schema_recommend.sql>)、[知识库](<5. schema_kb.sql>) 和 [共用业务](<6. common.sql>) 的 DDL。

各基准脚本的表和字段均通过 MySQL `COMMENT` 保存业务说明。开发环境需要更新结构时，使用空业务库执行最新基准 DDL，再按 [README 中的步骤](../../README.md#公共数据与知识库)导入种子数据。

枚举字段的列注释逐项列出实际存储值和业务含义，包含布尔标记、字符串枚举和适用的 `NULL` 语义。未定义的历史值或预留值不推断含义；开放分类不当作封闭枚举。

业务表通过主键和唯一键保证记录唯一性。下表说明状态字段的业务取值和页面文案。

| 库表字段 | 存储取值与页面用词 | 用途 |
| --- | --- | --- |
| `resume.status` | 1 待解析、2 解析中、3 已入库、4 解析失败、5 待复核、6 无效 | 简历列表筛选、行状态、详情和批次条目使用同一名称。「标记无效」是复核动作。 |
| `parse_task.batch_type`、`parse_snapshot.batch_type` | 1 简历、2 岗位 | 同一个任务表和快照表按类型区分；实例 ID 仅在该类型下解释。 |
| `parse_task.batch_status` | 1 已提交、2 处理中、3 全部成功、4 全部失败、5 部分成功或有取消、6 全部取消 | 对批次内每份输入取最近一次有效尝试。取消不计入失败。 |
| `parse_task.batch_type`、`batch_status` | 类型 1 简历、2 岗位；批次 1 待执行、2 执行中、3 成功、4 失败、5 部分成功、6 已取消。 | 批次计数按同一输入的最新有效尝试计算，不重复累计重试。 |
| `parse_snapshot.status` | 1 待执行、2 执行中、3 成功、4 失败、5 已取消 | 对应一次解析尝试，显示在处理日志。简历解析成功后，当前简历可以处于待复核或已入库。 |
| `parse_snapshot.quality_status`（岗位） | 1 通过、2 待复核、3 阻断、NULL 尚未判定 | 展示在岗位导入和解析记录。历史值 2 仍可用于发布，发布时继续校验当前档案和来源。 |
| `job_basic.status` | 1 草稿、2 招聘中、3 暂停、4 已关闭、5 已满员 | 岗位列表筛选、详情和状态设置。发布后进入招聘中。 |
| `job_portrait.state` | 1 排队、2 推理中、3 可用、4 失败、NULL 未开始 | 当前生成任务的状态。生成或校准成功后写入 `change_token`，匹配时用它检测条件是否已变化。 |
| `job_portrait_requirement.enabled`、`job_portrait_requirement.priority` | 启用状态为 0 已停用、1 启用。优先级为 1 补充、2 常规、3 高。 | 已停用条件保留原文和校准记录。当前资格核验和召回按生效画像版本读取启用条件及其用途。 |
| `talent.state` | 1 正常、2 停用、3 已归档、4 已合并 | 人才档案状态，供列表筛选及详情显示。 |
| `talent.job_search_status` | 0 未知、1 求职中、2 在看机会、3 暂不考虑 | 求职状态独立于档案状态。 |
| `talent_portrait.state` | 1 待生成、2 可用、3 已撤下、4 生成失败、5 生成中、6 待更新 | 5 保留给历史或接口兼容。读取时会校验已发布画像的来源和修订。 |
| `talent_match_candidate.status`、`bind_type` | 状态：0 待审核、1 已绑定、3 已拒绝；方式：0 手动、1 自动。 | 自动成功也写绑定记录；复核页只读有效待审核记录。 |
| `audit_kb_mapping_occurrence.status` | `pending` 待自动审核、`manual` 待人工、`deferred` 暂缓、`ignored` 忽略、`mapped` 已映射 | 知识库运营的状态筛选和字段行状态。 |
| `recommend_window_item.decision` | `eligible` 已通过、`unknown` 历史缺证、`excluded` 历史未通过 | 新窗口只保存 `eligible` 条目，历史非通过结果不占席位、不进入页面和反馈。 |
| `recommend_match_item.verdict` | `supported` 满足、`partial` 部分满足、`gap` 明确不满足、`unknown` 资料不足 | 逐条保存岗位条件、人才事实及双方证据快照。 |
| `recommend_match.status` | 1 待查看、2 已查看、3 已采纳、4 已忽略、5 已过期 | 记录匹配被提供后的运营处理状态。人工评价结果另存于 `fit_verdict`。 |

「以岗找人」的项目身份为 `job.id`，不独立建项目表。项目可能正在招聘但未具备可推荐画像。窗口恢复键为岗位和事实版本，而非岗位名称或公司名称；同一窗口中用 `(window_id, talent_id)` 去重。参见[工作台设计](<../02 功能设计/以岗找人/README.md>)。

岗位画像接口提供 `hard`、`preferred`、`tag` 三个业务层级。岗位条件、子项与证据按 `job_portrait.change_token` 发布，使用 `facet_code` 表达核验口径。

简历的来源渠道和平台分别存入 `resume.channel_code` 和 `resume.platform_code`。手动导入、其他类渠道或平台未知时使用平台码 500。岗位画像最低学历的 1 表示高中门槛，简历学历层次的 1 表示「高中及以下」。人才对照遇到缺少具体学历的「高中及以下」记录时，保留待核验结果。

### 档案、绑定与统一解析

字段归属与验证要点见[档案与解析存储边界](档案与解析存储边界.md)。

### 推荐字段与民族

[推荐字段定义](../../backend/app/common/facets.py)集中维护字段、比较方式和适用范围。[民族枚举](../../backend/app/common/enums/ethnicity.py)保存代码、名称和规范化写法。两者随代码发布，无需导入种子。

### 知识库自动审核与发布

六份基准 DDL 共 59 张业务表，其中知识库主表 10 张、映射审计表 2 张、推荐 5 张。独立调度库不计入业务库。新部署只执行基准脚本和种子，不要追加旧版的队列、倒排和治理迁移。

| 存储位置 | 当前职责 |
| --- | --- |
| 各目录 `aliases` | 仅接收通过唯一性、范围及类型检查的同义写法。 |
| `kb_skill` | 1 启用、2 停用、3 候选。保留名称、类型、来源和 `review_note`。 |
| `audit_kb_mapping_occurrence` | 业务字段和画像原词共用出现项。保留来源摘要、当前状态、引用、`auto_revision`、`review_note`。技能候选使用 `mention.<原候选编码>`，合并后 `reference` 指向标准词。 |
| `audit_kb_mapping_review` | 保留自动与人工决定、局部或全局范围、目标引用和请求幂等回执。 |
| `kb_school`、`kb_company` | 院校直接保存 QS 年份和名次，企业分别保存《财富》中国和世界 500 强的年度与名次。各项只保留最新结果。 |
| 各目录 `catalog_revision` | 词条生效、改名、编辑关系、启停或别名变更时，在同一事务中递增所属目录的修订号。词库版本等于 1 加上 10 个目录各自最大修订号之和。 |
| 词条关系 | `standard_code` 指向同库标准词，`parent_code` 表达层级，`related_json` 保存弱关联。岗位的 `industry_json`、`function_json` 和技能的 `implies_json` 按目录校验。历史关系的来源、授权及停用例外保存在 `relation_rules`。 |
| 推荐展开 | 按修订号从已启用词条展开，进程缓存当前结果，岗位检索文档保留发布输入。仅关联不能通过硬性条件。 |
| `resume_archive_state`、`job_portrait`、`talent_portrait` | 按档案快照 `skill_refresh` 和画像 `lexicon_version` 识别待刷对象。 |

#### 从上一版切换

1. 先确认当前库所处版本，停止写入与调度，完成全库备份和恢复演练。新库直接使用最新基准 DDL 和种子。旧版仍有榜单或发布表时，先按依赖顺序完成词条审核与[知识库结果迁移](migrations/2026-12-14-kb-results.sql)。该步骤仅保留最新排名，需保留历史时请先导出。
2. 升级已完成 kb-results 的库时，核对 `DATABASE_URL` 后，从仓库根目录运行以下[迁移工具](../../backend/tools/migrate_knowledge_management.py)。无参数检查现状。`--apply` 执行[增量 DDL](migrations/2026-12-14-knowledge-management.sql)，迁移关系并对比最新旧版扩展的双向键集、匹配等级和硬条件权限。MySQL 的 DDL 会独立提交。
3. 确认备份可恢复、比对通过后才执行最后一行。它会再次校验并删除 `kb_concept_edge`、`kb_concept_expansion`、`kb_ethnicity` 和 `kb_facet`。旧版历史扩展只保留在备份中。

```bash
uv --directory backend run --locked python -m tools.migrate_knowledge_management
uv --directory backend run --locked python -m tools.migrate_knowledge_management --apply
uv --directory backend run --locked python -m tools.migrate_knowledge_management --apply --retire
```

4. 部署配套应用，恢复知识刷新、画像构建和检索同步，检查版本、待处理来源和推荐回归。旧系统未记录的直接命中会在简历重投影和两侧画像重新发布时补入。旧数据无法还原当时的别名清单。回滚时先停写，恢复配套旧版应用和整库备份，再重建对应版本索引。

[2026-12-14 词条审核迁移](migrations/2026-12-14-term-review.sql)仅适用已部署上一版治理、技能来源及检索队列的实例。本次迁移会移除 12 张表和 36 个推荐触发器，原模型调用、过程证据、撤销快照及过程批次不会复制。历史迁移只用于识别旧版本。

1. 暂停旧写入和执行器，确认没有其他进程自动拉起。在 `backend/` 运行 `python -m tools.audit_governance --check-bindings --originals` 对比启用词及别名。仅本地 MySQL、MinIO 支持原件检查。若旧绑定没有目录对应项，先补齐。
2. 对目标业务库用 MySQL 客户端依次执行词条审核迁移和知识库结果迁移。需要修改表和过程、移除触发器的权限。先检查独立语境规则、未完成的刷新与异常定位，校验迁入引文数量、原文与来源后再删旧表。DDL 有隐式提交，出错时根据已完成步骤修复，不能用 `--force` 跳过或整份重复运行。
3. 部署匹配版本的 Web 与 Task，运行 `python -m app.apps.task.install_resume_jobs` 清理下线的五个旧处理器，保留现有任务的启停状态和参数。对齐历史词条和索引后恢复调度，核对 `knowledgeAutoReview`、`knowledgeRefresh`、`talentProfileBuild`、`talentSearchRefresh`。
4. 复查 [知识库 ER 图](../ER图/知识库ER图.svg)、[推荐 ER 图](../ER图/人才推荐ER图.svg) 和[实测与运行说明](<../02 功能设计/知识库运营/plan/05-词条审核重构与实测.md>)。

### ES 增量同步与重建

- 新库执行[公共 DDL](<6. common.sql>)。已有库缺少 `sys_search_publication` 时，执行[检索发布表迁移](migrations/2026-12-14-search-publication.sql)。该表只记录域、主体、来源摘要、目标代次、两侧交付进度、失败类别与重试时间。
- 简历索引按确认档案独立对账。岗位与人才在 MySQL 一致性快照下构建包含职责、条件或经历的聚合文档，核对数量后同时切换两个别名，解除旧的经历和条款别名。重建保留 `_recommend_window` 和 `_recommend_feedback`。索引与集合结构见[检索数据结构](<../02 功能设计/以岗找人/ES推荐索引与验收.md>)。
- 升级时按[切换步骤](<../02 功能设计/以岗找人/ES推荐索引与验收.md#升级步骤>)先初始化 `talent_vector_v2` 和 `job_vector_v2`，再在 `backend/` 执行 `uv run --locked python -m tools.sync_recommendation_es --rebuild`。日常对账去掉 `--rebuild`。启用投递后，等待 `vectorSearchRefresh`，也可用 `uv run --locked python -m tools.sync_vectors --batches 10` 处理待投递记录。
- 以 ES 代次和向量代次分别确认交付。向量写入失败不回滚已成功的 ES 查询。重跑只接受当前代次，审计时同时检查业务版本、范围主键、输入摘要和有效行数。

```sql
SELECT domain, es_status, vector_status, COUNT(*) AS owners, SUM(vector_count) AS expected
FROM sys_search_publication GROUP BY domain, es_status, vector_status;
```

较早版本若缺少工作地点与差旅条件，先核对[地点与差旅字段迁移](migrations/2026-12-12-recommend-location-travel-facets.sql)的适用条件。已包含对应字段的新库跳过。

### MySQL 历史推荐窗口与迁移

以下描述迁移前的表结构。迁移后 `_recommend_window` 和 `_recommend_feedback` 是新凭证与评价的唯一存储，重建检索索引不会替换它们。

已有实例在部署新版推荐服务前执行一次[窗口召回融合分迁移](migrations/2026-12-12-recommend-window-recall-score.sql)。同一天的不同查询可以复用同一份人岗核验结果，召回顺序却可能随索引更新而改变。每次查询将本次复核后的融合分保存在 `recommend_window_item.recall_score`，用于条件命中数、优先级、职业相关度与求职意向相同时的排序。历史窗口仍按原席位回放。

保留 `recommend_window`（扫描与补位进度）、`recommend_window_item`（合格候选及席位）、`recommend_match`（人岗结果）、`recommend_match_item`（条件命中证据）和 `recommend_match_feedback`（反馈）。新窗口只保存全部生效硬项通过且有相关职业经历的候选人。实时推荐只记录当页席位及证据。任一硬项已知不符时不生成推荐席位。性别和年龄未知时仍可通过筛选，其余硬项需要有据满足。结果快照用 `allowUnknown` 记录这一例外，核验状态仍为 `unknown`。旧版核验明细保留用于历史追溯，离线评测可用独立输入分析未入选原因。
