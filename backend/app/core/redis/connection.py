from typing import Any

from redis import Redis

from app.core.config import Settings
from app.exception.errors import MissingSetting


def create_redis(settings: Settings, *, timeout: float = 5) -> Redis:
    if settings.redis_url is None:
        raise MissingSetting("REDIS_URL")
    options: dict[str, Any] = {
        "socket_connect_timeout": timeout,
        "socket_timeout": timeout,
    }
    if timeout < 1:
        options["retry_on_error"] = []
        options["retry"] = None
    if settings.redis_ca_cert is not None:
        options["ssl_ca_certs"] = str(settings.redis_ca_cert)
    return Redis.from_url(settings.redis_url.get_secret_value(), **options)
