"""Measure the amount of disclosed information represented on the portrait radar."""

from app.common.util.resume_text_util import resume_lookup_key

_AXES = (
    ("basic", "基本信息"),
    ("intent", "求职意向"),
    ("industry_company", "行业与企业"),
    ("position_function", "岗位与职能"),
    ("experience", "经历与项目"),
    ("credential_language", "证书与语言"),
    ("skill_method", "技能与方法"),
)
_LIMITS = {
    "intent": ((1, 0.5), (3, 0.7)),
    "industry_company": ((1, 0.6), (3, 0.8)),
    "position_function": ((1, 0.6), (3, 0.8)),
    "experience": ((1, 0.3), (2, 0.5), (3, 0.6), (4, 0.7), (5, 0.8)),
    "credential_language": ((3, 0.2), (5, 0.5), (10, 0.7)),
    "skill_method": ((3, 0.3), (5, 0.6), (10, 0.8)),
}
BASIC_TOTAL = 10


def basic_field_count(talent, contact_count):
    """Use the same basic fields as the card and the count of disclosed contact types."""
    return contact_count + sum(
        (
            bool((talent["name"] or "").strip()),
            talent["gender_code"] in (1, 2),
            bool(talent["birth_year"]),
            1 <= (talent["birth_month"] or 0) <= 12,
            bool((talent["highest_degree_name"] or "").strip())
            or talent["highest_education_level"] in range(1, 7),
            bool((talent["graduated_school_name"] or "").strip()),
            bool((talent["current_location"] or "").strip()),
        )
    )


def intent_count(rows):
    """Count distinct disclosed preferences across the primary résumé's intent rows."""
    entries = set()
    for row in rows:
        values = tuple(
            resume_lookup_key(value) or None if isinstance(value, str) else value
            for value in row.values()
        )
        if any(value is not None for value in values):
            entries.add(values)
    return len(entries)


def _named_count(items, *, distinguish_kind):
    concepts, matched_names, raw_names = set(), set(), set()
    for item in items:
        kind = item.get("kind") if distinguish_kind else None
        name = kind, resume_lookup_key(item["label"])
        if not name[1]:
            continue
        if code := item.get("concept_code"):
            concepts.add((kind, code))
            matched_names.add(name)
        else:
            raw_names.add(name)
    return len(concepts) + len(raw_names - matched_names)


def _experience_count(items):
    return len(
        {
            (ref["source_type"], ref["source_resume_id"], ref["source_record_id"])
            for item in items
            for ref in item["evidence"]
        }
    )


def coverage_scores(frozen, dimensions):
    """Return one point per axis, with the number of records behind each score."""
    source_counts = frozen.get("coverage_input_counts", {})
    counts = {
        "basic": source_counts.get("basic", 0),
        "intent": source_counts.get("intent", len(dimensions.get("intent", []))),
        "experience": _experience_count(dimensions.get("experience", [])),
        **{
            key: _named_count(
                dimensions.get(key, []), distinguish_kind=key != "skill_method"
            )
            for key in (
                "industry_company",
                "position_function",
                "credential_language",
                "skill_method",
            )
        },
    }
    scores = []
    for key, label in _AXES:
        count = counts[key]
        if key == "basic":
            scores.append(
                {
                    "key": key,
                    "label": label,
                    "count": count,
                    "total": BASIC_TOTAL,
                    "score": round(count / BASIC_TOTAL, 1),
                }
            )
            continue
        score = (
            next((score for limit, score in _LIMITS[key] if count <= limit), 1.0)
            if count
            else 0.0
        )
        scores.append({"key": key, "label": label, "count": count, "score": score})
    return scores
