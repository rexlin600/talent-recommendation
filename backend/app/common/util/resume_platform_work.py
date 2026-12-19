"""Recover a platform export's description without rewriting the source transcript."""

import json
import re
from collections import Counter
from dataclasses import dataclass

from app.common.constants.resume_parser_constants import MAX_TEXT

_ARRAY = re.compile(r'"workExperiences"\s*:\s*(?=\[)')
_PERIOD = re.compile(
    r"(\d{4})[./-](0?[1-9]|1[0-2])\s*[-–—~至]\s*"
    r"(?:(\d{4})[./-](0?[1-9]|1[0-2])|至今|现在)"
    r"(?:\s*[(（][^()（）]{1,30}[)）])?"
)
_DESCRIPTION = re.compile(r'"description"\s*:\s*("(?:[^"\\]|\\.)*")')
_HEADER = re.compile(
    r"(?P<name>[\u3400-\u9fff·]{2,24})\n(?:电话|手机(?:号)?)\s*[:：]\s*"
    r"(?P<phone>1[3-9]\d{9})\n\s*(?=\{)"
)


@dataclass(frozen=True)
class WorkDescription:
    value: str
    quote: str
    offset: int
    source_index: int


def _unique_object(pairs):
    obj = dict(pairs)
    if len(obj) != len(pairs):
        raise ValueError("Duplicate key in export")
    return obj


def platform_export(text):
    """Accept only a single complete export with matching header and owner.

    Recruiter/job context and platform recommendations are never candidate fields.
    """
    if (
        not isinstance(text, str)
        or len(text) > MAX_TEXT
        or not (header := _HEADER.match(text))
    ):
        return None
    try:
        data = json.loads(text[header.end() :], object_pairs_hook=_unique_object)
    except (ValueError, RecursionError):
        return None
    if not isinstance(data, dict):
        return None
    user, resume, candidate = (data.get(k) for k in ("user", "resume", "candidate"))
    if (
        not isinstance(user, dict)
        or not isinstance(resume, dict)
        or not isinstance(candidate, dict)
        or type(user.get("id")) not in (str, int)
        or not user.get("id")
        or candidate.get("userId") != user["id"]
        or resume.get("userId", user["id"]) != user["id"]
        or candidate.get("resumeId", resume.get("id")) != resume.get("id")
        or header["name"] != user.get("name")
        or header["phone"] != user.get("phone")
        or not isinstance(resume.get("workExperiences"), list)
        or not 0 < len(resume["workExperiences"]) <= 100
        or len(_ARRAY.findall(text)) != 1
    ):
        return None
    return user, resume


def _key(row, company, title):
    return str(row.get(company) or "").strip(), str(row.get(title) or "").strip()


def _same_period(row, period):
    if not isinstance(period, str) or not (match := _PERIOD.fullmatch(period.strip())):
        return False
    year, month, end_year, end_month = match.groups()
    start = str(row.get("startDate") or row.get("start_date") or "")
    end = str(row.get("endDate") or row.get("end_date") or "")
    ongoing = row.get("isOngoing", row.get("is_ongoing"))
    if start[:7] != f"{year}-{int(month):02d}":
        return False
    if not end_year:
        return not end and ongoing in (True, 1)
    return not ongoing and end[:7] == f"{end_year}-{int(end_month):02d}"


def platform_descriptions(text, rows, *, coverage=None):
    """Return literal JSON scalar proofs for unique, independently anchored work rows."""
    if not text or len(text) > MAX_TEXT:
        return {}
    markers = list(_ARRAY.finditer(text))
    if len(markers) != 1:
        return {}
    offset = markers[0].end()
    try:
        exported, end = json.JSONDecoder(object_pairs_hook=_unique_object).raw_decode(
            text, offset
        )
    except (ValueError, RecursionError):
        return {}
    if _HEADER.match(text) or re.search(r'"(?:resume|user|candidate)"\s*:', text):
        owner = platform_export(text)
        if not owner or exported != owner[1]["workExperiences"]:
            return {}
    else:
        # A headerless transcript may carry a single top-level work array,
        # but must not borrow one from a recruiter, job, or other nested object.
        try:
            document = json.loads(
                text[text.index("{") :], object_pairs_hook=_unique_object
            )
        except (ValueError, RecursionError):
            return {}
        if (
            not isinstance(document, dict)
            or document.get("workExperiences") != exported
        ):
            return {}
    if (
        not isinstance(exported, list)
        or not 0 < len(exported) <= 100
        or not all(isinstance(obj, dict) for obj in exported)
    ):
        return {}
    if coverage is not None:
        coverage.update(version=1, sourceRows=len(exported), mappedRows=len(rows or []))
        coverage["rows"] = [
            {
                "sourceIndex": idx,
                "state": "unmatched" if obj.get("description") else "empty",
                "hintCount": len(obj["workSkillTags"])
                if isinstance(obj.get("workSkillTags"), list)
                else 0,
                "hasSubTitle": bool(obj.get("jobSubTitle")),
            }
            for idx, obj in enumerate(exported)
        ]
    if not rows:
        return {}
    quotes = {}
    for match in _DESCRIPTION.finditer(text, offset, end):
        literal = match[1]
        try:
            value = json.loads(literal)
        except ValueError:
            return {}
        quotes.setdefault(value, []).append((literal, match.start(1)))
    companies = [_key(obj, "orgName", "jobTitle") for obj in exported]
    anchors = [
        _key(row, "companyName", "positionTitle")
        if "companyName" in row
        else _key(row, "company_name", "position_title")
        for row in rows
    ]
    targets, sources = Counter(anchors), Counter(companies)
    results = {}
    for index, (anchor, row) in enumerate(zip(anchors, rows, strict=True)):
        if not all(anchor) or targets[anchor] != 1 or sources[anchor] != 1:
            continue
        source_index = companies.index(anchor)
        obj = exported[source_index]
        value = obj.get("description")
        if (
            not isinstance(value, str)
            or not value.strip()
            or len(value) > 16000
            or re.search(r"[\x00-\x08\x0b\x0c\x0e-\x1f\ud800-\udfff]", value)
            or len(quotes.get(value, ())) != 1
            or not _same_period(row, obj.get("timeLabel"))
        ):
            continue
        quote, pos = quotes[value][0]
        if text.count(quote) == 1:
            results[index] = WorkDescription(value.strip(), quote, pos, source_index)
    return results


def recover_platform_work(profile, evidence, source):
    if not source.extraction_complete or '"workExperiences"' not in source.value:
        return
    rows = [row.model_dump(mode="json") for row in profile.work or ()]
    coverage = {}
    for index, desc in platform_descriptions(
        source.value, rows, coverage=coverage
    ).items():
        row = profile.work[index]
        diagnostic = coverage["rows"][desc.source_index]
        diagnostic.update(
            targetIndex=index,
            offset=desc.offset,
            end=desc.offset + len(desc.quote),
            characters=len(desc.value),
        )
        fields = (row.responsibilities, row.work_content, row.work_achievements)
        if any(fields):
            diagnostic["state"] = "covered" if desc.value in fields else "verify"
            continue
        field = f"work.{index}.responsibilities"
        if any(item.field == field for item in evidence):
            diagnostic["state"] = "verify"
            continue
        row.responsibilities = desc.value
        diagnostic["state"] = "recovered"
        evidence.append(source.evidence(field, desc.quote, desc.offset))
    return coverage or None


def literal_description(quote, value):
    """Only decode a complete JSON string, never an arbitrary escaped substring."""
    if not quote or quote[0] != '"' or quote[-1] != '"':
        return False
    try:
        decoded = json.loads(quote)
    except ValueError:
        return False
    return isinstance(decoded, str) and decoded.strip() == value
