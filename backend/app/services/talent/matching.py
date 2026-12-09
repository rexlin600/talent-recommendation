"""Decide identity matches using the résumé transaction's current evidence."""

from collections import defaultdict
from dataclasses import dataclass
from typing import NamedTuple, TypedDict

from sqlalchemy import case, func, or_, select
from sqlalchemy.engine import Connection, RowMapping

from app.common.enums.resume_enums import ResumeStatus
from app.common.enums.talent_enums import MatchStatus
from app.common.util.resume_contact_mask import ResumeContactMask
from app.common.util.resume_crypto_util import ResumeCrypto
from app.common.util.resume_profile_util import normalize_contact_value
from app.common.util.resume_text_util import resume_compact_key
from app.dao import talent_construction as dao
from app.dao.talent_sources import primary_resume_source
from app.models.resume import resume_basic
from app.models.talent import talent
from app.schemas.resume.profile import ResumeProfile
from app.schemas.resume.response import (
    ContactEvidence,
    CorroboratingEvidence,
    IdentityConflict,
    MatchCandidate,
    TalentOutcome,
    TalentReviewReason,
)
from app.services.talent.identity import (
    CONTACT_TYPES,
    contact_prints,
    month_bounds,
    profile_prints,
)

RULE_VERSION = "identity-v1"
EXPERIENCE_EVIDENCE: dict[str, CorroboratingEvidence] = {
    "SCHOOL_NAME": "EDUCATION",
    "COMPANY_NAME": "WORK",
    "PROJECT_NAME": "PROJECT",
}
CORROBORATING_TYPES = ("NAME", "EDUCATION", "WORK", "PROJECT")
CONFLICT_TYPES = ("NAME_CONFLICT", "BIRTH_DATE_CONFLICT", "UNAVAILABLE")
BIRTH_FIELDS = ("birth_year", "birth_month", "birth_day")


class CandidateEvidence(TypedDict):
    contact_types: list[ContactEvidence]
    corroborating_types: list[CorroboratingEvidence]
    conflicts: list[IdentityConflict]
    can_confirm: bool


class Candidate(NamedTuple):
    talent_id: int
    score: int
    evidence: CandidateEvidence


@dataclass(frozen=True)
class Decision:
    outcome: TalentOutcome | None = None
    talent_id: int | None = None
    candidates: tuple[Candidate, ...] = ()
    review_reason: TalentReviewReason | None = None


def lock_identity_changes(
    connection: Connection,
    row: RowMapping,
    crypto: ResumeCrypto,
    profile: ResumeProfile | None = None,
    *,
    allowed: bool | None = None,
) -> list[RowMapping]:
    """Lock affected contact fingerprints after locking their résumé."""
    old = dao.identity_rows(connection, row["id"])
    digests = {entry["key_hash"] for entry in old if entry["key_type"] in CONTACT_TYPES}
    permission = row["identity_match_allowed"] if allowed is None else allowed
    if profile is not None and permission:
        digests.update(
            mark.key_hash
            for contact in profile.contacts
            for mark in contact_prints(crypto, contact)
        )
    dao.lock_buckets(connection, digests)
    return old


def _fingerprint_key(row):
    return row["key_type"], row["key_variant"], row["key_hash"]


def _name_and_birth_evidence(profile, documents, resume_id):
    corroborating = defaultdict(set)
    conflicts = defaultdict(set)
    name = resume_compact_key(profile.basic.name or "")
    birth = {key: getattr(profile.basic, key) for key in BIRTH_FIELDS}
    for document in documents:
        if document["resume_id"] == resume_id:
            continue
        owner = document["talent_id"]
        other_name = resume_compact_key(document["name"] or "")
        if name and other_name:
            if name == other_name:
                corroborating[owner].add("NAME")
            else:
                conflicts[owner].add("NAME_CONFLICT")
        if any(
            value is not None and document[key] is not None and value != document[key]
            for key, value in birth.items()
        ):
            conflicts[owner].add("BIRTH_DATE_CONFLICT")
    return corroborating, conflicts


def _experience_ranges(marks, observed_at):
    intervals = defaultdict(set)
    for mark in marks:
        if mark.key_type not in EXPERIENCE_EVIDENCE:
            continue
        bounds = month_bounds(
            mark.period_start, mark.period_end, mark.is_ongoing, observed_at
        )
        if bounds is not None:
            intervals[mark.key].add(bounds)
    return intervals


def _matched_candidates(connection, row, profile, marks):
    contact_keys = {mark.key for mark in marks if mark.key_type in CONTACT_TYPES}
    contacts = defaultdict(set)
    available = set()
    for hit in dao.match_identities(connection, list(contact_keys)):
        if hit["source_resume_id"] == row["id"]:
            continue
        talent_id = hit["talent_id"]
        contacts[talent_id].add(hit["key_type"])
        if hit["available"]:
            available.add(talent_id)

    corroborating, conflicts = _name_and_birth_evidence(
        profile,
        dao.matching_documents(connection, sorted(available)) if available else (),
        row["id"],
    )
    intervals = _experience_ranges(marks, row["fetched_at"])
    if available and intervals:
        for hit in dao.match_identities(
            connection, list(intervals), talent_ids=sorted(available)
        ):
            if hit["source_resume_id"] == row["id"]:
                continue
            bounds = month_bounds(
                hit["period_start"],
                hit["period_end"],
                hit["is_ongoing"],
                hit["observed_at"],
            )
            if bounds is not None and any(
                start <= bounds[1] and bounds[0] <= end
                for start, end in intervals[_fingerprint_key(hit)]
            ):
                corroborating[hit["talent_id"]].add(
                    EXPERIENCE_EVIDENCE[hit["key_type"]]
                )

    hits = []
    for talent_id, contact_types in contacts.items():
        if talent_id not in available:
            conflicts[talent_id].add("UNAVAILABLE")
        evidence = CandidateEvidence(
            contact_types=[kind for kind in CONTACT_TYPES if kind in contact_types],
            corroborating_types=[
                kind for kind in CORROBORATING_TYPES if kind in corroborating[talent_id]
            ],
            conflicts=[kind for kind in CONFLICT_TYPES if kind in conflicts[talent_id]],
            can_confirm=not conflicts[talent_id],
        )
        # Sort on independent evidence categories. The score cannot authorize a bind.
        score = len(evidence["contact_types"]) * 10 + len(
            evidence["corroborating_types"]
        )
        hits.append(Candidate(talent_id, score, evidence))
    return tuple(sorted(hits, key=lambda hit: (-hit.score, hit.talent_id)))


def _review_reason(evidence, *, rejected: bool) -> TalentReviewReason:
    if len(evidence) > 1:
        return "multiple_candidates"
    if not evidence:
        return "candidate_rejected" if rejected else "profile_review"
    single = evidence[0]
    if "UNAVAILABLE" in single["conflicts"]:
        return "restricted_candidate"
    if single["conflicts"]:
        return "identity_conflict"
    if len(single["corroborating_types"]) < 2:
        return "insufficient_corroboration"
    return "candidate_rejected" if rejected else "profile_review"


def _rejected_candidates(history):
    return {
        row["talent_id"] for row in history if row["status"] == MatchStatus.REJECTED
    }


def evaluate_matches(
    connection: Connection,
    row: RowMapping,
    profile: ResumeProfile,
    crypto: ResumeCrypto,
    *,
    auto_eligible: bool,
) -> Decision:
    """Evaluate the current revision after acquiring its contact buckets."""
    if not row["identity_match_allowed"]:
        return Decision(review_reason="permission_required")
    marks = profile_prints(crypto, profile, row["fetched_at"])
    if not any(mark.key_type in CONTACT_TYPES for mark in marks):
        return Decision(review_reason="missing_contact")
    rejected = _rejected_candidates(
        dao.candidate_rows(connection, row["id"], include_rejected_history=True)
    )
    hits = _matched_candidates(connection, row, profile, marks)
    candidates = tuple(hit for hit in hits if hit.talent_id not in rejected)
    if auto_eligible and not rejected:
        if not hits:
            return Decision(outcome="new")
        if len(hits) == 1:
            hit = hits[0]
            if (
                hit.evidence["can_confirm"]
                and len(hit.evidence["corroborating_types"]) >= 2
            ):
                return Decision(
                    outcome="existing", talent_id=hit.talent_id, candidates=candidates
                )
    return Decision(
        candidates=candidates,
        review_reason=_review_reason(
            [hit.evidence for hit in candidates], rejected=bool(rejected)
        ),
    )


def _public_people(connection, ids):
    t = talent.c
    retained = or_(
        t.retention_until.is_(None), t.retention_until >= func.current_date()
    )
    records = connection.execute(
        select(
            t.id,
            case((retained, resume_basic.c.name)).label("name"),
            dao.available_talent().label("available"),
        )
        .select_from(primary_resume_source())
        .where(t.id.in_(ids), t.tenant_id == 0, t.is_deleted == 0)
    ).mappings()
    return {row["id"]: row for row in records}


def _stored_public_evidence(raw):
    # Persisted JSON may be from an older rule. Expose only the known public labels.
    raw = raw if isinstance(raw, dict) else {}
    contacts, corroborating, conflicts = (
        value if isinstance(value, list) else []
        for value in (
            raw.get("contact_types"),
            raw.get("corroborating_types"),
            raw.get("conflicts"),
        )
    )
    public_conflicts = [kind for kind in CONFLICT_TYPES if kind in conflicts]
    return CandidateEvidence(
        contact_types=[kind for kind in CONTACT_TYPES if kind in contacts],
        corroborating_types=[
            kind for kind in CORROBORATING_TYPES if kind in corroborating
        ],
        conflicts=public_conflicts,
        can_confirm=raw.get("can_confirm") is True and not public_conflicts,
    )


def public_review(
    connection: Connection,
    row: RowMapping,
    profile: ResumeProfile | None,
    *,
    crypto: ResumeCrypto | None = None,
) -> tuple[list[MatchCandidate], TalentReviewReason | None]:
    if row["status"] != ResumeStatus.REVIEW or row["confirmed_at"] is not None:
        return [], None
    if not row["identity_match_allowed"]:
        return [], "permission_required"
    if profile is None:
        return [], "profile_review"
    if not any(normalize_contact_value(contact) for contact in profile.contacts):
        return [], "missing_contact"

    history = dao.candidate_rows(connection, row["id"], include_rejected_history=True)
    rejected = bool(_rejected_candidates(history))
    pending = [item for item in history if item["status"] == MatchStatus.PENDING]
    if not pending:
        return [], _review_reason([], rejected=rejected)

    ids = [item["talent_id"] for item in pending]
    people = _public_people(connection, ids)
    if crypto is None:
        valid_sources = set(
            connection.scalars(
                dao.source_query(talent.c.id).where(talent.c.id.in_(ids)).distinct()
            )
        )
        evidence_by_id = {
            item["talent_id"]: _stored_public_evidence(item["matched_evidence"])
            for item in pending
            if item["talent_id"] in valid_sources
        }
    else:
        marks = profile_prints(crypto, profile, row["fetched_at"])
        evidence_by_id = {
            hit.talent_id: hit.evidence
            for hit in _matched_candidates(connection, row, profile, marks)
        }

    mask = ResumeContactMask(profile.contacts)
    candidates = []
    evidence_list = []
    for talent_id in ids:
        person, evidence = people.get(talent_id), evidence_by_id.get(talent_id)
        if person is None or evidence is None:
            continue
        if not person["available"]:
            conflicts = set(evidence["conflicts"]) | {"UNAVAILABLE"}
            evidence = {
                **evidence,
                "conflicts": [kind for kind in CONFLICT_TYPES if kind in conflicts],
                "can_confirm": False,
            }
        candidates.append(
            MatchCandidate(
                talent_id=str(talent_id), name=mask.text(person["name"]), **evidence
            )
        )
        evidence_list.append(evidence)
    return candidates, _review_reason(evidence_list, rejected=rejected)
