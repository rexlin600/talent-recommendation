"""Durable, scope-specific runs. Lock a job only for claim and final publication."""

from datetime import timedelta
from itertools import batched

from sqlalchemy import delete, func, or_, select, update
from sqlalchemy.dialects.mysql import insert

from app.common.enums.job_enums import JobStatus
from app.common.util.database_util import database_now
from app.models.job import job, job_portrait, job_recommend_policy
from app.models.recommendation import recommend_match as matches
from app.models.recommendation import recommend_match_feedback, recommend_match_item
from app.models.recommendation import recommend_window as windows
from app.models.recommendation import recommend_window_item as members

w, m, i = windows.c, matches.c, members.c
CURRENT = (w.is_deleted == 0, w.active_slot == 1)
LIVE = ("queued", "running")


def _job_current(conn, doc, *, lock=False):
    jid = doc["job_id"]
    j, p, r = job.c, job_portrait.c, job_recommend_policy.c
    statement = select(j.id).where(
        j.id == jid,
        j.is_deleted == 0,
        j.status == JobStatus.RECRUITING,
        j.facts_token == doc["facts_token"],
        or_(j.valid_until.is_(None), j.valid_until > func.now(3)),
    )
    if not conn.scalar(statement.with_for_update() if lock else statement):
        return False
    token = (
        select(p.change_token)
        .where(p.job_id == jid, p.is_deleted == 0, p.facts_token == j.facts_token)
        .select_from(job_portrait.join(job, p.job_id == j.id))
    )
    version = (
        select(r.policy_version)
        .where(r.job_id == jid, r.is_deleted == 0)
        .order_by(r.policy_version.desc())
        .limit(1)
    )
    if lock:
        token, version = token.with_for_update(), version.with_for_update()
    return (
        conn.scalar(token) == doc["portrait_token"]
        and (conn.scalar(version) or 0) == doc["policy_version"]
    )


def _head(conn, scope, job_id):
    return (
        conn.execute(
            select(windows).where(w.scope_hash == scope, w.job_id == job_id, *CURRENT)
        )
        .mappings()
        .one_or_none()
    )


def summaries(engine, scope, ids):
    """Batch the project rail without loading candidate JSON or executing recall."""
    if not ids:
        return {}
    with engine.connect() as conn:
        q = select(
            w.job_id, w.id, w.progress, w.content_rev, w.run_state, w.valid_until
        ).where(
            w.scope_hash == scope,
            w.job_id.in_(ids),
            *CURRENT,
            or_(w.valid_until.is_(None), w.valid_until > func.now(3)),
        )
        return {r["job_id"]: r for r in conn.execute(q).mappings()}


def dirty_all(engine, scope):
    with engine.begin() as conn:
        return conn.execute(
            update(windows)
            .where(w.scope_hash == scope, *CURRENT)
            .values(valid_until=func.now(3), next_check_at=func.now(3))
        ).rowcount


def dirty_members(engine, scope, owners):
    if not owners:
        return 0
    with engine.begin() as conn:
        ids = select(i.window_id).where(i.talent_id.in_(owners))
        return conn.execute(
            update(windows)
            .where(w.scope_hash == scope, w.id.in_(ids), *CURRENT)
            .values(valid_until=func.now(3), next_check_at=func.now(3))
        ).rowcount


def latest_targets(engine, scope, ids):
    """One SQL read for the eligibility of a whole job page, including pending runs."""
    if not ids:
        return {}
    latest = (
        select(w.job_id, func.max(w.target_rev).label("revision"))
        .where(w.scope_hash == scope, w.is_deleted == 0, w.job_id.in_(ids))
        .group_by(w.job_id)
        .subquery()
    )
    with engine.connect() as conn:
        rows = conn.execute(
            select(
                w.job_id,
                w.run_state,
                w.progress,
                w.next_check_at,
                w.job_portrait_token,
                w.job_facts_token,
            )
            .select_from(
                windows.join(
                    latest,
                    (w.job_id == latest.c.job_id) & (w.target_rev == latest.c.revision),
                )
            )
            .where(w.scope_hash == scope, w.is_deleted == 0)
        ).mappings()
        return {r["job_id"]: r for r in rows}


def due(engine, scope, limit):
    # A retained complete result may still be readable after a failed refresh.
    # Its old refill timer must not bypass the newer target's backoff/budget.
    newer = windows.alias("newer")
    superseded = (
        select(newer.c.id)
        .where(
            newer.c.scope_hash == w.scope_hash,
            newer.c.job_id == w.job_id,
            newer.c.is_deleted == 0,
            newer.c.target_rev > w.target_rev,
        )
        .exists()
    )
    with engine.connect() as conn:
        return list(
            conn.execute(
                select(
                    w.job_id,
                    w.run_state,
                    w.progress,
                    w.id,
                    w.valid_until,
                    w.active_slot,
                )
                .where(
                    w.scope_hash == scope,
                    w.is_deleted == 0,
                    w.next_check_at <= func.now(3),
                    ~superseded,
                    or_(
                        w.active_slot == 1,
                        w.run_state.in_(
                            ("running", "failed", "queued", "partial", "invalid")
                        ),
                    ),
                )
                .order_by(w.next_check_at, w.id)
                .limit(limit)
            ).mappings()
        )


def reclaim_members(engine, scope, days, *, limit=500):
    """Remove only unreferenced copies older than an explicit retention policy.

    Keep the active member set, its immediate rollback, and any feedback or
    explanation references. Leave legacy, in-flight and audit records alone.
    """
    if days < 1 or limit < 1:
        return 0
    head = windows.alias("head")
    linked = []
    for relation in (recommend_match_feedback, recommend_match_item):
        linked.append(
            ~select(relation.c.id).where(relation.c.window_item_id == i.id).exists()
        )
    with engine.begin() as conn:
        until = database_now(conn) - timedelta(days=days)
        candidates = (
            select(i.id)
            .select_from(
                windows.join(
                    head,
                    (head.c.scope_hash == w.scope_hash) & (head.c.job_id == w.job_id),
                ).join(members, i.window_id == w.id)
            )
            .where(
                w.scope_hash == scope,
                w.is_deleted == 0,
                w.target_rev.is_not(None),
                w.active_slot.is_(None),
                w.updated_at < until,
                w.lease_until.is_(None),
                w.run_state.in_(("replaced", "partial")),
                head.c.is_deleted == 0,
                head.c.active_slot == 1,
                head.c.target_rev > w.target_rev,
                or_(
                    w.replacement_window_id.is_(None),
                    w.replacement_window_id != head.c.id,
                ),
                *linked,
            )
            .order_by(w.updated_at, w.id, i.id)
            .limit(min(limit, 1000))
        )
        ids = list(conn.scalars(candidates))
        if not ids:
            return 0
        return conn.execute(delete(members).where(i.id.in_(ids), *linked)).rowcount


def next_check(engine, row, minutes=15):
    with engine.begin() as conn:
        conn.execute(
            update(windows)
            .where(w.id == row["id"], w.run_state == row["run_state"])
            .values(
                next_check_at=(database_now(conn) + timedelta(minutes=minutes))
                if minutes
                else None
            )
        )


class WindowDAO:
    def __init__(self, engine, scope, doc):
        self.engine, self.scope, self.doc = engine, scope, doc
        # The parent job row serializes revisions and publication for this job.
        # InnoDB's default next-key locks on the latest revision (or an empty
        # active slot) can deadlock INSERTs for *other* jobs in the same gap.
        self.write_engine = engine.execution_options(isolation_level="READ COMMITTED")
        self.job_id = doc["job_id"]
        self.where = (w.scope_hash == scope, w.job_id == self.job_id, w.is_deleted == 0)

    def lookup(self, run_id=None, *, check_job=False):
        with self.engine.connect() as conn:
            if check_job and not _job_current(conn, self.doc):
                return None
            if run_id:
                return (
                    conn.execute(
                        select(windows).where(*self.where, w.request_key == run_id)
                    )
                    .mappings()
                    .one_or_none()
                )
            return _head(conn, self.scope, self.job_id)

    def claim(self, data, run_id, *, seconds, manual):
        """Return None if the source has moved. Adopt an equivalent live lease."""
        with self.write_engine.begin() as conn:
            if not _job_current(conn, self.doc, lock=True):
                return None
            now = database_now(conn)
            if found := conn.execute(
                select(w.progress).where(*self.where, w.request_key == run_id)
            ).scalar_one_or_none():
                return found["state"], False
            latest = (
                conn.execute(
                    select(windows)
                    .where(*self.where)
                    .order_by(w.target_rev.desc())
                    .limit(1)
                    .with_for_update()
                )
                .mappings()
                .first()
            )
            if latest and latest["run_state"] in LIVE:
                state = latest["progress"]["state"]
                if (
                    latest["lease_until"]
                    and latest["lease_until"] > now
                    and state["signature"] == data["state"]["signature"]
                ):
                    return state, False
                conn.execute(
                    update(windows)
                    .where(w.id == latest["id"])
                    .values(
                        run_state="superseded", lease_until=None, next_check_at=None
                    )
                )
            if not manual:
                current = _head(conn, self.scope, self.job_id)
                if (
                    current
                    and (current["valid_until"] is None or current["valid_until"] > now)
                    and current["progress"]["state"]["signature"]
                    == data["state"]["signature"]
                ):
                    return current["progress"]["state"], False
            revision = (latest["target_rev"] if latest else 0) + 1
            state = data["state"]
            state["seq"] = revision
            until = now + timedelta(seconds=seconds + 30)
            data["attempts"] = int(data.get("attempts", 0))
            if latest and latest["run_state"] in {"partial", "failed", "invalid"}:
                conn.execute(
                    update(windows)
                    .where(w.id == latest["id"])
                    .values(next_check_at=None)
                )
            conn.execute(
                windows.insert().values(
                    **{
                        k: self.doc.get(k)
                        for k in ("job_id", "lexicon_version", "facet_version")
                    },
                    job_title=self.doc["title"],
                    job_facts_token=self.doc["facts_token"],
                    job_portrait_token=self.doc["portrait_token"],
                    upper_talent_id=0,
                    window_size=data["limit"],
                    model_version=self.doc["rules_version"],
                    assessed_on=now.date(),
                    scope_hash=self.scope,
                    request_key=run_id,
                    batch_key=data.get("batch_key"),
                    target_rev=revision,
                    run_state="running",
                    lease_until=until,
                    lease_epoch=revision,
                    next_check_at=until,
                    progress=data,
                    created_by=data["actor"],
                    updated_by=data["actor"],
                )
            )
            return state, True

    def update(self, state, progress):
        with self.engine.begin() as conn:
            now = database_now(conn)
            filters = (
                *self.where,
                w.request_key == state["progress"]["run_id"],
                w.lease_epoch == state["seq"],
                w.run_state == "running",
            )
            data = conn.scalar(select(w.progress).where(*filters).with_for_update())
            if not data:
                return
            data["state"] = state
            updates = {"progress": data}
            if progress["status"] in ("failed", "invalid"):
                attempts = data.get("attempts", 0)
                later = (
                    now + timedelta(minutes=(1, 5, 30)[attempts])
                    if attempts < 3
                    else None
                )
                updates.update(
                    run_state=progress["status"],
                    next_check_at=later,
                    lease_until=None,
                )
            conn.execute(update(windows).where(*filters).values(**updates))

    def outcomes(self, keys):
        """Only exact same-evidence judgments are reusable, even across policies."""
        if not keys:
            return {}
        result = {}
        with self.engine.connect() as conn:
            for ids in batched(keys, 200):
                records = conn.execute(
                    select(m.talent_id, m.check_digest, m.score_detail).where(
                        m.job_id == self.job_id,
                        m.talent_id.in_(ids),
                        m.check_digest.in_([bytes.fromhex(keys[t]) for t in ids]),
                        m.is_deleted == 0,
                        or_(m.valid_until.is_(None), m.valid_until > func.now(3)),
                    )
                )
                for owner, key, detail in records:
                    if (
                        keys.get(owner) == key.hex()
                        and detail
                        and detail.get("judgment")
                    ):
                        result[owner] = detail["judgment"]
        return result

    def publish(self, run_id, state, meta, rows, results, content, valid_until):
        """Stage members without a job lock, then flip the active slot in one transaction."""
        with self.write_engine.begin() as conn:
            target = (
                conn.execute(
                    select(windows).where(
                        *self.where,
                        w.request_key == run_id,
                        w.lease_epoch == state["seq"],
                        w.run_state == "running",
                        w.lease_until > func.now(3),
                    )
                )
                .mappings()
                .first()
            )
            if not target:
                return False
            match_ids = {}
            for chunk in batched(results, 100):
                statement = insert(matches).values(list(chunk))
                conn.execute(statement.on_duplicate_key_update(id=m.id))
                identities = [row["calc_key"] for row in chunk]
                for owner, key, mid in conn.execute(
                    select(m.talent_id, m.calc_key, m.id).where(
                        m.job_id == self.job_id,
                        m.calc_key.in_(identities),
                        m.is_deleted == 0,
                    )
                ):
                    match_ids[owner] = mid
                if any(r["talent_id"] not in match_ids for r in chunk):
                    raise ValueError("核实结果唯一键发生冲突")
            for chunk in batched(rows, 100):
                conn.execute(
                    members.insert(),
                    [
                        dict(
                            row,
                            window_id=target["id"],
                            match_id=match_ids.get(row["talent_id"]),
                        )
                        for row in chunk
                    ],
                )
            # Fresh locking reads prevent an old computation winning a publish race.
            if not _job_current(conn, self.doc, lock=True):
                raise StaleRun
            now = database_now(conn)
            if not conn.scalar(
                select(w.id)
                .where(
                    w.id == target["id"],
                    w.lease_epoch == state["seq"],
                    w.run_state == "running",
                    w.lease_until > now,
                )
                .with_for_update()
            ):
                raise StaleRun
            current = (
                conn.execute(
                    select(windows).where(*self.where, *CURRENT).with_for_update()
                )
                .mappings()
                .first()
            )
            changed = not current or current["content_digest"] != content
            rev = (current["content_rev"] if current else 0) + int(
                changed and bool(current or meta["count"])
            )
            complete = meta["complete"]
            keep = bool(
                current
                and not complete
                and current["scan_complete"]
                and current["progress"]["read_version"] == meta["read_version"]
                and (not current["valid_until"] or current["valid_until"] > now)
            )
            if current and not keep:
                conn.execute(
                    update(windows)
                    .where(w.id == current["id"])
                    .values(
                        active_slot=None,
                        next_check_at=None,
                        replacement_window_id=target["id"],
                        run_state="replaced",
                    )
                )
            if not complete:
                attempts = target["progress"].get("attempts", 0)
                next_at = (
                    now + timedelta(minutes=(1, 5, 30)[attempts])
                    if attempts < 3
                    else None
                )
            elif meta["count"] < target["window_size"]:
                next_at = now + timedelta(minutes=14, seconds=self.job_id % 120)
            else:
                next_at = None
            if valid_until and (next_at is None or valid_until < next_at):
                next_at = valid_until
            progress = {
                **target["progress"],
                **meta,
                "state": state,
                "changed": changed and not keep,
            }
            conn.execute(
                update(windows)
                .where(w.id == target["id"])
                .values(
                    run_state="completed" if complete else "partial",
                    scan_complete=int(complete),
                    active_slot=None if keep else 1,
                    content_rev=rev if not keep else current["content_rev"],
                    content_digest=content,
                    lease_until=None,
                    next_check_at=next_at,
                    valid_until=valid_until,
                    progress=progress,
                    route_stats=progress.pop("route_stats"),
                    missing_parts=progress.pop("warnings"),
                )
            )
        return not keep

    def active_id(self):
        with self.engine.connect() as conn:
            return conn.scalar(
                select(w.request_key).where(
                    *self.where,
                    *CURRENT,
                    or_(w.valid_until.is_(None), w.valid_until > func.now(3)),
                )
            )

    def read_members(self, window_id, *, start=None, size=None, review=False):
        stmt = (
            select(
                i.talent_id,
                i.route_hits,
                i.check_summary,
                i.profile_version,
                i.match_id,
                i.full_rank,
                i.position,
                i.decision,
                m.score_detail,
            )
            .select_from(members.outerjoin(matches, i.match_id == m.id))
            .where(i.window_id == window_id)
        )
        if review:
            stmt = (
                stmt.where(
                    i.decision.in_(("review", "incomplete")),
                    i.profile_version.is_not(None),
                    i.check_summary["qualification"]
                    .as_string()
                    .in_(("confirmed", "allowed_unknown")),
                )
                .order_by(
                    i.check_summary["gaps"].as_integer(),
                    i.check_summary["has_evidence"].as_integer().desc(),
                    i.check_summary["open_points"].as_integer().desc(),
                    i.talent_id,
                )
                .offset(start or 0)
                .limit(size or 50)
            )
        elif start is not None:
            stmt = stmt.where(i.position.between(start + 1, start + size)).order_by(
                i.position
            )
        else:
            stmt = stmt.order_by(i.full_rank, i.talent_id)
        with self.engine.connect() as conn:
            return list(conn.execute(stmt).mappings())


class StaleRun(RuntimeError):
    """No staged match or member may survive a lost lease."""
