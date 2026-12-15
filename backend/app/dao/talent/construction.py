"""Identity matching reads and writes within the owning résumé transaction."""

from collections.abc import Iterator
from contextlib import contextmanager
from dataclasses import dataclass, field
from hashlib import sha256
from time import monotonic

from sqlalchemy import Engine, and_, case, func, or_, select, tuple_, update
from sqlalchemy.dialects.mysql import insert as mysql_insert
from sqlalchemy.engine import Connection
from sqlalchemy.exc import SQLAlchemyError
from sqlalchemy.exc import TimeoutError as DatabaseTimeoutError

from app.common.enums.resume_enums import ResumeStatus
from app.common.enums.talent_enums import (
    BindingMethod,
    CandidateBindType,
    MatchStatus,
    ProfileState,
)
from app.common.util.database_util import (
    actor_fields,
    database_now,
    inserted,
    one,
)
from app.dao.resume.contacts import unpack_resume_contacts
from app.dao.talent.search import mark_search_dirty
from app.models.resume import (
    resume,
    resume_archive_source,
    resume_archive_state,
    resume_basic,
)
from app.models.talent import (
    talent,
    talent_identity,
    talent_match_candidate,
    talent_portrait,
    talent_portrait_supplement,
    talent_resume,
)

IDENTITY_LOCK_WAIT_SECONDS = 3.0
_IDENTITY_LOCK_STATE = "talent_identity_named_locks"


@dataclass
class _IdentityLocks:
    acquired: dict[bytes, str] = field(default_factory=dict)
    deadline: float | None = None
    failed: bool = False
    uncertain: bool = False


def _identity_lock_name(database: str, digest: bytes) -> str:
    # MySQL advisory locks are shared across databases and names are limited to 64 characters.
    namespace = b"talent:identity:" + database.encode() + b"\0"
    return "ti:" + sha256(namespace + digest).hexdigest()[:61]


def _release_identity_locks(connection: Connection, locks: _IdentityLocks) -> None:
    if connection.invalidated:
        return
    if not locks.uncertain:
        try:
            for name in reversed(locks.acquired.values()):
                if connection.scalar(select(func.release_lock(name))) != 1:
                    break
            else:
                return
        except SQLAlchemyError:
            pass
    # Closing the physical session releases any advisory locks still held by it.
    connection.invalidate()


@contextmanager
def matching_transaction(engine: Engine) -> Iterator[Connection]:
    """The owner transaction must see fingerprints committed while waiting on its locks."""
    with engine.connect() as connection:
        connection.execution_options(isolation_level="READ COMMITTED")
        info = connection.info
        locks = _IdentityLocks()
        info[_IDENTITY_LOCK_STATE] = locks
        try:
            with connection.begin():
                yield connection
                if locks.failed:
                    raise DatabaseTimeoutError(
                        "Identity lock acquisition did not complete"
                    )
        finally:
            # MySQL advisory locks belong to the connection, so the lock must
            # survive transaction commit or rollback and never return to the pool.
            info.pop(_IDENTITY_LOCK_STATE, None)
            _release_identity_locks(connection, locks)


def current_binding(connection, resume_id):
    link = talent_resume.c
    return one(
        connection,
        select(talent_resume).where(link.resume_id == resume_id, link.is_deleted == 0),
    )


def add_binding(
    connection,
    resume_id,
    talent_id,
    method: BindingMethod,
    reason: dict,
    actor,
    *,
    score=None,
    evidence=None,
):
    """Write the association and its ledger result in the same caller transaction."""
    link = talent_resume.c
    current = one(
        connection,
        select(talent_resume)
        .where(link.resume_id == resume_id, link.is_deleted == 0)
        .with_for_update(),
    )
    if current is not None:
        if current["talent_id"] != talent_id:
            raise ValueError("Résumé is already linked to a different talent")
        # A retry must not overwrite the method, evidence, or review of the
        # successful operation, even if it now enters from another code path.
        ledger = one(
            connection,
            select(talent_match_candidate)
            .where(
                *_active_candidate(resume_id, talent_id),
                talent_match_candidate.c.status == MatchStatus.BOUND,
            )
            .with_for_update(),
        )
        if ledger is not None:
            return current["id"]
        binding_id = current["id"]
        method, reason = BindingMethod(current["bind_method"]), current["bind_reason"]
    else:
        binding_id = inserted(
            connection,
            talent_resume,
            resume_id=resume_id,
            talent_id=talent_id,
            bind_method=method,
            bind_reason=reason,
            **actor_fields(actor),
        )
    _record_binding(
        connection,
        binding_id,
        resume_id,
        talent_id,
        method,
        reason,
        actor,
        score=score,
        evidence=evidence,
    )
    return binding_id


def _active_candidate(resume_id, talent_id):
    c = talent_match_candidate.c
    return c.resume_id == resume_id, c.talent_id == talent_id, c.is_deleted == 0


def _record_binding(
    connection,
    binding_id,
    resume_id,
    talent_id,
    method,
    reason,
    actor,
    *,
    score,
    evidence,
):
    c = talent_match_candidate.c
    previous = one(
        connection,
        select(talent_match_candidate)
        .where(*_active_candidate(resume_id, talent_id))
        .with_for_update(),
    )
    manual = method == BindingMethod.MANUAL
    pending = previous is not None and previous["status"] == MatchStatus.PENDING
    # Binding for an explicitly rejected pair is possible only via an explicit
    # manual override. The original reviewer decision remains a separate row.
    if (
        previous is not None
        and previous["status"] == MatchStatus.REJECTED
        and not manual
    ):
        raise ValueError("An automatic binding cannot override a rejection")
    version = reason.get("ruleVersion") or (
        previous["rule_version"] if pending else None
    )
    old_evidence = previous["matched_evidence"] if pending else None
    basis = dict(old_evidence) if isinstance(old_evidence, dict) else {}
    if evidence is not None:
        basis.update(evidence)
    basis.update({"bindingId": binding_id, "binding": reason})
    values = {
        "status": MatchStatus.BOUND,
        "bind_type": CandidateBindType.MANUAL
        if manual
        else CandidateBindType.AUTOMATIC,
        "score": score if score is not None else (previous["score"] if pending else 0),
        "matched_evidence": basis,
        "rule_version": version or ("manual" if manual else "legacy-auto"),
        "reviewed_by": actor if manual else None,
        "reviewed_at": database_now(connection) if manual else None,
    }
    if pending:
        connection.execute(
            update(talent_match_candidate)
            .where(c.id == previous["id"])
            .values(**values, updated_by=actor)
        )
    else:
        if previous is not None:
            connection.execute(
                update(talent_match_candidate)
                .where(c.id == previous["id"])
                .values(is_deleted=c.id, updated_by=actor)
            )
        inserted(
            connection,
            talent_match_candidate,
            resume_id=resume_id,
            talent_id=talent_id,
            **values,
            **actor_fields(actor),
        )
    expire_candidates(connection, resume_id, None, actor)


def close_binding(connection, binding_id, actor):
    link = talent_resume.c
    binding = one(
        connection,
        select(link.talent_id, link.resume_id)
        .where(link.id == binding_id, link.is_deleted == 0)
        .with_for_update(),
    )
    if not binding:
        return False
    s = talent_portrait_supplement.c
    connection.execute(
        update(talent_portrait_supplement)
        .where(
            s.talent_id == binding["talent_id"],
            s.source_resume_id == binding["resume_id"],
            s.is_deleted == 0,
        )
        .values(
            is_deleted=s.id,
            revoked_at=database_now(connection),
            revoked_by=actor,
            revoke_reason="来源简历已解除归属",
            updated_by=actor,
        )
    )
    c = talent_match_candidate.c
    connection.execute(
        update(talent_match_candidate)
        .where(
            *_active_candidate(binding["resume_id"], binding["talent_id"]),
            c.status == MatchStatus.BOUND,
        )
        .values(is_deleted=c.id, updated_by=actor)
    )
    return bool(
        connection.execute(
            update(talent_resume)
            .where(link.id == binding_id)
            .values(is_deleted=link.id, updated_by=actor)
        ).rowcount
    )


def active_sources(connection, talent_id):
    """Return confirmed documents for facts and ownership, independent of match permission."""
    return (
        connection.execute(
            _confirmed_sources(
                talent_id, resume.c.id, resume_archive_state.c.revision
            ).order_by(talent_resume.c.created_at, resume.c.id)
        )
        .mappings()
        .all()
    )


def active_contact_sources(connection, talent_id, primary_id):
    r, b, basic = resume.c, talent_resume.c, resume_basic.c
    rows = connection.execute(
        _confirmed_sources(talent_id, r.id, basic.contact_entries)
        .join(resume_basic, and_(basic.resume_id == r.id, basic.is_deleted == 0))
        .order_by((r.id == primary_id).desc(), b.created_at, r.id)
    )
    return [
        entry
        for resume_id, contacts in rows
        for entry in unpack_resume_contacts(contacts, resume_id)
    ]


def _confirmed_sources(talent_id, *columns):
    b, r = talent_resume.c, resume.c
    return (
        select(*columns)
        .select_from(talent_resume.join(resume_archive_source, b.resume_id == r.id))
        .where(
            b.talent_id == talent_id,
            b.is_deleted == 0,
            r.is_deleted == 0,
            r.status != ResumeStatus.INVALID,
            resume_archive_state.c.confirmed_at.is_not(None),
        )
    )


def lock_talents(connection, talent_ids):
    owners = {}
    for talent_id in sorted(set(talent_ids)):
        owner = one(
            connection,
            select(*talent.c, available_talent().label("available"))
            .where(
                talent.c.id == talent_id,
                talent.c.tenant_id == 0,
                talent.c.is_deleted == 0,
            )
            .with_for_update(),
        )
        if owner is not None:
            owners[talent_id] = owner
    return owners


def source_query(*columns):
    binding = talent_resume.c
    r, t = resume.c, talent.c
    return (
        select(*columns)
        .select_from(
            talent_resume.join(resume_archive_source, binding.resume_id == r.id).join(
                talent, binding.talent_id == t.id
            )
        )
        .where(
            binding.is_deleted == 0,
            t.tenant_id == 0,
            t.is_deleted == 0,
            resume_archive_state.c.identity_match_allowed == 1,
            r.is_deleted == 0,
            r.status != ResumeStatus.INVALID,
            resume_archive_state.c.confirmed_at.is_not(None),
        )
    )


def available_talent():
    return and_(
        talent.c.state == 1,
        or_(
            talent.c.retention_until.is_(None),
            talent.c.retention_until >= func.current_date(),
        ),
    )


def match_identities(connection, keys, *, talent_ids=None):
    if not keys:
        return []
    i = talent_identity.c
    query = (
        source_query(
            *talent_identity.c,
            resume_archive_state.c.revision,
            available_talent().label("available"),
        )
        .join(
            talent_identity,
            and_(
                i.source_resume_id == resume.c.id,
                i.talent_id == talent.c.id,
            ),
        )
        .where(
            i.state == 1,
            i.is_deleted == 0,
            i.key_version == 1,
            tuple_(i.key_type, i.key_variant, i.key_hash).in_(keys),
        )
    )
    if talent_ids is not None:
        query = query.where(available_talent(), i.talent_id.in_(talent_ids))
    return connection.execute(query).mappings()


def matching_documents(connection, talent_ids):
    basic, r = resume_basic.c, resume.c
    query = (
        source_query(
            talent.c.id.label("talent_id"),
            r.id.label("resume_id"),
            r.sha256,
            r.source_key,
            r.channel_code,
            resume_archive_state.c.revision,
            basic.id.label("basic_id"),
            basic.name,
            basic.birth_year,
            basic.birth_month,
            basic.birth_day,
        )
        .outerjoin(resume_basic, and_(basic.resume_id == r.id, basic.is_deleted == 0))
        .where(talent.c.id.in_(talent_ids), available_talent())
        .order_by(r.id)
    )
    return connection.execute(query).mappings()


def identity_rows(connection, resume_id):
    i = talent_identity.c
    return (
        connection.execute(
            select(talent_identity).where(
                i.source_resume_id == resume_id, i.is_deleted == 0, i.state == 1
            )
        )
        .mappings()
        .all()
    )


def lock_buckets(connection: Connection, digests) -> None:
    """Lock full contact fingerprints in ascending order for the owning transaction."""
    requested = set(digests)
    if not requested:
        return
    locks = connection.info.get(_IDENTITY_LOCK_STATE)
    if locks is None or not connection.in_transaction():
        raise RuntimeError("Identity locks require a matching transaction")
    if locks.failed:
        raise DatabaseTimeoutError("Identity lock acquisition did not complete")
    pending = sorted(requested - locks.acquired.keys())
    if not pending:
        return
    if locks.acquired and pending[0] < max(locks.acquired):
        locks.failed = True
        raise ValueError("Identity locks must be requested in ascending order")
    if locks.deadline is None:
        locks.deadline = monotonic() + IDENTITY_LOCK_WAIT_SECONDS
    database = connection.engine.url.database or ""
    for digest in pending:
        name = _identity_lock_name(database, digest)
        remaining = max(0.0, locks.deadline - monotonic())
        locks.failed = True
        # A driver interruption can happen after the server acquired the lock.
        # Invalidate the session after rollback if ownership cannot be confirmed.
        locks.uncertain = True
        acquired = connection.scalar(select(func.get_lock(name, remaining)))
        locks.uncertain = acquired not in (0, 1)
        if acquired != 1:
            raise DatabaseTimeoutError("Timed out waiting for an identity match lock")
        locks.acquired[digest] = name
        locks.failed = False


def replace_identities(connection, row, owner, marks, old, actor):
    i = talent_identity.c
    current = {
        (
            s["talent_id"],
            s["key_type"],
            s["key_variant"],
            s["key_hash"],
            s["source_type"],
            s["source_record_id"],
        ): s
        for s in old
    }
    changed = []
    for mark in marks:
        key = (owner, *mark.key, mark.source_type, mark.source_record_id)
        previous = current.pop(key, None)
        periods = {
            "period_start": mark.period_start,
            "period_end": mark.period_end,
            "is_ongoing": mark.is_ongoing,
        }
        if (
            previous
            and previous["strength"] == mark.strength
            and all(previous[k] == v for k, v in periods.items())
        ):
            continue
        changed.append(
            dict(
                talent_id=owner,
                key_type=mark.key_type,
                key_variant=mark.key_variant,
                key_hash=mark.key_hash,
                key_version=1,
                strength=mark.strength,
                source_type=mark.source_type,
                source_record_id=mark.source_record_id,
                source_resume_id=row["id"],
                observed_at=row["fetched_at"],
                **periods,
                verification_state=1,
                state=1,
                **actor_fields(actor),
            )
        )
    for old_owner in {s["talent_id"] for s in current.values()}:
        ids = [s["id"] for s in current.values() if s["talent_id"] == old_owner]
        connection.execute(
            update(talent_identity)
            .where(i.id.in_(ids))
            .values(state=2 if owner == old_owner else 3, updated_by=actor)
        )
    if changed:
        statement = mysql_insert(talent_identity).values(changed)
        connection.execute(
            statement.on_duplicate_key_update(
                **{
                    k: statement.inserted[k]
                    for k in (
                        "strength",
                        "period_start",
                        "period_end",
                        "is_ongoing",
                        "observed_at",
                        "state",
                        "verification_state",
                        "updated_by",
                    )
                }
            )
        )


def candidate_rows(
    connection, resume_id, *, lock=False, include_rejected_history=False
):
    c = talent_match_candidate.c
    visibility = (
        or_(c.is_deleted == 0, c.status == MatchStatus.REJECTED)
        if include_rejected_history
        else c.is_deleted == 0
    )
    statement = (
        select(talent_match_candidate)
        # An unassigned review has no person to show or score.
        .where(c.resume_id == resume_id, c.talent_id.is_not(None), visibility)
        .order_by(c.score.desc(), c.talent_id)
    )
    return (
        connection.execute(statement.with_for_update() if lock else statement)
        .mappings()
        .all()
    )


def refresh_candidates(connection, resume_id, candidates, rule_version, actor):
    """Replace current proposals while retaining manual decisions as history."""
    c = talent_match_candidate.c
    existing = {
        row["talent_id"]: row
        for row in candidate_rows(connection, resume_id, lock=True)
    }
    for talent_id, score, evidence in candidates:
        previous = existing.pop(talent_id, None)
        values = {
            "score": score,
            "matched_evidence": evidence,
            "rule_version": rule_version,
        }
        if previous and previous["status"] == MatchStatus.PENDING:
            connection.execute(
                update(talent_match_candidate)
                .where(c.id == previous["id"])
                .values(**values, updated_by=actor)
            )
        elif not previous:
            inserted(
                connection,
                talent_match_candidate,
                resume_id=resume_id,
                talent_id=talent_id,
                status=MatchStatus.PENDING,
                bind_type=CandidateBindType.MANUAL,
                **values,
                **actor_fields(actor),
            )
    expire_candidates(
        connection, resume_id, [row["id"] for row in existing.values()], actor
    )


def sync_review_placeholder(connection, resume_id, actor, *, needs_review=True):
    """Track one review without an identified person, never as a fake candidate.

    Call under the existing résumé-row lock used for portrait and binding edits.
    """
    c = talent_match_candidate.c
    unassigned = (
        c.resume_id == resume_id,
        c.talent_id.is_(None),
        c.is_deleted == 0,
    )
    if needs_review:
        # A real pending proposal or an established owner already represents
        # the case; never leave an unassigned row alongside it.
        represented = connection.scalar(
            select(c.id)
            .where(
                c.resume_id == resume_id,
                c.talent_id.is_not(None),
                c.is_deleted == 0,
                c.status.in_((MatchStatus.PENDING, MatchStatus.BOUND)),
            )
            .limit(1)
        )
        if represented is None:
            if connection.scalar(select(c.id).where(*unassigned)) is None:
                inserted(
                    connection,
                    talent_match_candidate,
                    resume_id=resume_id,
                    status=MatchStatus.PENDING,
                    bind_type=CandidateBindType.MANUAL,
                    score=0,
                    matched_evidence={"outcome": "unassigned"},
                    rule_version="review",
                    **actor_fields(actor),
                )
            return
    connection.execute(
        update(talent_match_candidate)
        .where(*unassigned, c.status == MatchStatus.PENDING)
        .values(is_deleted=c.id, updated_by=actor)
    )


def expire_candidates(connection, resume_id, candidate_ids, actor):
    c = talent_match_candidate.c
    filters = [
        c.resume_id == resume_id,
        c.is_deleted == 0,
        c.status == MatchStatus.PENDING,
    ]
    if candidate_ids is not None:
        filters.append(c.id.in_(candidate_ids))
    connection.execute(
        update(talent_match_candidate)
        .where(*filters)
        .values(is_deleted=c.id, updated_by=actor)
    )


def decide_candidate(connection, resume_id, talent_id, status: MatchStatus, actor):
    if status != MatchStatus.REJECTED:
        raise ValueError("Use add_binding to confirm a candidate atomically")
    c = talent_match_candidate.c
    return bool(
        connection.execute(
            update(talent_match_candidate)
            .where(
                c.resume_id == resume_id,
                c.talent_id == talent_id,
                c.is_deleted == 0,
                c.status == MatchStatus.PENDING,
            )
            .values(
                status=status,
                bind_type=CandidateBindType.MANUAL,
                reviewed_by=actor,
                reviewed_at=database_now(connection),
                updated_by=actor,
            )
        ).rowcount
    )


def mark_revised_source_pending(connection, resume_id, actor):
    """Queue an existing portrait when its confirmed source receives a new revision."""
    binding = current_binding(connection, resume_id)
    if not binding:
        return
    talent_id = binding["talent_id"]
    # All binding changes lock the résumé first. Serialize with publishers on
    # the owner before changing its profile so they cannot commit an older state.
    owner = lock_talents(connection, [talent_id]).get(talent_id)
    if not owner or not owner["available"] or not owner["resume_primary_id"]:
        return
    p = talent_portrait.c
    affected = [
        p.talent_id == talent_id,
        p.is_deleted == 0,
        p.state.not_in((ProfileState.PENDING, ProfileState.UPDATE_PENDING)),
    ]
    if owner["resume_primary_id"] != resume_id:
        s = talent_portrait_supplement.c
        affected.append(
            select(s.id)
            .where(
                s.talent_id == talent_id,
                s.source_resume_id == resume_id,
                s.is_deleted == 0,
                s.revoked_at.is_(None),
            )
            .exists()
        )
    result = connection.execute(
        update(talent_portrait)
        .where(*affected)
        .values(
            state=case(
                (p.profile_version > 0, ProfileState.UPDATE_PENDING),
                else_=ProfileState.PENDING,
            ),
            updated_by=actor,
        )
    )
    if result.rowcount:
        mark_search_dirty(connection, talent_id)


def mark_profile_pending(connection, talent_id, actor):
    primary = connection.scalar(
        select(talent.c.resume_primary_id).where(talent.c.id == talent_id)
    )
    p = talent_portrait.c
    if primary is None:
        connection.execute(
            update(talent_portrait)
            .where(p.talent_id == talent_id, p.is_deleted == 0)
            .values(state=ProfileState.WITHDRAWN, updated_by=actor)
        )
        mark_search_dirty(connection, talent_id)
        return
    statement = mysql_insert(talent_portrait).values(
        talent_id=talent_id,
        profile_version=0,
        state=ProfileState.PENDING,
        **actor_fields(actor),
    )
    connection.execute(
        statement.on_duplicate_key_update(
            state=case(
                (p.profile_version > 0, ProfileState.UPDATE_PENDING),
                else_=ProfileState.PENDING,
            ),
            updated_by=actor,
        )
    )
    mark_search_dirty(connection, talent_id)
