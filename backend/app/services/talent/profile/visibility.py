"""Resolve which published portraits are still current, and preview them for a directory page."""

from collections import defaultdict

from sqlalchemy import JSON, and_, func, or_, select, tuple_

from app.common.constants.talent_constants import DIMENSION_LABELS
from app.common.enums.resume_enums import ResumeStatus
from app.common.enums.talent_enums import ProfileState, RiskStatus, TalentState
from app.common.util.project_industry_context import employer_nature_label
from app.common.util.resume_contact_mask import ResumeContactMask
from app.dao.talent.profile import freeze_inputs
from app.models.resume import (
    resume,
    resume_archive_source,
    resume_archive_state,
    resume_education,
    resume_work_experience,
)
from app.models.talent import (
    talent_portrait,
    talent_portrait_evidence,
    talent_portrait_finding,
    talent_portrait_supplement,
    talent_resume,
)
from app.services.talent.profile.dimensions import WORK, generate_dimensions
from app.services.talent.profile.display import (
    CAREER_FIELDS,
    occupation_preview,
    restore_published_semantics,
)
from app.services.talent.profile.features import occupational_features
from app.services.talent.profile.risk import (
    BASE_RISK_CHECKS,
    CAREER_OVERLAP_KEY,
    RISK_CHECKS,
    RULE_VERSION,
    TIMELINE_RISK_PRODUCERS,
    timeline_overlap_checks,
)

_MASK = ResumeContactMask([])
_VERDICTS = {
    "triggered": RiskStatus.TRIGGERED,
    "not_triggered": RiskStatus.NOT_TRIGGERED,
    "insufficient": RiskStatus.INSUFFICIENT,
}


def current_publications(connection, rows, *, for_directory=False, sources_only=False):
    """Return the stored publication of each talent whose sources are still the live ones."""
    candidates = {
        row["id"]: row
        for row in rows
        if row["state"] == TalentState.ACTIVE
        and row["profile_state"] == ProfileState.AVAILABLE
        and row["primary_resume_id"]
        and row["profile_version"]
    }
    if not candidates:
        return {}
    p, link, r, s = (
        talent_portrait.c,
        talent_resume.c,
        resume.c,
        talent_portrait_supplement.c,
    )
    ids = list(candidates)
    manifest = (
        func.json_remove(
            p.source_manifest,
            "$.knowledge",
            "$.catalog_fields",
            "$.resume_review_sources",
            type_=JSON,
        ).label("source_manifest")
        if for_directory
        else p.source_manifest
    )
    if sources_only:
        manifest = func.json_object(
            "primary_resume_id",
            func.json_extract(p.source_manifest, "$.primary_resume_id"),
            "sources",
            func.json_extract(p.source_manifest, "$.sources"),
            "supplement_ids",
            func.coalesce(
                func.json_extract(p.source_manifest, "$.supplement_ids"),
                func.json_array(),
            ),
            type_=JSON,
        ).label("source_manifest")
    stored = connection.execute(
        select(
            p.talent_id,
            p.id.label("profile_id"),
            p.profile_version,
            p.facet_version,
            p.lexicon_version,
            p.published_resume_id,
            p.published_resume_revision,
            *([] if sources_only else [p.build_meta]),
            manifest,
            p.assessed_at,
            p.generated_at,
            *(
                []
                if for_directory
                else [
                    p.generator_version,
                    p.summary_text,
                    *(p[name] for name in CAREER_FIELDS),
                ]
            ),
        ).where(
            p.talent_id.in_(ids), p.is_deleted == 0, p.state == ProfileState.AVAILABLE
        )
    ).mappings()
    live_sources = set(
        connection.execute(
            select(link.talent_id, r.id, resume_archive_state.c.revision)
            .select_from(
                talent_resume.join(resume_archive_source, r.id == link.resume_id)
            )
            .where(
                link.talent_id.in_(ids),
                link.is_deleted == 0,
                r.is_deleted == 0,
                resume_archive_state.c.confirmed_at.is_not(None),
                r.status != ResumeStatus.INVALID,
            )
        )
    )
    live_adoptions = set(
        connection.execute(
            select(s.talent_id, s.id).where(
                s.talent_id.in_(ids), s.is_deleted == 0, s.revoked_at.is_(None)
            )
        )
    )
    current = {}
    for row in stored:
        owner = row["talent_id"]
        manifest = row["source_manifest"]
        if not isinstance(manifest, dict):
            continue
        primary = manifest.get("primary_resume_id")
        sources = manifest.get("sources") or []
        if (
            row["profile_version"] == candidates[owner]["profile_version"]
            and primary
            == row["published_resume_id"]
            == candidates[owner]["primary_resume_id"]
            and any(
                source["resume_id"] == primary
                and source["revision"] == row["published_resume_revision"]
                for source in sources
            )
            and all(
                (owner, source["resume_id"], source["revision"]) in live_sources
                for source in sources
            )
            and all(
                (owner, key) in live_adoptions
                for key in manifest.get("supplement_ids", [])
            )
        ):
            current[owner] = dict(row)
    if current and not sources_only:
        owners = {
            (row["profile_id"], row["profile_version"]): row for row in current.values()
        }
        f = talent_portrait_finding.c
        career_verdict = (f.producer_key == RULE_VERSION) & f.finding_code.in_(
            [key for key, _ in BASE_RISK_CHECKS]
        )
        timeline_verdict = or_(
            *(
                and_(f.producer_key == producer, f.finding_code == key)
                for key, producer in TIMELINE_RISK_PRODUCERS.items()
            )
        )
        for row in connection.execute(
            select(
                f.profile_id,
                f.profile_version,
                f.finding_code,
                f.finding_type,
                f.verdict,
                f.title,
            )
            .where(
                tuple_(f.profile_id, f.profile_version).in_(list(owners)),
                f.is_deleted == 0,
            )
            .where(
                (f.finding_type == 1)
                | ((f.finding_type == 3) & (career_verdict | timeline_verdict))
            )
            .order_by(f.profile_id, f.display_order, f.id)
        ).mappings():
            publication = owners[(row["profile_id"], row["profile_version"])]
            if row["finding_type"] == 3:
                publication.setdefault("risks", {})[row["finding_code"]] = row[
                    "verdict"
                ]
            else:
                publication.setdefault("highlights", []).append(
                    _MASK.text(row["title"])
                )
    return current


def published_risk_verdicts(publication):
    statuses = publication.get("risks", {})
    verdicts = {key: _VERDICTS.get(statuses.get(key)) for key, _ in BASE_RISK_CHECKS}
    if not all(verdicts.values()):
        return None
    verdicts.update(
        {
            key: status
            for key in TIMELINE_RISK_PRODUCERS
            if (status := _VERDICTS.get(statuses.get(key)))
        }
    )
    return verdicts


def _risk(publication):
    if not (verdicts := published_risk_verdicts(publication)):
        return None
    labels = [
        label for key, label in RISK_CHECKS if verdicts.get(key) == RiskStatus.TRIGGERED
    ]
    insufficient_labels = [
        label
        for key, label in RISK_CHECKS
        if verdicts.get(key) == RiskStatus.INSUFFICIENT
    ]
    return {
        "assessed_on": publication["assessed_at"].date(),
        "triggered_count": len(labels),
        "insufficient_count": len(insufficient_labels),
        "labels": labels,
        "insufficient_labels": insufficient_labels,
    }


def _preview(connection, owner, publication):
    preview = (publication["build_meta"] or {}).get("preview")
    if (
        preview
        and "profile_role_tags" in preview
        and not any(
            employer_nature_label(name) for name in preview.get("industries") or []
        )
    ):
        return preview
    p = talent_portrait.c
    manifest = connection.scalar(
        select(p.source_manifest).where(
            p.id == publication["profile_id"],
            p.profile_version == publication["profile_version"],
            p.state == ProfileState.AVAILABLE,
            p.is_deleted == 0,
        )
    )
    inputs = (
        freeze_inputs(connection, owner, published_manifest=manifest)
        if manifest is not None
        else None
    )
    if inputs is None:
        return preview
    inputs = restore_published_semantics(connection, publication, inputs)
    dimensions = generate_dimensions(inputs, publication["assessed_at"])
    features = occupational_features(
        inputs, dimensions, publication["assessed_at"].date()
    )
    occupation = occupation_preview(dimensions, features)
    if preview:
        return preview | occupation
    return {
        **occupation,
        "skills": list(
            dict.fromkeys(
                _MASK.text(item["label"]) for item in dimensions["skill_method"]
            )
        )[:3],
        "facets": {
            key: {
                "values": list(
                    dict.fromkeys(_MASK.text(item["label"]) for item in items)
                )[:2],
                "count": len(items),
                "score": min(
                    5,
                    len(
                        {
                            (
                                ref["source_type"],
                                ref["source_resume_id"],
                                ref["source_record_id"],
                            )
                            for item in items
                            for ref in item["evidence"]
                        }
                    ),
                )
                or None,
            }
            for key, items in dimensions.items()
        },
    }


def _timeline_source_rows(connection, model, resume_ids, identity_fields):
    c = model.c
    rows = connection.execute(
        select(
            c.resume_id,
            c.id,
            c.start_date,
            c.start_precision,
            c.end_date,
            c.end_precision,
            c.is_ongoing,
            *(c[field] for field in identity_fields),
        )
        .where(c.resume_id.in_(resume_ids), c.is_deleted == 0)
        .order_by(c.resume_id, c.sort_no, c.id)
    ).mappings()
    by_resume = defaultdict(list)
    for row in rows:
        by_resume[row["resume_id"]].append(row)
    return by_resume


def _published_full_time_pairs(connection, publications):
    sources = {
        (publication["profile_id"], publication["profile_version"]): publication
        for publication in publications
        if publication["risks"]["date_conflict"] == "triggered"
    }
    covered = defaultdict(set)
    if not sources:
        return covered
    f, e = talent_portrait_finding.c, talent_portrait_evidence.c
    rows = connection.execute(
        select(
            f.profile_id,
            f.profile_version,
            f.id,
            e.source_resume_id,
            e.source_revision,
            e.source_record_id,
        )
        .join(
            talent_portrait_evidence,
            and_(
                e.profile_id == f.profile_id,
                e.profile_version == f.profile_version,
                e.target_kind == "finding",
                e.target_id == f.id,
                e.is_deleted == 0,
            ),
        )
        .where(
            tuple_(f.profile_id, f.profile_version).in_(list(sources)),
            f.finding_type == 2,
            f.finding_code == "OVERLAPPING_FULL_TIME",
            f.verdict == "date_conflict",
            f.producer_key == RULE_VERSION,
            f.is_deleted == 0,
            e.source_type == WORK,
        )
    )
    pairs = defaultdict(set)
    for profile_id, version, finding, source, revision, record in rows:
        publication = sources[profile_id, version]
        if (
            source == publication["published_resume_id"]
            and revision == publication["published_resume_revision"]
        ):
            pairs[profile_id, finding].add((WORK, source, record))
    for (profile_id, _), pair in pairs.items():
        if len(pair) == 2:
            covered[profile_id].add(frozenset(pair))
    return covered


def _add_timeline_overlap_previews(connection, publications):
    # A current publication already verified the primary résumé and revision.
    legacy = {
        publication["published_resume_id"]: publication
        for publication in publications
        if (verdicts := published_risk_verdicts(publication))
        and TIMELINE_RISK_PRODUCERS.keys() - verdicts.keys()
    }
    if not legacy:
        return
    schools = _timeline_source_rows(
        connection,
        resume_education,
        legacy,
        (
            "school_id",
            "school_name",
            "major_concept_code",
            "major_name",
            "education_level",
            "degree_name",
        ),
    )
    work = _timeline_source_rows(
        connection,
        resume_work_experience,
        legacy,
        (
            "company_id",
            "company_name",
            "position_concept_code",
            "position_title",
            "role_name",
            "employment_type",
        ),
    )
    covered = _published_full_time_pairs(
        connection,
        (
            publication
            for publication in legacy.values()
            if CAREER_OVERLAP_KEY not in published_risk_verdicts(publication)
        ),
    )
    for resume_id, publication in legacy.items():
        checks = timeline_overlap_checks(
            schools[resume_id],
            work[resume_id],
            publication["assessed_at"].date(),
            covered_work_pairs=covered[publication["profile_id"]],
        )
        for check in checks:
            if publication["risks"].get(check["key"]) not in _VERDICTS:
                publication["risks"][check["key"]] = check["status"]


def published_previews(connection, rows):
    """Return a compact projection of each visible portrait's publication."""
    current = current_publications(connection, rows, for_directory=True)
    _add_timeline_overlap_previews(connection, current.values())
    return {
        owner: {
            "highlights": publication.get("highlights", [])[:2],
            "skills": preview["skills"],
            "facets": [
                {"key": key, "label": label, **preview["facets"][key]}
                for key, label in DIMENSION_LABELS.items()
            ],
            "risk": _risk(publication),
            "industries": preview.get("industries", []),
            "positions": preview.get("positions", []),
            "profile_role_tags": preview.get("profile_role_tags", []),
        }
        for owner, publication in current.items()
        if (preview := _preview(connection, owner, publication))
    }
