"""Compile one workplace requirement from the job's accepted locations."""

CITY_KINDS = frozenset({"current_location", "expected_city"})


def workplace_choice(rows):
    """Keep editable targets intact. Compare either source at the target's precision."""
    first = rows[0]
    targets = {}
    for row in rows:
        for term in row["rule"]["terms"] if row.get("rule") else (row,):
            key = term.get("concept_ref") or term.get("concept_code") or term["label"]
            targets.setdefault(key, term)
    terms = []
    for target in targets.values():
        for kind, facet in (
            ("current_location", "BASIC.LOCATION"),
            ("expected_city", "INTENT.CITY"),
        ):
            terms.append(
                {
                    "kind": kind,
                    "facet_code": facet,
                    "label": target["label"],
                    "concept_code": target.get("concept_code"),
                    "concept_ref": target.get("concept_ref"),
                    "catalog": target.get("catalog"),
                    "term_id": target.get("term_id"),
                }
            )
    label = " 或 ".join(t["label"] for t in targets.values())
    return first | {
        "kind": "current_location",
        "facet_code": "BASIC.LOCATION",
        "label": label if len(label) <= 192 else "期望城市或所在地符合任一工作城市",
        "rule": {"operator": "any", "same_experience": False, "terms": terms},
        "evidence": [p for row in rows for p in row.get("evidence") or ()][:8],
    }
