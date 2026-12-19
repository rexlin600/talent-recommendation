"""Closed, retrieval-only Milvus contracts shared by both publishers."""

import json
from calendar import monthrange
from datetime import date, datetime
from hashlib import sha256
from typing import Literal

from app.common.constants.database_constants import DATABASE_TIME_ZONE
from app.common.util.region_util import city_scope_code
from app.common.util.work_duration import possible_work_months, year_month

Domain = Literal["talent", "job"]
MAX_SOURCE_BYTES = 65535
# Conservatively cap the UTF-8 byte count without a provider tokenizer.
MAX_TEXT_BYTES = 8192
MAX_EXPANSION_BYTES = 4096
CONTENT_VERSION = "whole_v4"
MAX_REGIONS = 64
KEY_PART_LENGTH = 32
SOURCE = {"talent": "resume_id", "job": "job_id"}


class VectorError(RuntimeError):
    """Safe, actionable publication or search failure without source text."""


_COLLECTION_DESCRIPTIONS = {
    "talent": "人才经历向量，每段有效任职或项目一条，用于按岗位召回相似经历。",
    "job": "岗位向量，每个有效岗位一条，用于按招聘硬性条件筛选并检索相似经历。",
}
_EDUCATION_CODES = "0 初中及以下，1 高中或中专，2 大专，3 本科，4 硕士，5 博士"

_EXPANSION = (
    MAX_EXPANSION_BYTES,
    "独立的知识库辅助检索文本，无扩展时为空串，不参与主向量编码或资格核验",
)
AUXILIARY_FIELDS = frozenset({"source_content", "expanded_content"})

# Keep each field's type (or VARCHAR byte limit) and Milvus description together.
_FIELDS = {
    "talent": {
        "id": (64, "经历向量主键，由来源简历、经历类型、经历记录及向量输入生成"),
        "gender_code": ("INT32", "人才性别，1 男，2 女，未知时为空"),
        "source_content": (
            MAX_SOURCE_BYTES,
            "当前任职或项目对应的简历原文片段，仅遮蔽隐私，无法核对或超长时为空串",
        ),
        "content": (
            MAX_TEXT_BYTES,
            "生成经历向量的脱敏原文片段，来自同一段已采纳任职或项目，不含词库扩展",
        ),
        "expanded_content": _EXPANSION,
        "embedding": (
            "FLOAT_VECTOR",
            "由 content 生成的经历向量，按余弦相似度与岗位向量匹配",
        ),
        "resume_id": ("INT64", "该段经历的来源简历 ID，可指向主简历或已采纳的补充简历"),
        "experience_id": (
            "INT64",
            "来源简历中任职或项目记录的 ID，结合 scope_type 定位原始经历",
        ),
        "scope_type": (16, "经历类型，work 表示任职，project 表示项目"),
        "birth_year": ("INT32", "出生年份，结合出生月份和查询日期计算周岁，未知时为空"),
        "birth_month": ("INT32", "出生月份，取值 1 至 12，仅知出生年份时为空"),
        "current_city_codes": (
            "ARRAY",
            "现居地所属城市编码，区县归入上级城市，省直辖县级行政区保留原编码",
        ),
        "expected_city_codes": (
            "ARRAY",
            "有效求职意向中的期望城市编码，区县归入所属城市后去重",
        ),
        "city_complete": (
            "BOOL",
            "现居地和期望城市均可核对时为真，为假时不按城市排除候选人",
        ),
        "education_level": (
            "INT32",
            f"已取得的最高学历，{_EDUCATION_CODES}，未知时为空",
        ),
        "work_months": (
            "INT32",
            "截至工作经历确认日，合并任职区间后的累计整月数，各段经历共用，未知时为空",
        ),
        "ongoing_confirmed_ym": (
            "INT32",
            "主简历最近确认仍在职的年月（YYYYMM），无在职记录时为空，仅用于放宽待核实的工龄下限",
        ),
    },
    "job": {
        "id": (64, "岗位向量主键，由岗位 ID 和向量输入生成"),
        "gender_code": ("INT32", "岗位明确要求的性别，1 男，2 女，不限时为空"),
        "source_content": (
            MAX_SOURCE_BYTES,
            "已确认岗位对应的 JD 原文，仅遮蔽隐私，无法核对或超长时为空串",
        ),
        "content": (
            MAX_TEXT_BYTES,
            "生成查询向量的岗位脱敏原文片段，允许仅有明确职位名，不含词库扩展",
        ),
        "expanded_content": _EXPANSION,
        "embedding": (
            "FLOAT_VECTOR",
            "由 content 生成的岗位查询向量，按余弦相似度检索人才经历",
        ),
        "job_id": ("INT64", "该向量对应的岗位 ID，用于回查岗位档案"),
        "min_age": ("INT32", "最低年龄要求，按周岁计算，含下限，不限时为空"),
        "max_age": ("INT32", "最高年龄要求，按周岁计算，含上限，不限时为空"),
        "city_codes": (
            "ARRAY",
            "可选工作城市编码，现居地或期望地属于任一城市即可，空数组表示不按城市预筛",
        ),
        "min_education_level": (
            "INT32",
            f"最低学历要求，{_EDUCATION_CODES}，不限时为空",
        ),
        "min_work_months": ("INT32", "最低工作年限，单位为月，含下限，不限时为空"),
        "max_work_months": (
            "INT32",
            "最高工作年限，单位为月，含上限，可放宽或不限时为空",
        ),
    },
}


def _key(parts):
    return sha256(json.dumps(parts, separators=(",", ":")).encode()).hexdigest()[
        :KEY_PART_LENGTH
    ]


def source_key(domain: Domain, row: dict) -> tuple:
    if domain == "job":
        return (row["job_id"],)
    return (row["resume_id"], row["scope_type"], row["experience_id"])


def embedding_model(settings) -> str:
    if getattr(settings, "vector_local_bge_dir", None) is not None:
        return "local:bge-large-zh-v1.5:49277b15:7dfbf196:cls-512-v1"
    return settings.dashscope_embedding_model


def vector_id(settings, domain: Domain, row: dict, digest: str) -> str:
    """Index reusable inputs by prefix. The suffix distinguishes equal-text sources."""
    prefix = _key(
        [
            domain,
            embedding_model(settings),
            # An old environment override must never make a mixed KB/source
            # vector eligible under the source-only contract.
            CONTENT_VERSION,
            settings.vector_embedding_version,
            digest,
        ]
    )
    return prefix + _key(source_key(domain, row))


def field_names(domain: Domain, *, include_embedding: bool = False) -> list[str]:
    return [
        field for field in _FIELDS[domain] if include_embedding or field != "embedding"
    ]


def search_params(domain: Domain, settings, limit):
    params = {"metric_type": "COSINE"}
    if domain == "talent" and settings.milvus_talent_index == "HNSW":
        params["params"] = {"ef": max(settings.milvus_hnsw_ef, limit)}
    if domain == "talent" and settings.milvus_talent_index == "IVF_FLAT":
        params["params"] = {
            "nprobe": min(settings.milvus_ivf_nprobe, settings.milvus_ivf_nlist)
        }
    return params


def indexes(domain: Domain, settings=None) -> dict:
    kind = settings.milvus_talent_index if settings and domain == "talent" else "FLAT"
    vector = {"index_type": kind, "metric_type": "COSINE"}
    if kind == "HNSW":
        vector["params"] = {
            "M": settings.milvus_hnsw_m,
            "efConstruction": settings.milvus_hnsw_ef_construction,
        }
    elif kind == "IVF_FLAT":
        vector["params"] = {"nlist": settings.milvus_ivf_nlist}
    return {
        "embedding": vector,
        **{
            name: {"index_type": "INVERTED"}
            for name in _FIELDS[domain]
            if name
            not in {"id", "embedding", "content", "experience_id", *AUXILIARY_FIELDS}
        },
    }


def collection_schema(domain: Domain, dimension: int):
    from pymilvus import DataType, MilvusClient

    schema = MilvusClient.create_schema(
        auto_id=False,
        enable_dynamic_field=False,
        description=_COLLECTION_DESCRIPTIONS[domain],
    )
    for name, (kind, description) in _FIELDS[domain].items():
        if isinstance(kind, int):
            dtype = DataType.VARCHAR
            args = {"max_length": kind}
        elif kind == "ARRAY":
            dtype = DataType.ARRAY
            args = {"element_type": DataType.INT32, "max_capacity": MAX_REGIONS}
        else:
            dtype = DataType[kind]
            args = {"dim": dimension} if kind == "FLOAT_VECTOR" else {}
        schema.add_field(
            name,
            dtype,
            description=description,
            is_primary=name == "id",
            nullable=kind == "INT32",
            **args,
        )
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
            or live.get("element_type") != field.get("element_type")
            or bool(live.get("is_primary")) != (name == "id")
            or bool(live.get("nullable")) != bool(field.get("nullable"))
            or any(
                str(live.get("params", {}).get(k)) != str(v)
                for k, v in field.get("params", {}).items()
            )
        ):
            raise VectorError(f"Incompatible {domain} vector field {name}")


def _valid(kind, value):
    if kind == "BOOL":
        return type(value) is bool
    if kind == "ARRAY":
        return (
            isinstance(value, list)
            and len(value) <= MAX_REGIONS
            and all(type(v) is int and 100000 <= v <= 999999 for v in value)
        )
    if kind == "INT32":
        return value is None or (type(value) is int and 0 <= value < 2**31)
    if isinstance(kind, int):
        return isinstance(value, str) and 0 < len(value.encode()) <= kind
    return type(value) is int and 0 <= value < 2**63


def _normalized_conditions(domain, fields):
    """Use the same city keys on raw Milvus writes and queries in both directions."""
    fields = fields.copy()
    for key, (kind, _) in _FIELDS[domain].items():
        if (
            kind in ("INT32", "ARRAY", "BOOL")
            and key in fields
            and not _valid(kind, fields[key])
        ):
            raise VectorError(f"Invalid {domain} filter field {key}")
        if kind == "ARRAY" and fields.get(key):
            cities = {city_scope_code(str(code)) for code in fields[key]}
            # A province alone cannot safely narrow a set of alternatives.
            if None in cities:
                fields[key] = []
                if domain == "talent":
                    fields["city_complete"] = False
            else:
                fields[key] = sorted(int(city) for city in cities)
    if fields.get("gender_code") not in (None, 1, 2):
        raise VectorError("Invalid gender code")
    if domain == "talent":
        if fields.get("city_complete") and not (
            fields.get("current_city_codes") and fields.get("expected_city_codes")
        ):
            raise VectorError("Incomplete city evidence")
        year, month = fields.get("birth_year"), fields.get("birth_month")
        if year is not None and not 1 <= year <= 9999:
            raise VectorError("Invalid birth year")
        if month is not None and (year is None or not 1 <= month <= 12):
            raise VectorError("Invalid birth month")
        if (ym := fields.get("ongoing_confirmed_ym")) is not None and not (
            1 <= ym // 100 <= 9999 and 1 <= ym % 100 <= 12
        ):
            raise VectorError("Invalid work confirmation month")
    return fields


def prepare_row(settings, domain: Domain, row: dict) -> dict:
    """Validate the entire business projection before requesting an embedding."""
    values = {name: row.get(name) for name in field_names(domain)}
    for key, (kind, _) in _FIELDS[domain].items():
        if kind == "ARRAY":
            values[key] = row.get(key, [])
        elif kind == "BOOL":
            values[key] = row.get(key, False)
        elif key in AUXILIARY_FIELDS:
            values[key] = row.get(key, "")
    text = values["content"]
    if not isinstance(text, str) or not text.strip():
        raise VectorError("Missing vector input")
    if domain == "talent" and values["scope_type"] not in ("work", "project"):
        raise VectorError("Invalid experience type")
    values = _normalized_conditions(domain, values)
    for name, (kind, _) in _FIELDS[domain].items():
        if (
            name != "id"
            and not (name in AUXILIARY_FIELDS and values[name] == "")
            and (kind == "INT64" or isinstance(kind, int))
            and not _valid(kind, values[name])
        ):
            raise VectorError(f"Invalid {domain} vector field {name}")
    values["id"] = vector_id(
        settings, domain, values, sha256(text.encode()).hexdigest()
    )
    return values


def _age_filters(domain, fields, today):
    """Use all possible birthdays in the reported month (or year if absent)."""
    if domain == "talent":
        minimum, maximum = fields.get("min_age"), fields.get("max_age")
        if minimum is not None:
            year = today.year - minimum
            yield (
                f"(birth_year is null or birth_year < {year} or "
                f"(birth_year == {year} and (birth_month is null or birth_month <= {today.month})))"
            )
        if maximum is not None:
            year = today.year - maximum - 1
            # A person born later this month may still be young enough.
            first_month = today.month + int(
                today.day >= monthrange(year, today.month)[1]
            )
            if first_month > 12:
                yield f"(birth_year is null or birth_year > {year})"
            else:
                yield (
                    f"(birth_year is null or birth_year > {year} or "
                    f"(birth_year == {year} and (birth_month is null or birth_month >= {first_month})))"
                )
    elif (year := fields.get("birth_year")) is not None:
        month = fields.get("birth_month")
        oldest = today.year - year - int((month or 1) > today.month)
        latest = (month or 12, monthrange(year, month or 12)[1])
        youngest = today.year - year - int(latest > (today.month, today.day))
        yield f"(min_age is null or min_age <= {oldest})"
        yield f"(max_age is null or max_age >= {youngest})"


def _city_filters(domain, fields):
    if domain == "talent":
        if codes := fields.get("city_codes"):
            yield (
                "(city_complete == false or "
                f"array_contains_any(current_city_codes, {json.dumps(codes)}) or "
                f"array_contains_any(expected_city_codes, {json.dumps(codes)}))"
            )
    else:
        current = fields.get("current_city_codes", [])
        if (
            fields.get("city_complete")
            and current
            and fields.get("expected_city_codes")
        ):
            codes = sorted(set(current + fields["expected_city_codes"]))
            yield (
                "(array_length(city_codes) == 0 or "
                f"array_contains_any(city_codes, {json.dumps(codes)}))"
            )


def prefilter(domain: Domain, conditions: dict, *, as_of: date | None = None) -> str:
    """Exclude only known hard conflicts before similarity ranking."""
    source = "job" if domain == "talent" else "talent"
    conditions = _normalized_conditions(source, conditions)
    today = as_of or datetime.now(DATABASE_TIME_ZONE).date()
    bounds = (
        (
            ("education_level", ">=", "min_education_level"),
            ("work_months", ">=", "min_work_months"),
            ("work_months", "<=", "max_work_months"),
        )
        if domain == "talent"
        else (
            ("min_education_level", "<=", "education_level"),
            ("min_work_months", "<=", "work_months"),
            ("max_work_months", ">=", "work_months"),
        )
    )
    clauses = []
    if (gender := conditions.get("gender_code")) is not None:
        clauses.append(f"(gender_code is null or gender_code == {gender})")
    for field, op, key in bounds:
        if (value := conditions.get(key)) is not None:
            extra = ""
            if key == "min_work_months" and value:
                extra = f" or ongoing_confirmed_ym < {year_month(today)}"
            elif field == "min_work_months":
                value = possible_work_months(
                    value, conditions.get("ongoing_confirmed_ym"), today
                )
            clauses.append(f"({field} is null or {field} {op} {value}{extra})")
    clauses.extend(_age_filters(domain, conditions, today))
    clauses.extend(_city_filters(domain, conditions))
    return " and ".join(clauses)
