"""Bounded, version-addressed plan and fact values. No ranked lists or verdicts."""

from collections import OrderedDict
from dataclasses import dataclass
from threading import RLock
from time import monotonic

from app.services.recommendation.compiled_match import PreparedFacts, prepare_facts
from app.services.recommendation.demographic_qualification import PublishedDemographics
from app.services.recommendation.es_evidence import RANK_VERSION, decode_rank_input
from app.services.talent.search.documents import _FACTS


class ProjectionCache:
    """Allow concurrent misses. Never hold a lock across IO or object construction."""

    def __init__(self, limit, capacity, ttl=300):
        self.lock = RLock()
        self.entries = OrderedDict()
        self.used = 0
        self.limit = limit
        self.capacity = capacity
        self.ttl = ttl

    def get(self, key):
        with self.lock:
            if entry := self.entries.get(key):
                until, size, item = entry
                if until > monotonic():
                    self.entries.move_to_end(key)
                    return item
                self.used -= size
                del self.entries[key]
        return None

    def put(self, key, item, size):
        if not key or size > self.limit:
            return
        with self.lock:
            if old := self.entries.pop(key, None):
                self.used -= old[1]
            self.entries[key] = (monotonic() + self.ttl, size, item)
            self.used += size
            while len(self.entries) > self.capacity or self.used > self.limit:
                self.used -= self.entries.popitem(last=False)[1][1]


@dataclass(frozen=True, slots=True)
class TypedPacket:
    talent_id: int
    profile_version: int
    digest: str
    prepared: PreparedFacts
    basics: PublishedDemographics | None


# Budget in encoded bytes and number of owners, not a claim about Python heap size.
facts_cache = ProjectionCache(8 * 1024 * 1024, 2048)
plans = ProjectionCache(512, 512)


def typed_packet(index, pointer, counts, enabled=True):
    encoded = pointer.get("rank_input")
    digest = pointer.get("proof_key")
    if not encoded or not digest or pointer.get("rank_version") != RANK_VERSION:
        pointer.pop("rank_input", None)
        pointer.pop("rank_version", None)
        return None
    key = (
        index,
        RANK_VERSION,
        pointer["talent_id"],
        pointer["profile_version"],
        digest,
    )
    if enabled and (cached := facts_cache.get(key)) is not None:
        pointer.pop("rank_input", None)
        counts.fact_hit_count += 1
        return cached
    try:
        return _read_packet(pointer, enabled, key, len(encoded))
    except (TypeError, ValueError, KeyError, AttributeError, IndexError):
        # Optional encoding may be absent, obsolete or malformed. Never swallow
        # BusinessError(VERSION_CONFLICT) for a valid but different edition.
        return None


def _read_packet(pointer, enabled, key, size):
    source = decode_rank_input(pointer)
    if source is None:
        return None
    packet = TypedPacket(
        source["talent_id"],
        source["profile_version"],
        source["proof_key"],
        prepare_facts(_FACTS.validate_python(source["facts"]), source.get("practices")),
        PublishedDemographics(**source["basics"]) if source.get("basics") else None,
    )
    if enabled:
        facts_cache.put(key, packet, size)
    return packet
