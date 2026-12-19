"""One-way, repeatable migration of existing SQL recommendation receipts.

Only the offline bootstrap calls this module. Each import uses a consistent
read-only source snapshot. Existing windows are never replaced. Old receipts
can be merged into an active ES pair without overwriting a newer decision.
"""

from collections import defaultdict

from elasticsearch import ConflictError
from elasticsearch.helpers import streaming_bulk
from sqlalchemy import and_, select

from app.common.enums.recommendation_enums import (
    RecommendationDecision,
    RecommendationStatus,
)
from app.common.util.datetime_util import api_time
from app.dao.job.published import visible_window_owner
from app.models.recommendation import (
    recommend_match,
    recommend_match_feedback,
    recommend_window,
    recommend_window_item,
)
from app.services.recommendation.candidates import _candidate_card, _window_item_details
from app.services.recommendation.es_windows import (
    _ATTEMPTS,
    _conflict,
    _mget,
    _pair,
    _snapshot_item,
    _versioned,
)
from app.services.recommendation.feedback import _feedback
from app.services.recommendation.rules import match_order


def _window_rows(connection, ids):
    i, m = recommend_window_item.c, recommend_match.c
    rows = (
        connection.execute(
            select(
                i.id.label("item_id"),
                i.window_id,
                i.position,
                i.recall_score,
                m.id.label("match_id"),
                m.job_id,
                m.talent_id,
                m.profile_version,
                m.score,
                m.reason_summary,
                m.score_detail,
            )
            .select_from(
                recommend_window_item.join(
                    recommend_match,
                    and_(
                        i.match_id == m.id,
                        i.talent_id == m.talent_id,
                        i.profile_version == m.profile_version,
                    ),
                )
            )
            .where(
                i.window_id.in_(ids),
                i.decision == RecommendationDecision.ELIGIBLE,
                m.is_deleted == 0,
                m.status != RecommendationStatus.EXPIRED,
            )
        )
        .mappings()
        .all()
    )
    items = _window_item_details(connection, [row["item_id"] for row in rows])
    grouped = defaultdict(list)
    for row in rows:
        grouped[row["window_id"], row["job_id"]].append(row)
    return grouped, items


def _snapshot(rows, details, complete):
    seats, reserve = [], []
    # Preserve actual admission positions. Never sort old, already displayed
    # seats with today's ranking rules.
    for row in rows:
        if row["position"]:
            seats.append(row)
        else:
            reserve.append(dict(row, position=0))

    def snapshot(row):
        item = _candidate_card(row, (None, None), details.get(row["item_id"]), [])
        return _snapshot_item(item)

    return {
        "scan_complete": bool(complete),
        "items": [snapshot(row) for row in sorted(seats, key=lambda r: r["position"])],
        "reserve": [snapshot(row) for row in sorted(reserve, key=match_order)],
    }


def _history_documents(connection, store=None):
    w = recommend_window.c
    cursor = 0
    while True:
        windows = (
            connection.execute(
                select(recommend_window)
                .where(
                    w.id > cursor,
                    w.is_deleted == 0,
                    w.scope_hash.is_(None),
                    visible_window_owner(w.job_id),
                )
                .order_by(w.id)
                .limit(20)
            )
            .mappings()
            .all()
        )
        if not windows:
            break
        cursor = windows[-1]["id"]
        if store is not None:
            existing = _mget(
                store, store.windows, [row["id"] for row in windows], fields=["id"]
            )
            windows = [row for row in windows if str(row["id"]) not in existing]
            if not windows:
                continue
        grouped, details = _window_rows(connection, [row["id"] for row in windows])
        for window in windows:
            rows = grouped[window["id"], window["job_id"]]
            yield {
                "id": window["id"],
                "job_id": window["job_id"],
                "title": window["job_title"] or f"历史岗位 #{window['job_id']}",
                "facts_token": window["job_facts_token"],
                "portrait_token": window["job_portrait_token"],
                "model_version": window["model_version"],
                "facet_version": window["facet_version"],
                "lexicon_version": window["lexicon_version"],
                "assessed_on": window["assessed_on"].isoformat()
                if window["assessed_on"]
                else None,
                "created_at": api_time(window["created_at"]).isoformat(),
                "created_by": window["created_by"],
                "replacement_window_id": window["replacement_window_id"],
                "live": window["window_size"] == 500,
                "size": window["window_size"],
                "snapshot": _snapshot(rows, details, window["scan_complete"]),
            }


def _decisions(connection):
    m, w, i, f = (
        t.c
        for t in (
            recommend_match,
            recommend_window,
            recommend_window_item,
            recommend_match_feedback,
        )
    )
    pairs = {}

    def pair(row):
        return pairs.setdefault(
            _pair(row["job_id"], row["talent_id"]),
            {
                "job_id": row["job_id"],
                "talent_id": row["talent_id"],
                "receipts": [],
            },
        )

    # Historical matches can have a latest verdict and no per-window receipt.
    for row in connection.execute(
        select(m.job_id, m.talent_id, m.fit_verdict, m.reviewed_at)
        .where(
            m.is_deleted == 0,
            m.calc_key.is_(None),
            m.fit_verdict.is_not(None),
            visible_window_owner(m.job_id),
        )
        .order_by(m.reviewed_at, m.id)
    ).mappings():
        pair(row).update(
            verdict=row["fit_verdict"],
            reviewed_at=api_time(row["reviewed_at"]).isoformat()
            if row["reviewed_at"]
            else None,
        )
    rows = connection.execute(
        select(recommend_match_feedback, w.job_id, i.talent_id, i.window_id, i.match_id)
        .select_from(
            recommend_match_feedback.join(
                recommend_window_item, i.id == f.window_item_id
            )
            .join(recommend_window, w.id == i.window_id)
            .join(
                recommend_match,
                and_(
                    m.id == i.match_id, m.job_id == w.job_id, m.talent_id == i.talent_id
                ),
            )
        )
        .where(
            w.is_deleted == 0,
            w.scope_hash.is_(None),
            m.is_deleted == 0,
            i.position > 0,
            i.decision == RecommendationDecision.ELIGIBLE,
            visible_window_owner(w.job_id),
        )
        .order_by(f.id)
    ).mappings()
    for row in rows:
        pair(row)["receipts"].append(
            {
                "window_id": row["window_id"],
                "match_id": str(row["match_id"]),
                "request_key": row["request_key"],
                "actor": row["created_by"],
                "feedback": _feedback(row).model_dump(mode="json"),
            }
        )
    return pairs


def _merge(store, key, source):
    for _ in range(_ATTEMPTS):
        current, version = _versioned(store, store.feedback, key)
        try:
            if current is None:
                store.client.create(index=store.feedback, id=key, document=source)
                return len(source["receipts"]), 1
            seen = {(r["window_id"], r["request_key"]) for r in current["receipts"]}
            missing = [
                entry
                for entry in source["receipts"]
                if (entry["window_id"], entry["request_key"]) not in seen
            ]
            if not missing and (
                source.get("verdict") is None or current.get("verdict") is not None
            ):
                return 0, 0
            combined = source | current | {"receipts": missing + current["receipts"]}
            store.client.index(
                index=store.feedback, id=key, document=combined, **version
            )
            return len(missing), 1
        except ConflictError:
            continue
    raise _conflict()


def migrate_history(engine, store):
    inserted = receipts = pairs = 0
    with engine.connect().execution_options(isolation_level="REPEATABLE READ") as conn:
        conn.exec_driver_sql("START TRANSACTION WITH CONSISTENT SNAPSHOT, READ ONLY")
        actions = (
            {
                "_op_type": "create",
                "_index": store.windows,
                "_id": str(doc["id"]),
                "_source": doc,
            }
            for doc in _history_documents(conn, store)
        )
        for ok, item in streaming_bulk(
            store.client,
            actions,
            chunk_size=20,
            max_chunk_bytes=8 * 1024 * 1024,
            raise_on_error=False,
        ):
            if ok:
                inserted += 1
            elif item["create"]["status"] != 409:
                raise RuntimeError("推荐窗口导入失败，请检查索引结构与服务状态")
        decisions = _decisions(conn)
    for key, doc in decisions.items():
        count, changed = _merge(store, key, doc)
        receipts += count
        pairs += changed
    store.client.indices.refresh(index=[store.windows, store.feedback])
    return {
        "imported_windows": inserted,
        "imported_feedback": receipts,
        "updated_pairs": pairs,
    }
