"""Extract seven occupational dimensions from one frozen, JSON-safe source manifest."""

import re
from collections.abc import Iterator
from datetime import datetime

from app.common.util.project_industry_context import (
    project_contexts,
    work_industry_contexts,
)
from app.common.util.resume_text_util import resume_lookup_key
from app.services.talent.practice_labels import practice_labels

WORK = "resume_work_experience"
PROJECT = "resume_project_experience"
_PROFICIENCY = ("等级未披露", "了解", "掌握", "熟练", "精通", "专家")
_LEVEL = {1: "高中及以下", 2: "大专", 3: "本科", 4: "硕士", 5: "博士", 6: "其他学历"}
_PERIOD = {1: "月", 2: "年", 3: "日", 4: "小时"}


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


def _tag(kind, name, code=None):
    return {
        "kind": "tag",
        "values": {"tag_type": kind, "tag_name": name, "concept_code": code},
    }


def _experience_ref(table, row):
    return f"{row['resume_id']}/{table}/{row['id']}"


def _positions(frozen):
    for table, row in _rows(frozen, WORK, PROJECT):
        for kind, field, code_field, tag in (
            ("position", "position_title", "position_concept_code", 2),
            ("function", "function_name", "function_concept_code", 6),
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
                projections=[_tag(tag, label, term.get("reference"))],
            )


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
                facts={
                    "experience_ref": exp,
                    "company_id": company.get("id"),
                    "raw": row.get("company_name"),
                },
            )
        industry_code = row.get("industry_concept_code")
        if not industry_code and table == WORK:
            industry_code = (
                frozen["knowledge"]
                .get("work_industry_terms", {})
                .get((row.get("industry_name") or "").strip())
            )
        industry = _entry(frozen, "industry", industry_code)
        label = industry.get("label") or row.get("industry_name")
        if label:
            yield _item(
                frozen,
                table,
                row,
                kind="industry",
                label=label,
                detail=_join("经历原文", name, row.get("industry_name")),
                quote=row.get("industry_name") or row["industry_concept_code"],
                code=industry.get("reference"),
                facts={
                    "experience_ref": exp,
                    "origin": "experience",
                    "raw": row.get("industry_name"),
                },
                projections=[_tag(4, label, industry.get("reference"))],
            )
        if table == WORK and not label and not row.get("industry_concept_code"):
            seen = set()
            for quote, raw in work_industry_contexts(row):
                code = frozen["knowledge"].get("work_industry_terms", {}).get(raw)
                term = _entry(frozen, "industry", code)
                if term and code not in seen:
                    seen.add(code)
                    yield _item(
                        frozen,
                        table,
                        row,
                        kind="industry",
                        label=term["label"],
                        detail=_join("任职原文", raw, row.get("company_name")),
                        quote=quote,
                        code=code,
                        facts={
                            "experience_ref": exp,
                            "origin": "experience",
                            "raw": raw,
                        },
                        projections=[_tag(4, term["label"], code)],
                    )
        directory = company.get("industry_json")
        if isinstance(directory, list):
            for code in dict.fromkeys(x for x in directory if isinstance(x, str)):
                term = _entry(frozen, "industry", code)
                if term:
                    yield _item(
                        frozen,
                        table,
                        row,
                        kind="industry",
                        label=term["label"],
                        detail=_join("企业目录所属行业", name),
                        quote=row.get("company_name") or row["company_id"],
                        code=code,
                        facts={
                            "experience_ref": exp,
                            "origin": "company_directory",
                            "company_id": company["id"],
                        },
                        projections=[_tag(5, term["label"], code)],
                    )

    contexts = frozen["knowledge"].get("project_industry_terms", {})
    if contexts:
        for table, row in _rows(frozen, PROJECT):
            seen = set()
            for quote, names in project_contexts(row):
                # Prefer a more specific expression within the same clause.
                for raw in sorted(names, key=len, reverse=True):
                    code = contexts.get(raw)
                    term = _entry(frozen, "industry", code)
                    if not term:
                        continue
                    if code not in seen:
                        seen.add(code)
                        yield _item(
                            frozen,
                            table,
                            row,
                            kind="industry",
                            label=term["label"],
                            detail=_join("项目业务场景", row.get("project_name"), raw),
                            quote=quote,
                            code=code,
                            facts={
                                "experience_ref": _experience_ref(table, row),
                                "origin": "project_context",
                                "raw": raw,
                            },
                        )
                    break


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


def _experience(frozen):
    work = {(row["resume_id"], row["id"]): row for _, row in _rows(frozen, WORK)}
    for table, row in _rows(frozen, WORK, PROJECT):
        is_job = table == WORK
        activity = row.get("work_content" if is_job else "project_content")
        outcome = row.get("work_achievements" if is_job else "project_achievements")
        title = row.get("position_title") if is_job else row.get("project_name")
        quote = (
            outcome
            or row.get("responsibilities")
            or activity
            or title
            or row.get("company_name")
            or row.get("role_name")
        )
        if not quote:
            continue
        parent = (
            work.get((row["resume_id"], row.get("work_experience_id")))
            if not is_job
            else None
        )
        extras = {"experience_ref": _experience_ref(table, row)}
        if parent:
            extras["parent_experience_ref"] = _experience_ref(WORK, parent)
        yield _item(
            frozen,
            table,
            row,
            kind="work" if is_job else "project",
            label=title
            or row.get("company_name")
            or row.get("role_name")
            or ("任职经历" if is_job else "项目经历"),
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


def _education(frozen):
    for table, row in _rows(frozen, "resume_education"):
        school = _entry(frozen, "school", row.get("school_id"))
        major = _entry(frozen, "major", row.get("major_concept_code"))
        raw_degree = row.get("degree_name")
        degree = raw_degree or _LEVEL.get(row.get("education_level"))
        quote = (
            row.get("school_name")
            or row.get("major_name")
            or raw_degree
            or degree
            or row.get("coursework")
        )
        if not quote:
            continue
        label = (
            school.get("label")
            or row.get("school_name")
            or degree
            or row.get("major_name")
            or "教育经历"
        )
        # The broad numeric level 1 also includes education below high school.
        fine_rank = (
            "HIGH_SCHOOL"
            if raw_degree in {"高中", "普通高中", "高级中学", "高中毕业"}
            else None
        )
        yield _item(
            frozen,
            table,
            row,
            kind="education",
            label=label,
            detail=_join(
                degree,
                major.get("label") or row.get("major_name"),
                experience_period(row),
                row.get("coursework"),
                row.get("activity_description"),
            ),
            quote=quote,
            code=major.get("reference"),
            facts=dict(row) | {"education_rank": fine_rank},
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
                projections=[{"kind": "capability", "values": values}],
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
            "issuer_name": row.get("issuer_name"),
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
                row.get("issuer_name"),
                values["issued_on"],
                row.get("description") if is_award else status,
            ),
            quote=raw,
            projections=[{"kind": "qualification", "values": values}],
        )


def _intent(frozen):
    for table, row in _rows(frozen, "resume_intent"):
        if row["resume_id"] != frozen["primary_resume_id"] or not row.get("is_primary"):
            continue
        pos = _entry(frozen, "position", row.get("expected_position_concept_code"))
        label = pos.get("label") or row.get("expected_title") or "主求职意向"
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
        detail = _join(
            row.get("expected_city"),
            row.get("expected_industry"),
            row.get("expected_function"),
            salary,
            {1: "全职", 2: "兼职", 3: "实习", 4: "不限"}.get(
                row.get("expected_job_type")
            ),
            f"{row['notice_period_days']} 天可到岗"
            if row.get("notice_period_days") is not None
            else None,
        )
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
            )


# Extract direct performed actions only. A license or project title supplies no usage evidence.
_USE = re.compile(
    r"(?:使用|运用|采用|利用|借助|通过|操作)\s*(?P<object>[A-Za-z][A-Za-z0-9.+#_-]{0,40}|[\u4e00-\u9fff]{1,12}(?:仪器|系统|软件|平台|工具|设备|分析法))"
)
_DRIVING = re.compile(
    r"(?:驾驶|开)(?:小型|轻型|重型|新能源|电动)?(?:汽车|货车|卡车|客车|叉车|轿车|车辆|面包车)"
)
_NON_USE = re.compile(
    r"尚未|没有|未曾|未能|未(?:实际|使用|运用|操作|驾驶|采用)|无需|不能|不会|不熟悉|不使用|不负责|计划|希望|学习使用|要求|需具备"
)
_STACK_SEPARATORS = re.compile(r"[,，、;；|\n]+")
_UNNAMED_TOOL = re.compile(
    r"(?:各种|各类|多种|不同|多款|若干|一些|其他|其它)(?:作图|办公|绘图)(?:工具|软件)|"
    r"(?:各种|各类|多种|多类|相关|常用|不同|常见|多款|一些|某些|现有|其他|其它|配套|专业|该|本|某)*"
    r"(?:仪器|系统|软件|平台|工具|设备|分析法)"
)


def _practice(frozen):
    for table, row in _rows(frozen, WORK, PROJECT):
        if table == PROJECT:
            for token in _STACK_SEPARATORS.split(row.get("tech_stack") or ""):
                token = token.strip()
                if (
                    token
                    and len(token) <= 80
                    and not _NON_USE.search(token)
                    and not _UNNAMED_TOOL.fullmatch(token)
                ):
                    yield table, row, token, token, 1
        for field in (
            "responsibilities",
            "work_content",
            "project_content",
            "work_achievements",
            "project_achievements",
        ):
            if field in {"responsibilities", "work_content", "project_content"}:
                for label, excerpt in practice_labels(row.get(field) or ""):
                    if not _NON_USE.search(excerpt):
                        yield table, row, label, excerpt, 3
            for clause in re.split(r"[，,。！？；;\n]", row.get(field) or ""):
                clause = clause.strip()
                if _NON_USE.search(clause):
                    continue
                for match in _USE.finditer(clause):
                    value = match["object"].rstrip(".")
                    if value and not _UNNAMED_TOOL.fullmatch(value):
                        yield table, row, value, clause, 1
                for match in _DRIVING.finditer(clause):
                    yield table, row, match.group(), clause, 1


def _skills(frozen):
    known = {}
    for table, row in _rows(frozen, "resume_skill"):
        raw = row.get("skill_name")
        if not raw:
            continue
        term = _entry(frozen, "skill", row.get("concept_code"))
        eligible = {"TOOL"} if row.get("skill_type") == 2 else {"SKILL", "METHOD"}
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
            projections=[{"kind": "capability", "values": values}],
        )
    seen = set()
    for table, row, raw, clause, category in _practice(frozen):
        key = resume_lookup_key(raw)
        label, typ, code = known.get(key, (raw, category, None))
        group = table, row["resume_id"], row["id"], resume_lookup_key(label)
        if group in seen:
            continue
        seen.add(group)
        historical = row["resume_id"] != frozen["primary_resume_id"]
        values = {
            "capability_type": typ,
            "capability_name": label,
            "concept_code": code,
            "proficiency_code": 0,
            "is_historical": int(historical),
        }
        yield _item(
            frozen,
            table,
            row,
            kind="skill_use",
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
            },
            projections=[{"kind": "capability", "values": values}],
        )


def generate_dimension(key: str, frozen: dict, assessed_at: datetime) -> list[dict]:
    """Build publishable items with row-level evidence; absence yields an empty dimension."""
    if key == "credential_language":
        return list(_credentials(frozen, assessed_at))
    generators = {
        "position_function": _positions,
        "industry_company": _industries,
        "skill_method": _skills,
        "experience": _experience,
        "education": _education,
        "intent": _intent,
    }
    if key not in generators:
        raise ValueError("未知画像维度")
    return list(generators[key](frozen))
