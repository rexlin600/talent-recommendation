# 业务表字段与页面状态

新库在目标 MySQL 业务库内依次执行 [简历](<1. schema_resume.sql>)、[人才](<2. schema_talent.sql>)、[岗位](<3. schema_job.sql>)、[推荐](<4. schema_recommend.sql>)、[知识库](<5. schema_kb.sql>) 和 [共用业务](<6. common.sql>) 的 DDL。

业务表通过主键和唯一键保证记录唯一性。下表说明状态字段的业务取值和页面文案。

| 库表字段 | 存储取值与页面用词 | 用途 |
| --- | --- | --- |
| `resume.status` | 1 待解析、2 解析中、3 已入库、4 解析失败、5 待复核、6 无效 | 简历列表筛选、行状态、详情和批次条目使用同一名称。「标记无效」是复核动作。 |
| `resume_parse_task.status`、`job_parse_snapshot.status` | 1 待执行、2 执行中、3 成功、4 失败、5 已取消 | 对应一次解析尝试，显示在处理日志。简历解析成功后，当前简历可以处于待复核或已入库。 |
| `job_parse_snapshot.quality_status` | 1 通过、2 待复核、3 阻断、NULL 尚未判定 | 展示在岗位导入和解析记录。历史值 2 仍可用于发布，发布时继续校验当前档案和来源。 |
| `job_basic.status` | 1 草稿、2 招聘中、3 暂停、4 已关闭、5 已满员 | 岗位列表筛选、详情和状态设置。发布后进入招聘中。 |
| `job_portrait.state` | 1 排队、2 推理中、3 可用、4 失败、NULL 未开始 | 当前生成任务的状态。生成或校准成功后写入 `change_token`，匹配时用它检测条件是否已变化。 |
| `job_requirement.enabled`、`job_requirement.priority` | 启用状态为 0 已停用、1 启用。优先级为 1 补充、2 常规、3 高。 | 已停用条件保留原文和校准记录。当前资格核验和召回按生效画像版本读取启用条件及其用途。 |
| `talent.state` | 1 正常、2 停用、3 已归档、4 已合并 | 人才档案状态，供列表筛选及详情显示。 |
| `talent.job_search_status` | 0 未知、1 求职中、2 在看机会、3 暂不考虑 | 求职状态独立于档案状态。 |
| `talent_portrait.state` | 1 待生成、2 可用、3 已撤下、4 生成失败、5 生成中、6 待更新 | 5 保留给历史或接口兼容。读取时会校验已发布画像的来源和修订。 |
| `talent_match_candidate.status` | 1 待审、2 已确认并绑定、3 已拒绝、4 已过期 | 简历归属候选的人工审核状态，复核页读取当前待审候选。 |
| `kb_mapping_occurrence.status` | `pending` 待审、`deferred` 暂缓、`ignored` 忽略、`mapped` 已映射 | 知识库运营的状态筛选和字段行状态。 |
| `sys_export.status` | `pending` 待执行、`running` 执行中、`ready` 已生成、`failed` 失败 | 导出记录状态。已生成的有效产物提供下载入口。 |
| `recommend_window_item.decision` | `eligible` 已通过、`unknown` 待核验、`excluded` 不符合 | 窗口资格核验结果。通过后可占用展示席位。 |
| `talent_job_match_item.verdict` | `supported` 满足、`partial` 部分满足、`gap` 明确不满足、`unknown` 资料不足 | 逐条保存岗位条件、人才事实及双方证据快照。 |
| `talent_job_match.status` | 1 待查看、2 已查看、3 已采纳、4 已忽略、5 已过期 | 记录匹配被提供后的运营处理状态。人工评价结果另存于 `fit_verdict`。 |

「以岗找人」的项目身份为 `job.id`，不独立建项目表。项目可能正在招聘但未具备可推荐画像。窗口恢复键为岗位和事实版本，而非岗位名称或公司名称；同一窗口中用 `(window_id, talent_id)` 去重。参见[工作台设计](<../02 功能设计/以岗找人/README.md>)。

岗位画像接口提供 `hard`、`preferred`、`tag` 三个业务层级。岗位条件、子项与证据按 `job_portrait.change_token` 发布，使用 `facet_code` 表达核验口径。迁移保留旧层级的用途、条件证据和人工校准，旧四表供历史追溯。

简历的来源渠道和平台分别存入 `resume.channel_code` 和 `resume.platform_code`。手动导入、其他类渠道或平台未知时使用平台码 500。岗位画像最低学历的 1 表示高中门槛，简历学历层次的 1 表示「高中及以下」。人才对照遇到缺少具体学历的「高中及以下」记录时，保留待核验结果。
