"""Load the current comparison inputs and run the recommendation rules."""

from collections.abc import Iterator
from dataclasses import replace

from sqlalchemy import Connection, Engine, select

from app.common.enums.talent_enums import ProfileState
from app.common.util.database_util import database_now
from app.common.util.residence_util import (
    LOCAL,
    stated_expected_cities,
    stated_residences,
)
from app.dao.job.published import read_job_requirements
from app.dao.knowledge.catalog import current_lexicon_version
from app.exception.error_codes import ErrorCode
from app.exception.errors import BusinessError
from app.models.talent import talent, talent_portrait
from app.schemas.recommendation.fit import (
    CatalogTarget,
    JobComparison,
    ManualTarget,
    Target,
)
from app.services.job.portrait.declarations import local_declarations
from app.services.job.portrait.knowledge import resolve_portrait_terms
from app.services.job.portrait.rules import (
    is_recommendation_condition,
    published_hard_requirement,
)
from app.services.knowledge.concepts import requirement_expansions
from app.services.recommendation.demographic_qualification import (
    read_published_demographics,
)
from app.services.recommendation.job_fit import (
    _DEMOGRAPHIC_FACETS,
    Criterion,
    catalog_criteria,
    compare_criteria,
    manual_criterion,
    portrait_criteria,
)
from app.services.recommendation.opportunity import assess_opportunities
from app.services.recommendation.relevance import occupation_relevance
from app.services.talent.profile.facet_projection import (
    published_work_evidence,
    read_published_match_facts,
)
from app.services.talent.profile.service import read_current_profile
from app.services.talent.profile.visibility import current_publications


def manual_criteria(
    connection: Connection, target: ManualTarget
) -> Iterator[Criterion]:
    """Apply the same five fields to ad hoc comparisons as to published jobs."""
    basic = []
    for text in target.required:
        declarations = [
            (kind, label)
            for kind, label, _, _ in local_declarations(text)
            if kind in _DEMOGRAPHIC_FACETS
        ]
        places = stated_expected_cities(text, text) or stated_residences(text, text)
        declarations.extend(
            ("current_location", city) for city in places if city != LOCAL
        )
        if declarations:
            basic.extend(
                {"tier": "hard", "kind": kind, "label": label, "basis": "explicit"}
                for kind, label in declarations
            )
            continue
        entry = manual_criterion(text, False)
        required = entry.kind in {"degree", "years"}
        yield replace(
            entry, required=required, tier="hard" if required else "preferred"
        )
    resolve_portrait_terms(
        connection, [r for r in basic if r["kind"] == "current_location"]
    )
    yield from portrait_criteria(basic, enforce_published_hard=True)
    for tier, texts in (("preferred", target.preferred), ("tag", target.bonus)):
        for text in texts:
            yield replace(manual_criterion(text, False), tier=tier)


def _published_career(connection, talent_id, profile_version):
    profile = talent_portrait.c
    return connection.execute(
        select(profile.id, profile.total_work_months).where(
            profile.talent_id == talent_id,
            profile.profile_version == profile_version,
            profile.state == ProfileState.AVAILABLE,
            profile.is_deleted == 0,
        )
    ).first()


def compare_job(engine: Engine, talent_id: int, target: Target) -> JobComparison:
    with engine.connect() as connection:
        t, p = talent.c, talent_portrait.c
        candidates = connection.execute(
            select(
                t.id,
                t.state,
                t.resume_primary_id.label("primary_resume_id"),
                p.state.label("profile_state"),
                p.profile_version,
            )
            .select_from(talent.join(talent_portrait, t.id == p.talent_id))
            .where(
                t.id == talent_id,
                t.tenant_id == 0,
                t.is_deleted == 0,
                p.is_deleted == 0,
            )
        ).mappings()
        publication = current_publications(
            connection, candidates, for_directory=True
        ).get(talent_id)
        if (
            not publication
            or publication["profile_version"] != target.expected_profile_version
        ):
            raise BusinessError(
                ErrorCode.VERSION_CONFLICT, "人才画像已更新，请刷新后重新对照"
            )
        header = {}
        if isinstance(target, CatalogTarget):
            header, rows = read_job_requirements(
                connection,
                int(target.job_id),
                expected_portrait_token=target.expected_change_token,
            )
            if header.get("portrait_token"):
                rows = [row for row in rows if is_recommendation_condition(row)]
            title = header["title"] or f"岗位 #{target.job_id}"
            header["comparison_lexicon_version"] = current_lexicon_version(connection)
            expansions = requirement_expansions(
                connection, header["comparison_lexicon_version"], rows
            )
            criteria = list(
                catalog_criteria(
                    header, rows, expansions=expansions, enforce_published_hard=True
                )
            )
        else:
            title = target.title
            criteria = list(manual_criteria(connection, target))
        needs_duration = any(rule.needs_duration for rule in criteria)
        version = publication["profile_version"]
        snapshot = read_published_match_facts(
            connection,
            publication["profile_id"],
            version,
            include_work_evidence=needs_duration,
        )
        if snapshot is not None:
            portrait, months, proof = (
                snapshot,
                snapshot.total_work_months,
                snapshot.work_evidence,
            )
        else:
            if publication.get("facet_version"):
                raise BusinessError(
                    ErrorCode.VERSION_CONFLICT, "当前画像缺少匹配事实，请重新发布画像"
                )
            portrait = read_current_profile(connection, talent_id)
            if (
                portrait.state != ProfileState.AVAILABLE
                or portrait.profile_version != version
            ):
                raise BusinessError(
                    ErrorCode.VERSION_CONFLICT, "人才画像已更新，请刷新后重新对照"
                )
            career = _published_career(connection, talent_id, version)
            months = career.total_work_months if career else None
            proof = (
                published_work_evidence(connection, career.id, version)
                if career and months is not None and needs_duration
                else []
            )
        assessed_on = database_now(connection).date()
        demographics = (
            read_published_demographics(connection, publication)
            if any(rule.needs_basic_facts for rule in criteria)
            else None
        )
    results = compare_criteria(
        portrait,
        criteria,
        months,
        assessed_on,
        strict=isinstance(target, CatalogTarget),
        work_evidence=proof,
        job_header=header,
        demographics=demographics,
    )
    occupational_target = header.get("occupational_target")
    occupational_matches = (
        list(occupation_relevance(header, portrait, results).values())
        if occupational_target is not None
        else []
    )
    if isinstance(target, CatalogTarget) and header.get("portrait_token"):
        results.extend(
            assess_opportunities(
                portrait,
                header,
                [row for row in rows if not published_hard_requirement(row)],
                assessed_on,
            ).results
        )
    return JobComparison(
        occupational_target=occupational_target,
        occupational_matches=occupational_matches,
        title=title,
        profile_version=version,
        job_change_token=header.get("portrait_token"),
        facet_version=header.get("facet_version"),
        lexicon_version=header.get("comparison_lexicon_version"),
        results=results,
    )
