"""Current recruitment-stage evidence scoped to one confirmed primary résumé."""

import re
import unicodedata
from dataclasses import dataclass
from datetime import date, datetime

from sqlalchemy import and_, case, or_, select, tuple_

from app.common.enums.resume_enums import ParseStatus, ResumeStatus
from app.common.enums.talent_enums import ProfileState
from app.models.parsing import ParseBatchType, parse_snapshot
from app.models.resume import (
    resume,
    resume_archive_state,
    resume_basic,
    resume_education,
)
from app.models.talent import talent, talent_portrait
from app.schemas.talent.profile import ProfileEvidence

# Identity declarations only. Titles, duties, hiring audiences and intentions are not identities.
_IDENTITY = re.compile(
    r"(?P<owner>(?:本人|我)(?:目前|现在|当前)?(?:是|为|属于|系)?(?:一名)?|"
    r"(?:目前|现在|当前)(?:是|为|属于|系)?(?:一名)?|"
    r"(?:本人身份|当前身份|身份|学生身份|工作年限|工作经验|人员类别|求职身份):)?"
    r"(?:(?P<year>(?:20)?[0-9]{2})(?:年|届))?"
    r"(?P<stage>应届(?:毕业)?生|应届|在校生|实习生|在读学生|在读)"
)
_NEGATIVE = re.compile(
    r"(?:并非|不是|不属于|非|已非|不再是|曾是|曾为|以前是)(应届|在读|在校|实习)"
)
_SECTION = re.compile(
    r"^(?:工作经历|工作经验|项目经历|求职意向|求职目标|岗位职责|招聘要求|期望岗位|任职要求)[:：]?$"
)


@dataclass(frozen=True, slots=True)
class StageClaim:
    stage: str
    year: int
    evidence: ProfileEvidence


@dataclass(frozen=True, slots=True)
class StageFacts:
    observed_on: date
    claims: tuple[StageClaim, ...]


def _year_hint(features):
    years = set()
    for group in features:
        for item in group.items:
            if item.historical or item.basis != "education_record":
                continue
            for field in item.fields:
                if field.key == "period" and (
                    end := re.search(r"— (\d{4})(?:-\d{2}){0,2}$", field.value)
                ):
                    years.add(int(end[1]))
    return max(years, default=None)


def _day(value):
    return value.date() if isinstance(value, datetime) else value


def _identity_claims(value, *, raw, observed_on, declared_on, graduate_year):
    if not value:
        return
    text = unicodedata.normalize("NFKC", value)
    negative = set(_NEGATIVE.findall(text))
    for line in text.splitlines():
        if raw and _SECTION.fullmatch(line.strip()):
            break
        for clause in re.split(r"[。；;|]", line):
            label = re.sub(r"\s+", "", clause).strip("·*-")
            if not (m := _IDENTITY.fullmatch(label)):
                continue
            stage = m["stage"]
            if stage[:2] in negative:
                continue
            if stage.startswith("应届"):
                stage = "应届生"
            elif stage.startswith("在读"):
                stage = "在校生"
            # A bare title in a document can describe an earlier job or a job search.
            if raw and not m["owner"] and not (stage == "应届生" and m["year"]):
                continue
            if m["year"]:
                year = int(m["year"])
                if year < 100:
                    year += 2000
            elif declared_on:
                year = declared_on.year
            elif stage == "应届生" and graduate_year:
                year = graduate_year
            else:
                continue
            # A collection timestamp alone does not prove a graduation cohort.
            if year != observed_on.year or (
                stage == "应届生" and graduate_year and year != graduate_year
            ):
                continue
            yield stage, year, label


def _claims(row, features):
    declared_on = _day(row["source_updated_at"])
    observed_on = declared_on or _day(row["fetched_at"])
    origin = {"resume_id": str(row["resume_id"]), "revision": row["revision"]}
    if row["basic_id"]:
        graduate_year = _year_hint(features)
        for raw, value in ((False, row["self_evaluation"]), (True, row["raw_text"])):
            for stage, year, label in _identity_claims(
                value,
                raw=raw,
                observed_on=observed_on,
                declared_on=declared_on,
                graduate_year=graduate_year,
            ):
                yield StageClaim(
                    stage,
                    year,
                    ProfileEvidence(
                        **origin,
                        source_type="resume_basic",
                        record_id=str(row["basic_id"]),
                        snippet=label,
                    ),
                )
    # Even a date-only education entry has an explicit enrolment flag.
    if (
        row["education_id"]
        and not row["end_date"]
        and (not row["start_date"] or row["start_date"] <= observed_on)
    ):
        yield StageClaim(
            "在校生",
            observed_on.year,
            ProfileEvidence(
                **origin,
                source_type="resume_education",
                record_id=str(row["education_id"]),
                snippet="就读状态：在读",
            ),
        )


def stage_facts_batch(connection, snapshots):
    """Bind only live editions. Do not send document bodies or job-search text to ES."""
    if not snapshots:
        return {}
    p, t, r, s, b, e, x = (
        talent_portrait.c,
        talent.c,
        resume.c,
        resume_archive_state.c,
        resume_basic.c,
        resume_education.c,
        parse_snapshot.c,
    )
    raw = case(
        (
            and_(
                s.manual_profile_protection.is_(None),
                x.finished_at == s.confirmed_at,
                or_(
                    x.raw_text.contains("应届"),
                    x.raw_text.contains("在校生"),
                    x.raw_text.contains("在读"),
                    x.raw_text.contains("实习生"),
                ),
            ),
            x.raw_text,
        )
    )
    stmt = (
        select(
            p.id,
            p.profile_version,
            r.id.label("resume_id"),
            s.revision,
            r.fetched_at,
            x.source_updated_at,
            b.id.label("basic_id"),
            b.self_evaluation,
            raw.label("raw_text"),
            e.id.label("education_id"),
            e.start_date,
            e.end_date,
        )
        .select_from(
            talent_portrait.join(talent, t.id == p.talent_id)
            .join(resume, r.id == p.published_resume_id)
            .join(resume_archive_state, s.resume_id == r.id)
            .outerjoin(resume_basic, and_(b.resume_id == r.id, b.is_deleted == 0))
            .outerjoin(
                resume_education,
                and_(e.resume_id == r.id, e.is_deleted == 0, e.is_ongoing == 1),
            )
            .outerjoin(
                parse_snapshot,
                and_(
                    x.id == s.profile_parse_task_id,
                    x.instance_id == r.id,
                    x.batch_type == ParseBatchType.RESUME,
                    x.status == ParseStatus.SUCCEEDED,
                    x.is_deleted == 0,
                ),
            )
        )
        .where(
            tuple_(p.id, p.profile_version).in_(list(snapshots)),
            p.state == ProfileState.AVAILABLE,
            p.is_deleted == 0,
            t.is_deleted == 0,
            t.tenant_id == 0,
            t.resume_primary_id == r.id,
            r.is_deleted == 0,
            r.status != ResumeStatus.INVALID,
            s.confirmed_at.is_not(None),
            p.published_resume_revision == s.revision,
        )
        .order_by(p.id, e.id)
    )
    dates, claims = {}, {}
    for row in connection.execute(stmt).mappings():
        key = row["id"], row["profile_version"]
        dates[key] = _day(row["source_updated_at"] or row["fetched_at"])
        group = claims.setdefault(key, {})
        for claim in _claims(row, snapshots[key].feature_groups):
            group.setdefault(claim.stage, claim)
    return {
        key: StageFacts(day, tuple(claims[key].values())) for key, day in dates.items()
    }
