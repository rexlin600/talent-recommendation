# Talent Recommendation

首期聚焦以岗找人。简历按独立文档接入、查询和复核，多份简历可归属同一人才。已确认的职位画像与可用的人才画像进入匹配、漏斗、推荐窗口和补位流程。

## 架构与功能设计

| 模块 | 架构设计图 | 功能设计与实施计划 |
| --- | --- | --- |
| 简历管理 | [简历管理域架构](<docs/01 架构设计/简历管理域架构.svg>) | [简历管理](<docs/02 功能设计/简历管理/README.md>) |
| 岗位管理 | [岗位管理域架构](<docs/01 架构设计/职位管理域架构.svg>) · [岗位 ER 图](<docs/ER图/职位ER图.svg>) | [岗位管理](<docs/02 功能设计/职位管理/README.md>) |
| 人才管理 | [人才管理域架构](<docs/01 架构设计/人才管理域架构.svg>) | [人才构建](<docs/02 功能设计/人才构建/README.md>) · [人才画像](<docs/02 功能设计/人才画像/README.md>) |
| 人才推荐管理 | [人才推荐管理域架构](<docs/01 架构设计/人才推荐管理域架构.svg>) | — |

简历解析和确认已支持对提取字段做知识库查找。简历归属后从确认资料建立规则画像，按经历补充带证据的模型信号。推荐窗口结合 MySQL 资格基础池与按需开启的增强召回。跨域数据流、版本与撤权规则见[招聘工作台跨域架构](<docs/01 架构设计/招聘工作台跨域架构.svg>)。现行业务表定义见[业务表 DDL](#业务表-ddl)。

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

工作台提供简历管理、人才管理和岗位管理，并保留其他模块入口。中间件连接由独立命令校验。

前端页面沿用[排版契约](frontend/AGENTS.md)，字体层级由共享样式定义，构建时会检查。

## 初始化本地中间件

准备 Docker Engine 和 Docker Compose 2.23.1 或更新版本。Compose 和宿主机后端共用 [`backend/.env.example`](backend/.env.example) 对应的 `backend/.env`。从仓库根目录执行以下命令完成首次初始化。本文的 Docker Compose 命令均在 `backend/` 执行。

```sh
cd backend
test -f .env || (umask 077; cp .env.example .env)
docker compose up -d --build --wait
docker compose run --rm minio-init
```

日常启动和应用 Compose 配置变更时，在 `backend/` 运行 `docker compose up -d --wait`。也可在仓库根目录运行 `docker compose -f backend/compose.yaml up -d --wait`。常驻容器配置了 `unless-stopped`，会在异常退出或 Docker Engine 重启后自动恢复。Docker Desktop 用户可启用登录时启动 Docker Desktop。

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

在「任务管理」里选择「【手动】检查执行器连通性」，执行一次后在调度日志确认执行成功。该任务的处理器为 `talentRecommendationSmoke`，默认手动触发。业务任务可以注册 Python 处理器，并在调度中心配置 Cron。涉及业务状态的任务仍由各领域定义持久化和幂等规则。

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

简历工作区通过 Web API 批量接入，查询解析进度，修订和确认当前档案，归属到人才，并异步导出确认档案 XLSX 或原件 ZIP。MySQL 保存来源、解析尝试和快照、当前简历明细及归属。系统表按业务域保存导出清单和操作记录，MinIO 或 OSS 保存原件及导出产物。人才工作区从 MySQL 读取真实档案、画像和关联简历；“本地示例”入口与职位演示使用浏览器 IndexedDB。

启用简历管理时，在 `backend/.env` 配置对象存储和 `RESUME_DATA_KEY`。Web 与 Task 使用同一把长期密钥。可在 `backend/` 执行 `uv run --locked python -c 'from cryptography.fernet import Fernet; print(Fernet.generate_key().decode())'` 生成密钥，并保存在本地配置中。文本、HTML、MHT/MHTML 与 XML 的正文由本地提取。图片、PDF 和其他文档的正文提取需要 `RESUME_PARSER_CLOUD_ENABLED=true` 及百炼配置。

启动服务前，确认 `DATABASE_URL` 指向已就绪的业务库。表结构由部署人员手工执行 SQL 维护。已有库仍使用原来的 `RESUME_DATA_KEY`。涉及旧简历数据时，按对应步骤进行备份、迁移和核对。[迁移与运维步骤](<docs/02 功能设计/简历管理/design/03-并发与故障恢复.md#从旧简历表迁移>)

启动 Web 和 Task 后，执行 `uv --directory backend run --locked python -m app.apps.task.install_resume_jobs`。命令会补齐简历、岗位和人才任务，并同步所选执行器的任务名称。新建的岗位解析、解析超时回收和岗位画像构建任务默认启用。百炼临时文件清理通过「执行一次」按需运行，其余新任务默认暂停。重复安装沿用已有任务的调度配置和启停状态。人才画像定时生成需在 XXL-JOB Admin 启用「【人才】生成人才画像」。

## 连接云端服务

后端读取 `backend/.env`，进程环境变量优先。修改连接配置后重启对应进程即可生效。

| 云端组件 | 配置 |
| --- | --- |
| PolarDB MySQL | 替换 `DATABASE_URL`，使用 `mysql+pymysql://`。连接串中的密码特殊字符需做 URL 编码，TLS 参数按实例配置。目标库需已初始化。 |
| 阿里云 Elasticsearch | 替换 `ELASTICSEARCH_URL` 和认证信息。私有 CA 可配置 `ELASTICSEARCH_CA_CERT`，目标集群需安装 SmartCN。 |
| Tair／Redis | 替换 `REDIS_URL`。启用 TLS 时用 `rediss://`，私有 CA 可配置 `REDIS_CA_CERT`。 |
| OSS | 设置 `OBJECT_STORE_PROVIDER=oss`、地域、现有 bucket 和 `OBJECT_STORE_ACCESS_KEY_*`。按部署方式设置 `OBJECT_STORE_ENDPOINT`、`OBJECT_STORE_USE_CNAME`，使用 STS 时设 `OBJECT_STORE_SECURITY_TOKEN`。 |
| 百炼 | 填写 `DASHSCOPE_API_KEY`，按 Key 对应的地域和业务空间设置 `DASHSCOPE_COMPATIBLE_BASE_URL` 和 `DASHSCOPE_HTTP_BASE_URL`。`DASHSCOPE_TIMEOUT_SECONDS` 为单次请求超时。通用连通性探测和简历云解析配置集中在 [`backend/.env.example`](backend/.env.example) 的百炼段。 |
| DashVector | 填写集群 `DASHVECTOR_ENDPOINT` 和独立的 `DASHVECTOR_API_KEY`。可选填 `DASHVECTOR_COLLECTION` 核验集合的维度、Cosine 距离和 `SERVING` 状态，留空时只读集合列表。 |
| XXL-JOB | 调度中心需兼容 3.4.2 的注册与回调协议。配置 `XXL_JOB_ADMIN_URL`、`XXL_JOB_APP_NAME`、`XXL_JOB_ACCESS_TOKEN` 和调度中心可回连的 `XXL_JOB_ADVERTISE_URL`。使用 `./backend/start-local.sh task` 启动执行器。监听地址和端口由 `XXL_JOB_LISTEN_HOST` 与 `XXL_JOB_LISTEN_PORT` 指定。 |

简历云解析通过 `RESUME_PARSER_CLOUD_ENABLED` 启用。`RESUME_VISION_*`、`RESUME_DOCUMENT_*` 和 `RESUME_MAPPING_*` 分别配置图片转写、Files 文档转写和结构化字段抽取的模型及输出上限，字段抽取还可配置采样温度和思考模式。三个阶段复用百炼 Key 和兼容接口，单次请求超时可用 `RESUME_CLOUD_TIMEOUT_SECONDS` 指定，未设置时取 120 秒与 `DASHSCOPE_TIMEOUT_SECONDS` 中的较大值。请求仍受解析任务的剩余租约限制。更新这些配置后重启 Task 执行器。

百炼请求超时或服务繁忙时，简历回到「待解析」，详情会显示自动重试提示。重试间隔从 30 秒逐步延长至 5 分钟。已保存的简历正文会在重试时复用。

排查超时时，在 Task 进程日志中搜索 `Bailian resume request`，可用 `task_id` 串联同一解析尝试的图片转写、文档上传、状态查询、文档转写和字段抽取。日志记录有效请求超时、发起时剩余租约、连接、TLS、发送、等待响应头及读取响应体的耗时。客户端超时、租约到期和百炼返回的 HTTP 408 分别标为 `client_timeout`、`lease_timeout` 和 `provider_timeout`。百炼返回请求 ID 或处理耗时才会填入对应字段。耗时字段为 `-` 表示该阶段没有可用观测，例如连接被复用。日志只写诊断元数据。

排查字段校验时，用同一个 `task_id` 搜索 `Resume mapping validation`。日志区分响应截断、结构不合法、联系方式无效、不支持的字段及证据不足。模型输出中的无效联系方式和不适用字段会被跳过，有原文证据的其他字段可进入待复核。

填写凭据后，运行以下命令检查百炼和 DashVector。百炼会使用合成样本发出一次文本、视觉、嵌入和重排请求，可能产生少量调用费用。DashVector 探测为只读，不创建集合或迁移数据。

```sh
uv --directory backend run --locked python -m app.core.diagnostics.check_integrations --cloud
```

可以用 `--only` 指定组件单独重试，例如 `--only elasticsearch dashvector`。检查失败会返回非零退出码，输出包含组件和错误类型。

### 创建 DashVector 开发集合

在 DashVector 的目标 Cluster 中打开「Collection 列表」并选择「创建 Collection」。开发集合可命名为 `talent_recommendation_dev_v1`。选择「单向量设置」，维度 `1024`，数据类型 `FLOAT`，距离度量 `Cosine`，与 `text-embedding-v4` 和后端探测配置一致。[控制台创建说明](https://help.aliyun.com/zh/document_detail/2568085.html)

在高级设置的「定义 Schema」预先声明 `scopeKey`、`generationKey`、`chunkType`、`talentId`、`resumeId`、`resumeRevision` 和 `sourceManifestDigest` 为 `STRING`。后续按适配契约声明可检索状态等过滤字段。DashVector 的 Schema Free 允许随文档写入额外标量字段，无需配置动态 Schema。经常用于过滤的字段应预定义类型。[Schema Free 说明](https://help.aliyun.com/zh/document_detail/2510228.html)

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
| Web | `./backend/start-local.sh web` | `GET http://127.0.0.1:8000/v1/health` 检查进程存活，`GET http://127.0.0.1:8000/v1/ready` 检查 MySQL 连通性 |
| RPC | `./backend/start-local.sh rpc` | `GET http://127.0.0.1:8001/rpc/v1/health` |
| Task | `./backend/start-local.sh task` | `POST http://127.0.0.1:9999/beat`，使用 `XXL-JOB-ACCESS-TOKEN` 请求头 |

Web 和 RPC 默认热重载 `backend/app/`。如果 `8000` 已被占用，可用 `WEB_PORT=8002 ./backend/start-local.sh web` 更改 Web 端口。

本地工作台返回 503 时，先检查 `/v1/ready`。若本地 MySQL 未就绪，启动 Docker Engine，在 `backend/` 运行 `docker compose up -d --wait mysql`，然后重新检查 `/v1/ready` 和受影响的业务接口。此命令复用已有 MySQL 数据卷。`/v1/ready` 通过 Web 使用的数据库连接执行 `SELECT 1`。

macOS 上可在仓库根目录运行 `./backend/scripts/local-docker-recovery.sh install` 启用当前用户的故障恢复，也可在命令后指定 Web 端口。它每分钟检查一次，仅在发现 Docker Desktop 引擎与虚拟机进程均已退出、托盘进程仍留在后台，且 Web 存活而数据库未就绪时重新打开 Docker Desktop。恢复动作记录在 macOS 系统日志，标记为 `com.talent-recommendation.local-docker-recovery`。使用相同脚本的 `uninstall` 命令卸载。

默认在 Docker Desktop 上，XXL-JOB 调度容器通过 `http://host.docker.internal:9999` 回调 Task。使用原生 Linux Docker Engine 时，将 `XXL_JOB_LISTEN_HOST` 设为宿主机的 Docker 网桥 IP，并将 `XXL_JOB_EXECUTOR_URL` 设为使用该 IP 的执行器 URL，供宿主机探测使用。

在 XXL-JOB Admin 的调度日志中可查看每次任务的执行步骤和结果。Task 默认将执行详情保存在 `backend/.runtime/xxl-job/tasks`，保留 14 天，重启后仍可查看。设置 `XXL_JOB_LOG_DIR` 可指定日志根目录。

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
- Vite 将 `/v1` 原样转发到后端，可以通过前端地址访问 [Web 就绪检查](http://127.0.0.1:5173/v1/ready)。后端地址变化时，可参考 [`frontend/.env.example`](frontend/.env.example)设置 `API_PROXY_TARGET`。

## 接口与表结构

- 后端按应用入口和业务职责分层。Web 路由在 `app/apps/web/api/`，任务处理器在 `app/apps/task/jobs/`，内部 RPC 路由在 `app/apps/rpc/api/`。业务逻辑按领域放在 `app/services/`，由对应的 Web 路由、RPC 接口或任务处理器调用。
- 公共常量、枚举和工具分别放在 `app/common/constants/`、`app/common/enums/`、`app/common/util/`。模块按职责分别使用 `<purpose>_constants.py`、`<purpose>_enums.py`、`<purpose>_util.py` 命名。服务层组织业务流程和事务，查询投影由 DAO 维护。
- 数据库实体放在 `app/models/<领域>/`，每张表一个文件。实体文件声明字段、类型、默认值、键和索引，共用的审计字段与列定义放在 `app/models/table_columns.py`。
- `app/core/config.py` 从环境变量和 `backend/.env` 读取配置。数据库引擎、Redis、搜索引擎、存储驱动和任务执行器按职责放在 `app/core/` 下各自的包中。百炼、DashVector 和对象存储操作封装在 `app/cli/` 的 `<service>_cli.py` 中。
- `app/schemas/common/request.py` 存放公共请求和分页参数，`app/schemas/common/response.py` 存放统一响应、错误详情和分页返回模型。`app/schemas/health/response.py` 存放健康检查响应，供 Web 和 RPC 共用。
- Web `/v1` 和 RPC `/rpc/v1` 的 JSON 响应固定包含 `status`、`msg`、`data`、`errorCode`、`errorMsg`、`requestId`。成功时 `status` 为 `ok`，`errorCode` 和 `errorMsg` 为 `null`。失败时 `status` 为 `error`，`errorCode` 为八位整数。响应头 `X-Request-ID` 与响应体的 `requestId` 一致。
- `app/exception/` 统一登记异常处理函数和错误码。每个错误码枚举项包含整数编码、公开说明和默认 HTTP 状态。编码前两位是业务段，后六位是段内序号，从 `000001` 开始。已划分的业务段为 `10` 通用、`20` 简历、`21` 人才、`22` 岗位、`23` 知识库、`24` 推荐和 `25` 评测。
- 分页接口通过查询参数或 JSON 请求体接收 `pageNo` 和 `pageSize`。页号从 1 开始，默认每页 20 条，每页最多 100 条。分页在 `data` 中返回 `list`、`total`、`pageNo` 和 `pageSize`。

当后端路由或 Schema 更新时，在 `frontend/` 运行 `pnpm api:generate`。该命令通过 `app.apps.web.api.export_openapi` 从 FastAPI 应用导出 OpenAPI 并更新 `src/api/schema.d.ts`，运行时无需启动 API 服务。`pnpm api:check` 校验生成的类型是否同步，`pnpm build` 执行类型检查和生产构建。部署静态产物时需要在同源转发 `/v1`，并将前端路由回退到 `index.html`。

### 业务表 DDL

业务表适用于 MySQL 8.0 和 PolarDB MySQL 8.0。新库按以下顺序执行六份建表 SQL。部署前核对目标业务库的表、列、索引和键。Compose 初始化的 XXL-JOB 使用独立库。

1. [`1. schema_resume.sql`](docs/schema/1.%20schema_resume.sql) 定义简历渠道和平台编码，建立简历文档、独立档案流程状态和简历明细。
2. [`2. schema_talent.sql`](docs/schema/2.%20schema_talent.sql) 建立人才、简历归属、身份线索、疑似匹配和当前画像。
3. [`3. schema_job.sql`](docs/schema/3.%20schema_job.sql) 建立岗位主表、当前档案和独立岗位画像。
4. [`4. schema_recommend.sql`](docs/schema/4.%20schema_recommend.sql) 保存岗位与人才的匹配结果、首次推荐时间和人工匹配评价。
5. [`5. schema_kb.sql`](docs/schema/5.%20schema_kb.sql) 建立知识库词条、映射出现项和审核记录。
6. [`6. common.sql`](docs/schema/6.%20common.sql) 建立共用的解析批次与快照、导出任务及操作日志。

状态取值和工作台文案见[业务表字段与页面状态](docs/schema/README.md)，数据归属与验证要求见[档案与解析存储边界](docs/schema/档案与解析存储边界.md)。

### 人才与岗位画像统一条件切换

在与源库隔离的副本先跑审计和迁移演练。`--audit` 读取旧条件，列出需要确认保留原门槛还是转人工复核的记录。`--approved-review-only` 接收已审核的记录键 JSON 数组。涉及本科等明确门槛的复合条件须核对剩余硬门槛是否仍生效。

此命令适用于已使用 `job_portrait`、四张旧岗位条件表和 `talent_portrait` 的存量库。仍使用 `job_profile`、`job_portrait_build` 或 `talent_profile` 的库需先完成档案结构对齐。新库直接使用上面的六份 DDL。

```sh
uv --directory backend run --locked python -m app.cli.cutover_portrait_facets --audit
uv --directory backend run --locked python -m app.cli.cutover_portrait_facets --apply
```

正式切换在同一维护窗内冻结写入口、停派发并排空旧任务。备份源库、旧应用与索引配置后，将 `DATABASE_URL` 指向待迁移库。启用搜索时，将 `RECOMMENDATION_ES_INDEX` 和已启用向量通道的 `DASHVECTOR_COLLECTION` 指向新目标，加 `--refresh-search` 回填并核对代次。确认旧条件、画像、证据与搜索投影一致后统一开放新 Web、任务和前端。旧四表保留作归档。切换命令可在相同输入上重跑。开放写入后的回退须保留并校验新版增量。

[统一语言重构方案](<docs/01 架构设计/人才画像×岗位画像统一语言重构方案.md>)

#### 简历文档与人才归属

一条 `resume` 对应某个来源的一版单人文档，建档时保存文件引用或冻结的结构化原文。多人文件先拆成单人输入，来源键包含稳定的条目标识，`credentials` 保留原件 ID 和页码或行号以供追溯。

简历工作台支持上传文件和粘贴文字。粘贴文字按提交内容保存为原件。已提取的正文先保存为解析证据，再尝试结构化。结构化失败时仍可在简历详情查看提取原文。

| 情形 | 数据写入 |
| --- | --- |
| 同一来源条目重复推送或上传请求重试 | 用 `channel_code + source_key + sha256` 命中同一条文档。上传重试复用批次和条目标识，批次历史由已接入文档汇总，逐项接入错误由上传回执展示。 |
| 同一平台条目更新内容，或另一渠道提供了相同文件 | 创建独立文档，分别保留输入和来源。文件摘要取自原始字节，结构化记录按约定统一序列化后计算摘要。 |
| 更换解析器、解析失败重试或人工修订 | 重新解析在同一 `resume_id` 下追加任务，解析快照通过任务追溯到文档。人工修订更新当前明细并记录操作，保留原始输入。 |
| 多份文档属于同一人 | 通过 `talent_resume` 关联同一个人才，每份文档最多有一个当前归属。人才从已归属的文档中选定主简历，疑似匹配进入复核。 |

如需迁移旧库，应按旧来源拆出各份文档并重连任务、明细和人才归属。无法确定来源的人工明细留待复核。

#### 岗位接入、解析与画像

岗位工作台通过 `/v1/jobs` 提供文件上传、文本粘贴、岗位详情、原文、字段证据和处理日志。岗位列表及详情展示招聘状态，详情右栏展示岗位画像和校准记录。[岗位管理数据设计](<docs/02 功能设计/职位管理/README.md>)

1. **接入原文**。按 `tenant_id + source_system + source_job_key` 定位岗位。当前来源、原文和文件引用保存在 `job`。每份输入的解析尝试另有快照，外部接入按来源标识、序号和摘要去重。
2. **解析与记录**。受理时登记解析批次 `job_parse_task` 和单份快照 `job_parse_snapshot`，重试新增快照。先持久化提取正文，再保存解析输出、字段证据和执行结果。结构化失败时仍可以查看原文。
3. **更新当前档案**。成功解析当前输入后，用通过校验的结果写入业务章节。人工保存直接更新当前档案，确认时校验来源、快照质量和有效期。岗位画像按已确认的当前档案独立推理。
4. **用于推荐**。招聘中且档案及画像有效的岗位才进入匹配。推荐窗口在读取或补位前复验当前岗位事实和画像是否仍有效。

#### 推荐窗口与索引

生成窗口时逐项核对已发布画像的条件。标注相同 `experience_group` 的要求在同一段任职或项目中取证。证照有效性和本人实践独立评估，资料不足项留待核验。已核实的优先项与候选人明确意向参与排序。

`POST /v1/recommendations/jobs/{job_id}/windows` 创建窗口。读取和补位分别调用 `GET /v1/recommendations/windows/{window_id}`、`POST /v1/recommendations/windows/{window_id}/refill`。失去资格的匹配退出当前窗口，其余席位保留。岗位档案变更后需重新生成窗口。同一档案的生效画像变化后，读取或补位会使用最新条件重算窗口，旧窗通过 `replacement_window_id` 记录新窗。

配置 `RECOMMENDATION_ES_INDEX` 并运行 `talentSearchRefresh` 可建立或更新独立的 ES 检索索引。`RECOMMENDATION_VECTOR_ENABLED=true` 启用已配置的百炼嵌入和 DashVector 集合。两个通道独立确认更新、撤回及重试。召回命中回查 MySQL 的当前画像、来源和代次。ES 检索已发布画像中的职业概念和有来源的短标签，例如实际岗位、项目角色和岗位实践。向量检索使用已绑定的标准职业概念。候选人的联系方式、证件和简历证据片段留在业务数据源。岗位条件继续按相应事实和来源逐项核对。

#### 推荐质量反馈

每条 `recommend_match` 对应一次确定的岗位与人才匹配结果，保留岗位画像变更令牌、人才画像标识和匹配模型。结果首次正式提供给使用方时记录 `first_recommended_at`。复核人按当时的岗位要求和人才资料给出“匹配”“不匹配”或“信息不足”，可附上判断依据。每条结果保留最近一次评价，重复提供或更正评价均按同一条结果统计。候选人的联系、面试、Offer 和入职由外部招聘系统管理。

按首次推荐时间选取已提供的结果，可进一步按岗位和模型版本分组。**已评推荐匹配率** = 匹配数 ÷（匹配数 + 不匹配数）。同时展示**可判定评价覆盖率** =（匹配数 + 不匹配数）÷ 已提供结果数，并单列信息不足和未评价数量。分母为零时显示“暂无数据”。查看、采纳和忽略只表示使用方对推荐列表的操作。

#### 公共数据与知识库

| 数据 | 维护方式 |
| --- | --- |
| 渠道、来源平台 | 简历 DDL 定义稳定数值和允许的组合，应用枚举按相同数值展示名称。具名渠道与平台同码，自动化渠道按所属平台填写，例如 402（58同城自动化）对应 203（58同城）。平台未知时使用 500。新增编码时同步更新 DDL 和枚举。 |
| 解析状态、岗位招聘状态、匹配评价、接入方式、日期精度、学历层次、熟练度、计薪周期 | 应用定义稳定枚举，DDL 注明取值。跨流程共用的学历层次、熟练度等复用同一套代码定义。 |
| 技能、语言、职位、行业、职能、院校专业 | 词典表依次为 `kb_skill`、`kb_language`、`kb_position`、`kb_industry`、`kb_function`、`kb_major`。工具、方法和经验归入技能。别名以字符串数组存于 `aliases`，同表层级用 `parent_code`，目录词条用 `standard_code` 归一到同表标准词条。职位的关联行业以 `kb_position.industry_json` 保存 `kb_industry.concept_code` 数组。 |
| 公司、院校、证书 | 知识库在 `kb_company`、`kb_school`、`kb_certificate` 维护标准实体和 `aliases` 中的别名。简历和人才保留采集到的名称，确认匹配后填写主数据 ID。岗位保留用工单位名称，企业名录用于辅助行业归一。985、211、双一流从院校主表读取，个人取得证书的日期和到期日保存在简历证书明细。 |
| 地区 | `kb_region` 保存县以上行政区划代码，编码规则同 GB/T 2260，分为省级、地级、县级三层，上级以 `parent_code` 关联。直辖市辖区和省、自治区直辖县级单位直接挂在省级条目下，不设占位条目。`aliases` 保存通行简称，同名简称只归层级最高的条目。[地区种子](docs/种子数据/11-地区_kb_region.sql) |

标准职位使用 `ZW` 加六位数字流水号，标准行业使用 `HY` 加六位数字流水号。编码分配后固定。职位、行业只归属一个招聘渠道时填写 `source`，多渠道或未知时留空。渠道编号 `10` 对应 BOSS 直聘，`11` 对应 58 同城。职能和院校专业编码为 8 位，每位可用 `0–9` 或 `A–Z`。

职位一级为职位族，二级为具体职位。每个职位的 `industry_json` 至少包含一个启用的行业编码，表示该职位可适用的行业。一级职位族的行业集合取二级职位的并集。雇主实际所属行业仍按主营业务单独匹配。已确认同义的职位名和别名归到同一个职位编码。行业筛选可选择一级及其直接二级。[职位种子](docs/种子数据/04-职位_kb_position.sql) · [行业种子](docs/种子数据/05-行业_kb_industry.sql)

表结构就绪后，可运行 `backend/scripts/seed-kb.sh talent_recommendation` 向本地 Docker MySQL 导入初始化种子。脚本按依赖顺序导入，技能和经核验的企业行业条目可增量补入，其余基础表有数据时跳过。院校种子直接写入教育部历史名单对应的 985、211 工程属性。院校和企业种子在各自的导入事务中，按实体编码和标准全称写入已核验榜单的届次、名次和来源链接。技能种子覆盖 Java、Python 和 Microsoft Office，其他技能可由知识库运营从画像原词审核入库。[种子数据](docs/种子数据/) · [院校种子](docs/种子数据/08-院校名录_kb_school.sql) · [企业种子](docs/种子数据/07-企业名录_kb_company.sql)

简历档案保留原始名称。入库在启用的字典中核对标准名称或已维护的别名，能唯一确定词条时保存对应编号或编码。确认档案的「简历详情」页显示字典关联和未匹配项。[简历解析提示词](backend/app/prompts/resume/)

`kb_language.concept_code` 由连字符分隔成最多三段，每段仅允许 ASCII 小写字母和数字。标准语种保留 `lang-<ISO 639 小写码>`（如 `lang-zh`、`lang-en`、`lang-yue`）。其余编码的末段仅允许数字，优先用区划码（如广州话 `lang-zh-440100`），无单一区划时使用 `0`。语言层级由 `parent_code` 指定。

公司归一优先查本地公司和别名。接入企业查询 MCP 后，可按需核验企业登记信息，确认后关联本地 `kb_company.id`。同名且无法消歧时保留原始名称，公司 ID 留空。

业务连接使用 UTC+08:00。带软删除的实体表保存 `created_by`、`created_at`、`updated_by`、`updated_at` 和 `is_deleted`。创建人和更新人默认均为 `9527`。`is_deleted=0` 表示未删除，逻辑删除时写入本行 `id`。人才画像的 `talent_id` 保持唯一，供已有业务引用。
