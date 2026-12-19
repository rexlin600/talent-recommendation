"""Extract seven occupational dimensions from one frozen, JSON-safe source manifest."""

import re
from collections.abc import Iterator
from concurrent.futures import ThreadPoolExecutor
from datetime import datetime

from app.common.constants.talent_constants import DIMENSION_KEYS
from app.common.util.project_industry_context import (
    employer_nature_label,
    resolved_project_contexts,
    work_industry_contexts,
)
from app.common.util.resume_text_util import resume_lookup_key
from app.services.knowledge.fragments import FIELDS, experience_mentions
from app.services.talent.profile.practice_labels import (
    generic_activity,
    practice_labels,
    responsibility_practices,
)

WORK = "resume_work_experience"
PROJECT = "resume_project_experience"
STUDY_MODES = {0: "非全日制", 1: "全日制"}
ADMISSION_MODES = {0: "非统招", 1: "统招"}
_PROFICIENCY = ("等级未披露", "了解", "掌握", "熟练", "精通", "专家")
_LEVEL = {1: "高中及以下", 2: "大专", 3: "本科", 4: "硕士", 5: "博士", 6: "其他学历"}
_PERIOD = {1: "月", 2: "年", 3: "日", 4: "小时"}
INTENT_ACCEPTANCE_LABELS = {
    "night_shift_acceptance": "夜班",
    "rotating_shift_acceptance": "轮班",
    "travel_acceptance": "出差",
    "on_site_assignment_acceptance": "驻场",
}


def _rows(frozen: dict, *tables: str) -> Iterator[tuple[str, dict]]:
    for table in tables:
        for row in frozen["facts"].get(table, []):
            if row["resume_id"] == frozen["primary_resume_id"] or row.get(
                "supplement_id"
            ):
                yield table, row


def _entry(frozen, catalog, reference):
    return (
        frozen["knowledge"].get(catalog, {}).get(str(reference), {})
        if reference
        else {}
    )


def _join(*parts):
    return " · ".join(
        dict.fromkeys(
            str(part).strip()
            for part in parts
            if part is not None and str(part).strip()
        )
    )


def _item(
    frozen,
    table,
    row,
    *,
    kind,
    label,
    detail,
    quote,
    code=None,
    projections=(),
    facts=None,
):
    evidence = {
        "source_type": table,
        "source_resume_id": row["resume_id"],
        "source_record_id": row["id"],
        "snippet": str(quote).strip()[:500],
    }
    return {
        "kind": kind,
        "label": label,
        "detail": detail,
        "concept_code": code,
        "historical": row["resume_id"] != frozen["primary_resume_id"],
        "evidence": [evidence],
        "facts": facts if facts is not None else dict(row),
        "projections": list(projections),
    }


def _tag(kind, name, code=None, *, snippet=None):
    projection = {
        "kind": "tag",
        "values": {"tag_type": kind, "tag_name": name, "concept_code": code},
    }
    if snippet:
        projection["snippet"] = snippet
    return projection


def _experience_ref(table, row):
    return f"{row['resume_id']}/{table}/{row['id']}"


def _archived_candidates(frozen, table, row):
    return (
        frozen.get("knowledge", {})
        .get("archived_semantics", {})
        .get(_experience_ref(table, row))
    )


def _completed_archive(frozen, table, row):
    return _archived_candidates(frozen, table, row) is not None and (
        _experience_ref(table, row)
        not in frozen["knowledge"].get("partial_archive_semantics", ())
    )


def _semantic_items(frozen, catalogs):
    """Project same-source candidates using the current portrait result first."""
    for table, row in _rows(frozen, WORK, PROJECT):
        ref = _experience_ref(table, row)
        new = frozen["knowledge"].get("talent_semantics", {}).get(ref, ())
        candidates = [(candidate, "talent_semantic") for candidate in new] + [
            (candidate, "archive_semantic")
            for candidate in _archived_candidates(frozen, table, row) or ()
        ]
        seen = set()
        for candidate, origin in candidates:
            if candidate.get("inferred"):
                continue
            catalog = candidate["catalog"]
            relation = candidate["relation"]
            key = catalog, candidate["conceptCode"], relation
            if catalog not in catalogs or relation == "team_environment" or key in seen:
                continue
            seen.add(key)
            label, code = candidate["name"], candidate["conceptCode"]
            tag_type = {
                "position": 2,
                "industry": 5 if relation == "employer_industry" else 4,
                "skill": 11,
            }[catalog]
            proofs = candidate["evidence"]
            kind = catalog
            if catalog == "skill":
                kind = (
                    "skill_use" if relation == "practiced_skill" else "skill_declared"
                )
            item = _item(
                frozen,
                table,
                row,
                kind=kind,
                label=label,
                detail=_join(
                    row.get("company_name"),
                    row.get("project_name"),
                    proofs[0]["snippet"],
                ),
                quote=proofs[0]["snippet"],
                code=code,
                facts={
                    "experience_ref": ref,
                    "origin": origin,
                    "relationship": relation,
                    "usage": proofs[0]["snippet"],
                },
                projections=[_tag(tag_type, label, code)],
            )
            locator = item["evidence"][0]
            item["evidence"] = [
                locator
                | {"snippet": proof["snippet"], "confidence": candidate["confidence"]}
                for proof in proofs
            ]
            if catalog == "skill":
                capability_type = {"SKILL": 1, "TOOL": 2, "METHOD": 3}.get(
                    candidate.get("qualifier"), 1
                )
                item["projections"].append(
                    {
                        "kind": "capability",
                        "values": {
                            "capability_type": capability_type,
                            "capability_name": label,
                            "concept_code": code,
                            "proficiency_code": 0,
                            "is_historical": int(item["historical"]),
                        },
                    }
                )
            yield item


def _positions(frozen):
    for table, row in _rows(frozen, WORK, PROJECT):
        for kind, field, code_field, tag in (
            ("position", "position_title", "position_concept_code", 2),
        ):
            term = _entry(frozen, kind, row.get(code_field))
            raw = row.get(field) or (
                row.get("role_name") if kind == "position" else None
            )
            if not raw and not term:
                continue
            label = term.get("label") or raw
            detail = _join(
                row.get("company_name"),
                row.get("project_name"),
                raw,
                row.get("role_name"),
            )
            projections = [_tag(tag, label, term.get("reference"))]
            role = row.get("role_name") if kind == "position" else None
            if role and resume_lookup_key(role) not in {
                resume_lookup_key(raw or ""),
                resume_lookup_key(label),
            }:
                projections.append(_tag(tag, role, snippet=role))
            yield _item(
                frozen,
                table,
                row,
                kind=kind,
                label=label,
                detail=detail or label,
                quote=raw or row[code_field],
                code=term.get("reference"),
                facts={
                    "experience_ref": _experience_ref(table, row),
                    "raw": raw,
                    "role_name": row.get("role_name"),
                },
                projections=projections,
            )
    yield from _semantic_items(frozen, {"position"})


def _industries(frozen):
    for table, row in _rows(frozen, WORK, PROJECT):
        exp = _experience_ref(table, row)
        company_id = row.get("company_id")
        if table == WORK and not company_id:
            company_id = (
                frozen["knowledge"]
                .get("work_employer_ids", {})
                .get(row.get("company_name"))
            )
        company = _entry(frozen, "company", company_id)
        name = company.get("label") or row.get("company_name")
        if name:
            yield _item(
                frozen,
                table,
                row,
                kind="company",
                label=name,
                detail=_join(
                    "任职公司" if table == WORK else "项目企业",
                    row.get("position_title"),
                    row.get("project_name"),
                ),
                quote=row.get("company_name") or row["company_id"],
                code=company.get("reference"),
                facts={
                    "experience_ref": exp,
                    "company_id": company.get("id"),
                    "raw": row.get("company_name"),
                },
                projections=[_tag(10, name, company.get("reference"))],
            )
        raw_industry = row.get("industry_name")
        if employer_nature_label(raw_industry):
            raw_industry = None
        industry_code = row.get("industry_concept_code")
        if not industry_code and table == WORK:
            industry_code = (
                frozen["knowledge"]
                .get("work_industry_terms", {})
                .get((raw_industry or "").strip())
            )
        industry = _entry(frozen, "industry", industry_code)
        label = industry.get("label") or raw_industry
        if label and not employer_nature_label(label):
            yield _item(
                frozen,
                table,
                row,
                kind="industry",
                label=label,
                detail=_join("经历原文", name, raw_industry),
                quote=raw_industry or row["industry_concept_code"],
                code=industry.get("reference"),
                facts={
                    "experience_ref": exp,
                    "origin": "experience",
                    "raw": raw_industry,
                },
                projections=[_tag(4, label, industry.get("reference"))],
            )
        if (
            table == WORK
            and not label
            and not row.get("industry_concept_code")
            and not _completed_archive(frozen, table, row)
        ):
            seen = set()
            for quote, raw in work_industry_contexts(row):
                if employer_nature_label(raw):
                    continue
                code = row.get("context_industry_codes", {}).get(raw) or frozen[
                    "knowledge"
                ].get("work_industry_terms", {}).get(raw)
                term = _entry(frozen, "industry", code)
                label = term.get("label") or raw
                if label not in seen and not employer_nature_label(label):
                    seen.add(label)
                    yield _item(
                        frozen,
                        table,
                        row,
                        kind="industry",
                        label=label,
                        detail=_join("任职原文", raw, row.get("company_name")),
                        quote=quote,
                        code=code,
                        facts={
                            "experience_ref": exp,
                            "origin": "experience",
                            "raw": raw,
                        },
                        projections=[_tag(4, label, code)],
                    )
        directory = company.get("industry_json")
        directory_terms = {}
        if isinstance(directory, list):
            directory_terms = {
                code: term
                for code in directory
                if isinstance(code, str)
                and (term := _entry(frozen, "industry", code))
                and not employer_nature_label(term["label"])
            }
        detail = "企业目录所属行业"
        quote = row.get("company_name") or company_id
        if table == WORK and not directory_terms:
            business = company.get("main_business_industry")
            if (
                business
                and (term := _entry(frozen, "industry", business["concept_code"]))
                and not employer_nature_label(term["label"])
            ):
                directory_terms[business["concept_code"]] = term
                detail = "企业目录主营业务"
                quote = business["snippet"]
        for code, term in directory_terms.items():
            yield _item(
                frozen,
                table,
                row,
                kind="industry",
                label=term["label"],
                detail=_join(detail, name),
                quote=quote,
                code=code,
                facts={
                    "experience_ref": exp,
                    "origin": "company_directory",
                    "company_id": company["id"],
                },
                projections=[_tag(5, term["label"], code)],
            )

    contexts = frozen["knowledge"].get("project_industry_terms", {})
    catalog = frozen["knowledge"].get("industry", {})
    for table, row in _rows(frozen, PROJECT):
        if _completed_archive(frozen, table, row):
            continue
        for quote, raw, code, label in resolved_project_contexts(
            row, contexts, catalog
        ):
            yield _item(
                frozen,
                table,
                row,
                kind="industry",
                label=label,
                detail=_join("项目业务场景", row.get("project_name"), raw),
                quote=quote,
                code=code,
                facts={
                    "experience_ref": _experience_ref(table, row),
                    "origin": "project_context",
                    "raw": raw,
                },
                projections=[_tag(4, label, code)],
            )
    yield from _semantic_items(frozen, {"industry"})


def _date_text(row, field):
    value = row.get(field)
    if not value:
        return None
    precision = row.get(field.replace("date", "precision"))
    # Unknown precision never gains fabricated month/day digits.
    return str(value)[: {1: 4, 2: 7, 3: 10}.get(precision, 4)]


def experience_period(row):
    start = _date_text(row, "start_date")
    end = "至今" if row.get("is_ongoing") == 1 else _date_text(row, "end_date")
    if start or end:
        return f"{start or '开始时间未披露'} — {end or '结束时间未披露'}"
    return None


def experience_title(row, is_job):
    return row.get("position_title") if is_job else row.get("project_name")


def experience_quote(row, is_job):
    """The first non-empty source field of one job or project; empty rows yield no item."""
    return (
        row.get("work_achievements" if is_job else "project_achievements")
        or row.get("responsibilities")
        or row.get("work_content" if is_job else "project_content")
        or experience_title(row, is_job)
        or row.get("company_name")
        or row.get("role_name")
    )


def experience_label(row, is_job):
    return (
        experience_title(row, is_job)
        or row.get("company_name")
        or row.get("role_name")
        or ("任职经历" if is_job else "项目经历")
    )


def _experience(frozen):
    work = {(row["resume_id"], row["id"]): row for _, row in _rows(frozen, WORK)}
    for table, row in _rows(frozen, WORK, PROJECT):
        is_job = table == WORK
        activity = row.get("work_content" if is_job else "project_content")
        outcome = row.get("work_achievements" if is_job else "project_achievements")
        quote = experience_quote(row, is_job)
        if not quote:
            continue
        parent = (
            work.get((row["resume_id"], row.get("work_experience_id")))
            if not is_job
            else None
        )
        extras = {"experience_ref": _experience_ref(table, row)}
        if nature := employer_nature_label(row.get("industry_name")):
            extras.update(employer_nature=nature, industry_name=None)
        if parent:
            extras["parent_experience_ref"] = _experience_ref(WORK, parent)
            if parent.get("company_name"):
                extras["parent_company_name"] = parent["company_name"]
        yield _item(
            frozen,
            table,
            row,
            kind="work" if is_job else "project",
            label=experience_label(row, is_job),
            detail=_join(
                row.get("company_name"),
                experience_period(row),
                row.get("role_name"),
                row.get("responsibilities"),
                activity,
                "成果 · " + outcome if outcome else None,
            ),
            quote=quote,
            facts=dict(row) | extras,
        )


def _degree(row):
    raw = row.get("degree_name")
    return raw, raw or _LEVEL.get(row.get("education_level"))


def education_quote(row):
    raw, degree = _degree(row)
    return _join(
        row.get("school_name")
        or row.get("major_name")
        or raw
        or degree
        or row.get("coursework"),
        STUDY_MODES.get(row.get("is_full_time")),
        ADMISSION_MODES.get(row.get("is_unified_admission")),
    )


def education_label(row, school):
    _, degree = _degree(row)
    return (
        school.get("label")
        or row.get("school_name")
        or degree
        or row.get("major_name")
        or "教育经历"
    )


def _education(frozen):
    for table, row in _rows(frozen, "resume_education"):
        school = _entry(frozen, "school", row.get("school_id"))
        major = _entry(frozen, "major", row.get("major_concept_code"))
        raw_degree, degree = _degree(row)
        quote = education_quote(row)
        if not quote:
            continue
        # The broad numeric level 1 also includes education below high school.
        fine_rank = (
            "HIGH_SCHOOL"
            if raw_degree in {"高中", "普通高中", "高级中学", "高中毕业"}
            else None
        )
        tags = []
        for term, field, tag_type in (
            (school, "school_name", 8),
            (major, "major_name", 9),
        ):
            name = term.get("label") or row.get(field)
            if name:
                tags.append(
                    _tag(tag_type, name, term.get("reference"), snippet=row.get(field))
                )
        yield _item(
            frozen,
            table,
            row,
            kind="education",
            label=education_label(row, school),
            detail=_join(
                degree,
                major.get("label") or row.get("major_name"),
                experience_period(row),
                STUDY_MODES.get(row.get("is_full_time")),
                ADMISSION_MODES.get(row.get("is_unified_admission")),
                row.get("coursework"),
                row.get("activity_description"),
            ),
            quote=quote,
            code=major.get("reference"),
            facts=dict(row) | {"education_rank": fine_rank},
            projections=tags,
        )


def _credentials(frozen, assessed_at):
    for table, row in _rows(
        frozen, "resume_certificate", "resume_award", "resume_language"
    ):
        historical = row["resume_id"] != frozen["primary_resume_id"]
        if table == "resume_language":
            term = _entry(frozen, "language", row.get("concept_code"))
            raw = row.get("language_name")
            if not raw:
                continue
            label = term.get("label") or raw
            level = 0 if historical else row.get("proficiency_code") or 0
            grade = row.get("proficiency_text")
            values = {
                "capability_type": 4,
                "capability_name": label,
                "concept_code": term.get("reference"),
                "proficiency_code": level,
                "proficiency_text": None if historical else grade,
                "is_historical": int(historical),
            }
            yield _item(
                frozen,
                table,
                row,
                kind="language",
                label=label,
                detail=_join(
                    row.get("ability_name"),
                    grade,
                    _PROFICIENCY[level] if level or not grade else None,
                    row.get("valid_until"),
                ),
                quote=_join(raw, grade),
                code=term.get("reference"),
                projections=[
                    {"kind": "capability", "values": values},
                    _tag(12, label, term.get("reference")),
                ],
            )
            continue
        is_award = table == "resume_award"
        term = _entry(frozen, "certificate", row.get("certificate_id"))
        raw = row.get("award_name" if is_award else "certificate_name")
        if not raw:
            continue
        label = term.get("label") or raw
        expiry = row.get("valid_until")
        status = (
            "未披露证书期限"
            if not expiry
            else "已到期"
            if expiry < assessed_at.date().isoformat()
            else f"有效期至 {expiry}"
        )
        values = {
            "qualification_type": 4 if is_award else term.get("certificate_type", 3),
            "certificate_id": term.get("id"),
            "qualification_name": label,
            "issuer_name": row.get("issuer_name") or term.get("qualifier"),
            "issued_on": row.get("awarded_on") or row.get("issued_on"),
            "valid_from": row.get("valid_from"),
            "valid_until": expiry,
        }
        yield _item(
            frozen,
            table,
            row,
            kind="award" if is_award else "certificate",
            label=label,
            detail=_join(
                "荣誉" if is_award else "证书",
                row.get("issuer_name")
                or (
                    f"目录颁发单位 · {term['qualifier']}"
                    if term.get("qualifier")
                    else None
                ),
                values["issued_on"],
                row.get("description") if is_award else status,
            ),
            quote=_join(
                raw,
                row.get("issuer_name"),
                values["issued_on"],
                row.get("valid_from"),
                expiry,
            ),
            code=term.get("reference"),
            projections=[{"kind": "qualification", "values": values}]
            + ([] if is_award else [_tag(13, label, term.get("reference"))]),
        )


def intent_detail(row):
    """The disclosed expectations of one intent row, joined for display."""
    salary = row.get("salary_text")
    if not salary:
        low, high = row.get("salary_min"), row.get("salary_max")
        if low is not None or high is not None:
            amount = (
                f"{low}–{high}"
                if low is not None and high is not None
                else (f"至少 {low}" if high is None else f"至多 {high}")
            )
            salary = _join(
                amount,
                row.get("salary_currency"),
                _PERIOD.get(row.get("salary_period")),
            )
    return _join(
        row.get("expected_city"),
        row.get("expected_industry"),
        salary,
        {1: "全职", 2: "兼职", 3: "实习", 4: "不限"}.get(row.get("expected_job_type")),
        f"{row['notice_period_days']} 天可到岗"
        if row.get("notice_period_days") is not None
        else None,
        row.get("available_on"),
        row.get("work_arrangement"),
        row.get("preference_note"),
        *(
            f"{'接受' if row[key] else '不接受'}{label}"
            for key, label in INTENT_ACCEPTANCE_LABELS.items()
            if row.get(key) is not None
        ),
        f"每月最多出差 {days} 天"
        if (days := row.get("max_travel_days_per_month")) is not None
        else None,
    )


def intent_label(row, position):
    return (
        position.get("label")
        or row.get("expected_title")
        or ("主求职意向" if row.get("is_primary") else "求职意向")
    )


def _intent(frozen):
    rows = (
        (table, row)
        for table, row in _rows(frozen, "resume_intent")
        if row["resume_id"] == frozen["primary_resume_id"]
    )
    for table, row in sorted(rows, key=lambda entry: not entry[1].get("is_primary")):
        pos = _entry(frozen, "position", row.get("expected_position_concept_code"))
        label = intent_label(row, pos)
        expected = dict(row)
        for catalog in ("industry",):
            term = _entry(frozen, catalog, row.get(f"expected_{catalog}_concept_code"))
            if term:
                expected[f"expected_{catalog}"] = term["label"]
        detail = intent_detail(expected)
        quote = row.get("expected_title") or detail
        if quote:
            yield _item(
                frozen,
                table,
                row,
                kind="intent",
                label=label,
                detail=detail or label,
                quote=quote,
                code=pos.get("reference"),
                facts=expected,
            )


# Extract direct performed actions only. A license or project title supplies no usage evidence.
_TOOL_NAME = r"[A-Za-z][A-Za-z0-9.+#_-]{0,40}"
_NAMED_LIST = rf"{_TOOL_NAME}(?:\s*[、/和与及,，]\s*{_TOOL_NAME})*"
_USE = re.compile(
    rf"(?:使用|运用|采用|利用|借助|通过|操作)\s*(?P<object>{_NAMED_LIST}|[\u4e00-\u9fff]{{1,12}}(?:仪器|系统|软件|平台|工具|设备|分析法))"
)
_DRIVING = re.compile(
    r"(?:驾驶|开)(?:小型|轻型|重型|新能源|电动)?(?:汽车|货车|卡车|客车|叉车|轿车|车辆|面包车)"
)
_NON_USE = re.compile(
    r"尚未|没有|未曾|未能|未(?:实际|使用|运用|操作|驾驶|采用)|无需|不能|不会|不熟悉|不使用|不负责|计划|希望|学习使用|要求|需具备"
)
_TEAM_USAGE = re.compile(
    r"(?:团队|小组|同事|客户|他人)[^，,。]{0,14}(?:使用|运用|采用|操作)"
)
_DIRECT_ACTOR = re.compile(
    r"(?:本人|我|个人|亲自|独立)[^，,。]{0,14}(?:使用|运用|采用|操作)"
)
_STACK_SEPARATORS = re.compile(r"[,，、;；|\n]+")
_UNNAMED_TOOL = re.compile(
    r"(?:各种|各类|多种|不同|多款|若干|一些|其他|其它)(?:作图|办公|绘图)(?:工具|软件)|"
    r"(?:各种|各类|多种|多类|相关|常用|不同|常见|多款|一些|某些|现有|其他|其它|配套|专业|该|本|某)*"
    r"(?:仪器|系统|软件|平台|工具|设备|分析法)"
)


def _skill_blockers(frozen, table, row):
    """An existing team-only interpretation vetoes a term, never a whole experience."""
    blocked = set(
        frozen.get("knowledge", {})
        .get("talent_nonpractice_terms", {})
        .get(_experience_ref(table, row), ())
    )
    for item in _archived_candidates(frozen, table, row) or ():
        if item["catalog"] == "skill" and item["relation"] in {
            "team_environment",
            "self_reported_skill",
        }:
            blocked.update(
                resume_lookup_key(item[k])
                for k in ("rawTerm", "lookupTerm", "name")
                if item.get(k)
            )
    return blocked


def _quoted_clause(text, start, end):
    left = max(text.rfind(c, 0, start) for c in "。！？；;\n") + 1
    stop = re.search(r"[。！？；;\n]", text[end:])
    return text[left : end + stop.start() if stop else None].strip()


def _direct_skills(frozen, table, row, blockers):
    """Keep the action, grade and duration tied to a single literal mention."""
    levels = {}
    durations = {}
    hits = []
    for field in FIELDS[table]:
        for m in experience_mentions(frozen, table, row, field):
            if m.relation not in {
                "practiced_skill",
                "self_reported_skill",
            } or m.kind not in {"skill", "method", "tool"}:
                continue
            key = resume_lookup_key(m.label)
            quote = _quoted_clause(row[field], m.start, m.end)
            if (
                field.endswith("_achievements")
                and m.kind == "skill"
                and not m.proficiency_code
                and not m.months
                and not re.search(
                    r"使用|运用|操作|编写|采用|实施|负责|开展|掌握", quote
                )
            ):
                continue  # A delivered project name is not itself a skill.
            if not key or key in blockers or _UNNAMED_TOOL.fullmatch(m.label):
                continue
            if m.proficiency_code:
                levels.setdefault(key, set()).add(m.proficiency_code)
            if m.months:
                durations.setdefault(key, set()).add(m.months)
            hits.append((key, m, quote))
    # Prefer specific evidence over a bare mention, never pick a higher grade to resolve a conflict.
    hits.sort(
        key=lambda h: (
            h[1].proficiency_code is None,
            h[1].months is None,
            h[1].relation != "practiced_skill",
        )
    )
    for key, m, quote in hits:
        level = m.proficiency_code if len(levels.get(key, ())) == 1 else None
        months = m.months if len(durations.get(key, ())) == 1 else None
        declared = (
            m.relation == "self_reported_skill" or table == "resume_self_evaluation"
        )
        yield (
            m.label,
            quote,
            {"skill": 1, "tool": 2, "method": 3}[m.kind],
            level or 0,
            declared,
            months,
        )


def _legacy_practices(frozen, table, row, blockers):
    """Keep custom tool names and activity rules that are outside the shared vocabulary."""
    if table == "resume_self_evaluation":
        return
    if table == PROJECT and not _completed_archive(frozen, table, row):
        for token in _STACK_SEPARATORS.split(row.get("tech_stack") or ""):
            token = token.strip()
            if (
                token
                and len(token) <= 80
                and not _NON_USE.search(token)
                and not _UNNAMED_TOOL.fullmatch(token)
                and not re.search(r"团队|同事|客户使用|熟练|精通|掌握|了解|熟悉", token)
                and resume_lookup_key(token) not in blockers
            ):
                yield token, token, 1
    for field in FIELDS[table]:
        if field == "tech_stack":
            continue
        text = row.get(field) or ""
        if field in {"responsibilities", "work_content", "project_content"}:
            for fn in (responsibility_practices, practice_labels):
                for label, excerpt in fn(text):
                    if (
                        not _NON_USE.search(excerpt)
                        and resume_lookup_key(label) not in blockers
                    ):
                        yield label, excerpt, 3
        for clause in re.split(r"[。！？；;\n]", text):
            clause = clause.strip()
            if (
                _NON_USE.search(clause)
                or _TEAM_USAGE.search(clause)
                or re.search(r"协助|培训|练习|学习", clause)
            ):
                continue
            for match in _USE.finditer(clause):
                for token in re.split(r"[、/和与及,，]", match["object"]):
                    value = token.strip().rstrip(".")
                    if (
                        value
                        and not _UNNAMED_TOOL.fullmatch(value)
                        and resume_lookup_key(value) not in blockers
                    ):
                        yield value, clause, 1
            for match in _DRIVING.finditer(clause):
                yield match.group(), clause, 1


def _skill_disclosures(frozen):
    for table, row in _rows(frozen, WORK, PROJECT, "resume_self_evaluation"):
        blockers = _skill_blockers(frozen, table, row)
        seen = set()
        for name, quote, kind, level, declared, months in _direct_skills(
            frozen, table, row, blockers
        ):
            if not (declared or level or months) and generic_activity(name):
                continue
            key = resume_lookup_key(name)
            if (key, declared) not in seen:
                seen.add((key, declared))
                yield table, row, name, quote, kind, level, declared, months
        for name, quote, kind in _legacy_practices(frozen, table, row, blockers):
            if generic_activity(name):
                continue
            key = resume_lookup_key(name)
            if key and (key, True) not in seen and (key, False) not in seen:
                seen.add((key, False))
                yield table, row, name, quote, kind, 0, False, None


def skill_mentions(frozen):
    """Canonical groundings for the mapping and candidate pipelines."""
    for record in _skill_disclosures(frozen):
        yield record[:6]


def _skills(frozen):
    known = {}
    for table, row in _rows(frozen, "resume_skill"):
        raw = row.get("skill_name")
        if not raw:
            continue
        term = _entry(frozen, "skill", row.get("concept_code"))
        eligible = {"TOOL"} if row.get("skill_type") == 2 else {"SKILL", "METHOD"}
        if row.get("resolved_skill_kind") in {"TOOL", "SKILL", "METHOD"}:
            eligible.add(row["resolved_skill_kind"])
        if term.get("qualifier") not in eligible:
            term = {}
        category = term.get("qualifier") or (
            "TOOL" if row.get("skill_type") == 2 else "SKILL"
        )
        label = term.get("label") or raw
        kind = {"SKILL": 1, "TOOL": 2, "METHOD": 3}[category]
        code = term.get("reference")
        for term_name in (raw, label):
            known[resume_lookup_key(term_name)] = (label, kind, code)
        historical = row["resume_id"] != frozen["primary_resume_id"]
        disclosure = {} if historical else row.get("disclosed_skill") or {}
        level = (
            0
            if historical
            else row.get("proficiency_code") or disclosure.get("level") or 0
        )
        values = {
            "capability_type": kind,
            "capability_name": label,
            "concept_code": code,
            "proficiency_code": level,
            "is_historical": int(historical),
            "years_of_experience": row.get("years_of_experience"),
            "last_used_on": row.get("last_used_date"),
        }
        yield _item(
            frozen,
            table,
            row,
            kind=category.lower(),
            label=label,
            detail=_join(
                "历史技能记录" if historical else "简历自述",
                _PROFICIENCY[level],
                f"使用 {row['years_of_experience']} 年"
                if row.get("years_of_experience")
                else None,
            ),
            quote=disclosure.get("quote") or raw,
            code=code,
            facts=dict(row) | {"proficiency_code": level},
            projections=[
                {"kind": "capability", "values": values},
                _tag(11, label, code),
            ],
        )
    seen = set()
    for (
        table,
        row,
        raw,
        clause,
        category,
        level,
        declared,
        months,
    ) in _skill_disclosures(frozen):
        key = resume_lookup_key(raw)
        term = _entry(frozen, "skill", row.get("practice_skill_codes", {}).get(key))
        if term:
            label, code = term["label"], term["reference"]
            typ = {"SKILL": 1, "TOOL": 2, "METHOD": 3}[term["qualifier"]]
        else:
            label, typ, code = known.get(key, (raw, category, None))
            if key in row.get("practice_skill_codes", {}):
                # Keep an explicit tool classification even while its name awaits review.
                label, code = raw, None
        if (
            not code
            and not level
            and not months
            and table == WORK
            and _completed_archive(frozen, table, row)
        ):
            continue  # A bare unmapped practice cannot override the archive.
        group = table, row["resume_id"], row["id"], resume_lookup_key(label), declared
        if group in seen:
            continue
        seen.add(group)
        historical = row["resume_id"] != frozen["primary_resume_id"]
        values = {
            "capability_type": typ,
            "capability_name": label,
            "concept_code": code,
            "proficiency_code": 0 if historical else level,
            "is_historical": int(historical),
        }
        yield _item(
            frozen,
            table,
            row,
            kind="skill_declared" if declared else "skill_use",
            label=label,
            detail=_join(
                row.get("project_name") or row.get("company_name"),
                row.get("role_name") or row.get("position_title"),
                clause,
            ),
            quote=clause,
            code=code,
            facts={
                "experience_ref": _experience_ref(table, row),
                "raw": raw,
                "usage": clause,
                "proficiency_code": values["proficiency_code"],
                "months": None if historical else months,
            },
            projections=[
                {"kind": "capability", "values": values},
                _tag(11, label, code),
            ],
        )

    for item in _semantic_items(frozen, {"skill"}):
        loc = item["evidence"][0]
        if (
            loc["source_type"],
            loc["source_resume_id"],
            loc["source_record_id"],
            resume_lookup_key(item["label"]),
            item["kind"] == "skill_declared",
        ) not in seen:
            yield item


def generate_dimension(key: str, frozen: dict, assessed_at: datetime) -> list[dict]:
    """Build publishable items with row-level evidence; absence yields an empty dimension."""
    if key == "credential_language":
        return list(_credentials(frozen, assessed_at))
    generators = {
        "position": _positions,
        "industry_company": _industries,
        "skill_method": _skills,
        "experience": _experience,
        "education": _education,
        "intent": _intent,
    }
    if key not in generators:
        raise ValueError("未知画像维度")
    return list(generators[key](frozen))


def generate_dimensions(
    frozen: dict, assessed_at: datetime, *, parallel=False
) -> dict[str, list[dict]]:
    """Build every dimension of one portrait from the same frozen input and assessment time."""
    if parallel:
        with ThreadPoolExecutor(max_workers=len(DIMENSION_KEYS)) as pool:
            pending = {
                key: pool.submit(generate_dimension, key, frozen, assessed_at)
                for key in DIMENSION_KEYS
            }
            return {key: future.result() for key, future in pending.items()}
    return {key: generate_dimension(key, frozen, assessed_at) for key in DIMENSION_KEYS}
