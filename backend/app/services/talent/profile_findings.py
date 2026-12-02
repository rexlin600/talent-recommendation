"""Summarize frozen occupational facts and keep each conclusion tied to its source."""

import calendar
import re
from collections import defaultdict
from datetime import date, datetime

from app.common.util.resume_contact_mask import ResumeContactMask
from app.models.talent.profile_versioning import DIMENSION_TABLES
from app.services.talent.profile_features import occupational_features

_MASK = ResumeContactMask([])
_PRACTICE = {"resume_work_experience", "resume_project_experience"}
_DURATION_ONLY = re.compile(
    r"^(?:工作|任职|实习|任职时间|工作时间)?[：:\s]*(?:\d+(?:\.\d+)?\s*(?:年|个?月|天)\s*)+[。.]?$"
)
_MISSING = {
    "position_function": "尚无已确认的岗位或职能记录",
    "industry_company": "尚无已确认的行业或企业记录",
    "skill_method": "尚无已确认的技能或使用记录",
    "experience": "尚无已确认的任职或项目经历",
    "education": "尚无已确认的教育经历",
    "credential_language": "尚无已确认的证书、荣誉或语言记录",
    "intent": "未确认主意向",
}
_PROFICIENCY = {1: "了解", 2: "掌握", 3: "熟练", 4: "精通", 5: "专家"}


def _excerpt(value, limit):
    """Keep source wording and visibly mark a truncated excerpt."""
    full = " ".join(str(value or "").split())
    safe = _MASK.text(full)
    return safe if len(safe) <= limit else safe[: limit - 1] + "…"


def _locator(ref):
    return ref["source_type"], ref["source_resume_id"], ref["source_record_id"]


def _ref(table, row, text):
    return {
        "source_type": table,
        "source_resume_id": row["resume_id"],
        "source_record_id": row["id"],
        "snippet": _excerpt(text, 500),
    }


class _Findings:
    def __init__(self):
        self.entries = {}

    def add(self, priority, code, title, detail, evidence):
        if not evidence:
            return
        title = _excerpt(title, 150)
        detail = _excerpt(detail, 500)
        key = (code, title, detail)
        if key not in self.entries:
            self.entries[key] = (
                priority,
                {
                    "code": code,
                    "title": title,
                    "detail": detail,
                    "evidence": [],
                },
            )
        stored = self.entries[key][1]["evidence"]
        seen = {_locator(ref) for ref in stored}
        for ref in evidence:
            if _locator(ref) not in seen:
                stored.append(ref)
                seen.add(_locator(ref))

    def ordered(self):
        return [
            row for _, row in sorted(self.entries.values(), key=lambda value: value[0])
        ]


def _coverage(dimensions):
    metrics = {}
    for key in DIMENSION_TABLES:
        locators = {
            _locator(ref) for item in dimensions[key] for ref in item["evidence"]
        }
        count = len(locators)
        metrics[key] = {
            "score": min(5, count) if count else None,
            "basis": f"{count} 条独立来源明细，按来源简历、明细表和行去重"
            if count
            else _MISSING[key],
        }
    return metrics


def _date_edge(value, precision, last):
    if not value or precision not in (1, 2, 3):
        return None
    moment = date.fromisoformat(str(value))
    if precision == 1:
        return date(moment.year, 12, 31) if last else date(moment.year, 1, 1)
    if precision == 2:
        day = calendar.monthrange(moment.year, moment.month)[1] if last else 1
        return moment.replace(day=day)
    return moment


def _adopted_rows(frozen, table):
    return (
        row
        for row in frozen["facts"].get(table, [])
        if row["resume_id"] == frozen["primary_resume_id"] or row.get("supplement_id")
    )


def _experience_findings(frozen, strengths, risks):
    primary = frozen["primary_resume_id"]
    for table, kind, activity, achievement in (
        (
            "resume_project_experience",
            "项目",
            "project_content",
            "project_achievements",
        ),
        ("resume_work_experience", "任职", "work_content", "work_achievements"),
    ):
        for row in _adopted_rows(frozen, table):
            subject = (
                row.get("project_name")
                or row.get("position_title")
                or row.get("role_name")
                or row.get("company_name")
                or kind
            )
            label = _excerpt(subject, 38)
            historical = "历史" if row["resume_id"] != primary else ""
            result = row.get(achievement)
            duties = row.get("responsibilities") or row.get(activity)
            if result:
                strengths.add(
                    1,
                    "DOCUMENTED_OUTCOME",
                    f"{historical}{label} · {_excerpt(result, 64)}",
                    f"简历记录的{kind}成果：{result}",
                    [_ref(table, row, result)],
                )
            elif duties and not _DURATION_ONLY.fullmatch(duties.strip()):
                strengths.add(
                    4,
                    "DOCUMENTED_PRACTICE",
                    f"{historical}{label} · {_excerpt(duties, 64)}",
                    f"{kind}记录中的具体工作：{duties}",
                    [_ref(table, row, duties)],
                )
            start = _date_edge(row.get("start_date"), row.get("start_precision"), False)
            end = _date_edge(row.get("end_date"), row.get("end_precision"), True)
            if start and end and start > end:
                dates = f"{row['start_date']} 至 {row['end_date']}"
                risks.add(
                    1,
                    "PERIOD_ORDER",
                    f"核对{label}的起止时间",
                    f"即使按已知日期精度展开，开始时间仍晚于结束时间（{dates}）。",
                    [_ref(table, row, dates)],
                )


def _skill_findings(items, primary, strengths, risks):
    groups = defaultdict(list)
    for item in items:
        name = item["label"].strip()
        if name:
            groups[item.get("concept_code") or name.casefold()].append(item)
    names = []
    for matches in groups.values():
        name = matches[0]["label"]
        names.append(name)
        refs = {}
        for item in matches:
            for ref in item["evidence"]:
                refs.setdefault(_locator(ref), ref)
        practice = [ref for ref in refs.values() if ref["source_type"] in _PRACTICE]
        current = [item for item in matches if not item.get("historical")]
        level = next(
            (
                _PROFICIENCY[item["facts"]["proficiency_code"]]
                for item in current
                if item.get("facts", {}).get("proficiency_code") in _PROFICIENCY
            ),
            None,
        )
        if practice:
            historical = all(ref["source_resume_id"] != primary for ref in practice)
            title = f"{'历史' if historical else ''}{name}有实践记录"
            detail = f"经历中记录了{name}的使用：{practice[0]['snippet']}"
            if level:
                detail += f"。主简历标注该技能为“{level}”。"
            strengths.add(2, "SKILL_IN_PRACTICE", title, detail, list(refs.values()))
        elif current:
            self_report = [
                ref
                for ref in refs.values()
                if ref["source_type"] == "resume_skill"
                and ref["source_resume_id"] == primary
            ]
            if self_report:
                statement = (
                    f"主简历标注“{level}”" if level else f"主简历技能栏列有{name}"
                )
                risks.add(
                    5,
                    "SKILL_PRACTICE_TO_VERIFY",
                    f"补充{name}的使用实例",
                    f"{statement}；当前画像缺少可定位的使用案例，可补充具体项目和职责。",
                    self_report,
                )
    return names


def _credential_findings(frozen, assessment, strengths, risks):
    for row in _adopted_rows(frozen, "resume_certificate"):
        name = row.get("certificate_name")
        if not name:
            continue
        expiry = row.get("valid_until")
        reference = _ref("resume_certificate", row, f"{name} {expiry or ''}".strip())
        if expiry and date.fromisoformat(str(expiry)) < assessment:
            risks.add(
                1,
                "CERTIFICATE_EXPIRED",
                f"核对{name}的续期情况",
                f"简历记载到期日为 {expiry}，评估日为 {assessment.isoformat()}。",
                [reference],
            )
            continue
        strengths.add(
            3,
            "DOCUMENTED_CERTIFICATE",
            f"资质记录 · {name}",
            "简历列有该资质"
            + (f"，颁发方为{row['issuer_name']}" if row.get("issuer_name") else "")
            + "。",
            [reference],
        )
        if not expiry and (
            row.get("valid_from")
            or re.search("驾驶证|驾照|执业证|注册证|操作证|作业证", name)
        ):
            risks.add(
                3,
                "CERTIFICATE_VALIDITY_TO_VERIFY",
                f"确认{name}的适用期限",
                "已记录该证书，但当前简历未披露截止日期，可核对证照记录。",
                [reference],
            )
    for row in _adopted_rows(frozen, "resume_language"):
        language = row.get("language_name")
        grade = row.get("proficiency_text") or _PROFICIENCY.get(
            row.get("proficiency_code")
        )
        if (
            language
            and grade
            and row["resume_id"] == frozen["primary_resume_id"]
            and not (
                row.get("valid_until")
                and date.fromisoformat(str(row["valid_until"])) < assessment
            )
        ):
            strengths.add(
                3,
                "DOCUMENTED_LANGUAGE",
                f"{language} · {grade}",
                f"简历披露的语言水平为{grade}。",
                [_ref("resume_language", row, f"{language} {grade}")],
            )
    for row in _adopted_rows(frozen, "resume_award"):
        name = row.get("award_name")
        if name:
            strengths.add(
                5,
                "DOCUMENTED_AWARD",
                f"荣誉记录 · {name}",
                f"简历列有“{name}”。",
                [_ref("resume_award", row, name)],
            )


def summarize(frozen: dict, dimensions: dict, assessed_at: date) -> dict:
    """Build the version summary from the same frozen input as all seven dimensions."""
    assessment = (
        assessed_at.date() if isinstance(assessed_at, datetime) else assessed_at
    )
    strengths, risks = _Findings(), _Findings()
    _experience_findings(frozen, strengths, risks)
    skill_names = _skill_findings(
        dimensions["skill_method"], frozen["primary_resume_id"], strengths, risks
    )
    _credential_findings(frozen, assessment, strengths, risks)
    highlights = strengths.ordered()
    if highlights:
        summary = "；".join(row["title"] for row in highlights[:2]) + "。"
    else:
        labels = [dim[0]["label"] for dim in dimensions.values() if dim]
        summary = (
            "已确认资料涉及" + "、".join(labels[:3]) + "。"
            if labels
            else "当前七个维度均缺少可用的已确认职业记录。"
        )
    return {
        **occupational_features(frozen, dimensions, assessment),
        "summary_text": summary,
        "skills": skill_names,
        "strengths": highlights,
        "risks": risks.ordered(),
        "dimensions": _coverage(dimensions),
    }
