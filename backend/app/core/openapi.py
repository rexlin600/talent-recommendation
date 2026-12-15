"""Web 与 RPC 共用一套 OpenAPI 描述及 Scalar 文档入口。"""

from typing import Any

from fastapi import FastAPI, Request
from fastapi.responses import HTMLResponse
from scalar_fastapi import AgentScalarConfig, get_scalar_api_reference

from app.common.constants.http_constants import REQUEST_ID_HEADER
from app.exception.error_codes import ErrorCode
from app.schemas.common.response import ApiResponse, Page

TAGS = {
    "系统": "进程存活与依赖就绪检查。",
    "文件管理": "统一上传、预览和下载业务文件。",
    "解析管理": "查看解析批次、原文与证据，管理解析任务。",
    "简历管理": "接入文件与正文、解析复核、维护档案及人才归属。",
    "岗位管理": "维护岗位来源、发布状态、岗位画像与招聘条件。",
    "人才管理": "查询人才档案、修订主简历、核对画像证据和岗位要求。",
    "人才推荐": "查询实时推荐、管理推荐窗口与席位反馈。",
    "知识库运营": "维护标准词、追溯业务来源并处理待审词对。",
    "词条映射审核": "查看原词出处，审核原词到标准词的映射。",
    "技能词库审核": "核对候选技能来源，确认、合并或停用技能。",
    "地区词库": "查询可用行政区划。",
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


def register_docs(app: FastAPI, *, rpc: bool) -> None:
    """文档入口不进入业务契约，反向代理部署时保留应用挂载路径。"""

    @app.get("/docs", include_in_schema=False)
    async def docs(request: Request) -> HTMLResponse:
        prefix = request.scope.get("root_path", "").rstrip("/")
        return get_scalar_api_reference(
            openapi_url=f"{prefix}{app.openapi_url}",
            title=app.title,
            agent=AgentScalarConfig(disabled=True),
            telemetry=False,
            with_default_fonts=False,
        )

    if not rpc:
        app.add_api_route("/api/docs", docs, include_in_schema=False)

        @app.get("/api/openapi.json", include_in_schema=False)
        async def web_schema():
            return app.openapi()
