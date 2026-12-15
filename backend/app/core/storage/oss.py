import alibabacloud_oss_v2 as oss

from app.core.config import Settings


def create_oss(
    settings: Settings,
    access_key_id: str,
    access_key_secret: str,
    security_token: str | None,
):
    config = oss.config.Config(
        endpoint=settings.object_store_endpoint,
        region=settings.object_store_region,
        use_cname=settings.object_store_use_cname,
        credentials_provider=oss.credentials.StaticCredentialsProvider(
            access_key_id, access_key_secret, security_token
        ),
        connect_timeout=5,
        readwrite_timeout=5,
        retry_max_attempts=1,
    )
    return oss.Client(config)
