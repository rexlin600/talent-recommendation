"""Advisory search on approved vocabulary. Never authorizes a bind or a gate."""

from __future__ import annotations

import logging
from collections import Counter, defaultdict
from dataclasses import dataclass
from math import sqrt
from threading import Lock
from typing import Protocol
from weakref import WeakKeyDictionary

from sqlalchemy import func, select

from app.common.util.resume_profile_util import redact_resume_text
from app.common.util.resume_text_util import resume_lookup_key as key


@dataclass(frozen=True, slots=True)
class Option:
    reference: str
    label: str
    qualifier: str | None = None


class LocalRanker(Protocol):
    """Optional in-process model. It may reorder these IDs, never add facts or grades."""

    def rank(
        self, catalog: str, phrase: str, options: tuple[Option, ...]
    ) -> tuple[str, ...]: ...


# These activities suggest a broader function, never an equivalent qualification.
_ACTIVITY_PARENTS = {
    "客户投诉处理": "客户服务",
    "售后服务": "客户服务",
    "客诉处理": "客户服务",
    "客户关系维护": "客户成功与服务",
    "渠道开发": "渠道销售",
    "渠道拓展": "渠道销售",
    "经销商开发": "渠道销售",
    "保险销售": "客户销售",
    "客户开发": "客户销售",
    "客户拜访": "客户销售",
    "测试用例编写": "软件测试",
    "缺陷跟踪": "软件测试",
}


def grams(value):
    return frozenset(value[i : i + 2] for i in range(len(value) - 1))


class Vocabulary:
    def __init__(self, entries):
        self.entries = []
        self.index = defaultdict(list)
        self.canonical = defaultdict(set)
        for target, aliases in entries:
            self.canonical[key(target.label)].add(target)
            names = {
                key(n) for n in (target.label, *(aliases or ())) if isinstance(n, str)
            }
            for name in sorted(names):
                tokens = grams(name)
                if not tokens:
                    continue
                i = len(self.entries)
                self.entries.append((target, name, len(tokens)))
                for token in tokens:
                    self.index[token].append(i)

    def nearest(
        self, catalog, phrase, qualifiers=(), *, model: LocalRanker | None = None
    ):
        query = key(phrase)
        if catalog == "function" and query in _ACTIVITY_PARENTS:
            matches = self.canonical.get(_ACTIVITY_PARENTS[query], set())
            if len(matches) == 1:
                return next(iter(matches))
        tokens = grams(query)
        if not tokens or len(query) > 96:
            return None
        allowed = {key(v) for v in qualifiers}
        counts = Counter(i for token in tokens for i in self.index.get(token, ()))
        best = {}
        for i, overlap in counts.items():
            target, name, n = self.entries[i]
            if allowed and target.qualifier and key(target.qualifier) not in allowed:
                continue
            score = overlap / sqrt(len(tokens) * n)
            # Do not suggest unrelated abbreviations sharing a single Latin bigram.
            if score < 0.56 or (overlap == 1 and (name.isascii() or name not in query)):
                continue
            if target.reference not in best or best[target.reference][0] < score:
                best[target.reference] = (score, target)
        options = sorted(best.values(), key=lambda v: (-v[0], v[1].reference))[:8]
        if not options:
            return None
        if (
            model
            and len(options) > 1
            and len(phrase) <= 48
            and redact_resume_text(phrase) == phrase
        ):
            candidates = tuple(o for score, o in options)
            try:
                ordered = tuple(model.rank(catalog, phrase, candidates))
                by_id = {o.reference: o for o in candidates}
                if len(ordered) == len(by_id) and set(ordered) == set(by_id):
                    return by_id[ordered[0]]
            except Exception:  # noqa: BLE001 - optional local model must fail back to lexical ranking
                logging.getLogger(__name__).warning("Local ranker unavailable")
        # Duplicate canonical names and near ties are deliberately not resolved.
        if len(options) > 1 and options[0][0] - options[1][0] < 0.05:
            return None
        return options[0][1]


_cache = WeakKeyDictionary()
_lock = Lock()


def vocabulary(connection, catalog, spec, kb, filters):
    """Invalidate only the vocabulary of the directory that changed."""
    version = connection.scalar(select(func.max(kb.c.catalog_revision))) or 0
    with _lock:
        cache = _cache.setdefault(connection.engine, {})
        cached = cache.get(catalog)
        if cached and cached[0] == version:
            return cached[1]
    cols = [kb.c[spec.reference], kb.c[spec.label], kb.c.aliases]
    if spec.qualifier:
        cols.append(kb.c[spec.qualifier])
    rows = connection.execute(select(*cols).where(*filters))
    built = Vocabulary(
        (Option(str(ref), label, *kind), aliases) for ref, label, aliases, *kind in rows
    )
    with _lock:
        if catalog not in cache or version > cache[catalog][0]:
            cache[catalog] = version, built
    return built
