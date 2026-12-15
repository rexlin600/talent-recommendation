"""Compare confirmed résumé demographics against a published job condition."""

from calendar import monthrange
from dataclasses import dataclass, replace
from datetime import date

from sqlalchemy import select, tuple_

from app.common.enums.resume_enums import ResumeStatus
from app.models.resume import resume, resume_archive_state, resume_basic
from app.schemas.talent.occupational_facts import OccupationalLocation
from app.schemas.talent.profile import ProfileEvidence
from app.services.talent.profile.residence import residence_code

_GENDER_LABELS = {1: "男", 2: "女"}


@dataclass(frozen=True)
class PublishedDemographics:
    resume_id: int
    revision: int
    record_id: int
    gender_code: int | None = None
    birth_year: int | None = None
    birth_month: int | None = None
    birth_day: int | None = None
    current_city_code: str | None = None
    current_location: str | None = None
    current_location_raw: str | None = None

    def _source(self, snippet: str) -> dict:
        return {
            "resume_id": str(self.resume_id),
            "revision": self.revision,
            "source_type": "resume_basic",
            "record_id": str(self.record_id),
            "snippet": snippet,
        }

    def residence(self) -> OccupationalLocation | None:
        """Read only this confirmed primary revision, including pre-index international labels."""
        label = self.current_location_raw or self.current_location
        if not label:
            return None
        return OccupationalLocation(
            code=self.current_city_code,
            label=label,
            source=self._source(label),
        )

    def evidence(self, snippet: str) -> list[ProfileEvidence]:
        return [ProfileEvidence(**self._source(snippet))]


def _published_resume_key(publication):
    return publication.get("published_resume_id"), publication.get(
        "published_resume_revision"
    )


def read_published_demographics_batch(connection, publications):
    """Fetch only the confirmed basics of the primary revisions selected for this operation."""
    keys = {
        key
        for publication in publications
        if None not in (key := _published_resume_key(publication))
    }
    if not keys:
        return {}

    r, state, basic = resume.c, resume_archive_state.c, resume_basic.c
    rows = connection.execute(
        select(
            basic.resume_id,
            state.revision,
            basic.id.label("record_id"),
            basic.gender_code,
            basic.birth_year,
            basic.birth_month,
            basic.birth_day,
            basic.current_city_code,
            basic.current_location_raw,
            basic.current_location,
        )
        .select_from(
            resume.join(resume_archive_state, state.resume_id == r.id).join(
                resume_basic, basic.resume_id == r.id
            )
        )
        .where(
            tuple_(r.id, state.revision).in_(keys),
            state.confirmed_at.is_not(None),
            r.status != ResumeStatus.INVALID,
            r.is_deleted == 0,
            basic.is_deleted == 0,
        )
    ).mappings()
    published = {}
    for row in rows:
        item = PublishedDemographics(**row)
        if not item.current_city_code:
            label = item.current_location_raw or item.current_location
            if code := residence_code(connection, label):
                item = replace(item, current_city_code=code)
        published[item.resume_id, item.revision] = item
    return published


def read_published_demographics(connection, publication):
    return read_published_demographics_batch(connection, (publication,)).get(
        _published_resume_key(publication)
    )


def _age_range(
    demographics: PublishedDemographics, as_of: date
) -> tuple[int, int] | None:
    year, month, day = (
        demographics.birth_year,
        demographics.birth_month,
        demographics.birth_day,
    )
    if year is None or (day is not None and month is None):
        return None
    try:
        if month is None:
            earliest, latest = date(year, 1, 1), date(year, 12, 31)
        else:
            earliest = date(year, month, day if day is not None else 1)
            latest = date(
                year, month, day if day is not None else monthrange(year, month)[1]
            )
    except ValueError:
        return None
    if latest > as_of:
        return None

    def age_on(birth: date) -> int:
        return (
            as_of.year
            - birth.year
            - ((as_of.month, as_of.day) < (birth.month, birth.day))
        )

    return age_on(latest), age_on(earliest)


def compare_demographic(
    kind, demographics, as_of, *, gender=None, minimum=None, maximum=None
):
    if kind == "gender_declaration":
        recorded = (
            _GENDER_LABELS.get(demographics.gender_code) if demographics else None
        )
        if recorded is None:
            return "unknown", "当前确认档案未填写性别", []
        observation = f"已确认性别为{recorded}"
        return (
            "supported" if recorded == gender else "gap",
            observation,
            demographics.evidence(observation),
        )

    if kind != "age_declaration":
        raise ValueError(f"Unexpected demographic criterion: {kind}")
    if demographics is None or (bounds := _age_range(demographics, as_of)) is None:
        return "unknown", "当前确认档案缺少有效出生日期，无法计算年龄", []
    youngest, oldest = bounds
    age = str(youngest) if youngest == oldest else f"{youngest}–{oldest}"
    observation = f"按已确认的出生信息计算，现年 {age} 周岁"
    evidence = demographics.evidence(observation)
    if (minimum is not None and oldest < minimum) or (
        maximum is not None and youngest > maximum
    ):
        return "gap", observation, evidence
    if (minimum is not None and youngest < minimum) or (
        maximum is not None and oldest > maximum
    ):
        return (
            "unknown",
            observation + "，现有出生信息无法确定是否符合年龄要求",
            evidence,
        )
    return "supported", observation, evidence
