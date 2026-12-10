"""Optional DashVector projection and retrieval of published occupational labels."""

import re
from collections import defaultdict
from concurrent.futures import ThreadPoolExecutor
from hashlib import sha256
from itertools import zip_longest
from math import isfinite

import httpx

from app.cli.bailian_cli import BailianClient
from app.cli.dashvector_cli import collection_endpoint
from app.common.constants.validation_constants import MAX_SIGNED_ID
from app.common.util.credential_privacy import mask_credential_identifiers
from app.common.util.resume_contact_mask import ResumeContactMask
from app.exception.errors import MissingSetting

_MAX_SLOTS = 8
_MAX_LABELS = 12
_MAX_QUERIES = 4
_MAX_TOPK = 100
_TIMEOUT = 4
_NAMESPACE = re.compile(r"[a-z][a-z0-9_-]{0,95}")
_SCOPE = re.compile(
    r"(?P<resume>[0-9]{1,19})/resume_(?:work|project)_experience/[0-9]{1,19}"
)
_CATEGORIES = {
    "industry": "行业",
    "position": "岗位",
    "function": "职能",
    "skill": "技能",
    "experience": "经历",
    "major": "专业",
    "language": "语言",
    "certificate": "资质",
}
_RELATIONS = {
    "work_industry": "任职行业",
    "direct_business": "实际业务",
    "employer_industry": "雇主行业",
    "customer_industry": "客户行业",
    "project_context": "项目场景",
    "stated_role": "任职角色",
    "owned_role": "本人职责",
    "assisted_role": "协助职责",
    "practiced_skill": "本人实践",
    "team_environment": "团队环境",
    "self_reported_skill": "自述技能",
}
_METADATA = (
    "namespace",
    "embeddingKey",
    "talentId",
    "profileVersion",
    "generationKey",
    "scopeKey",
    "resumeId",
    "resumeRevision",
    "sourceResumeId",
)
_MASK = ResumeContactMask([])
_PRIVATE = re.compile(
    r"https?://|(?:姓名|住址|身份证|出生日期|性别|民族|婚姻|手机号|联系方式)\s*[:：]",
    re.IGNORECASE,
)
_REMOTE_ERRORS = (
    httpx.HTTPError,
    MissingSetting,
    ValueError,
    TypeError,
    KeyError,
    OverflowError,
)


class VectorProjectionError(RuntimeError):
    """The optional vector index could not apply a publish or withdrawal."""


def _services(settings):
    namespace = settings.recommendation_es_index
    if not namespace or not _NAMESPACE.fullmatch(namespace):
        raise MissingSetting("RECOMMENDATION_ES_INDEX")
    if not settings.dashvector_collection:
        raise MissingSetting("DASHVECTOR_COLLECTION")
    endpoint, headers = collection_endpoint(settings)
    embedding_key = sha256(
        f"{settings.dashscope_embedding_model}:{settings.dashscope_embedding_dimension}".encode()
    ).hexdigest()[:24]
    model_settings = settings.model_copy(
        update={
            "dashscope_timeout_seconds": min(
                settings.dashscope_timeout_seconds, _TIMEOUT
            )
        }
    )
    return namespace, embedding_key, model_settings, endpoint, headers


def safe_recall_label(value, *, maximum=100):
    if not isinstance(value, str):
        return ""
    text = " ".join(value.split())
    if (
        not text
        or len(text) > maximum
        or _PRIVATE.search(text)
        or "****" in text
        or mask_credential_identifiers(_MASK.text(text)) != text
    ):
        return ""
    return text


def _fragments(document):
    groups = defaultdict(dict)
    primary = str(document["resume_id"])
    for signal in document["signals"]:
        scope = signal["scope"]
        match = _SCOPE.fullmatch(scope) if isinstance(scope, str) else None
        if scope != "talent" and not match:
            continue
        catalog, _, code = signal["concept"].partition(":")
        if catalog not in _CATEGORIES or not code:
            continue
        label = safe_recall_label(signal["label"])
        if not label:
            continue
        category = _RELATIONS.get(signal["relation"], _CATEGORIES[catalog])
        fragment = f"{category}：{label}"
        groups[scope].setdefault(fragment, None)

    # Keep source fragments separate. Primary-resume experiences get first use of the slots.
    scopes = sorted(
        groups,
        key=lambda scope: (scope == "talent", not scope.startswith(f"{primary}/")),
    )
    return [
        (scope, "；".join(list(groups[scope])[:_MAX_LABELS]))
        for scope in scopes[:_MAX_SLOTS]
    ]


def _slot_id(namespace, owner, slot):
    return sha256(f"{namespace}:{owner}:{slot}".encode()).hexdigest()


def _operation(client, method, url, headers, payload):
    response = client.request(method, url, headers=headers, json=payload)
    response.raise_for_status()
    result = response.json()
    if (
        not isinstance(result, dict)
        or type(result.get("code")) is not int
        or result["code"] != 0
    ):
        raise VectorProjectionError("DashVector operation failed")
    return result


def _check_upsert(result):
    # Some deployments return per-document statuses in addition to the overall code.
    output = result.get("output")
    if output is not None and (
        not isinstance(output, list)
        or any(not isinstance(item, dict) or item.get("code") != 0 for item in output)
    ):
        raise VectorProjectionError("DashVector did not upsert every document")


def sync_vector(settings, document, *, transport=None):
    """Apply the owner's projection to a bounded set of stable vector slots."""
    if not settings.recommendation_vector_enabled:
        return
    try:
        namespace, embedding_key, model_settings, endpoint, headers = _services(
            settings
        )
        ids = [
            _slot_id(namespace, document["talent_id"], slot)
            for slot in range(_MAX_SLOTS)
        ]
        fragments = _fragments(document) if document["active"] else []
        with httpx.Client(
            timeout=_TIMEOUT, trust_env=False, transport=transport
        ) as client:
            if fragments:
                vectors = BailianClient(model_settings, client).embed_many(
                    [text for _, text in fragments], text_type="document"
                )
                docs = []
                for identifier, (scope, _text), vector in zip(ids, fragments, vectors):
                    resume = str(document["resume_id"])
                    source_resume = (
                        resume if scope == "talent" else scope.split("/", 1)[0]
                    )
                    docs.append(
                        {
                            "id": identifier,
                            "vector": vector,
                            "fields": {
                                "namespace": namespace,
                                "embeddingKey": embedding_key,
                                "talentId": str(document["talent_id"]),
                                "profileVersion": str(document["profile_version"]),
                                "generationKey": str(document["generation"]),
                                "scopeKey": scope,
                                "resumeId": resume,
                                "resumeRevision": str(document["resume_revision"]),
                                "sourceResumeId": source_resume,
                            },
                        }
                    )
                _check_upsert(
                    _operation(
                        client,
                        "POST",
                        f"{endpoint}/docs/upsert",
                        headers,
                        {"docs": docs},
                    )
                )
            if len(fragments) < _MAX_SLOTS:
                _operation(
                    client,
                    "DELETE",
                    f"{endpoint}/docs",
                    headers,
                    {"ids": ids[len(fragments) :]},
                )
    except _REMOTE_ERRORS as error:
        raise VectorProjectionError(
            "Unable to refresh recommendation vectors"
        ) from error


def _integer(value, *, maximum, allow_zero=False):
    if type(value) is int:
        number = value
    elif isinstance(value, str) and re.fullmatch(r"[0-9]{1,20}", value):
        number = int(value)
    else:
        raise ValueError("Invalid DashVector identifier")
    if not int(not allow_zero) <= number <= maximum:
        raise ValueError("DashVector identifier is out of range")
    return number


def _match(hit, namespace, embedding_key):
    if not isinstance(hit, dict) or not isinstance(fields := hit.get("fields"), dict):
        return None
    if (
        fields.get("namespace") != namespace
        or fields.get("embeddingKey") != embedding_key
    ):
        return None
    scope = fields.get("scopeKey")
    if not isinstance(scope, str) or not (scope == "talent" or _SCOPE.fullmatch(scope)):
        return None
    score = hit.get("score")
    if type(score) not in (int, float) or not isfinite(score):
        return None
    try:
        keys = {
            "talent_id": _integer(fields["talentId"], maximum=MAX_SIGNED_ID),
            "profile_version": _integer(fields["profileVersion"], maximum=2**32 - 1),
            "generation": _integer(fields["generationKey"], maximum=2**64 - 1),
            "resume_id": _integer(fields["resumeId"], maximum=MAX_SIGNED_ID),
            "resume_revision": _integer(
                fields["resumeRevision"], maximum=2**32 - 1, allow_zero=True
            ),
            "source_resume_id": _integer(fields["sourceResumeId"], maximum=MAX_SIGNED_ID),
        }
    except (ValueError, KeyError):
        return None
    scoped_resume = (
        keys["resume_id"] if scope == "talent" else int(scope.split("/", 1)[0])
    )
    if scoped_resume != keys["source_resume_id"]:
        return None
    return keys | {"scope_key": scope, "score": score, "channel": "vector"}


def _query(client, endpoint, headers, vector, limit, namespace, embedding_key):
    payload = {
        "vector": vector,
        "topk": limit,
        "filter": f"namespace = '{namespace}' and embeddingKey = '{embedding_key}'",
        "output_fields": list(_METADATA),
    }
    try:
        result = _operation(client, "POST", f"{endpoint}/query", headers, payload)
    except (*_REMOTE_ERRORS, VectorProjectionError):
        return []
    output = result.get("output")
    if not isinstance(output, list):
        return []
    return [
        match
        for hit in output[:limit]
        if (match := _match(hit, namespace, embedding_key)) is not None
    ]


def vector_candidates(settings, terms, limit=60, *, transport=None):
    """Find versioned hints. The caller verifies each owner and generation in MySQL."""
    if not settings.recommendation_vector_enabled or limit <= 0:
        return []
    queries = list(
        dict.fromkeys(
            label for term in terms if (label := safe_recall_label(term, maximum=160))
        )
    )[:_MAX_QUERIES]
    if not queries:
        return []
    limit = min(limit, _MAX_TOPK)
    try:
        namespace, embedding_key, model_settings, endpoint, headers = _services(
            settings
        )
        with httpx.Client(
            timeout=_TIMEOUT, trust_env=False, transport=transport
        ) as client:
            vectors = BailianClient(model_settings, client).embed_many(
                queries, text_type="query"
            )
            with ThreadPoolExecutor(max_workers=len(vectors)) as pool:
                responses = [
                    pool.submit(
                        _query,
                        client,
                        endpoint,
                        headers,
                        vector,
                        limit,
                        namespace,
                        embedding_key,
                    )
                    for vector in vectors
                ]
                groups = [request.result() for request in responses]
    except _REMOTE_ERRORS:
        return []
    owners = {}
    for neighboring in zip_longest(*groups):
        for match in filter(None, neighboring):
            owner = match["talent_id"]
            previous = owners.get(owner)
            if previous is None or previous["generation"] < match["generation"]:
                owners[owner] = match
    return list(owners.values())[:limit]
