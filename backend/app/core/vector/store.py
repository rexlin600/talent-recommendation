"""Milvus lifecycle, idempotent publication and strongly consistent typed recall."""

import json
from collections import OrderedDict
from contextlib import closing
from functools import wraps
from itertools import batched
from math import isfinite
from threading import Lock

from .schema import (
    Domain,
    VectorError,
    collection_schema,
    field_names,
    indexes,
    prepare_row,
    verify_schema,
)


def _operation(fn):
    """Keep SDK exceptions (which may contain field values) out of user responses."""

    @wraps(fn)
    def call(*args, **kwargs):
        try:
            return fn(*args, **kwargs)
        except VectorError:
            raise
        except Exception as exc:
            raise VectorError(
                f"Milvus {fn.__name__} failed ({type(exc).__name__})"
            ) from exc

    return call


def _number(value) -> int:
    if type(value) is not int or value < 0 or value >= 2**63:
        raise VectorError("Invalid vector filter ID")
    return value


def _ids(values):
    return json.dumps(sorted({_number(value) for value in values}))


def _validate_vector(vector, dimensions):
    if (
        len(vector) != dimensions
        or not any(vector)
        or not all(isfinite(v) for v in vector)
    ):
        raise VectorError("Invalid embedding")


def _outputs(domain, fields, *, include_embedding=False):
    allowed = field_names(domain, include_embedding=include_embedding)
    if fields is None:
        return allowed
    selected = list(dict.fromkeys(fields))
    if not selected or set(selected) - set(allowed):
        raise VectorError("Invalid output fields")
    if include_embedding and "embedding" not in selected:
        selected.append("embedding")
    return selected


class VectorStore:
    def __init__(self, settings):
        self.settings = settings
        self.timeout = settings.milvus_timeout_seconds
        self.dimension = settings.dashscope_embedding_dimension
        self.collections = {
            "talent": settings.milvus_talent_collection,
            "job": settings.milvus_job_collection,
        }
        if len(set(self.collections.values())) != len(self.collections):
            raise VectorError("Job and talent require separate collections")
        self._client = None
        self._lock = Lock()
        self._embedding_cache = OrderedDict()

    def __enter__(self):
        return self

    def __exit__(self, *_):
        self.close()

    def _connect(self, database):
        from pymilvus import MilvusClient

        token = self.settings.milvus_token
        return MilvusClient(
            uri=self.settings.milvus_uri,
            token=token.get_secret_value() if token else "",
            db_name=database,
            timeout=self.timeout,
        )

    @property
    def client(self):
        with self._lock:
            if self._client is None:
                self._client = self._connect(self.settings.milvus_database)
            return self._client

    def close(self):
        with self._lock:
            self._embedding_cache.clear()
            if self._client is not None:
                self._client.close()
                self._client = None

    @_operation
    def ensure(self):
        """Provision missing structures only. Never drop or replace a collection."""
        db = self.settings.milvus_database
        with closing(self._connect("default")) as admin:
            if db not in admin.list_databases(timeout=self.timeout):
                admin.create_database(db, timeout=self.timeout)
        for domain, collection in self.collections.items():
            client = self.client
            if not client.has_collection(collection, timeout=self.timeout):
                client.create_collection(
                    collection,
                    schema=collection_schema(domain, self.dimension),
                    consistency_level="Strong",
                    timeout=self.timeout,
                )
            description = client.describe_collection(collection, timeout=self.timeout)
            verify_schema(domain, self.dimension, description)
            existing = set(client.list_indexes(collection, timeout=self.timeout))
            missing = client.prepare_index_params()
            for field, kwargs in indexes(domain).items():
                if field not in existing:
                    missing.add_index(field, index_name=field, **kwargs)
            if missing:
                client.create_index(collection, missing, timeout=self.timeout)
            client.load_collection(collection, timeout=self.timeout)
        self.check()

    @_operation
    def check(self):
        """Read-only probe of both physical schemas, index contracts and load state."""
        from pymilvus.client.types import LoadState

        client = self.client
        for domain, name in self.collections.items():
            description = client.describe_collection(name, timeout=self.timeout)
            verify_schema(domain, self.dimension, description)
            for field, params in indexes(domain).items():
                actual = client.describe_index(name, field, timeout=self.timeout)
                if actual.get("field_name") != field or any(
                    actual.get(k) != v for k, v in params.items()
                ):
                    raise VectorError(f"Incompatible {domain} index on {field}")
            state = client.get_load_state(name, timeout=self.timeout)
            if state["state"] != LoadState.Loaded:
                raise VectorError(f"{domain} vector collection is not loaded")

    def _rows(self, domain, expression, fields, timeout=None):
        it = self.client.query_iterator(
            self.collections[domain],
            filter=expression,
            output_fields=fields,
            batch_size=256,
            consistency_level="Strong",
            timeout=timeout or self.timeout,
        )
        with closing(it):
            while batch := it.next():
                yield from batch

    @_operation
    def query(
        self,
        domain: Domain,
        tenant_id: int,
        entity_ids,
        *,
        generation=None,
        include_embedding=False,
        timeout=None,
        output_fields=None,
        expected_count=None,
    ) -> list[dict]:
        """Return all matching rows, for verification."""
        tenant = _number(tenant_id)
        result = []
        for owners in batched(dict.fromkeys(entity_ids), 256):
            expr = f"tenant_id == {tenant} and {domain}_id in {_ids(owners)}"
            if generation is not None:
                expr += f" and generation == {_number(generation)}"
            fields = _outputs(
                domain, output_fields, include_embedding=include_embedding
            )
            if (
                expected_count is not None
                and len(owners) == 1
                and 0 < expected_count < 16384
            ):
                # A published count lets the live path read a single bounded owner
                # in one RPC, without creating a cursor. An extra row exposes drift.
                result.extend(
                    self.client.query(
                        self.collections[domain],
                        filter=expr,
                        output_fields=fields,
                        limit=expected_count + 1,
                        consistency_level="Strong",
                        timeout=timeout or self.timeout,
                    )
                )
            else:
                result.extend(self._rows(domain, expr, fields, timeout))
        return result

    @_operation
    def owner_ids(self, domain: Domain, tenant_id: int) -> set[int]:
        key = f"{domain}_id"
        rows = self._rows(domain, f"tenant_id == {_number(tenant_id)}", ["id", key])
        return {row[key] for row in rows}

    @_operation
    def manifest(self, domain: Domain, tenant_id: int):
        """Read versioned scope identities for the offline snapshot audit."""
        fields = [
            f"{domain}_id",
            "generation",
            "input_hash",
            "model_version",
            "embedding_version",
        ]
        records = self._rows(
            domain, f"tenant_id == {_number(tenant_id)}", ["id", *fields]
        )
        return {row["id"]: tuple(row[k] for k in fields) for row in records}

    @_operation
    def withdraw(
        self,
        domain: Domain,
        tenant_id: int,
        entity_id: int,
        *,
        generation=None,
        before=None,
    ) -> int:
        """Retire one generation, all strictly older generations, or a revoked owner."""
        expr = (
            f"tenant_id == {_number(tenant_id)} and {domain}_id == {_number(entity_id)}"
        )
        if generation is not None and before is not None:
            raise VectorError("Conflicting withdrawal generations")
        if generation is not None:
            expr += f" and generation == {_number(generation)}"
        if before is not None:
            expr += f" and generation < {_number(before)}"
        result = self.client.delete(
            self.collections[domain], filter=expr, timeout=self.timeout
        )
        return result["delete_count"]

    def _current(self, tenant):
        return (
            f"tenant_id == {_number(tenant)}"
            f" and model_version == {json.dumps(self.settings.dashscope_embedding_model)}"
            f" and embedding_version == {json.dumps(self.settings.vector_embedding_version)}"
        )

    @_operation
    def search(
        self,
        domain: Domain,
        tenant_id: int,
        vectors,
        *,
        limit=100,
        timeout=None,
        entity_ids=None,
        output_fields=None,
        group_by_owner=False,
    ) -> list[list[dict]]:
        """Search both work and project scopes in the same embedding space."""
        if not vectors:
            return []
        for vector in vectors:
            _validate_vector(vector, self.dimension)
        expr = self._current(tenant_id)
        if entity_ids is not None:
            owners = _ids(entity_ids)
            if owners == "[]":
                return [[] for _ in vectors]
            expr += f" and {domain}_id in {owners}"
        result = self.client.search(
            self.collections[domain],
            data=vectors,
            filter=expr,
            limit=limit,
            anns_field="embedding",
            output_fields=_outputs(domain, output_fields),
            search_params={"metric_type": "COSINE"},
            **({"group_by_field": f"{domain}_id"} if group_by_owner else {}),
            consistency_level="Strong",
            timeout=timeout or self.timeout,
        )
        if len(result) != len(vectors):
            raise VectorError("Incomplete Milvus search")
        return [
            [
                dict(
                    hit["entity"],
                    id=hit["id"],
                    score=hit["distance"],
                    rank=rank,
                    query_index=index,
                )
                for rank, hit in enumerate(hits, 1)
            ]
            for index, hits in enumerate(result)
        ]

    @_operation
    def upsert(self, domain: Domain, rows, *, guard=None) -> int:
        from .embedding import attach_embeddings

        records = [prepare_row(self.settings, domain, row) for row in rows]
        if len({r["id"] for r in records}) != len(records):
            raise VectorError("Duplicate scope identity in publication")
        attach_embeddings(self, domain, records)
        for batch in batched(records, 256):
            if guard:
                guard()
            result = self.client.upsert(
                self.collections[domain], data=list(batch), timeout=self.timeout
            )
            if result["upsert_count"] != len(batch):
                raise VectorError("Incomplete Milvus upsert")
        return len(records)
