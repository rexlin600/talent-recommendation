"""Build a single talent document with one nested object per adopted experience."""

import re
from calendar import monthrange
from collections import defaultdict
from datetime import date, timedelta
from itertools import batched

from pydantic_core import to_json

from app.common.util.resume_profile_util import _whole_months
from app.common.util.search_document import (
    BOOL,
    DATE,
    KEY,
    LABEL,
    LONG,
    MONEY,
    NUMBER,
    SOURCE_CONTENT,
    STORED,
    TEXT,
    Redactor,
    nested,
    obj,
    text_key,
)
from app.services.recommendation.occupation_terms import TERM_FIELDS, episode_terms
from app.services.talent.search import passages
from app.services.talent.search.archive import load
from app.services.talent.search.content import passage
from app.services.talent.search.content import render as render

_WORK = "resume_work_experience"
_PROJECT = "resume_project_experience"
MAIN_PROPERTIES = {
    **passages.PROPERTIES,
    "status": obj(
        state=NUMBER,
        profile_state=NUMBER,
        archive_version=LONG,
        job_search_status=NUMBER,
        consent_status=NUMBER,
        do_not_contact=BOOL,
        last_active_at=DATE,
        retention_until=DATE,
    ),
    "basic": obj(
        current_city_code=KEY,
        current_location=LABEL,
        work_start_year=NUMBER,
        work_start_month=NUMBER,
        work_duration_years=MONEY,
        birth_year=NUMBER,
        birth_month=NUMBER,
        birth_day=NUMBER,
        gender_code=NUMBER,
        display_name=LABEL,
    ),
    "portrait": obj(
        summary_text=TEXT,
        summary_method=KEY,
        seniority_level=NUMBER,
        total_work_months=NUMBER,
        total_work_basis=KEY,
        management_months=NUMBER,
        avg_tenure_months=MONEY,
        job_change_count=NUMBER,
        generated_at=DATE,
        assessed_at=DATE,
        next_recheck_on=DATE,
        generator_version=KEY,
        coverage_scores=STORED,
        facets=STORED,
        education_level=NUMBER,
        industry_durations=STORED,
        strengths=STORED,
        risks=STORED,
        pending_review=STORED,
    ),
    "educations": nested(
        id=LONG,
        resume_id=LONG,
        school_name=LABEL,
        school_id=LONG,
        major_name=LABEL,
        major_concept_code=KEY,
        education_level=NUMBER,
        degree_name=LABEL,
        is_ongoing=NUMBER,
        is_full_time=NUMBER,
        is_unified_admission=NUMBER,
    ),
    "credentials": nested(
        name=LABEL,
        certificate_id=LONG,
        validity_status=KEY,
        valid_until=DATE,
        possession_status=KEY,
        source=STORED,
    ),
    "job_intents": nested(
        role=LABEL,
        role_code=KEY,
        role_codes=KEY,
        industry_codes=KEY,
        city=LABEL,
        city_code=KEY,
        industry=LABEL,
        industry_code=KEY,
        salary_min=MONEY,
        salary_max=MONEY,
        currency=KEY,
        period=NUMBER,
        available_on=DATE,
        work_type=NUMBER,
        work_arrangement=TEXT,
        travel_acceptance=BOOL,
        night_shift_acceptance=BOOL,
        rotating_shift_acceptance=BOOL,
        on_site_assignment_acceptance=BOOL,
        max_travel_days_per_month=NUMBER,
        notice_period_days=NUMBER,
        source=STORED,
    ),
    "updated_at": DATE,
    "primary_resume_id": LONG,
    "resume_sources": nested(
        resume_id=LONG, revision=LONG, primary=BOOL, supplement_ids=LONG
    ),
    "self_reported_skills": nested(
        name=LABEL, concept_code=KEY, proficiency_code=NUMBER, source_refs=STORED
    ),
    "experiences": nested(
        **TERM_FIELDS,
        scope_id=KEY,
        kind=KEY,
        parent_scope_id=KEY,
        start_date=DATE,
        end_date=DATE,
        start_precision=NUMBER,
        end_precision=NUMBER,
        ongoing=BOOL,
        months=NUMBER,
        company=LABEL,
        company_code=KEY,
        project_name=LABEL,
        role=LABEL,
        position=LABEL,
        position_code=KEY,
        position_hint_code=KEY,
        department=LABEL,
        work_city=LABEL,
        employer_industries=LABEL,
        employer_industry_codes=KEY,
        employer_industry_hint_code=KEY,
        customer_industries=LABEL,
        customer_industry_codes=KEY,
        business=LABEL,
        business_codes=KEY,
        context=TEXT,
        activities=TEXT,
        outcomes=TEXT,
        practiced_skills=nested(
            name=LABEL,
            concept_code=KEY,
            months=NUMBER,
            level=NUMBER,
            evidence_refs=STORED,
        ),
        environment=LABEL,
        source_refs=STORED,
        input_state=KEY,
        input_hash=KEY,
        source_content=SOURCE_CONTENT,
        semantic_sources=STORED,
        semantic_expansions=STORED,
        matching=STORED,
        events=STORED,
    ),
    "review_refs": STORED,
}


def _scope(source):
    return f"{source['resume_id']}/{source['source_type']}/{source['record_id']}"


def _intent(item):
    fields = MAIN_PROPERTIES["job_intents"]["properties"]
    result = {k: v for k, v in item.items() if k in fields}
    for name in ("role", "industry", "location"):
        group = item.get(name) or {}
        key = "city" if name == "location" else name
        result[key] = group.get("name") or group.get("raw")
        result[key + "_code"] = group.get("code") or group.get("concept_code")
    salary = item.get("salary") or {}
    result.update(
        salary_min=salary.get("min"),
        salary_max=salary.get("max"),
        currency=salary.get("currency"),
        period=salary.get("period"),
    )
    return result


def _private_names(data, experiences):
    yield data.get("name")
    for company in data["companies"].values():
        yield company.get("label")
        yield from (n for n in company.get("aliases") or [] if isinstance(n, str))
    for row in data["archive"].get("resume_education", ()):
        yield row.get("school_name")
    for row in experiences:
        yield row.get("company")
        yield row.get("project")
        yield from row.get("employer_names", ())
    for table in (_WORK, _PROJECT):
        for row in data["archive"].get(table, ()):
            yield row.get("company_name")
            yield row.get("project_name")


def _months(row, as_of):
    start, end = row.get("start_date"), row.get("end_date")
    if (
        not start
        or len(start) < 7
        or 1 in (row.get("start_precision"), row.get("end_precision"))
    ):
        return None
    if row.get("ongoing"):
        end = as_of
    if not end or len(end) < 7:
        return None
    a = date.fromisoformat(start + "-01" if len(start) == 7 else start)
    if len(end) == 7:
        last_day = monthrange(*map(int, end.split("-")))[1]
        end += f"-{last_day:02d}"
    b = date.fromisoformat(end[:10])
    return _whole_months(a, b + timedelta(days=1)) if b >= a else None


def _ref(source, path, *fields):
    result = {
        "path": path,
        "table": source["source_type"],
        "resume_id": int(source["resume_id"]),
        "revision": source["revision"],
        "record_id": int(source["record_id"]),
        "fields": list(fields),
    }
    if source.get("supplement_id"):
        result["supplement_id"] = int(source["supplement_id"])
    return result


def _project_lines(raw):
    """Preserve list boundaries, joining short Chinese word wraps in a paragraph."""
    for paragraph in re.split(r"[；;]|\r?\n[ \t]*\r?\n", raw):
        previous = ""
        for line in paragraph.splitlines():
            line = line.strip()
            if not line:
                continue
            if (
                re.search(r"[\u3400-\u9fff]$", previous)
                and re.fullmatch(r"[\u3400-\u9fff]{1,3}[。！]?", line)
                and line.rstrip("。！") not in {"等", "等等", "无", "暂无", "无要求"}
            ):
                previous += line
                continue
            if previous:
                yield previous
            previous = line
        if previous:
            yield previous


def _clauses(row, episode, archive, scrub):
    # Preserve the polarity and citations of each statement. An identical clause
    # in responsibilities and work_content has two sources, one occurrence.
    refs = {}
    seen = {}
    kind = row["kind"]

    def add(key, text, field):
        value = scrub(text)
        if not value or value in (
            row.get("position"),
            row.get("role"),
        ):
            return
        if row["environment"]:
            parts = {text_key(v) for v in re.split(r"[,，、;；]+", value) if v.strip()}
            if parts and parts.issubset({text_key(v) for v in row["environment"]}):
                environment_ref = next(
                    r for r in row["source_refs"] if r["path"] == "environment"
                )
                if field not in environment_ref["fields"]:
                    environment_ref["fields"].append(field)
                return
        identity = text_key(value)
        if identity not in seen:
            path = f"{key}[{len(row[key])}]"
            row[key].append(value)
            seen[identity] = path
            refs[path] = _ref(episode["source"], path)
        fields = refs[seen[identity]]["fields"]
        if field not in fields:
            fields.append(field)

    for key, field in (
        ("activities", "responsibilities"),
        ("activities", kind + "_content"),
        ("outcomes", kind + "_achievements"),
    ):
        # The published portrait may have normalized or inferred values.
        # Keep those in matching, and take vector material from the adopted row.
        raw = archive.get(field) or ""
        # A pasted list of support channels and shifts is context, not proof
        # of having performed every listed activity.
        lines = (
            _project_lines(raw)
            if field == "project_content"
            else re.split(r"[\r\n；;]+", raw)
        )
        for line in lines:
            line = line.strip()
            if field == "project_content":
                # Extract the disclosed scene and action without sending a
                # preceding customer list as part of a personal activity.
                scenario = re.search(
                    r"(?:^|[，,])\s*([^，,]+等)对象[，,]\s*(.+)$", line
                )
                if scenario:
                    add("context", scenario[1], field)
                    line = scenario[2]
            tags = re.findall(r"[\u4e00-\u9fff]{2}客服", line)
            if tags and re.fullmatch(
                r"(?:全?[白夜]班|倒班制|轮班制|[、,， ])*",
                line.removeprefix("".join(tags)),
            ):
                for tag in tags:
                    add("context", tag, field)
            else:
                add(key, line, field)
    row["source_refs"].extend(refs.values())


def _experience(doc, data, episode, archive, signals, redactor):
    scrub = redactor.scrub
    source = episode["source"]
    rid = int(source["resume_id"])
    if (
        source["source_type"] != {"work": _WORK, "project": _PROJECT}[episode["kind"]]
        or data["sources"].get(rid) != source["revision"]
        or (
            rid != doc["resume_id"]
            and int(source.get("supplement_id") or 0)
            not in archive.get("supplement_ids", ())
        )
    ):
        raise ValueError("经历未能追溯至当前已采纳的来源行")
    row = {
        "scope_id": _scope(source),
        "kind": episode["kind"],
        "context": [],
        "activities": [],
        "outcomes": [],
        "practiced_skills": [],
        "environment": [],
        "source_refs": [],
        "parent_scope_id": _scope(episode["parent_work"])
        if episode.get("parent_work")
        else None,
    }
    for field in (
        "start_date",
        "end_date",
        "start_precision",
        "end_precision",
        "ongoing",
        "company",
        "company_code",
        "position_code",
        "department",
        "work_city",
    ):
        if episode.get(field) is not None:
            row[field] = episode[field]
    as_of = data["metrics"].get("assessed_at")
    if row["kind"] == "work" and rid == data["primary_id"]:
        as_of = data.get("work_confirmed_at") or as_of
    row["months"] = _months(row, as_of)
    row["project_name"] = episode.get("project")
    for name, field in (
        ("position", "position_title"),
        ("role", "role_name"),
    ):
        if label := scrub(archive.get(field)):
            from app.common.util.search_document import position_key

            row[name] = position_key(label) if name == "position" else label
            row["source_refs"].append(_ref(source, name, field))
    if stack := archive.get("tech_stack"):
        row["environment"] = list(
            dict.fromkeys(
                value
                for item in re.split(r"[,，、\n;；]+", stack)
                if (value := scrub(item))
            )
        )
        row["source_refs"].append(_ref(source, "environment", "tech_stack"))
    _clauses(row, episode, archive, scrub)
    for term in episode.get("industries", ()):
        relationship = term["relationship"]
        field = {
            "direct_business": "business",
            "customer_industry": "customer_industries",
            "employer_industry": "employer_industries",
            "work_industry": "employer_industries",
            "project_context": "context",
        }.get(relationship)
        label = scrub(term.get("name") or term.get("raw_name"))
        if not field or not label:
            continue
        values = row.setdefault(field, [])
        if label not in values:
            values.append(label)
        row["source_refs"].append(
            _ref(source, f"{field}[{values.index(label)}]", "industry_name")
            | {"relationship": relationship, "origin": term.get("origin")}
        )
        if (code := term.get("concept_code")) and field != "context":
            codes = row.setdefault(
                field.replace("industries", "industry") + "_codes", []
            )
            if code not in codes:
                codes.append(code)
    levels = {
        item.get("value"): item
        for s in signals
        if s.get("catalog_type") == "skill"
        and s.get("publish_status") == "published"
        and (item := s.get("details_json") or {}).get("relationship")
        == "practiced_skill"
    }
    for skill in episode.get("skills", ()):
        label = scrub(skill.get("name"))
        proof = scrub(skill.get("evidence"))
        if not label or not proof or proof in row["environment"] or proof == stack:
            continue
        level = levels.get(label, {})
        refs = [
            r
            for r in row["source_refs"]
            if any(
                proof in text or text in proof
                for key in ("activities", "outcomes")
                for i, text in enumerate(row[key])
                if r["path"] == f"{key}[{i}]"
            )
        ]
        if not refs:
            # A profile label without a traceable activity or outcome is not
            # evidence of individual practice. Preserve it only for comparison.
            continue
        row["practiced_skills"].append(
            {
                "name": label,
                "concept_code": skill.get("concept_code"),
                "months": level.get("monthsDisclosed"),
                "level": level.get("proficiencyCode"),
                "evidence_refs": refs,
            }
        )
    passage(row).publish(
        row, doc.get("active", False), redactor.source(archive.get("source_content"))
    )
    # Retain only the extra attributes and original wording needed for exact
    # comparisons. Identical strings are addressed within this same scope.
    row["matching"] = _comparison_fields(row, episode)
    return row


def _comparison_fields(row, episode):
    extra = {}
    for key, value in episode.items():
        if key in row and row[key] == value:
            continue
        if key == "project" and row.get("project_name") == value:
            continue
        if (
            key in ("responsibilities", "activity", "achievements", "tech_stack")
            and value
        ):
            for array in ("activities", "outcomes", "environment", "context"):
                if value in row[array]:
                    value = {"field": array, "index": row[array].index(value)}
                    break
        extra[key] = value
    return extra


def restore_episode(row):
    out = {
        key: row[key]
        for key in (
            "kind",
            "start_date",
            "end_date",
            "start_precision",
            "end_precision",
            "ongoing",
            "company",
            "company_code",
            "position",
            "position_code",
            "role",
            "department",
            "work_city",
        )
        if key in row
    }
    if row.get("project_name"):
        out["project"] = row["project_name"]
    out.update(row["matching"])
    for key in ("responsibilities", "activity", "achievements", "tech_stack"):
        if isinstance(ref := out.get(key), dict):
            out[key] = row[ref["field"]][ref["index"]]
    return out


def build(doc, data):
    facts = doc.get("facts") or {}
    occupation = facts.get("occupational_facts") or {}
    episodes = occupation.get("experiences", ())
    redactor = Redactor(_private_names(data, episodes))
    sources, by_scope, signals = defaultdict(set), {}, defaultdict(list)
    archive = data["archive"]
    for table, rows in archive.items():
        for row in rows:
            sources[row["resume_id"]].update(row.get("supplement_ids", ()))
            by_scope[f"{row['resume_id']}/{table}/{row['id']}"] = row
    for signal in data["facts"]:
        signals[signal["scope_key"]].append(signal)
    units = {}
    for episode in episodes:
        if episode.get("historical"):
            continue
        key = _scope(episode["source"])
        if key not in by_scope:
            raise ValueError("画像引用了缺失的任职或项目")
        unit = _experience(doc, data, episode, by_scope[key], signals[key], redactor)
        if key in units and units[key] != unit:
            raise ValueError("同一经历有相互冲突的采纳事实")
        units[key] = unit
    profile = data["metrics"] | {
        "coverage_scores": data["coverage_scores"],
        "education_level": doc.get("education_level"),
        "facets": facts.get("feature_groups", []),
        "industry_durations": occupation.get("industry_durations", []),
        "strengths": [v for v in data["findings"] if v["finding_type"] == 1],
        "risks": [v for v in data["findings"] if v["finding_type"] in (2, 3)],
        "pending_review": [v for v in data["findings"] if v["finding_type"] == 4],
    }

    def select_fields(name, row):
        return {k: row[k] for k in MAIN_PROPERTIES[name]["properties"] if k in row}

    from app.services.talent.search.events import attach_events

    materials = passages.projection(doc, data, redactor)
    attach_events(units, materials)
    return {
        **materials,
        "updated_at": data.get("updated_at"),
        "status": select_fields("status", data["status"]),
        "basic": select_fields("basic", data["basic"])
        | {"display_name": (doc.get("card") or {}).get("display_name")},
        "portrait": profile,
        "primary_resume_id": data["primary_id"],
        "resume_sources": [
            {
                "resume_id": rid,
                "revision": rev,
                "primary": rid == data["primary_id"],
                "supplement_ids": sorted(sources[rid]),
            }
            for rid, rev in sorted(data["sources"].items())
        ],
        "experiences": list(units.values()),
        "self_reported_skills": [
            {
                "name": row["skill_name"],
                "concept_code": row.get("concept_code"),
                "proficiency_code": row.get("proficiency_code"),
                "source_refs": [
                    {
                        "table": "resume_skill",
                        "resume_id": row["resume_id"],
                        "record_id": row["id"],
                        "revision": row["source_revision"],
                    }
                ],
            }
            for row in archive.get("resume_skill", ())
            if row.get("skill_name")
        ],
        "educations": [
            select_fields("educations", row)
            for row in archive.get("resume_education", ())
        ],
        "credentials": [
            select_fields("credentials", row)
            for row in occupation.get("credentials", ())
        ],
        "job_intents": [
            _intent(item) for item in occupation.get("job_intent_options", ())
        ],
        "review_refs": [
            {k: v for k, v in r.items() if k != "redacted_snippet"}
            for r in data["evidence"]
        ],
    }


def material_summary(doc):
    """Root counts are about people. Never expand every nested event to count them."""
    markers = {"material-1"}
    markers.update("section:" + p["section"] for p in doc.get("evidence_passages", ()))
    if doc.get("match_scopes"):
        markers.add("facts")
    for unit in doc.get("experiences", ()):
        if unit.get("kind") == "work":
            if unit.get("employer_industry_codes"):
                markers.add("industry")
            # Match the actual A1/A2 filter. A raw employer name or an
            # episode topic can support retrieval, never a confirmed fact.
            # A position-directory association alone can only break ties.
            elif (
                unit.get("employer_industries")
                or unit.get("employer_industry_hint_code")
                or unit.get("industry_topic_codes")
                or unit.get("industry_keywords")
            ):
                markers.add("industry_hint")
    if doc.get("vector_count", 0) > 0:
        markers.add("vectors")
    doc["coverage_keys"] = sorted(markers)
    # Upper estimate before source filtering, including per-hit envelope space.
    # The revision witness and sync-only metadata are excluded by the reader.
    doc.pop("verification_bytes", None)
    doc["verification_bytes"] = len(to_json(doc, fallback=str)) + 2048


def compact_facts(doc):
    facts = doc.get("facts")
    if not facts:
        return
    facts.pop("feature_groups", None)
    if occupation := facts.get("occupational_facts"):
        occupation.pop("experiences", None)
        occupation.pop("industry_durations", None)


def restore_facts(doc):
    if not doc or "experiences" not in doc or not doc.get("facts"):
        return doc
    facts = doc["facts"]
    occupation = facts.get("occupational_facts")
    if occupation is None:
        return doc
    occupation = dict(
        occupation,
        experiences=[restore_episode(row) for row in doc["experiences"]],
        industry_durations=doc["portrait"]["industry_durations"],
    )
    return doc | {
        "facts": dict(
            facts,
            occupational_facts=occupation,
            feature_groups=doc["portrait"]["facets"],
        )
    }


def project_many(conn, docs, *, publish_facts=True):
    from app.services.recommendation.kb_projection import catalog, work_recall_hints

    def lookup(kind):
        return catalog(conn, kind)

    result = {}
    for batch in batched(docs, 100):
        materials = load(
            conn, {key: docs[key] for key in batch}, publish_facts=publish_facts
        )
        for key in batch:
            payload = build(docs[key], materials[key])
            directions = materials[key].get("directions", {})
            tags = {
                f"{row['resume_id']}/{_WORK}/{row['id']}": row["_tag_keys"]
                for row in materials[key].get("archive", {}).get(_WORK, ())
                if row.get("_tag_keys")
            }
            for unit in payload.get("experiences", ()):
                work_recall_hints(unit, lookup)
                unit.update(
                    episode_terms(
                        unit,
                        lookup,
                        reviewed=directions.get(unit["scope_id"]),
                        tags=tags.get(unit["scope_id"], ()),
                    )
                )
            for intent in payload.get("job_intents", ()):
                source = intent.get("source") or {}
                scope = (
                    f"{source.get('resume_id')}/resume_intent/{source.get('record_id')}"
                )
                for kind, refs in directions.get(scope, {}).items():
                    field = "role_codes" if kind == "position" else "industry_codes"
                    intent[field] = list(
                        dict.fromkeys(ref for ref in refs if ref in lookup(kind).labels)
                    )
            result[key] = payload
    return result


def project(conn, doc):
    key = doc["talent_id"]
    return project_many(conn, {key: doc})[key]
