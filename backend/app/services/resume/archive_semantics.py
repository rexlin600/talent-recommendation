"""Resolve grounded parse candidates against the enabled résumé catalogs."""

import json
import re
from collections import defaultdict
from collections.abc import Mapping
from hashlib import sha256

from pydantic.alias_generators import to_camel
from sqlalchemy import JSON, String, column, select, table
from sqlalchemy.engine import Connection

from app.common.util.credential_privacy import mask_credential_identifiers
from app.common.util.experience_catalog import canonical_catalog_entry, function_redirect
from app.common.util.project_industry_context import (
    employer_nature_label,
    industry_alias_names,
)
from app.common.util.resume_contact_mask import ResumeContactMask
from app.common.util.resume_text_util import resume_lookup_key
from app.models.knowledge import CATALOGS
from app.schemas.resume.parsing import SEMANTIC_RELATIONS
from app.schemas.resume.profile import ResumeProfile
from app.services.resume.dictionary import _catalog_entries

_MIN_RELEVANCE = 0.65
_MIN_CONFIDENCE = 0.75
_THRESHOLDS = {"relevance": _MIN_RELEVANCE, "confidence": _MIN_CONFIDENCE}
_REF = re.compile(r"(work|projects)\.(0|[1-9][0-9]*)\Z")
_URL = re.compile(r"https?://[^\s，。；]+", re.IGNORECASE)
_ALTERNATIVE = re.compile(r"或|二选一|任选|一种即可")
_MASKED = "****"
_FIELDS = {
    "work": (
        "responsibilities",
        "work_content",
        "work_achievements",
        "company_name",
        "position_title",
        "role_name",
        "industry_name",
        "function_name",
    ),
    "projects": (
        "responsibilities",
        "project_content",
        "project_achievements",
        "tech_stack",
        "project_name",
        "company_name",
        "position_title",
        "role_name",
        "industry_name",
        "function_name",
    ),
}
_SKILL_USAGE = {
    "resume_performed": "practiced_skill",
    "resume_assisted": "practiced_skill",
    "resume_team_only": "team_environment",
    "resume_self_reported": "self_reported_skill",
}
_SKILL_TYPES = {"SKILL", "TOOL", "METHOD"}
_REDIRECT_CATALOGS = {"function"}


def _digest(value) -> str:
    return sha256(
        json.dumps(
            value, ensure_ascii=False, sort_keys=True, separators=(",", ":")
        ).encode()
    ).hexdigest()


def _field(row, field: str) -> str:
    if isinstance(row, Mapping):
        value = row.get(field, row.get(to_camel(field)))
    else:
        value = getattr(row, field, None)
    return value if isinstance(value, str) else ""


def _compact(value: str) -> str:
    return "".join(value.split())


def episode_source_hash(section: str, row) -> str:
    """Fingerprint the vocational text independently of DB ordinal and catalog changes."""
    return _digest(
        [section, *[_compact(_field(row, field)) for field in _FIELDS[section]]]
    )


def _redact(value: str, mask: ResumeContactMask, name: str | None) -> str:
    safe = mask_credential_identifiers(mask.text(value) or "")
    if name and len(name.strip()) >= 2:
        safe = safe.replace(name.strip(), _MASKED)
    return _URL.sub(_MASKED, safe)


def _source_clips(candidate, row, section, mask, name):
    ref = candidate.experience_ref
    result = []
    for proof in candidate.evidence:
        prefix, _, field = proof.field.rpartition(".")
        if prefix != ref or not proof.quote:
            continue
        key = next(
            (key for key in _FIELDS[section] if field in (key, to_camel(key))), None
        )
        if key is None:
            continue
        value, quote = _field(row, key).strip(), proof.quote.strip()
        safe_value, safe_quote = _redact(value, mask, name), _redact(quote, mask, name)
        text, quote_text = _compact(safe_value), _compact(safe_quote)
        if not text or not quote_text:
            continue
        if quote_text not in text:
            if text not in quote_text:
                continue
            safe_quote = safe_value
        snippet = safe_quote
        if len(snippet) > 500 or not snippet.replace(_MASKED, "").strip():
            continue
        location = _redact(proof.location, mask, name)[:160] if proof.location else None
        clip = {"field": key, "snippet": snippet, "location": location}
        if clip not in result:
            result.append(clip)
    return result


def _bare_term(term, mask, name):
    value = (term or "").strip()
    if not value or _MASKED in value or _redact(value, mask, name) != value:
        return None
    return value


def _valid_score(value):
    return type(value) in (float, int) and 0 <= value <= 1


def _candidate_item(candidate, row, section, mask, name):
    catalog, relation = candidate.catalog, candidate.relation
    if relation not in SEMANTIC_RELATIONS.get(catalog, ()) or (
        section == "projects" and relation == "work_industry"
    ):
        return None
    evidence = _source_clips(candidate, row, section, mask, name)
    lookup = _bare_term(candidate.lookup_term, mask, name)
    raw = _bare_term(candidate.raw_term, mask, name)
    if not evidence or not lookup or not resume_lookup_key(lookup):
        return None
    if candidate.raw_term and (
        not raw
        or not any(_compact(raw) in _compact(clip["snippet"]) for clip in evidence)
    ):
        return None
    if catalog == "industry" and employer_nature_label(lookup):
        return None
    if not all(
        _valid_score(value) for value in (candidate.relevance, candidate.confidence)
    ):
        return None
    qualifier = candidate.skill_kind if catalog == "skill" else None
    item = {
        "catalog": catalog,
        "rawTerm": raw,
        "lookupTerm": lookup,
        "relation": relation,
        "basis": _redact(candidate.basis, mask, name),
        "evidence": evidence,
        "qualifiers": [qualifier] if qualifier in _SKILL_TYPES else [],
        "relevance": candidate.relevance,
        "confidence": candidate.confidence,
    }
    if qualifier:
        item["skillKind"] = qualifier
    if candidate.qualifiers:
        item["sourceQualifiers"] = list(
            dict.fromkeys(
                safe
                for value in candidate.qualifiers
                if (safe := _bare_term(value, mask, name))
            )
        )
    if candidate.usage:
        item["usage"] = candidate.usage
    if candidate.polarity:
        item["polarity"] = candidate.polarity
    if candidate.logic_quote:
        item["logicQuote"] = _redact(candidate.logic_quote, mask, name)
    if qualifier and qualifier not in _SKILL_TYPES:
        item["status"] = "unsupported_skill_kind"
    elif candidate.logic_quote and _ALTERNATIVE.search(candidate.logic_quote):
        item["status"] = "alternative_group"
    elif candidate.polarity not in (None, "positive") or (
        catalog == "skill"
        and (
            candidate.polarity != "positive"
            or _SKILL_USAGE.get(candidate.usage) != relation
        )
    ):
        item["status"] = "non_practical"
    return item


def grounded_parse_candidates(profile: ResumeProfile, candidates):
    """Keep only candidates tied to source text from their actual parsed row."""
    mask = ResumeContactMask(profile.contacts)
    name = profile.basic.name
    grounded = defaultdict(list)
    for candidate in candidates or ():
        matched = _REF.fullmatch(candidate.experience_ref)
        if not matched:
            continue
        section, index_text = matched.groups()
        index = int(index_text)
        rows = getattr(profile, section)
        if index >= len(rows):
            continue
        row = rows[index]
        if item := _candidate_item(candidate, row, section, mask, name):
            grounded[candidate.experience_ref].append(item)
    return grounded


def _eligible_entries(connection, catalog, *, names=(), references=()):
    spec = CATALOGS[catalog]

    def load(*, names=(), references=()):
        rows = _catalog_entries(connection, spec, names=names, references=references)
        entries = {str(row[spec.reference]): dict(row) for row in rows}
        if entries and catalog in _REDIRECT_CATALOGS:
            kb = table(
                spec.name,
                column(spec.reference, String),
                column("relation_rules", JSON),
            )
            for row in connection.execute(
                select(kb).where(kb.c[spec.reference].in_(sorted(entries)))
            ).mappings():
                entries[str(row[spec.reference])]["canonical_ref"] = function_redirect(row["relation_rules"])
        return entries

    entries = load(names=names, references=references)
    for _ in range(8):
        redirects = {
            str(code) for row in entries.values() if (code := row.get("canonical_ref"))
        } - entries.keys()
        if not redirects or not (more := load(references=redirects)):
            break
        entries.update(more)
    return entries


def _catalog_labels(row, spec, catalog):
    yield resume_lookup_key(row[spec.label])
    aliases = row.get("aliases")
    if isinstance(aliases, list):
        for alias in aliases:
            if isinstance(alias, str):
                spellings = (
                    industry_alias_names(alias) if catalog == "industry" else (alias,)
                )
                yield from map(resume_lookup_key, spellings)


def _catalog_terms(item):
    terms = {item["lookupTerm"]}
    if item.get("rawTerm"):
        terms.add(item["rawTerm"])
    if item["catalog"] == "industry":
        for term in tuple(terms):
            alternative = (
                term.removesuffix("行业") if term.endswith("行业") else term + "行业"
            )
            if alternative:
                terms.add(alternative)
    return terms


def _catalog_candidate(row, catalog, qualifiers):
    spec = CATALOGS[catalog]
    qualifier = row.get(spec.qualifier) if spec.qualifier else None
    if (catalog == "skill" and qualifier not in _SKILL_TYPES) or (
        qualifiers and qualifier not in qualifiers
    ):
        return None
    return {
        "conceptCode": row[spec.reference],
        "name": row[spec.label],
        "qualifier": qualifier,
    }


def _matching_entries(item, entries):
    catalog = item["catalog"]
    spec = CATALOGS[catalog]
    terms = {resume_lookup_key(term) for term in _catalog_terms(item)}
    matches = {}
    for code, row in entries.items():
        if terms.intersection(_catalog_labels(row, spec, catalog)):
            canonical = canonical_catalog_entry(code, entries)
            if canonical and (
                match := _catalog_candidate(canonical, catalog, item["qualifiers"])
            ):
                matches[match["conceptCode"]] = match
    return matches


def _score_status(item, thresholds, *, confidence_only=False):
    floors = {"confidence": _MIN_CONFIDENCE} if confidence_only else _THRESHOLDS
    if not all(_valid_score(item.get(key)) for key in floors):
        return "not_scored"
    if any(item[key] < thresholds.get(key, floor) for key, floor in floors.items()):
        return "below_threshold"
    return "scored"


def bind_reviewed_candidate(connection: Connection, item, reference, thresholds):
    """Apply a human concept binding to already captured evidence and scores."""
    if item.get("relation") not in SEMANTIC_RELATIONS.get(
        item.get("catalog"), ()
    ) or not item.get("evidence"):
        return "insufficient_evidence", None
    score = _score_status(item, thresholds)
    if score != "scored":
        return score, None
    catalog = item["catalog"]
    entries = _eligible_entries(connection, catalog, references=(reference,))
    row = canonical_catalog_entry(reference, entries)
    if not row or not (
        candidate := _catalog_candidate(row, catalog, item.get("qualifiers") or ())
    ):
        return "no_match", None
    result = {key: value for key, value in item.items() if key != "status"}
    return "scored", result | candidate


def _score_order(item):
    return item["confidence"], item.get("relevance", 0)


def _append_candidate(accepted, item):
    key = item["catalog"], item["conceptCode"], item["relation"]
    if previous := accepted.get(key):
        if bool(previous.get("inferred")) != bool(item.get("inferred")):
            if not item.get("inferred"):
                accepted[key] = item
            return
        best = max((previous, item), key=_score_order)
        evidence = {
            (clip["field"], clip["snippet"], clip["location"]): clip
            for clip in (*best["evidence"], *previous["evidence"], *item["evidence"])
        }
        item = best | {"evidence": list(evidence.values())[:4]}
    accepted[key] = item


def resolve_grounded_semantics(
    connection: Connection, grounded, *, confidence_only_catalogs=()
):
    """Bind proven hints to unique enabled concepts and retain ineligible diagnostics."""

    def score_status(item):
        return _score_status(
            item,
            _THRESHOLDS,
            confidence_only=item["catalog"] in confidence_only_catalogs,
        )

    names = defaultdict(set)
    for items in grounded.values():
        for item in items:
            if not item.get("status") and score_status(item) == "scored":
                names[item["catalog"]].update(_catalog_terms(item))
    catalogs = {
        catalog: _eligible_entries(connection, catalog, names=terms)
        for catalog, terms in names.items()
    }
    episodes = {}
    for ref, items in grounded.items():
        accepted, unresolved = {}, {}
        diagnostics = []
        for item in items:
            status = item.get("status") or score_status(item)
            if status != "scored":
                diagnostics.append(item | {"status": status})
                continue
            matches = _matching_entries(item, catalogs.get(item["catalog"], {}))
            if len(matches) == 1:
                _append_candidate(accepted, item | next(iter(matches.values())))
                continue
            key = (
                item["catalog"],
                resume_lookup_key(item["lookupTerm"]),
                item["relation"],
            )
            status = "ambiguous_mapping" if matches else "no_match"
            if key not in unresolved or _score_order(item) > _score_order(
                unresolved[key]
            ):
                unresolved[key] = item | {"status": status}
        episodes[ref] = {
            "accepted": list(accepted.values()),
            "unresolved": list(unresolved.values()),
            "diagnostics": diagnostics,
        }
    return episodes, _digest(catalogs)


def resolve_archive_semantics(
    connection: Connection,
    profile: ResumeProfile,
    grounded,
    *,
    model: str | None,
    prompt_versions: dict | None,
    incomplete: bool = False,
):
    """Link historical parse proposals without calling a model."""
    if not grounded:
        return None
    episodes, catalog_digest = resolve_grounded_semantics(connection, grounded)
    for ref, episode in episodes.items():
        section, index = ref.split(".")
        episode.update(
            sourceHash=episode_source_hash(
                section, getattr(profile, section)[int(index)]
            ),
            status="partial" if incomplete else "completed",
        )
    return {
        "model": model,
        "prompt_versions": prompt_versions or {},
        "catalog_digest": catalog_digest,
        "thresholds": _THRESHOLDS,
        "episodes": episodes,
    }
