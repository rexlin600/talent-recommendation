from typing import Any

from redis import Redis

from app.core.config import Settings
from app.exception.errors import MissingSetting


def create_redis(settings: Settings) -> Redis:
    if settings.redis_url is None:
        raise MissingSetting("REDIS_URL")
    options: dict[str, Any] = {"socket_connect_timeout": 5, "socket_timeout": 5}
    if settings.redis_ca_cert is not None:
        options["ssl_ca_certs"] = str(settings.redis_ca_cert)
    return Redis.from_url(settings.redis_url.get_secret_value(), **options)
