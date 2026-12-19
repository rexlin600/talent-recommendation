"""Review overlapping names within one directory. Persist decisions in the common audit log."""

import json
import logging
from collections import Counter, defaultdict
from itertools import islice
from typing import Literal
from uuid import NAMESPACE_URL, uuid5

import httpx
from pydantic import BaseModel, ConfigDict, Field
from sqlalchemy import select, text

from app.cli.bailian_cli import BailianClient
from app.common.util.knowledge_util import catalog_array
from app.common.util.resume_profile_util import redact_resume_text
from app.common.util.resume_text_util import resume_compact_key
from app.exception.errors import BusinessError
from app.exception.resume_errors import resume_conflict
from app.models.knowledge import CATALOGS
from app.models.knowledge import ops_kb_mapping_review_event as audit
from app.models.knowledge.catalog import HIERARCHIES
from app.prompts.knowledge import read_prompt
from app.services.knowledge.management import (
    _check_links,
    digest,
    receipt,
    write_changes,
)
from app.services.knowledge.mapping_catalog import catalog_transaction
from app.services.knowledge.model_review import MAX_GROUPS, public_word, review_timeout
from app.services.knowledge.term_groups import ACTOR

log = logging.getLogger(__name__)


class Opinion(BaseModel):
    """标准词对的独立审核意见。"""

    model_config = ConfigDict(extra="forbid", strict=True)
    pair: int
    action: Literal["keep", "related", "merge", "uncertain"] = Field(
        description="建议采取的审核动作"
    )
    reason: str = Field(description="本次判断的依据", min_length=1, max_length=192)


def _record(cat, row):
    spec = CATALOGS[cat]
    return {
        "reference": str(row[spec.reference]),
        "label": row[spec.label],
        "revision": row["catalog_revision"],
        "qualifier": row[spec.qualifier] if spec.qualifier else None,
        "parent": row.get("parent_code"),
    }


def _eligible(cat):
    columns = CATALOGS[cat].table.c
    return "state=1 AND is_deleted=0" + (
        " AND standard_code IS NULL" if "standard_code" in columns else ""
    )


def _pairs(c, cat):
    spec = CATALOGS[cat]
    cols = [spec.reference, spec.label, "aliases", "catalog_revision"]
    if "related_json" in spec.table.c:
        cols.append("related_json")
    if cat in HIERARCHIES:
        cols.append("parent_code")
    if spec.qualifier:
        cols.append(spec.qualifier)
    buckets = defaultdict(list)
    rows = c.execute(
        text(
            f"SELECT {','.join(cols)} FROM {spec.name} WHERE {_eligible(cat)} ORDER BY id"
        )
    ).mappings()
    for row in rows:
        item = _record(cat, row)
        # Do not pair two entities just because they both use a generic short alias.
        for k in {
            resume_compact_key(x)
            for x in (item["label"], *catalog_array(row["aliases"]))
            if isinstance(x, str)
        }:
            if len(k) >= 2:
                buckets[k].append((item, catalog_array(row.get("related_json"))))
    seen = set()
    for word, group in buckets.items():
        if len(group) < 2:
            continue
        for source, links in group:
            for target, back in group:
                a, b = source["reference"], target["reference"]
                if cat == "region" and source["parent"] != target["parent"]:
                    continue
                if a == b or (a, b) in seen or b in links or a in back:
                    continue
                if resume_compact_key(target["label"]) != word:
                    continue
                if source["qualifier"] != target["qualifier"]:
                    continue
                seen.update(((a, b), (b, a)))
                if source["parent"] == b or target["parent"] == a:
                    continue
                yield {"catalog": cat, "left": source, "right": target}


def candidates(c, catalog=None):
    r = audit.c
    done = set(
        c.scalars(
            select(r.request_hash).where(
                r.subject_type == "catalog",
                r.created_by == ACTOR,
                r.decision_source == "judge",
            )
        )
    )
    for cat in [catalog] if catalog else CATALOGS:
        for pair in _pairs(c, cat):
            if digest(pair) not in done:
                yield pair


def _opinions(client, model, stage, catalog, items):
    if not items:
        return {}
    raw, finish = client.chat_json(
        [
            {"role": "system", "content": read_prompt("catalog")},
            {
                "role": "user",
                "content": json.dumps(
                    {"catalog": catalog, "pairs": items},
                    ensure_ascii=False,
                    separators=(",", ":"),
                ),
            },
        ],
        model=model,
        max_tokens=300 + 150 * len(items),
        domain="knowledge",
        operation=stage,
    )
    if not raw or finish != "stop":
        raise ValueError("Incomplete catalog result")
    data = json.loads(raw)
    if (
        not isinstance(data, dict)
        or set(data) != {"opinions"}
        or not isinstance(data["opinions"], list)
    ):
        raise ValueError("Invalid pair envelope")
    scoped = defaultdict(list)
    for row in data["opinions"]:
        if isinstance(row, dict) and type(row.get("pair")) is int:
            scoped[row["pair"]].append(row)
    results = {}
    for item in items:
        i = item["pair"]
        if len(scoped[i]) != 1:
            continue
        try:
            v = Opinion.model_validate(scoped[i][0])
        except ValueError:
            continue
        if redact_resume_text(v.reason) == v.reason and "@" not in v.reason:
            results[i] = v
    return results


def _pair_result(pair, a, b):
    cat = pair["catalog"]
    if a.action == "keep":
        return "keep", a.reason
    if a.action == "merge":
        return "uncertain", "需人工确认等价合并及方向。" + a.reason
    if a.action == "uncertain" and b.action == "keep":
        return "keep", b.reason
    reason = f"初判 {a.action}，{a.reason}。复核 {b.action}，{b.reason}"
    if a.action != b.action:
        return "uncertain", reason
    columns = CATALOGS[cat].table.c
    if a.action == "related" and "related_json" not in columns:
        return "keep", reason + "。此词库不保存独立弱关联，两词保留独立。"
    # Entity identities, different branches and any expansion of hard gates require review.
    if a.action == "related" and (
        cat in {"region", "company", "school", "certificate"}
        or pair["left"]["parent"] != pair["right"]["parent"]
    ):
        return "uncertain", reason
    return a.action, reason


def adjudicate(settings, pairs):
    """Review one catalog. Only shared relationships need a second publication vote."""
    cat = pairs[0]["catalog"]
    requests, outcomes = [], {}
    for i, pair in enumerate(pairs, 1):
        if pair["catalog"] != cat:
            raise ValueError("Mixed knowledge catalogs")
        words = [pair[side]["label"] for side in ("left", "right")]
        if not all(public_word(cat, x) for x in words):
            outcomes[i] = ("uncertain", "名称需在本地核实")
        else:
            requests.append({"pair": i, "names": words})
    if not requests:
        return outcomes
    timeout = review_timeout(settings)
    with httpx.Client(timeout=timeout) as http:
        client = BailianClient(settings, http, timeout=timeout)
        first = _opinions(
            client, settings.knowledge_review_model, "judge", cat, requests
        )
        checks = [
            r
            for r in requests
            if r["pair"] in first
            and first[r["pair"]].action in {"related", "uncertain"}
        ]
        second = {}
        if (
            checks
            and settings.knowledge_review_model != settings.knowledge_verify_model
        ):
            try:
                second = _opinions(
                    client, settings.knowledge_verify_model, "verify", cat, checks
                )
            except (httpx.HTTPError, ValueError, TypeError, LookupError) as exc:
                log.warning("kb_catalog_verify_retry type=%s", type(exc).__name__)
        for i, a in first.items():
            if a.action in {"keep", "merge"} or i in second:
                outcomes[i] = _pair_result(pairs[i - 1], a, second.get(i))
    return outcomes


def _read_pair(c, pair, lock=False):
    cat = pair["catalog"]
    spec = CATALOGS[cat]
    sql = f"SELECT * FROM {spec.name} WHERE {_eligible(cat)} AND {spec.reference} IN :refs"
    if lock:
        sql += " FOR UPDATE"
    refs = tuple(pair[k]["reference"] for k in ("left", "right"))
    rows = {
        str(row[spec.reference]): row
        for row in c.execute(text(sql), {"refs": refs}).mappings()
    }
    return (
        rows
        if all(
            i in rows and _record(cat, rows[i]) == pair[k]
            for i, k in zip(refs, ("left", "right"), strict=True)
        )
        else None
    )


def _save(c, pair, action, reason, *, body=None, actor=ACTOR):
    cat = pair["catalog"]
    manual = body is not None
    key = digest(body.model_dump(mode="json")) if manual else digest(pair)
    request = (
        str(body.request_key) if manual else str(uuid5(NAMESPACE_URL, "kb-pair/" + key))
    )
    r = audit.c
    prior = (
        c.execute(
            select(audit).where(r.subject_type == "catalog", r.request_key == request)
        )
        .mappings()
        .first()
    )
    if prior:
        if prior["request_hash"] != key or prior["created_by"] != actor:
            raise resume_conflict("请求编号已使用")
        return prior["result"]
    columns = CATALOGS[cat].table.c
    if action == "related" and "related_json" not in columns:
        raise resume_conflict("此词库不保存独立的相关关系")
    if action == "merge" and "standard_code" not in columns:
        raise resume_conflict("此词库不支持归一合并，请核对标准词条及别名")
    rows = _read_pair(c, pair, True)
    if not rows:
        raise resume_conflict("词条已变化，请重新核对")
    a, b = (pair[k]["reference"] for k in ("left", "right"))
    if manual and body.reverse:
        a, b = b, a
    result = {"pair": pair, "source": a}
    if manual:
        if c.scalar(
            select(r.id)
            .where(
                r.subject_type == "catalog", r.result["resolved"].as_string() == body.id
            )
            .limit(1)
        ):
            raise resume_conflict("该问题已处理")
        result["resolved"] = body.id
    if action in ("related", "merge"):
        update = (
            {"standard_code": [b]}
            if action == "merge"
            else {"related_json": [*catalog_array(rows[a]["related_json"]), b]}
        )
        changes = _check_links(c, cat, a, rows[a], update)
        if not changes:
            raise resume_conflict("该关系已存在")
        result.update(write_changes(c, cat, a, rows[a], changes, actor))
    receipt(
        c,
        catalog=cat,
        action=action,
        target=b,
        source="manual" if manual else "judge",
        scope="catalog",
        actor=actor,
        reason=reason,
        result=result,
        request=request,
        fingerprint=key,
    )
    return result


def pending(c, query):
    r = audit.c
    resolved = set(
        c.scalars(
            select(r.result["resolved"].as_string()).where(
                r.subject_type == "catalog", r.decision_source == "manual"
            )
        )
    )
    stmt = select(r.id, r.result, r.reason).where(
        r.subject_type == "catalog", r.action == "uncertain"
    )
    if query.catalog:
        stmt = stmt.where(r.catalog == query.catalog)
    entries = []
    for row in c.execute(stmt.order_by(r.id.desc())):
        if str(row.id) in resolved:
            continue
        pair = row.result.get("pair")
        if pair and _read_pair(c, pair):
            entries.append(dict(id=str(row.id), reason=row.reason, **pair))
    return {
        "total": len(entries),
        "list": entries[query.offset : query.offset + query.page_size],
    }


def decide_pair(engine, body, actor):
    r = audit.c
    with engine.connect() as c:
        result = c.scalar(
            select(r.result).where(
                r.id == int(body.id),
                r.subject_type == "catalog",
                r.action == "uncertain",
            )
        )
    if not result or not (pair := result.get("pair")):
        raise resume_conflict("问题不存在")
    with engine.connect() as c, catalog_transaction(c, pair["catalog"]):
        return _save(c, pair, body.action, body.reason, body=body, actor=actor)


def review_next(engine, s, limit=None):
    if (
        s.knowledge_governance_mode == "off"
        or not s.knowledge_model_review_enabled
        or not s.dashscope_api_key
    ):
        return {}
    count = MAX_GROUPS if limit is None else min(limit, MAX_GROUPS)
    pairs = []
    with engine.connect() as c:
        for pair in islice(candidates(c), count):
            if pairs and pair["catalog"] != pairs[0]["catalog"]:
                break
            pairs.append(pair)
    if not pairs:
        return {}
    try:
        outcomes = adjudicate(s, pairs)
    except (httpx.HTTPError, ValueError, TypeError, LookupError) as exc:
        log.warning("kb_catalog_review_retry type=%s", type(exc).__name__)
        return {"pair_retry": len(pairs)}
    stats = Counter()
    for i, pair in enumerate(pairs, 1):
        if i not in outcomes:
            stats["pair_retry"] += 1
            continue
        action, reason = outcomes[i]
        if s.knowledge_governance_mode == "live":
            try:
                with engine.connect() as c, catalog_transaction(c, pair["catalog"]):
                    _save(c, pair, action, reason)
            except (ValueError, TypeError, LookupError, BusinessError) as exc:
                log.warning("kb_catalog_publish_retry type=%s", type(exc).__name__)
                stats["pair_retry"] += 1
                continue
        stats["pair_" + action] += 1
    return dict(stats)
