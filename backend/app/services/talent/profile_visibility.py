"""Resolve which published portraits are still current, and preview them for a directory page."""

from collections import defaultdict

from sqlalchemy import JSON, func, or_, select

from app.common.enums.resume_enums import ResumeStatus
from app.common.enums.talent_enums import ProfileState, RiskStatus, TalentState
from app.common.util.resume_contact_mask import ResumeContactMask
from app.dao.talent_profile import _read_catalog
from app.models.resume import (
    resume,
    resume_education,
    resume_intent,
    resume_project_experience,
    resume_work_experience,
)
from app.models.talent import (
    talent_profile,
    talent_profile_capability,
    talent_profile_finding,
    talent_profile_qualification,
    talent_profile_supplement,
    talent_profile_tag,
    talent_resume,
)
from app.services.talent.profile_dimensions import (
    education_label,
    education_quote,
    experience_label,
    experience_quote,
    intent_detail,
    intent_label,
)
from app.services.talent.profile_display import (
    CAREER_FIELDS,
    DIMENSION_LABELS,
    FACET_LIMIT,
    TAG_CATEGORIES,
)
from app.services.talent.profile_risk import RISK_CHECKS, RULE_VERSION

_MASK = ResumeContactMask([])
_RISK_COLUMNS = {key: talent_profile.c[f"risk_{key}"] for key, _ in RISK_CHECKS}
_WORK_COLUMNS = (
    "company_name",
    "role_name",
    "responsibilities",
    "position_title",
    "work_content",
    "work_achievements",
)
_PROJECT_COLUMNS = (
    "company_name",
    "role_name",
    "responsibilities",
    "project_name",
    "project_content",
    "project_achievements",
)
_INTENT_COLUMNS = (
    "expected_title",
    "expected_position_concept_code",
    "expected_city",
    "expected_industry",
    "expected_function",
    "expected_job_type",
    "salary_text",
    "salary_min",
    "salary_max",
    "salary_currency",
    "salary_period",
    "notice_period_days",
)
_EDUCATION_COLUMNS = (
    "school_id",
    "school_name",
    "degree_name",
    "education_level",
    "major_name",
    "coursework",
)


def current_publications(connection, rows, *, for_directory=False):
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
        talent_profile.c,
        talent_resume.c,
        resume.c,
        talent_profile_supplement.c,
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
    stored = connection.execute(
        select(
            p.talent_id,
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
            p.risk_rule_version,
            p.risk_assessed_on,
            *_RISK_COLUMNS.values(),
        ).where(
            p.talent_id.in_(ids), p.is_deleted == 0, p.state == ProfileState.AVAILABLE
        )
    ).mappings()
    live_sources = set(
        connection.execute(
            select(link.talent_id, r.id, r.revision)
            .select_from(talent_resume.join(resume, r.id == link.resume_id))
            .where(
                link.talent_id.in_(ids),
                link.is_deleted == 0,
                r.is_deleted == 0,
                r.confirmed_at.is_not(None),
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
            primary == candidates[owner]["primary_resume_id"]
            and any(source["resume_id"] == primary for source in sources)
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
    return current


def _facet(key, labels):
    values = list(dict.fromkeys(_MASK.text(label) for label in labels))
    return {
        "key": key,
        "label": DIMENSION_LABELS[key],
        "count": len(labels),
        "values": values[:FACET_LIMIT],
        # 与画像详情同一口径：来源明细数封顶 5 级；列表雷达只用它表达资料多少。
        "score": min(5, len(labels)) if labels else None,
    }


def _risk(publication):
    if publication.get("risk_rule_version") != RULE_VERSION:
        return None
    verdicts = {key: publication[f"risk_{key}"] for key, _ in RISK_CHECKS}
    if any(value is None for value in verdicts.values()):
        return None
    labels = [
        label for key, label in RISK_CHECKS if verdicts[key] == RiskStatus.TRIGGERED
    ]
    return {
        "assessed_on": publication["risk_assessed_on"],
        "triggered_count": len(labels),
        "insufficient_count": sum(
            value == RiskStatus.INSUFFICIENT for value in verdicts.values()
        ),
        "labels": labels,
        "insufficient_labels": [
            label
            for key, label in RISK_CHECKS
            if verdicts[key] == RiskStatus.INSUFFICIENT
        ],
    }


def _typed_rows(connection, model, owners, *columns):
    c = model.c
    return connection.execute(
        select(c.talent_id, *columns)
        .where(c.talent_id.in_(owners), c.is_deleted == 0)
        .order_by(c.talent_id, c.id)
    ).mappings()


def _resume_rows(connection, model, primary, adopted, columns):
    """Read the primary rows plus the adopted records of one résumé detail table."""
    c = model.c
    scope = c.resume_id.in_(primary)
    records = [record for table, record in adopted if table == model.name]
    if records:
        scope = or_(scope, c.id.in_(records))
    return connection.execute(
        select(c.id, c.resume_id, *(c[name] for name in columns))
        .where(c.is_deleted == 0, scope)
        .order_by(c.resume_id, c.sort_no, c.id)
    ).mappings()


def published_previews(connection, rows):
    """Read the typed facts behind every current talent on one directory page."""
    current = current_publications(connection, rows, for_directory=True)
    if not current:
        return {}
    snapshots = {
        owner: {
            "highlights": [],
            "skills": publication["source_manifest"]["preview"]["skills"],
            "facets": [
                {
                    "key": key,
                    "label": label,
                    **publication["source_manifest"]["preview"]["facets"][key],
                }
                for key, label in DIMENSION_LABELS.items()
            ],
            "risk": _risk(publication),
        }
        for owner, publication in current.items()
        if publication["source_manifest"].get("preview")
    }
    f = talent_profile_finding.c
    highlights = defaultdict(list)
    for row in connection.execute(
        select(f.talent_id, f.title)
        .where(f.talent_id.in_(current), f.finding_type == 1, f.is_deleted == 0)
        .order_by(f.talent_id, f.id)
    ).mappings():
        if len(highlights[row["talent_id"]]) < 2:
            highlights[row["talent_id"]].append(_MASK.text(row["title"]))
    for owner, snapshot in snapshots.items():
        snapshot["highlights"] = highlights[owner]
    current = {owner: item for owner, item in current.items() if owner not in snapshots}
    if not current:
        return snapshots
    owners = list(current)
    labels = {owner: defaultdict(list) for owner in owners}

    # Certificates and awards precede languages inside the credential dimension.
    for row in _typed_rows(
        connection,
        talent_profile_qualification,
        owners,
        talent_profile_qualification.c.qualification_name,
    ):
        labels[row["talent_id"]]["credential_language"].append(
            row["qualification_name"]
        )
    for row in _typed_rows(
        connection,
        talent_profile_capability,
        owners,
        talent_profile_capability.c.capability_type,
        talent_profile_capability.c.capability_name,
    ):
        key = "credential_language" if row["capability_type"] == 4 else "skill_method"
        labels[row["talent_id"]][key].append(row["capability_name"])
    for row in _typed_rows(
        connection,
        talent_profile_tag,
        owners,
        talent_profile_tag.c.tag_type,
        talent_profile_tag.c.tag_name,
    ):
        _, key = TAG_CATEGORIES.get(row["tag_type"], ("其他", None))
        if key:
            labels[row["talent_id"]][key].append(row["tag_name"])

    # Experience, education and intent stay in the résumé rows they were read from.
    primary = {
        item["source_manifest"]["primary_resume_id"]: owner
        for owner, item in current.items()
    }
    supplement_ids = [
        key
        for item in current.values()
        for key in item["source_manifest"].get("supplement_ids", [])
    ]
    adopted = {}
    if supplement_ids:
        s = talent_profile_supplement.c
        adopted = {
            (row["source_type"], row["source_record_id"]): row["talent_id"]
            for row in connection.execute(
                select(s.talent_id, s.source_type, s.source_record_id).where(
                    s.id.in_(supplement_ids),
                    s.talent_id.in_(owners),
                    s.is_deleted == 0,
                    s.revoked_at.is_(None),
                )
            ).mappings()
        }

    def owner_of(table, row):
        return primary.get(row["resume_id"]) or adopted.get((table, row["id"]))

    for model, columns, is_job in (
        (resume_work_experience, _WORK_COLUMNS, True),
        (resume_project_experience, _PROJECT_COLUMNS, False),
    ):
        for row in _resume_rows(connection, model, primary, adopted, columns):
            owner = owner_of(model.name, row)
            if owner and experience_quote(row, is_job):
                labels[owner]["experience"].append(experience_label(row, is_job))

    schools = list(
        _resume_rows(
            connection,
            resume_education,
            primary,
            adopted,
            _EDUCATION_COLUMNS,
        )
    )
    knowledge = _read_catalog(
        connection, "school", {row["school_id"] for row in schools if row["school_id"]}
    )
    for row in schools:
        owner = owner_of(resume_education.name, row)
        if owner and education_quote(row):
            school = knowledge.get(str(row["school_id"]), {})
            labels[owner]["education"].append(education_label(row, school))

    c = resume_intent.c
    intents = list(
        connection.execute(
            select(c.id, c.resume_id, *(c[name] for name in _INTENT_COLUMNS))
            .where(c.is_deleted == 0, c.resume_id.in_(primary), c.is_primary == 1)
            .order_by(c.resume_id, c.sort_no, c.id)
        ).mappings()
    )
    knowledge = _read_catalog(
        connection,
        "position",
        {
            row["expected_position_concept_code"]
            for row in intents
            if row["expected_position_concept_code"]
        },
    )
    for row in intents:
        if row["expected_title"] or intent_detail(row):
            position = knowledge.get(str(row["expected_position_concept_code"]), {})
            labels[primary[row["resume_id"]]]["intent"].append(
                intent_label(row, position)
            )

    return snapshots | {
        owner: {
            "highlights": highlights[owner],
            "skills": labels[owner]["skill_method"][:3],
            "facets": [_facet(key, labels[owner][key]) for key in DIMENSION_LABELS],
            "risk": _risk(item),
        }
        for owner, item in current.items()
    }
