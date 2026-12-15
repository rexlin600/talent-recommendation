"""Persist only actionable outcomes, keeping the original provenance unchanged."""

from app.services.knowledge.judge import AMBIGUOUS, boundary
from app.services.knowledge.management import digest
from app.services.knowledge.model_review import CUES


def classify(term, a):
    first = a.rows[0]
    if boundary(term, first) == "indirect":
        return "ownership"
    if first.relation == "hard":
        return "hard"
    if term.catalog in ("company", "school", "certificate", "region"):
        return "identity"
    if term.word in AMBIGUOUS or len(a.options) > 1:
        return "ambiguous"
    if any(x in a.verdict.reason for x in ("类别", "分类", "类型", "层次")):
        return "category"
    if not a.options:
        return "new"
    return "duplicate" if first.draft else "synonym"


def suggestion(term, application):
    issue = classify(term, application)
    row = application.rows[0]
    # Same spelling with a different boundary or context must never share a decision.
    candidates = [
        {
            "reference": v["reference"],
            "label": v["label"],
            "qualifier": v.get("qualifier"),
        }
        for v in application.options
        if not row.qualifiers or v.get("qualifier") in row.qualifiers
    ]
    cues = (
        CUES.findall(row.context)[:16]
        if term.word in AMBIGUOUS or row.relation == "semantic"
        else []
    )
    sense = digest(
        [
            term.catalog,
            term.word,
            row.qualifiers,
            boundary(term, row),
            cues,
            issue,
            row.draft,
            candidates,
        ]
    )
    return {
        "issue_type": issue,
        "sense_key": sense,
        "suggestion_json": {
            "candidates": candidates,
            "action": "bind" if candidates else "check",
        },
    }
