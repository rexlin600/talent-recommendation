"""Resolve a confirmed residence to city precision without changing source data."""

import re
from weakref import WeakKeyDictionary

from sqlalchemy import inspect

from app.common.util.resume_text_util import resume_lookup_key
from app.services.job.knowledge import JobRegions, work_area_city_code
from app.services.resume.dictionary import _entry_names

# Share region names across a consistent publication/read transaction only.
_REGIONS = WeakKeyDictionary()
_AMBIGUOUS = re.compile(
    r"[、，,;；|]|或|期望|意向|户籍|籍贯|准备|计划|曾住|出差|搬迁|不限"
)
_STREET = ("路", "街", "大街", "大道", "大厦", "广场")
_MUNICIPALITIES = {"110000", "120000", "310000", "500000"}
# Capture one labelled cell only. Bare addresses, place of origin, expected
# cities, and a location on the next line are not evidence of current residence.
_CURRENT = re.compile(
    r"(?:^|[\s|｜;；])(?P<field>现居住地|现居地|现住址|目前居住地|当前居住地)"
    r"(?:[ \t]*[：:][ \t]*|[ \t]+)(?P<value>[\u3400-\u9fff/]{2,24})"
    r"(?=[ \t]*(?:$|[|｜;；]|联系电话|手机(?:号)?|电子邮箱|联系邮箱|出生日期|年龄|性别))"
)


def stated_current_city(connection, text):
    """Only an uncontradicted explicit field in a personal header may fill a gap."""
    entries = []
    for number, line in enumerate((text or "").splitlines(), 1):
        if re.match(
            r"^\s*(?:工作经历|项目经历|教育经历|求职意向|工作经验)\s*[：:]?\s*$", line
        ):
            break
        if not re.search(r"现居住地|现居地|现住址|目前居住地|当前居住地", line):
            continue
        matches = list(_CURRENT.finditer(line))
        if len(matches) != 1 or re.search(
            r"期望|意向|公司|项目|户籍|户口|非本人|紧急联系人|家属|配偶|曾经|原现居",
            line,
        ):
            return None
        match = matches[0]
        label = match["value"]
        regions = _regions(connection)
        # Raw text has not been manually confirmed as an address. Accept an
        # entire, unique city name, not a prefix of an arbitrary phrase.
        if (
            not regions
            or len(codes := regions.aliases.get(resume_lookup_key(label), ())) != 1
        ):
            return None
        code = next(iter(codes))
        if code != _identify(regions, label):
            return None
        entries.append(
            {
                "code": code,
                "label": label,
                "quote": match[0].strip(" \t|｜;；"),
                "line": number,
            }
        )
    return entries[0] if len(entries) == 1 else None


def _other_city(regions, text, code):
    """Allow a district and street address, but no second city or province."""
    while text and (match := regions.prefix.match(text)) and match.end():
        text = text[match.end() :].lstrip("- /")
        if text.startswith(_STREET):
            break
        candidates = regions.aliases[match[0]]
        if all(c != code and c.endswith("00") for c in candidates):
            return True
    return False


def _identify(regions, label):
    """Require a unique city spelling in the residence itself, not just a county."""
    if not label or not regions.prefix or _AMBIGUOUS.search(label):
        return None
    text = resume_lookup_key(label)
    leading = regions.prefix.match(text)
    if leading and len(regions.aliases[leading[0]]) == 1:
        first = next(iter(regions.aliases[leading[0]]))
        suffix = text[leading.end() :].lstrip("- /")
        # A municipality is itself a city. An incomplete county dictionary
        # must not redirect “重庆 江北区” to a district in a different province.
        if (
            first in _MUNICIPALITIES
            and re.fullmatch(r"[^省市区县/ ]{1,10}[区县]", suffix)
            and not _other_city(regions, suffix, first)
        ):
            return first
        # A named province plus a unique complete county-level city is a
        # verifiable path. A county on its own remains insufficient.
        if first.endswith("0000") and suffix.endswith(("市", "县", "区")):
            paths = [
                regions._path(c)
                for c in regions.aliases.get(suffix, ())
                if c.startswith(first[:2]) and not c.endswith("00")
            ]
            if len(paths) == 1 and paths[0][0]["region_code"] == first:
                return work_area_city_code(
                    {
                        "province_code": first,
                        "district_code": paths[0][-1]["region_code"],
                    }
                )
    area = {"location_text": label}
    regions.resolve(area)
    code = work_area_city_code(area)
    city = regions.regions.get(code)
    if not city or (code.endswith("0000") and code not in _MUNICIPALITIES):
        return None
    parents = {""}
    if province := regions.regions.get(city["parent_code"]):
        parents.update(_entry_names(province, "region_name"))
    for prefix in parents:
        if not text.startswith(prefix):
            continue
        tail = text[len(prefix) :].lstrip("- /")
        # Match the longest alias once. Retrying "深圳" after rejecting
        # "深圳市广州市" would misinterpret the trailing 市 as address text.
        match = regions.prefix.match(tail)
        if not match or len(match[0]) < 2 or regions.aliases[match[0]] != {code}:
            continue
        rest = tail[match.end() :].lstrip("- /")
        if not rest.startswith(_STREET) and not _other_city(regions, rest, code):
            return code
    return None


def _regions(connection):
    transaction = connection.get_transaction()
    if transaction is None or transaction not in _REGIONS:
        regions = (
            JobRegions(connection)
            if inspect(connection).has_table("kb_region")
            else None
        )
        transaction = connection.get_transaction()
        if transaction is not None:
            _REGIONS[transaction] = regions
        return regions
    return _REGIONS[transaction]


def residence_code(connection, label):
    if not label:
        return None
    regions = _regions(connection)
    return _identify(regions, label) if regions else None


def normalize_residence(connection, occupation):
    location = occupation.current_location
    updates = {}
    if (
        location
        and not location.code
        and location.source.source_type == "resume_basic"
        and (code := residence_code(connection, location.label))
    ):
        updates["current_location"] = location.model_copy(update={"code": code})
    # Resolve each declared destination in place. Never manufacture residence
    # from a preference, merge different intentions, or drop source provenance.
    options = []
    for intent in occupation.job_intent_options:
        target = intent.location
        if target and not target.code and intent.preference != "excluded":
            label = target.raw or target.name
            if code := residence_code(connection, label):
                intent = intent.model_copy(
                    update={"location": target.model_copy(update={"code": code})}
                )
        options.append(intent)
    if options != occupation.job_intent_options:
        updates["job_intent_options"] = options
    return occupation.model_copy(update=updates) if updates else occupation
