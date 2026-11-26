# Talent Recommendation

首期聚焦以岗找人。简历独立建档和查询，按需关联人才；人才画像和已确认岗位版本进入匹配、漏斗、窗口及补位。通过[总体技术方案](docs/总体技术方案.md)进入功能设计、架构、DDL、接口与分阶段实施验收。

- [技术架构总图](docs/素材/架构/technical-architecture.svg)包含在线推荐、离线建库、存储分工与运行保障。
- [最终技术选型](docs/技术栈选型.md)包含首期采用清单、组件职责和验收门禁。
- [交互原型](docs/原型/index.html)：覆盖简历管理、人才管理、职位管理、以岗找人、知识库运营和评测中心，可离线打开。
- 旧版业务数据库的[表结构草案](docs/sql/schema.sql)和[种子数据草案](docs/sql/init.sql)供重新设计时参考。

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

业务表的旧版 [`schema.sql`](docs/sql/schema.sql) 和 [`init.sql`](docs/sql/init.sql) 保留为设计草案。Compose 的自动导入仅包含 XXL-JOB 初始化文件。Alembic 迁移框架位于 `backend/app/core/database/alembic/`，迁移入口复用 `app/core/config.py` 的 `DATABASE_URL`。`versions/` 留空，待业务表结构重新设计后再建立迁移基线。
