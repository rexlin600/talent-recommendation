import boto3
from botocore.config import Config as S3Config

from app.core.config import Settings
from app.exception.errors import MissingSetting


def create_minio(
    settings: Settings,
    access_key_id: str,
    access_key_secret: str,
    security_token: str | None,
):
    if settings.object_store_endpoint is None:
        raise MissingSetting("OBJECT_STORE_ENDPOINT")
    return boto3.client(
        "s3",
        endpoint_url=settings.object_store_endpoint,
        region_name=settings.object_store_region,
        aws_access_key_id=access_key_id,
        aws_secret_access_key=access_key_secret,
        aws_session_token=security_token,
        config=S3Config(
            signature_version="s3v4",
            s3={"addressing_style": "path"},
            connect_timeout=5,
            read_timeout=5,
            retries={"total_max_attempts": 1},
        ),
    )
