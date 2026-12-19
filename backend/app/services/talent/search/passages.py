"""Bounded, adopted evidence. This projection does not depend on vector eligibility."""

import re
from collections import defaultdict
from datetime import date
from hashlib import sha256

from app.common.evidence_checks import has_class
from app.common.fact_definitions import definition
from app.common.util.search_document import (
    DATE,
    KEY,
    NUMBER,
    STORED,
    TEXT,
    nested,
    text_key,
)

PROPERTIES = {
    "evidence_passages": nested(
        passage_id=KEY,
        scope_type=KEY,
        scope_key=KEY,
        section=KEY,
        text=TEXT,
        source_ref=KEY,
        source_hash=KEY,
        start=NUMBER,
        end=NUMBER,
        previous=KEY,
        following=KEY,
        revision=NUMBER,
    ),
    "evidence_coverage": STORED,
    "match_scopes": nested(
        scope_type=KEY,
        scope_key=KEY,
        values=nested(
            code=KEY,
            part=KEY,
            value_code=KEY,
            value_num={"type": "double"},
            value_date=DATE,
            unit=KEY,
            evidence_ref=KEY,
            definition_version=NUMBER,
            valid_from=DATE,
            valid_to=DATE,
        ),
    ),
}
# This is an allowlist of adopted *columns*. In particular, never flatten the
# parsed document, the basic profile, a phone/email, filenames or an entire PDF.
FIELDS = {
    "resume_work_experience": (
        "work",
        "responsibilities work_content work_achievements source_content",
    ),
    "resume_project_experience": (
        "project",
        "responsibilities project_content project_achievements tech_stack source_content",
    ),
    "resume_education": (
        "education",
        "major_name degree_name coursework activity_description",
    ),
    "resume_skill": ("skill", "skill_name"),
    "resume_language": ("skill", "language_name ability_name proficiency_text"),
    "resume_self_evaluation": ("summary", "strengths specialties summary"),
    "resume_certificate": (
        "credential",
        "certificate_name credential_scope validity_note",
    ),
    "resume_award": ("credential", "award_name description"),
    "resume_intent": ("intent", "preference_note work_arrangement preference"),
}
MAX_CHARS = 360
MAX_PASSAGES = 400
_SPLIT = re.compile(r"[^。；;\n]+[。；;]*")


def _segments(text):
    # Offsets are in the redacted field, not an approximate concatenation.
    start = 0
    while start < len(text):
        stop = min(start + MAX_CHARS, len(text))
        if stop < len(text):
            endings = [
                i.end() for i in _SPLIT.finditer(text, start, stop) if i.end() < stop
            ]
            if endings:
                stop = endings[-1]
        raw = text[start:stop]
        if part := raw.strip():
            offset = start + len(raw) - len(raw.lstrip())
            yield offset, offset + len(part), part
        start = stop


def _hash(s):
    return sha256(s.encode()).hexdigest()


def _segments_for_row(row, table, stats, redactor, seen, evidence, limit):
    section, columns = FIELDS[table]
    stats["records"] += 1
    if not all(row.get(k) is not None for k in ("resume_id", "id", "source_revision")):
        stats["missing_revision"] += 1
        stats.setdefault("gaps", []).append(
            {
                "reason": "revision",
                "table": table,
                "resume_id": row.get("resume_id"),
                "record_id": row.get("id"),
            }
        )
        return
    scope = f"{row['resume_id']}/{table}/{row['id']}"
    revision = row["source_revision"]
    had_text = visible = covered = False
    for field in columns.split():
        value = row.get(field)
        if not value or not isinstance(value, str):
            continue
        had_text = True
        ref = f"{scope}/{field}"
        safe = redactor.scrub(redactor.source(value))
        source_hash = _hash(f"{ref}\0{revision}\0{safe}")
        previous = None
        for offset, stop, text in _segments(safe):
            visible = True
            key = (scope, text_key(text))
            locator = {
                "source_ref": ref,
                "revision": revision,
                "source_hash": source_hash,
                "start": offset,
                "end": stop,
            }
            if first := seen.get(key):
                # Repeated wording earns no extra points but remains auditable.
                stats.setdefault("also_at", {}).setdefault(first, []).append(locator)
                continue
            if len(evidence) >= limit:
                stats["limited"] += 1
                stats.setdefault("gaps", []).append({"reason": "limit", **locator})
                break
            pid = seen[key] = _hash(source_hash + "\0" + text)[:32]
            part = {
                "passage_id": pid,
                "scope_type": section,
                "scope_key": scope,
                "section": section,
                **locator,
                "previous": previous["passage_id"] if previous else None,
                "following": None,
                "text": text,
            }
            if previous:
                previous["following"] = pid
            previous = part
            evidence.append(part)
            stats["passages"] += 1
            if not covered:
                covered = True
                stats["covered"] += 1
            yield part
    if not visible:
        reason = "redacted" if had_text else "no_text"
        stats[reason] += 1
        stats.setdefault("gaps", []).append(
            {
                "reason": reason,
                "scope_key": scope,
                "revision": revision,
            }
        )


def passages(archive, redactor, *, active=True, limit=None):
    """Reserve one excerpt per work/project record before distributing the remainder."""
    from itertools import zip_longest

    limit = MAX_PASSAGES if limit is None else limit
    evidence, seen, coverage = [], {}, {}
    queues = defaultdict(list)
    order = {}
    for table, (section, _) in FIELDS.items():
        stats = coverage.setdefault(
            section,
            {
                "records": 0,
                "covered": 0,
                "passages": 0,
                "limited": 0,
                "missing_revision": 0,
                "no_text": 0,
                "redacted": 0,
            },
        )
        if not active:
            continue
        for row in archive.get(table, ()):
            order[f"{row.get('resume_id')}/{table}/{row.get('id')}"] = len(order)
            queues[section].append(
                _segments_for_row(row, table, stats, redactor, seen, evidence, limit)
            )
    for pair in zip_longest(queues["work"], queues["project"]):
        for stream in pair:
            if stream is not None:
                next(stream, None)
    for streams in queues.values():
        for stream in streams:
            for _ in stream:
                pass
    # Keep the published order independent of the reservation pass.
    evidence.sort(key=lambda item: order[item["scope_key"]])
    for item in coverage.values():
        item["reason"] = (
            "资料不可推荐"
            if not active
            else "来源修订不完整"
            if item["missing_revision"]
            else "片段达到上限"
            if item["limited"]
            else "无已采纳记录"
            if not item["records"]
            else "部分记录无可检索正文或已脱敏"
            if item["covered"] != item["records"]
            else None
        )
    return evidence, coverage


def current_value(code, version, section, candidate, today):
    spec = definition(code, candidate.get("part"))
    day = today.isoformat()
    return bool(
        spec
        and spec.version == version
        and section in spec.sections
        and (not candidate.get("valid_from") or candidate["valid_from"] <= day)
        and (not candidate.get("valid_to") or candidate["valid_to"] >= day)
    )


def reviewed_scopes(records, excerpts, *, today=None):
    """Fail closed if a signal, its edition, the source or its approval is stale."""
    by_id = {p["passage_id"]: p for p in excerpts}
    groups = defaultdict(list)
    for row in records:
        section, key = row["scope_type"], row["scope_key"]
        value = row["candidate_json"]
        code, version = row["facet_code"], row["definition_version"]
        if not current_value(code, version, section, value, today or date.today()):
            continue
        for ref in row["evidence_refs"]:
            p = by_id.get(ref["passage_id"])
            if (
                p
                and p["source_hash"] == ref["source_hash"]
                and p["scope_key"] == key
                and p["revision"] == ref["revision"]
                and p["section"] == section
            ):
                groups[section, key].append(
                    {
                        "code": code,
                        "definition_version": version,
                        "evidence_ref": p["passage_id"],
                        **{
                            k: value[k]
                            for k in (
                                "part",
                                "value_code",
                                "value_num",
                                "unit",
                                "value_date",
                                "valid_from",
                                "valid_to",
                            )
                            if value.get(k) is not None
                        },
                    }
                )
                break
    return [
        {
            "scope_type": k[0],
            "scope_key": k[1],
            "values": list({tuple(sorted(v.items())): v for v in values}.values()),
        }
        for k, values in groups.items()
    ]


def credential_scopes(doc, evidence):
    """Project an already structured, current license under the generic fact definition.

    A class on its own is not a driving skill. A name or scope needs evidence
    from that same admitted certificate revision. The expiry travels with it.
    """
    if not doc.get("active"):
        return
    by_scope = defaultdict(list)
    for p in evidence:
        if p["section"] == "credential":
            by_scope[p["scope_key"], p["revision"]].append(p)
    spec = definition("CRED.CERTIFICATE", "license_class")
    if not spec:
        return
    occupation = (doc.get("facts") or {}).get("occupational_facts") or {}
    for item in occupation.get("credentials", ()):
        src = item.get("source") or {}
        if (
            item.get("family") != "driver_license"
            or item.get("possession_status") != "reported"
            or item.get("validity_status") != "valid"
            or src.get("source_type") != "resume_certificate"
        ):
            continue
        key = f"{src['resume_id']}/resume_certificate/{src['record_id']}"
        for code in item.get("license_classes", ()):
            for p in by_scope.get((key, src.get("revision")), ()):
                if not has_class(p["text"], code):
                    continue
                value = {"part": spec.part, "value_code": code}
                if start := item.get("valid_from") or item.get("issued_on"):
                    value["valid_from"] = str(start)
                if end := item.get("valid_until"):
                    value["valid_to"] = str(end)
                yield {
                    "scope_type": "credential",
                    "scope_key": key,
                    "facet_code": spec.code,
                    "definition_version": spec.version,
                    "candidate_json": value,
                    "evidence_refs": [p],
                }
                break


def projection(doc, data, redactor):
    evidence, coverage = passages(
        data["archive"], redactor, active=bool(doc.get("active"))
    )
    records = [*data.get("reviews", []), *credential_scopes(doc, evidence)]
    return {
        "evidence_passages": evidence,
        "evidence_coverage": coverage,
        "match_scopes": reviewed_scopes(records, evidence),
    }
