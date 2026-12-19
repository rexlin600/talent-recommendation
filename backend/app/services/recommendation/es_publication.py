"""A publication fence inside the same PIT as the talent query.

The sync worker owns the business projections under the existing database lock.
A successful release stamps the last talent write, without adding an artificial
talent to the index. An incomplete release has no usable stamp. Any later
update/insert replaces the highest sequence witness; deleting any other owner
breaks the exact count. A plain max sequence or a count alone isn't sufficient.

For several shards the latest sequence is local to a primary. Seal its complete
high-water mark vector before the final stamp, then require exactly one advance.
This costs one small index-stats read and never retrieves the talent ID list.
The legacy, single-shard bitmap reader deliberately does not opt into this.
"""

import hashlib
import json
from dataclasses import dataclass
from uuid import uuid4

from app.core.search.indices import owner_id

FIELD = "roster_publication"
MAPPING = {FIELD: {"type": "keyword", "index": False, "doc_values": True}}
MAX_CHANGED = 512


@dataclass(frozen=True, slots=True)
class Publication:
    index: str
    token: str
    previous: str | None
    changed: tuple[int, ...] | None
    count: int
    sequence: int
    term: int
    dataset: str | None = None
    es_seq: int = 0
    # Rewritten fences/observation metadata still invalidate the ES optimistic
    # concurrency witness. They are not talent or vector input changes.
    stamp_only: tuple[int, ...] = ()

    @property
    def inputs(self):
        return set(self.changed or ()).difference(self.stamp_only)


def _sort(multi):
    newest = {"_seq_no": "desc"}
    if multi:
        return [{FIELD: {"order": "desc", "missing": "_last"}}, newest]
    return [newest]


def _checkpoints(client, index, count):
    response = client.indices.stats(
        index=index,
        metric="docs",
        level="shards",
        filter_path="indices.*.shards.*.seq_no,indices.*.shards.*.routing.primary",
    )
    shards = response["indices"][index]["shards"]
    if len(shards) != count:
        raise ValueError("Incomplete shard sequence")
    marks = []
    for number in range(count):
        (primary,) = [
            c["seq_no"] for c in shards[str(number)] if c["routing"]["primary"]
        ]
        if primary["local_checkpoint"] != primary["max_seq_no"]:
            raise ValueError("Primary has pending operations")
        marks.append(primary["max_seq_no"])
    return marks


def _sealed(client, index, count, before, sequence):
    if (
        client is None
        or not isinstance(before, list)
        or len(before) != count
        or any(type(mark) is not int or mark < -1 for mark in before)
    ):
        return False
    after = _checkpoints(client, index, count)
    changed = [(a, b) for a, b in zip(before, after, strict=True) if a != b]
    return changed == [(sequence - 1, sequence)]


def probe(pit, *, multi=False):
    """Transfer a single version witness, without reading talent sources."""
    return {
        "pit": pit,
        "size": 1,
        "track_total_hits": True,
        "sort": _sort(multi),
        "_source": False,
        "seq_no_primary_term": True,
        "docvalue_fields": [FIELD],
    }


def _hex(value, size):
    return (
        isinstance(value, str)
        and len(value) == size
        and all(c in "0123456789abcdef" for c in value)
    )


def read(page, *, client=None):
    """Return None on a legacy, incomplete, dirty or unsupported publication."""
    try:
        shards = page["_shards"]
        total = page["hits"]["total"]
        if (
            page.get("error")
            or page.get("timed_out")
            or page.get("terminated_early")
            or shards["failed"]
            or shards["total"] < 1
            or shards["successful"] != shards["total"]
            or total["relation"] != "eq"
        ):
            return None
        (hit,) = page["hits"]["hits"]
        (raw,) = hit["fields"][FIELD]
        payload = json.loads(raw)
        if not isinstance(payload, list):
            return None
        # A business release advances only after the complete primary write set
        # has been sealed. Legacy stamps have no comparable monotonic sequence.
        version = payload.pop() if payload and isinstance(payload[-1], dict) else {}
        if version and (
            not _hex(version.get("dataset"), 32)
            or type(version.get("es_seq")) is not int
            or version["es_seq"] < 1
        ):
            return None
        if shards["total"] > 1:
            nonce, count, previous, changed, marks = payload
            if not _sealed(
                client, hit["_index"], shards["total"], marks, hit["_seq_no"]
            ):
                return None
        else:
            nonce, count, previous, changed = payload
        index, owner = hit["_index"], hit["_id"]
        seq, term = hit["_seq_no"], hit["_primary_term"]
        if (
            not _hex(nonce, 32)
            or type(count) is not int
            or count < 1
            or count != total["value"]
            or not index
            or owner_id(owner) <= 0
            or type(seq) is not int
            or seq < 0
            or type(term) is not int
            or term <= 0
            or (previous is None) != (changed is None)
        ):
            return None
        if previous is not None and not (
            _hex(previous, 64)
            and isinstance(changed, list)
            and 0 < len(changed) <= MAX_CHANGED
            and all(type(i) is int and i > 0 for i in changed)
            and changed == sorted(set(changed))
            and owner_id(owner) in changed
        ):
            return None
        stamp_only = version.get("stamp_only", [])
        if (
            not isinstance(stamp_only, list)
            or any(type(i) is not int for i in stamp_only)
            or sorted(set(stamp_only)) != stamp_only
            or not set(stamp_only) <= set(changed or ())
        ):
            return None
        # Include the ES edition. An update that copied an old stamp must never
        # be considered the same snapshot (or a successor of its predecessor).
        key = json.dumps([index, owner, seq, term, raw]).encode()
        return Publication(
            index,
            hashlib.sha256(key).hexdigest(),
            previous,
            tuple(changed) if changed else None,
            count,
            seq,
            term,
            version.get("dataset"),
            version.get("es_seq", 0),
            tuple(stamp_only),
        )
    except (ValueError, TypeError, IndexError, KeyError, AttributeError):
        return None


def _latest(client, index, *, multi=False):
    page = client.search(
        index=index,
        size=1,
        sort=_sort(multi),
        source=True,
        stored_fields=["rank_input"],
        docvalue_fields=[FIELD],
        seq_no_primary_term=True,
        track_total_hits=True,
        allow_partial_search_results=False,
    )
    if (
        page.get("timed_out")
        or page["_shards"]["failed"]
        or page["hits"]["total"]["relation"] != "eq"
    ):
        raise RuntimeError("Incomplete talent publication witness")
    if not multi and page["_shards"]["total"] > 1:
        return _latest(client, index, multi=True)
    return page


def _stamp(client, hit, value):
    # Partial _update would silently discard the binary rank_input because
    # that stored field is excluded from _source. Restore the exact packet.
    document = hit["_source"].copy()
    document.pop(FIELD, None)
    packet = hit.get("fields", {}).get("rank_input")
    if packet:
        (document["rank_input"],) = packet
    if value is not None:
        document[FIELD] = value
    result = client.index(
        index=hit["_index"],
        id=hit["_id"],
        if_seq_no=hit["_seq_no"],
        if_primary_term=hit["_primary_term"],
        document=document,
        refresh=True,
    )
    if result["_shards"]["failed"]:
        raise RuntimeError("Failed to publish the talent revision fence")
    return result


class Publisher:
    """One lazy fence for a full sync, including its optional daily repair."""

    def __init__(self, client, index, *, rebuild=False):
        self.client = client
        self.index = index
        self.rebuild = rebuild
        self.started = False
        self.prior = None
        self.changed = set()
        self.inputs = set()
        self.has_material_change = False
        self.base = None
        self.invalidations = set()
        self.enabled = rebuild
        self.physical = index if rebuild else None

    def _begin(self, *, reconcile=False):
        # Existing v22 indices remain usable via the exact ES path until rebuilt.
        mappings = self.client.indices.get_mapping(index=self.index)
        if len(mappings) != 1:
            raise RuntimeError("Expected one writable talent projection")
        (self.physical,) = mappings
        properties = mappings[self.physical]["mappings"]["properties"]
        if FIELD not in properties:
            return
        page = _latest(self.client, self.physical)
        self.base = self.prior = read(page, client=self.client)
        hits = page["hits"]["hits"]
        if reconcile and (self.prior or not hits):
            return
        self.enabled = True
        if hits and FIELD in hits[0]["_source"]:
            # Invalidate and refresh *before* writing anything, including
            # withdrawal markers, vector deletion and cross-day repairs.
            hit = hits[0]
            _stamp(self.client, hit, None)
            self.changed.add(owner_id(hit["_id"]))
            return owner_id(hit["_id"])

    def recover(self):
        """Repair a missing release after full reconciliation, never on idle ticks."""
        if not self.started and not self.rebuild:
            self._begin(reconcile=True)
            self.started = self.enabled

    def touch(self, owners=(), *, metadata=False):
        """Record the delta and return a rewritten anchor, if any, for CAS readers."""
        rewritten = None
        if not self.started:
            if not self.rebuild:
                rewritten = self._begin()
            self.started = True
        for owner in owners:
            if not metadata:
                self.has_material_change = True
            if self.prior is not None:
                if not metadata:
                    self.inputs.add(int(owner))
                self.changed.add(int(owner))
                if len(self.changed) > MAX_CHANGED:
                    self.prior = None
                    self.changed.clear()
                    self.inputs.clear()
            if self.prior is None:
                break
        return rewritten

    def finish(self, *, jobs=None):
        if not self.enabled or not (self.started or self.rebuild):
            return
        if jobs is not None and self.prior is None and not self.rebuild:
            # A targeted stream batch can complete before a previous full
            # refresh recovers. Keep incomplete ES editions unsealed.
            pending = self.client.count(
                index=[jobs, self.index], query={"term": {"source_key": "pending"}}
            )
            if pending["_shards"]["failed"]:
                raise RuntimeError("Incomplete check for pending projections")
            if pending["count"]:
                return
        page = _latest(self.client, self.index)
        hits = page["hits"]["hits"]
        if not hits:
            return
        hit = hits[0]
        if hit["_index"] != self.physical:
            raise RuntimeError("Talent alias moved during publication")
        self.touch([owner_id(hit["_id"])], metadata=True)
        value = json.dumps(
            [
                uuid4().hex,
                page["hits"]["total"]["value"],
                self.prior.token if self.prior else None,
                sorted(self.changed) if self.prior else None,
                *(
                    [_checkpoints(self.client, hit["_index"], page["_shards"]["total"])]
                    if page["_shards"]["total"] > 1
                    else []
                ),
                {
                    "dataset": self.base.dataset
                    if self.base and self.base.dataset
                    else uuid4().hex,
                    "es_seq": max(
                        1,
                        (self.base.es_seq if self.base else 0)
                        + int(self.has_material_change),
                    ),
                    "stamp_only": sorted(self.changed - self.inputs)
                    if self.prior
                    else [],
                },
            ],
            separators=(",", ":"),
        )
        _stamp(self.client, hit, value)
