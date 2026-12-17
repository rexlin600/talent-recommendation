"""Optional small-roster accelerator. ES remains authoritative on every click.

Never cache a query, vote, eligibility decision, feedback set or ranking here.
Bit positions are private to an immutable publication. Use a snapshot only
under a matching publication in this PIT, or a complete revision comparison.
"""

import logging
from operator import ge, gt, le, lt
from threading import Lock, Thread
from time import monotonic
from typing import Protocol

from app.core.search.connection import create_elasticsearch
from app.core.search.indices import document_id, owner_id
from app.services.recommendation.es_evidence import RANK_SOURCE, prepare_rank_hit
from app.services.recommendation.es_gates import GATE_FIELDS

log = logging.getLogger(__name__)
_FIELDS = (
    "talent_id",
    "active",
    "retention_until",
    "next_recheck_on",
    "gender_code",
    "born_from",
    "born_to",
    "education_level",
    "work_months",
    "position_tokens",
    "work_content_tokens",
    "industry_tokens",
    "index_version",
    "skill_hints",
    "skills",
    "practiced_skills",
    "practice_refs",
    "business_refs",
    "rank_version",
    *GATE_FIELDS,
)
_POINTER = ("proof_key", "profile_version", "rank_version", "generation")
_ORIGIN = (
    "active",
    "talent_id",
    "experiences",
    "source_resume_ids",
    "gender_code",
    "birth_year",
    "birth_month",
    "born_from",
    "born_to",
    "education_level",
    "work_months",
    "ongoing_confirmed_ym",
    "gate_regions",
    "gate_version",
    "gate_city_complete",
    "gate_intent_regions",
)
_OPS = {"lt": lt, "lte": le, "gt": gt, "gte": ge}


class Unsupported(ValueError):
    """An unfamiliar operation must return to the canonical ES query."""


class NativeBitmapEngine(Protocol):
    """In-process extension boundary. One handle per immutable projection."""

    def mask(self, query: dict) -> int: ...


def _version(hit):
    return (hit["_index"], hit["_id"], hit["_seq_no"], hit["_primary_term"])


def _complete(page):
    if page.get("error") or page.get("timed_out") or page["_shards"]["failed"]:
        return False
    total = page["hits"]["total"]
    return total["relation"] == "eq" and total["value"] == len(page["hits"]["hits"])


class BitmapEngine:
    """Evaluate just the exact filter subset emitted by the live planner."""

    def __init__(self, records):
        self.all = (1 << len(records)) - 1
        self.postings = {field: {} for field in _FIELDS}
        self.present = dict.fromkeys(_FIELDS, 0)
        for slot, row in enumerate(records):
            bit = 1 << slot
            for field, value in row.items():
                if field not in self.postings or value is None:
                    continue
                column = self.postings[field]
                for item in value if isinstance(value, list) else (value,):
                    if item is not None:
                        column[item] = column.get(item, 0) | bit
                        self.present[field] |= bit

    def mask(self, query):
        if not isinstance(query, dict):
            raise Unsupported("filter")
        ((op, params),) = query.items()
        if op == "match_all":
            return self.all
        if op == "match_none":
            return 0
        if op == "bool":
            if set(params) - {
                "filter",
                "_name",
                "must_not",
                "should",
                "minimum_should_match",
            }:
                raise Unsupported(op)
            selected = self.all
            for required in params.get("filter", ()):
                selected &= self.mask(required)
            if "should" in params:
                if params.get("minimum_should_match") != 1:
                    raise Unsupported("minimum_should_match")
                alternatives = 0
                for clause in params["should"]:
                    alternatives |= self.mask(clause)
                selected &= alternatives
            for denied in params.get("must_not", ()):
                selected &= ~self.mask(denied)
            return selected
        if op == "exists":
            return self.present[params["field"]]
        ((key, value),) = ((k, v) for k, v in params.items() if k != "_name")
        column = self.postings[key]
        if op == "term":
            return column.get(value, 0)
        matched = 0
        if op == "terms":
            for token in value:
                matched |= column.get(token, 0)
        elif op == "range":
            ((operator, limit),) = value.items()
            compare = _OPS[operator]
            for token, bits in column.items():
                if compare(token, limit):
                    matched |= bits
        else:
            raise Unsupported(op)
        return matched


class Snapshot:
    def __init__(self, hits, factory=BitmapEngine, *, publication=None):
        self.publication = publication
        # Final real-time mget also reads this witness by id, so a publication
        # crossing the PIT cannot commit a stale receipt, even for new people.
        self.witness = (
            _version(max(hits, key=lambda hit: hit["_seq_no"]))
            if publication and hits
            else None
        )
        self.rows = tuple(hits) if publication is not None else ()
        if publication and (
            not self.witness
            or self.witness[2:] != (publication.sequence, publication.term)
            or publication.count != len(hits)
            or any(h["_index"] != publication.index for h in hits)
        ):
            raise Unsupported("incomplete publication")
        self.versions = frozenset(map(_version, hits))
        self.owners = [owner_id(h["_id"]) for h in hits]
        if len(set(self.owners)) != len(hits) or len(self.versions) != len(hits):
            raise Unsupported("duplicate owner")
        sources = [h["_source"] for h in hits]
        if any(
            r["talent_id"] != owner
            for r, owner in zip(sources, self.owners, strict=True)
        ):
            raise Unsupported("invalid identity")
        self.slots = {owner: i for i, owner in enumerate(self.owners)}
        self.origins = [
            {k: source[k] for k in _ORIGIN if k in source} for source in sources
        ]
        self.resume_owners = {}
        for owner, origin in zip(self.owners, self.origins, strict=True):
            if origin.get("active"):
                for resume in origin.get("source_resume_ids", ()):
                    if self.resume_owners.setdefault(resume, owner) != owner:
                        raise Unsupported("ambiguous resume ownership")
        self.pointers = [
            {k: [r[k]] for k in _POINTER if k in r} | h.get("fields", {})
            for h, r in zip(hits, sources, strict=True)
        ]
        if sum(len(p.get("rank_input", [""])[0]) for p in self.pointers) > 16 * 1024**2:
            raise Unsupported("large projection")
        self.engine: NativeBitmapEngine = factory(sources)

    def probe(self, pit):
        if self.publication is not None:
            from app.services.recommendation.es_publication import probe

            return probe(pit)
        return {
            "pit": pit,
            "size": len(self.owners),
            "track_total_hits": True,
            "_source": False,
            "seq_no_primary_term": True,
            "sort": ["_shard_doc"],
        }

    def matches(self, page):
        if self.publication is not None:
            from app.services.recommendation.es_publication import read

            return self.publication == read(page)
        return (
            _complete(page)
            and len(self.versions) == len(page["hits"]["hits"])
            and self.versions == frozenset(map(_version, page["hits"]["hits"]))
        )

    def editions(self, active, owners, *, provenance=False):
        allowed = self.engine.mask(active)
        return {
            owner: {
                key: self.pointers[slot][key][0]
                for key in ("profile_version", "generation", "proof_key")
                if key in self.pointers[slot]
            }
            | (self.origins[slot] if provenance else {})
            for owner in owners
            if (slot := self.slots.get(owner)) is not None and allowed & (1 << slot)
        }

    def skills(self, active, codes, hints):
        """Mirror the ES script_score and talent-id hint order, including ties."""
        eligible = self.engine.mask(active)

        def owners(bits):
            while bits:
                bit = bits & -bits
                yield bit.bit_length() - 1
                bits ^= bit

        result = {}
        if codes:
            weights = {}
            for code in set(codes):
                for slot in owners(
                    eligible & self.engine.mask({"term": {"skills": code}})
                ):
                    weights[slot] = weights.get(slot, 0) + len(codes) + 1
            for code in set(codes):
                for slot in owners(
                    eligible & self.engine.mask({"term": {"practiced_skills": code}})
                ):
                    if slot in weights:
                        weights[slot] += 1
            result["skill"] = [
                owner
                for _, owner in sorted(
                    (-score, self.owners[slot]) for slot, score in weights.items()
                )
            ]
        if hints:
            included = eligible & self.engine.mask({"terms": {"skill_hints": hints}})
            result["skill_hint"] = sorted(self.owners[i] for i in owners(included))
        return result

    def scan(self, plan):
        query, _, aggs = plan
        mask = self.engine.mask
        # Required eligibility and route votes use the same planner objects as
        # the fallback. Never construct a second, less restrictive ruleset.
        selected = mask(query)
        lanes = query["bool"]["filter"][0]["bool"]["should"]
        names = [(next(iter(q.values()))["_name"], mask(q)) for q in lanes]
        roster = {}
        for name, spec in aggs["roster"]["aggs"].items():
            owners = mask(spec["filter"])
            entry = {"doc_count": owners.bit_count()}
            for key, filters in spec.get("aggs", {}).items():
                entry[key] = {
                    "buckets": {
                        field: {"doc_count": (mask(q) & owners).bit_count()}
                        for field, q in filters["filters"]["filters"].items()
                    }
                }
            roster[name] = entry
        hits = []
        while selected:
            bit = selected & -selected
            slot = bit.bit_length() - 1
            selected ^= bit
            hits.append(
                {
                    "_id": document_id(self.owners[slot]),
                    "fields": self.pointers[slot],
                    "matched_queries": [k for k, eligible in names if bit & eligible],
                }
            )
        return {"aggregations": {"roster": roster}, "hits": {"hits": hits}}


def _increment(client, pit, old, release):
    """Patch only a contiguous journal. Missing changed IDs are deletions.

    Rebuild the in-memory postings with stable per-ID ownership. Never mutate
    an active roster, even when the writer has already withdrawn a person.
    """
    if not (
        old
        and old.publication
        and release
        and release.changed
        and old.publication.index == release.index
        and old.publication.token == release.previous
        and release.sequence > old.publication.sequence
    ):
        return None
    changed = set(release.changed)
    page = client.search(
        pit=pit,
        size=len(changed),
        source=True,
        query={
            "bool": {
                "minimum_should_match": 1,
                "should": [
                    {"ids": {"values": list(map(document_id, changed))}},
                    {"range": {"_seq_no": {"gt": old.publication.sequence}}},
                ],
            }
        },
        source_includes=[
            *_FIELDS,
            *_POINTER,
            *RANK_SOURCE,
            "source_resume_ids",
            "birth_year",
            "birth_month",
        ],
        source_excludes=["experiences.source_content"],
        stored_fields=["rank_input"],
        seq_no_primary_term=True,
        track_total_hits=True,
        allow_partial_search_results=False,
    )
    pit["id"] = page.get("pit_id", pit["id"])
    if not _complete(page):
        return None
    replacements = page["hits"]["hits"]
    for hit in replacements:
        prepare_rank_hit(hit)
    if any(owner_id(h["_id"]) not in changed for h in replacements):
        return None
    merged = [h for h in old.rows if owner_id(h["_id"]) not in changed] + list(
        replacements
    )
    if len(merged) != release.count:
        return None
    return Snapshot(merged, publication=release)


def load(client, index, limit, *, previous=None, published=True):
    if not limit:
        return None
    # Bound even the first read on deployments too large to accelerate.
    count = client.count(index=index)
    if count["_shards"]["failed"] or not 0 < count["count"] <= limit:
        return None
    # Small batches limit single-thread decoding pauses during concurrent
    # requests. Never publish a partial snapshot, including a timed out page.
    ctx = client.open_point_in_time(
        index=index, keep_alive="1m", allow_partial_search_results=False
    )
    pit = {"id": ctx["id"], "keep_alive": "1m"}
    hits = []
    try:
        if ctx.get("_shards", {}).get("successful", 1) != 1:
            return None
        release = None
        if published:
            from app.services.recommendation.es_publication import probe, read

            probe_result = client.search(
                body=probe(pit), allow_partial_search_results=False
            )
            pit["id"] = probe_result.get("pit_id", pit["id"])
            release = read(probe_result)
            if release is not None and release.count > limit:
                return None
            if update := _increment(client, pit, previous, release):
                return update
        while True:
            page = client.search(
                pit=pit,
                size=min(limit, 128),
                source=True,
                source_includes=[
                    *_FIELDS,
                    *_POINTER,
                    *RANK_SOURCE,
                    "source_resume_ids",
                    "birth_year",
                    "birth_month",
                ],
                source_excludes=["experiences.source_content"],
                stored_fields=["rank_input"],
                seq_no_primary_term=True,
                sort=["_shard_doc"],
                search_after=hits[-1]["sort"] if hits else None,
                track_total_hits=True,
                allow_partial_search_results=False,
            )
            pit["id"] = page.get("pit_id", pit["id"])
            batch = page["hits"]["hits"]
            total = page["hits"]["total"]
            if (
                page["timed_out"]
                or page["_shards"]["failed"]
                or not batch
                or total["relation"] != "eq"
                or total["value"] > limit
            ):
                return None
            for hit in batch:
                prepare_rank_hit(hit)
            hits.extend(batch)
            if len(hits) == total["value"]:
                return Snapshot(hits, publication=release)
            if len(hits) > total["value"]:
                return None
    finally:
        client.close_point_in_time(id=pit["id"])


class Registry:
    """One hot local roster per worker. Refill off-path with a single writer."""

    def __init__(self):
        self.lock = Lock()
        self.key = self.value = self.settings = None
        self.busy = False
        self.retry = 0
        self.previous = None

    def get(self, store, stale=None, *, start=True):
        limit = getattr(store.settings, "recommendation_bitmap_limit", 0)
        if not limit or not store.settings.recommendation_funnel_enabled:
            return None
        key = (id(store.settings), store.talents, limit)
        with self.lock:
            if (
                self.settings is store.settings
                and self.key == key
                and self.value is not None
            ):
                if stale is not self.value:
                    return self.value
                self.previous, self.value = self.value, None
                self.retry = 0
            if (
                start
                and not self.busy
                and (key != self.key or monotonic() >= self.retry)
            ):
                self.busy = True
                try:
                    Thread(
                        target=self._refresh,
                        args=(key, store.settings),
                        daemon=True,
                    ).start()
                except RuntimeError:
                    self.busy = False
                    self.key, self.value = key, None
                    self.retry = monotonic() + 60
        return None

    def preload(self, store):
        cfg = store.settings
        key = (id(cfg), store.talents, cfg.recommendation_bitmap_limit)
        with self.lock:
            if self.busy:
                return None
            self.busy = True
        return self._refresh(key, cfg, store.client)

    def _refresh(self, key, settings, client=None):
        from contextlib import nullcontext

        snapshot = None
        try:
            with (
                nullcontext(client)
                if client is not None
                else create_elasticsearch(settings)
            ) as es:
                snapshot = load(
                    es,
                    key[1],
                    key[2],
                    previous=self.previous
                    if self.key == key and self.settings is settings
                    else None,
                    published=settings.recommendation_release_probe,
                )
                if snapshot is not None:
                    _prepare(snapshot, key[1], settings)
        except Exception as exc:  # noqa: BLE001 - optional loader cannot block live ES
            snapshot = None
            log.warning(
                "Local projection unavailable, retaining ES path (%s)",
                type(exc).__name__,
            )
        finally:
            with self.lock:
                self.settings = settings
                self.key, self.value = key, snapshot
                self.previous = None
                self.busy = False
                self.retry = monotonic() + (1 if snapshot is not None else 60)
        return snapshot


def _prepare(snapshot, index, settings):
    if settings.recommendation_fact_cache_enabled and settings.recommendation_preload:
        from app.services.recommendation.compiled_match import warm
        from app.services.recommendation.es_projections import typed_packet
        from app.services.recommendation.funnel import FunnelCounts

        counters = FunnelCounts()
        active = snapshot.engine.mask({"term": {"active": True}})
        for slot, (owner, fields) in enumerate(
            zip(snapshot.owners, snapshot.pointers, strict=True)
        ):
            if not (active & (1 << slot)) or not fields.get("proof_key"):
                continue
            pointer = {k: v[0] for k, v in fields.items() if v}
            if packet := typed_packet(index, dict(pointer, talent_id=owner), counters):
                warm(packet.prepared)


registry = Registry()
