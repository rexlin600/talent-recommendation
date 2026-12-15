"""Web 与 RPC 共用一套 OpenAPI 描述及 Scalar 文档入口。"""

import json
from typing import Any

from fastapi import FastAPI, Request
from fastapi.responses import HTMLResponse
from fastapi.routing import iter_route_contexts
from scalar_fastapi import AgentScalarConfig, get_scalar_api_reference

from app.common.constants.http_constants import REQUEST_ID_HEADER
from app.exception.error_codes import ErrorCode
from app.schemas.common.response import ApiResponse, Page

TAGS = {
    "系统": "进程存活与依赖就绪检查。",
    "文件管理": "统一上传、预览和下载业务文件。",
    "操作记录": "按档案类型查询简历与岗位的操作审计记录。",
    "解析管理": "查看解析批次、原文与证据，管理解析任务。",
    "简历管理": "录入正文、查询与维护简历档案并处理入库复核。",
    "岗位管理": "维护岗位档案与来源。",
    "岗位画像": "生成、读取和校准岗位画像与招聘条件。",
    "人才管理": "查询与维护人才档案、修订主简历并管理简历归属。",
    "人才画像": "查询和重建人才画像，审核补充事实。",
    "人才推荐": "查询招聘岗位、查看实时推荐并提交反馈。",
    "知识库管理": "查询与维护标准词条、词库目录和行政区划。",
    "知识库运营": "查看自动审核、业务映射，并处理人工审核与决策。",
}
_RESPONSE_DESCRIPTIONS = {
    "201": "已创建，返回新记录。",
    "202": "已受理，后续处理结果请通过对应的任务或批次查询。",
    "400": "请求格式错误或业务输入无效。",
    "403": "当前操作未获许可。",
    "404": "请求的业务记录或文件不存在。",
    "409": "当前状态或记录版本冲突，请重新读取后确认。",
    "413": "上传内容超出允许的大小。",
    "422": "参数校验失败，字段位置见 data.fields。",
    "500": "服务内部异常，排查时请提供 requestId。",
    "503": "服务或所依赖的组件暂不可用。",
}
_GENERATED_MODELS = {
    "Body_uploadFiles": "按用途提交文件；简历传接入信息，岗位传批次标识。",
    "JsonValue": "可序列化的 JSON 值，包括对象、数组、标量和空值。",
}


class DocumentedAPI(FastAPI):
    """补充框架自动合成的泛型、表单与响应信息，供前端和 Scalar 共用。"""

    def openapi(self) -> dict[str, Any]:
        if self.openapi_schema is not None:
            return self.openapi_schema
        schema = super().openapi()
        models = schema.get("components", {}).get("schemas", {})
        for name, model in models.items():
            if name.startswith("ApiResponse_"):
                model["description"] = ApiResponse.__doc__
            elif name.startswith("Page_"):
                model["description"] = Page.__doc__
            elif name in _GENERATED_MODELS:
                model["description"] = _GENERATED_MODELS[name]
            elif name == "ErrorCode":
                model["description"] = f"{ErrorCode.__doc__}\n\n" + "\n".join(
                    f"- {code.value} {code.description}" for code in ErrorCode
                )

        for path in schema["paths"].values():
            for operation in path.values():
                if body := operation.get("requestBody"):
                    media = next(iter(body["content"].values()))
                    name = media["schema"].get("$ref", "").rsplit("/", 1)[-1]
                    body.setdefault(
                        "description",
                        models.get(name, {}).get("description") or operation["summary"],
                    )
                for status, response in operation["responses"].items():
                    if status in _RESPONSE_DESCRIPTIONS:
                        response["description"] = _RESPONSE_DESCRIPTIONS[status]
                    elif status == "200":
                        response["description"] = (
                            "文件内容，文件名见 Content-Disposition。"
                            if "application/octet-stream" in response.get("content", {})
                            else f"{operation['summary']}的结果。"
                        )
                    response.setdefault("headers", {})[REQUEST_ID_HEADER] = {
                        "description": "本次请求的追踪标识，与 JSON 响应中的 requestId 一致。",
                        "schema": {"type": "string"},
                    }
        return schema


def documented_operation_ranks(app: FastAPI) -> dict[str, int]:
    """Keep the route declaration sequence across grouped OpenAPI path items."""
    return {
        f"{method.lower()} {route.path_format}": index
        for index, route in enumerate(iter_route_contexts(app.routes))
        if route.include_in_schema
        for method in route.methods
    }


def register_docs(app: FastAPI, *, rpc: bool) -> None:
    """文档入口不进入业务契约，反向代理部署时保留应用挂载路径。"""

    @app.get("/docs", include_in_schema=False)
    async def docs(request: Request) -> HTMLResponse:
        prefix = request.scope.get("root_path", "").rstrip("/")
        response = get_scalar_api_reference(
            openapi_url=f"{prefix}{app.openapi_url}",
            title=app.title,
            agent=AgentScalarConfig(disabled=True),
            telemetry=False,
            with_default_fonts=False,
            overrides={"operationsSorter": "__route_declaration_order__"},
        )
        # The Python helper serializes the config as JSON; a Scalar sorter is JS.
        ranks = json.dumps(documented_operation_ranks(app)).replace("<", r"\u003c")
        sorter = (
            "(() => {"
            f"const ranks = {ranks};"
            "const rank = ({method, path}) => ranks[method.toLowerCase() + ' ' + path]"
            " ?? Number.MAX_SAFE_INTEGER;"
            "return (a, b) => rank(a) - rank(b);"
            "})()"
        )
        return HTMLResponse(
            response.body.decode().replace('"__route_declaration_order__"', sorter, 1)
        )

    if not rpc:
        app.add_api_route("/api/docs", docs, include_in_schema=False)

        @app.get("/api/openapi.json", include_in_schema=False)
        async def web_schema():
            return app.openapi()
