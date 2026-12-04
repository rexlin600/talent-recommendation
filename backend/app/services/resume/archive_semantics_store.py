"""Bind scored archive evidence to the actual persisted experience rows."""

from collections import Counter

from app.common.util.resume_text_util import resume_lookup_key
from app.services.resume.archive_semantics import episode_source_hash

EXPERIENCE_SECTIONS = {
    "work": "resume_work_experience",
    "projects": "resume_project_experience",
}


def _retain_validated_items(old, result):
    if old is None or result["status"] == "completed":
        return result["accepted"], result["unresolved"]
    # A partial parse may omit an unrelated signal. Preserve candidates already
    # validated for this exact source.
    candidates = {
        (item["catalog"], item["conceptCode"], item["relation"]): item
        for item in (*old["candidates"], *result["accepted"])
    }
    unresolved = {
        (item["catalog"], resume_lookup_key(item["lookupTerm"]), item["relation"]): item
        for item in (*old["unresolved"], *result["unresolved"])
    }
    return list(candidates.values()), list(unresolved.values())


def bind_semantic_experiences(facts, previous, inferred):
    """Use source identity and content to reject a draft for a different row."""
    by_row = {
        (item["sourceTable"], item["sourceRowId"]): item
        for item in (previous or {}).get("experiences", ())
    }
    proposals = (inferred or {}).get("episodes", {})
    experiences = []
    for section, table in EXPERIENCE_SECTIONS.items():
        rows = facts.get(table, ())
        hashes = [episode_source_hash(section, row) for row in rows]
        counts = Counter(hashes)
        for index, (row, digest) in enumerate(zip(rows, hashes, strict=True)):
            source_id = str(row["id"])
            old = by_row.get((table, source_id))
            if old and old["sourceHash"] != digest:
                old = None
            result = proposals.get(f"{section}.{index}")
            # A backfill may insert or shift rows after parsing. Bind by hash only
            # when that input occurs exactly once in this collection.
            if not result or result["sourceHash"] != digest:
                matching = [
                    draft
                    for ref, draft in proposals.items()
                    if counts[digest] == 1
                    and ref.partition(".")[0] == section
                    and draft["sourceHash"] == digest
                ]
                result = matching[0] if len(matching) == 1 else None
            if old and result is None:
                experiences.append(old)
                continue
            if result is None:
                continue
            candidates, unresolved = _retain_validated_items(old, result)
            experiences.append(
                {
                    "sourceTable": table,
                    "sourceRowId": source_id,
                    "sourceHash": digest,
                    "status": old["status"]
                    if old and old["status"] == "completed"
                    else result["status"],
                    "candidates": candidates,
                    "unresolved": unresolved,
                    "diagnostics": result.get("diagnostics", []),
                    "model": inferred["model"],
                    "promptVersions": inferred["prompt_versions"],
                    "catalogDigest": inferred["catalog_digest"],
                    "thresholds": inferred["thresholds"],
                }
            )
    return {"version": 1, "experiences": experiences} if experiences else None
