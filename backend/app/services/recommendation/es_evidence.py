"""Separate retrieval fields from version-bound matching evidence in ES."""

import base64
import binascii
import json
import zlib
from hashlib import sha256

from app.exception.error_codes import ErrorCode
from app.exception.errors import BusinessError
from app.services.recommendation.es_gates import GATE_FIELDS, gate_projection
from app.services.recommendation.es_windows import _mget

RANK_VERSION = 3
LIGHT_FIELDS = {
    **GATE_FIELDS,
    "proof_key": {"type": "keyword"},
    "rank_version": {"type": "integer"},
    "rank_input": {"type": "binary", "store": True, "doc_values": False},
}


def fingerprint(value):
    return sha256(
        json.dumps(
            value, ensure_ascii=False, sort_keys=True, separators=(",", ":")
        ).encode()
    ).hexdigest()


def _encode_rank_input(payload, snapshot):
    # Only the current evidence participates in compare_criteria. Preserve all
    # same-episode joins, exact source refs, intent options and temporal values.
    from app.services.talent.search.documents import _FACTS

    # Elide default-valued Pydantic fields, never the original quotes or
    # qualification levels. Loading the same typed schema restores defaults.
    facts = _FACTS.dump_python(snapshot, mode="json", exclude_defaults=True)
    groups = []
    for group in facts.get("feature_groups", []):
        items = [item for item in group.get("items", []) if not item.get("historical")]
        if items:
            groups.append(group | {"items": items})
    data = {
        k: payload[k]
        for k in (
            "tenant_id",
            "talent_id",
            "profile_version",
            "proof_key",
            "basics",
            "practices",
        )
    }
    data["facts"] = facts | {"feature_groups": groups}
    raw = json.dumps(data, ensure_ascii=False, separators=(",", ":")).encode()
    return base64.b64encode(zlib.compress(raw, 1)).decode("ascii")


def decode_rank_input(pointer):
    version = pointer.pop("rank_version", None)
    packet = pointer.pop("rank_input", None)
    if not packet or version != RANK_VERSION:
        return None
    try:
        source = json.loads(zlib.decompress(base64.b64decode(packet, validate=True)))
    except (binascii.Error, zlib.error, UnicodeError, json.JSONDecodeError):
        # A corrupt optional projection must not turn into a silent rejection.
        # read_proofs will still enforce the exact edition on the fallback.
        return None
    return consistent(source, pointer)


def split_talent(doc, today=None, *, templates=(), store_packet=True):
    """Link editions by content, including evidence-only edits and pending retries."""
    if not {"facts", "basics", "card"}.issubset(doc):
        return doc, None
    from app.services.recommendation.relevance import practice_projection
    from app.services.talent.search.documents import _FACTS

    light = dict(doc)
    facts = light.pop("facts")
    payload = {
        k: doc[k]
        for k in (
            "tenant_id",
            "talent_id",
            "profile_version",
            "generation",
            "source_key",
            "basics",
        )
        if k in doc
    }
    snapshot = _FACTS.validate_python(facts)
    payload.update(
        facts=facts,
        practices=practice_projection(snapshot),
        kb_evidence=light.pop("kb_evidence", {}),
    )
    light["proof_key"] = payload["proof_key"] = fingerprint(payload)
    if today is not None:
        light.update(
            gate_projection(
                snapshot, today, basics=doc.get("basics"), templates=templates
            )
        )
        light["rank_version"] = RANK_VERSION
        if store_packet:  # legacy projection used by pre-cutover readers
            light["rank_input"] = _encode_rank_input(payload, snapshot)
    return light, payload


def consistent(source, pointer):
    if (
        not source
        or source.get("tenant_id") != 0
        or any(
            source.get(k) != pointer.get(k)
            for k in ("talent_id", "profile_version", "proof_key")
        )
    ):
        # An incremental publication changed after the search snapshot. Never
        # silently drop that match, nor combine a new source with previous proof.
        raise BusinessError(ErrorCode.VERSION_CONFLICT, "人才资料已更新，请刷新推荐。")
    return source


def read_proofs(store, pointers):
    """Evidence and eligibility share one atomic, versioned talent document."""
    docs = _mget(store, store.talents, (p["talent_id"] for p in pointers))
    from app.services.talent.search import restore_facts

    return [
        restore_facts(consistent(docs.get(str(p["talent_id"])), p)) for p in pointers
    ]


# V2: the rank cache lives only in memory. The source-of-truth for its
# experience evidence is the same nested object used by lexical retrieval.
RANK_SOURCE = (
    "facts",
    "practices",
    "basics",
    "portrait.industry_durations",
    "portrait.facets",
    "experiences",
)


def prepare_rank_hit(hit):
    source = hit.get("_source") or {}
    if (
        "experiences" not in source
        or not source.get("active")
        or "rank_input" in hit.get("fields", {})
    ):
        return
    from app.services.talent.search import restore_facts
    from app.services.talent.search.documents import _FACTS

    try:
        payload = restore_facts(source)
        encoded = _encode_rank_input(payload, _FACTS.validate_python(payload["facts"]))
    except (TypeError, KeyError, ValueError):
        # Optional cache miss. Full, version-checked evidence will be read on demand.
        return
    hit.setdefault("fields", {})["rank_input"] = [encoded]
    # The bitmap only needs the proof manifest after the typed cache is built.
    for key in ("facts", "practices", "basics", "portrait"):
        source.pop(key, None)
    source["experiences"] = [
        {k: row.get(k) for k in ("scope_id", "kind", "input_hash", "input_state")}
        for row in source["experiences"]
    ]
