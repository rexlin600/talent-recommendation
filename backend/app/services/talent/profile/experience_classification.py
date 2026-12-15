"""Rank catalog concepts supported by a single work or project experience."""

import re
from collections import Counter, defaultdict
from dataclasses import dataclass

from app.common.constants.talent_constants import (
    CONFIDENCE_ONLY_EXPERIENCE_CATALOGS,
    EXPERIENCE_CLASSIFICATION_MAX_CANDIDATES,
    EXPERIENCE_CLASSIFICATION_MIN_CONFIDENCE,
)
from app.common.util.credential_privacy import mask_credential_identifiers
from app.common.util.experience_catalog import canonical_catalog_entry
from app.common.util.project_industry_context import employer_nature_label
from app.common.util.resume_contact_mask import ResumeContactMask
from app.common.util.resume_text_util import resume_lookup_key, resume_text

_MASK = ResumeContactMask([])
_MAX_EVIDENCE = 4
_DUTY_BASES = {"responsibility", "activity", "achievement"}
_BUSINESS_ACTION = re.compile(
    r"^(?:\d{1,2}[.、)]\s*|[-•●]\s*)?(?:本人|我)?"
    r"(?:曾|主要|直接|独立|长期|全面)*(?:负责|从事|承担|主导|开展|经营|分管)(?:了)?\s*"
)
_BUSINESS_OBJECT = re.compile(
    r"^(?:的)?(?:行业|领域|业务|渠道|产线|工艺|生产|加工|销售|研发|运营|制造)"
)
_WORK_INDUSTRY_CONTEXTS = {"customer_industry", "project_context"}

# Scores are comparable evidence strengths for ranking candidates in this experience.
# A business, employer and customer can belong to three different industries.
_CLAIM_POINTS = {
    ("work_industry", "resume_field"): 94,
    ("project_context", "resume_field"): 88,
    ("direct_business", "resume_statement"): 87,
    ("employer_industry", "resume_statement"): 77,
    ("employer_industry", "company_directory"): 73,
    ("project_context", "resume_statement"): 76,
    ("project_context", "company_directory"): 51,
    ("customer_industry", "resume_statement"): 43,
}
_CATALOG_POINTS = {
    "industry": {
        "title": 71,
        "role": 63,
        "project_title": 72,
        "responsibility": 68,
        "activity": 64,
        "achievement": 56,
        "position_industry": 54,
        "skill_industry": 41,
    },
    "position": {
        "title": 92,
        "role": 82,
        "project_title": 59,
        "responsibility": 67,
        "activity": 61,
        "achievement": 56,
    },
}


@dataclass(frozen=True)
class _Signal:
    points: int
    evidence: dict

    def sort_key(self):
        return (
            -self.points,
            self.evidence["basis"],
            self.evidence.get("relationship", ""),
            self.evidence["snippet"],
            self.evidence.get("viaConceptCode", ""),
            self.evidence.get("rawName", ""),
        )


def _text(value):
    if not value:
        return None
    safe = _MASK.text(str(value).strip())
    return mask_credential_identifiers(safe, mask_bare=False)[:500] if safe else None


def _signal(points, basis, snippet, **provenance):
    snippet = _text(snippet)
    if not points or not snippet:
        return None
    evidence = {"basis": basis, "snippet": snippet}
    evidence.update({key: value for key, value in provenance.items() if value})
    return _Signal(points, evidence)


def _position_reference_points(row, label):
    title = resume_text(row.get("position_title") or "").strip()
    if not title:
        return 84 if row.get("role_name") else 79
    if resume_lookup_key(title) == resume_lookup_key(label):
        return 96
    head, qualifier, _ = title.partition("(")
    if (
        qualifier
        and head.strip()
        and resume_lookup_key(head) != resume_lookup_key(label)
    ):
        return 75
    return 91


def _catalog_points(hit, competing):
    catalog, basis = hit["catalog"], hit["basis"]
    points = _CATALOG_POINTS.get(catalog, {}).get(basis, 0)
    if not points:
        return 0
    if catalog == "position" and basis in {"title", "role"}:
        if hit.get("match") == "context":
            points -= 13
        elif competing > 1:
            points -= 8
    if basis == "position_industry":
        points -= min(18, 3 * max(0, competing - 1))
    if hit.get("relationship") == "customer_industry":
        points = min(points, 39)
    return points


def _competition_key(hit):
    return (
        hit["catalog"],
        hit["basis"],
        hit.get("viaConceptCode")
        or resume_lookup_key(hit.get("rawName") or hit["snippet"]),
    )


def _family(evidence):
    basis = evidence["basis"]
    if basis in {"title", "position_reference", "position_industry"}:
        return "title"
    if basis == "industry_claim":
        return evidence.get("relationship", basis)
    return basis


def _confidence_order(item):
    return -item["confidence"], item["conceptCode"], item.get("relationship") or ""


def _candidate(points_by_code, catalog, *, is_work):
    results = []
    for code, (name, signals) in points_by_code[catalog].items():
        evidence = []
        seen = set()
        families, quotes, corroboration_quotes = set(), set(), set()
        explicit_quotes = {
            resume_lookup_key(signal.evidence["snippet"])
            for signal in signals
            if signal.evidence["basis"] == "industry_claim"
        }
        ordered = sorted(signals, key=_Signal.sort_key)
        best = 0
        for signal in ordered:
            item = signal.evidence
            quote = resume_lookup_key(item["snippet"])
            relation = item.get("relationship")
            via = item.get("viaConceptCode")
            # A bare catalog mention cannot duplicate an explicit relationship.
            key = (quote, relation if relation != "possible_context" else None, via)
            if (
                key in seen
                or (not relation and quote in quotes)
                or (
                    relation == "possible_context"
                    and (quote in explicit_quotes or (quote in quotes and not via))
                )
            ):
                continue
            seen.add(key)
            quotes.add(quote)
            best = best or signal.points
            if signal.points >= 60 and quote not in corroboration_quotes:
                families.add(_family(item))
                corroboration_quotes.add(quote)
            evidence.append(item)
            if len(evidence) >= _MAX_EVIDENCE:
                break
        bonus = 2 * max(0, len(families) - 1)
        confidence = min(99, best + bonus) / 100
        if confidence < EXPERIENCE_CLASSIFICATION_MIN_CONFIDENCE:
            continue
        results.append(
            {
                "conceptCode": code,
                "name": name,
                "confidence": confidence,
                "evidence": evidence,
            }
        )
    results.sort(key=_confidence_order)
    return results if is_work else results[:EXPERIENCE_CLASSIFICATION_MAX_CANDIDATES]


def _scored_classification(candidates, basis):
    """Copy each accepted result and its inputs without deriving another score."""
    results = {
        "industryCandidates": [],
        "positionCandidates": [],
        "functionCandidates": [],
        "skillCandidates": [],
    }
    for candidate in candidates:
        relation = candidate["relation"]
        catalog = candidate["catalog"]
        scores = {"confidence": candidate["confidence"]}
        if catalog not in CONFIDENCE_ONLY_EXPERIENCE_CATALOGS:
            scores.update(
                weight=candidate["relevance"], relevance=candidate["relevance"]
            )
        results[f"{catalog}Candidates"].append(
            {
                "conceptCode": candidate["conceptCode"],
                "name": candidate["name"],
                **scores,
                "relationship": relation,
                **({"inferred": True} if candidate.get("inferred") else {}),
                "evidence": [
                    {
                        "basis": basis,
                        "sourceField": proof["field"],
                        "snippet": proof["snippet"],
                        "location": proof.get("location"),
                        "relationship": relation,
                    }
                    for proof in candidate["evidence"]
                ],
            }
        )
    return results


def _industry_relationship(item):
    if relation := item.get("relationship"):
        return relation
    relations = [
        proof["relationship"] for proof in item["evidence"] if proof.get("relationship")
    ]
    if "work_industry" in relations:
        return "work_industry"
    if any(proof.get("origin") == "company_directory" for proof in item["evidence"]):
        return "employer_industry"
    return next(iter(relations), None)


def _work_industry_priority(item):
    if item.get("inferred"):
        return 3
    relationship = _industry_relationship(item)
    if relationship == "work_industry":
        return 0
    if any(proof.get("origin") == "company_directory" for proof in item["evidence"]):
        return 1
    if relationship in {"employer_industry", "direct_business"}:
        return 2
    return None


def _work_position_priority(item):
    if item.get("inferred"):
        return 3
    if item.get("relationship") == "stated_role" or any(
        ref["basis"] in {"position_reference", "title", "role"}
        for ref in item["evidence"]
    ):
        return 0
    return 2


def _work_candidates(rules, semantics, *, industry):
    priority = _work_industry_priority if industry else _work_position_priority
    candidates = [*rules, *semantics]
    ranked = [
        (stage, item) for item in candidates if (stage := priority(item)) is not None
    ]
    best = min((stage for stage, _ in ranked), default=None)
    selected = [item for stage, item in ranked if stage == best]
    # Customer and project context have their own meaning even when work is unclassified.
    contexts = (
        [
            item
            for item in candidates
            if _industry_relationship(item) in _WORK_INDUSTRY_CONTEXTS
        ]
        if industry
        else []
    )
    if best == 2:
        ordered = sorted(selected + contexts, key=_confidence_order)
    else:
        ordered = sorted(selected, key=_confidence_order) + sorted(
            contexts, key=_confidence_order
        )
    results = {}
    for item in ordered:
        relationship = _industry_relationship(item) if industry else None
        key = item["conceptCode"], relationship
        if relationship and not item.get("relationship"):
            item = item | {"relationship": relationship}
        results.setdefault(key, item)
    return list(results.values())[:EXPERIENCE_CLASSIFICATION_MAX_CANDIDATES]


def _work_skill_candidates(skills, semantics):
    personal = {"practiced_skill", "self_reported_skill"}
    documented = bool(skills) or any(
        item["relationship"] in personal and not item.get("inferred")
        for item in semantics
    )
    candidates = {}
    for skill in skills:
        code = skill["conceptCode"]
        candidates.setdefault(
            (code, "practiced_skill"),
            {
                "conceptCode": code,
                "name": skill["name"],
                "weight": 1.0,
                "relationship": "practiced_skill",
                "evidence": [
                    {
                        "basis": "activity",
                        "snippet": skill["evidence"],
                        "relationship": "practiced_skill",
                    }
                ],
            },
        )
    for item in semantics:
        if not documented or not item.get("inferred"):
            candidates.setdefault((item["conceptCode"], item["relationship"]), item)
    return list(candidates.values())


def _with_semantic_candidates(
    rules, archived, talent, *, complete_archive, is_work, standard_skills
):
    if not is_work and archived is None and talent is None:
        return rules
    current = _scored_classification(talent or (), "talent_semantic")
    legacy = _scored_classification(archived or (), "archive_semantic")
    for lane, candidates in current.items():
        current_signals = bool(candidates)
        identities = {
            (item["conceptCode"], item["relationship"])
            for item in candidates
            if not item.get("inferred")
        }
        for item in legacy[lane]:
            if (item["conceptCode"], item["relationship"]) not in identities:
                candidates.append(item)
        if is_work and lane in {"industryCandidates", "positionCandidates"}:
            current[lane] = _work_candidates(
                rules.get(lane, ()), candidates, industry=lane == "industryCandidates"
            )
            continue
        if is_work and lane == "skillCandidates":
            current[lane] = _work_skill_candidates(standard_skills, candidates)
            continue
        if complete_archive:
            if not candidates:
                candidates.extend(rules.get(lane, ())[:1])
            continue
        known_codes = {item["conceptCode"] for item in candidates}
        for item in rules.get(lane, ()):
            explicit = any(
                proof["basis"] == "position_reference"
                or proof.get("origin") in ("resume_field", "company_directory")
                for proof in item["evidence"]
            )
            if item["conceptCode"] not in known_codes and (
                not current_signals or explicit
            ):
                candidates.append(item)
    if not is_work:
        for catalog in CONFIDENCE_ONLY_EXPERIENCE_CATALOGS:
            current[f"{catalog}Candidates"].sort(key=_confidence_order)
    return current


def _unclassified(name, value, field):
    original = _text(value)
    return {
        "name": original or name,
        "confidence": 0,
        "evidence": (
            [{"basis": "unclassified", "sourceField": field, "snippet": original}]
            if original
            else []
        ),
    }


def _work_business_relationship(hit, label):
    if (
        hit["basis"] not in _DUTY_BASES
        or hit.get("relationship") == "customer_industry"
    ):
        return None
    quote = resume_lookup_key(hit["snippet"])
    term = resume_lookup_key(hit.get("rawName") or label)
    if action := _BUSINESS_ACTION.match(quote):
        subject = quote[action.end() :]
        if subject.startswith(term) and _BUSINESS_OBJECT.match(subject[len(term) :]):
            return "direct_business"
    return None


def experience_classification(
    experience, row, knowledge, *, experience_ref, standard_skills=()
):
    """Use standard concept codes and preserve the reason for each ranked candidate."""
    archived = knowledge.get("archived_semantics", {}).get(experience_ref)
    talent = knowledge.get("talent_semantics", {}).get(experience_ref)
    complete_archive = archived is not None and experience_ref not in knowledge.get(
        "partial_archive_semantics", ()
    )
    is_work = experience.get("kind") == "work"

    points_by_code = defaultdict(dict)

    def add(catalog, entry, signal):
        if entry and signal:
            code, label = entry["reference"], entry["label"]
            if catalog != "industry" or not employer_nature_label(label):
                _, evidence = points_by_code[catalog].setdefault(code, (label, []))
                evidence.append(signal)

    positions = knowledge.get("position", {})
    industries = knowledge.get("industry", {})
    if entry := canonical_catalog_entry(experience.get("positionCode"), positions):
        add(
            "position",
            entry,
            _signal(
                _position_reference_points(row, entry["label"]),
                "position_reference",
                row.get("position_title")
                or row.get("role_name")
                or row.get("position_concept_code"),
            ),
        )

    for claim in experience.get("industries", ()):
        relationship, origin = claim["relationship"], claim["origin"]
        raw = claim.get("rawName")
        if employer_nature_label(raw) or employer_nature_label(claim.get("name")):
            continue
        add(
            "industry",
            canonical_catalog_entry(claim.get("conceptCode"), industries),
            _signal(
                _CLAIM_POINTS.get((relationship, origin), 0),
                "industry_claim",
                claim["evidence"],
                relationship=relationship,
                origin=origin,
                rawName=_text(raw),
            ),
        )

    hits = knowledge.get("experience_classification", {}).get(experience_ref, ())
    active = [
        (hit, entry)
        for hit in hits
        if (
            entry := canonical_catalog_entry(
                hit["conceptCode"], knowledge.get(hit["catalog"], {})
            )
        )
    ]
    competition = {(_competition_key(hit), entry["reference"]) for hit, entry in active}
    totals = Counter(key for key, _ in competition)
    for hit, entry in active:
        catalog = hit["catalog"]
        raw = hit.get("rawName")
        competing = totals[_competition_key(hit)]
        if catalog == "industry" and employer_nature_label(raw):
            continue
        # An ambiguous or indirect clue cannot establish a candidate on its own.
        if (is_work or complete_archive) and (
            competing > 1 or hit["basis"] in {"position_industry", "skill_industry"}
        ):
            continue
        relationship = hit.get("relationship")
        if is_work and catalog == "industry":
            relationship = (
                _work_business_relationship(hit, entry["label"]) or relationship
            )
            if relationship not in {"direct_business", "customer_industry"}:
                continue
        add(
            catalog,
            entry,
            _signal(
                _catalog_points(hit, competing),
                hit["basis"],
                hit["snippet"],
                relationship=relationship
                or ("possible_context" if catalog == "industry" else None),
                rawName=_text(raw),
                match=hit.get("match"),
                viaConceptCode=hit.get("viaConceptCode"),
            ),
        )

    rules = {
        "industryCandidates": _candidate(points_by_code, "industry", is_work=is_work),
        "positionCandidates": _candidate(points_by_code, "position", is_work=is_work),
    }
    results = _with_semantic_candidates(
        rules,
        archived,
        talent,
        complete_archive=complete_archive,
        is_work=is_work,
        standard_skills=standard_skills,
    )
    if is_work:
        industries = results["industryCandidates"]
        if not any(_work_industry_priority(item) is not None for item in industries):
            industry = row.get("industry_name")
            results["industryCandidates"] = industries[
                : EXPERIENCE_CLASSIFICATION_MAX_CANDIDATES - 1
            ] + [
                _unclassified(
                    "待确认行业",
                    None if employer_nature_label(industry) else industry,
                    "industry_name",
                )
            ]
        if not results["positionCandidates"]:
            field = "position_title" if row.get("position_title") else "role_name"
            results["positionCandidates"] = [
                _unclassified("待确认岗位", row.get(field), field)
            ]
    return results
