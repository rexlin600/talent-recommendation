"""Rebuild vector inputs from published search documents."""

from app.services.job.search import render as render_job
from app.services.talent.search import render as render_talent


def vector_inputs(domain, doc):
    """Reassemble the model input from the same ES edition during delivery and audit."""
    if domain == "job":
        render = render_job

        units = [doc]
        version = ("job_id", "facts_token", "portrait_token")
    else:
        render = render_talent

        units = doc.get("experiences", ())
        version = ("talent_id", "profile_version")
    for unit in units:
        if unit["input_state"] != "eligible":
            continue
        row = {k: doc[k] for k in ("tenant_id", "generation", *version)}
        if domain == "talent":
            row["scope_type"] = unit["kind"]
        yield dict(
            row,
            scope_id=unit["scope_id"],
            input_hash=unit["input_hash"],
            embedding_text=render(unit),
        )
