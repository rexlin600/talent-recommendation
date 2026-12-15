"""Non-truncated inverted postings for the *necessary* conditions of relevance.

An intersection is permission to verify, never proof. Keep a separate posting
family for each path in occupation_relevance, including the path via comparison
results. Relax same-episode, proof and negative checks here, never tighten them.
Changing the projected vocabulary requires a new OCCUPATIONAL_INDEX_VERSION.
"""

import re
from hashlib import sha256

from app.common.util.resume_text_util import resume_lookup_key
from app.services.knowledge.work_activities import work_activity_terms
from app.services.recommendation.occupational_focus import (
    duty_targets,
    occupational_focus,
)
from app.services.recommendation.relevance import (
    _EXPERIENCE_TABLES,
    _LEVEL,
    _PRACTICE_PREFIX,
    _SPLIT_TITLE,
    _industry_labels,
    _own_clauses,
    _personal_activities,
    industry_name_key,
    job_title_terms,
    occupation_target,
    position_neighbors,
    practice_aliases,
    practice_task,
    related_title_terms,
    requirement_signal,
)
from app.services.talent.profile.practice_labels import responsibility_practices

OCCUPATIONAL_INDEX_VERSION = 3
# SQL also stores these keys in BINARY(32). Keep the same wire format while
# allowing ES to retrieve source-grounded phrases as an independent lexical lane.
PRACTICE_PREFIX = b"practice-v2:".hex()
_DIMENSIONS = ("position", "industry", "work_content")
_TYPES = {
    "position": ("role", "function"),
    "industry": ("industry", "business_domain"),
}
_PREFIX = re.compile(_PRACTICE_PREFIX)
Tokens = dict[str, set[str]]


def _token(family, value):
    token = sha256(f"{family}\0{value}".encode()).hexdigest()
    if token.startswith(PRACTICE_PREFIX):
        return "00" + token[2:]
    return token


def _practice_token(family, value):
    return PRACTICE_PREFIX + _token(family, value)[len(PRACTICE_PREFIX) :]


def _titles(tokens, label, *, query=False):
    terms = related_title_terms(label)
    tokens.update(_token("title", word) for word in terms)
    if not terms:
        return
    primary = terms[0]
    tokens.add(_token("base", primary.removesuffix("岗位").removesuffix("岗")))
    # Exact comparison accepts either primary title ending with the other.
    # Indexing both sides under a common suffix would match every *经理.
    exact, suffix = ("ends", "full") if query else ("full", "ends")
    tokens.add(_token(exact, primary))
    tokens.update(_token(suffix, primary[i:]) for i in range(1, len(primary) - 1))


def _practices(tokens, episode):
    for clause in _own_clauses(episode):
        tokens.update(_token("duty", label) for label in _personal_activities(clause))
        roles, aliases = practice_aliases(clause)
        tokens.update(_practice_token("role", role) for role in roles)
        tokens.update(_practice_token("duty", alias) for alias in aliases)
        # A method verified via its source snippet has a different vocabulary.
        tokens.update(_token("method", label) for label in work_activity_terms(clause))
        for label, _ in responsibility_practices(clause):
            tokens.add(_token("practice", resume_lookup_key(label)[:2]))
        # _stated_activity accepts a literal role either at the start of this
        # task or after *any* matching prefix (including shorter alternatives).
        if task := practice_task(clause):
            tokens.add(_token("task", task[:2]))
            for end in range(1, min(10, len(task) - 1) + 1):
                if _PREFIX.fullmatch(task, 0, end):
                    tokens.add(_token("task", task[end : end + 2]))


def _literal_titles(tokens, label):
    # literal_position_covers also checks each title part independently.
    raw = resume_lookup_key(label)
    tokens.add(_token("literal", raw))
    for part in _SPLIT_TITLE.split(raw):
        part = part.strip()
        tokens.add(_token("literal", part))
        tokens.add(_token("literal", part.removesuffix("岗位").removesuffix("岗")))
        tokens.add(_token("literal", _LEVEL.sub("", part)))
        tokens.update(_token("literal", term) for term in job_title_terms(part))
        if len(part) >= 3:
            tokens.add(_token("literal-tail", part[-3:]))


def _industry_evidence(tokens, name, code):
    from app.services.recommendation.job_fit import norm

    if code:
        tokens.add(_token("concept", code))
    if name:
        tokens.add(_token("literal", norm(name)))
        tokens.add(_token("literal", norm(name).removesuffix("行业")))
        tokens.add(_token("sector", industry_name_key(name)))


def posting_tokens(portrait) -> Tokens:
    """Build one set per dimension from the same published facts as verification."""
    from app.services.recommendation.job_fit import field, norm

    out = {key: set() for key in _DIMENSIONS}
    positions, industries = out["position"], out["industry"]
    occupation = portrait.occupational_facts
    for episode in occupation.experiences:
        if episode.historical or episode.source.source_type not in _EXPERIENCE_TABLES:
            continue
        for name in (episode.position, episode.role, episode.function_name):
            if name:
                _titles(positions, name)
                _literal_titles(positions, name)
                positions.add(_token("literal", norm(name)))
        for code in (episode.position_code, episode.function_code):
            if code:
                positions.add(_token("concept", code))
        for claim in (*episode.position_candidates, *episode.function_candidates):
            if (
                claim.relationship in {"owned_role", "stated_role"}
                and claim.concept_code
            ):
                positions.add(_token("concept", claim.concept_code))
                positions.update(
                    _token("title", term) for term in job_title_terms(claim.name)
                )
        if episode.responsibilities or episode.activity:
            # Free-text function conditions can be verified via regexes even
            # without a named title. Only query this bound for such conditions.
            positions.add(_token("has", "function-statement"))
        for claim in episode.industries:
            if claim.relationship in {
                "work_industry",
                "employer_industry",
                "direct_business",
            }:
                for name in (claim.name, claim.raw_name):
                    industries.update(
                        _token("industry", word) for word in _industry_labels(name)
                    )
                    _industry_evidence(industries, name, claim.concept_code)
        for claim in episode.industry_candidates:
            if claim.concept_code:
                industries.add(_token("concept", claim.concept_code))
        _practices(out["work_content"], episode)

    for duration in occupation.industry_durations:
        _industry_evidence(industries, duration.name, duration.concept_code)
    # A published criterion can cite a feature even when the episode itself
    # has a different display title or no classified occupation or industry.
    for group in portrait.feature_groups:
        for item in group.items:
            if item.historical:
                continue
            if item.basis == "role_record":
                tokens = positions
                positions.add(_token("literal", norm(field(item, "rawRole"))))
            elif item.basis in {
                "resume_industry",
                "company_directory",
                "project_context",
            }:
                tokens = industries
                for name in (item.label, field(item, "rawIndustry")):
                    _industry_evidence(industries, name, None)
            else:
                continue
            tokens.update(_token("concept", ref.reference) for ref in item.catalog_refs)
    return out


def _condition(out, criterion, dimension):
    """Cover job_fit's additional proofs. Unknown rule families must fail open."""
    from app.services.recommendation.job_fit import _DRIVING_NEED, norm

    if criterion.options:
        return all(_condition(out, item, dimension) for item in criterion.options)
    # A compound description can become unresolved while keeping its inferred
    # duties. _ranked_occupation checks those duties before checking the kind.
    for topic in criterion.inferred_duties:
        out["work_content"].add(_token("duty", topic))
        out["work_content"].add(_practice_token("duty", topic))
    if criterion.kind == "unresolved":
        return True
    subject = norm(criterion.subject)
    if (
        criterion.kind not in _TYPES[dimension]
        or criterion.required
        and _DRIVING_NEED.search(subject)
        or not subject
    ):
        return False
    tokens = out[dimension]
    if criterion.ref:
        tokens.add(_token("concept", criterion.ref))
        tokens.update(_token("concept", code) for code, _, _ in criterion.expansions)
    # The literal, duration, scoped and ranked paths remove different suffixes.
    stems = {subject}
    for suffix in (
        "项目经验",
        "项目场景",
        "工作经验",
        "任职经验",
        "业务经验",
        "领域经验",
        "经验",
        "经历",
    ):
        stems.update(value.removesuffix(suffix) for value in tuple(stems))
    if dimension == "industry":
        for stem in stems:
            _industry_evidence(tokens, stem, None)
    else:
        if criterion.kind == "function" and not criterion.inferred_duties:
            tokens.add(_token("has", "function-statement"))
        if pair := re.fullmatch(r"(.{2,18})行业(.{1,16})", subject):
            stems.add(pair[2])
        stems.update(
            stem.removesuffix("岗位").removesuffix("岗") for stem in tuple(stems)
        )
        for stem in stems:
            if not stem:
                return False
            tokens.add(_token("literal", stem))
            tokens.add(_token("literal", resume_lookup_key(stem)))
            tokens.add(_token("title", stem))
            if len(stem) >= 3:
                tokens.add(_token("literal-tail", resume_lookup_key(stem)[-3:]))
            if criterion.related_role:
                if len(stem) < 2:
                    return False
                out["work_content"].add(_token("task", stem[:2]))
                out["work_content"].add(_practice_token("role", stem))
    return True


def query_tokens(header, criteria) -> Tokens | None:
    """Union *all* matching postings, without a score cutoff. None means scan."""
    out = {key: set() for key in _DIMENSIONS}
    target = occupation_target(header)
    positions, industries, work = (out[key] for key in _DIMENSIONS)
    for position in target.get("positions", ()):
        _titles(positions, position["label"], query=True)
        family, equivalents = position_neighbors(header, position)
        for code in (position.get("concept_code"), *family, *equivalents):
            if code:
                positions.add(_token("concept", code))
        for term in job_title_terms(position["label"]):
            work.add(_token("task", term[:2]))
            work.add(_practice_token("role", term))
    for industry in target.get("industries", ()):
        code = industry.get("concept_code")
        if code:
            industries.add(_token("concept", code))
        neighbors = (header.get("industry_neighbors") or {}).get(code, ())
        industries.update(_token("concept", neighbor) for neighbor in neighbors)
        industries.update(
            _token("industry", word) for word in _industry_labels(industry["label"])
        )
    for item in duty_targets(target, occupational_focus(target)):
        work.add(_token("duty", item["label"]))
        work.add(_practice_token("duty", item["label"]))

    for rule in criteria:
        if (
            rule.use in {"opportunity", "review"}
            or not rule.required
            and rule.use_rank is False
        ):
            continue
        # Grouped evaluations can expose a whole result or its individual terms.
        for term in (rule, *rule.options):
            signal = requirement_signal(
                term.facet_code, term.text, header.get("occupational_target")
            )
            if signal is None:
                continue
            relation, _ = signal
            if relation == "experience":
                work.update(
                    _token("method", label) for label in work_activity_terms(term.text)
                )
                # responsibility_practices names always contain at least two characters.
                name = resume_lookup_key(term.text)
                work.update(
                    _token("practice", name[i : i + 2]) for i in range(len(name) - 1)
                )
            elif not _condition(
                out, term, "position" if relation == "role_family" else "industry"
            ):
                return None
    return out
