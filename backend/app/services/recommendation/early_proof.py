"""Shared, exact negative predicates. No job, candidate, rank or admission lists.

The same typed criterion may occur in hundreds of jobs. A bounded vocabulary
lets the projector apply it once to a new talent edition. Missing predicates,
changed jobs and expired predicates have no posting and therefore fail open.
"""

import json
from collections import Counter, defaultdict
from dataclasses import asdict, replace
from hashlib import sha256

from app.common.enums.recommendation_enums import MATCH_MODEL_VERSION
from app.services.recommendation.job_fit import (
    Criterion,
    _duration_floor,
    norm,
    unrestricted_requirement,
)
from app.services.recommendation.rules import recommendation_criteria

# Do not let large or untrusted vocabularies turn ingestion into a Cartesian
# product. This budget only changes the amount of work done at query time.
MAX_JOBS = 1024
DATED = "proof:dated:"
DAY_MARKER = "proof-day"
_MAX_TEMPLATES = 256
_DIMENSIONS = ("position", "industry", "work_content")
_KINDS = frozenset(
    {
        "experience",
        "industry",
        "role",
        "function",
        "business_domain",
        "skill",
        "certificate",
        "language",
        "major",
        "project",
        "achievement",
        "group",
        "company",
        "client_sector",
        "responsibility_scope",
    }
)


def _shareable(rule: Criterion) -> bool:
    # A group is one complete predicate, including OR, level, tenure, KB
    # expansions and same-episode constraints. Never index a failing OR arm.
    # Cross-requirement groups and terms needing a header stay in the verifier.
    return (
        rule.kind in _KINDS
        and not rule.experience_group
        and not rule.demographic
        and not rule.acceptance_options
        and (rule.kind != "group" or bool(rule.options))
        and all(_shareable(option) for option in rule.options)
    )


def _dated(rule: Criterion) -> bool:
    return bool(
        rule.recency_months
        or _duration_floor(rule) is not None
        or rule.kind in {"certificate", "language"}
        or any(_dated(option) for option in rule.options)
    )


def _canonical(rule: Criterion) -> Criterion:
    return replace(
        rule,
        requirement_id=None,
        term_id=None,
        job_evidence=(),
        options=tuple(_canonical(o) for o in rule.options),
    )


def day_marker(today):
    return DAY_MARKER + ":" + today.isoformat()


def predicates(criteria, today):
    """Keep the first definition per exact matcher task, including legacy rows."""
    seen = set()
    for rule in sorted(criteria, key=lambda r: r.tier == "tag"):
        if not rule.required or (
            not rule.options and unrestricted_requirement(rule.text)
        ):
            continue
        task = (
            rule.requirement_id,
            norm(rule.text),
            rule.kind,
            rule.ref,
            rule.experience_group,
            rule.options,
        )
        if task in seen:
            continue
        seen.add(task)
        if not _shareable(rule):
            continue
        template = _canonical(rule)
        # Compare the complete predicate, never just its label or reference.
        # Among other fields this includes exact Decimal thresholds, KB
        # admission policy, operator, required skill level and practice basis.
        dated = _dated(template)
        payload = json.dumps(
            [
                MATCH_MODEL_VERSION,
                today.isoformat() if dated else None,
                asdict(template),
            ],
            ensure_ascii=False,
            separators=(",", ":"),
            default=str,
        )
        yield (
            (DATED if dated else "proof:") + sha256(payload.encode()).hexdigest(),
            template,
        )


class GateCatalog:
    """Bounded sample of published rules for one source snapshot."""

    def __init__(self, today):
        self.today = today
        self.sampled = False
        self.remaining = MAX_JOBS
        self.frequency = Counter()
        self.rules = {}
        self.topics = defaultdict(set)
        self._compiled = None

    def observe(self, docs):
        from app.services.job.search.documents import decode_job

        for doc in docs:
            if not self.remaining:
                break
            if not doc.get("ready"):
                continue
            if not doc.get("query_tokens"):
                continue
            self.remaining -= 1
            _, rows, expansions = decode_job(doc)
            criteria = recommendation_criteria(rows, expansions=expansions)
            unique = dict(predicates(criteria, self.today))
            self.frequency.update(unique.keys())
            self.rules.update(unique)
            for dimension in _DIMENSIONS:
                for posting in doc["query_tokens"].get(dimension, ()):
                    self.topics[dimension, posting].update(unique.keys())
            self._compiled = None

    def _compile(self):
        # Numeric, unique ids let the ordinary comparator evaluate all probes
        # together without coalescing two thresholds for the same label.
        probes = {
            token: replace(self.rules[token], requirement_id=str(1000 + n))
            for n, (token, _) in enumerate(self.frequency.most_common(_MAX_TEMPLATES))
        }
        bits = {token: 1 << n for n, token in enumerate(probes)}
        masks = {
            key: sum(bits.get(token, 0) for token in tokens)
            for key, tokens in self.topics.items()
        }
        return tuple(probes.items()), masks

    def templates(self, talent):
        # An inverted bitmap over predicate ids limits *publication* work.
        # Missing topics only skip an optimization. A failure is reusable
        # across jobs even if their occupational targets are different.
        if self._compiled is None:
            self._compiled = self._compile()
        probes, masks = self._compiled
        matched = 0
        for dimension in _DIMENSIONS:
            for posting in talent.get(dimension + "_tokens", ()):
                matched |= masks.get((dimension, posting), 0)
        selected = []
        while matched:
            bit = matched & -matched
            selected.append(probes[bit.bit_length() - 1])
            matched ^= bit
        return selected
