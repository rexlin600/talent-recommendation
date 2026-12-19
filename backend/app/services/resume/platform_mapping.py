"""Local mapping for the complete, owner-verified platform JSON export."""

import json
import re

from app.common.util.resume_mapping_util import (
    _birth,
    _education,
    _range,
    _salary_fields,
)
from app.common.util.resume_platform_work import platform_descriptions, platform_export
from app.common.util.resume_profile_util import profile_has_sufficient_evidence
from app.schemas.resume.profile import ResumeProfile

# For exports containing additional sections use the regular mapper, including
# its full section and evidence checks. Platform hints are not skill disclosures.
_OTHER_SECTIONS = (
    "jobExperiences",
    "projectExperiences",
    "professionalSkills",
    "trainingExperiences",
    "studentCadre",
    "languageSkills",
    "certificates",
    "accessoryGroups",
    "videoWorks",
)


def try_platform_mapping(source):
    if not source.extraction_complete or '"workExperiences"' not in source.value:
        return None
    owner = platform_export(source.value)
    if not owner:
        return None
    user, resume = owner
    if any(resume.get(k) for k in _OTHER_SECTIONS) or user.get("email"):
        return None
    try:
        return _map(source, user, resume)
    except (ValueError, TypeError, AttributeError, KeyError):
        # A partial export must never become a successful but empty local parse.
        return None


def _map(source, user, resume):
    text = source.value
    evidence = [
        source.evidence("basic.name", user["name"], 0),
        source.evidence("contacts.0.value", user["phone"]),
    ]
    basic = {"name": user["name"]}
    profile = {
        "basic": basic,
        "contacts": [{"contactType": 1, "value": user["phone"]}],
    }

    def put(section, path, key, value, fields=None, *, span=None):
        if value is None or value == "":
            return
        if not isinstance(value, str):
            raise TypeError("Invalid platform text")
        literal = json.dumps(value, ensure_ascii=False)
        index = text.find(literal, *(span or (0, len(text))))
        if index < 0:
            raise ValueError("Missing verbatim evidence")
        quote = value if literal[1:-1] == value else literal
        for field, mapped in ({key: value} if fields is None else fields).items():
            section[field] = mapped
            evidence.append(source.evidence(f"{path}.{field}", quote, index))

    put(basic, "basic", "currentLocation", user.get("cityName"))
    if birth := user.get("birthYearMonthLabel"):
        put(basic, "basic", None, birth, _birth(birth))
    if (gender := user.get("genderLabel")) in ("男", "女"):
        put(basic, "basic", None, gender, {"genderCode": 1 if gender == "男" else 2})
    if (age := user.get("ageLabel")) and re.fullmatch(r"\d{1,3}岁", age):
        put(basic, "basic", None, age, {"reportedAge": int(age[:-1])})

    # Scope each literal to the matching entry, even if a job or another
    # experience contains the same title or sentence.
    def entries(key, target):
        items = resume.get(key) or []
        if not items:
            return
        if not isinstance(items, list) or len(items) > 100:
            raise ValueError("Invalid platform rows")
        profile[target] = []
        matches = list(re.finditer(rf'"{key}"\s*:\s*\[\s*', text))
        if len(matches) != 1:
            raise ValueError("Missing or ambiguous array")
        pos = matches[0].end()
        decoder = json.JSONDecoder()
        for index, item in enumerate(items):
            actual, stop = decoder.raw_decode(text, pos)
            if not isinstance(item, dict) or actual != item:
                raise ValueError("Ambiguous platform entry")
            row = {}
            profile[target].append(row)
            yield item, row, f"{target}.{index}", (pos, stop)
            pos = stop + len(re.match(r"\s*,?\s*", text[stop:])[0])

    for item, row, path, span in entries("workExperiences", "work"):
        put(row, path, "companyName", item["orgName"], span=span)
        put(row, path, "positionTitle", item["jobTitle"], span=span)
        put(row, path, "industryName", item.get("industryName"), span=span)
        period = item["timeLabel"]
        put(
            row,
            path,
            None,
            period,
            _range(re.split(r"[(（]", period)[0].strip()),
            span=span,
        )

    # Only enter the fast path if all descriptions have recoverable proofs.
    # recover_platform_work installs the decoded responsibilities and the exact
    # JSON literal in the shared finalisation step for every parser.
    work = profile.get("work", [])
    if not work or len(platform_descriptions(text, work)) != len(work):
        return None
    for item, row, path, span in entries("educationExperiences", "education"):
        put(row, path, "schoolName", item["schoolName"], span=span)
        put(row, path, "majorName", item.get("major"), span=span)
        for key in ("educationLabel", "educationFullTimeLabel"):
            if degree := item.get(key):
                put(row, path, None, degree, _education(degree), span=span)
        if period := item.get("educationTimeLabel"):
            put(row, path, None, period, _range(period), span=span)

    for item, row, path, span in entries("purposes", "intents"):
        put(row, path, "expectedTitle", item["jobTypeLabel"], span=span)
        put(row, path, "expectedCity", item.get("location"), span=span)
        if item.get("industryLabel") not in ("不限行业", "不限"):
            put(row, path, "expectedIndustry", item.get("industryLabel"), span=span)
        if salary := item.get("salaryLabel"):
            put(row, path, None, salary, _salary_fields(salary), span=span)
    if summary := resume.get("selfEvaluation"):
        put(profile.setdefault("evaluation", {}), "evaluation", "summary", summary)

    validated = ResumeProfile.model_validate(profile)
    if not profile_has_sufficient_evidence(validated, evidence, text):
        return None
    return validated, evidence, []
