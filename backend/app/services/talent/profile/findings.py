"""Summarize frozen occupational facts and keep each conclusion tied to its source."""

import re
from collections import defaultdict
from datetime import date, datetime
from unicodedata import normalize

from app.common.constants.talent_constants import DIMENSION_KEYS
from app.common.util.credential_privacy import mask_credential_identifiers
from app.common.util.resume_contact_mask import ResumeContactMask
from app.common.util.resume_text_util import resume_lookup_key
from app.services.talent.profile.career import _months, _span
from app.services.talent.profile.features import occupational_features
from app.services.talent.profile.risk import (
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
_SECTION_TITLE = re.compile(
    r"(?:工作(?:业绩|收获|成果|职责|内容)|业绩|项目(?:成果|职责|介绍)|个人能力体现|"
    r"业务目标拆解|落地方案实施)(?:总结)?[：:]?"
)


def heading_only(value):
    return bool(
        _SECTION_TITLE.fullmatch(
            value.strip(" •·●◆\t").removeprefix("具备").removesuffix("经验")
        )
    )


_DUTY_PREFIX = re.compile(
    r"^(?:本人|我)?(?:曾|主要|日常|具体|直接)*(?:负责|承担|从事)(?:了)?\s*"
)
_ROLE_QUALIFIER = re.compile(r"仅|协助|协同|配合|辅助|参与|见习|实习|跟随|团队")
_REQUIREMENTS = re.compile(
    r"(?:^|[\n。；;])\s*(?:招聘要求|岗位要求|任职要求|任职资格)\s*[:：]"
)
_UNPERFORMED = re.compile(
    r"岗位要求|任职资格|需具备|要求具备|希望|目标是|计划开展|预计开展|尚未|未曾|从未|"
    r"(?:未|没有|不|无需)(?:参与|负责|承担|从事|涉及|开展)|并未|不具备|"
    r"不(?:太|够)?(?:擅长|熟悉|熟练|精通|了解|掌握|会)|不能独立"
)
_STATED_STRENGTH = ("擅长", "熟悉", "熟练", "精通", "掌握", "具备", "能够", "拥有")
_PRACTICE_ACTION = re.compile(
    r"管理|分析|评估|评审|审核|审计|核算|结算|对账|盘点|采购|谈判|接待|邀约|"
    r"拓展|运营|投放|回访|测试|质检|巡检|抽样|检验|排产|调度|研发|设计|开发|建模|"
    r"优化|部署|实施|交付|维护|调试|验收|排查|测绘|监测|校准|护理|诊疗|复诊|配台|"
    r"消毒|急救|培训|授课|撰写|招募|招聘|策划|编制|剪辑|翻译|制图|上架|跟单"
)
_PRACTICE_CONTEXT = re.compile(
    r"^(?:由)?(?:团队|项目组|同事|客户|供应商|合作方|甲方|公司|部门)"
    r"(?:主要|共同|直接|独立|已|曾)*(?:负责|承担|参与|完成|主导|使用|提供|开展)"
    r"|招聘要求|岗位描述|职位要求|需熟悉|要求熟悉|计划(?:参与|负责|实施)|尚不|仅了解"
)
_PRACTICE_LABEL = re.compile(r"[\w /+#.、\-]{2,24}")
_GENERIC_DUTIES = re.compile(
    r"(?:其他|相关|日常|常规|各项|协助|参与|负责|支持|配合|项目|工作)*"
    r"(?:管理|分析|评估|审核|开发|测试|运营|维护|策划|培训|实施|宣传|服务|交付|跟进)"
    r"(?:等|相关|工作|事项|任务|活动|事宜)*"
)
_MAX_PRACTICES_PER_EXPERIENCE = 12
_SPECIALTY = re.compile(
    r"(?:^|[\s(])(?P<name>[㐀-鿿]{2,8}?科)(?:的)?"
    r"(?:副主任|主任|主治|执业|住院|助理)?(?:医生|医师|护士|护师|技师)(?=$|[\s)])"
)
_CLINICAL_ROLE = re.compile(r"医生|医师|护士|医护")
_MISSING = {
    "position": "尚无已确认的岗位记录",
    "industry_company": "尚无已确认的行业或企业记录",
    "skill_method": "尚无已确认的技能或使用记录",
    "experience": "尚无已确认的任职或项目经历",
    "education": "尚无已确认的教育经历",
    "credential_language": "尚无已确认的证书、荣誉或语言记录",
    "intent": "未确认主意向或其他求职意向",
}
_PROFICIENCY = {1: "了解", 2: "掌握", 3: "熟练", 4: "精通", 5: "专家"}
_STRENGTH_LIMIT = 5
_STRENGTH_ASPECTS = {
    "DOCUMENTED_OUTCOME": "outcome",
    "ROLE_EXPERIENCE_DURATION": "tenure",
    "DOCUMENTED_PRACTICE": "practice",
    "SKILL_IN_PRACTICE": "practice",
    "SELF_REPORTED_STRENGTH": "self_report",
    "DECLARED_SKILL": "self_report",
}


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

    def add(self, priority, code, title, detail, evidence, *, verified_months=None):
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
                    **({"verified_months": verified_months} if verified_months else {}),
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


def _strength_topic(title):
    clean = normalize("NFKC", title).casefold()
    clean = re.sub(r"^(?:历史自述|自述|历史成果|具备|曾积累)\s*[：:·]?\s*", "", clean)
    clean = re.sub(
        r"\([^)]*\)",
        lambda match: match.group() if _ROLE_QUALIFIER.search(match.group()) else "",
        clean,
    )
    clean = re.sub(r"(?:工作|实践)?经验$", "", clean)
    return re.sub(r"[\W_]", "", clean)


def _strength_candidates(rows):
    candidates = {}
    for row in rows:
        title = row["title"]
        topic = _strength_topic(title)
        if not topic:
            continue
        current = candidates.setdefault(topic, row)
        if current is not row:
            refs = {_locator(ref): ref for ref in current["evidence"]}
            for ref in row["evidence"]:
                refs.setdefault(_locator(ref), ref)
            current["evidence"] = list(refs.values())
    return candidates.values()


def _select_strengths(candidates):
    """Choose a short list and keep the strongest available mix of evidence."""
    counts = defaultdict(int)
    preferred, remaining = [], []
    for candidate in candidates:
        aspect = _STRENGTH_ASPECTS.get(candidate["code"], "credential")
        target = preferred if counts[aspect] < 2 else remaining
        target.append(candidate)
        counts[aspect] += 1
    return (preferred + remaining)[:_STRENGTH_LIMIT]


def _strength_summary(highlights, dimensions):
    if highlights:
        return "；".join(row["title"] for row in highlights[:2]) + "。"
    labels = [dim[0]["label"] for dim in dimensions.values() if dim]
    return (
        "已确认资料涉及" + "、".join(labels[:3]) + "。"
        if labels
        else "当前七个维度均缺少可用的已确认职业记录。"
    )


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
    for clause in _split_clauses(text):
        if clause and not heading_only(clause):
            yield clause.lstrip("•·●◆ \t")


def _split_clauses(text):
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


def _practice_labels(clause):
    if _UNPERFORMED.search(clause) or _PRACTICE_CONTEXT.search(clause):
        return
    text = re.split(r"[（(]", clause, maxsplit=1)[0]
    for part in re.split(r"[，,]", text):
        part = part.strip(" \t·•●◆-")
        if part.startswith(_STATED_STRENGTH) or _PRACTICE_CONTEXT.search(part):
            continue
        # A headed entry already names the practice. Keep qualifiers on a shared list.
        label = _DUTY_PREFIX.sub("", re.split(r"[：:]", part, maxsplit=1)[0]).strip()
        items = [label] if _ROLE_QUALIFIER.search(label) else label.split("、")
        for name in items:
            name = name.strip().removesuffix("等").strip()
            if (
                _PRACTICE_LABEL.fullmatch(name)
                and _PRACTICE_ACTION.search(name)
                and not _GENERIC_DUTIES.fullmatch(name)
                and mask_credential_identifiers(_MASK.text(name)) == name
            ):
                yield name


def _experience_findings(frozen, strengths, risks, practice_tags):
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
            if (
                result
                and not _UNPERFORMED.search(result)
                and (concise := next(_duty_clauses(result), ""))
            ):
                strengths.add(
                    2 if historical else 1,
                    "DOCUMENTED_OUTCOME",
                    (f"{'历史成果 · ' if historical else ''}{_excerpt(concise, 56)}"),
                    f"简历记录的{kind}成果：{result}",
                    [_ref(table, row, result)],
                )
            role = row.get("position_title") or row.get("role_name") or ""
            specialty = _specialty(role)
            descriptions = dict.fromkeys(
                (row.get("responsibilities"), row.get(activity))
            )
            practice = {}
            for description in filter(None, descriptions):
                for clause in _duty_clauses(description):
                    if len(practice) < _MAX_PRACTICES_PER_EXPERIENCE:
                        for name in _practice_labels(clause):
                            practice.setdefault(resume_lookup_key(name), (name, clause))
                    phrase = _duty_phrase(clause, role, specialty)
                    if not phrase:
                        continue
                    original = phrase.removesuffix("经验")
                    focus, *tail = re.split(r"[，,(（]", original, maxsplit=1)
                    experience = (
                        original if tail and _ROLE_QUALIFIER.search(tail[0]) else focus
                    ).strip()
                    if not 2 <= len(experience) <= 42:
                        continue
                    if phrase.startswith(_STATED_STRENGTH):
                        title = f"历史自述：{experience}" if historical else experience
                    else:
                        title = f"{'曾积累' if historical else '具备'}{experience}经验"
                    strengths.add(
                        4 if historical else 3,
                        "DOCUMENTED_PRACTICE",
                        title,
                        "简历的任职或项目经历记载了这项实践。",
                        [_ref(table, row, clause)],
                    )
            practice_tags.extend(
                {
                    "kind": "tag",
                    "values": {"tag_type": 20, "tag_name": name},
                    "evidence": [_ref(table, row, clause)],
                }
                for name, clause in list(practice.values())[
                    :_MAX_PRACTICES_PER_EXPERIENCE
                ]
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
        practice = [
            ref
            for item in matches
            if item.get("kind") != "skill_declared"
            for ref in item["evidence"]
            if ref["source_type"] in _PRACTICE
        ]
        current = [item for item in matches if not item.get("historical")]
        levels = {
            _PROFICIENCY[item["facts"]["proficiency_code"]]
            for item in current
            if item.get("facts", {}).get("proficiency_code") in _PROFICIENCY
        }
        level = levels.pop() if len(levels) == 1 else None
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
            verified_months=months,
        )


_SELF_DESCRIPTION = re.compile(
    r"(?:擅长|熟悉|熟练|精通|掌握|具备|拥有|曾从事|工作经验|有.{1,36}经验)"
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
                    f"自述：{_excerpt(text, 48)}",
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


def summarize(
    frozen: dict,
    dimensions: dict,
    assessed_at: date,
) -> dict:
    """Summarize a portrait from the same frozen input as all seven dimensions."""
    assessment = (
        assessed_at.date() if isinstance(assessed_at, datetime) else assessed_at
    )
    strengths, risks = _Findings(), _Findings()
    practice_tags = []
    _experience_findings(frozen, strengths, risks, practice_tags)
    _duration_findings(frozen, assessment, strengths)
    _self_findings(frozen, strengths)
    skill_names = _skill_findings(
        dimensions["skill_method"], frozen["primary_resume_id"], strengths, risks
    )
    _credential_findings(frozen, assessment, strengths, risks)
    highlights = _select_strengths(_strength_candidates(strengths.ordered()))
    features = occupational_features(frozen, dimensions, assessment)
    features["derived_tags"].extend(practice_tags)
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
    risk_assessment = assess_career_risks(frozen, dimensions, assessment)
    for check in risk_assessment["checks"]:
        if check["key"] == "certificate_expired":
            for item in check["items"]:
                risks.add(1, **item)
    return {
        **features,
        "risk_assessment": risk_assessment,
        "summary_text": _strength_summary(highlights, dimensions),
        "skills": skill_names,
        "strengths": highlights,
        "risks": risks.ordered(),
        "dimensions": _coverage(dimensions),
    }
