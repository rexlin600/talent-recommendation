# 简历、人才与岗位的检索数据结构

**业务对象决定 ES 的文档边界，完整经历决定 Milvus 的向量边界。** 一个人有几段可用的任职和项目，就有几条人才向量。一个招聘岗位默认形成一条查询向量。职位、行业、业务、技能在经历里描述上下文，在 ES 中可单独检索。

| 对象 | 业务域与 ES 逻辑索引 | 一份文档包含什么 | Milvus 生效行数 |
|---|---|---|---|
| 简历 | 简历域 `tr_resume` | 一份已确认简历的当前修订，保留原始章节及来源 | 0 |
| 人才 | 人才域 `tr_talent` | 一个人的画像及采纳事实，内嵌工作和项目经历 | 每段有效任职 1 条，每个有效项目 1 条 |
| 职位 | 岗位域 `tr_job` | 一个岗位的画像、职责、条件、分组逻辑与证据 | 一个有效岗位 1 条 |
| 展示和反馈 | 推荐域 `tr_recommend_window`、`tr_recommend_feedback` | 保留既有历史回执与反馈语义，不加入业务候选池 | 0 |

新版将 `tr_talent_experience` 并入人才的 `experiences[]`，将 `tr_job_segment` 并入岗位的 `duties[]` 和 `requirements[]`。独立业务检索索引由 5 个收敛为 3 个，另保留 2 个推荐记录索引。字段参考由当前建库代码核对，业务前缀使用 `tr`，不同环境通过独立的 ES 和 Redis 实例隔离。

简历、人才和岗位通过固定别名读写。物理名由别名、北京时间日期和当日批次组成，例如 `tr_job-20261216-001`。岗位和人才同批切换，简历单独编号。推荐窗口和反馈使用独立别名，岗位与人才重建不会替换历史记录。

## 1　ES 的字段和查询边界

三个业务索引直接使用主体 ID 的十进制字符串作为 `_id`。三个别名指向各自的物理版本。`nested` 在此表示一个根文档内可独立匹配的对象数组。`stored` 表示保留在 `_source` 且该对象设置 `enabled:false`。完整 [ES 映射](ES-mappings.json) 以别名为键，对应各自的建索引请求体。

```text
tr_resume                             # _id = resume_id
  resume_id, revision, talent_id, generation, lexicon_version  long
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
tr_talent                             # _id = talent_id
  talent_id, profile_id, profile_version, primary_resume_id  long
  generation, lexicon_version, facet_version long    active boolean
  status, basic object                 # 可见性、联系许可、保留期限、当前地区等
  portrait object                      # 画像摘要、资历、任职总月数、风险、待核验事项
  resume_sources[] nested              # 所有已采纳来源、版本、主简历标志、补充资料 ID
  educations[], credentials[], job_intents[], self_reported_skills[] nested
  evidence_passages[] nested     片段 ID、章节、同记录键、脱敏正文、来源、摘要和修订
  evidence_coverage stored       每章的记录、覆盖、片段、超限计数和缺口原因
  match_scopes[] nested          同记录范围与来源类型
    values[] nested              code、part、definition_version、unit、evidence_ref
      value_code / value_num / value_date    枚举、数值、日期，按类型使用
      valid_from / valid_to date             生效起止，读取时按同一评估日核实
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
    source_content text               # 当前经历在简历中的引文，遮蔽隐私后只存储不索引
    semantic_sources stored            # 正文版本、来源路径、因长度省略的片段数
    semantic_expansions stored         # 可选的标准活动与对应原句路径
```

人才文档保留可独立检索和复核的有效事实。人才文档不再保存 `resume_archive`、`occupational_facts.experiences`、`semantic_segments` 等正文副本。画像通过经历标识引用证据。详情中的多个来源通过 `source_refs` 成组保存。要求“同一任职中担任某职位并做过某业务”时，把两项条件放在同一次 `nested(path=experiences)` 查询中，返回 `inner_hits` 定位证据。跨经历年限需按实际任职区间计算。

```text
tr_job                                # _id = job_id
  job_id, job_profile_id, facts_token, generation long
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
    rule_spec stored            经校验的证据范围、用途、比较值和检索提示
  execution_plan stored        condition_routes、基础查询、预算、依赖和封印
  policy_version long          岗位内策略版本
  policy_state, policy_digest, rules_version, condition_version, recall_version keyword
  score_policy stored          逐项满分和父条件绑定，组小计由程序生成
  condition_context stored     目录分组与事实定义依赖
  archive_extras stored                # 其他未在主字段表达的许可章节
  input_state, input_hash keyword      # 本岗只有一份整岗语义输入
  source_content text                 # 当前确认的 JD 原文，遮蔽隐私后只存储不索引
  semantic_sources stored              # 正文版本、模式、来源路径、因长度省略的片段数
  semantic_expansions stored           # 可选的典型任务引用和标准活动
```

相同岗位标题来自基本信息和画像条件时，条件写 `value_ref="title"`，由核验程序取值。需要全文检索时搜索标题及职责字段。结构化条件中的数值和证据仍保留。派生的月数用于预筛，最终核验遵守原始单位、上下界和时长口径。

**检索辅助字段**　生产映射保留原有资格判定、排序、展示和发布所需字段，包括 `signals`、`gate_*`、`execution_plan`、`proof_key`、`vector_count` 等。人才的 `experiences[].matching` 只用于恢复精确核验所需的附加字段和原始措辞。`vector_count` 是本次发布应该有的向量行数。用 `_count` 核对主体数，用 `nested` 聚合核对经历数。具体请求见 [ES 只读查询](ES只读查询.txt)。

## 2　Milvus 的两张集合

业务数据库默认使用 `talent_recommendation`，岗位和人才集合分别使用 `job_vector` 与 `talent_vector`。模型、维度及输入规则的版本独立管理，集合名不附加版本号。两张集合均使用显式主键，关闭动态字段。完整类型、可空性和索引见 [Milvus-schema.json](Milvus-schema.json)。ES 保存发布代次、业务版本、来源关系和输入摘要。Milvus 保留能直接定位原始记录、预筛候选和计算相似度的字段。

| 用途 | `job_vector`（整岗，query） | `talent_vector`（每段经历，document） |
|---|---|---|
| 来源 | `job_id` INT64 | `resume_id`、`experience_id` INT64，`scope_type` VARCHAR(16)，取 work 或 project |
| 性别 | `gender_code` INT32，明确的硬性要求 | `gender_code` INT32，1 男、2 女 |
| 年龄 | `min_age`、`max_age` INT32，周岁上下限均包含 | `birth_year`、`birth_month` INT32，按查询日换算 |
| 学历 | `min_education_level` INT32 | `education_level` INT32，已取得的可比最高学历 |
| 总工龄 | `min_work_months`、`max_work_months` INT32，含边界 | `work_months` INT32，按人计算，所有经历共用。主简历确认仍在职时另存 `ongoing_confirmed_ym` INT32（YYYYMM），否则为空 |
| 工作城市 | `city_codes` ARRAY&lt;INT32&gt;，现居或意向满足一项即可 | `expected_city_codes` ARRAY&lt;INT32&gt;，有效期望城市。两类资料齐全时 `city_complete` 为真 |
| 所在地 | 与期望城市共用工作城市选项 | `current_city_codes` ARRAY&lt;INT32&gt;，现居地的可比市级编码 |
| 主键与向量 | `id` VARCHAR(64) 主键，`embedding` FLOAT_VECTOR(1024) | 同左 |
| 原文 | `source_content` VARCHAR(65535)，已确认 JD 原文 | `source_content` VARCHAR(65535)，本段任职或项目的原文引文 |
| 模型输入 | `content` VARCHAR(8192)，岗位原文片段 | `content` VARCHAR(8192)，单段经历原文片段 |
| 知识库辅助检索文本 | `expanded_content` VARCHAR(4096)，无扩展时为空串 | 同左 |

**预筛口径**

- 只下推推荐规则中可以独立判断的硬项。学历沿用 ES 比较级别（大专 2、本科 3、硕士 4、博士 5）。总工龄下限向上取整到月，上限向下取整。可放宽的上限、偏好、单项技能时长和同段实践要求留给后续核验。
- 周岁按查询当日计算。人才侧只存出生年月，月份未知时保留该年所有可能生日。生日所在月无法确定是否已过生日时，先保留人才，再由 ES 和资格规则按原始日期核验。跨月和跨年无需重算向量。
- 岗位按市招聘时，现居地和每个有效期望地在向量写入和查询时分别归到所属城市，再按市去重。成都（`510100`）可召回武侯区（`510107`）、金堂县（`510121`）和都江堰市（`510181`），不会把绵阳（`510700`）当作成都。直辖市各区归到直辖市，省直辖县级行政区保留各自编码。
- 只有一组可比的市级硬条件且现居和意向允许的城市相同时，才用两者的并集比对工作城市。两类证据不全时保留候选。只填四川省不能证明符合成都要求。岗位明确限定某区县时，用 ES 中的原始区县证据核验。文字地名、复杂组合和按市去重后超过 64 个编码的集合也留给后续核验。
- 工龄按已确认任职区间合并后累计整月，空窗不计，并行任职不重复。首次确认、修改任职起止时间或在职状态、增删任职和主动核实仍在职会更新 `resume_archive_state.work_confirmed_at`。补充说明、词库变更、自动回补、重建画像或索引均不会将该日期推进到今天。
- 主简历确认时仍在职且已跨月时，ES 和 Milvus 预筛保留可能达到下限的记录。向量命中和资格核验按查询月份减去最近在职确认月份，所得月数加已确认工龄只作可能上界。与岗位要求没有交集则排除。仅部分重叠时，以“待核实”展示，不能得到工龄命中分，也不能放宽专项技能或行业年限。已确认超过硬性上限仍排除。无需按月改写索引。
- 数值字段的 `null` 代表没有可比较的值，区别于已知工龄为 0。城市空数组表示本次不限制。任一侧资料不足时保留候选，最终资格由原文证据和规则判定。职位、行业与技能用语继续参与语义召回，避免精确词项过滤挡住同义表达。
- 简历或岗位编号、经历类型与硬条件建倒排索引。向量沿用 FLAT / COSINE。按岗位找人时，初查和扩查都在 Milvus 的 `filter` 中应用相同约束。反向查询岗位时，向量访问层也可按人才事实比较岗位上下限。

以 2026 年 12 月查询为例，某岗位明确要求本科及以上、至少两年工作经验，城市可选上海或深圳。以下表达式在相似度排序前排除已知冲突，未知项仍进入核验。

```text
(education_level is null or education_level >= 3)
and (work_months is null or work_months >= 24 or ongoing_confirmed_ym < 202612)
and (city_complete == false
     or array_contains_any(current_city_codes, [310000, 440300])
     or array_contains_any(expected_city_codes, [310000, 440300]))
```

**来源与去重**

- 人才向量按实际来源简历定位，包括已采纳的补充简历。用 `resume_id` 在当前 ES 快照的 `source_resume_ids` 查到人才，按经历类型和来源行号核对 `experiences[]`。同一人的多段有效经历保留全部证据，按最佳有效命中计一次。简历换绑后按当前归属核验。
- 主键的前 32 个十六进制字符取自域、模型、正文格式版本、部署配置版本和正文摘要的组合哈希，供相同输入复用。后 32 个字符取自岗位 ID 或来源简历、经历类型和经历行号的组合哈希。两段均取紧凑 JSON 数组的 SHA-256 前半段。复用时还要逐字比对输入。只修改硬条件时可覆盖同一行，模型或文本变化时先发布新行，再精确删除旧主键。
- `source_content` 用于逐条复核，保留原序和标点并遮蔽隐私。ES 的 `semantic_sources.source_hash` 单独校验原文及所属范围，`source_bytes` 记录字节数。缺少可核验的原文时留空。超过 65,535 字节时仅保留在 ES，Milvus 原文列为空。
- 模型只接收 [`content` 中的脱敏原文片段](向量内容构建设计提案.md)。保留完整句，正文总长含换行最多 8,192 个 UTF-8 字节。因容量省略的有效片段数仅记录在 ES 的 `semantic_sources.omitted_count`。仅有超长核心句时标记 `too_long`。
- 岗位没有职责和可用要求时，优先保留明确的职位名、职位类型和所属行业，`semantic_sources.mode` 为 `title_context`。确实只有可召回的职位名时为 `title_only`。只有职称、环境清单或缺少本人工作与可归属成果的人才经历标为 `insufficient`。只有 `eligible` 的记录发布向量。两端 `semantic_sources.paths` 记录选用的来源位置，`source_content[n]` 表示原文第 n + 1 行。
- ES 的 `semantic_expansions.position` 保留核准的职位编码和词库原句，`semantic_expansions.activities` 保留标准活动和对应原句路径。Milvus 的 `expanded_content` 供核对，独立于输入摘要、主键、向量与资格判定。只改扩展时同步更新该列并复用原向量。

## 3　在 Attu 核对一段经历或一个岗位

1. 在 [本地 Attu](http://127.0.0.1:13000) 连接 `milvus:19530`，选择数据库 `talent_recommendation`。用 [ES 只读查询](ES只读查询.txt) 获取岗位或经历的来源编号。
2. 在 `talent_vector` 使用 `resume_id == 123 and scope_type == "work" and experience_id == 456`。示例对应 ES 的 `123/resume_work_experience/456`。项目对应 `resume_project_experience`。通过 `source_refs` 可回查简历修订和原始字段。
3. 在 `job_vector` 使用 `job_id == 789`。将示例数字替换为实际编号。核对性别、年龄范围、学历、工龄、城市和脱敏输入。两张集合都应分别核对 `source_content`、`content` 和 `expanded_content`。无行时先看 ES 的 `input_state`、`vector_count` 和可见状态。避免导出原文和向量。

## 4　发布、召回和切换

- `resumeSearchRefresh` 只发布已确认的简历。`talentSearchRefresh` 和 `jobSearchRefresh` 分别按画像和生效来源更新聚合文档。MySQL 保存业务事实、知识词条和别名。
- `searchStreamConsume` 更新人才前记录旧简历来源。ES 刷新后按最新文档重组输入并校验摘要。向量写入前后复查 ES 代次、来源和预期行数，读回比对主键、原文、正文、扩展和预筛字段。移除来源前再次核查当前归属，避免误删转移给其他人的经历。
- `vectorSearchRefresh` 分页比对 ES 和 Milvus，补齐遗漏、修正预筛字段并清理多余向量。ES 与 Milvus 独立发布，同步间隙新资料可能暂时缺席语义通道。调度与补偿见[同步说明](../../schema/README.md#es-增量同步与重建)。
- [四组八路](README.md#四组八路)对每个基础与补充请求单独执行正向检索及硬条件。D2 整岗向量缺失时仍可使用临时条件向量。每条请求按人去重前核对来源简历、经历主键、正文摘要、过滤标量和可见性。失败、资料未覆盖与执行完成但零命中分别记录。

### 升级步骤

以下命令在 `backend/` 执行。先核对环境和数据范围。上一版已使用 `whole_v4` 且模型、维度、正文和集合匹配时，沿用现有 Milvus 行。首次接入向量或输入确实改变时再做增量投递。库存版本的前置条件是岗位状态已迁至 `job.status`，且 ES 按人才和岗位聚合。更旧版本应先完成相应领域迁移。

1. 备份业务库、记录当前 ES 别名与向量核对结果。协调 Web、RPC 和由操作人管理的 Task 使用同一份配置和发行版本。在加载新代码前先以 `RECOMMENDATION_PARALLEL_JOB_IDS=-` 暂停新版选岗，避免发布期间读到混合版本。
2. 先预览并执行[增量结构升级](../../schema/README.md#以岗找人第四版)。升级只补充缺失的列和表。不会替岗位负责人确认历史条件。

```sh
uv run --locked python -m tools.migrate_recommendation
uv run --locked python -m tools.migrate_recommendation --apply
uv run --locked python -m tools.migrate_recommendation
```

3. 确认检索端使用 `MILVUS_DATABASE=talent_recommendation`、`MILVUS_JOB_COLLECTION=job_vector`、`MILVUS_TALENT_COLLECTION=talent_vector`。两个集合使用同一模型空间。只重建岗位与人才，独立的简历别名、窗口和反馈保持原状。

```sh
uv run --locked python -m tools.sync_recommendation_es --job-talent-only --rebuild
uv run --locked python -m tools.sync_recommendation_es --job-talent-only
uv run --locked python -m tools.audit_vectors
```

4. 重建在新物理索引校验分片和文档数，完成后原子切换两侧别名。新计划必须能校验，已采纳章节和通用事实须能按来源回查。核对 `es_failed` 和 `es_deferred`。如向量有缺口，在已配置嵌入服务和 `VECTOR_INDEX_ENABLED=true` 时执行 `uv run --locked python -m tools.sync_vectors --limit 32 --batches 10` 并再次对账。重点排查 `missing`、`unexpected`、`source_mismatch`、`provenance_mismatch` 和 `orphan_scopes`。不能靠重命名或临时造空集合消除差异。
5. 刷新运行中的 Web、RPC 与 Task 配置。本地 Task 由使用人从仓库根目录在前台执行 `./backend/start-local.sh task`。有旧进程时在原终端完成切换。旧程序无需改动业务源也可能用旧格式发布新资料。兼容摘要仅避免未变化文档被重复覆盖，不能替代进程升级。
6. 用英文逗号分隔的岗位 ID 逐步启用，验证首次选岗、调整分值、刷新、翻页、最新反馈和事实撤回。确认稳定后使用 `*` 开放全部。上线前按实际身份配置授权名单。生产回退前先暂停新批次和写入，追平撤回、授权和来源变更，核对旧物理索引能安全读取后再成对回切。会恢复已废止硬条件的岗位保持暂停。保留新增表和审核历史，不依赖下线的 Milvus 历史库。

### 生效范围和依赖

| 参数 | 默认 | 影响 |
|---|---|---|
| `RECOMMENDATION_PARALLEL_JOB_IDS` | `*` | 全部岗位、指定岗位列表或 `-` 暂停。超出范围明确提示 |
| `RECOMMENDATION_CONDITION_QUERIES_ENABLED` | `true` | 控制独立条件请求，关闭后继续执行基础八路与候选内核实 |
| `RECOMMENDATION_TEMPORARY_VECTORS_ENABLED` | `true` | 只影响临时条件向量。D2 整体还受 `RECOMMENDATION_VECTOR_ENABLED` 控制 |
| `TALENT_FACT_PUBLICATION_ENABLED` | `true` | 暂停新增事实核准与新检索值发布。已发布且仍有效的历史值可查，撤回仍可操作 |
| `RECOMMENDATION_SCORE_ACTORS`、`TALENT_FACT_REVIEW_ACTORS` | 默认服务账号 | 独立配置允许评分和审核的服务身份。使用当前服务器身份，客户端不能指定操作者 |
| `RECOMMENDATION_QUERY_TIMEOUT_MS` | 5000 | ES 多请求和 D2 等待时限。单次 ES 检索模板另设 2000 毫秒上限 |
| `RECOMMENDATION_DECISION_WORKERS`、`RECOMMENDATION_DECISION_TIMEOUT_SECONDS` | 6、25 | 每批并发判断数与单次判断时限。最多重试一次 |
| `RECOMMENDATION_BATCH_SECONDS`、`RECOMMENDATION_RUN_TTL_SECONDS` | 600、1800 | 批次判断预算与短期缓存有效秒数。网页主动刷新重新召回并重新判断 |

- 推荐服务需要 Redis、可用的 ES 业务及回执别名和已配置的决策模型。D2 启用时还需可用的 Milvus，临时语义句使用 query 模式编码。脱敏内容是否可发送给配置的模型服务要按部署环境确认。
- 单分片从同一 PIT 取最新序号的发布标记和精确总数。多分片额外核对各主分片写序号，要求能够读取对应索引的统计信息。未完成发布、快照失效或分片结果不完整时不能复用旧批次。ES 与 Milvus 不共享事务，需在同批 ES 重新确认向量来源。
- 注册事实和材料覆盖属于检索投影。`sync_meta.observed_key` 是档案兼容摘要，`recommendation_key` 另含评分、条件计划、词库、定义与审定事实的依赖。重复对账不应生成多余的人才版本。

## 5　验收与风险

| 核对项 | 通过口径 |
|---|---|
| 聚合完整性 | 统计三个索引的根文档主键，分别与当前可入库的简历、人才、岗位核对。无额外经历或条件业务索引。主简历、补充来源、项目归属和证据引用均能解析。 |
| 行数及重复 | 每个有效主体范围恰好 1 个主键。向量总数等于有效工作段数加有效项目数、有效岗位数。重复发布不新增行。仅原文、扩展或筛选字段变化且模型输入相同时主键不变，文本变化后旧主键撤回。不同真实经历禁止按文本强行合并。 |
| 语义质量 | 对照脱敏样本，单字“等”没有独立行，电话客服保留，工具与团队环境不自动升级为个人能力。无有效文本时拒绝空向量并记录原因。 |
| 跨类型与资格 | 受控用例中同一个岗位可以搜到任职和项目证据。验收范围还包含不同经历拼接、客户行业冒充本人业务、同一人占满候选、职业相似但时长不足等反例。 |
| 版本与删除 | 测试旧任务晚到、主简历更换、项目撤回、停招、过期和发布中断。错误版本不能显示，最新任务能重放，最终无孤儿行。 |
| 效果与性能 | 在同版脱敏评测集上对照 ES 单独召回、旧片段模型与整段模型，比较人工合格样本 Recall@K、工作与项目各自独有命中、错误放行、P95、文档大小、发布延迟和模型输入量。无标注时不声称准确率提升。 |

一个整岗向量可能弱化罕见技能，优先通过 ES 规范词与关键词通道补回。大文档更新要重写根文档，建议合并短时间内同一主体的多次变更，记录高分位体积及刷新耗时。若单岗位实际混入多个独立招聘方向，先在岗位域拆成独立职位，避免把不同职业合在一条向量中。

[结构回归](../../../backend/tests/test_search_schema_docs.py)逐项核对建库代码与两份 JSON。[隔离集成测试](../../../backend/tests/test_whole_search_integration.py)使用合成记录和替代编码器验证实际存储、重放、召回与撤回。该测试无法评估模型相关性。真实效果评估见[验收与真实数据评测](验收与真实数据评测.md)。
