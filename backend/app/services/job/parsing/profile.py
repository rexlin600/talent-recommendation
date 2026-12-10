"""Build a job profile and related records from a single set of observations."""

import re
from collections.abc import Sequence
from decimal import Decimal

from app.common.enums.job_enums import (
    EmploymentType,
    JobUrgency,
    RecruitmentPurpose,
    WorkMode,
)
from app.services.job.document import JobDocument

from .employment import (
    ACCEPTANCE_LABELS,
    add_benefits,
    add_compensation,
    add_employment_stages,
)
from .evidence import ParsedJob, ParseState
from .interviews import add_interviews_and_contacts
from .observations import QUALIFICATION_LABELS, Observation
from .schedule import add_work_schedule
from .values import (
    ITEM_SEPARATOR,
    archive_text,
    compact_text,
    enum_value,
    ordered_items,
    parse_date,
    parse_headcount,
    scaled_number,
    split_terms,
)

_TEXT_FIELDS = {
    "title": 192,
    "job_notes": 16000,
    "salary_notes": None,
    "benefit_notes": None,
}


_ENUMS = {
    "urgency": {
        JobUrgency.NORMAL: ("1", "普通", "一般", "正常", "normal"),
        JobUrgency.URGENT: ("2", "紧急", "急招", "urgent"),
        JobUrgency.CRITICAL: ("3", "特急", "非常紧急", "critical"),
    },
    "recruitment_purpose": {
        RecruitmentPurpose.DEMAND: ("1", "实际需求", "业务需求", "项目需求", "demand"),
        RecruitmentPurpose.PIPELINE: ("2", "人才储备", "人才获取", "储备", "pipeline"),
    },
    "employment_type": {
        EmploymentType.FULL_TIME: ("1", "全职", "fulltime"),
        EmploymentType.PART_TIME: ("2", "兼职", "parttime"),
        EmploymentType.INTERNSHIP: ("3", "实习", "internship"),
        EmploymentType.CONTRACTOR: ("4", "合同用工", "外包", "contractor"),
    },
    "work_mode": {
        WorkMode.ON_SITE: ("1", "现场", "坐班", "线下", "onsite"),
        WorkMode.HYBRID: ("2", "混合", "混合办公", "hybrid"),
        WorkMode.REMOTE: ("3", "远程", "远程办公", "remote"),
    },
}


_SPECIAL_CONTEXT = re.compile(
    r"高空作业|高温作业|低温作业|交通不便|夜班|露天作业|井下作业|噪音环境|粉尘环境"
)


def _form_work_locations(items: list[Observation]) -> list[dict]:
    rows = []
    for item in items:
        province, city, district, address = (item.value.split("\t") + [""] * 4)[:4]
        display = archive_text("/".join(filter(None, (province, city, district))), 128)
        address = archive_text(address, 300)
        if display or address:
            row = {"sort_order": len(rows) + 1, "location_text": display or address}
            if display:
                row["work_city"] = display
            if address:
                row["address_detail"] = address
            rows.append(row)
    return rows


def _add_basic_fields(state: ParseState) -> None:
    for field_name, maximum in _TEXT_FIELDS.items():
        state.set_text(field_name, state.collect(field_name), maximum)
    state.set_text("source_job_no", state.collect("source_job_key"), 128)
    absent_names = {"", "—", "-", "--", "无", "未提及", "未知", "未填写", "n/a"}
    for source in ("company_name", "customer_name", "project_fallback_customer_name"):
        company = state.collect(source)
        if company is None:
            # Contradictory names need review; a lower-priority source cannot resolve them.
            if state.by_field[source]:
                break
            continue
        if compact_text(company.value) in absent_names:
            continue
        state.set_text("company_name", company, 192)
        if "company_name" not in state.evidence:
            state.evidence["company_name"] = [state.quote(company)]
        break
    state.profile.setdefault("company_name", "未提及")


def _add_duties(state: ParseState) -> None:
    duties = state.collect("responsibilities")
    source_summary = state.collect("summary_text") or state.collect("introduction")
    if duties and (responsibilities := ordered_items(duties.value)):
        state.record_profile("responsibilities", responsibilities, duties)
    summary_basis = duties or source_summary
    if summary_basis and (parts := ordered_items(summary_basis.value)):
        state.record_profile("summary_text", "；".join(parts[:5])[:100], summary_basis)
        state.evidence["summary_text"] = [state.quote(summary_basis)]
    content = state.collect("content_items")
    if content and (items := ordered_items(content.value)):
        state.record_profile("content_items", items, content)
        if not state.by_field["content_summary"]:
            state.record_profile("content_summary", "；".join(items[:5])[:100], content)
    for field, limit in (
        ("content_summary", 100),
        ("content_notes", 16000),
        ("qualification_summary", 100),
        ("qualification_notes", 16000),
    ):
        state.set_text(field, state.collect(field), limit)
    context = state.collect("work_context")
    if context and (
        items := split_terms(context.value, ITEM_SEPARATOR, 100, 16000, unique=True)
    ):
        state.record_profile("work_context", items, context)
    else:
        context_sources = [item for item in (duties, source_summary, content) if item]
        context_sources.extend(state.by_field["schedule_text"])
        contexts = []
        for item in context_sources:
            for match in _SPECIAL_CONTEXT.finditer(item.value):
                if not re.search(
                    r"(?:不需(?:要)?|不用|无(?:需)?|没有|不上|不排|不做)\s*$",
                    item.value[max(0, match.start() - 5) : match.start()],
                ):
                    contexts.append(match[0])
                    state.evidence.setdefault("work_context", []).append(
                        state.quote(item)
                    )
        if contexts:
            state.profile["work_context"] = list(dict.fromkeys(contexts))
            state.confidence["work_context"] = 1.0


def _add_recruiting(state: ParseState) -> None:
    state.set_text(
        "headcount_change_note",
        state.collect("headcount_change_note"),
        2000,
        state.recruiting,
    )
    if item := state.collect("open_headcount"):
        if (number := parse_headcount(item.value)) is not None:
            state.recruiting["open_headcount"] = number
        else:
            state.review("open_headcount")
    if len(state.by_field["title"]) == 1 and state.by_field["title"][0].inferred:
        state.review("title", "岗位名称取自首行，请核对。")

    for field_name, converter in (
        ("planned_headcount", parse_headcount),
        ("expected_start_date", parse_date),
        ("urgency", lambda value: enum_value(value, _ENUMS["urgency"])),
        (
            "recruitment_purpose",
            lambda value: enum_value(value, _ENUMS["recruitment_purpose"]),
        ),
        (
            "employment_type",
            lambda value: enum_value(value, _ENUMS["employment_type"]),
        ),
        ("work_mode", lambda value: enum_value(value, _ENUMS["work_mode"])),
    ):
        if item := state.collect(field_name):
            value = converter(item.value)
            if value is None:
                state.review(field_name)
            else:
                state.record_profile(field_name, value, item)

    if (
        (item := state.collect("position_category"))
        and "employment_type" not in state.profile
        and (employment := enum_value(item.value, _ENUMS["employment_type"]))
    ):
        state.record_profile("employment_type", employment, item)
    for key in ("employment_type", "work_mode", "urgency", "recruitment_purpose"):
        state.profile.setdefault(key, 1)
    for field_name in ("position_coefficient", "performance_coefficient"):
        if item := state.collect(field_name):
            value = compact_text(item.value)
            if (
                re.fullmatch(r"[0-9]{1,12}(?:\.[0-9]{1,4})?", value)
                and (coefficient := scaled_number(value, "9999.9999", ".0001"))
                is not None
            ):
                state.record_profile(field_name, coefficient, item)
            else:
                state.review(field_name)

    state.profile.setdefault("position_coefficient", Decimal("1.0"))
    state.profile.setdefault("performance_coefficient", Decimal("1.0"))


def _add_qualifications(state: ParseState) -> None:
    qualification_lines = []
    source_qualifications = {
        compact_text(item.value)
        for item in state.observations
        if item.field in QUALIFICATION_LABELS and item.evidence_quote is None
    }
    for item in state.observations:
        if not (label := QUALIFICATION_LABELS.get(item.field)):
            continue
        if not (value := archive_text(item.value)):
            continue
        # The model can classify a clause from a labeled qualification block
        # without adding a second copy of the same clause to the archive.
        if item.evidence_quote and any(
            compact_text(value) in source for source in source_qualifications
        ):
            continue
        qualification_lines.append(f"{label}：{value}")
        if len(state.evidence.setdefault("qualification_text", [])) < 20:
            state.evidence["qualification_text"].append(state.quote(item))
    if qualification_lines:
        text = archive_text("\n".join(dict.fromkeys(qualification_lines)))
        if text:
            state.profile["qualifications"] = [
                line for line in text.splitlines() if line.strip()
            ][:100]
            state.confidence["qualifications"] = 1.0
    # Industry stays in the evidence for knowledge matching even without a profile value.
    state.collect("industry_name")


def _add_addresses(state: ParseState) -> None:
    city = state.collect("work_city")
    location = state.collect("work_location")
    address = state.collect("address_detail")
    city_code = state.collect("work_city_code")
    cities = (
        split_terms(city.value, ITEM_SEPARATOR, 30, 128, unique=True) if city else []
    )
    places = (
        split_terms(location.value, ITEM_SEPARATOR, 31, 300, unique=True)
        if location
        else cities
    )
    if address and not places and (place := archive_text(address.value)):
        places = [place[:300]]
    if places:
        if len(places) > 30:
            state.review("work_addresses", "只生成前 30 个地点，请对照原文核对。")
        state.details["job_work_address"] = [
            {"sort_order": index, "location_text": part}
            for index, part in enumerate(places[:30], 1)
        ]
        if len(places) == 1:
            primary = state.details["job_work_address"][0]
            if cities:
                primary["work_city"] = cities[0]
            if address:
                state.set_text("address_detail", address, 300, primary)
            if city_code and (value := compact_text(city_code.value)):
                if re.fullmatch(r"[0-9]{6,12}", value):
                    primary["city_code"] = value
                else:
                    state.review("work_city_code", "城市编码格式无效。")
        elif city_code:
            state.review("work_city_code", "地点不唯一，请核对城市编码。")
    if work_locations := state.by_field["form_work_location"]:
        state.evidence["work_addresses"] = [
            state.quote(item) for item in work_locations[:30]
        ]
        if len(work_locations) > 30:
            state.review("work_addresses", "只生成前 30 个地点，请对照原文核对。")
        if rows := _form_work_locations(work_locations[:30]):
            state.details["job_work_address"] = rows
    if locations := state.details.get("job_work_address"):
        first = locations[0]
        if display := first.get("work_city"):
            state.profile["work_city"] = display
        if code := first.get("city_code"):
            state.profile["work_city_code"] = code


def _add_onboarding(state: ParseState) -> None:
    onboarding = {}
    onboarding_items = []
    onboarding_notes = []
    for item in state.observations:
        if item.field in {"materials", "onboarding_timeline", "onboarding_notes"}:
            state.evidence.setdefault("onboarding", []).append(state.quote(item))
            if item.field == "materials":
                onboarding_items.extend(ordered_items(item.value))
            else:
                label = "时间节点：" if item.field == "onboarding_timeline" else ""
                onboarding_notes.extend(
                    f"{label}{entry}" for entry in ordered_items(item.value)
                )
    if onboarding_items:
        onboarding["items"] = list(dict.fromkeys(onboarding_items))[:100]
    if onboarding_notes:
        onboarding["notes"] = archive_text("\n".join(dict.fromkeys(onboarding_notes)))
    if item := state.collect("need_offer"):
        value = enum_value(item.value, ACCEPTANCE_LABELS)
        if value in (0, 1):
            onboarding["need_offer"] = value
        else:
            state.review("need_offer")
    if onboarding:
        state.details["job_onboarding"] = [onboarding]


def parse_job_document(
    document: JobDocument, *, observations: Sequence[Observation] | None = None
) -> ParsedJob:
    """Return SQL-ready values alongside separately serializable original evidence."""
    state = ParseState(document, observations)
    _add_basic_fields(state)
    _add_duties(state)
    add_work_schedule(state)
    _add_recruiting(state)
    add_compensation(state)
    _add_qualifications(state)
    _add_addresses(state)
    add_benefits(state)
    add_employment_stages(state)
    _add_onboarding(state)
    add_interviews_and_contacts(state)
    return state.result()
