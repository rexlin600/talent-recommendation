import argparse
from functools import partial
from math import isfinite

import httpx
from pydantic import ValidationError

from app.cli.bailian_cli import BailianClient
from app.cli.dashvector_cli import read_collections
from app.cli.object_storage_cli import ObjectStore
from app.core.config import Settings
from app.core.database.engine import database_engine
from app.core.redis.connection import create_redis
from app.core.search.connection import create_elasticsearch
from app.exception.errors import MissingSetting, ProbeError

LOCAL_CHECKS = ("mysql", "redis", "elasticsearch", "object-store", "xxl-job-admin", "xxl-job-executor")
CLOUD_CHECKS = ("bailian-chat", "bailian-vision", "bailian-embedding", "bailian-rerank", "dashvector")

# 64×64 red PNG for the model probe. It contains no project data.
TEST_IMAGE = (
    "data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAEAAAABACAIAAAAlC+aJAAAAS0lEQVR42u3PQQkAAAgAse"
    "tfWiP4FgYrsKZeS0BAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEDgsqnc8OJg6Ln3AA"
    "AAAElFTkSuQmCC"
)


def check_mysql(settings: Settings) -> None:
    engine = database_engine(settings)
    try:
        with engine.connect() as connection:
            connection.exec_driver_sql("SELECT 1")
    finally:
        engine.dispose()


def check_redis(settings: Settings) -> None:
    with create_redis(settings) as client:
        if client.ping() is not True:
            raise ProbeError("Redis 未返回 PONG")


def check_elasticsearch(settings: Settings) -> None:
    with create_elasticsearch(settings) as client:
        result = client.indices.analyze(analyzer="smartcn", text="人才推荐")
        if not result.get("tokens"):
            raise ProbeError("SmartCN 未返回中文分词结果")


def check_bucket(settings: Settings) -> None:
    store = ObjectStore(settings)
    try:
        store.check()
    finally:
        if not store.oss:
            store.client.close()


def check_admin(settings: Settings, http: httpx.Client) -> None:
    if not settings.xxl_job_admin_url:
        raise MissingSetting("XXL_JOB_ADMIN_URL")
    response = http.get(f"{settings.xxl_job_admin_url.rstrip('/')}/auth/login")
    response.raise_for_status()
    if "text/html" not in response.headers.get("content-type", ""):
        raise ProbeError("调度中心未返回登录页面")


def check_executor(settings: Settings, http: httpx.Client) -> None:
    if settings.xxl_job_access_token is None:
        raise MissingSetting("XXL_JOB_ACCESS_TOKEN")
    url = settings.xxl_job_executor_url or f"http://127.0.0.1:{settings.xxl_job_listen_port}"
    response = http.post(
        f"{url.rstrip('/')}/beat",
        headers={"XXL-JOB-ACCESS-TOKEN": settings.xxl_job_access_token.get_secret_value()},
        json={},
    )
    response.raise_for_status()
    if response.json().get("code") != 200:
        raise ProbeError("执行器未通过心跳检查")


def check_chat(settings: Settings, http: httpx.Client, *, vision: bool = False) -> None:
    message = "Reply with OK."
    if vision:
        content = [{"type": "image_url", "image_url": {"url": TEST_IMAGE}}, {"type": "text", "text": message}]
    else:
        content = message
    answer = BailianClient(settings, http).chat(
        [{"role": "user", "content": content}], max_tokens=32, vision=vision
    )
    if not isinstance(answer, str) or not answer.strip():
        raise ProbeError("百炼未返回文本内容")


def check_embedding(settings: Settings, http: httpx.Client) -> None:
    values = BailianClient(settings, http).embed("人才推荐", text_type="query")
    if len(values) != settings.dashscope_embedding_dimension or not all(isfinite(value) for value in values):
        raise ProbeError("百炼向量的维度或数值不符合配置")


def check_rerank(settings: Settings, http: httpx.Client) -> None:
    results = BailianClient(settings, http).rerank("招聘", ["人才推荐", "天气预报"], top_n=1)
    if len(results) != 1 or results[0]["index"] not in (0, 1) or not isfinite(results[0]["relevance_score"]):
        raise ProbeError("百炼重排结果不符合预期")


def check_dashvector(settings: Settings, http: httpx.Client) -> None:
    result = read_collections(settings, http)
    if settings.dashvector_collection:
        if result["dimension"] != settings.dashscope_embedding_dimension or result["metric"].lower() != "cosine":
            raise ProbeError("DashVector 集合的维度或距离类型不符合配置")
        if result["status"] != "SERVING":
            raise ProbeError("DashVector 集合未进入 SERVING 状态")
    elif not isinstance(result, list):
        raise ProbeError("DashVector 未返回集合列表")


def main() -> int:
    parser = argparse.ArgumentParser(description="检查启动环境中的中间件连接")
    modes = parser.add_mutually_exclusive_group()
    modes.add_argument("--cloud", action="store_true", help="只检查百炼和 DashVector，会实际调用模型")
    modes.add_argument("--only", choices=LOCAL_CHECKS + CLOUD_CHECKS, nargs="+", help="只检查指定组件")
    args = parser.parse_args()

    try:
        settings = Settings()
    except ValidationError as error:
        fields = ", ".join(str(item["loc"][0]).upper() for item in error.errors(include_input=False))
        print(f"FAIL  配置格式有误 ({fields})")
        return 1

    selected = args.only or (CLOUD_CHECKS if args.cloud else LOCAL_CHECKS)
    failed = False
    with httpx.Client(timeout=5) as http:
        checks = {
            "mysql": partial(check_mysql, settings),
            "redis": partial(check_redis, settings),
            "elasticsearch": partial(check_elasticsearch, settings),
            "object-store": partial(check_bucket, settings),
            "xxl-job-admin": partial(check_admin, settings, http),
            "xxl-job-executor": partial(check_executor, settings, http),
            "bailian-chat": partial(check_chat, settings, http),
            "bailian-vision": partial(check_chat, settings, http, vision=True),
            "bailian-embedding": partial(check_embedding, settings, http),
            "bailian-rerank": partial(check_rerank, settings, http),
            "dashvector": partial(check_dashvector, settings, http),
        }
        for name in selected:
            try:
                checks[name]()
                print(f"OK    {name}")
            except Exception as error:
                # Driver messages and URLs may contain credentials. Report only safe diagnostics.
                if isinstance(error, (MissingSetting, ProbeError)):
                    reason = str(error)
                elif isinstance(error, httpx.HTTPStatusError):
                    reason = f"HTTP {error.response.status_code}"
                else:
                    reason = type(error).__name__
                print(f"FAIL  {name} ({reason})")
                failed = True
    return int(failed)


if __name__ == "__main__":
    raise SystemExit(main())
