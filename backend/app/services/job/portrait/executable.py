"""Conservative compilation of explicit occupational requirements.

Keep the parent wording and evidence. Never interpret a missing fact as a
successful test or a proven conflict.
"""

import re
from dataclasses import replace
from unicodedata import normalize

from app.schemas.talent.profile import ProfileEvidence
from app.services.job.portrait.occupational_terms import (
    DURATION_NUMBER,
    stated_duration,
)
from app.services.knowledge.mentions import PROFICIENCY_CODES


def _compact(value):
    return re.sub(r"\s+", "", normalize("NFKC", value or "")).strip("。.;")


_EXCLUSION = re.compile(
    r"(?:一律|明确|暂)?(?:不接受|不考虑|不要|排除)(?P<after>.+)"
    r"|(?P<before>.+?)(?:者|的)?(?:一律|暂)?(?:不接受|不考虑|不要|排除)"
)
_OUTSOURCED = re.compile(
    r"(?:(?:本人|自己|我)?(?:担任|任职于|就职于|作为|系|是|属于|入职)|(?:本人|我)为)"
    r"(?:一家)?(?P<side>乙方|外包)(?:人员|公司|员工|单位|团队成员|工程师|客服|岗位|方)?"
    r"(?=$|[，。；,;：:、\s]|负责|承担|参与)"
)
_OCCUPATIONS = {"实习生", "幼师", "会计", "护士"}


def _excluded_occupations(text):
    # A source column may mix job titles with a schooling heading. Do not
    # infer a current profession from a diploma or from a former placement.
    match = _EXCLUSION.fullmatch(text)
    if match:
        names = re.split(r"[/、]|或者?", match["before"] or match["after"])
        if len(names) > 1 and "实习生" in names and set(names) <= _OCCUPATIONS:
            return names
    return []


def exclusion_subject(kind: str, label: str) -> str | None:
    """Only a whole, closed exclusion can relax the missing-evidence policy."""
    if kind not in {"major", "experience"}:
        return None
    found = _EXCLUSION.fullmatch(_compact(label))
    if not found:
        return None
    subject = found["before"] or found["after"]
    if kind == "major" and subject in {"理科", "文科", "理科专业", "文科专业"}:
        return subject.removesuffix("专业")
    if kind == "experience":
        if titles := _excluded_occupations(_compact(label)):
            return "、".join(titles)
        names = re.split(
            r"[/、]|或者?", re.sub(r"(?:工作)?(?:经历|经验|背景)$", "", subject)
        )
        if names and all(name in {"外包", "乙方"} for name in names):
            return "、".join(dict.fromkeys(names))
    return None


def is_current_occupation_exclusion(rule):
    return (
        rule.kind == "experience_exclusion"
        and set(rule.subject.split("、")) <= _OCCUPATIONS
    )


def match_exclusion(
    rule, facts, experiences, *, as_of=None, intents=(), stage_facts=None
):
    # No inference from a university name, a degree title, serving a contractor
    # or managing outsourced staff. Use a direct record of the forbidden fact.
    if rule.kind == "major_exclusion":
        for item in facts:
            if item.basis != "education_record" or getattr(item, "historical", False):
                continue
            major = next((f.value for f in item.fields if f.key == "major"), "")
            if _compact(major).removesuffix("专业") == rule.subject and item.evidence:
                return "gap", f"教育记录明示所学专业为{major}", item.evidence
    elif rule.kind == "experience_exclusion":
        targets = set(rule.subject.split("、"))
        current_titles = is_current_occupation_exclusion(rule)
        if current_titles and as_of is not None:
            from app.services.recommendation.job_fit import (
                _candidate_stage,
                _current_work,
            )
        if current_titles and "实习生" in targets and as_of is not None:
            experiences = list(experiences)
            result = _candidate_stage(
                replace(rule, subject="不接受实习生", kind="candidate_stage"),
                facts,
                experiences,
                as_of,
                intents,
                stage_facts,
            )
            if result[0] == "gap":
                return result
        for work in experiences:
            if work.kind != "work" or work.historical:
                continue
            if current_titles:
                if (
                    as_of is not None
                    and _current_work(work, as_of)
                    and _compact(work.position) in targets - {"实习生"}
                ):
                    proof = ProfileEvidence(
                        resume_id=work.source.resume_id,
                        revision=work.source.revision,
                        source_type=work.source.source_type,
                        record_id=work.source.record_id,
                        supplement_id=work.source.supplement_id,
                        snippet="当前职称 · " + _compact(work.position),
                    )
                    return "gap", proof.snippet, [proof]
                continue
            for value in (
                work.position,
                work.role,
                work.responsibilities,
                work.activity,
            ):
                for sentence in re.split(r"[，。；,;\n]", value or ""):
                    found = _OUTSOURCED.match(_compact(sentence))
                    if found and found["side"] in targets:
                        proof = ProfileEvidence(
                            resume_id=work.source.resume_id,
                            revision=work.source.revision,
                            source_type=work.source.source_type,
                            record_id=work.source.record_id,
                            supplement_id=work.source.supplement_id,
                            snippet=found[0],
                        )
                        return "gap", "任职记录明示" + found[0], [proof]
    return "unknown", "未见直接证明命中排除项的记录", []


# The API fits at most eight leaves. A partial OR or truncated list must not
# replace the original clause.
_LIST = re.compile(r"、|/|或者?|[,，]")
_UNSUPPORTED = re.compile(
    r"不(?:要|考虑|录用|接受|允许|得|可|需要|限|要求)|排除|拒绝|介意|否则|例外|"
    r"若|条件|除非|无需|没有|无须|优先|优选|加分|为佳|以上学历|分别|至少一项|"
    r"同时|并且|以及|都要|均需|均须|其中之一|暂不|以外|仅限|必须同时"
)
_NAME = re.compile(r"[\u3400-\u9fffA-Za-z0-9#+.\-]{2,28}")
_RESOURCE = re.compile(r"基础知识|原理与落地场景")
_GRADES = re.compile("|".join(sorted(PROFICIENCY_CODES, key=len, reverse=True)))
_DURATION = re.compile(
    rf"(?:至少|最低|不少于|不低于|≥|>=)?(?P<n>{DURATION_NUMBER})"
    r"(?P<unit>年|个月)(?:及以上|以上|\+)?(?:的)?"
)
_TAIL = re.compile(r"(?:等)?(?:相关|同岗)?(?:工作|从业|任职)?(?:经验|经历|背景)$")


def _valid_name(name):
    return bool(
        _NAME.fullmatch(name)
        and not _UNSUPPORTED.search(name)
        and not name.isdecimal()
        and not re.search(
            r"等|经验|经历|以上|以下|年|个月|必须|需要|相关|熟悉|熟练|掌握|精通|了解",
            name,
        )
        and name not in {"其他", "专业", "行业", "岗位", "工作", "都可", "不限", "能力"}
    )


def major_alternatives(text):
    alternatives = re.split(r"或者?", text)
    return 2 <= len(alternatives) <= 4 and all(
        _valid_name(name)
        and not re.search(r"若|如有|如果|且|和|与|并|同时|以下|不少于", name)
        for name in alternatives
    )


def _group(row, terms, operator):
    if not 2 <= len(terms) <= 8:
        return row
    return row | {
        "rule": {"operator": operator, "same_experience": False, "terms": terms},
        "min_value": None,
        "max_value": None,
        "unit": None,
        "min_proficiency_code": None,
        "term_id": None,
        "catalog": None,
        "concept_ref": None,
    }


def _majors(row, text):
    text = re.sub(r"^(?:专业要求[:：]?|所学专业(?:须为|为|是)|必须为)", "", text)
    text = re.sub(
        r"(?:或(?:者)?相关专业|等(?:相关工程|影视相关|相关)?专业|相关专业|专业)$",
        "",
        text,
    )
    names = list(dict.fromkeys(v.removesuffix("专业") for v in _LIST.split(text)))
    if not all(_valid_name(re.sub(r"\([a-zA-Z]+\)$", "", name)) for name in names):
        return row
    if len(names) > 8:
        # Each published term can already represent up to four exact alternatives.
        # Repack only simple names supported by the matcher, never truncate.
        if len(names) > 32 or any(
            re.search(r"若|如有|如果|且|和|与|并|同时|以下|不少于|[()（）]", n)
            for n in names
        ):
            return row
        width = (len(names) + 7) // 8
        names = ["或".join(names[i : i + width]) for i in range(0, len(names), width)]
    return _group(row, [{"kind": "major", "label": n} for n in names], "any")


def _skills(row, text):
    terms = []
    text = re.sub(r"^(?:必须|要求|需要|须)", "", text)
    text = re.sub(r"等(?:[\u3400-\u9fff]{0,6}基础知识|常用工具|软件|工具)?$", "", text)
    level = row.get("min_proficiency_code")
    for phrase in _LIST.split(text):
        if match := _GRADES.match(phrase):
            grade = PROFICIENCY_CODES[match[0]]
            if row.get("min_proficiency_code") and row["min_proficiency_code"] != grade:
                return row
            level = grade
            phrase = phrase[match.end() :]
        name = re.sub(r"^(?:使用|操作|运用)", "", phrase)
        if not _valid_name(name) or _RESOURCE.search(name):
            return row
        terms.append(
            {"kind": row["kind"], "label": name, "min_proficiency_code": level}
        )
    return _group(row, terms, "any" if "或" in text else "all")


def _tenure(text):
    hits = list(_DURATION.finditer(text))
    if len(hits) != 1:
        return text, {}
    hit = hits[0]
    if hit.start() and text[hit.start() - 1] in "0123456789至到~—–-.":
        return text, {}
    if text[hit.end() :].startswith(("以下", "以内")):
        return text, {}
    stated = stated_duration(hit)
    if not stated["min_value"]:
        return text, {}
    return text[: hit.start()] + text[hit.end() :], stated


def _specialization(row, text):
    parts = re.split(r"[,，]其中(?:包含)?", text)
    if len(parts) != 2:
        return row
    first, total = _tenure(parts[0])
    second, part = _tenure(parts[1])
    if not total or not part:
        return row
    field = _TAIL.sub("", first)
    activity = _TAIL.sub("", second)
    if field.endswith("行业") and activity in {"团队管理", "项目管理"}:
        specialty = field + activity
    elif field == "软件测试" and re.fullmatch(
        r"[A-Za-z0-9]{2,8}(?:相关)?产品", activity
    ):
        specialty = activity.replace("相关", "") + field
    else:
        return row
    if not _valid_name(field) or not _valid_name(specialty):
        return row
    return _group(
        row,
        [
            {"kind": "experience", "label": field, **total},
            {"kind": "experience", "label": specialty, **part},
        ],
        "all",
    )


def _experience(row, text):
    text = re.sub(
        r"^(?:必须|要求|需要)?(?:具备|具有|拥有|有(?!机|线|色|害|效|限))?", "", text
    )
    if "其中" in text:
        return _specialization(row, text)
    if m := re.fullmatch(r"相关岗位(?:工作)?经验\(([^()]+)\)", text):
        text = m[1] + "经验"
    text, threshold = _tenure(
        text.removesuffix("经验要求") + "经验" if text.endswith("经验要求") else text
    )
    if threshold and text in {"工作经验", "经验", "工作年限", "累计工作经验"}:
        return row | {"label": row["label"], "kind": "work_years", **threshold}
    if threshold and row["kind"] == "business_domain" and _valid_name(text):
        return row | {"label": text, "kind": "experience", **threshold}
    if not _TAIL.search(text):
        return row
    text = _TAIL.sub("", text)
    if re.search(
        r"年|个月|其中|期间|以内|至少|要求|以上|以下|具备|正式|[：:（）()]", text
    ):
        return row
    if text.startswith("参与公司项目开发") and text.endswith("项目开发"):
        text = text.removeprefix("参与公司项目开发")
    # Shared tails apply only with a concrete scope. Never turn '珠宝、服装行业销售'
    # into an unrelated generic 销售 branch.
    kind = "experience"
    if m := re.fullmatch(r"(.+?)(?:等相关|等)?行业(销售|收银|采购|运营)?", text):
        if m[2]:
            names = [v + "行业" + m[2] for v in _LIST.split(m[1])]
        else:
            kind = "industry"
            names = _LIST.split(m[1])
    elif m := re.fullmatch(r"(.+?)等相关(收银|销售|采购|运营)", text):
        names = [v.removesuffix("行业") + "行业" + m[2] for v in _LIST.split(m[1])]
    elif m := re.fullmatch(
        r"([\u3400-\u9fffA-Za-z0-9]{2,10})/([\u3400-\u9fffA-Za-z0-9]{2,10})(产品经理|处理厂实操管理)",
        text,
    ):
        names = [m[1] + m[3], m[2] + m[3]]
    elif m := re.fullmatch(
        r"(废水|污水)/(废水|污水)厂(生产主管|生产经理)/(生产主管|生产经理)", text
    ):
        names = [
            water + "厂" + title for water in (m[1], m[2]) for title in (m[3], m[4])
        ]
    elif "/" in text and not text.endswith("/车行"):
        return row
    else:
        names = [_TAIL.sub("", value) for value in _LIST.split(text)]
    if not all(_valid_name(name) for name in names):
        return row
    if len(names) == 1 and threshold:
        return row | {"label": names[0], "kind": kind, **threshold}
    if "或" not in text and kind != "industry" and not re.search(r"行业|/", text):
        # An unqualified enumeration such as “资产管理、产权办理” is not an OR.
        operator = "all"
    else:
        operator = "any"
    return _group(
        row, [{"kind": kind, "label": name, **threshold} for name in names], operator
    )


def compile_requirement(row, *, manual=False):
    """Decompose a literal, unedited hard condition. Preserve unsupported clauses."""
    if (
        row.get("tier") != "hard"
        or row.get("basis") != "explicit"
        or not row.get("enabled", True)
        or row.get("adjustment")
        and not manual
        or row.get("rule")
        or row.get("experience_group")
        or any(
            row.get(key) is not None
            for key in (
                "concept_code",
                "certificate_id",
                "min_value",
                "max_value",
                "unit",
                "recency_months",
            )
        )
    ):
        return row
    kind = row["kind"]
    text = _compact(row["label"])
    if not manual and not any(
        text in _compact(p.get("quote")) for p in row.get("evidence", ())
    ):
        return row
    if kind == "major" and _excluded_occupations(text):
        return row | {"kind": "experience"}
    if kind == "major" and re.fullmatch(
        r"[\u3400-\u9fff]{2,12}管理(?:工作)?经验", text
    ):
        return row | {"kind": "experience", "label": _TAIL.sub("", text)}
    if not _LIST.search(text) and kind not in {"experience", "business_domain"}:
        return row
    if _UNSUPPORTED.search(text) or len(text) > 192:
        return row
    if kind in {"tool", "skill", "method"}:
        return _skills(row, text)
    if row.get("min_proficiency_code"):
        return row
    if kind == "major":
        return _majors(row, text)
    if kind in {"experience", "business_domain"}:
        return _experience(row, text)
    return row
