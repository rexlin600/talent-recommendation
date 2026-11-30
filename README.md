# Talent Recommendation

首期聚焦以岗找人。简历独立建档和查询，按需关联人才；人才画像和已确认岗位版本进入匹配、漏斗、窗口及补位。通过[总体技术方案](docs/总体技术方案.md)进入功能设计、架构、DDL、接口与分阶段实施验收。

- [技术架构总图](docs/素材/架构/technical-architecture.svg)包含在线推荐、离线建库、存储分工与运行保障。
- [最终技术选型](docs/技术栈选型.md)包含首期采用清单、组件职责和验收门禁。
- [交互原型](docs/原型/index.html)：覆盖简历管理、人才管理、职位管理、以岗找人、知识库运营和评测中心，可离线打开。
- [业务表 DDL](#业务表-ddl)列出分域建表脚本和执行顺序。

[功能设计导航](docs/总体技术方案.md#61-功能设计导航)按简历、岗位、人才、知识库、推荐、漏斗、评测组织，治理和撤权见[总体方案附录 G](docs/总体技术方案.md#governance)。配图位于`素材`。功能详细设计的配图与逐接口时序均使用 SVG 源文件。总体方案的架构和数据模型图另有配套 draw.io 源文件。

功能图按用途统一样式。流程与数据流使用暖纸色手绘管线，时序图使用浅靛蓝底、生命线和分支框，E‑R 图使用薄荷色底、字段表和乌鸦脚。状态机以圆角节点和带条件的箭头表示状态迁移。算例与漏斗对账使用浅琥珀色底，雷达和区间时间轴保留各自的读图方式。

## 工程结构

| 目录 | 职责 |
| --- | --- |
| [`frontend/`](frontend/) | Vue 3、TypeScript、Vite、Element Plus、Pinia 和 Vue Router。工作台沿用原型的菜单分组，提供六个业务模块路由。ECharts 随前端依赖锁定。 |
| [`backend/`](backend/) | Python 3.12、FastAPI、Pydantic 和 Uvicorn。后端按 Web、RPC 和 Task 三个独立进程组织。 |
| [`backend/compose.yaml`](backend/compose.yaml) | 启动 MySQL、Redis、Elasticsearch、MinIO 和 XXL-JOB，自动读取同目录的 `.env`。XXL-JOB 的建库初始化和模板处理脚本放在 [`backend/scripts/`](backend/scripts/)。 |

后端目录参考 `shebao-zhaopin` 的应用分层。

```text
backend/app/
├── apps/
│   ├── web/          # 前端 HTTP 接口、Web 路由和 OpenAPI 导出
│   ├── rpc/          # 内部服务接口和 RPC 路由
│   └── task/         # XXL-JOB 执行器入口和 jobs/ 任务处理器
├── core/             # 配置、HTTP 装配、中间件和基础组件
├── services/         # 按业务领域组织的服务
├── cli/              # 业务代码使用的外部服务客户端
├── models/           # 数据库实体
├── schemas/          # 公共模型及各应用的请求、响应模型
├── common/           # 公共常量、枚举和工具
└── exception/        # 统一异常处理和错误码
```

工作台提供简历管理、人才管理和职位管理，并保留其他模块入口。中间件连接由独立命令校验。

前端页面沿用[排版契约](frontend/AGENTS.md)，字体层级由共享样式定义，构建时会检查。

## 初始化本地中间件

准备 Docker Engine 和 Docker Compose 2.23.1 或更新版本。Compose 和宿主机后端共用 [`backend/.env.example`](backend/.env.example) 对应的 `backend/.env`。从仓库根目录执行以下命令完成首次初始化。本文的 Docker Compose 命令均在 `backend/` 执行。

```sh
cd backend
test -f .env || (umask 077; cp .env.example .env)
docker compose up -d --build --wait
docker compose run --rm minio-init
```

日常在 `backend/` 运行 `docker compose up -d` 即可。在仓库根目录也可运行 `docker compose -f backend/compose.yaml up -d`。

| 组件 | 默认入口 | 初始化或检查 |
| --- | --- | --- |
| MySQL 8.0 | `127.0.0.1:13306` | 新卷提供空的业务数据库，并通过 `backend/scripts/` 下的 SQL 和脚本初始化独立的 `xxl_job` 库。连通性探测执行 `SELECT 1`。 |
| Elasticsearch 8.17 | `http://127.0.0.1:19200` | 镜像安装 SmartCN，检查命令会执行中文分词。 |
| Kibana 8.17 | `http://127.0.0.1:15601` | 按需启动，在 Dev Tools 查询 Elasticsearch。 |
| Redis 7 | `127.0.0.1:16379` | 检查命令用 `REDIS_URL` 鉴权并执行 `PING`。 |
| MinIO | `http://127.0.0.1:19000`，控制台端口 `19001` | `minio-init` 幂等创建私有 bucket，检查命令用配置的账号执行 `HeadBucket`。 |
| XXL-JOB 3.4.2 | [调度控制台](http://127.0.0.1:18080/) | 默认执行器名为 `talent-recommendation`。检查命令访问控制台并验证带令牌的执行器心跳。 |

从旧版迁移时，先停止旧的 Web、RPC 和 Task 容器，并按 `backend/.env.example` 更新 Task 的 `XXL_JOB_ADVERTISE_URL`。若 `XXL_JOB_EXECUTOR_URL` 仍指向旧的容器映射端口 `19999`，删掉该配置，连通性探测会使用 Task 的宿主机监听端口。

中间件发布端口绑定回环地址。MySQL、Redis、Elasticsearch 和 XXL-JOB 控制台默认为 `admin / 123456`。MinIO 的密码至少 8 位，默认为 `admin / 12345678`。

在「任务管理」里选择「人才推荐连通性检查」，执行一次后在调度日志确认执行成功。该任务的处理器为 `talentRecommendationSmoke`，默认手动触发。业务任务可以注册 Python 处理器，并在调度中心配置 Cron。涉及业务状态的任务仍由各领域定义持久化和幂等规则。

MySQL、Redis、ES 和 MinIO 使用独立的命名卷。`docker compose down` 会保留数据。XXL-JOB 初始化脚本只在新 MySQL 数据卷上运行。建表 SQL 和许可证位于 [`backend/scripts/xxl-job/`](backend/scripts/xxl-job/)。升级已有实例时，先用原 MySQL 管理账号创建或更新 `admin`，授予它业务库和 `xxl_job` 库权限，再更新 `xxl_job.xxl_job_user` 中控制台 `admin` 的密码。保留原数据卷。XXL-JOB Admin 的镜像为 `linux/amd64`，ARM 主机需要支持 AMD64 仿真。XXL-JOB 的 DDL 来源见[上游 3.4.2 SQL](https://github.com/xuxueli/xxl-job/blob/3.4.2/doc/db/tables_xxl_job.sql)，本工程保留表定义并独立初始化本地账号和任务。

### 用 Kibana 查询 Elasticsearch

首次使用时，在 `backend/` 为 Kibana 创建 Elasticsearch 服务账号令牌。已有 `KIBANA_SERVICE_ACCOUNT_TOKEN` 时，可直接启动。

```sh
docker compose up -d --wait elasticsearch
docker compose exec -T elasticsearch sh -ec 'curl -fsS -u "$ELASTICSEARCH_USERNAME:$ELASTICSEARCH_PASSWORD" -X POST http://127.0.0.1:9200/_security/service/elastic/kibana/credential/token'
```

将响应中的 `token.value` 存入 `backend/.env` 的 `KIBANA_SERVICE_ACCOUNT_TOKEN`，然后在 `backend/` 执行 `docker compose up -d --wait kibana`。

打开 [Kibana](http://127.0.0.1:15601/)，用本地 Elasticsearch 账号登录，默认是 `admin / 123456`。在 **Dev Tools → Console** 执行 `GET /_cat/indices?v` 查看索引。

## 使用招聘工作台

简历、人才、职位工作区从演示数据开始，业务记录与附件保存在当前浏览器的 IndexedDB。三个工作区可以单独启动前端使用。启动后端可查看 API 连通状态。

简历支持批量接入、解析任务记录、原件下载、档案修订、版本记录和人工归人。浏览器可从带字段标签的 TXT、Markdown 中提取基础信息，PDF、Office 和图片附件进入待复核，可人工补录。人才支持维护档案、浏览关联简历及按来源汇总画像。职位支持录入 JD、维护招聘要求、确认版本和调整开放状态。

原简历 API、解析 Worker 和调度维护处理器已下线。旧库表与迁移记录保留，浏览器工作区使用独立的数据。

## 连接云端服务

后端读取 `backend/.env`，进程环境变量优先。修改连接配置后重启对应进程即可生效。

| 云端组件 | 配置 |
| --- | --- |
| PolarDB MySQL | 替换 `DATABASE_URL`，使用 `mysql+pymysql://`。连接串中的密码特殊字符需做 URL 编码，TLS 参数按实例配置。目标库需已初始化。 |
| 阿里云 Elasticsearch | 替换 `ELASTICSEARCH_URL` 和认证信息。私有 CA 可配置 `ELASTICSEARCH_CA_CERT`，目标集群需安装 SmartCN。 |
| Tair／Redis | 替换 `REDIS_URL`。启用 TLS 时用 `rediss://`，私有 CA 可配置 `REDIS_CA_CERT`。 |
| OSS | 设置 `OBJECT_STORE_PROVIDER=oss`、地域、现有 bucket 和 `OBJECT_STORE_ACCESS_KEY_*`。按部署方式设置 `OBJECT_STORE_ENDPOINT`、`OBJECT_STORE_USE_CNAME`，使用 STS 时设 `OBJECT_STORE_SECURITY_TOKEN`。 |
| 百炼 | 填写 `DASHSCOPE_API_KEY`。按 Key 对应的地域和业务空间设置 `DASHSCOPE_COMPATIBLE_BASE_URL` 和 `DASHSCOPE_HTTP_BASE_URL`。文本和视觉模型走兼容接口，嵌入和重排走 DashScope 原生接口。模型名和 1024 维配置均在 `backend/.env.example`。 |
| DashVector | 填写集群 `DASHVECTOR_ENDPOINT` 和独立的 `DASHVECTOR_API_KEY`。可选填 `DASHVECTOR_COLLECTION` 核验集合的维度、Cosine 距离和 `SERVING` 状态，留空时只读集合列表。 |
| XXL-JOB | 调度中心需兼容 3.4.2 的注册与回调协议。配置 `XXL_JOB_ADMIN_URL`、`XXL_JOB_APP_NAME`、`XXL_JOB_ACCESS_TOKEN` 和调度中心可回连的 `XXL_JOB_ADVERTISE_URL`。使用 `./backend/start-local.sh task` 启动执行器。监听地址和端口由 `XXL_JOB_LISTEN_HOST` 与 `XXL_JOB_LISTEN_PORT` 指定。 |

填写凭据后，运行以下命令检查百炼和 DashVector。百炼会使用合成样本发出一次文本、视觉、嵌入和重排请求，可能产生少量调用费用。DashVector 探测为只读，不创建集合或迁移数据。

```sh
uv --directory backend run --locked python -m app.core.diagnostics.check_integrations --cloud
```

可以用 `--only` 指定组件单独重试，例如 `--only elasticsearch dashvector`。检查失败会返回非零退出码，输出包含组件和错误类型。

### 创建 DashVector 开发集合

在 DashVector 的目标 Cluster 中打开「Collection 列表」并选择「创建 Collection」。开发集合可命名为 `talent_recommendation_dev_v1`。选择「单向量设置」，维度 `1024`，数据类型 `FLOAT`，距离度量 `Cosine`，与 `text-embedding-v4` 和后端探测配置一致。[控制台创建说明](https://help.aliyun.com/zh/document_detail/2568085.html)

在高级设置的「定义 Schema」预先声明 `scopeKey`、`generationKey`、`chunkType`、`talentId`、`resumeVersionId` 和 `sourceManifestDigest` 为 `STRING`。后续按适配契约声明可检索状态等过滤字段。DashVector 的 Schema Free 允许随文档写入额外标量字段，无需配置动态 Schema。经常用于过滤的字段应预定义类型。[Schema Free 说明](https://help.aliyun.com/zh/document_detail/2510228.html)

首期由 Elasticsearch 提供词法召回，DashVector 提供稠密语义召回。如果验证稠密和稀疏混合检索，可以另建实验集合。在「多向量设置」中为稠密字段选择 `FLOAT`、`1024`、`Cosine`，再新增以 `DotProduct` 度量的稀疏字段。向量定义在建集合时确定。现有集合的探测按单向量响应结构校验维度和度量，接入实验集合时需要相应的适配和验证。[DashVector 创建 API](https://help.aliyun.com/zh/document_detail/2510281.html)

集合进入 `SERVING` 后，在 `backend/.env` 设置 `DASHVECTOR_COLLECTION=talent_recommendation_dev_v1`，再运行只读检查。

```sh
uv --directory backend run --locked python -m app.core.diagnostics.check_integrations --only dashvector
```

## 本地启动

准备 Python 3.12 和 uv，以及 Node.js 24 或更新版本和 `pnpm@12.5.1`。

**后端**

中间件启动后，从仓库根目录用 [`backend/start-local.sh`](backend/start-local.sh) 按需启动 Web、RPC 和 Task。脚本通过 uv 同步锁定依赖。不带参数时显示交互菜单，也可传入进程名直接启动。每个进程可使用一个终端。

| 进程 | 宿主机启动命令 | 默认健康检查 |
| --- | --- | --- |
| Web | `./backend/start-local.sh web` | `GET http://127.0.0.1:8000/v1/health` |
| RPC | `./backend/start-local.sh rpc` | `GET http://127.0.0.1:8001/rpc/v1/health` |
| Task | `./backend/start-local.sh task` | `POST http://127.0.0.1:9999/beat`，使用 `XXL-JOB-ACCESS-TOKEN` 请求头 |

Web 和 RPC 默认热重载 `backend/app/`。如果 `8000` 已被占用，可用 `WEB_PORT=8002 ./backend/start-local.sh web` 更改 Web 端口。

默认在 Docker Desktop 上，XXL-JOB 调度容器通过 `http://host.docker.internal:9999` 回调 Task。使用原生 Linux Docker Engine 时，将 `XXL_JOB_LISTEN_HOST` 设为宿主机的 Docker 网桥 IP，并将 `XXL_JOB_EXECUTOR_URL` 设为使用该 IP 的执行器 URL，供宿主机探测使用。

启动 Task 后，从仓库根目录验证中间件和执行器。

```sh
uv --directory backend run --locked python -m app.core.diagnostics.check_integrations
```

**前端**

从仓库根目录执行 [`frontend/start-local.sh`](frontend/start-local.sh)。脚本按锁文件安装依赖并启动 Vite，可传入 `--port` 等 Vite 参数。需要调整 API 代理时，可复制前端环境示例后编辑 `frontend/.env`。

```sh
test -f frontend/.env || (umask 077; cp frontend/.env.example frontend/.env)
./frontend/start-local.sh
```

- [工作台](http://127.0.0.1:5173/)默认进入简历管理。
- [Swagger UI](http://127.0.0.1:8000/docs)和 [OpenAPI JSON](http://127.0.0.1:8000/openapi.json)由 FastAPI 提供。
- [健康检查](http://127.0.0.1:8000/v1/health)返回统一响应，`status` 为 `ok` 表示 API 进程可访问。Vite 将 `/v1` 原样转发到后端。后端地址变化时，可参考 [`frontend/.env.example`](frontend/.env.example)设置 `API_PROXY_TARGET`。

## 接口与迁移

- 后端按应用入口和业务职责分层。Web 路由在 `app/apps/web/api/`，任务处理器在 `app/apps/task/jobs/`，内部 RPC 路由在 `app/apps/rpc/api/`。业务逻辑按领域放在 `app/services/`，由对应的 Web 路由、RPC 接口或任务处理器调用。
- 公共常量、枚举和工具分别放在 `app/common/constants/`、`app/common/enums/`、`app/common/util/`。模块按职责分别使用 `<purpose>_constants.py`、`<purpose>_enums.py`、`<purpose>_util.py` 命名。数据库实体放在 `app/models/`。
- `app/core/config.py` 从环境变量和 `backend/.env` 读取配置。数据库引擎、Redis、搜索引擎、存储驱动和任务执行器按职责放在 `app/core/` 下各自的包中。百炼、DashVector 和对象存储操作封装在 `app/cli/` 的 `<service>_cli.py` 中。
- `app/schemas/common/request.py` 存放公共请求和分页参数，`app/schemas/common/response.py` 存放统一响应、错误详情和分页返回模型。`app/schemas/health/response.py` 存放健康检查响应，供 Web 和 RPC 共用。
- Web `/v1` 和 RPC `/rpc/v1` 的 JSON 响应固定包含 `status`、`msg`、`data`、`errorCode`、`errorMsg`、`requestId`。成功时 `status` 为 `ok`，`errorCode` 和 `errorMsg` 为 `null`。失败时 `status` 为 `error`，`errorCode` 为八位整数。响应头 `X-Request-ID` 与响应体的 `requestId` 一致。
- `app/exception/` 统一登记异常处理函数和错误码。每个错误码枚举项包含整数编码、公开说明和默认 HTTP 状态。编码前两位是业务段，后六位是段内序号，从 `000001` 开始。已划分的业务段为 `10` 通用、`20` 简历、`21` 人才、`22` 岗位、`23` 知识库、`24` 推荐和 `25` 评测。
- 分页接口通过查询参数或 JSON 请求体接收 `pageNo` 和 `pageSize`。页号从 1 开始，默认每页 20 条，每页最多 100 条。分页在 `data` 中返回 `list`、`total`、`pageNo` 和 `pageSize`。

当后端路由或 Schema 更新时，在 `frontend/` 运行 `pnpm api:generate`。该命令通过 `app.apps.web.api.export_openapi` 从 FastAPI 应用导出 OpenAPI 并更新 `src/api/schema.d.ts`，运行时无需启动 API 服务。`pnpm api:check` 校验生成的类型是否同步，`pnpm build` 执行类型检查和生产构建。部署静态产物时需要在同源转发 `/v1`，并将前端路由回退到 `index.html`。

### 业务表 DDL

当前基线适用于 MySQL 8.0 和 PolarDB MySQL 8.0。创建空业务库后，在 `backend/` 配置 `DATABASE_URL` 并执行 `uv run --locked alembic upgrade head`，即可一次建齐业务表。基线取自下列 DDL，手工建库时可按编号依次执行这些脚本。[Alembic 基线](backend/app/core/database/alembic/versions/20261130_schema_baseline.py) · [基线 DDL](backend/app/core/database/alembic/versions/20261130_schema_baseline.sql)

1. [`1. schema_resume.sql`](docs/schema/1.%20schema_resume.sql) 定义简历渠道和平台编码，建立简历文档、解析任务、快照和简历明细。
2. [`2. schema_talent.sql`](docs/schema/2.%20schema_talent.sql) 建立人才、简历归属、身份线索、疑似匹配和画像。
3. [`3. schema_job.sql`](docs/schema/3.%20schema_job.sql) 建立岗位、来源版本、解析任务、解析结果、岗位画像和结构化要求。
4. [`4. schema_recommend.sql`](docs/schema/4.%20schema_recommend.sql) 保存岗位与人才的版本化匹配结果、首次推荐时间和人工匹配评价。
5. [`5. schema_kb.sql`](docs/schema/5.%20schema_kb.sql) 建立技能、语言、职位、行业、职能、院校专业六张词典表，以及企业、院校、证书。

#### 简历文档与人才归属

一条 `resume` 对应某个来源的一版单人文档，建档时保存文件引用或冻结的结构化原文。多人文件先拆成单人输入，来源键包含稳定的条目标识，`credentials` 保留原件 ID 和页码或行号以供追溯。

| 情形 | 数据写入 |
| --- | --- |
| 同一来源条目重复推送或上传请求重试 | 用 `channel_code + source_key + sha256` 命中同一条文档。上传重试复用批次和条目标识，已逻辑删除的文档保留删除状态。 |
| 同一平台条目更新内容，或另一渠道提供了相同文件 | 创建独立文档，分别保留输入和来源。文件摘要取自原始字节，结构化记录按约定统一序列化后计算摘要。 |
| 更换解析器、解析失败重试或人工修订 | 重新解析在同一 `resume_id` 下追加任务，解析快照通过任务追溯到文档。人工修订更新文档明细，保留原始输入。 |
| 多份文档属于同一人 | 通过 `talent_resume` 关联同一个人才，每份文档最多有一个当前归属。人才从已归属的文档中选定主简历，疑似匹配进入复核。 |

如需迁移旧库，应按旧来源拆出各份文档并重连任务、明细和人才归属。无法确定来源的人工明细留待复核。

#### 岗位接入、解析与画像

外部 ATS 推送岗位或按外部职位 ID 拉取 JD 时，按 `tenant_id + source_system + source_job_key` 定位岗位。连接标识包含来源账号，同一职位的各次修订使用同一个 `job.id`。手工录入和上传使用本地稳定键。多岗位文件按招聘需求拆成独立岗位，并记录原件和条目位置。

1. **接入原文**。每版 JD 在 `job_source` 保存文本、可重读的文件 ID 或结构化 JSON。同一岗位下，来源版本和摘要都相同则返回已有回执，同版异内容则报冲突。有单调序号时按序号判断新旧。缺少可靠顺序的外部更新留待确认，防止迟到的推送覆盖当前输入。
2. **解析与复核**。首次受理在同一事务中写入来源和首个 `job_parse_task`。重试按来源追加尝试。工作节点校验租约后，将解析结果、原文定位、字段置信度和质量结论写入 `job_parse_snapshot`。质量阻断时修正输入或重新解析，待复核项由负责人处理。
3. **生成与确认画像**。按岗位分配 `job_profile.profile_version`，把职责、工作场景、学历、经验和薪资写入草稿。概念或证书要求及其依据写入该版本的 `job_requirement`。发布事务锁定岗位，核对当前来源、画像基版及复核结论，确认草稿并切换 `job.current_profile_version`。后续修订另建草稿，已确认版本及要求保留供历史匹配追溯。
4. **用于推荐**。招聘中且画像有效的岗位才进入匹配。`talent_job_match.job_version` 保存本次采用的已确认岗位画像版本，`profile_version` 保存对应的人才画像版本。`job.version` 用于岗位更新的并发控制。

#### 推荐质量反馈

每条 `talent_job_match` 对应一组确定的岗位、人才画像及模型版本。结果首次正式提供给使用方时记录 `first_recommended_at`。复核人按当时的岗位要求和人才资料给出“匹配”“不匹配”或“信息不足”，可附上判断依据。每条结果保留最近一次评价，重复提供或更正评价均按同一条结果统计。候选人的联系、面试、Offer 和入职由外部招聘系统管理。

按首次推荐时间选取已提供的结果，可进一步按岗位和模型版本分组。**已评推荐匹配率** = 匹配数 ÷（匹配数 + 不匹配数）。同时展示**可判定评价覆盖率** =（匹配数 + 不匹配数）÷ 已提供结果数，并单列信息不足和未评价数量。分母为零时显示“暂无数据”。查看、采纳和忽略只表示使用方对推荐列表的操作。

#### 公共数据与知识库

| 数据 | 维护方式 |
| --- | --- |
| 渠道、来源平台 | 简历 DDL 定义稳定数值和允许的组合，应用枚举按相同数值展示名称。具名渠道与平台同码，自动化渠道按所属平台填写，例如 402（58同城自动化）对应 203（58同城）。平台未知时留空。新增编码时同步更新 DDL 和枚举。 |
| 解析状态、岗位招聘状态、匹配评价、接入方式、日期精度、学历层次、熟练度、计薪周期 | 应用定义稳定枚举，DDL 注明取值。跨流程共用的学历层次、熟练度等复用同一套代码定义。 |
| 技能、语言、职位、行业、职能、院校专业 | 词典表依次为 `kb_skill`、`kb_language`、`kb_position`、`kb_industry`、`kb_function`、`kb_major`。工具、方法和经验归入技能。别名以字符串数组存于 `aliases`，同表层级用 `parent_code`，目录词条用 `standard_code` 归一到同表标准词条。职位的关联行业以 `kb_position.industry_json` 保存 `kb_industry.concept_code` 数组。 |
| 公司、院校、证书 | 知识库在 `kb_company`、`kb_school`、`kb_certificate` 维护标准实体和 `aliases` 中的别名。简历、人才和职位保留采集到的名称，确认匹配后填写主数据 ID。985、211、双一流从院校主表读取，个人取得证书的日期和到期日保存在简历证书明细。 |

标准职位使用 `ZW` 加六位数字流水号，标准行业使用 `HY` 加六位数字流水号。编码分配后固定。职位、行业只归属一个招聘渠道时填写 `source`，多渠道或未知时留空。渠道编号 `10` 对应 BOSS 直聘，`11` 对应 58 同城。职能和院校专业编码为 8 位，每位可用 `0–9` 或 `A–Z`。

职位一级为职位族，二级为具体职位。每个职位的 `industry_json` 至少包含一个启用的行业编码，表示该职位可适用的行业。一级职位族的行业集合取二级职位的并集。雇主实际所属行业仍按主营业务单独匹配。已确认同义的职位名和别名归到同一个职位编码。行业筛选可选择一级及其直接二级。[职位种子](docs/种子数据/04-职位_kb_position.sql) · [行业种子](docs/种子数据/05-行业_kb_industry.sql)

表结构就绪后，可导入所需的初始化种子。行业先于职位导入，院校先于院校专业导入。种子脚本默认选择 `talent_recommendation` 库。[种子数据](docs/种子数据/)

`kb_language.concept_code` 由连字符分隔成最多三段，每段仅允许 ASCII 小写字母和数字。标准语种保留 `lang-<ISO 639 小写码>`（如 `lang-zh`、`lang-en`、`lang-yue`）。其余编码的末段仅允许数字，优先用区划码（如广州话 `lang-zh-440100`），无单一区划时使用 `0`。语言层级由 `parent_code` 指定。

公司归一优先查本地公司和别名。接入企业查询 MCP 后，可按需核验企业登记信息，确认后关联本地 `kb_company.id`。同名且无法消歧时保留原始名称，公司 ID 留空。

业务连接使用 UTC+08:00。业务表统一使用 `id` 主键，保存 `created_by`、`created_at`、`updated_by`、`updated_at` 和 `is_deleted`。创建人和更新人默认均为 `9527`。`is_deleted=0` 表示未删除，逻辑删除时写入本行 `id`。人才画像的 `talent_id` 保持唯一，供已有业务引用。

已有业务库须先比对实际表结构与当前基线。确认完整一致后，可在 `backend/` 运行 `uv run --locked alembic stamp --purge 20261130_schema_baseline`，只重置 Alembic 版本记录。旧结构需先完成数据和表结构转换。Compose 初始化的 XXL-JOB 使用独立库。
