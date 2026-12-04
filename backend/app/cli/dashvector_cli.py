from typing import Any
from urllib.parse import quote

import httpx

from app.core.config import Settings
from app.exception.errors import MissingSetting


def collection_endpoint(settings: Settings) -> tuple[str, dict[str, str]]:
    if not settings.dashvector_endpoint:
        raise MissingSetting("DASHVECTOR_ENDPOINT")
    if not settings.dashvector_api_key:
        raise MissingSetting("DASHVECTOR_API_KEY")

    endpoint = settings.dashvector_endpoint.rstrip("/")
    if "://" not in endpoint:
        endpoint = f"https://{endpoint}"
    url = f"{endpoint}/v1/collections"
    if settings.dashvector_collection:
        url = f"{url}/{quote(settings.dashvector_collection, safe='')}"

    return url, {
        "dashvector-auth-token": settings.dashvector_api_key.get_secret_value()
    }


def read_collections(
    settings: Settings, http: httpx.Client
) -> list[str] | dict[str, Any]:
    url, headers = collection_endpoint(settings)
    response = http.get(url, headers=headers)
    response.raise_for_status()
    result = response.json()
    if result["code"] != 0:
        raise ValueError("DashVector did not return a successful status")
    return result["output"]
