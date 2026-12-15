from typing import Any

from elasticsearch import Elasticsearch

from app.core.config import Settings
from app.exception.errors import MissingSetting


def create_elasticsearch(settings: Settings) -> Elasticsearch:
    if not settings.elasticsearch_url:
        raise MissingSetting("ELASTICSEARCH_URL")

    auth: dict[str, Any] = {}
    if settings.elasticsearch_api_key is not None:
        auth["api_key"] = settings.elasticsearch_api_key.get_secret_value()
    elif settings.elasticsearch_username:
        if settings.elasticsearch_password is None:
            raise MissingSetting("ELASTICSEARCH_PASSWORD")
        auth["basic_auth"] = (
            settings.elasticsearch_username,
            settings.elasticsearch_password.get_secret_value(),
        )

    return Elasticsearch(
        settings.elasticsearch_url,
        ca_certs=str(settings.elasticsearch_ca_cert)
        if settings.elasticsearch_ca_cert
        else None,
        request_timeout=5,
        max_retries=0,
        **auth,
    )
