# Talent Recommendation

首期聚焦以岗找人。简历按独立文档接入、查询和复核，多份简历可归属同一人才。选择招聘岗位后，系统用当前职位和人才画像核验资格、按职业相关性排序，并分页提供推荐。

## 架构与功能设计

| 模块 | 架构设计图 | 功能设计与实施计划 |
| --- | --- | --- |
| 简历管理 | [简历管理域架构](<docs/01 架构设计/简历管理域架构.svg>) | [简历管理](<docs/02 功能设计/简历管理/README.md>) |
| 岗位管理 | [岗位管理域架构](<docs/01 架构设计/职位管理域架构.svg>) · [岗位 ER 图](<docs/ER图/职位ER图.svg>) | [岗位管理](<docs/02 功能设计/职位管理/README.md>) |
| 人才管理 | [人才管理域架构](<docs/01 架构设计/人才管理域架构.svg>) | [人才构建](<docs/02 功能设计/人才构建/README.md>) · [人才画像](<docs/02 功能设计/人才画像/README.md>) |
| 人才推荐管理 | [人才推荐管理域架构](<docs/01 架构设计/人才推荐管理域架构.svg>) | — |

简历确认后建立管理索引。人才和岗位各自在 ES 发布一份包含画像和证据的聚合档案。Milvus 按有效任职、项目和整岗分别存储向量。推荐工作台从 Elasticsearch 和 Milvus 读取同版资料，按当前硬条件与职业证据核验。见[跨域架构](<docs/01 架构设计/招聘工作台跨域架构.svg>)、[检索数据结构与验收](<docs/02 功能设计/以岗找人/ES推荐索引与验收.md>)和[业务表 DDL](#业务表-ddl)。

## 工程结构

| 目录 | 职责 |
| --- | --- |
| [`frontend/`](frontend/) | Vue 3、TypeScript、Vite、Element Plus、Pinia 和 Vue Router。工作台沿用原型的菜单分组，提供六个业务模块路由。 |
| [`backend/`](backend/) | Python 3.12、FastAPI、Pydantic 和 Uvicorn。后端按 Web、RPC 和 Task 三个独立进程组织。 |
| [`backend/compose.yaml`](backend/compose.yaml) | 启动 MySQL、Redis、Elasticsearch、Milvus、Attu、MinIO 和 XXL-JOB，自动读取同目录的 `.env`。 |
| [`backend/scripts/`](backend/scripts/) | Shell 入口，负责本地初始化、知识库种子导入和 Docker 故障恢复。 |
| [`backend/docker/xxl-job/`](backend/docker/xxl-job/) | XXL-JOB 建库 SQL、许可证和镜像构建所用的模板补丁。 |
| [`backend/tools/`](backend/tools/) | 知识库维护、检索审计、推荐质量评测和 ER 图生成工具。 |

后端目录参考 `shebao-zhaopin` 的应用分层。

```text
backend/app/
├── apps/
│   ├── web/          # 前端 HTTP 接口、Web 路由和 OpenAPI 导出
│   ├── rpc/          # 内部服务接口和 RPC 路由
│   └── task/         # XXL-JOB 执行器入口和 jobs/ 任务处理器
├── core/             # 配置、HTTP 装配、中间件和基础组件
├── services/         # 按业务领域组织的服务
├── dao/              # 按业务领域组织的数据库查询与写入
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
| MySQL 8.0 | `127.0.0.1:13306` | 新卷提供空的业务数据库，并通过 XXL-JOB 建库 SQL 和 `backend/scripts/init-xxl-job.sh` 初始化独立的 `xxl_job` 库。连通性探测执行 `SELECT 1`。 |
| Elasticsearch 8.17 | `http://127.0.0.1:19200` | 镜像安装 SmartCN，检查命令会执行中文分词。 |
| Milvus 2.6 | `http://127.0.0.1:19530` | 单机部署，内嵌 etcd，独立持久卷。 |
| Attu 3 | [本地管理台](http://127.0.0.1:13000) | 首次访问按页面提示创建管理员。 |
| Kibana 8.17 | `http://127.0.0.1:15601` | 按需启动，在 Dev Tools 查询 Elasticsearch。 |
| Redis 7 | `127.0.0.1:16379` | 检查命令用 `REDIS_URL` 鉴权并执行 `PING`。 |
| MinIO | `http://127.0.0.1:19000`，控制台端口 `19001` | `minio-init` 幂等创建私有 bucket，检查命令用配置的账号执行 `HeadBucket`。 |
| XXL-JOB 3.4.2 | [调度控制台](http://127.0.0.1:18080/) | 默认执行器名为 `talent-recommendation`。检查命令访问控制台并验证带令牌的执行器心跳。 |

从旧版迁移时，先停止旧的 Web、RPC 和 Task 容器，并按 `backend/.env.example` 更新 Task 的 `XXL_JOB_ADVERTISE_URL`。若 `XXL_JOB_EXECUTOR_URL` 仍指向旧的容器映射端口 `19999`，删掉该配置，连通性探测会使用 Task 的宿主机监听端口。

中间件发布端口绑定回环地址。MySQL、Redis、Elasticsearch 和 XXL-JOB 控制台默认为 `admin / 123456`。MinIO 的密码至少 8 位，默认为 `admin / 12345678`。

在「任务管理」里选择「【手动】检查执行器连通性」，执行一次后在调度日志确认执行成功。该任务的处理器为 `talentRecommendationSmoke`，默认手动触发。业务任务可以注册 Python 处理器，并在调度中心配置 Cron。涉及业务状态的任务仍由各领域定义持久化和幂等规则。

MySQL、Redis、ES、Milvus、Attu 和 MinIO 使用独立的命名卷。`docker compose down` 会保留数据。XXL-JOB 初始化脚本只在新 MySQL 数据卷上运行。建表 SQL 和许可证位于 [`backend/docker/xxl-job/`](backend/docker/xxl-job/)。升级已有实例时，先用原 MySQL 管理账号创建或更新 `admin`，授予它业务库和 `xxl_job` 库权限，再更新 `xxl_job.xxl_job_user` 中控制台 `admin` 的密码。保留原数据卷。XXL-JOB Admin 的镜像为 `linux/amd64`，ARM 主机需要支持 AMD64 仿真。XXL-JOB 的 DDL 来源见[上游 3.4.2 SQL](https://github.com/xuxueli/xxl-job/blob/3.4.2/doc/db/tables_xxl_job.sql)，本工程保留表定义并独立初始化本地账号和任务。

### 用 Kibana 查询 Elasticsearch

首次使用时，在 `backend/` 为 Kibana 创建 Elasticsearch 服务账号令牌。已有 `KIBANA_SERVICE_ACCOUNT_TOKEN` 时，可直接启动。

```sh
docker compose up -d --wait elasticsearch
docker compose exec -T elasticsearch sh -ec 'curl -fsS -u "$ELASTICSEARCH_USERNAME:$ELASTICSEARCH_PASSWORD" -X POST http://127.0.0.1:9200/_security/service/elastic/kibana/credential/token'
```

将响应中的 `token.value` 存入 `backend/.env` 的 `KIBANA_SERVICE_ACCOUNT_TOKEN`，然后在 `backend/` 执行 `docker compose up -d --wait kibana`。

打开 [Kibana](http://127.0.0.1:15601/)，用本地 Elasticsearch 账号登录，默认是 `admin / 123456`。在 **Dev Tools → Console** 执行 `GET /_cat/indices?v` 查看索引。

## 使用招聘工作台

简历工作区通过 Web API 批量接入，查询解析进度，修订和确认当前档案，并归属到人才。MySQL 保存来源、解析尝试和快照、当前简历明细及归属。系统表按业务域保存操作记录，MinIO 或 OSS 保存原件。人才工作区从 MySQL 读取真实档案、画像和关联简历；“本地示例”入口与职位演示使用浏览器 IndexedDB。

启用简历管理时，在 `backend/.env` 配置对象存储和 `RESUME_DATA_KEY`。Web 与 Task 使用同一把长期密钥。可在 `backend/` 执行 `uv run --locked python -c 'from cryptography.fernet import Fernet; print(Fernet.generate_key().decode())'` 生成密钥，并保存在本地配置中。文本、HTML、MHT/MHTML 与 XML 的正文由本地提取。图片、PDF 和其他文档的正文提取需要 `RESUME_PARSER_CLOUD_ENABLED=true` 及百炼配置。

启动服务前，确认 `DATABASE_URL` 指向已就绪的业务库。表结构由部署人员手工执行 SQL 维护。已有库仍使用原来的 `RESUME_DATA_KEY`。涉及旧简历数据时，按对应步骤进行备份、迁移和核对。[迁移与运维步骤](<docs/02 功能设计/简历管理/design/03-并发与故障恢复.md#从旧简历表迁移>)

启动 Web 和 Task 后，执行 `uv --directory backend run --locked python -m app.apps.task.install_resume_jobs`。新装的简历解析和回收、人才画像、岗位处理、知识审核和刷新、Redis Streams 消费、各域 ES 对账和 Milvus 补偿默认启用。百炼临时文件清理按需运行。重复安装保留既有任务的调度和启停状态。

## 连接云端服务

后端读取 `backend/.env`，进程环境变量优先。修改连接配置后重启对应进程即可生效。

| 云端组件 | 配置 |
| --- | --- |
| PolarDB MySQL | 替换 `DATABASE_URL`，使用 `mysql+pymysql://`。连接串中的密码特殊字符需做 URL 编码，TLS 参数按实例配置。目标库需已初始化。 |
| 阿里云 Elasticsearch | 替换 `ELASTICSEARCH_URL` 和认证信息。私有 CA 可配置 `ELASTICSEARCH_CA_CERT`，目标集群需安装 SmartCN。 |
| Tair／Redis | 替换 `REDIS_URL`。启用 TLS 时用 `rediss://`，私有 CA 可配置 `REDIS_CA_CERT`。 |
| OSS | 设置 `OBJECT_STORE_PROVIDER=oss`、地域、现有 bucket 和 `OBJECT_STORE_ACCESS_KEY_*`。按部署方式设置 `OBJECT_STORE_ENDPOINT`、`OBJECT_STORE_USE_CNAME`，使用 STS 时设 `OBJECT_STORE_SECURITY_TOKEN`。 |
| 百炼 | 填写 `DASHSCOPE_API_KEY`，按 Key 对应的地域和业务空间设置 `DASHSCOPE_COMPATIBLE_BASE_URL` 和 `DASHSCOPE_HTTP_BASE_URL`。`DASHSCOPE_TIMEOUT_SECONDS` 为单次请求超时。通用连通性探测和简历云解析配置集中在 [`backend/.env.example`](backend/.env.example) 的百炼段。 |
| XXL-JOB | 调度中心需兼容 3.4.2 的注册与回调协议。配置 `XXL_JOB_ADMIN_URL`、`XXL_JOB_APP_NAME`、`XXL_JOB_ACCESS_TOKEN` 和调度中心可回连的 `XXL_JOB_ADVERTISE_URL`。使用 `./backend/start-local.sh task` 启动执行器。监听地址和端口由 `XXL_JOB_LISTEN_HOST` 与 `XXL_JOB_LISTEN_PORT` 指定。 |

简历云解析通过 `RESUME_PARSER_CLOUD_ENABLED` 启用。`RESUME_VISION_*`、`RESUME_DOCUMENT_*` 和 `RESUME_MAPPING_*` 分别配置图片转写、Files 文档转写和结构化字段抽取的模型及输出上限，字段抽取还可配置采样温度和思考模式。三个阶段复用百炼 Key 和兼容接口，单次请求超时可用 `RESUME_CLOUD_TIMEOUT_SECONDS` 指定，未设置时取 120 秒与 `DASHSCOPE_TIMEOUT_SECONDS` 中的较大值。请求仍受解析任务的剩余租约限制。更新这些配置后重启 Task 执行器。

百炼请求超时或服务繁忙时，简历回到「待解析」，详情会显示自动重试提示。重试间隔从 30 秒逐步延长至 5 分钟。已保存的简历正文会在重试时复用。

排查超时时，在 Task 进程日志中搜索 `Bailian resume request`，可用 `task_id` 串联同一解析尝试的图片转写、文档上传、状态查询、文档转写和字段抽取。日志记录有效请求超时、发起时剩余租约、连接、TLS、发送、等待响应头及读取响应体的耗时。客户端超时、租约到期和百炼返回的 HTTP 408 分别标为 `client_timeout`、`lease_timeout` 和 `provider_timeout`。百炼返回请求 ID 或处理耗时才会填入对应字段。耗时字段为 `-` 表示该阶段没有可用观测，例如连接被复用。日志只写诊断元数据。

排查字段校验时，用同一个 `task_id` 搜索 `Resume mapping validation`。日志区分响应截断、结构不合法、联系方式无效、不支持的字段及证据不足。`outcome=partial` 表示保留了部分结果或存在待核对项目。`errors` 最多列出 12 项字段路径和错误类型，如 `links.0.url:string_pattern_mismatch`，不记录字段原值或引文。详情见[自动解析的字段容错](<docs/02 功能设计/简历管理/design/02-后端数据与任务.md#自动解析的字段容错>)。

填写凭据后，可运行 `uv --directory backend run --locked python -m app.core.diagnostics.check_integrations --cloud` 检查云服务。百炼探测会发出真实模型请求，可能产生调用费用。

### 本地 Milvus 与 Attu

在 `backend/` 执行以下命令。Milvus 使用独立的本地存储，首次初始化只创建缺失的数据库、集合和索引。先配置百炼嵌入，再打开 `VECTOR_INDEX_ENABLED=true` 进行异步发布。在线召回由 `RECOMMENDATION_VECTOR_ENABLED=true` 单独控制。两个集合的明细见[字段定义](<docs/02 功能设计/以岗找人/ES推荐索引与验收.md>)。

```sh
docker compose up -d --wait milvus attu
uv run --locked python -c 'from app.core.config import Settings; from app.core.vector import VectorStore; store = VectorStore(Settings()); store.ensure(); store.close()'
uv run --locked python -m app.core.diagnostics.check_integrations --only elasticsearch milvus
```

通过 Attu 连接 `milvus:19530`，数据库使用 `MILVUS_DATABASE`。数据库默认名为 `talent_recommendation`，集合默认名为 `talent_vector_v2` 和 `job_vector_v2`。投递时百炼接收脱敏后的整段经历或整岗文本。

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

推荐接口返回 503 时先检查 ES、推荐索引别名与同步任务。其他业务接口返回 503 时，先检查 `/v1/ready`。若本地 MySQL 未就绪，启动 Docker Engine，在 `backend/` 运行 `docker compose up -d --wait mysql`，然后重新检查 `/v1/ready` 和受影响的业务接口。此命令复用已有 MySQL 数据卷。`/v1/ready` 通过 Web 使用的数据库连接执行 `SELECT 1`。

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
- Web 提供 [Scalar 接口文档](http://127.0.0.1:8000/docs) 和 [OpenAPI JSON](http://127.0.0.1:8000/openapi.json)，也可从开发服务器的 [接口文档](http://127.0.0.1:5173/api/docs) 和 [契约文件](http://127.0.0.1:5173/api/openapi.json) 访问。
- RPC 提供独立的 [Scalar 接口文档](http://127.0.0.1:8001/docs) 和 [OpenAPI JSON](http://127.0.0.1:8001/openapi.json)。文档页使用 jsDelivr 加载 Scalar 脚本，关闭遥测和 AI 助手。离线时仍可直接读取本地 OpenAPI JSON。
- Vite 将 `/v1` 原样转发到后端，可以通过前端地址访问 [Web 就绪检查](http://127.0.0.1:5173/v1/ready)。后端地址变化时，可参考 [`frontend/.env.example`](frontend/.env.example)设置 `API_PROXY_TARGET`。

## 接口与表结构

- 后端各层按职责建立业务目录，统一使用 `resume`、`talent`、`job`、`recommendation` 和 `knowledge` 等领域名。以岗位为例，请求模型、数据库实体、数据访问、路由和业务逻辑分别位于 `app/schemas/job/`、`app/models/job/`、`app/dao/job/`、`app/apps/web/api/job/` 和 `app/services/job/`。
- 各领域的 HTTP 路由在 `app/apps/web/api/<领域>/routes.py`，由 `app/apps/web/api/router.py` 统一注册。内部 RPC 路由在 `app/apps/rpc/api/`，任务处理器在 `app/apps/task/jobs/`。
- 各领域接口按新增、查询、更新、删除、业务动作排列；分页查询放在详情之前，反馈、复核和重建等动作放在后面。按业务语义分类，不按 HTTP 方法机械排序；Scalar 文档与后端路由声明共用同一顺序。
- 公共常量、枚举和工具分别放在 `app/common/constants/`、`app/common/enums/`、`app/common/util/`。模块按职责分别使用 `<purpose>_constants.py`、`<purpose>_enums.py`、`<purpose>_util.py` 命名。服务层组织业务流程和事务，查询投影由 DAO 维护。
- 人才工作台按标签按需读取：档案用 `GET /v1/talents/{id}`，关联简历用 `GET /v1/talents/{id}/resumes`，当前画像来源证据用 `GET /v1/talents/{id}/evidence`，画像本身走独立画像模块。档案状态和主简历修订共用 `PATCH /v1/talents/{id}`，保留相应版本与归属校验；更新后只返回档案。简历选人使用 `GET /v1/talents?view=simple&linkableOnly=true`。 「补充事实」是关联简历旁的独立标签，打开才查询，按已确认的非主简历分组显示候选；采纳或撤销后由画像任务重新生成，并在画像证据中保留实际采纳的来源。
- 运营治理下的「知识库管理」维护标准词条（`/v1/knowledge/management/*`）；「知识库运营」查看待匹配和 Judge 已归一词条，并核对待人工决策的问题（`/v1/knowledge/operations/*`）。前端分别从 `/knowledge/management` 和 `/knowledge/operations` 进入。
- 知识库的标准词表按表名分别映射，目录通过 `app/models/knowledge/catalog.py` 关联实体和业务引用。目录可见范围由服务层确定，数据访问层使用同一范围查询列表、详情和来源。
- 数据库实体放在 `app/models/<领域>/`，每张表一个文件。实体文件声明字段、类型、默认值、键和索引，共用的审计字段与列定义放在 `app/models/table_columns.py`。
- `app/core/config.py` 从环境变量和 `backend/.env` 读取配置。数据库引擎、Redis、搜索引擎、存储驱动和任务执行器按职责放在 `app/core/` 下各自的包中。Milvus 访问层在 `app/core/vector/`，百炼和对象存储封装在 `app/cli/`。
- `app/schemas/common/model.py` 定义统一字段别名和通用字段约束，`app/schemas/common/request.py` 存放公共请求和分页参数，`app/schemas/common/response.py` 存放统一响应、错误详情和分页返回模型。`app/schemas/health/response.py` 存放健康检查响应，供 Web 和 RPC 共用。
- Web `/v1` 和 RPC `/rpc/v1` 的 JSON 响应固定包含 `status`、`msg`、`data`、`errorCode`、`errorMsg`、`requestId`。成功时 `status` 为 `ok`，`errorCode` 和 `errorMsg` 为 `null`。失败时 `status` 为 `error`，`errorCode` 为八位整数。响应头 `X-Request-ID` 与响应体的 `requestId` 一致。
- `app/exception/` 统一登记异常处理函数和错误码。每个错误码枚举项包含整数编码、公开说明和默认 HTTP 状态。编码前两位是业务段，后六位是段内序号，从 `000001` 开始。已划分的业务段为 `10` 通用、`20` 简历、`21` 人才、`22` 岗位、`23` 知识库、`24` 推荐和 `25` 评测。
- 分页接口通过查询参数或 JSON 请求体接收 `pageNo` 和 `pageSize`。页号从 1 开始，默认每页 20 条，每页最多 100 条。分页在 `data` 中返回 `list`、`total`、`pageNo` 和 `pageSize`。

当后端路由或 Schema 更新时，在 `frontend/` 运行 `pnpm api:generate`。该命令通过 `app.apps.web.api.export_openapi` 从 FastAPI 应用导出 OpenAPI 并更新 `src/api/schema.d.ts`，运行时无需启动 API 服务。`pnpm api:check` 校验生成的类型是否同步，`pnpm build` 执行类型检查和生产构建。部署静态产物时需要在同源转发 `/v1`，并将前端路由回退到 `index.html`。

### 代码与接口检查

在仓库根目录运行以下检查。更新接口时先执行 `pnpm --dir frontend api:generate` 同步类型，生成的 `frontend/src/api/schema.d.ts` 不手动维护。

```sh
(cd backend && uv run --locked ruff check app tests tools ../frontend/tests --target-version py312)
(cd backend && uv run --locked ruff format --check app tests tools ../frontend/tests --target-version py312)
(cd backend && uv run --locked python -m unittest tests.test_api_contract tests.test_openapi_docs tests.test_model_contract)
(cd frontend && pnpm format:check && pnpm api:check && pnpm test && pnpm build)
```

- 在 SQLAlchemy 表和列上填写 `comment`，在请求和响应模型上写明用途，并使用 `Field(description=...)` 说明字段含义、单位、枚举与空值。路径、查询、上传和表单参数也应注明含义。
- `test_openapi_docs` 检查 Web 和 RPC 的文档入口、操作、参数、请求体及各状态响应。路径标识统一在 `app/apps/web/api/parameters.py` 声明，业务接口通过依赖注入获取领域服务。
- `test_model_contract` 检查实体和字段说明、词库列引用。配置指向专用隔离库的 `RESUME_WORKFLOW_TEST_URL` 后，还会核对物理列、可空性、生成列、主键和索引。
- 排查请求可按响应头 `X-Request-ID` 关联后端日志。HTTP 日志记录写操作、失败请求和耗时至少一秒的请求，省略原始查询和请求正文。

推荐页面的浏览器回归在 frontend 目录执行 `pnpm test:browser`。它通过 Playwright 启动本机 Chrome，使用临时端口加载构建产物，业务数据由测试提供，无需启动后端服务。

### 业务表 DDL

业务表适用于 MySQL 8.0 和 PolarDB MySQL 8.0。新库按以下顺序执行六份建表 SQL。部署前核对目标业务库的表、列、索引和键。Compose 初始化的 XXL-JOB 使用独立库。

1. [`1. schema_resume.sql`](docs/schema/1.%20schema_resume.sql) 定义简历渠道和平台编码，建立简历文档、独立档案流程状态和简历明细。
2. [`2. schema_talent.sql`](docs/schema/2.%20schema_talent.sql) 建立人才、简历归属、身份线索、疑似匹配和当前画像。
3. [`3. schema_job.sql`](docs/schema/3.%20schema_job.sql) 建立岗位主表、当前档案和独立岗位画像。
4. [`4. schema_recommend.sql`](docs/schema/4.%20schema_recommend.sql) 保留离线检索对照表和可迁移的历史窗口与评价。
5. [`5. schema_kb.sql`](docs/schema/5.%20schema_kb.sql) 建立知识库词条、映射出现项和审核记录。
6. [`6. common.sql`](docs/schema/6.%20common.sql) 建立共用的解析批次、快照和操作日志。

状态取值和工作台文案见[业务表字段与页面状态](docs/schema/README.md)，数据归属与验证要求见[档案与解析存储边界](docs/schema/档案与解析存储边界.md)。

开发阶段需要更换库结构时，在空业务库执行以上 DDL，按[知识库种子](#公共数据与知识库)导入基础词库，再将 `DATABASE_URL` 指向这个库。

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
4. **用于推荐**。招聘中且档案及画像有效的岗位才进入匹配。后台把已发布的条件与事实同步到 ES，推荐时使用同步后的版本。

#### 实时推荐与索引

[检索数据结构与验收](<docs/02 功能设计/以岗找人/ES推荐索引与验收.md>)列出五类领域索引、推荐凭证及两种集合的全部字段。工作地和期望地按岗位条件分别核对。

发布时按 `kb_position`、`kb_function`、`kb_industry` 的已启用名称和唯一别名归一两侧资料。来自职责的产品和渠道独立标记。待审技能只能提供词项线索。推荐漏斗分开统计各路召回、合格和独有合格人数，保留本次名单的实际召回来源。

岗位画像分为硬性条件、优先条件和加分项。选岗时，岗位、行业和工作内容同时用于词项召回、向量召回和履历逐段对照。两侧画像生成时提取职业术语，以候选状态写入 `kb_skill`。`audit_kb_mapping_occurrence` 的 `mention.` 路径保留当前来源与脱敏引文。审核启用后，同一编码可以连接岗位要求与人才的技能自述或任职、项目实践。独立技能召回优先找出命中多个相关技能、具备实操证据的人才。

简历和岗位文件共用 `POST /v1/files/uploads/{purpose}`（`resume` 或 `job`）。仍由各领域校验文件与元数据、创建解析批次；原件预览和下载统一走 `GET /v1/files/originals/{purpose}/{record_id}`（岗位需传 `sourceId`）。批次分页及详情统一走 `/v1/parsing/batches/{purpose}` 及 `/{batch_id}`，解析记录统一走 `GET /v1/parsing/records/{purpose}/{record_id}/history`，重试统一走 `POST /v1/parsing/records/{record_id}/retry`，请求体用 `purpose` 区分领域。简历原文、证据、冲突复核及取消仍由解析管理下对应的简历接口处理。

工作台从 `GET /v1/recommendations/desk-projects` 读取岗位列表。选岗、翻页或刷新时调用 `POST /v1/recommendations/jobs/{job_id}/select`，一次返回当前岗位和实时推荐页。`/live` 仅供基准工具等非页面调用；旧项目、历史与固定窗口路由不再公开。实时推荐仍写回执并支持候选反馈。03 过滤不可见、已匹配及同版证据能确定硬项失败的人。当前快照能证明无人满足必要条件时跳过召回。04 合并岗位、行业、工作内容、关键词和标准技能的全部命中，Milvus 用已发布的整岗向量同时查询任职和项目。保留全部通过版本校验的命中经历，按人才去重，初查和扩查默认共享 320 ms 的等待时间。05 完整核验硬条件与职业资格，06 排序。各通道职责见[候选来源、资格与排序](<docs/02 功能设计/以岗找人/README.md#候选来源资格与排序>)。无法安全生成职业查询或文档规则版本不符时保留完整核验机会。融合分沿用原路内名次。相同在途查询可以共享，返回后不缓存近邻名单。常规判断按版复用，语义资格按本次命中的经历重核。直接扫描 ES 时每批最多 512 人，后端按版本复用事实，每批最多核验 120 人的排序输入。同次请求复用已核验的条件与原文，旧版或缺包时回读完整证据。岗位明确要求的性别、年龄已知不符时排除，未知可保留。明确排除项只拦截有反证的人，未知不计命中。学历、工龄、现居地、出差等正向硬项需要依据。任职岗位、行业或实际工作内容至少一维有据相关才能入选。可在页面展开「推荐漏斗」查看各阶段人数。升级现有实例请先[迁移并回填推荐索引](docs/schema/README.md#es-增量同步与重建)。

岗位发布时保存规则执行次序和校验摘要。人才发布时按职业倒排选出可能适用的硬条件模板，只写可复用的失败指纹。日期敏感指纹隔日失效，增量任务每批重算最多 128 份过期投影，过期和缺失均回到完整核验。通过资格判断的人都计数，只有候选人最高可能的排序键严格落后于目标页边界时才省略剩余软项评分。同分仍比较完整排序键。

单分片且不超过 `RECOMMENDATION_BITMAP_LIMIT`（默认 2048）时，服务启动会预加载位图、人才事实和至多 512 份岗位计划，点击时按最新岗位、人才和反馈实时计算。新版人才索引在同一 PIT 中读取一条发布凭据和精确总数，版本连续时可按变更清单补载。未发布、过期、超限或多分片时保留 ES 核验路径。设 `RECOMMENDATION_PRELOAD=false` 可关闭预加载，`RECOMMENDATION_RELEASE_PROBE=false` 恢复全量版本核对，`RECOMMENDATION_BITMAP_LIMIT=0` 关闭位图。数据结构与重建流程见[检索索引与验收](<docs/02 功能设计/以岗找人/ES推荐索引与验收.md>)。

服务端对合格人选全局排序，最多展示前 500 人，按请求返回当页结果。ES 的窗口与反馈索引分别保存当页证据和评价凭证。

先比较最强一段经历的职业相关等级和同段证据维数，再看优先条件与加分项命中数、各档优先级、职业细节及求职意向。专项岗位不能仅靠辅助职责入选。候选人卡片直接展示条件命中数、相关岗位与工作片段。点击推荐理由可以打开对应简历，点击候选人姓名可以打开其人才档案。同分时使用已通过版本核验的多路召回融合分，最后以人才 ID 稳定排序。对某人在本岗位提交整体「匹配」反馈后，实时列表在该岗位排除该人，按排名补位。「不匹配」和「信息不足」保留为评价。评测方法见[验收与真实数据评测](<docs/02 功能设计/以岗找人/验收与真实数据评测.md>)。取证口径与接口见[以岗找人](<docs/02 功能设计/以岗找人/README.md>)。

「以岗找人」的「同步岗位」通过 `POST /v1/recommendations/desk-projects/refresh` 对已有岗位索引执行增量同步，完成后重读列表。它与定时同步共用岗位发布锁，不初始化或重建索引，也不刷新人才索引。同步失败会明确报告，不能把空列表当作已同步。

人才和岗位写入成功后，通过 Redis Streams 通知检索任务。每个域使用独立的 Stream，只发送主体 ID。XXL-JOB 的 `searchStreamConsume` 默认每 5 秒读取变更，重新查询 MySQL，刷新 ES，按需写入并校验 Milvus。消息重复、漏发或 Redis 不可用时，`talentSearchRefresh` 和 `jobSearchRefresh` 默认每 5 分钟独立对账，`vectorSearchRefresh` 默认每 10 分钟核对 ES 和 Milvus。同步期间可能短暂读到旧版本。旧库的升级与检查步骤见[检索同步迁移](docs/schema/README.md#es-增量同步与重建)。

首次部署和结构升级按[索引说明](docs/schema/README.md#es-增量同步与重建)准备表和配置。执行 `uv --directory backend run --locked python -m tools.sync_recommendation_es --rebuild`，等待定时任务完成投递后，执行 `uv --directory backend run --locked python -m tools.audit_vectors` 检查跨库代次、缺失和孤儿记录。

#### 推荐质量反馈

实时工作台为每次展示建立窗口记录。复核人可以给出“匹配”“不匹配”或“信息不足”，并附上判断依据。工作台按岗位和人才读取最新整体评价。旧版 `recommend_match` 与 `first_recommended_at` 数据保留用于历史口径的离线统计。候选人的联系、面试、Offer 和入职由外部招聘系统管理。

按首次推荐时间选取已提供的结果，可进一步按岗位和模型版本分组。**已评推荐匹配率** = 匹配数 ÷（匹配数 + 不匹配数）。同时展示**可判定评价覆盖率** =（匹配数 + 不匹配数）÷ 已提供结果数，并单列信息不足和未评价数量。分母为零时显示“暂无数据”。查看、采纳和忽略只表示使用方对推荐列表的操作。

#### 公共数据与知识库

[按词条自动审核与归一](<docs/02 功能设计/知识库运营/design/03-自动审核与发布.md>)供简历、人才和岗位共用。新库只用六份基准 DDL。存量库按[升级步骤](<docs/schema/README.md#从上一版切换>)核对版本、备份并迁移。进入 [知识库运营](<docs/02 功能设计/知识库运营/README.md>) 查看十类主数据、业务映射、自动治理和人工决策。推荐字段和民族按代码维护。

`knowledgeAutoReview` 合并原词、调用模型并校验最终写入。`knowledgeRefresh` 按来源修订与知识版本复查画像，`talentSearchRefresh` 对账搜索和推荐。配置见 [backend/.env.example](backend/.env.example)，实施记录见[真实数据复验](<docs/02 功能设计/知识库运营/plan/05-词条审核重构与实测.md>)。

| 数据 | 维护方式 |
| --- | --- |
| 渠道、来源平台 | 简历 DDL 定义稳定数值和允许的组合，应用枚举按相同数值展示名称。具名渠道与平台同码，自动化渠道按所属平台填写，例如 402（58同城自动化）对应 203（58同城）。平台未知时使用 500。新增编码时同步更新 DDL 和枚举。 |
| 解析状态、岗位招聘状态、匹配评价、接入方式、日期精度、学历层次、熟练度、计薪周期 | 应用定义稳定枚举，DDL 注明取值。跨流程共用的学历层次、熟练度等复用同一套代码定义。 |
| 技能、语言、职位、行业、职能、院校专业 | 词典表依次为 `kb_skill`、`kb_language`、`kb_position`、`kb_industry`、`kb_function`、`kb_major`。工具、方法和经验归入技能。别名以字符串数组存于 `aliases`，同表层级用 `parent_code`，保留 `standard_code` 的词库可归一到同表标准词条，职位和技能不维护该字段。职位的关联行业以 `kb_position.industry_json` 保存 `kb_industry.concept_code` 数组。 |
| 公司、院校、证书 | 知识库在 `kb_company`、`kb_school`、`kb_certificate` 维护标准实体和 `aliases` 中的别名。简历和人才保留采集到的名称，确认匹配后填写主数据 ID。岗位保留用工单位名称，企业名录用于辅助行业归一。985、211、双一流从院校主表读取，个人取得证书的日期和到期日保存在简历证书明细。 |
| 地区 | `kb_region` 保存县以上行政区划代码，编码规则同 GB/T 2260，分为省级、地级、县级三层，上级以 `parent_code` 关联。直辖市辖区和省、自治区直辖县级单位直接挂在省级条目下，不设占位条目。`aliases` 保存通行简称，同名简称只归层级最高的条目。[地区种子](docs/种子数据/11-地区_kb_region.sql) |

岗位 `ZW`、行业 `HY`、职能 `FN`、技能 `SK`、语言 `LA`、专业 `MA` 和证书 `CE` 使用 12 位编码。前两位标识知识库，后十位由大写字母和数字组成，编码分配后固定。专业使用 `major_code`，其余六类使用 `concept_code`。学校、地区、企业沿用 `school_code`、`region_code`、`company_code`。已有数据库参见[知识库编码迁移](docs/schema/README.md#知识库编码迁移)。

职位的 `source` 必填：已知招聘渠道保留原编码，非招聘渠道或未知统一用 `100`（其他）。行业只归属一个招聘渠道时填写 `source`，否则留空。渠道编号 `10` 对应 BOSS 直聘，`11` 对应 58 同城。

职位一级为职位族，二级为具体职位。每个职位的 `industry_json` 至少包含一个启用的行业编码，表示该职位可适用的行业。一级职位族的行业集合取二级职位的并集。雇主实际所属行业仍按主营业务单独匹配。已确认同义的职位名和别名归到同一个职位编码。行业筛选可选择一级及其直接二级。岗位描述是词库说明，不作为行业或推荐资格的证据；泛称和组合名称仅说明范围。职位层级只通过 `parent_code` 表示。技能层级只用于目录和召回，不能代替硬条件证据。证书有效期留空表示未知或随批次变化，不等于长期有效。[职位种子](docs/种子数据/04-职位_kb_position.sql) · [行业种子](docs/种子数据/05-行业_kb_industry.sql)

表结构就绪后，可运行 `backend/scripts/seed-kb.sh talent_recommendation` 向本地 Docker MySQL 导入初始化种子。脚本按依赖顺序导入。每张知识库表只有一个种子文件，内含一条多行 INSERT；已有数据的表跳过，不覆盖现有库。院校种子直接写入教育部历史名单对应的 985、211 工程属性。院校的 QS 年度与名次直接保存在 `kb_school`，企业主营及行业信息保存在 `kb_company`。技能种子只初始化已启用的基础通用能力和常用工具，不带入岗位扩词候选。[种子数据](docs/种子数据/) · [院校种子](docs/种子数据/08-院校名录_kb_school.sql) · [企业种子](docs/种子数据/07-企业名录_kb_company.sql)

简历档案保留原始名称。入库在启用的字典中核对标准名称或已维护的别名，能唯一确定词条时保存对应编号或编码。确认档案的「简历详情」页显示字典关联和未匹配项。[简历解析提示词](backend/app/prompts/resume/)

语言层级由 `parent_code` 指定。证书编码用于展示与查询，已有简历和人才档案仍使用 `kb_certificate.id` 关联证书。

公司归一优先查本地公司和别名。接入企业查询 MCP 后，可按需核验企业登记信息，确认后关联本地 `kb_company.id`。同名且无法消歧时保留原始名称，公司 ID 留空。

业务连接使用 UTC+08:00。带软删除的实体表保存 `created_by`、`created_at`、`updated_by`、`updated_at` 和 `is_deleted`。创建人和更新人默认均为 `9527`。`is_deleted=0` 表示未删除，逻辑删除时写入本行 `id`。人才画像的 `talent_id` 保持唯一，供已有业务引用。
