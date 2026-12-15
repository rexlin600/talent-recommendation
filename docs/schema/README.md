# 业务表字段与页面状态

新库在目标 MySQL 业务库内依次执行 [简历](<1. schema_resume.sql>)、[人才](<2. schema_talent.sql>)、[岗位](<3. schema_job.sql>)、[推荐](<4. schema_recommend.sql>)、[知识库](<5. schema_kb.sql>) 和 [共用业务](<6. common.sql>) 的 DDL。

基准 DDL 以当前本机开发库为准，保留表约束、索引、默认值及 MySQL 注释；不保存自增计数。此目录不再维护增量迁移脚本；基准只用于空库，不可拿来覆盖已有业务库。开发环境需要更新结构时，使用空业务库执行最新基准 DDL，再按 [README 中的步骤](../../README.md#公共数据与知识库)导入种子数据。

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
| `ops_kb_term_occurrence.status` | `pending_auto` 待自动处理、`pending_manual` 待人工决策、`resolved` 已归一、`ignored` 已忽略 | 知识库运营四个状态入口；旧暂缓统一读取为待人工。 |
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

六份基准 DDL 中，知识库主表 10 张、运营主表 1 张、既有定位与回执兼容表 2 张、推荐 5 张。独立调度库不计入业务库。新部署只执行基准脚本和种子，不要追加旧版的队列、倒排和治理迁移。

| 存储位置 | 当前职责 |
| --- | --- |
| 各目录 `aliases` | 仅接收通过唯一性、范围及类型检查的同义写法。 |
| `kb_skill` | 1 启用、2 停用、3 候选。保留名称、类型、来源与相关概念；审核说明在运营回执，不存技能主表。 |
| `ops_kb_term_occurrence` | 批审清单的运营主表：来源、脱敏词、四种状态、最终决定与目标表/引用/名称快照。人工绑定时可明确选中同时发布别名。 |
| `audit_kb_mapping_occurrence` | 兼容期间保留解析/画像定位、版本和分组证据；旧工作台、下游回写与任务继续使用。与运营行共用稳定出现项 ID，无新增物理外键。 |
| `audit_kb_mapping_review` | 保留自动与人工决定、局部或全局范围、目标引用和请求幂等回执。 |
| `kb_school`、`kb_company` | 院校直接保存 QS 年份和名次，企业分别保存《财富》中国和世界 500 强的年度与名次。各项只保留最新结果。 |
| 各目录 `catalog_revision` | 词条生效、改名、编辑关系、启停或别名变更时，在同一事务中递增所属目录的修订号。词库版本等于 1 加上 10 个目录各自最大修订号之和。 |
| 词条关系 | `standard_code` 表示同库等价，不能与 `parent_code` 的层级混用。职位词库以 `parent_code` 表达职位层级、以 `industry_json` 表达辅助召回的行业关联，不维护适用职能或弱关联字段。职位的 `description` 描述该职位的工作性质，不是候选人的事实证据，不代替来源核对或职位层级审核。证书以主键 `id` 作为绑定引用，保留正式名称、发证机构、类别、行业和别名，不维护同库等价、弱关联或关系规则。其余目录保留各自现有关系字段；技能的 `implies_json` 按目录校验。 |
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
2. 升级已完成 kb-results 的库时，核对 `DATABASE_URL` 后，从仓库根目录运行以下[迁移工具](../../backend/tools/migrate_knowledge_management.py)。无参数检查现状。`--apply` 执行旧版「增量 DDL」脚本（不随当前基准提供），迁移关系并对比最新旧版扩展的双向键集、匹配等级和硬条件权限。MySQL 的 DDL 会独立提交。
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

### ES 增量同步与重建

- 新库执行[公共 DDL](<6. common.sql>)。检索任务从 MySQL 业务版本、ES 文档的 `sync_meta` 和 Milvus 实际记录判断差异。Redis Streams 用于加快同步，无须在 MySQL 保存同步状态。
- Web 和 Task 使用相同的 `REDIS_URL`、`RECOMMENDATION_ES_PREFIX` 与索引配置。不同环境使用独立前缀。事务提交后写入 `<prefix>:search:talent` 或 `<prefix>:search:job`，仅含 `id`，每条流近似保留最多 10 万条。消费者组 `projection` 从已有消息开始消费。任务重读业务数据，ES 刷新可见且启用的向量交付成功后确认并删除消息。未确认消息空闲 60 秒后可重新领取。Redis 不可用时，业务提交不回滚，独立对账任务继续工作。
- 升级时先更新 Web 和 Task，确认旧程序停止写入。在仓库根目录运行 `uv --directory backend run --locked python -m app.apps.task.install_resume_jobs` 安装 `searchStreamConsume`。新装默认每 5 秒按域消费，每域每次最多 50 条。已有任务保留原 Cron 和启停状态。建议将 `talentSearchRefresh`、`jobSearchRefresh`、`vectorSearchRefresh` 分别核对为 `10 0/5 * * * ?`、`25 0/5 * * * ?`、`7 1/10 * * * ?`。三个任务分页扫描全部主体，`limit` 是批大小。用实际数据量评估扫描时间和超时设置。
- 当前聚合索引可直接增量升级，首次对账会补充映射并重发缺少摘要的文档。依次运行 ES 对账、向量对账和只读审计。确认所有旧版进程退出且对账通过后，执行旧版「移除旧检索状态表」脚本（不随当前基准提供）。旧版应用仍依赖这些表，回退前需恢复对应结构并重建索引。
- 简历索引按确认档案独立对账。岗位与人才在 MySQL 一致性快照下构建包含职责、条件或经历的聚合文档，核对数量后同时切换两个别名，解除旧的经历和条款别名。重建保留 `_recommend_window` 和 `_recommend_feedback`。索引与集合结构见[检索数据结构](<../02 功能设计/以岗找人/ES推荐索引与验收.md>)。
- 从旧版分段索引升级时按[切换步骤](<../02 功能设计/以岗找人/ES推荐索引与验收.md#升级步骤>)先初始化 `talent_vector_v2` 和 `job_vector_v2`，再在 `backend/` 执行 `uv run --locked python -m tools.sync_recommendation_es --rebuild`。日常对账去掉 `--rebuild`。启用投递后，等待 `vectorSearchRefresh`，也可用 `uv run --locked python -m tools.sync_vectors --batches 10` 处理待投递记录。
- 以 ES 代次和向量代次分别确认交付。向量写入失败不回滚已成功的 ES 查询。重跑只接受当前代次，审计时同时检查业务版本、范围主键、输入摘要和有效行数。

在 `backend/` 目录下运行以下命令。向量投递停用时只执行第一条。向量投递可能调用配置的嵌入服务。

```sh
uv run --locked python -m tools.sync_recommendation_es
uv run --locked python -m tools.sync_vectors --limit 32 --batches 10
uv run --locked python -m tools.audit_vectors
```

审计直接比对 ES 和 Milvus。若本次批次未覆盖所有变化，可继续运行投递或等待定时补偿。通过 Redis 的 `XPENDING <stream> projection` 检查待重试消息，结合任务日志的 `failed` 和 `deferred` 检查持续失败。

较早版本若缺少工作地点与差旅条件，先核对旧版「地点与差旅字段迁移」脚本（不随当前基准提供）的适用条件。已包含对应字段的新库跳过。

### MySQL 历史推荐窗口与迁移

以下描述迁移前的表结构。迁移后 `_recommend_window` 和 `_recommend_feedback` 是新凭证与评价的唯一存储，重建检索索引不会替换它们。

已有实例在部署新版推荐服务前执行一次旧版「窗口召回融合分迁移」脚本（不随当前基准提供）。同一天的不同查询可以复用同一份人岗核验结果，召回顺序却可能随索引更新而改变。每次查询将本次复核后的融合分保存在 `recommend_window_item.recall_score`，用于条件命中数、优先级、职业相关度与求职意向相同时的排序。历史窗口仍按原席位回放。

保留 `recommend_window`（扫描与补位进度）、`recommend_window_item`（合格候选及席位）、`recommend_match`（人岗结果）、`recommend_match_item`（条件命中证据）和 `recommend_match_feedback`（反馈）。新窗口只保存全部生效硬项通过且有相关职业经历的候选人。实时推荐只记录当页席位及证据。任一硬项已知不符时不生成推荐席位。性别和年龄未知时仍可通过筛选，其余硬项需要有据满足。结果快照用 `allowUnknown` 记录这一例外，核验状态仍为 `unknown`。旧版核验明细保留用于历史追溯，离线评测可用独立输入分析未入选原因。

### 知识库编码迁移

新库直接使用最新 DDL 与种子。已有 MySQL 库在切换应用版本时运行一次[迁移工具](../../backend/tools/migrate_kb_codes.py)。请先停止写入、完整备份数据库并核对目标库。在 `backend/` 目录执行以下命令。第一次只读预检，确认涉及的表和行数后执行更新。对照文件应使用尚未占用的路径，妥善保管。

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
