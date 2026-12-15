# 简历、人才与岗位的检索数据结构

**业务对象决定 ES 的文档边界，完整经历决定 Milvus 的向量边界。** 一个人有几段可用的任职和项目，就有几条人才向量。一个招聘岗位默认形成一条查询向量。职位、行业、业务、技能在经历里描述上下文，在 ES 中可单独检索。

| 对象 | 业务域与 ES 逻辑索引 | 一份文档包含什么 | Milvus 生效行数 |
|---|---|---|---|
| 简历 | 简历域 `tr_dev_resume` | 一份已确认简历的当前修订，保留原始章节及来源 | 0 |
| 人才 | 人才域 `tr_dev_talent` | 一个人的画像及采纳事实，内嵌工作和项目经历 | 每段有效任职 1 条，每个有效项目 1 条 |
| 职位 | 岗位域 `tr_dev_job` | 一个岗位的画像、职责、条件、分组逻辑与证据 | 一个有效岗位 1 条 |
| 展示和反馈 | 推荐域 `tr_dev_recommend_window`、`tr_dev_recommend_feedback` | 保留既有历史回执与反馈语义，不加入业务候选池 | 0 |

新版将 `tr_dev_talent_experience` 并入人才的 `experiences[]`，将 `tr_dev_job_segment` 并入岗位的 `duties[]` 和 `requirements[]`。独立业务检索索引由 5 个收敛为 3 个，另保留 2 个推荐记录索引。字段参考由当前建库代码核对，示例环境前缀使用 `tr_dev`。

## 1　ES 的字段和查询边界

以租户和主体 ID 组成 `_id`，格式为 `tenant_id:业务ID`。三个别名指向各自的物理版本。`nested` 在此表示一个根文档内可独立匹配的对象数组。`stored` 表示保留在 `_source` 且该对象设置 `enabled:false`。完整 [ES 映射](ES-mappings.json) 以别名为键，对应各自的建索引请求体。

```text
tr_dev_resume                         # _id = tenant_id:resume_id
  tenant_id, resume_id, revision, talent_id, generation, lexicon_version  long
  status, channel_code, platform_code, ingest_method                    integer
  source_key, source_hash keyword     confirmed_at, updated_at date
  basic object                         # 允许检索的基本资料
  educations[], intents[] nested       # 学历与求职意向各自成组
  work_experiences[] nested            # 原任职行 ID、起止年月、职位、职责、内容、成果
  project_experiences[] nested         # 项目行 ID、所属任职、角色、内容、成果、技术环境
  skills[], languages[], awards[] nested
  works, evidence stored               # 仅允许展示的作品信息及证据定位
```

简历以原始披露为准。保留职责和工作内容两个经脱敏的原始字段，即便两者恰好相同。附件、未确认的解析版本、电话、邮箱、证件号、对象存储路径不进入聚合检索文档。人才页用来源 ID、修订号回查经授权的简历详情。

```text
tr_dev_talent                         # _id = tenant_id:talent_id
  tenant_id, talent_id, profile_id, profile_version, primary_resume_id  long
  generation, lexicon_version, facet_version long    active boolean
  status, basic object                 # 可见性、联系许可、保留期限、当前地区等
  portrait object                      # 画像摘要、资历、任职总月数、风险、待核验事项
  resume_sources[] nested              # 所有已采纳来源、版本、主简历标志、补充资料 ID
  educations[], credentials[], job_intents[], self_reported_skills[] nested
  experiences[] nested                 # 同一数组内，每段任职或项目一个对象
    scope_id, kind, parent_scope_id keyword      # work / project，项目可挂靠任职
    start_date, end_date date          months integer    ongoing boolean
    position, function_name, role, company, project_name text + keyword
    employer_industries[], customer_industries[], business[] text + keyword
    position_code, function_code, *_codes[] keyword
    context[], activities[], outcomes[] text     # 语境、实际工作、成果各自去重
    practiced_skills[] nested          # 技能名、编码、时长、熟练度、证据引用
    environment[] text + keyword       # 技术环境，与本人实践、自述分别存储
    source_refs stored                 # 路径 → 来源简历、修订、表、行和字段
    input_state, input_hash keyword    # 这段经历能否生成向量、实际输入摘要
```

人才文档保留可独立检索和复核的有效事实。人才文档不再保存 `resume_archive`、`occupational_facts.experiences`、`semantic_segments` 等正文副本。画像通过经历标识引用证据。详情中的多个来源通过 `source_refs` 成组保存。要求“同一任职中担任某职位并做过某业务”时，把两项条件放在同一次 `nested(path=experiences)` 查询中，返回 `inner_hits` 定位证据。跨经历年限需按实际任职区间计算。

```text
tr_dev_job                            # _id = tenant_id:job_id
  tenant_id, job_id, job_profile_id, facts_token, generation long
  portrait_token, scope_id keyword     status integer   ready boolean   valid_until date
  title, company text + keyword        basic, addresses[], schedule, compensation
  portrait object                      # 目标职能、行业、业务、画像结论与风险
  duties[] nested                      # 一条原始职责保留一次，带 duty_id 和证据来源
  requirements[] nested               # 生效画像条件，按条件保留判定所需信息
    requirement_id, term_id long       kind, facet_code, tier, basis keyword
    label text + keyword               value_ref keyword     # 相同标题可引用 title
    enabled, use_recall, use_gate, use_rank, same_experience boolean
    priority, min_months, max_months integer    min_value, max_value double
    unit, group_operator, experience_group, concept_code keyword
    terms[] nested                     # 复合逻辑的子项，简单条件直接用上层字段
    source_refs, adjustment stored      # 引用职责 ID、原文位置、校准依据
  archive_extras stored                # 其他未在主字段表达的许可章节
  input_state, input_hash keyword      # 本岗只有一份整岗语义输入
```

相同岗位标题来自基本信息和画像条件时，条件写 `value_ref="title"`，由核验程序取值。需要全文检索时搜索标题及职责字段。结构化条件中的数值和证据仍保留。派生的月数用于预筛，最终核验遵守原始单位、上下界和时长口径。

**检索辅助字段**　生产映射保留原有资格判定、排序、展示和发布所需字段，包括 `signals`、`gate_*`、`execution_plan`、`proof_key`、`vector_count` 等。人才的 `experiences[].matching` 只用于恢复精确核验所需的附加字段和原始措辞。`vector_count` 是本次发布应该有的向量行数。用 `_count` 核对主体数，用 `nested` 聚合核对经历数。具体请求见 [ES 只读查询](ES只读查询.txt)。

## 2　Milvus 的两张集合

沿用本地数据库 `talent_recommendation`。下列为带注释的类型表，非 SQL 建表脚本。完整 [Milvus 字段、类型和索引](Milvus-schema.json) 采用显式主键、禁用动态字段，每表 12 个非空字段。

```sql
-- 两个 Collection 共有 9 列
id                 VARCHAR(64) PRIMARY KEY   -- 同一逻辑范围固定一个主键
tenant_id          INT64                     -- 所属租户
scope_id           VARCHAR(256)              -- 对应 ES 中的经历或岗位标识
generation         INT64                     -- 同 ES 主文档的发布代次
input_hash         VARCHAR(64)               -- SHA-256(embedding_text 的 UTF-8 字节)
model_version      VARCHAR(128)              -- text-embedding-v4，升级时固定模型版本
embedding_version  VARCHAR(64)               -- 组装规则版本，提议 whole_v2
embedding_text     VARCHAR(32768)            -- 实际送模的脱敏整段文本，方便 Attu 检查
embedding          FLOAT_VECTOR(1024)        -- 每行唯一向量，本地沿用 FLAT / COSINE

-- talent_vector_v2 另加 3 列，编码模式 document
talent_id          INT64                     -- 命中后按人聚合
profile_version    INT64                     -- 生效人才画像版本
scope_type         VARCHAR(16)               -- work / project，标识证据出处

-- job_vector_v2 另加 3 列，编码模式 query
job_id             INT64                     -- 按岗位取当版查询向量
facts_token        INT64                     -- 岗位事实版本
portrait_token     VARCHAR(64)               -- 生效岗位画像令牌
```

**唯一性。** `id = SHA256(UTF8(紧凑JSON数组 [domain, tenant_id, owner_id, scope_id]))`。域是 `talent` 或 `job`，前两个业务 ID 是整数。人才范围为 `{resume_id}/resume_work_experience/{record_id}` 或 `{resume_id}/resume_project_experience/{record_id}`，岗位为 `job/{job_id}`。代次与摘要不计入行主键。同一段内容改动时覆盖同一行。不同经历即使文本相同也各有一行。相同输入仅在同租户、同域、同模型和同模板下复用计算。

**输入规则**　同一来源行的重复描述保留一份，`source_refs` 记录全部原始字段。按已采纳的来源 ID 区分经历，不根据同名公司或文案相似度自动合并跨简历记录。项目以 `parent_scope_id` 关联任职。只有标题、孤立环境清单或无可用内容时标为 `insufficient`。实践技能要能在本段活动或成果中定位证据，技术环境和自述分别保存。清洗时保留限定词、否定、职业用语和有效短词。

**长度与交付**　`embedding_text` 上限为 32768 个 UTF-8 字节。当前无本地模型分词器，发布前保守限制整段输入为 8192 个 UTF-8 字节。该限制可能跳过模型实际可接受的长中文段落。超长标为 `too_long`，ES 保留事实供查询，不截尾或切碎。`eligible` 表示可投递，是否送达以 ES 和 Milvus 逐行核对为准。

## 3　在 Attu 核对一段经历或一个岗位

1. 在 [本地 Attu](http://127.0.0.1:13000) 连接 `milvus:19530`，选择数据库 `talent_recommendation`。先用 [ES 查询](ES只读查询.txt) 获取目标租户的主体 ID、代次和范围。
2. 在 `talent_vector_v2` 用 `tenant_id == <租户> and talent_id == <人才>` 过滤。检查 `scope_type`、`scope_id`、`embedding_text` 与 `input_hash`。按范围回查同一 `tr_dev_talent` 文档内的 `experiences[]`，再用 `source_refs` 定位到简历、修订、表、行、字段。
3. 在 `job_vector_v2` 用 `tenant_id == <租户> and job_id == <岗位>` 过滤。同一有效岗位期望一行。职责和经验语境组合到 `embedding_text`，时长、上下界和同段要求仍在 ES 的 `requirements[]` 核验。
4. 将尖括号换成真实整数。若无行，先看 ES 的 `input_state`、`vector_count` 和发布状态。若存在旧行，先核对 `generation`、版本和输入摘要，避免把未完成清理的旧行计入当前结果。输入文本仅限获授权的本地调试，避免导出原文和向量。

## 4　发布、召回和切换

- `resumeSearchRefresh` 只发布已确认的简历。`talentSearchRefresh` 和 `jobSearchRefresh` 分别按画像和生效来源更新聚合文档。MySQL 保存业务事实、知识词条和别名。本次没有独立简历或知识库向量集合。
- 事务提交后按域写入 Redis Streams。`searchStreamConsume` 合并同一主体的通知，按最新业务数据重建 ES。ES 刷新可见后，按固定顺序重组原文，校验输入摘要，复用或生成向量。写前复核代次，写后回读核对主键、版本、摘要和数量。未完成的消息留在消费组重试。
- `talentSearchRefresh` 和 `jobSearchRefresh` 独立核对 MySQL 与 ES，处理漏发、过期和删除。`vectorSearchRefresh` 从 ES 和 Milvus 两侧收集主体，修复缺失、错版和多余的向量。对账不依赖消息留存。调度频率与升级流程见[同步说明](../../schema/README.md#es-增量同步与重建)。
- 选岗只读已发布数据。ES 走可见性、硬条件、规范词和关键词路径。Milvus 取同版整岗查询向量，在同租户、同模型和模板的任职与项目间一起搜索。首查最多 100 行，命中满额时可在同一时限内扩查，默认上限 400 行。回到 ES 当前快照复验两端 ID、可见性、代次、画像版本、范围和摘要。同一人的多段有效证据均保留，按最佳有效命中计一次。缺失、错版或超时则继续 ES 路径。相似度不能证明时长、资质或同一段实践。
- 旧窗口与反馈沿用原索引和历史字段。新版回执增加两侧范围、代次和摘要，可从结果定位到命中经历。

### 升级步骤

先暂停旧版发布器，保留原有别名指向、集合名和版本。使用新版配置 `MILVUS_TALENT_COLLECTION=talent_vector_v2`、`MILVUS_JOB_COLLECTION=job_vector_v2`、`VECTOR_EMBEDDING_VERSION=whole_v2`。按[本地 Milvus 与 Attu](../../../README.md#本地-milvus-与-attu)初始化两个新集合。切换期间可关闭 `RECOMMENDATION_VECTOR_ENABLED`，独立启用 `VECTOR_INDEX_ENABLED` 进行交付。请先核对环境和发布范围，有效数据的向量投递会调用配置的嵌入服务。

```sh
# 在 backend/ 下执行。简历独立换别名，人才和岗位成对切换。
uv run --locked python -m tools.sync_recommendation_es --rebuild
# 按 ES 和 Milvus 的差异补齐向量，或交由 vectorSearchRefresh 定时执行
uv run --locked python -m tools.sync_vectors --limit 32 --batches 10
uv run --locked python -m tools.audit_vectors
```

审计报告中 `missing`、`unexpected`、`source_mismatch`、`provenance_mismatch` 和 `orphan_scopes` 均应为零。同步期间有变更时，在发布稳定后复查。

重建成功后解除旧经历和条款别名，保留旧物理索引及旧集合。对账通过后再启用在线语义召回。跨库切换没有全局事务。回退时需停写、恢复配套程序、旧别名和集合配置，并按对应版本重新对账。

## 5　验收与风险

| 核对项 | 通过口径 |
|---|---|
| 聚合完整性 | 按租户统计三个索引的根文档主键，分别与当前可入库的简历、人才、岗位核对。无额外经历或条件业务索引。主简历、补充来源、项目归属和证据引用均能解析。 |
| 行数及重复 | 每个有效主体范围恰好 1 个主键。向量总数等于有效工作段数加有效项目数、有效岗位数。重复发布不新增行。修改同一段时主键不变，文本变更后摘要变化。不同真实经历禁止按文本强行合并。 |
| 语义质量 | 对照脱敏样本，单字“等”没有独立行，电话客服保留，工具与团队环境不自动升级为个人能力。无有效文本时拒绝空向量并记录原因。 |
| 跨类型与资格 | 受控用例中同一个岗位可以搜到任职和项目证据。验收范围还包含不同经历拼接、客户行业冒充本人业务、同一人占满候选、职业相似但时长不足等反例。 |
| 版本与删除 | 测试旧任务晚到、主简历更换、项目撤回、停招、过期和发布中断。错误版本不能显示，最新任务能重放，最终无孤儿行。 |
| 效果与性能 | 在同版脱敏评测集上对照 ES 单独召回、旧片段模型与整段模型，比较人工合格样本 Recall@K、工作与项目各自独有命中、错误放行、P95、文档大小、发布延迟和模型输入量。无标注时不声称准确率提升。 |

一个整岗向量可能弱化罕见技能，优先通过 ES 规范词与关键词通道补回。大文档更新要重写根文档，建议合并短时间内同一主体的多次变更，记录高分位体积及刷新耗时。若单岗位实际混入多个独立招聘方向，先在岗位域拆成独立职位，避免把不同职业合在一条向量中。

[结构回归](../../../backend/tests/test_search_schema_docs.py)逐项核对建库代码与两份 JSON。[隔离集成测试](../../../backend/tests/test_whole_search_integration.py)使用合成记录和替代编码器验证实际存储、重放、召回与撤回。该测试无法评估模型相关性。真实效果评估见[验收与真实数据评测](验收与真实数据评测.md)。
