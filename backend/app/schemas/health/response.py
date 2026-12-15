from app.schemas.common.response import ApiResponse


class HealthResponse(ApiResponse[None]):
    """服务存活或就绪检查结果，成功时 data 为空。"""
