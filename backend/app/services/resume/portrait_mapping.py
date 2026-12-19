"""Match portrait facts and synchronize their review queue under the talent lock."""

import json
from collections import defaultdict
from dataclasses import dataclass
from hashlib import sha256

from sqlalchemy import func, select, update

from app.common.util.project_industry_context import industry_alias_names
from app.common.util.resume_profile_util import redact_resume_text
from app.common.util.resume_text_util import resume_lookup_key
from app.common.util.term_text import is_filler
from app.models.knowledge import (
    CATALOGS,
    RESUME_MAPPING_SUBJECT,
    TALENT_MAPPING_SUBJECT,
    ops_kb_mapping_occurrence,
)
from app.models.resume import baseline_metadata, resume_award
from app.services.knowledge.occupational_terms import same_skill_spelling
from app.services.knowledge.ops_occurrence import sync as sync_operations
from app.services.resume.dictionary import _catalog_entries


def _digest(values):
    return sha256(json.dumps(values, ensure_ascii=False).encode()).hexdigest()


@dataclass(frozen=True)
class PortraitTerm:
    catalog: str
    original: str
    source_type: str
    source_record_id: int
    source_resume_id: int
    context: str = ""
    qualifiers: tuple[str, ...] = ()
    reference: str | None = None
    resume_field: str | None = None

    @property
    def path(self):
        identity = (
            self.source_resume_id,
            self.source_type,
            self.source_record_id,
            self.catalog,
            resume_lookup_key(self.original),
            sorted(set(self.qualifiers)),
        )
        return f"portrait.{self.catalog}.{_digest(identity)}"

    @property
    def source_hash(self):
        return _digest((self.path, self.original, self.context))


def _previous(connection, talent_id, *, lock=False):
    occurrence = ops_kb_mapping_occurrence
    query = select(occurrence).where(
        occurrence.c.subject_type == TALENT_MAPPING_SUBJECT,
        occurrence.c.subject_id == talent_id,
        ~occurrence.c.path.startswith("mention."),
        occurrence.c.is_active.is_(True),
    )
    if lock:
        query = query.with_for_update()
    return {r["path"]: r for r in connection.execute(query).mappings()}


def _shared_resume_fields(connection, candidates):
    """Find the existing archive occurrence of the exact résumé row and field."""
    direct = [term for term in candidates if term.resume_field]
    if not direct:
        return {}
    o = ops_kb_mapping_occurrence.c
    rows = connection.execute(
        select(
            o.id, o.subject_id, o.catalog, o.term_key, o.path, o.qualifiers, o.status
        ).where(
            o.subject_type == RESUME_MAPPING_SUBJECT,
            o.is_active.is_(True),
            o.subject_id.in_({term.source_resume_id for term in direct}),
            o.status.in_(("pending", "manual", "deferred", "ignored")),
        )
    ).mappings()
    # A mapped archive field already carries its reference. If that term later
    # becomes ineligible, its read-only review cannot own the new portrait task.
    occurrences = defaultdict(dict)
    for row in rows:
        occurrences[row["subject_id"], row["catalog"], row["term_key"]][row["path"]] = (
            row
        )
    # Archive paths use actual positions sorted by sort_no and id. Historical
    # adoptions and primary-only intents can be sparse in the frozen input.
    by_table = defaultdict(list)
    for term in direct:
        key = term.source_resume_id, term.catalog, resume_lookup_key(term.original)
        if key in occurrences:
            by_table[term.source_type].append((term, occurrences[key]))
    shared = {}
    for table_name, matches in by_table.items():
        certificate = table_name == "resume_certificate"
        c = resume_award.c if certificate else baseline_metadata.tables[table_name].c
        record_id = (
            func.coalesce(c.source_certificate_id, c.id) if certificate else c.id
        )
        type_filter = (
            (c.kind == (2 if certificate else 1),) if c is resume_award.c else ()
        )
        if "sort_no" not in c:
            for term, by_path in matches:
                row = by_path.get(term.resume_field)
                if row and set(row["qualifiers"]) == set(term.qualifiers):
                    shared[term.path] = row
            continue
        order = connection.execute(
            select(record_id, c.resume_id)
            .where(
                c.resume_id.in_({term.source_resume_id for term, _ in matches}),
                c.is_deleted == 0,
                *type_filter,
            )
            .order_by(c.resume_id, c.sort_no, c.id)
        )
        count = defaultdict(int)
        ordinals = {}
        for record, rid in order:
            ordinals[record] = count[rid]
            count[rid] += 1
        for term, by_path in matches:
            section, field = term.resume_field.split(".", 1)
            ordinal = ordinals.get(term.source_record_id)
            if ordinal is None:
                continue
            row = by_path.get(f"{section}.{ordinal}.{field}")
            if row and set(row["qualifiers"]) == set(term.qualifiers):
                shared[term.path] = row
    return shared


def resolve_portrait_terms(connection, talent_id, candidates, *, shared_origins=None):
    """Batch match by catalog, retaining only unambiguous, enabled, eligible terms."""
    if not candidates:
        return []
    previous = _previous(connection, talent_id)
    archive_fields = _shared_resume_fields(connection, candidates)
    groups = defaultdict(list)
    result = [None] * len(candidates)
    for index, term in enumerate(candidates):
        prior = previous.get(term.path)
        preferred = term.reference
        archive = archive_fields.get(term.path)
        if archive and (
            not prior or not (prior["review_id"] or prior.get("auto_revision"))
        ):
            if shared_origins is not None:
                shared_origins[term.path] = archive["id"]
            if archive["status"] == "ignored":
                continue
        elif (
            prior
            and prior["source_hash"] == term.source_hash
            and (prior["review_id"] or prior.get("auto_revision"))
        ):
            if prior["status"] == "ignored":
                continue
            if prior["status"] == "mapped":
                preferred = prior["reference"]
        groups[term.catalog].append(
            (index, term, str(preferred) if preferred else None)
        )
    for name, group in groups.items():
        spec = CATALOGS[name]
        names = {term.original for _, term, _ in group}
        references = {pref for _, _, pref in group if pref}
        if spec.reference != "id":
            references.update(s for s in names if s.isascii() and len(s) <= 64)
        if name == "industry":
            names |= {raw + "行业" for raw in names}
        entries = _catalog_entries(connection, spec, names=names, references=references)
        exact, aliases = defaultdict(set), defaultdict(set)
        qualifiers = {}
        canonical = {}
        for row in entries:
            ref = str(row[spec.reference])
            canonical[ref] = resume_lookup_key(row[spec.label])
            qualifiers[ref] = (
                resume_lookup_key(row[spec.qualifier] or "") if spec.qualifier else ""
            )
            exact[resume_lookup_key(row[spec.label])].add(ref)
            if spec.reference != "id":
                exact[resume_lookup_key(ref)].add(ref)
            values = row["aliases"] if isinstance(row["aliases"], list) else ()
            for alias in values:
                if isinstance(alias, str):
                    for spelling in (
                        industry_alias_names(alias) if name == "industry" else (alias,)
                    ):
                        aliases[resume_lookup_key(spelling)].add(ref)
        for index, term, preferred in group:
            key = resume_lookup_key(term.original)
            allowed = {resume_lookup_key(q) for q in term.qualifiers}
            # Never let a machine type undo a unique enabled name on refresh.
            if name == "skill" and len(exact[key] | aliases[key]) == 1:
                ref = next(iter(exact[key] | aliases[key]))
                if (
                    (not preferred or preferred == ref)
                    and (canonical[ref] == key or ref in aliases[key])
                    and same_skill_spelling(
                        term.original,
                        canonical[ref],
                        qualifiers[ref].upper(),
                        term.qualifiers,
                    )
                ):
                    result[index] = ref
                    continue
            if preferred in qualifiers and (
                not allowed or qualifiers[preferred] in allowed
            ):
                result[index] = preferred
                continue
            for found in (exact[key], aliases[key]):
                eligible = {
                    ref for ref in found if not allowed or qualifiers[ref] in allowed
                }
                if eligible:
                    if len(eligible) == 1:
                        result[index] = eligible.pop()
                    break
    return result


def sync_portrait_mappings(connection, talent_id, candidates, references, actor):
    """Publish current evidence and retire replaced occurrences in the caller's transaction."""
    table = ops_kb_mapping_occurrence
    previous = _previous(connection, talent_id, lock=True)
    additions = []
    retired = []
    seen = set()
    for term, resolved in zip(candidates, references, strict=True):
        path = term.path
        if path in seen:
            continue
        seen.add(path)
        prior = previous.pop(path, None)
        if prior:
            if (
                prior["source_hash"] == term.source_hash
                and prior["reference"] == resolved
            ):
                continue
            retired.append(prior["id"])
        original = redact_resume_text(term.original)
        if not resolved and is_filler(original):
            continue
        key = resume_lookup_key(original)
        if len(key) > 512:
            key = key[:447] + "…" + _digest(key)
        additions.append(
            {
                "subject_type": TALENT_MAPPING_SUBJECT,
                "subject_id": talent_id,
                "source_resume_id": term.source_resume_id,
                "path": path,
                "source_field": f"{term.source_type}.{term.source_record_id}",
                "source_hash": term.source_hash,
                "catalog": term.catalog,
                "original": original[:192],
                "term_key": key,
                "qualifiers": sorted(set(term.qualifiers)),
                "context": (redact_resume_text(term.context) or "")[:256],
                "status": "mapped" if resolved is not None else "pending",
                "reference": str(resolved) if resolved is not None else None,
            }
        )
    retired.extend(row["id"] for row in previous.values())
    if retired:
        connection.execute(
            update(table).where(table.c.id.in_(retired)).values(is_active=False)
        )
        sync_operations(connection, ids=retired, actor=actor)
    if additions:
        from app.services.knowledge.locators import publish

        publish(connection, additions, actor=actor)
