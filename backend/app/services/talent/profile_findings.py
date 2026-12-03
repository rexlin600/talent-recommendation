"""Summarize frozen occupational facts and keep each conclusion tied to its source."""

import re
from collections import defaultdict
from datetime import date, datetime
from unicodedata import normalize

from app.common.constants.talent_constants import DIMENSION_KEYS
from app.common.util.resume_contact_mask import ResumeContactMask
from app.services.talent.profile_career import _months, _span
from app.services.talent.profile_features import occupational_features
from app.services.talent.profile_risk import (
    WORK,
    _conflicts,
    _periods,
    assess_career_risks,
    date_bounds,
)

_MASK = ResumeContactMask([])
_PRACTICE = {"resume_work_experience", "resume_project_experience"}
_DURATION_ONLY = re.compile(
    r"^(?:工作|任职|实习|任职时间|工作时间)?[：:\s]*(?:\d+(?:\.\d+)?\s*(?:年|个?月|天)\s*)+[。.]?$"
)
_DUTY_SEPARATOR = re.compile(
    r"[。！？!?；;\n]+|(?<![^\s。！？!?；;])[（(]?\d{1,2}(?:[、．）)]|\.(?=\s*[^\d\s]))\s*|[（(）)]"
)
_DUTY_PREFIX = re.compile(
    r"^(?:本人|我)?(?:曾|主要|日常|具体|直接)*(?:负责|承担|从事)(?:了)?\s*"
)
_REQUIREMENTS = re.compile(
    r"(?:^|[\n。；;])\s*(?:招聘要求|岗位要求|任职要求|任职资格)\s*[:：]"
)
_UNPERFORMED = re.compile(
    r"岗位要求|任职资格|需具备|要求具备|希望|目标是|计划开展|预计开展|尚未|未曾|从未|"
    r"(?:未|没有|不|无需)(?:参与|负责|承担|从事|涉及|开展)|并未|不具备|"
    r"不(?:太|够)?(?:擅长|熟悉|熟练|精通|了解|掌握|会)|不能独立"
)
_STATED_STRENGTH = ("擅长", "熟悉", "熟练", "精通", "掌握", "具备", "能够", "拥有")
_SPECIALTY = re.compile(
    r"(?:^|[\s(])(?P<name>[㐀-鿿]{2,8}?科)(?:的)?"
    r"(?:副主任|主任|主治|执业|住院|助理)?(?:医生|医师|护士|护师|技师)(?=$|[\s)])"
)
_CLINICAL_ROLE = re.compile(r"医生|医师|护士|医护")
_MISSING = {
    "position_function": "尚无已确认的岗位或职能记录",
    "industry_company": "尚无已确认的行业或企业记录",
    "skill_method": "尚无已确认的技能或使用记录",
    "experience": "尚无已确认的任职或项目经历",
    "education": "尚无已确认的教育经历",
    "credential_language": "尚无已确认的证书、荣誉或语言记录",
    "intent": "未确认主意向或其他求职意向",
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
    for key in DIMENSION_KEYS:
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
    bounds = date_bounds(value, precision)
    return bounds[int(last)] if bounds else None


def _adopted_rows(frozen, table):
    return (
        row
        for row in frozen["facts"].get(table, [])
        if row["resume_id"] == frozen["primary_resume_id"] or row.get("supplement_id")
    )


def _duty_clauses(text):
    """Split résumé lists without breaking a parenthesized explanation of an activity."""
    text = _REQUIREMENTS.split(text, maxsplit=1)[0]
    start = depth = 0
    for token in _DUTY_SEPARATOR.finditer(text):
        value = token.group()
        if value in "（(":
            depth += 1
        elif value in "）)":
            depth = max(0, depth - 1)
        elif depth == 0:
            yield text[start : token.start()].strip()
            start = token.end()
    yield text[start:].strip()


def _specialty(role):
    match = _SPECIALTY.search(normalize("NFKC", role or ""))
    return match["name"] if match else ""


def _duty_phrase(clause, role, specialty):
    if not clause or _UNPERFORMED.search(clause) or _DURATION_ONLY.fullmatch(clause):
        return ""
    phrase = _DUTY_PREFIX.sub("", clause.strip(" \t·•●◆-:："))
    # A repeated item is one activity. Keep its neighboring list items in order.
    phrase = re.sub(r"(?:^|(?<=、))([^、]+)(?:、\1)+(?=、|$)", r"\1", phrase)
    phrase = re.sub(r"的(配台)$", r"\1", phrase)
    if specialty and phrase == "邀约患者":
        return f"{specialty}患者邀约"
    if phrase == "病例书写" and _CLINICAL_ROLE.search(role):
        return "病历书写"
    return phrase


def _experience_findings(frozen, strengths, risks):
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
            historical = row["resume_id"] != frozen["primary_resume_id"]
            result = row.get(achievement)
            if result and not _UNPERFORMED.search(result):
                strengths.add(
                    1,
                    "DOCUMENTED_OUTCOME",
                    f"{'历史' if historical else ''}{kind}中取得的成果：{_excerpt(result, 80)}",
                    f"简历记录的{kind}成果：{result}",
                    [_ref(table, row, result)],
                )
            role = row.get("position_title") or row.get("role_name") or ""
            specialty = _specialty(role)
            descriptions = dict.fromkeys(
                (row.get("responsibilities"), row.get(activity))
            )
            for description in filter(None, descriptions):
                for clause in _duty_clauses(description):
                    phrase = _duty_phrase(clause, role, specialty)
                    if not phrase:
                        continue
                    experience = phrase.removesuffix("经验")
                    if phrase.startswith(_STATED_STRENGTH):
                        title = f"历史自述：{phrase}" if historical else phrase
                    else:
                        title = f"{'曾积累' if historical else '具备'}{experience}经验"
                    strengths.add(
                        4 if historical else 3,
                        "DOCUMENTED_PRACTICE",
                        title,
                        "简历的任职或项目经历记载了这项实践。",
                        [_ref(table, row, clause)],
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
            title = (
                f"{level}{name}"
                if level
                else f"{'曾积累' if historical else '具备'}{name}实践经验"
            )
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
                if level:
                    strengths.add(
                        4,
                        "DECLARED_SKILL",
                        f"{level}{name}",
                        f"候选人在技能栏自述{level}{name}。",
                        self_report,
                    )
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


def _duration_findings(frozen, assessed, strengths):
    jobs = [p for p in _periods(frozen, assessed) if p.table == WORK]
    disputed, _ = _conflicts(jobs)
    scopes = defaultdict(list)
    for period in jobs:
        row = period.row
        role = row.get("position_title") or row.get("role_name")
        span = _span(period, assessed)
        if not role or not span or period.source_key in disputed:
            continue
        historical = row["resume_id"] != frozen["primary_resume_id"]
        scope = (
            _specialty(role)
            or re.split(r"[（(]", role, maxsplit=1)[0].strip()
            or role.strip()
        )
        if not scope:
            continue
        scopes[(scope, historical)].append((span, period, role))
    for (scope, historical), matches in scopes.items():
        months = _months(span for span, _, _ in matches)
        if months <= 0:
            continue
        years, remainder = divmod(months, 12)
        duration = (f"{years}年" if years else "") + (
            f"{remainder}个月" if remainder else ""
        )
        # The appointment qualifies the stated role or its explicit specialty.
        # Employer/client industry alone does not establish a line of work.
        if years and remainder and not historical:
            title = f"超{years}年{scope}工作经验"
        else:
            title = f"{'曾积累' if historical else '具备'}{duration}{scope}工作经验"
        refs = []
        for _, period, role in matches:
            ref = period.ref
            refs.append(
                ref
                if role in ref["snippet"]
                else _ref(WORK, period.row, f"{role} · {ref['snippet']}")
            )
        strengths.add(
            4 if historical else 2,
            "ROLE_EXPERIENCE_DURATION",
            title,
            f"按有明确日期的任职经历去除重叠时段后，{scope}工作经验累计{duration}。",
            refs,
        )


_SELF_DESCRIPTION = re.compile(
    r"(?:擅长|熟悉|熟练|精通|掌握|具备|拥有|曾从事|工作经验|能力|有.{1,36}经验)"
)
_UNREALIZED = re.compile(
    r"招聘|任职要求|岗位要求|希望|意向|计划|目标是|尚未|暂未|缺少|没有|并无|不具备|不擅长|不熟悉"
)


def _self_findings(frozen, strengths):
    for row in _adopted_rows(frozen, "resume_self_evaluation"):
        for field in ("strengths", "specialties", "summary"):
            for part in re.split(r"[。！？；;\n]", row.get(field) or ""):
                text = part.strip()
                if not text or _UNREALIZED.search(text):
                    continue
                if not _SELF_DESCRIPTION.search(text):
                    continue
                strengths.add(
                    4,
                    "SELF_REPORTED_STRENGTH",
                    f"自述：{_excerpt(text, 80)}",
                    text,
                    [_ref("resume_self_evaluation", row, text)],
                )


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
            4,
            "DOCUMENTED_CERTIFICATE",
            f"曾获得{name}",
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
            scope = f"{language}{row.get('ability_name') or ''}"
            strengths.add(
                3,
                "DOCUMENTED_LANGUAGE",
                f"{scope}水平为{grade}",
                f"简历披露的{scope}水平为{grade}。",
                [_ref("resume_language", row, f"{language} {grade}")],
            )
    for row in _adopted_rows(frozen, "resume_award"):
        name = row.get("award_name")
        if name:
            strengths.add(
                5,
                "DOCUMENTED_AWARD",
                f"曾获{name}",
                f"简历列有“{name}”。",
                [_ref("resume_award", row, name)],
            )


def summarize(frozen: dict, dimensions: dict, assessed_at: date) -> dict:
    """Summarize a portrait from the same frozen input as all seven dimensions."""
    assessment = (
        assessed_at.date() if isinstance(assessed_at, datetime) else assessed_at
    )
    strengths, risks = _Findings(), _Findings()
    _experience_findings(frozen, strengths, risks)
    _duration_findings(frozen, assessment, strengths)
    _self_findings(frozen, strengths)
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
    features = occupational_features(frozen, dimensions, assessment)
    for row in _adopted_rows(frozen, "resume_basic"):
        raw = row.get("ethnicity_raw") or row.get("ethnicity")
        if raw:
            term = (
                frozen["knowledge"]
                .get("ethnicity", {})
                .get(row.get("ethnicity_code"), {})
            )
            features["derived_tags"].append(
                {
                    "kind": "tag",
                    "values": {
                        "tag_type": 16,
                        "tag_name": term.get("label") or raw,
                        "concept_code": term.get("reference"),
                    },
                    "evidence": [_ref("resume_basic", row, raw)],
                }
            )
    return {
        **features,
        "risk_assessment": assess_career_risks(frozen, dimensions, assessment),
        "summary_text": summary,
        "skills": skill_names,
        "strengths": highlights,
        "risks": risks.ordered(),
        "dimensions": _coverage(dimensions),
    }
