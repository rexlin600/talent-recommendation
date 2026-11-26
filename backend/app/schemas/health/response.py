from app.schemas.common.response import ApiResponse


class HealthResponse(ApiResponse[None]):
    """Response for the API liveness check."""
