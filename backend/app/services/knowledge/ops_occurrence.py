"""Maintain the decision snapshot on its canonical occurrence, in the source transaction."""

from collections import defaultdict

from sqlalchemy import and_, bindparam, case, or_, select, tuple_, update

from app.models.knowledge import CATALOGS
from app.models.knowledge import mapping_occurrence as locator
from app.models.knowledge import mapping_review_event as review
from app.services.knowledge.source_review_routing import (
    automatic_mention,
    protected_business_source,
)


def status_for_queries():
    """Derive display routing from the canonical occurrence, not its mirror."""
    state = locator.c.status
    # Current drafts go through automatic review. Catalog-only approvals and
    # rejections still require an explicit versioned decision for old mentions.
    return case(
        (
            and_(
                state == "pending",
                locator.c.catalog == "skill",
                locator.c.path.startswith("mention."),
                ~automatic_mention(),
            ),
            "manual",
        ),
        (and_(state == "pending", protected_business_source()), "manual"),
        (state == "deferred", "manual"),
        else_=state,
    )


def available_for_queries():
    return locator.c.is_active.is_(True)


def status_filter(value):
    if value == "manual":
        return status_for_queries().in_(("manual", "deferred"))
    return status_for_queries() == value


def _label_lookup(c, locators):
    by_catalog = defaultdict(set)
    for row in locators:
        if row["reference"] and row["catalog"] in CATALOGS:
            by_catalog[row["catalog"]].add(str(row["reference"]))
    result = {}
    for name, refs in by_catalog.items():
        spec = CATALOGS[name]
        key = spec.table.c[spec.reference]
        if spec.reference == "id":
            refs = {
                int(ref)
                for ref in refs
                if ref.isascii() and ref.isdecimal() and int(ref) < 2**63
            }
        if not refs:
            continue
        for ref, label in c.execute(
            select(key, spec.table.c[spec.label]).where(key.in_(refs))
        ):
            result[name, str(ref)] = label
    return result


_TERMINAL_ACTIONS = {"create", "bind", "alias", "ignore"}
_SNAPSHOT_FIELDS = (
    "effective_review_id",
    "decision_action",
    "decision_source",
    "decided_at",
    "target_name_snapshot",
    "decision_reason_snapshot",
    "publish_alias",
)
_EMPTY = dict.fromkeys(_SNAPSHOT_FIELDS) | {"publish_alias": 0}


def _from_event(row, event):
    if (
        not event
        or event["catalog"] != row["catalog"]
        or event["action"] not in _TERMINAL_ACTIONS
    ):
        return None
    if str(event["target_reference"] or "") != str(row["reference"] or ""):
        return None
    if (event["action"] == "ignore") != (row["status"] == "ignored"):
        return None
    if event["subject_type"] not in (
        "mapping",
        "catalog",
        "resume",
        row["subject_type"],
    ):
        return None
    return event


def _snapshot(row, *, exact, event, parent, name):
    if row["status"] not in ("mapped", "ignored") or (
        row["status"] == "mapped" and row["reference"] is None
    ):
        return _EMPTY
    if (
        not exact
        and parent
        and (parent["catalog"], parent["status"], parent["reference"])
        == (row["catalog"], row["status"], row["reference"])
        and (
            parent["effective_review_id"]
            or parent["decided_at"]
            or parent["decision_action"]
        )
    ):
        return {key: parent[key] for key in _SNAPSHOT_FIELDS}
    # Resyncing or retiring a locator must preserve its previous target-name
    # snapshot. A new explicit decision is the only normal replacement.
    if (
        not exact
        and (row["decided_at"] or row["decision_action"])
        and (event is None or event["id"] == row["effective_review_id"])
    ):
        return {key: row[key] for key in _SNAPSHOT_FIELDS}
    method = row["mapping_method"]
    action = "ignore" if row["status"] == "ignored" else None
    origin = (
        "judge"
        if method == "judge"
        else "direct"
        if method in ("name", "alias", "rule")
        else "manual"
        if method == "manual"
        else None
    )
    at = row["updated_at"]
    publish_alias = False
    if action is None and (
        method in ("name", "alias") or (method == "rule" and not row["auto_revision"])
    ):
        action = "bind"
    if exact:
        action, origin, publish_alias, timestamp = exact
        at = timestamp or at
    if event:
        event_action = event["action"]
        action = "bind" if event_action == "alias" else event_action
        origin = (
            "direct"
            if event["decision_source"] in ("rule", "direct")
            else event["decision_source"]
        )
        at = event["created_at"]
        publish_alias = (
            publish_alias
            or event_action == "alias"
            or bool((event["result"] or {}).get("publishAlias"))
        )
    reason = (event or {}).get("reason") or row["review_note"]
    return {
        "effective_review_id": event["id"] if event else None,
        "decision_action": action,
        "decision_source": origin,
        "decided_at": at,
        "target_name_snapshot": name[:192] if name else None,
        "decision_reason_snapshot": reason[:512] if reason else None,
        "publish_alias": int(publish_alias),
    }


def sync(
    c,
    *,
    ids=(),
    subjects=(),
    actor="system:kb",
    applied=None,
    active_only=False,
    inherited=None,
):
    """Save only decision metadata; no duplicate source or raw text is written."""
    clauses = []
    if ids:
        clauses.append(locator.c.id.in_(ids))
    if subjects:
        clauses.append(
            tuple_(locator.c.subject_type, locator.c.subject_id).in_(subjects)
        )
    if not clauses:
        return 0
    query = select(locator).where(or_(*clauses))
    if active_only:
        query = query.where(locator.c.is_active.is_(True))
    source = c.execute(query).mappings().all()
    if not source:
        return 0
    ancestor_ids = set((inherited or {}).values())
    ancestors = (
        {
            row["id"]: row
            for row in c.execute(
                select(locator).where(locator.c.id.in_(ancestor_ids))
            ).mappings()
        }
        if ancestor_ids
        else {}
    )
    event_ids = {
        id_
        for row in source
        for id_ in (row["review_id"], row["effective_review_id"])
        if id_
    }
    events = (
        {
            row["id"]: row
            for row in c.execute(
                select(review).where(review.c.id.in_(event_ids))
            ).mappings()
        }
        if event_ids
        else {}
    )
    labels = _label_lookup(c, source)
    values = []
    for row in source:
        subject_path = (row["subject_type"], row["subject_id"], row["path"])
        exact = (applied or {}).get(row["id"])
        event = _from_event(
            row, events.get(row["review_id"] or row["effective_review_id"])
        )
        parent = ancestors.get((inherited or {}).get(subject_path))
        next_state = _snapshot(
            row,
            exact=exact,
            event=event,
            parent=parent,
            name=labels.get((row["catalog"], str(row["reference"]))),
        )
        if any(row[key] != next_state[key] for key in _SNAPSHOT_FIELDS):
            values.append(
                next_state
                | {
                    "outcome_id": row["id"],
                    "preserved_updated_at": row["updated_at"],
                }
            )
    if values:
        c.execute(
            update(locator)
            .where(locator.c.id == bindparam("outcome_id"))
            .values(
                **{key: bindparam(key) for key in _SNAPSHOT_FIELDS},
                updated_at=bindparam("preserved_updated_at"),
            ),
            values,
        )
    return len(values)
