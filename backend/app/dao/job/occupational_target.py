"""Read occupational comparison inputs from one confirmed archive revision."""

from collections import defaultdict

from sqlalchemy import and_, select

from app.common.enums.job_enums import JobParseStatus
from app.common.util.resume_text_util import resume_lookup_key
from app.models.job import (
    job,
    job_basic,
    job_duty,
    job_parse_snapshot,
    job_work_content,
)
from app.models.knowledge import CATALOGS
from app.models.parsing import ParseBatchType
from app.services.job.knowledge import resolve_job_industry_name
from app.services.job.portrait.diagnostics import project_requirements, source_notices
from app.services.job.portrait.occupational_target import build_occupational_target
from app.services.resume.dictionary import _catalog_entries, _entry_names


def read_occupational_target(
    connection, job_id, facts_token, requirements, *, notices=None
):
    j, b = job.c, job_basic.c
    d, w, s = job_duty.c, job_work_content.c, job_parse_snapshot.c
    row = (
        connection.execute(
            select(
                b.id.label("basic_id"),
                b.title,
                b.title_concept_code,
                b.industry_name,
                b.industry_concept_code,
                d.id.label("duty_id"),
                d.responsibilities,
                d.summary_text,
                w.id.label("content_id"),
                w.content_items,
                w.content_summary,
                s.id.label("snapshot_id"),
                s.input_text,
                s.raw_text,
            )
            .select_from(
                job.join(job_basic, and_(b.job_id == j.id, b.is_deleted == 0))
                .outerjoin(job_duty, and_(d.job_id == j.id, d.is_deleted == 0))
                .outerjoin(job_work_content, and_(w.job_id == j.id, w.is_deleted == 0))
                .outerjoin(
                    job_parse_snapshot,
                    and_(
                        s.id == j.parse_snapshot_id,
                        s.job_id == j.id,
                        s.batch_type == ParseBatchType.JOB,
                        s.status == JobParseStatus.SUCCEEDED,
                        s.is_deleted == 0,
                    ),
                )
            )
            .where(j.id == job_id, j.is_deleted == 0, j.facts_token == facts_token)
        )
        .mappings()
        .one_or_none()
    )
    if row is None:
        return {"positions": [], "industries": [], "work_content": []}
    from app.services.job.portrait.verification import preference_check

    project_sources = project_requirements(row, requirements)
    if any(
        r["kind"] == "education_mode"
        and r["label"] == "统招本科"
        and r.get("enabled", True)
        for r in requirements
    ):
        for condition in requirements:
            if (check := preference_check(condition)) and check.key == "public":
                condition["school_degree"] = "本科"
    for condition in requirements:
        if str(condition["id"]) in project_sources:
            condition["project_requirement"] = True
    target = build_occupational_target(
        row,
        requirements,
        resolve_job_industry_name(connection, row["industry_concept_code"]),
    )
    # Text-only archived industries can participate in the same released hierarchy
    # as coded profile facts. A shared alias must resolve to exactly one concept.
    spec = CATALOGS["industry"]
    unresolved = [item for item in target["industries"] if not item["concept_code"]]
    if unresolved:
        exact, aliases = defaultdict(set), defaultdict(set)
        for entry in _catalog_entries(
            connection, spec, names=[item["label"] for item in unresolved]
        ):
            code = entry[spec.reference]
            exact[resume_lookup_key(entry[spec.label])].add(code)
            for name in _entry_names(entry, spec.label):
                aliases[name].add(code)
        for item in unresolved:
            key = resume_lookup_key(item["label"])
            matches = exact.get(key) or aliases.get(key, ())
            if len(matches) == 1:
                item["concept_code"] = next(iter(matches))
    if notices is not None:
        notices.extend(
            source_notices(row, target, requirements, project_sources=project_sources)
        )
    return target
