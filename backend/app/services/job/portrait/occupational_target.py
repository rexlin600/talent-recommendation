"""Build the three comparison dimensions from the current confirmed job and its published portrait."""

import re
import unicodedata

from app.common.util.resume_text_util import resume_lookup_key
from app.services.job.portrait.core_duties import CORE_DUTIES, core_duties
from app.services.job.portrait.rules import is_private_condition_text
from app.services.knowledge.work_activities import (
    is_standard_work_activity,
    standard_work_activities,
    work_activity_terms,
)

_GENERIC = {
    "其他",
    "其它",
    "不限",
    "不详",
    "未知",
    "待定",
    "暂无",
    "相关",
    "相关工作",
    "专业经验",
    "岗位职责",
    "经理",
    "专员",
    "总监",
    "主管",
    "助理",
    "人员",
    "顾问",
    "工程师",
    "岗位",
    "职位",
    "工作内容",
    "实习",
    "有",
    "无",
    "ai",
    "al",
}
_SECTION = re.compile(
    r"^(?:[一二三四五六七八九十\d.、）)（(\s-]+)?(?:岗位|职位|工作|任职|招聘|应聘|薪资|薪酬)?(?P<name>要求|资格|条件|待遇|福利|职责|工作内容)[：:\s]*$"
)
_INDUSTRY_FIELD = re.compile(
    r"^\s*(?:公司所属行业|所属行业|公司行业|企业行业|岗位所属行业|行业类别|所属产业)\s*[：:\t]\s*(.{2,110}?)\s*$"
)
_SECTORS = re.compile(r"[/／、，,；;|]")
_SIMPLE_TERM = re.compile(r"[\w\u3400-\u9fff+#.&()（） /-]{2,40}\Z")


def _clean(text):
    return unicodedata.normalize("NFKC", str(text or "")).replace("\u200b", "").strip()


def _proof(table, row_id, field, quote, line=None):
    return {
        "source_table": table,
        "source_id": str(row_id),
        "field": field,
        "line_no": line,
        "quote": quote[:500],
    }


def _industry_names(value):
    return [
        name.strip()
        for part in _SECTORS.split(value)
        if (name := part.strip().removesuffix("行业"))
        and _SIMPLE_TERM.fullmatch(name)
        and name.casefold() not in _GENERIC
        and not name.startswith(("其它", "其他"))
    ]


_ROLE_HEADING = re.compile(
    r"^(?:(?:岗位|工种|职位)(?:名称)?[:：]\s*)?(?P<role>[\u3400-\u9fffA-Za-z]{2,16})"
    r"(?:\s*[(（][^()（）]{1,20}[)）].{0,35}|[：:]?)$"
)
_BODY_RESTRICTION = re.compile(
    r"[（(]\s*[男女]\s*[）)]|\d\s*(?:斤|厘米|公斤|周岁)|[（(]\d{2}(?:以内|以下|以上)"
)


def _title_subject(title):
    if not title or not (
        is_private_condition_text(title) or _BODY_RESTRICTION.search(title)
    ):
        return title
    # Quote just the occupational part when a vacancy appends a personal attribute.
    for part in re.split(r"[（(【\[，,：:|]|\s+(?=(?:[男女]|年龄|身高|\d))", title):
        part = part.strip()
        if (
            len(part) >= 2
            and not is_private_condition_text(part)
            and not _BODY_RESTRICTION.search(part)
        ):
            return part
    return None


def _listed_role(value, roles):
    match = _ROLE_HEADING.fullmatch(_clean(value))
    if match and match["role"] in roles:
        return match["role"]
    return None


def _duties(values, title, roles):
    """Some imports paste the whole JD in responsibilities. Honor section boundaries."""
    values = values or ()
    headings = {
        _listed_role(line, roles) for item in values for line in str(item).splitlines()
    } - {None}
    # Imported parent advertisements sometimes contain separate sections for
    # several vacancies. Only scope them when the selected role has its own section.
    scoped = len(headings) > 1 and title in headings
    in_role = True
    active = True
    for i, value in enumerate(values, 1):
        for line in str(value).splitlines():
            line = line.strip()
            if scoped and (role := _listed_role(line, roles)):
                in_role = role == title
                active = True
                continue
            if heading := _SECTION.fullmatch(_clean(line)):
                active = heading["name"] in {"职责", "工作内容"}
            elif in_role and active and line:
                yield i, line


def build_occupational_target(archive, requirements, standard_industry=None):
    target = {"positions": {}, "industries": {}, "work_content": {}}

    def add(dimension, label, evidence, code=None):
        key = resume_lookup_key(label or "")
        if (
            len(key) < 2
            or key in _GENERIC
            or not evidence
            or is_private_condition_text(label)
            or _BODY_RESTRICTION.search(label)
        ):
            return
        if (
            key not in target[dimension]
            or code
            and not target[dimension][key]["concept_code"]
        ):
            target[dimension][key] = {
                "label": label,
                "concept_code": code,
                "evidence": evidence,
            }

    basic_id = archive["basic_id"]
    title = _title_subject(archive.get("title"))
    if title:
        add(
            "positions",
            title,
            _proof("job_basic", basic_id, "title", title),
            archive.get("title_concept_code"),
        )
    raw = archive.get("industry_name")
    code = archive.get("industry_concept_code")
    if raw or standard_industry:
        label = raw or standard_industry
        proof = _proof(
            "job_basic",
            basic_id,
            "industry_name" if raw else "industry_concept_code",
            raw or code,
        )
        if standard_industry:
            add("industries", standard_industry, proof, code)
        for name in _industry_names(label):
            add("industries", name, proof, code if name == label else None)
    else:
        # Only the declared industry field of the confirmed input may fill this gap.
        original = archive.get("input_text") or archive.get("raw_text") or ""
        field = "input_text" if archive.get("input_text") else "raw_text"
        for number, line in enumerate(original.splitlines(), 1):
            if declared := _INDUSTRY_FIELD.fullmatch(line):
                proof = _proof(
                    "job_parse_snapshot",
                    archive["snapshot_id"],
                    field,
                    line.strip(),
                    number,
                )
                for name in _industry_names(declared[1]):
                    add("industries", name, proof)
                break

    roles = {row["label"] for row in requirements if row["kind"] == "role"} | {title}
    sourced_duties = {}
    for table, id_key, field, summary in (
        ("job_duty", "duty_id", "responsibilities", "summary_text"),
        ("job_work_content", "content_id", "content_items", "content_summary"),
    ):
        values = archive.get(field)
        if not values and archive.get(summary):
            field, values = summary, [archive[summary]]
        active = list(_duties(values, title, roles))
        if values:
            sourced_duties[(table, field)] = [line for _, line in active]
        for i, line in active:
            if is_private_condition_text(line) or _BODY_RESTRICTION.search(line):
                continue
            for label in (*core_duties(line), *work_activity_terms(line)):
                add(
                    "work_content",
                    label,
                    _proof(table, archive[id_key], field, line, i),
                )

    for row in requirements:
        if not row.get("enabled", True) or row.get("use") in {"review", "opportunity"}:
            continue
        for term in (row.get("rule") or {}).get("terms") or [row]:
            proof = next(iter(term.get("evidence") or row.get("evidence") or ()), None)
            if (
                row.get("adjustment")
                and row.get("id")
                and (not proof or term["label"] not in proof["quote"])
            ):
                proof = _proof(
                    "job_portrait_requirement", row["id"], "label", row["label"]
                )
            if not proof:
                continue
            label, code = term["label"], term.get("concept_code")
            allowed = sourced_duties.get((proof["source_table"], proof["field"]))
            if allowed is not None and not any(
                proof["quote"] in line for line in allowed
            ):
                continue
            if is_private_condition_text(proof["quote"]) or _BODY_RESTRICTION.search(
                proof["quote"]
            ):
                if (
                    label not in proof["quote"]
                    or is_private_condition_text(label)
                    or _BODY_RESTRICTION.search(label)
                    or _BODY_RESTRICTION.search(label)
                ):
                    continue
                proof = {**proof, "quote": label}
            if (
                term["kind"] == "role"
                and _SIMPLE_TERM.fullmatch(label)
                and not re.search(r"经验|经历|以上|及以下|年|优先", label)
            ):
                add("positions", label, proof, code)
            elif term["kind"] == "industry":
                for name in _industry_names(label):
                    add(
                        "industries",
                        name,
                        proof,
                        code if name == label.removesuffix("行业") else None,
                    )
            elif term["kind"] in {"skill", "method"}:
                for action in standard_work_activities(label):
                    add("work_content", action, proof)
            elif term["kind"] in {
                "function",
                "experience",
                "project",
                "responsibility_scope",
                "achievement",
            }:
                for action in work_activity_terms(label):
                    add("work_content", action, proof)
    result = {dimension: list(items.values()) for dimension, items in target.items()}
    # Show concise cross-vocabulary activities first; keep the original order
    # within each group and retain specialist duties for exact comparison.
    result["work_content"].sort(
        key=lambda item: (
            item["label"] not in CORE_DUTIES,
            not is_standard_work_activity(item["label"]),
        )
    )
    return result
