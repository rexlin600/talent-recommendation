"""Assemble candidate cards from the window snapshot and visible profile revisions."""

from collections import defaultdict
from datetime import date
from unicodedata import category

from sqlalchemy import and_, select

from app.common.util.project_industry_context import employer_nature_label
from app.common.util.resume_contact_mask import ResumeContactMask
from app.common.util.resume_response_util import _age_on
from app.dao.talent_sources import primary_resume_city
from app.models.recommendation import recommend_match_item
from app.models.resume import (
    resume,
    resume_archive_state,
    resume_basic,
    resume_education,
    resume_intent,
    resume_work_experience,
)
from app.models.talent import talent, talent_portrait
from app.schemas.job_portrait import canonical_portrait_tier
from app.schemas.recommendation import (
    RecommendationCandidate,
    RecommendationProfileSummary,
)
from app.services.talent.directory import directory_resume_source
from app.services.talent.recommendation_feedback import feedback_by_item
from app.services.talent.search_projection import can_recommend

_PROFILE_MASK = ResumeContactMask([])


def _name_label(value):
    # A parsed "name" is untrusted text, not a contact field. Fall back to the
    # talent id instead of exposing pasted phone numbers, emails or markup.
    value = (value or "").strip()
    if not value or not any(char.isalpha() for char in value):
        return None
    if not all(
        char.isalpha() or category(char).startswith("M") or char in " .·・-'’"
        for char in value
    ):
        return None
    return value


def _profile_label(value):
    normalized = " ".join((value or "").split())
    return _PROFILE_MASK.text(normalized) if normalized else None


def _occupation_labels(values, fallback, *, industry=False):
    labels = (
        label
        for value in [*(values if isinstance(values, list) else ()), fallback]
        if isinstance(value, str)
        and not (industry and employer_nature_label(value))
        and (label := _profile_label(value))
    )
    return list(dict.fromkeys(labels))[:3]


def _profile_summary(row, today: date) -> RecommendationProfileSummary:
    preview = row.occupation if isinstance(row.occupation, dict) else {}
    return RecommendationProfileSummary(
        gender_code=row.gender_code if row.gender_code in {1, 2} else None,
        age=_age_on(row.birth_year, row.birth_month, row.birth_day, today),
        age_reported=False,
        recent_position=_profile_label(row.position_title),
        recent_company=_profile_label(row.company_name),
        education_level=row.education_level
        if row.education_level in {1, 2, 3, 4, 5, 6}
        else None,
        school_name=_profile_label(row.school_name),
        education_status={0: "ended", 1: "ongoing"}.get(row.is_ongoing),
        total_work_months=row.total_work_months,
        current_location=_profile_label(row.current_location),
        expected_title=_profile_label(row.expected_title),
        expected_city=_profile_label(row.expected_city),
        expected_industry=_profile_label(row.expected_industry),
        expected_function=_profile_label(row.expected_function),
        job_search_status=row.job_search_status
        if row.job_search_status in {1, 2, 3}
        else None,
        industries=_occupation_labels(
            preview.get("industries"), row.industry_name, industry=True
        ),
        positions=_occupation_labels(preview.get("positions"), row.position_title),
    )


def _visible_profiles(connection, visible, today):
    if not visible:
        return {}
    versions = {row["talent_id"]: row["profile_version"] for row in visible}
    t, p, r = talent.c, talent_portrait.c, resume.c
    basic, work, education, intent = (
        resume_basic.c,
        resume_work_experience.c,
        resume_education.c,
        resume_intent.c,
    )
    rows = connection.execute(
        select(
            t.id,
            p.profile_version,
            basic.name,
            basic.gender_code,
            basic.birth_year,
            basic.birth_month,
            basic.birth_day,
            work.position_title,
            work.company_name,
            work.industry_name,
            education.education_level,
            education.school_name,
            education.is_ongoing,
            p.total_work_months,
            p.build_meta["preview"].label("occupation"),
            primary_resume_city(
                basic.current_city_code,
                basic.current_location_raw,
                basic.current_location,
            ).label("current_location"),
            intent.expected_title,
            primary_resume_city(
                intent.expected_city_code,
                intent.expected_city_raw,
                intent.expected_city,
            ).label("expected_city"),
            intent.expected_industry,
            intent.expected_function,
            t.job_search_status,
        )
        .select_from(
            directory_resume_source(
                intent_extra_fields=("expected_industry", "expected_function")
            ).join(talent_portrait, and_(p.talent_id == t.id, p.is_deleted == 0))
        )
        .where(
            t.id.in_(versions),
            can_recommend(today),
            r.id == p.published_resume_id,
            resume_archive_state.c.revision == p.published_resume_revision,
        )
    )
    # Only the published revision used for this match may appear on its card.
    return {
        row.id: (_name_label(row.name), _profile_summary(row, today))
        for row in rows
        if versions[row.id] == row.profile_version
    }


def _window_item_details(connection, identifiers):
    if not identifiers:
        return {}
    match = recommend_match_item.c
    grouped = defaultdict(list)
    for row_id, detail in connection.execute(
        select(match.window_item_id, match.result)
        .where(match.window_item_id.in_(identifiers))
        .order_by(match.qualification.desc(), match.id)
    ):
        grouped[row_id].append(detail)
    return grouped


def _candidate_card(row, profile, requirements, feedback) -> RecommendationCandidate:
    detail = row["score_detail"] or {}
    display_name, summary = profile
    # Older windows kept their requirement rows and priority hits in score_detail.
    if not requirements:
        requirements = [
            item | {"tier": canonical_portrait_tier(item["tier"])}
            if item.get("tier")
            else item
            for item in detail.get("requirements", [])
        ]
    return RecommendationCandidate(
        match_id=str(row["match_id"]),
        talent_id=str(row["talent_id"]),
        display_name=display_name,
        profile_summary=summary,
        position=row["position"],
        profile_version=row["profile_version"],
        score=row["score"],
        preferred_hits=list(
            detail.get("preferred_hits", detail.get("priority_hits", ()))
        ),
        tag_hits=list(detail.get("tag_hits", ())),
        reason=row["reason_summary"],
        requirements=requirements,
        intent_status=detail.get("intent_status", "unknown"),
        intent_fields=detail.get("intent_fields", []),
        feedback=feedback,
    )


def window_candidates(
    connection, visible, today: date, *, archived: bool
) -> list[RecommendationCandidate]:
    # Archived seats retain their evidence and feedback, but never use current
    # identifying profile fields. Fetch each dataset once for the whole window.
    profiles = {} if archived else _visible_profiles(connection, visible, today)
    item_ids = [row["item_id"] for row in visible]
    details = _window_item_details(connection, item_ids)
    feedback = feedback_by_item(connection, item_ids)
    return [
        _candidate_card(
            row,
            profiles.get(row["talent_id"], (None, None)),
            details.get(row["item_id"]),
            feedback.get(row["item_id"], []),
        )
        for row in visible
    ]
