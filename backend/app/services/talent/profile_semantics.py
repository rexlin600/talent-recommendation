"""Evidence and concept validation for the portrait's experience enhancement."""

import re
from typing import Literal

from pydantic import Field, ValidationError

from app.common.constants.talent_constants import CONFIDENCE_ONLY_EXPERIENCE_CATALOGS
from app.common.util.experience_catalog import _CONTEXT_ONLY, _NEGATED, _REQUIREMENTS
from app.common.util.project_industry_context import employer_nature_label
from app.common.util.resume_text_util import resume_lookup_key
from app.schemas.resume.parsing import SEMANTIC_RELATIONS
from app.schemas.resume.profile import ResumeData
from app.schemas.talent_profile_assistance import AssistanceEvidence, AssistanceItem
from app.services.resume.archive_semantics import (
    _MIN_CONFIDENCE,
    _MIN_RELEVANCE,
    resolve_grounded_semantics,
)
from app.services.talent.profile_dimensions import _DIRECT_ACTOR, _NON_USE, _TEAM_USAGE

MAX_TOKENS = 2200
_WORK = "resume_work_experience"
_PROJECT = "resume_project_experience"
_FIELDS = {
    _WORK: (
        "responsibilities",
        "work_content",
        "work_achievements",
        "company_name",
        "position_title",
        "role_name",
        "industry_name",
        "function_name",
    ),
    _PROJECT: (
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
_STRUCTURED = (
    ("industry", "industry_name", "industry_concept_code", "work_industry"),
    ("position", "position_title", "position_concept_code", "stated_role"),
    ("function", "function_name", "function_concept_code", "stated_role"),
)
_SKILL_RELATIONS = {
    "resume_performed": "practiced_skill",
    "resume_assisted": "practiced_skill",
    "resume_self_reported": "self_reported_skill",
    "resume_team_only": "team_environment",
}
_UNCERTAIN = {"non_practical", "alternative_group"}
_NARRATIVE_FIELDS = {
    "responsibilities",
    "work_content",
    "project_content",
    "work_achievements",
    "project_achievements",
    "tech_stack",
}
_CLASSIFICATION_CONTENT = ("responsibilities", "work_content", "project_content")
_CLASSIFICATION_OUTCOMES = ("work_achievements", "project_achievements")
_CLASSIFICATION_NARRATIVE = {*_CLASSIFICATION_CONTENT, *_CLASSIFICATION_OUTCOMES}
_CLASSIFICATION_FIELDS = {
    "industry": {"industry_name", "project_name"},
    "position": {"position_title", "role_name"},
}
_CLASSIFICATION_CONFIDENCE = {
    "work_industry": {
        "industry_name": 0.95,
        **dict.fromkeys(_CLASSIFICATION_CONTENT, 0.88),
    },
    "direct_business": {
        "responsibilities": 0.90,
        "work_content": 0.88,
        "project_content": 0.88,
        **dict.fromkeys(_CLASSIFICATION_OUTCOMES, 0.81),
    },
    "employer_industry": dict.fromkeys(_CLASSIFICATION_CONTENT, 0.84),
    "customer_industry": dict.fromkeys(_CLASSIFICATION_NARRATIVE, 0.78),
    "project_context": {
        "industry_name": 0.94,
        "project_name": 0.85,
        **dict.fromkeys(_CLASSIFICATION_CONTENT, 0.83),
        **dict.fromkeys(_CLASSIFICATION_OUTCOMES, 0.77),
    },
    "stated_role": {
        "position_title": 0.96,
        "role_name": 0.94,
        **dict.fromkeys(_CLASSIFICATION_CONTENT, 0.90),
    },
    "owned_role": {
        "responsibilities": 0.89,
        "work_content": 0.86,
        "project_content": 0.86,
        **dict.fromkeys(_CLASSIFICATION_OUTCOMES, 0.80),
    },
    "assisted_role": {
        **dict.fromkeys(_CLASSIFICATION_CONTENT, 0.78),
        **dict.fromkeys(_CLASSIFICATION_OUTCOMES, 0.75),
    },
}
_CLASSIFICATION_CUES = {
    "work_industry": r"(?:所属|任职)行业|(?:在|从事).{1,35}(?:行业|任职|工作)|\bworked in\b",
    "direct_business": r"负责|从事|主导|承担|经营|分管|\bled\b|\bmanaged\b|\bresponsible for\b",
    "employer_industry": (
        r"(?:雇主|公司|任职机构).{0,16}(?:行业|主营|专营|从事|业务|属于|生产|提供)"
        r"|\bemployer industry\b|\bcompany speciali[sz]es in\b"
    ),
    "customer_industry": r"客户|客群|甲方|对接|服务于|^(?:为|给)|\b(?:clients?|customers?)\b",
    "project_context": r"项目|领域|场景|面向|系统|平台|产品|\b(?:project|platform|system|product)\b",
    "stated_role": (
        r"曾任|现任|兼任|担任|出任|任职为|(?:职位|职称|角色)\s*[:：]|\b(?:served|worked) as\b"
    ),
    "owned_role": r"负责|主导|承担|独立|主持|主管|分管|带领|\bled\b|\bowned\b|\bmanaged\b|\bresponsible for\b",
    "assisted_role": r"协助|配合|参与|支持|协作|\b(?:assisted|supported|contributed to)\b",
}
_INFERRED_CLASSIFICATION_RELATIONS = {"owned_role", "assisted_role"}
_CLASSIFICATION_CLAUSE = re.compile(r"[。！？；;，,\n]")
_CLASSIFICATION_EXCLUDED = re.compile(
    r"尚未|从未|(?:未|没有|不)(?:曾|直接|实际)?(?:任职|担任|负责|参与|协助|承担|主导|从事|服务|面向|使用)"
    r"|^(?:本人|我)?(?:未来|希望|打算|计划|拟)(?:成为|担任|从事|负责|参与|任职|进入)"
    r"|\b(?:did not|never|plan(?:ned)? to|requirements?)\b",
    re.IGNORECASE,
)
_OTHER_ACTOR = re.compile(
    r"^(?:团队|项目组|同事|客户|供应商|公司)(?:主要|直接|独立)?"
    r"(?:负责|主导|承担|主持|使用|协助|参与|配合|支持)"
    r"|^(?:the )?(?:team|colleague|client|vendor|company)\b",
    re.IGNORECASE,
)
_OBSERVATIONS = {
    "business_scope": (
        "业务范围",
        {"responsibilities", "work_content", "project_content"},
    ),
    "responsibility": ("职责", {"responsibilities", "work_content", "project_content"}),
    "outcome": ("成果", {"work_achievements", "project_achievements"}),
}
_STRONG_RULE_SCORE = 0.85
_CLAUSE = re.compile(r"[。！？；;\n]")
_GROUP_STACK = re.compile(r"(?:团队|小组|项目组|同事)(?:共同|统一|的技术栈|使用)")


class _Draft(ResumeData):
    catalog: Literal["industry", "position", "function", "skill"]
    raw_term: str | None = Field(default=None, max_length=192)
    lookup_term: str = Field(min_length=1, max_length=192)
    relation: str = Field(min_length=1, max_length=40)
    evidence_ids: list[str] = Field(min_length=1, max_length=4)
    basis: str = Field(min_length=1, max_length=128)
    relevance: float | None = Field(
        default=None, strict=True, ge=0, le=1, allow_inf_nan=False
    )
    confidence: float | None = Field(
        default=None, strict=True, ge=0, le=1, allow_inf_nan=False
    )
    skill_kind: Literal["SKILL", "TOOL", "METHOD"] | None = None
    usage: (
        Literal[
            "resume_performed",
            "resume_assisted",
            "resume_self_reported",
            "resume_team_only",
            "resume_training",
            "resume_intent",
            "resume_unspecified",
        ]
        | None
    ) = None
    polarity: Literal["positive", "negative", "unclear"] | None = None
    logic_quote: str | None = Field(default=None, max_length=500)


class _DraftEpisode(ResumeData):
    experience_ref: str
    candidates: list[dict] = Field(max_length=18)
    observations: list[dict] = Field(default_factory=list, max_length=3)


class _DraftResponse(ResumeData):
    experiences: list[_DraftEpisode] = Field(max_length=1)


class _DraftObservation(ResumeData):
    category: Literal["business_scope", "responsibility", "outcome"]
    evidence_id: str = Field(max_length=32)
    excerpt: str = Field(min_length=2, max_length=300)


def _row_clips(row, fields, *, safe_text, display_value):
    clips = {}
    originals = row.get("original_evidence", ())
    for field in fields:
        excerpts = [
            (item["quote"], item.get("location"), "original")
            for item in originals
            if item.get("field") == field and isinstance(item.get("quote"), str)
        ]
        excerpts.append((display_value(row, field), None, "structured"))
        for raw, location, origin in excerpts:
            if quote := safe_text(raw):
                clips.setdefault(
                    (field, quote),
                    {
                        "field": field,
                        "quote": quote,
                        "origin": origin,
                        "location": safe_text(location)[:256] if location else None,
                    },
                )
    return list(clips.values())[:14]


def _rule_options(episode, safe_text):
    if episode is None:
        return {}
    return {
        catalog: [
            {
                "conceptCode": item.concept_code,
                "name": safe_text(item.name),
                **(
                    {"confidence": item.confidence}
                    if catalog in CONFIDENCE_ONLY_EXPERIENCE_CATALOGS
                    else {"weight": item.weight}
                ),
                "relation": item.relationship,
                "fields": sorted(
                    {ref.source_field for ref in item.evidence if ref.source_field}
                ),
            }
            for item in getattr(episode, f"{catalog}_candidates")
        ]
        for catalog in ("industry", "position", "function", "skill")
    }


def _review_needed(clips, existing, options):
    narrative = [clip for clip in clips if clip["field"] in _NARRATIVE_FIELDS]
    if not narrative:
        return False
    structured_quotes = {
        _compact(clip["quote"]) for clip in narrative if clip["origin"] == "structured"
    }
    if any(
        clip["origin"] == "original"
        and not any(_compact(clip["quote"]) in text for text in structured_quotes)
        for clip in narrative
    ):
        return True
    covered = {item["catalog"] for item in existing}
    fields = set()
    for catalog, candidates in options.items():
        score = (
            "confidence" if catalog in CONFIDENCE_ONLY_EXPERIENCE_CATALOGS else "weight"
        )
        if len(candidates) == 1 and candidates[0][score] >= _STRONG_RULE_SCORE:
            covered.add(catalog)
            fields.update(candidates[0]["fields"])
    return not (
        {"industry", "position"} <= covered
        and all(clip["field"] in fields for clip in narrative)
    )


def prepare_experience_semantics(frozen, occupation, *, safe_text, display_value):
    """Select evidence gaps after the source and deterministic rules have been read."""
    revisions = {row["resume_id"]: row["revision"] for row in frozen["sources"]}
    primary = frozen["primary_resume_id"]
    knowledge = frozen.get("knowledge", {})
    archived = knowledge.get("archived_semantics", {})
    partial = set(knowledge.get("partial_archive_semantics", ()))
    rule_episodes = {
        f"{item.source.resume_id}/{item.source.source_type}/{item.source.record_id}": item
        for item in occupation.experiences
    }
    source_refs = {}
    episodes = {}
    for table, fields in _FIELDS.items():
        for row in frozen["facts"].get(table, ()):
            resume = row["resume_id"]
            if resume not in revisions or (
                resume != primary and not row.get("supplement_id")
            ):
                continue
            locator = f"{resume}/{table}/{row['id']}"
            rule_episode = rule_episodes.get(locator)
            complete_archive = locator in archived and locator not in partial
            archived_catalogs = {item["catalog"] for item in archived.get(locator, ())}
            missing_catalogs = [
                catalog
                for catalog in sorted(
                    CONFIDENCE_ONLY_EXPERIENCE_CATALOGS - archived_catalogs
                )
                if rule_episode is None
                or not getattr(rule_episode, f"{catalog}_candidates")
            ]
            if complete_archive and not missing_catalogs:
                continue
            clips = _row_clips(
                row, fields, safe_text=safe_text, display_value=display_value
            )
            narrative_fields = (
                _CLASSIFICATION_NARRATIVE if complete_archive else _NARRATIVE_FIELDS
            )
            if any(clip["field"] in narrative_fields for clip in clips):
                if not complete_archive:
                    missing_catalogs = []
            else:
                named_fields = {
                    clip["field"]
                    for clip in clips
                    if not (
                        clip["field"] == "industry_name"
                        and employer_nature_label(clip["quote"])
                    )
                }
                missing_catalogs = [
                    catalog
                    for catalog in missing_catalogs
                    if _CLASSIFICATION_FIELDS[catalog] & named_fields
                ]
                if not missing_catalogs:
                    continue
            existing = []
            for catalog, field, reference, relation in _STRUCTURED:
                label = safe_text(display_value(row, field))
                if label and (code := row.get(reference)):
                    if catalog == "industry" and table == _PROJECT:
                        relation = "project_context"
                    existing.append(
                        {
                            "catalog": catalog,
                            "name": label,
                            "conceptCode": code,
                            "relation": relation,
                        }
                    )
            existing.extend(
                {
                    "catalog": item["catalog"],
                    "name": safe_text(item["name"]),
                    "conceptCode": item["conceptCode"],
                    "relation": item["relation"],
                }
                for item in archived.get(locator, ())
            )
            options = _rule_options(rule_episode, safe_text)
            if not missing_catalogs and not _review_needed(clips, existing, options):
                continue
            ref = f"x{len(episodes) + 1}"
            proof = {f"{ref}.e{i}": clip for i, clip in enumerate(clips, 1)}
            episodes[ref] = {
                "input": {
                    "experienceRef": ref,
                    "sourceRef": source_refs.setdefault(
                        resume, f"s{len(source_refs) + 1}"
                    ),
                    "kind": "work" if table == _WORK else "project",
                    "scope": "current" if resume == primary else "historical",
                    "evidence": [
                        {
                            "id": key,
                            "field": clip["field"],
                            "quote": clip["quote"],
                            "origin": clip["origin"],
                        }
                        for key, clip in proof.items()
                    ],
                    "existing": existing,
                    "ruleCandidates": options,
                    **(
                        {"missingCatalogs": missing_catalogs}
                        if missing_catalogs
                        else {}
                    ),
                },
                "source": {
                    "resumeId": str(resume),
                    "revision": revisions[resume],
                    "sourceType": table,
                    "recordId": str(row["id"]),
                    "supplementId": str(row["supplement_id"])
                    if row.get("supplement_id")
                    else None,
                },
                "reference": locator,
                "proof": proof,
            }
    return episodes


def _compact(text):
    return "".join(text.split()).casefold()


def _classification_clip_supports(clip, relation, terms, *, allow_inference):
    text = _REQUIREMENTS.split(clip["quote"], maxsplit=1)[0]
    narrative = clip["field"] in _CLASSIFICATION_NARRATIVE
    for clause in _CLASSIFICATION_CLAUSE.split(text):
        clause = clause.strip()
        if (
            not clause
            or _NEGATED.search(clause)
            or _CLASSIFICATION_EXCLUDED.search(clause)
            or (narrative and _CONTEXT_ONLY.search(clause))
        ):
            continue
        has_term = any(term in _compact(clause) for term in terms)
        if not narrative:
            if has_term:
                return True
            continue
        if not re.search(_CLASSIFICATION_CUES[relation], clause, re.IGNORECASE):
            continue
        if relation in {"direct_business", "owned_role", "assisted_role"} and (
            _OTHER_ACTOR.search(clause)
        ):
            continue
        if relation in {"work_industry", "direct_business"} and re.search(
            _CLASSIFICATION_CUES["customer_industry"], clause, re.IGNORECASE
        ):
            continue
        if relation == "owned_role" and re.search(
            _CLASSIFICATION_CUES["assisted_role"], clause, re.IGNORECASE
        ):
            continue
        if has_term or allow_inference:
            return True
    return False


def _classification_proof(item, episode, raw_term, lookup):
    weights = _CLASSIFICATION_CONFIDENCE[item.relation]
    cited_ids = set(item.evidence_ids)
    terms = {_compact(term) for term in (raw_term, lookup) if term}
    infer_role = not raw_term and item.relation in _INFERRED_CLASSIFICATION_RELATIONS
    supporting = []
    for key, clip in episode["proof"].items():
        field = clip["field"]
        if field not in weights or (
            field == "industry_name"
            and item.relation == "project_context"
            and episode["input"]["kind"] == "work"
        ):
            continue
        cited = key in cited_ids
        if _classification_clip_supports(
            clip, item.relation, terms, allow_inference=cited and infer_role
        ):
            supporting.append((clip, cited))
    if not any(cited for _, cited in supporting):
        return 0.0, []
    supporting.sort(key=lambda proof: -weights[proof[0]["field"]])
    strongest = supporting[:4]
    if not any(cited for _, cited in strongest):
        strongest[-1] = next(proof for proof in supporting if proof[1])
    return weights[strongest[0][0]["field"]], [clip for clip, _ in strongest]


def _skill_context(evidence, term):
    clauses = [
        (clip["field"], clause)
        for clip in evidence
        for clause in _CLAUSE.split(clip["quote"])
        if _compact(term) in _compact(clause)
    ]
    team_only = any(
        (_TEAM_USAGE.search(clause) or _GROUP_STACK.search(clause))
        and not _DIRECT_ACTOR.search(clause)
        for _, clause in clauses
    )
    personal_context = any(
        field in _NARRATIVE_FIELDS - {"tech_stack"}
        and not _NON_USE.search(clause)
        and (
            not (_TEAM_USAGE.search(clause) or _GROUP_STACK.search(clause))
            or _DIRECT_ACTOR.search(clause)
        )
        for field, clause in clauses
    )
    negative_context = bool(clauses) and all(
        field == "tech_stack" or _NON_USE.search(clause) for field, clause in clauses
    )
    return team_only, personal_context, negative_context


def _verified_candidate(raw, episode, safe_text):
    catalog = raw.get("catalog")
    if isinstance(catalog, str) and catalog in CONFIDENCE_ONLY_EXPERIENCE_CATALOGS:
        raw = {
            key: value
            for key, value in raw.items()
            if key not in {"relevance", "confidence"}
        }
    try:
        item = _Draft.model_validate(raw)
    except ValidationError:
        return None
    missing_catalogs = episode["input"].get("missingCatalogs")
    if missing_catalogs and item.catalog not in missing_catalogs:
        return None
    if item.relation not in SEMANTIC_RELATIONS[item.catalog] or (
        item.relation == "work_industry" and episode["input"]["kind"] == "project"
    ):
        return None
    if any(key not in episode["proof"] for key in item.evidence_ids):
        return None
    evidence = [episode["proof"][key] for key in dict.fromkeys(item.evidence_ids)]
    raw_term = safe_text(item.raw_term) if item.raw_term else None
    lookup, basis = safe_text(item.lookup_term), safe_text(item.basis)
    if (
        not basis
        or not resume_lookup_key(lookup)
        or "****" in lookup
        or lookup != item.lookup_term.strip()
    ):
        return None
    if item.raw_term and (
        raw_term != item.raw_term.strip()
        or "****" in raw_term
        or not any(_compact(raw_term) in _compact(clip["quote"]) for clip in evidence)
    ):
        return None
    if item.catalog == "industry" and employer_nature_label(lookup):
        return None
    if not any(
        clip["field"] in _NARRATIVE_FIELDS
        or _compact(raw_term or lookup) in _compact(clip["quote"])
        for clip in evidence
    ):
        return None
    if item.catalog in CONFIDENCE_ONLY_EXPERIENCE_CATALOGS:
        confidence, evidence = _classification_proof(item, episode, raw_term, lookup)
        if confidence < _MIN_CONFIDENCE:
            return None
        scores = {"confidence": confidence}
    else:
        if item.relevance is None or item.confidence is None:
            return None
        scores = {"relevance": item.relevance, "confidence": item.confidence}
    result = {
        "catalog": item.catalog,
        "rawTerm": raw_term,
        "lookupTerm": lookup,
        "relation": item.relation,
        "basis": basis,
        **scores,
        "qualifiers": [],
        "evidence": [
            {
                "field": clip["field"],
                "snippet": clip["quote"],
                "location": clip["location"],
                "origin": clip["origin"],
            }
            for clip in evidence
        ],
    }
    if item.catalog == "skill":
        if not (item.skill_kind and item.usage and item.polarity):
            return None
        term = raw_term or lookup
        if not any(_compact(term) in _compact(clip["quote"]) for clip in evidence):
            return None
        team_only, personal_context, negative_context = _skill_context(evidence, term)
        result.update(
            skillKind=item.skill_kind,
            usage=item.usage,
            polarity=item.polarity,
            qualifiers=[item.skill_kind],
        )
        if item.logic_quote:
            logic = safe_text(item.logic_quote)
            if not logic or not any(
                _compact(logic) in _compact(clip["quote"]) for clip in evidence
            ):
                return None
            result["logicQuote"] = logic
            if any(separation in logic for separation in ("或", "任选", "二选一")):
                result["status"] = "alternative_group"
        if (
            item.polarity != "positive"
            or _SKILL_RELATIONS.get(item.usage) != item.relation
            or item.relation == "practiced_skill"
            and not personal_context
        ):
            if negative_context or team_only and not personal_context:
                result.setdefault("status", "non_practical")
            else:
                return None
        if item.relation == "team_environment" and (not team_only or personal_context):
            return None
        if result.get("status") in _UNCERTAIN and (
            item.relevance < _MIN_RELEVANCE or item.confidence < _MIN_CONFIDENCE
        ):
            result["status"] = "below_threshold"
    elif any(
        value is not None
        for value in (item.skill_kind, item.usage, item.polarity, item.logic_quote)
    ):
        return None
    return result


def _validated_observation(raw, episode, safe_text):
    try:
        item = _DraftObservation.model_validate(raw)
    except ValidationError:
        return None
    if not (clip := episode["proof"].get(item.evidence_id)):
        return None
    label, fields = _OBSERVATIONS[item.category]
    excerpt = safe_text(item.excerpt)
    if (
        clip["origin"] != "original"
        or clip["field"] not in fields
        or excerpt != item.excerpt.strip()
        or "****" in excerpt
        or excerpt not in clip["quote"]
        or any(
            _compact(excerpt) in _compact(other["quote"])
            for other in episode["proof"].values()
            if other["origin"] == "structured"
        )
    ):
        return None
    return AssistanceItem(
        task="experience",
        category=item.category,
        title=label,
        detail=excerpt,
        evidence=[
            AssistanceEvidence.model_validate(
                episode["source"]
                | {
                    "field": clip["field"],
                    "snippet": excerpt,
                    "location": clip["location"],
                }
            )
        ],
    )


def validate_experience_response(raw, key, episode, *, safe_text):
    draft = _DraftResponse.model_validate_json(raw)
    if not draft.experiences or (item := draft.experiences[0]).experience_ref != key:
        return {}, []
    candidates = [
        result
        for candidate in item.candidates
        if (result := _verified_candidate(candidate, episode, safe_text)) is not None
    ]
    observations = []
    if not episode["input"].get("missingCatalogs"):
        observations = [
            result
            for candidate in item.observations
            if (result := _validated_observation(candidate, episode, safe_text))
            is not None
        ]
    complete = len(candidates) == len(item.candidates) and len(observations) == len(
        item.observations
    )
    return {key: ("completed" if complete else "partial", candidates)}, observations


def resolve_talent_semantics(
    engine, episodes, candidates_by_id, *, model, prompt_version
):
    grounded = {
        episodes[key]["reference"]: candidates
        for key, (_, candidates) in candidates_by_id.items()
        if candidates
    }
    bound, catalog_digest = {}, None
    if grounded:
        with engine.connect() as connection:
            bound, catalog_digest = resolve_grounded_semantics(
                connection,
                grounded,
                confidence_only_catalogs=CONFIDENCE_ONLY_EXPERIENCE_CATALOGS,
            )
    results = {}
    for key, episode in episodes.items():
        status, _ = candidates_by_id.get(key, ("unavailable", []))
        results[episode["reference"]] = {
            "status": status,
            "source": episode["source"],
            **bound.get(episode["reference"], {}),
        }
        existing = {
            (item["catalog"], item["conceptCode"], item["relation"])
            for item in episode["input"]["existing"]
        }
        published = results[episode["reference"]]
        if "accepted" in published:
            published["accepted"] = [
                item
                for item in published["accepted"]
                if (item["catalog"], item["conceptCode"], item["relation"])
                not in existing
            ]
    states = {episode["status"] for episode in results.values()}
    status = (
        "insufficient"
        if not states
        else "unavailable"
        if states == {"unavailable"}
        else "completed"
        if states == {"completed"}
        else "partial"
    )
    return {
        "version": 1,
        "model": model,
        "promptVersion": prompt_version,
        "status": status,
        "catalogDigest": catalog_digest,
        "experiences": results,
    }, grounded


def with_talent_semantics(frozen, result):
    if not result["experiences"]:
        return frozen
    knowledge = dict(frozen["knowledge"])
    accepted, nonpractice = {}, {}
    for ref, episode in result["experiences"].items():
        outcomes = [
            item
            for decision in ("accepted", "unresolved", "diagnostics")
            for item in episode.get(decision, ())
        ]
        if candidates := episode.get("accepted"):
            accepted[ref] = candidates
            for item in candidates:
                lane = item["catalog"]
                if knowledge.get(lane) is frozen["knowledge"].get(lane):
                    knowledge[lane] = dict(knowledge.get(lane, {}))
                code = item["conceptCode"]
                knowledge[lane].setdefault(
                    code,
                    {
                        "label": item["name"],
                        "reference": code,
                        "qualifier": item.get("qualifier"),
                    },
                )
        blockers = {
            resume_lookup_key(name)
            for item in outcomes
            if item["catalog"] == "skill"
            and (
                item["relation"] == "team_environment"
                or item.get("status") in _UNCERTAIN
            )
            for name in (item.get("rawTerm"), item.get("lookupTerm"), item.get("name"))
            if name
        }
        if blockers:
            nonpractice[ref] = sorted(blockers)
    if accepted:
        knowledge["talent_semantics"] = accepted
    if nonpractice:
        knowledge["talent_nonpractice_terms"] = nonpractice
    if accepted or nonpractice:
        return frozen | {"knowledge": knowledge}
    return frozen
