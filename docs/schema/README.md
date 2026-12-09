# 业务表字段与页面状态

新库在目标 MySQL 业务库内依次执行 [简历](<1. schema_resume.sql>)、[人才](<2. schema_talent.sql>)、[岗位](<3. schema_job.sql>)、[推荐](<4. schema_recommend.sql>)、[知识库](<5. schema_kb.sql>) 和 [共用业务](<6. common.sql>) 的 DDL。

各基准脚本的表和字段均通过 MySQL `COMMENT` 保存业务说明。已有数据库补齐注释时，只修改元数据；保留当前列定义、默认值、索引及数据，不重新执行建表脚本。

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
| `audit_kb_mapping_occurrence.status` | `pending` 待审、`deferred` 暂缓、`ignored` 忽略、`mapped` 已映射 | 知识库运营的状态筛选和字段行状态。 |
| `sys_export.status` | `pending` 待执行、`running` 执行中、`ready` 已生成、`failed` 失败 | 导出记录状态。已生成的有效产物提供下载入口。 |
| `recommend_window_item.decision` | `eligible` 已通过、`unknown` 历史缺证、`excluded` 历史未通过 | 新窗口只保存 `eligible` 条目，历史非通过结果不占席位、不进入页面和反馈。 |
| `recommend_match_item.verdict` | `supported` 满足、`partial` 部分满足、`gap` 明确不满足、`unknown` 资料不足 | 逐条保存岗位条件、人才事实及双方证据快照。 |
| `recommend_match.status` | 1 待查看、2 已查看、3 已采纳、4 已忽略、5 已过期 | 记录匹配被提供后的运营处理状态。人工评价结果另存于 `fit_verdict`。 |

「以岗找人」的项目身份为 `job.id`，不独立建项目表。项目可能正在招聘但未具备可推荐画像。窗口恢复键为岗位和事实版本，而非岗位名称或公司名称；同一窗口中用 `(window_id, talent_id)` 去重。参见[工作台设计](<../02 功能设计/以岗找人/README.md>)。

岗位画像接口提供 `hard`、`preferred`、`tag` 三个业务层级。岗位条件、子项与证据按 `job_portrait.change_token` 发布，使用 `facet_code` 表达核验口径。迁移保留旧层级的用途、条件证据和人工校准，旧四表供历史追溯。

简历的来源渠道和平台分别存入 `resume.channel_code` 和 `resume.platform_code`。手动导入、其他类渠道或平台未知时使用平台码 500。岗位画像最低学历的 1 表示高中门槛，简历学历层次的 1 表示「高中及以下」。人才对照遇到缺少具体学历的「高中及以下」记录时，保留待核验结果。

### 档案、绑定与统一解析

字段归属、历史兼容、安全迁移顺序和验证要点见[档案与解析存储边界](档案与解析存储边界.md)。

### 推荐域表名迁移

新库按上面的基准 DDL 创建五张推荐业务表：`recommend_match`、`recommend_window`、`recommend_window_item`、`recommend_match_item`、`recommend_match_feedback`。人才与岗位的档案、画像和版本仍归各自域；推荐侧保留引用和核验快照。简历与人才身份的 `talent_match_candidate` 不是人岗匹配，不迁入推荐域。

已有已完成统一画像切换的库，在停止写入服务和备份后，从后端目录执行：

```bash
uv run python -m app.cli.rename_recommendation_tables         # 默认只检查并打印计划
uv run python -m app.cli.rename_recommendation_tables --apply # 原子重命名 3 张表
```

然后启动使用新版表名的服务。迁移不会复制行、重建索引或修改主键、快照、反馈和窗口引用。遇到新旧混存、表缺失或同名视图，工具会停止而不猜测；不需要重跑 CREATE TABLE。若确需回退，先停新版写入服务，运行同一命令加 `--apply --rollback`，再启动旧代码。裸 SQL 和基准 DDL 不要混着执行。

### 推荐字段种子与旧库维护

`kb_facet` 只保存实际参与推荐的字段。空库运行种子脚本时会导入 [推荐字段种子](<../种子数据/14-推荐字段_kb_facet.sql>)。该 SQL 由运行时定义生成，从仓库根目录执行：

```bash
uv --directory backend run --locked python -m app.cli.render_facet_seed > docs/种子数据/14-推荐字段_kb_facet.sql
```

已有本地 MySQL 使用 `python -m app.cli.prune_kb_facets` 预检，备份后加 `--apply` 在一个事务中移除无推荐用途的字典行并同步字段名称。它不改字段编码、岗位条件、人岗匹配记录或人才档案。旧画像仍可解释，已声明的硬条件缺证时不自动放行。

### 旧解析表切换到统一解析表

1. 停止收件和两类解析工作者，先完成 `resume_archive_state` 迁移。保留包含旧四张解析表、关联表和档案数据的可恢复备份，并在隔离库验证恢复。
2. 在 `backend` 目录运行 `python -m app.cli.migrate_unified_parsing --database <本地库名>` 只查看当前迁移状态。增加 `--apply --backup <备份文件> --backup-sha256 <校验值>` 才执行搬迁。若数据事务已提交但归档改名未执行，补加 `--archive-only`，不要再执行搬迁。
3. 岗位批次和尝试主键不变；简历尝试主键避开岗位历史编号，并同步当前档案、回补链、词条与人才证据引用。旧密文原样迁移，原证据上下文随历史快照保留。按每份输入最新尝试初始化批次统计。计数通过后一次改名归档旧四表，不删除墓碑记录；验证工作流后再恢复服务。

### 知识库映射审核表改名

映射待审项和审核意见属于知识库运营，不是词库主数据。基准 DDL 使用 `audit_kb_mapping_occurrence`（映射出现项、来源及状态）和 `audit_kb_mapping_review`（审核决定及幂等回执）。来源对象仍为简历、人才画像或岗位画像，审核接口和状态语义不变。

在停止读写、备份并验证可恢复后，从后端目录执行：

```bash
uv run python -m app.cli.rename_kb_mapping_audit_tables         # 预检，不改表
uv run python -m app.cli.rename_kb_mapping_audit_tables --apply  # 原子改名两张表
```

改名不复制或重建记录，保留主键、索引、字段及审核引用。冲突或新旧表混存时停止执行；若需回退，先停止新版本服务，再加 `--apply --rollback` 恢复旧名，最后启动旧版本服务。


### 推荐工作台仅呈现正式席位

保留 `recommend_window`（扫描与补位进度）、`recommend_window_item`（合格候选及席位）、`recommend_match`（人岗结果）、`recommend_match_item`（条件命中证据）和 `recommend_match_feedback`（反馈）。这些表仍服务于正式推荐；不另建待核验、排除或人工核验工作台的表。新窗口只保存通过全部硬性条件的候选人。旧版核验明细保留给历史追溯，不在推荐页暴露；评测可用独立输入做缺证或不符合分析。

完成备份并临时停止推荐服务后，通过以下命令移除仅供已经取消的页签使用的冗余窗口计数列：

```bash
uv run python -m app.cli.prune_recommendation_review_columns # 默认只预检
uv run python -m app.cli.prune_recommendation_review_columns --apply
```

已有窗口、席位、匹配、证据及反馈行不变。可在本机使用以下只读命令重新核验明确指定的人才；此命令不生成窗口、席位或反馈，不输出简历原文：

```bash
uv run python -m app.cli.diagnose_recommendation_gate --job-id 264 --talent-id 1
```
