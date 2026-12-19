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
  recall_tie long                      # 路内同分时按稳定键、人才编号打散
  gate_version integer                 # 当前为 6，取证逻辑变化会触发重新发布
  gate_denials keyword[]               # 预筛仅使用已证实矛盾的对应标记
  education_level, work_months integer # 可确定的最高学历与累计工龄，未知值为空
  gate_regions[], gate_intent_regions[] keyword    gate_city_complete boolean
  resume_sources[] nested              # 所有已采纳来源、版本、主简历标志、补充资料 ID
  educations[], credentials[], job_intents[], self_reported_skills[] nested
    job_intents.role_codes[], job_intents.industry_codes[] keyword   # 意向的并列方向，仅存启用编码
  evidence_passages[] nested     片段 ID、章节、同记录键、脱敏正文、来源、摘要和修订
  coverage_keys keyword[]        material-1、section:章节名、facts、industry、industry_hint、vectors
  verification_bytes integer     估算同版核实时读回的文档字节数
  evidence_coverage stored       每章的记录、覆盖、片段、超限计数和缺口原因
  match_scopes[] nested          同记录范围与来源类型
    values[] nested              code、part、definition_version、unit、evidence_ref
      value_code / value_num / value_date    枚举、数值、日期，按类型使用
      valid_from / valid_to date             生效起止，读取时按同一评估日核实
  experiences[] nested                 # 同一数组内，每段任职或项目一个对象
    scope_id, kind, parent_scope_id keyword      # work / project，项目可挂靠任职
    start_date, end_date date          months integer    ongoing boolean
    position, role, company, project_name text + keyword
    employer_industries[], customer_industries[], business[] text + keyword
    position_code, company_code, employer_industry_codes[], customer_industry_codes[], business_codes[] keyword
    position_hint_code, employer_industry_hint_code keyword  # 仅用于同段召回，不能证明任职或行业年限
    position_keys[], position_keywords[], industry_keywords[], skill_keywords[] keyword
    position_topic_codes[], industry_topic_codes[], skill_topic_codes[] keyword
    position_industry_codes[], position_action_keywords[] keyword
    occupation_basis stored              # 词、标准码、来源路径和提取依据
    context[], activities[], outcomes[] text     # 语境、实际工作、成果各自去重
    practiced_skills[] nested          # 技能名、编码、时长、熟练度、证据引用
    environment[] text + keyword       # 技术环境，与本人实践、自述分别存储
    events stored                      # 事件、本人动作、责任、正反证及原句位置
    source_refs stored                 # 路径 → 来源简历、修订、表、行和字段
    input_state, input_hash keyword    # 这段经历能否生成向量、实际输入摘要
    source_content text               # 当前经历在简历中的引文，遮蔽隐私后只存储不索引
    semantic_sources stored            # 正文版本、来源路径、因长度省略的片段数
    semantic_expansions stored         # 可选的标准活动与对应原句路径
```

**学历预筛区分层次冲突与材料不足。** 对独立的学历下限，ES 的每条检索先检查可比较的 `education_level`。同一版 `gate_version=6` 下，若逐档比较得出有来源的明确矛盾，`gate_denials` 还会保存对应的 `gap_degree_等级`。只披露“高中及以下”时，确切学历保留为空。要求大专及以上时可依据 `gap_degree_2` 排除。要求高中时不能据此推断高中毕业。无材料、在读、未知和过期投影不能用这个标记排除。原有的 `degree_等级` 同时包含资格缺证，用于完整性核查，不能直接用于路内截断前的排除。

D2 在 Milvus 先过滤可比较的标量，同版 ES 再用各路共用的资格查询校验证据、归属和授权，筛掉的经历不占 200 人名额。达到探测边界且人数不足时按预算补深。无需为“高中及以下”自造一个已取得的学历，也无需给向量集合增加新字段。

人才文档保留可独立检索和复核的有效事实。人才文档不再保存 `resume_archive`、`occupational_facts.experiences`、`semantic_segments` 等正文副本。画像通过经历标识引用证据。详情中的多个来源通过 `source_refs` 成组保存。要求“同一任职中担任某职位并做过某业务”时，把两项条件放在同一次 `nested(path=experiences)` 查询中，返回 `inner_hits` 定位证据。跨经历年限需按实际任职区间计算。

```text
tr_job                                # _id = job_id
  job_id, job_profile_id, facts_token, generation long
  portrait_token, scope_id keyword     status integer   ready boolean   valid_until date
  title, company text + keyword        basic, addresses[], schedule, compensation
  portrait object                      # 岗位职责、行业、业务、画像结论与风险
  duties[] nested                      # 一条原始职责保留一次，带 duty_id 和证据来源
  position_keys[], position_keywords[], industry_keywords[], skill_keywords[] keyword
  position_topic_codes[], industry_topic_codes[], skill_topic_codes[] keyword
  position_industry_codes[], position_action_keywords[] keyword
  occupation_basis stored              # 词、标准码、来源路径和提取依据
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
  condition_context stored     目录分组、事实定义依赖和可选的近岗线索 position_hint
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
- 简历或岗位编号、经历类型与硬条件建倒排索引。岗位主向量采用 FLAT，人才集合默认 FLAT，可按验证结果选择 HNSW 或 IVF_FLAT。统一采用 COSINE。按岗位找人时，初查和扩查都在 Milvus 的 `filter` 中应用相同约束。反向查询岗位时，向量访问层也可按人才事实比较岗位上下限。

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
- [三组六路](README.md#三组六路)对每个基础与补充请求单独执行正向检索及硬条件。D2 整岗向量缺失时仍可使用临时条件向量。每条请求按人去重前核对来源简历、经历主键、正文摘要、过滤标量和可见性。失败、资料未覆盖与执行完成但零命中分别记录。

### 升级步骤

以下命令在 `backend/` 执行。先核对环境和数据范围。上一版已使用 `whole_v4` 且模型、维度、正文和集合匹配时，沿用现有 Milvus 行。首次接入向量或输入确实改变时再做增量投递。库存版本的前置条件是岗位状态已迁至 `job.status`，且 ES 按人才和岗位聚合。更旧版本应先完成相应领域迁移。

1. 备份业务库、记录当前 ES 别名与向量核对结果。协调 Web、RPC 和由操作人管理的 Task 使用同一份配置和发行版本。在加载新代码前先以 `RECOMMENDATION_PARALLEL_JOB_IDS=-` 暂停新版选岗，避免发布期间读到混合版本。
2. 先预览并执行[增量结构升级](../../schema/README.md#以岗找人规则版)。第二条命令会清理退役词库和派生字段，执行前须核对目标实例和备份。上线前按清单重新确认受影响岗位。

```sh
uv run --locked python -m tools.upgrade_rule_windows
uv run --locked python -m tools.upgrade_rule_windows --apply --retire-catalog
uv run --locked python -m tools.upgrade_rule_windows
```

3. 确认检索端使用 `MILVUS_DATABASE=talent_recommendation`、`MILVUS_JOB_COLLECTION=job_vector`、`MILVUS_TALENT_COLLECTION=talent_vector`。两个集合使用同一模型空间。本次退出旧职能目录涉及三种文档。必须同时安排简历重建和岗位、人才成对重建。仅增量更新无法从旧映射删除字段。不要在此次退役使用 `--job-talent-only`。展示凭证和反馈保留原别名。

```sh
uv run --locked python -m tools.sync_recommendation_es --rebuild
uv run --locked python -m tools.sync_recommendation_es
uv run --locked python -m tools.audit_vectors
```

4. 先校验并切换简历索引，随后在同一批次校验岗位、人才并原子切换这一对别名。三者之间分两步发布，期间继续暂停推荐。若第二步失败，按记录恢复简历别名或修复并重试，避免新旧结构混用。核查三个当前映射，简历的 6 个、岗位的 2 个、人才的 4 个旧职能字段均应消失。新计划必须能校验，已采纳章节和通用事实须能按来源回查。核对 `es_failed` 和 `es_deferred`。如向量有缺口，在已配置嵌入服务和 `VECTOR_INDEX_ENABLED=true` 时执行 `uv run --locked python -m tools.sync_vectors --limit 32 --batches 10` 并再次对账。重点排查 `missing`、`unexpected`、`source_mismatch`、`provenance_mismatch` 和 `orphan_scopes`。不能靠重命名或临时造空集合消除差异。
5. 刷新运行中的 Web、RPC 与 Task 配置。本地 Task 由使用人从仓库根目录在前台执行 `./backend/start-local.sh task`。有旧进程时在原终端完成切换。旧程序无需改动业务源也可能用旧格式发布新资料。兼容摘要仅避免未变化文档被重复覆盖，不能替代进程升级。恢复定时刷新时，在执行器上线后检查调度组内的 `recommendationWindowRefresh`。若缺失，按 [XXL-JOB 安装说明](../../../README.md#使用招聘工作台) 执行 `uv --directory backend run --locked python -m app.apps.task.install_resume_jobs`。该命令在仓库根目录运行，会补齐缺少的业务调度、更新标题和清理退役处理器。新装的推荐巡检默认启用，每分钟第 37 秒触发，需从调度日志核对实际执行。
6. 用英文逗号分隔的岗位 ID 逐步启用，验证首次选岗、调整分值、刷新、翻页、最新反馈和事实撤回。确认稳定后使用 `*` 开放全部。上线前按实际身份配置授权名单。生产回退前先暂停新批次和写入，追平撤回、授权和来源变更，核对旧物理索引能安全读取后再成对回切。会恢复已废止硬条件的岗位保持暂停。保留窗口扩展与审核历史，不依赖下线的 Milvus 历史库。

### 版本与排序核查

- 只接受通过摘要校验的 `rules-7.0` 执行计划和 `evidence-4` 评分政策。核对岗位 `execution_plan.checks / key_groups / condition_routes` 和实际生效项。岗位只调分不改变向量输入。旧版自定义政策需要确认后重新生效，能按原条目和证据对应的分值及人工判据保留作草稿。
- 人才事件使用 `clauses-4`，逐项核实使用 `verified-items-6`。投影摘要纳入评分政策、事件识别和编码空间。新版本需重新同步岗位和人才，核对材料修订和事件偏移，再刷新推荐窗口。单纯刷新页面不能替代重新发布。相同编码空间与输入的向量可以复用。
- 人才投影核对 `gate_version=6`、`gate_denials`、`resume_sources`、`experiences.scope_id`、`experiences.events`、`evidence_passages`、`evidence_coverage`、`match_scopes.values` 和 `recall_tie`。旧嵌套结构不能原地兼容时重建新物理索引，先核实再切换别名。结构化事实缺失、无可用正文和投影缺件分开统计。
- 核对岗位根文档和人才 `experiences` 两处的关键词及溯源。主职名或标题的独立方向进入 `position_keys`，推断的岗位主题不能成为精确职名。每条经历最多 12 个岗位词、14 个行业词、24 个技能词、32 个动作词。只有启用且可唯一定位的标准词提供主题编码。正式名、原文声明、已核准绑定、目录活动、来源标签、受控线索都保留各自依据。原文能证明的职名或行业可先保留文本，没可靠依据则留空。
- 意向与实际任职分开。任职的同行业过滤优先 `employer_industry_codes`，再看明确的 `employer_industries.keyword`。两者都缺时才允许 `employer_industry_hint_code`、`industry_topic_codes`、`industry_keywords` 命中。明确行业基础分 64 高于线索上限 59。岗位目录关联 `position_industry_codes` 只在已有召回资格后加分。项目名只供本段检索，项目与其他任职不得提供同岗同业的交叉证据。
- `execution_plan.baseline` 冻结有效的岗位、行业、动作短语和技能组。并列标题和并列职责分别处理，自动待拆的职责仅使用有原句依据的独立词。手动停用、明确排除、失效要求不能靠关键词重新加入。C2 以实操、自述、主题三档取同组最高，B2 允许受控活动短语入池。校验 D1 章节、D2 归属与新投影版本，不把任何路内分当作综合分。
- `coverage-6` 参与发布摘要，覆盖同段角色、分阶段任职和行业线索的提取。更新严格映射后，抽查业务文档与 `ES-mappings.json`，确认岗位有有效计划、人才有材料标记。在后端运行 `python -m tools.audit_recommendation_es --windows` 复核全体人岗，对比分路完成、命中、独有、资格通过、单项得分、零分和 200 人窗口名次。待核和缺件可与正式名单重合。正文只在授权回读时按修订、范围、章节、来源字段和字符位置还原。
- 回退须核实原别名指向、兼容代码和对应版本的映射。先暂停写入，分别复原简历别名及成对的岗位、人才别名，核实已撤回和权限变更，再重算失效窗口。已退役的目录和历史向量库不随别名恢复。
- 六路的输入、ES 各路分值与并列规则见[六路排序图](<../../01 架构设计/六路默认排序与截断-候选筛选.svg>)。只核对 ES 的命中数无法判断是否拿到最佳 200 人，还须检查第 200、201 名的排序值与重复请求的稳定性。
- `MILVUS_TALENT_INDEX` 默认 FLAT。HNSW 的 M、构建 ef、查询 ef 初值分别为 16、200、512，IVF_FLAT 的 nlist、nprobe 初值为 4096、64。小样本测试需要缩小簇数。切换参数不会自动更改已有索引。建前保留旧配置与向量备份，先隔离验证重建、加载、查询与回读。生产对外仍只有 `job_vector` 和 `talent_vector`。

### 本地规则与向量

岗位画像可使用 `JOB_PORTRAIT_MODEL_ENABLED=true` 与 `JOB_PORTRAIT_MODEL=local-rules-v1`。此配置只从采纳的岗位字段、原文和现有确定性规则生成条件。无法明确归类的要求需要核对。它只控制岗位画像，简历解析、人才画像等各有自己的开关。进行本地材料核对时分别关闭云解析、画像生成和远程知识审核。

如需在本机运行 D2，在 `backend` 安装 `uv sync --locked --inexact --extra local-vector`，将 `VECTOR_LOCAL_BGE_DIR` 指向包含 `model_quantized.onnx` 和 `tokenizer.json` 的目录。使用 BGE large zh v1.5 的固定 ONNX 量化文件，[编码器](../../../backend/app/core/vector/local_bge.py)启动时校验两份文件的 SHA-256。用 CPU 按最多 512 个词元编码，查询侧加检索指令，取首词元并归一化，输出 1,024 维。文件、维度或依赖不符时本地编码失败，不向云端回退。

启用向量发布和在线召回需要分别设置 `VECTOR_INDEX_ENABLED` 和 `RECOMMENDATION_VECTOR_ENABLED`。Web、发布进程和命令行工具应使用同一配置。切换编码器时，按升级步骤重新发布 ES、对账 `job_vector` 与 `talent_vector`，执行 `python -m tools.audit_vectors` 后重算窗口。模型标识参与向量主键、查询与历史判断的复用校验。仅凭维度相同无法混用两组向量。

### 覆盖统计与材料回读

- 每人最多 400 段、每段最多 360 字。先按任职和项目交替分配每条记录的首段，再按章节补满。重复表述在同记录内只索引一次，`evidence_coverage.<章节>.also_at` 保留其他字段与偏移。缺修订、无正文、脱敏后空、截断的定位放入 `gaps`。
- 仅对已经召回且涉及截断章节的人，每批最多 8 人从已采纳档案补读。核对授权、画像修订、采纳来源、原有片段和缺口字段的全文摘要，最多再取 400 段。补读结果只在内存参与核实，展示时按需重新核对。证据改变、补读失败或仍不完整时不给受影响条目分，失去授权时阻断展示。没有进入索引的文字无法单独触发 D1。
- `coverage_keys` 在人才根文档标出实际有正文的章节、可查询事实、已确认雇主行业、仅供检索的行业线索以及有无向量输入。标识为 `vectors` 只代表材料侧有合格输入，投递完成另以向量发布进度为准。覆盖聚合按人统计。没有覆盖标记的旧文档应修复后再解释覆盖率。 `industry` 仅统计有雇主行业编码的任职。`industry_hint` 覆盖缺编码但有雇主行业原名、公司名线索或本段可检索行业词的任职。两个桶按人可能重合，不能相加。项目与仅有岗位目录关联的记录不计入这两项。
- `verification_bytes` 为序列化投影加传输余量的估计。按同一 PIT 批量回读，每批通常不超过 2 MiB 和 50 人。单个过大的文档或未知大小文档独立读取。查询结果的第 201 名只用于截断诊断。核实读取需要取得相关工作、项目、其他章节和反向材料。
- 截断涉及本岗核实章节时才补读。以 8 人为一组，在同一 SQL 快照内验证归属和来源版本，最多补一页 400 个片段。组中有版本异常时二分定位，最多三层，阻断异常成员。数据库不可用时停止补读，暂停尚需补读的成员，已完整的人仍可核实。补读仅用于当批核实和对应证据展示，保留 ES 上限。
- 发布摘要纳入规则、材料覆盖格式、事实定义、词典和向量空间。旧版补发应在第二轮收敛到零写入。只更换时间戳不得推进 `es_seq`。按人才修补向量时必须覆盖上次连续进度之后的全部变化，并在同代回读后才推进 `vector_seq`。发生跳号时做整批对账。
- 正式与对照索引必须等到已建索引行数、可查行数和目标数相符再比较。[本地回放结果](验收与真实数据评测.md)包括同样本的 FLAT、HNSW 与 IVF_FLAT 对照，不能据此直接配置千万级生产容量。

### 生效范围和依赖

| 参数 | 默认 | 影响 |
|---|---|---|
| `RECOMMENDATION_PARALLEL_JOB_IDS` | `*` | 全部岗位、指定岗位列表或 `-` 暂停。超出范围明确提示 |
| `RECOMMENDATION_CONDITION_QUERIES_ENABLED` | `true` | 控制独立条件请求，关闭后继续执行有依据的基础请求与候选内核实 |
| `RECOMMENDATION_TEMPORARY_VECTORS_ENABLED` | `true` | 只影响临时条件向量。D2 整体还受 `RECOMMENDATION_VECTOR_ENABLED` 控制 |
| `TALENT_FACT_PUBLICATION_ENABLED` | `true` | 暂停新增事实核准与新检索值发布。已发布且仍有效的历史值可查，撤回仍可操作 |
| `RECOMMENDATION_SCORE_ACTORS`、`TALENT_FACT_REVIEW_ACTORS` | 默认服务账号 | 独立配置允许评分和审核的服务身份。使用当前服务器身份，客户端不能指定操作者 |
| `RECOMMENDATION_QUERY_TIMEOUT_MS` | 5000 | ES 多请求和 D2 等待时限。单次 ES 检索模板另设 2000 毫秒上限 |
| `RECOMMENDATION_BATCH_SECONDS`、`RECOMMENDATION_RUN_TTL_SECONDS` | 600、1800 | 批次核实预算与短期缓存有效秒数。刷新重新检索，复用未变化的人岗判断 |

- 推荐服务需要 MySQL、Redis、可用的 ES 业务及回执别名。推荐不依赖决策或重排序模型。D2 启用时还需可用的 Milvus，临时语义句使用 query 模式编码。脱敏内容是否可发送给配置的模型服务要按部署环境确认。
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
