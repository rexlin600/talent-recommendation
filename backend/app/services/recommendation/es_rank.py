"""Bounded edition memo and exact per-partition top-k for a live request."""

from collections import OrderedDict
from dataclasses import dataclass, field
from heapq import heappush, heapreplace
from threading import Lock
from time import monotonic

from pydantic_core import from_json, to_json

from app.services.recommendation.rules import match_order, rank_prefix
from app.services.recommendation.windows import LIVE_WINDOW_SIZE


@dataclass(frozen=True, slots=True)
class QualifiedBound:
    """Verified leading keys, without page-dependent cutoff or tie-breakers."""

    prefix: tuple


@dataclass(frozen=True, slots=True)
class Ranked:
    """Exact ordering without a rendered card or a request-specific tie breaker."""

    order: tuple


@dataclass(frozen=True, slots=True)
class Prepared(Ranked):
    """Request-local verified results. Keep only on the bounded heap, never in memo."""

    results: list
    occupational: dict
    opportunity: object


@dataclass(frozen=True, slots=True)
class Checked:
    # Store no rank, feedback, profile, page or recall votes. Those are request data.
    order: tuple
    detail: bytes

    @classmethod
    def pack(cls, row):
        return cls(
            match_order(row)[:-2],
            to_json(row),
        )

    def unpack(self, score):
        return from_json(self.detail) | {"recall_score": score}


MISS = object()


class Checks:
    """Memoize pure matching for a bounded time. Keys require both exact input digests."""

    def __init__(self, limit=32 * 1024 * 1024, lifetime=120):
        self.limit = limit
        self.lifetime = lifetime
        self.entries = OrderedDict()
        self.used = 0
        self.lock = Lock()

    def get(self, key):
        if key is None:
            return MISS
        with self.lock:
            item = self.entries.get(key)
            if item is None:
                return MISS
            if item[0] <= monotonic():
                self.used -= self.entries.pop(key)[1]
                return MISS
            self.entries.move_to_end(key)
            return item[2]

    def put(self, key, check):
        if key is None:
            return
        size = 768 + (len(check.detail) if isinstance(check, Checked) else 0)
        if size > self.limit:
            return
        with self.lock:
            if key in self.entries:
                self.used -= self.entries.pop(key)[1]
            self.entries[key] = (monotonic() + self.lifetime, size, check)
            self.used += size
            while self.used > self.limit:
                _, (_, evicted_size, _) = self.entries.popitem(last=False)
                self.used -= evicted_size


memo = Checks()


@dataclass(slots=True)
class Seat:
    order: tuple
    pointer: dict = field(compare=False)
    proof: Checked | Ranked = field(compare=False)
    current: dict | None = field(default=None, compare=False)

    def display(self):
        score = -self.order[-2]
        if self.current is not None:
            return self.current | {"recall_score": score}
        return self.proof.unpack(score)

    def __lt__(self, other):
        return self.order > other.order


class Leaders:
    """A global top k is contained in the union of disjoint partitions' top k."""

    def __init__(self, page_no, size):
        self.size = size
        self.page_no = page_no
        self.capacity = min(page_no * size, LIVE_WINDOW_SIZE)
        self.heap = []

    def dominated(self, preferred, bonus, occupational_hits=None):
        return self.below(rank_prefix(occupational_hits, preferred, bonus))

    def below(self, prefix):
        # Strict comparison only. Equal keys can still win on intent or RRF.
        return (
            len(self.heap) == self.capacity
            and prefix > self.heap[0].order[: len(prefix)]
        )

    def add(self, seat):
        if len(self.heap) < self.capacity:
            heappush(self.heap, seat)
        elif seat.order < self.heap[0].order:
            heapreplace(self.heap, seat)

    def offer(self, pointer, proof, score):
        self.add(Seat((*proof.order, -score, pointer["talent_id"]), pointer, proof))

    def merge(self, partial):
        for seat in partial.heap:
            self.add(seat)

    def selected(self, qualified):
        total = min(qualified, LIVE_WINDOW_SIZE)
        page = min(self.page_no, max(1, (total + self.size - 1) // self.size))
        start = (page - 1) * self.size
        return total, page, sorted(self.heap, reverse=True)[start : start + self.size]
