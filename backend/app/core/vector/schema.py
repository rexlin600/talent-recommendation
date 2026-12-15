"""Closed Milvus contracts shared by the talent and job publishers."""

import json
import re
from hashlib import sha256
from typing import Literal

Domain = Literal["talent", "job"]
MAX_TEXT_BYTES = 32768


class VectorError(RuntimeError):
    """Safe, actionable publication or search failure without source text."""


# Integer sizes are maximum UTF-8 bytes for VARCHARs. All other types are explicit.
_COMMON = {
    "id": 64,
    "tenant_id": "INT64",
    "scope_id": 256,
    "generation": "INT64",
    "input_hash": 64,
    "model_version": 128,
    "embedding_version": 64,
    "embedding_text": MAX_TEXT_BYTES,
    "embedding": "FLOAT_VECTOR",
}
_FIELDS = {
    "talent": {
        **_COMMON,
        "talent_id": "INT64",
        "profile_version": "INT64",
        "scope_type": 16,
    },
    "job": {**_COMMON, "job_id": "INT64", "facts_token": "INT64", "portrait_token": 64},
}


def vector_id(domain: Domain, tenant_id: int, owner: int, scope_id: str) -> str:
    identity = [domain, tenant_id, owner, scope_id]
    return sha256(
        json.dumps(identity, ensure_ascii=False, separators=(",", ":")).encode()
    ).hexdigest()


def field_names(domain: Domain, *, include_embedding: bool = False) -> list[str]:
    return [
        field for field in _FIELDS[domain] if include_embedding or field != "embedding"
    ]


def indexes(domain: Domain) -> dict:
    names = [
        "tenant_id",
        f"{domain}_id",
        "generation",
        "model_version",
        "embedding_version",
    ]
    if domain == "talent":
        names.append("scope_type")
    return {
        "embedding": {"index_type": "FLAT", "metric_type": "COSINE"},
        **{key: {"index_type": "INVERTED"} for key in names},
    }


def collection_schema(domain: Domain, dimension: int):
    from pymilvus import DataType, MilvusClient

    schema = MilvusClient.create_schema(auto_id=False, enable_dynamic_field=False)
    for name, kind in _FIELDS[domain].items():
        if isinstance(kind, int):
            dtype = DataType.VARCHAR
            args = {"max_length": kind}
        else:
            dtype = DataType[kind]
            args = {"dim": dimension} if kind == "FLOAT_VECTOR" else {}
        schema.add_field(name, dtype, is_primary=name == "id", nullable=False, **args)
    return schema


def verify_schema(domain: Domain, dimension: int, actual: dict) -> None:
    expected = collection_schema(domain, dimension).to_dict()
    if actual.get("enable_dynamic_field") or actual.get("auto_id"):
        raise VectorError(f"{domain} requires a closed schema and explicit IDs")
    by_name = {field["name"]: field for field in actual["fields"]}
    if set(by_name) != set(_FIELDS[domain]):
        raise VectorError(f"Incompatible {domain} vector field list")
    for field in expected["fields"]:
        name = field["name"]
        live = by_name[name]
        if (
            live["type"] != field["type"]
            or bool(live.get("is_primary")) != (name == "id")
            or bool(live.get("nullable"))
            or any(
                str(live.get("params", {}).get(k)) != str(v)
                for k, v in field.get("params", {}).items()
            )
        ):
            raise VectorError(f"Incompatible {domain} vector field {name}")


def prepare_row(settings, domain: Domain, row: dict) -> dict:
    """Validate the exact, entire input before billing an embedding request."""
    values = {name: row.get(name) for name in field_names(domain)}
    text, scope = values["embedding_text"], values["scope_id"]
    if not isinstance(text, str) or not text.strip() or not scope:
        raise VectorError("Missing vector input")
    if domain == "talent":
        kind = values["scope_type"]
        if (
            kind not in ("work", "project")
            or not isinstance(scope, str)
            or not re.fullmatch(rf"[0-9]+/resume_{kind}_experience/[0-9]+", scope)
        ):
            raise VectorError("Invalid experience scope")
    owner = values[f"{domain}_id"]
    if domain == "job" and scope != f"job/{owner}":
        raise VectorError("Invalid job scope")
    digest = sha256(text.encode()).hexdigest()
    if values["input_hash"] != digest:
        raise VectorError("Embedding input differs from the published digest")
    values.update(
        model_version=settings.dashscope_embedding_model,
        embedding_version=settings.vector_embedding_version,
        id=vector_id(domain, values["tenant_id"], owner, scope),
    )
    for name, value in values.items():
        kind = _FIELDS[domain][name]
        if isinstance(kind, int):
            valid = isinstance(value, str) and 0 < len(value.encode()) <= kind
        else:
            valid = type(value) is int and 0 <= value < 2**63
        if not valid:
            raise VectorError(f"Invalid {domain} vector field {name}")
    return values
