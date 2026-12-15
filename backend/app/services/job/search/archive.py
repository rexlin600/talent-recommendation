"""Batch read of the current non-contact job archive and approved employer facts."""

from collections import defaultdict

from sqlalchemy import JSON, column, select, table

from app.common.util.search_document import plain
from app.dao.job.requirements import read_job_requirements_version
from app.models import job as j

# Explicit whitelist: uploads, parsing prompts, private contact rows and application
# metadata are never copied into the search model.
_CHAPTERS = (
    (
        j.job_basic,
        "basic",
        (
            "title title_concept_code company_name industry_name industry_concept_code source_job_no "
            "status planned_headcount open_headcount recruitment_purpose expected_start_date urgency "
            "employment_type work_mode recruiting_started_on recruiting_ends_on position_coefficient "
            "performance_coefficient headcount_change_note"
        ),
    ),
    (j.job_duty, "duty", "summary_text responsibilities work_context job_notes"),
    (j.job_work_content, "content", "content_summary content_items content_notes"),
    (
        j.job_qualification,
        "qualification",
        "qualification_summary qualifications qualification_notes",
    ),
    (
        j.job_compensation,
        "compensation",
        "salary_min salary_max salary_currency salary_period salary_notes benefits benefit_notes",
    ),
    (
        j.job_work_address,
        "addresses",
        (
            "sort_order work_city province_name city_name district_name province_code city_code district_code "
            "location_text address_detail"
        ),
    ),
    (
        j.job_work_time,
        "schedule",
        "schedule_text start_time end_time break_text rest_text",
    ),
    (
        j.job_interview,
        "interviews",
        "round_no process_summary mode schedule_text feedback_time materials",
    ),
    (j.job_onboarding, "onboarding", "need_offer items notes"),
    (
        j.job_plan,
        "plans",
        (
            "stage_type summary_text duration_value duration_unit pay_policy "
            "off_job_training pay_description assessment_items assessment_text notes"
        ),
    ),
    (
        j.job_portrait,
        "publication",
        "facts_token change_token is_calibrated published_producer_version state facet_version lexicon_version",
    ),
)
_ORDER = {"addresses": "sort_order", "interviews": "round_no", "plans": "stage_type"}


def _employers(conn, docs):
    # A textual match alone cannot disambiguate employers with the same name.
    names = {
        d["company"]
        for d in docs.values()
        if d.get("company") and d["company"] != "未提及"
    }
    if not names:
        return {}
    company = table(
        "kb_company",
        column("id"),
        column("company_name"),
        column("state"),
        column("is_deleted"),
        column("main_business"),
        column("aliases", JSON),
        column("industry_json", JSON),
    )
    c = company.c
    matches = defaultdict(list)
    for row in conn.execute(
        select(company).where(
            c.company_name.in_(names),
            c.state == 1,
            c.is_deleted == 0,
        )
    ).mappings():
        if row["company_name"] in names:
            matches[row["company_name"]].append(plain(row))
    unique = {name: values[0] for name, values in matches.items() if len(values) == 1}
    codes = {
        code
        for row in unique.values()
        for code in row.get("industry_json") or []
        if isinstance(code, str)
    }
    labels = {}
    if codes:
        industry = table(
            "kb_industry",
            *(
                column(k)
                for k in ("concept_code", "concept_name", "state", "is_deleted")
            ),
        )
        i = industry.c
        labels = dict(
            conn.execute(
                select(i.concept_code, i.concept_name).where(
                    i.concept_code.in_(codes),
                    i.state == 1,
                    i.is_deleted == 0,
                )
            ).all()
        )
    for row in unique.values():
        row["industries"] = [
            (code, labels[code])
            for code in row.get("industry_json") or []
            if isinstance(code, str) and code in labels
        ]
    return unique


def load(conn, docs):
    archives = {key: {k: [] for k in _ORDER} for key in docs}
    for model, chapter, names in _CHAPTERS:
        c = model.c
        query = (
            select(c.job_id, c.id, *(c[k] for k in names.split()))
            .where(c.job_id.in_(docs.keys()), c.is_deleted == 0)
            .order_by(c.job_id, c[_ORDER.get(chapter, "id")])
        )
        for row in conn.execute(query).mappings():
            item = plain({k: v for k, v in row.items() if k != "job_id"})
            archive = archives[row["job_id"]]
            if chapter in _ORDER:
                archive[chapter].append(item)
            else:
                archive[chapter] = item
    employers = _employers(conn, docs)
    for key, archive in archives.items():
        doc = docs[key]
        archive["employer"] = employers.get(doc.get("company"), {})
        publication = archive.get("publication") or {}
        current = publication.get("facts_token") == doc[
            "facts_token"
        ] and publication.get("change_token")
        if doc.get("ready") and (
            current != doc["portrait_token"]
            or publication["id"] != doc["header"]["job_profile_id"]
        ):
            raise ValueError("职位画像与档案版本不一致")
        if not current:
            archive.pop("publication", None)
        elif not doc.get("ready"):
            # A paused job may still have a current portrait, accessible for management.
            archive["conditions"] = plain(
                read_job_requirements_version(conn, publication["id"], current)
            )
    return archives
