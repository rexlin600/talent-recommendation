"""Local recall audit. Run this same file against both source trees.

Use the same RECOMMENDATION_BENCH_KEY, local physical index manifest and
reference snapshot. Never print the key, raw talent IDs, vectors or CV text.
Published mode only reads. Copy mode uses a disposable local job index.
"""

import argparse
import gzip
import hashlib
import hmac
import itertools
import json
import multiprocessing
import os
from concurrent.futures import ProcessPoolExecutor
from contextlib import contextmanager
from pathlib import Path
from time import perf_counter
from types import SimpleNamespace
from urllib.parse import urlsplit

from app.core.config import Settings
from app.core.database.engine import database_engine
from app.core.search.indices import owner_id
from app.services.job.search.documents import decode_job
from app.services.recommendation import es_live
from app.services.recommendation.es_jobs import _filters, require_job
from app.services.recommendation.es_store import online_store
from app.services.recommendation.es_windows import excluded_ids
from app.services.recommendation.funnel import FunnelCounts
from app.services.recommendation.relevance import occupation_relevance
from app.services.recommendation.rules import expected_hard_ids, recommendation_criteria
from app.services.recommendation.semantic_match import ScopeVote, targets
from app.services.recommendation.windows import LIVE_WINDOW_SIZE, _has_match_inputs
from tools.audit_recommendation_coverage import _exact, _Plan
from tools.audit_recommendation_es import _ids, _snapshot


def _digest(value):
    return hmac.new(
        os.environ["RECOMMENDATION_BENCH_KEY"].encode(),
        str(value).encode(),
        hashlib.sha256,
    ).hexdigest()[:24]


def _scopes(facts):
    """Enumerate every source episode, independent of nearest neighbors, truncation and postings."""
    occupation = facts.occupational_facts
    if occupation:
        for episode in occupation.experiences:
            if episode.historical or episode.kind not in ("work", "project"):
                continue
            src = episode.source
            # No search was run. Neutral tie fields are used only to ask whether
            # any episode is admissible. No evidence or scores are exported.
            yield ScopeVote(
                f"{src.resume_id}/{src.source_type}/{src.record_id}",
                "",
                "experience",
                0,
                0.0,
            )


def _all_pairs(today, people, jobs):
    scopes = {p: tuple(_scopes(f)) for p, (f, _) in people.items()}
    out = {}
    for job, (header, requirements, expansions) in jobs.items():
        criteria = recommendation_criteria(
            requirements, expansions=expansions, header=header
        )
        if not _has_match_inputs(header, criteria):
            continue
        plan = _Plan(
            header, criteria, expected_hard_ids(requirements), set(people), set(), set()
        )
        duration = any(r.needs_duration for r in criteria)
        basic = any(r.needs_basic_facts for r in criteria)
        semantic = targets(header.get("title"))
        hard, standard, extra = [], [], []
        for owner, (facts, basics) in people.items():
            passed, hits, results = _exact(
                today, facts, basics, plan, duration=duration, basic=basic
            )
            if not passed:
                continue
            person = _digest(owner)
            hard.append(person)
            if hits:
                standard.append(person)
            elif semantic and occupation_relevance(
                header, facts, results, semantic=scopes[owner]
            ):
                extra.append(person)
        out[str(job)] = {
            "hard": sorted(hard),
            "standard": sorted(standard),
            "episode": sorted(extra),
        }
    return out


def _reference(settings, store, workers):
    engine = database_engine(settings)
    try:
        day, people, versions, jobs = _snapshot(engine, None)
    finally:
        engine.dispose()
    if day != store.today or people.keys() != versions.keys():
        raise ValueError("Incomplete source snapshot")
    for job, inputs in jobs.items():
        # Compare the published job, including any optional extra header
        # metadata from a newer projection, with exactly this ES edition.
        published = decode_job(require_job(store, job))
        if (
            (set(published[0]) - set(inputs[0]) - {"workplaces"})
            or inputs[1:] != published[1:]
            or any(published[0].get(k) != v for k, v in inputs[0].items())
        ):
            raise ValueError(f"Source/index job mismatch at {job}")
        jobs[job] = published
    indexed = store.client.search(
        index=store.talents,
        size=10000,
        source=False,
        docvalue_fields=["profile_version"],
        track_total_hits=True,
        query=es_live._active(day),
    )["hits"]
    if (
        indexed["total"]["value"] != len(versions)
        or {
            owner_id(h["_id"]): h["fields"]["profile_version"][0]
            for h in indexed["hits"]
        }
        != versions
    ):
        raise ValueError("Source/index roster mismatch")
    return _exhaustive(day, people, jobs, workers)


def _published_reference(store, workers):
    """Read all active published evidence, independent of the retrieval plan."""

    def scan(index, query, **kwargs):
        response = store.client.search(
            index=index,
            query=query,
            size=10000,
            track_total_hits=True,
            allow_partial_search_results=False,
            **kwargs,
        )
        hits = response["hits"]
        if response["timed_out"] or hits["total"]["value"] != len(hits["hits"]):
            raise ValueError("Incomplete published snapshot")
        return hits["hits"]

    jobs = {
        owner_id(h["_id"]): decode_job(require_job(store, owner_id(h["_id"])))
        for h in scan(
            store.jobs,
            {
                "bool": {
                    "filter": [
                        *_filters(store, ""),
                        {"term": {"ready": True}},
                    ]
                }
            },
            source=False,
        )
    }
    roster = scan(
        store.talents,
        es_live._active(store.today),
        source_includes=["talent_id", "profile_version", "generation", "proof_key"],
    )
    people = {}
    for group in itertools.batched(roster, 80):
        pointers = [h["_source"] for h in group]
        for hit, src in zip(group, es_live.read_proofs(store, pointers), strict=True):
            owner = src["talent_id"]
            if owner != owner_id(hit["_id"]) or owner in people:
                raise ValueError("Bad published identity")
            people[owner] = (
                es_live._FACTS.validate_python(src["facts"]),
                es_live.PublishedDemographics(**src["basics"])
                if src.get("basics")
                else None,
            )
    return _exhaustive(store.today, people, jobs, workers)


def _exhaustive(day, people, jobs, workers):
    print(
        "Verified", len(jobs), "jobs and", len(people), "published profiles", flush=True
    )
    with ProcessPoolExecutor(
        max_workers=workers, mp_context=multiprocessing.get_context("spawn")
    ) as pool:
        tasks = [
            pool.submit(_all_pairs, day, people, dict(list(jobs.items())[k::workers]))
            for k in range(workers)
        ]
        return {job: row for t in tasks for job, row in t.result().items()}


def _manifest(store):
    from tools.benchmark_recommendation_es import _read_targets

    return _read_targets(store)


def _stamp(store):
    from tools.audit_vectors import stamp

    state = {}
    for k in ("jobs", "talents", "segments", "experiences", "feedback"):
        idx = getattr(store, k)
        data = store.client.indices.stats(index=idx, metric="docs", level="shards")[
            "indices"
        ]
        state[k] = {
            i: {
                s: [
                    x["seq_no"]["max_seq_no"] for x in shards if x["routing"]["primary"]
                ]
                for s, shards in d["shards"].items()
            }
            for i, d in data.items()
        }
    state["milvus"] = stamp(store.settings)
    return {
        "day": str(store.today),
        "versions": state,
        "check": _digest("audit-whole-v2"),
    }


_HIT_FIELDS = (
    "id",
    "job_segment_id",
    "segment_id",
    "rank",
    "score",
    "query_type",
    "tenant_id",
    "talent_id",
    "profile_version",
    "generation",
    "scope_id",
    "scope_type",
    "input_hash",
    "job_scope_id",
    "job_input_hash",
    "job_generation",
)


def _lane_file(capture):
    """Persist provenance and ordering only. Exclude job and talent text by construction."""
    return {
        job: {
            "digest": record["digest"],
            "generation": record["generation"],
            "counters": record["counters"],
            "rows": [
                [{k: hit[k] for k in _HIT_FIELDS if k in hit} for hit in lane]
                for lane in record["rows"]
            ],
        }
        for job, record in capture.items()
    }


def _load_lanes(settings, lanes):
    """Read the same job texts for an offline replay without issuing a new search."""
    from app.core.vector import VectorStore

    with VectorStore(settings) as vectors:
        for jobs in itertools.batched(lanes, 32):
            queries = {
                (str(row["job_id"]), row["id"], row["input_hash"]): row[
                    "embedding_text"
                ]
                for row in vectors.query("job", 0, list(map(int, jobs)))
                if row["generation"] == lanes[str(row["job_id"])]["generation"]
                and row["model_version"] == settings.dashscope_embedding_model
                and row["embedding_version"] == settings.vector_embedding_version
            }
            for job in jobs:
                for lane in lanes[job]["rows"]:
                    for hit in lane:
                        key = (job, hit["job_segment_id"], hit["job_input_hash"])
                        if key not in queries:
                            raise ValueError("Unavailable job segment during replay")
                        hit["query_text"] = queries[key]
    return lanes


@contextmanager
def _neighbors(store, doc, capture, replay):
    """Diagnostic only. Share one real, complete set of lanes across builds.

    This fixture is upstream of PIT/version/ownership checks. No evidence,
    ranks or verdicts from a prior matcher are supplied to the next one.
    """
    from unittest.mock import patch

    from app.services.recommendation import milvus_live

    if capture is None and replay is None:
        yield
        return
    key = str(doc["job_id"])
    if not doc.get("vector_count"):
        yield
        return
    digest = es_live.fingerprint(
        [
            doc["tenant_id"],
            doc["job_id"],
            doc["generation"],
            doc["proof_key"],
            doc["vector_count"],
            store.settings.dashscope_embedding_model,
            store.settings.vector_embedding_version,
            store.settings.recommendation_vector_max_depth,
        ]
    )
    if capture is not None:
        batch = milvus_live.begin(store.settings, doc)
        stats = FunnelCounts()
        rows = batch.collect(stats, doc)
        if (
            stats.vector_status not in ("ok", "empty")
            or stats.vector_succeeded != stats.vector_queries
        ):
            raise ValueError(f"Incomplete diagnostic search at job {key}")
        record = capture[key] = {
            "digest": digest,
            "generation": doc["generation"],
            "rows": rows,
            "counters": {
                k: getattr(stats, k)
                for k in (
                    "vector_status",
                    "vector_queries",
                    "vector_succeeded",
                    "vector_stop",
                    "vector_expansions",
                )
            },
        }
    else:
        record = replay[key]
        if record["digest"] != digest:
            raise ValueError("Diagnostic search inputs changed")

    def collect(counts, _doc):
        if counts is not None:
            for k, v in record["counters"].items():
                setattr(counts, k, v)
        return record["rows"]

    with patch.object(
        milvus_live,
        "begin",
        return_value=SimpleNamespace(
            start=perf_counter(),
            collect=collect,
        ),
    ):
        yield


def _observe(store, reference, capture=None, replay=None):
    from unittest.mock import patch

    from app.services.recommendation import milvus_live
    from app.services.recommendation.es_startup import _plans

    es_live.registry.preload(store)
    _plans(store)
    if replay is None:
        milvus_live.preconnect(store.settings)
    observed = {}
    for key in sorted(reference, key=int):
        doc = require_job(store, int(key))
        excluded = excluded_ids(store, int(key))
        matcher = es_live._Matcher(store, doc)
        query = es_live.filters(doc, store.today, excluded, criteria=matcher.criteria)
        active = {_digest(p) for p in _ids(store, query["base"])}
        gate = (
            query.get("feasible", query["hard"]) if matcher.compiled else query["hard"]
        )
        passed = {_digest(p) for p in _ids(store, gate)}
        truth = reference[key]
        target = (set(truth["standard"]) | set(truth["episode"])) - {
            _digest(p) for p in excluded
        }
        # Observe the actual plan once, including the vector results from this request.
        recorded = []
        plan = es_live._plan

        def capture_plan(*args, _plan=plan, _recorded=recorded, **kwargs):
            result = _plan(*args, **kwargs)
            _recorded.append(result[0])
            return result

        counts = FunnelCounts()
        with (
            patch.object(es_live, "_plan", capture_plan),
            _neighbors(store, doc, capture, replay),
        ):
            leaders = es_live._leaders(
                store,
                doc,
                counts,
                SimpleNamespace(page_no=1, page_size=LIVE_WINDOW_SIZE),
                matcher=matcher,
            )
        _, _, seats = leaders.selected(counts.qualified)
        if counts.qualified != len(seats):
            raise ValueError(
                "Window truncated; use an unbounded observer for this corpus"
            )
        es_live._complete_page(matcher, seats, counts)
        ranking = [_digest(seat.pointer["talent_id"]) for seat in seats]
        details = [seat.display()["score_detail"] for seat in seats]
        grades = [
            min(
                (
                    hit.get("relevanceGrade") or "-"
                    for hit in detail["occupational_hits"].values()
                ),
                key=lambda grade: "SABC-".index(grade),
                default="-",
            )
            for detail in details
        ]
        repeat = {}
        if capture is not None or replay is not None:
            hot = FunnelCounts()
            with _neighbors(
                store, doc, None, capture if capture is not None else replay
            ):
                again = es_live._leaders(
                    store,
                    doc,
                    hot,
                    SimpleNamespace(page_no=1, page_size=LIVE_WINDOW_SIZE),
                    matcher=matcher,
                )
            _, _, hot_seats = again.selected(hot.qualified)
            es_live._complete_page(matcher, hot_seats, hot)
            if (
                [_digest(s.pointer["talent_id"]) for s in hot_seats] != ranking
                or [s.display()["score_detail"] for s in hot_seats] != details
                or hot.candidates != counts.candidates
            ):
                raise ValueError(f"Repeated result changed at job {key}")
            repeat = {"repeat_checked": hot.checked, "repeat_reused": hot.reused}
        (narrow,) = recorded
        original = narrow if "should" in narrow["bool"] else narrow["bool"]["filter"][0]
        recalled = {_digest(p) for p in _ids(store, original)}
        checked = {_digest(p) for p in _ids(store, narrow)}
        if (
            len(recalled) != counts.candidates
            or len(passed) != counts.hard_pass
            or len(set(ranking)) != counts.qualified
        ):
            raise ValueError(f"Inconsistent stage count at job {key}")
        observed[key] = {
            **repeat,
            "base": len(active),
            "passed": len(passed),
            "prefiltered": sorted(passed),
            "candidate_count": len(recalled),
            "hard_false": len(set(truth["hard"]) & active - passed),
            "target": sorted(target),
            "missing_visibility": sorted(target - active),
            "missing_hard": sorted(target & active - passed),
            "missing_recall": sorted(target & passed - recalled),
            "missing_early": sorted(target & recalled - checked),
            "missing_final": sorted(target & checked - set(ranking)),
            "extra": sorted(set(ranking) - target),
            "ranking": ranking,
            "grades": grades,
            "evidence": [_digest(es_live.fingerprint(detail)) for detail in details],
            "checked": counts.checked,
            "unused_prefetch": getattr(counts, "unused_prefetch", 0),
            "reused": counts.reused,
            "proof_reads": counts.proof_count,
            "early_hard": counts.early_hard_count,
            "early_occupation": counts.early_occupation_count,
            "empty_proven": getattr(counts, "empty_proven", False),
            "hard_invalid": len(recalled - set(truth["hard"])),
            "occupation_invalid": len(recalled & set(truth["hard"]) - target),
            "recalled": sorted(recalled),
            "classified_hard": counts.hard_rejected,
            "classified_occupation": counts.occupation_rejected,
            "eligible_channels": counts.eligible_channels,
            "channels": counts.channels,
            "exclusive": counts.exclusive,
            "semantic_verified": counts.semantic_verified,
            "status": counts.vector_status,
            "queries": counts.vector_queries,
            "success": counts.vector_succeeded,
            "expansions": getattr(counts, "vector_expansions", 0),
            "stop": getattr(counts, "vector_stop", None),
        }
    return observed


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--reference", type=Path, required=True)
    parser.add_argument("--output", type=Path)
    parser.add_argument("--workers", type=int, default=3)
    parser.add_argument(
        "--published-reference",
        action="store_true",
        help="Build reference from all published evidence instead of matching SQL editions",
    )
    neighbors = parser.add_mutually_exclusive_group()
    neighbors.add_argument(
        "--record-lanes",
        type=Path,
        help="Private local diagnostic file containing raw source identifiers. Remove after replay.",
    )
    neighbors.add_argument(
        "--replay-lanes",
        type=Path,
        help="Private local diagnostic input. Never use for timing.",
    )
    parser.add_argument("--manifest", type=Path)
    parser.add_argument(
        "--job-mode",
        choices=("published", "copy"),
        default="published",
        help="Use an isolated copy of the published job index",
    )
    args = parser.parse_args()
    if (args.record_lanes or args.replay_lanes) and not args.output:
        parser.error("Use --output with diagnostic lanes")
    if args.workers < 1:
        parser.error("Use at least one worker")
    if args.job_mode != "published" and not args.output:
        parser.error("Build the reference on the original published jobs")
    if (args.output or args.reference).exists():
        parser.error("Output exists; use a fresh path")
    s = Settings()
    local = {"127.0.0.1", "localhost", "::1"}
    if (
        s.require_database_url().host not in local
        or urlsplit(s.elasticsearch_url).hostname not in local
        or (
            s.recommendation_vector_enabled
            and urlsplit(s.milvus_uri).hostname not in local
        )
    ):
        parser.error("Use local ES, MySQL and Milvus")
    if len(os.environ.get("RECOMMENDATION_BENCH_KEY", "")) < 24:
        parser.error(
            "Use a private random RECOMMENDATION_BENCH_KEY of at least 24 characters"
        )
    reference = json.loads(args.reference.read_text()) if args.output else None
    with online_store(s) as store:
        sources = (
            json.loads(args.manifest.read_text())
            if args.manifest
            else reference["sources"]
            if reference
            else _manifest(store)
        )
        for k in ("jobs", "talents", "segments", "experiences"):
            setattr(store, k, sources[k])
        stamp = _stamp(store)
        if not args.output:
            result = {
                "stamp": stamp,
                "sources": sources,
                "source": "published" if args.published_reference else "sql",
                "jobs": _published_reference(store, args.workers)
                if args.published_reference
                else _reference(s, store, args.workers),
            }
            path = args.reference
        else:
            from tools.recall_job_fixture import job_fixture

            if stamp != reference["stamp"] or sources != reference["sources"]:
                raise ValueError("Inconsistent snapshot or key")
            with job_fixture(store, reference["jobs"], args.job_mode) as fixture:
                copied = _stamp(store)
                capture = {} if args.record_lanes else None
                replay = None
                if args.record_lanes or args.replay_lanes:
                    if (
                        not s.recommendation_vector_enabled
                        or s.recommendation_vector_backend != "milvus"
                    ):
                        parser.error("Diagnostic lanes require Milvus")
                    if args.replay_lanes:
                        with gzip.open(args.replay_lanes, "rt") as stream:
                            data = json.load(stream)
                        if data["stamp"] != stamp:
                            raise ValueError("Inconsistent diagnostic snapshot")
                        replay = _load_lanes(s, data["lanes"])
                result = {
                    "stamp": stamp,
                    "sources": sources,
                    "fixture": fixture,
                    "jobs": _observe(store, reference["jobs"], capture, replay),
                    "mode": "fixed"
                    if capture is not None or replay is not None
                    else "live",
                }
                if _stamp(store) != copied:
                    raise ValueError("Fixture changed during audit")
            if capture is not None:
                # Contains private source identifiers. Do not commit or publish.
                fd = os.open(
                    args.record_lanes, os.O_WRONLY | os.O_CREAT | os.O_EXCL, 0o600
                )
                with (
                    os.fdopen(fd, "wb") as raw,
                    gzip.open(raw, "wt", compresslevel=1) as stream,
                ):
                    json.dump({"stamp": stamp, "lanes": _lane_file(capture)}, stream)
            path = args.output
        result["timeout_ms"] = s.recommendation_vector_timeout_ms
        if stamp != _stamp(store):
            raise ValueError("Publication changed during audit")
        fd = os.open(path, os.O_WRONLY | os.O_CREAT | os.O_EXCL, 0o600)
        with os.fdopen(fd, "w", encoding="utf-8") as f:
            json.dump(result, f, sort_keys=True)
        print(len(result["jobs"]), "audited jobs")


if __name__ == "__main__":
    main()
