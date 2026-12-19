"""The active SQL window is authoritative. A cache flush never changes its order."""

from datetime import datetime, timedelta
from datetime import time as day_time
from time import time
from uuid import uuid4

from redis.exceptions import RedisError

from app.common.constants.database_constants import DATABASE_TIME_ZONE
from app.dao.recommendation.windows import StaleRun, WindowDAO
from app.exception.errors import BusinessError
from app.services.recommendation import run_cache
from app.services.recommendation.parallel_funnel import (
    DISPLAY_LIMIT,
    points,
    score_detail,
)
from app.services.recommendation.plan import digest


def _now():
    return datetime.now(DATABASE_TIME_ZONE).replace(tzinfo=None)


def _expires(doc):
    dates = []
    if doc.get("valid_until"):
        instant = datetime.fromisoformat(doc["valid_until"])
        dates.append(
            instant.astimezone(DATABASE_TIME_ZONE).replace(tzinfo=None)
            if instant.tzinfo
            else instant
        )
    if run_cache.time_sensitive(doc):
        dates.append(datetime.combine(_now().date() + timedelta(days=1), day_time.min))
    return min(dates, default=None)


def _safe(hard):
    # Do not persist the original passage, biography or private fields in a match.
    keys = (
        "requirement_id",
        "requirement",
        "state",
        "required",
        "allow_unknown",
        "tier",
        "priority",
        "use",
        "use_rank",
    )
    return [
        {
            **{k: row[k] for k in keys if k in row},
            "observation": "已核对资格"
            if row["state"] == "supported"
            else "按本岗设置允许缺值",
        }
        for row in hard
    ]


def _items(doc, batch, actor, valid_until):
    members, results, display = [], [], []
    policy = doc["score_policy"]
    ranks = {person: n for n, person in enumerate(batch["ordered"], 1)}
    for owner, person in batch["people"].items():
        rank = ranks.get(owner)
        position = rank if rank and rank <= DISPLAY_LIMIT else None
        verdict = person.get("decision")
        summary = {
            k: person[k]
            for k in (
                "proof_key",
                "evidence_version",
                "qualification",
                "ranks",
                "recall_tie",
                "error",
                "check_digest",
            )
            if k in person
        }
        status = (
            "incomplete"
            if person["qualification"] == "invalid"
            else "review"
            if person["qualification"] == "insufficient"
            else "excluded"
        )
        if verdict:
            status = {
                "eligible": "eligible" if position else "reserve",
                "mismatch": "gap",
                "incomplete": "incomplete",
                "review": "review",
            }[verdict["status"]]
            judgment = {
                **summary,
                "profile_version": person["profile_version"],
                "hard": _safe(person["hard"]),
                "decision": verdict,
            }
            # Route ranks and query hits always belong to the new run.
            for k in ("ranks", "recall_tie", "proof_key"):
                judgment.pop(k, None)
            if status == "incomplete" or any(
                item["material"] != "complete" for item in verdict["items"].values()
            ):
                summary.update(judgment)
            else:
                key = bytes.fromhex(person["check_digest"])
                score = score_detail(policy, verdict, person["qualification"])
                results.append(
                    {
                        "job_id": doc["job_id"],
                        "talent_id": owner,
                        "job_facts_token": doc["facts_token"],
                        "job_portrait_token": doc["portrait_token"],
                        "profile_version": person["profile_version"],
                        "model_version": doc["rules_version"],
                        "facet_version": doc.get("facet_version"),
                        "lexicon_version": doc.get("lexicon_version"),
                        "assessed_on": _now().date(),
                        "valid_until": valid_until,
                        "calc_key": bytes.fromhex(
                            digest(
                                [key.hex(), policy["version"], policy["policy_digest"]]
                            )
                        ),
                        "check_digest": key,
                        "policy_version": policy["version"],
                        "score": score["total"],
                        "score_detail": {
                            "judgment": judgment,
                            "earned": {
                                k: score[k]
                                for k in (
                                    "match_earned",
                                    "preferred_earned",
                                    "bonus_earned",
                                    "total",
                                )
                            },
                        },
                        "reason_summary": verdict["reason"],
                        "created_by": actor,
                        "updated_by": actor,
                    }
                )
            if status in {"review", "incomplete"}:
                groups = set(verdict["open_groups"])
                open_items = [
                    i
                    for i in policy["items"]
                    if str((i.get("check") or {}).get("key_group")) in groups
                ]
                summary.update(
                    gaps=len(groups),
                    has_evidence=int(
                        any(
                            verdict["items"][i["requirement_id"]]["evidence_refs"]
                            for i in open_items
                        )
                    ),
                    open_points=sum(i["points"] for i in open_items),
                )
            if position:
                display.append(
                    [
                        position,
                        owner,
                        *points(policy, verdict),
                        verdict["status"],
                        sorted(
                            (k, v["state"], v["material"])
                            for k, v in verdict["items"].items()
                        ),
                    ]
                )
        members.append(
            {
                "talent_id": owner,
                "profile_version": person.get("profile_version"),
                "decision": status,
                "full_rank": rank,
                "position": position,
                "recall_score": 0,
                "evidence_digest": bytes.fromhex(person["check_digest"])
                if person.get("check_digest")
                else None,
                "route_hits": person["hits"],
                "check_summary": summary,
            }
        )
    return (
        members,
        results,
        bytes.fromhex(
            digest(
                [sorted(display), batch["complete"], sorted(batch.get("warnings", ()))]
            )
        ),
    )


def _entry(row):
    return {
        **row["check_summary"],
        **((row["score_detail"] or {}).get("judgment") or {}),
        "hits": row["route_hits"],
        "match_id": row["match_id"],
        "profile_version": row["profile_version"],
    }


class Materialized:
    def __init__(self, store, engine, doc):
        self.doc, self.store, self.settings = doc, store, store.settings
        self.scope = run_cache.scope_of(store.settings)
        self.dao = WindowDAO(engine, bytes.fromhex(self.scope), doc)

    def current_id(self):
        return self.dao.active_id()

    def active(self, run_id):
        row = self.dao.lookup(run_id)
        return bool(
            row
            and (
                row["active_slot"]
                or row["run_state"] == "running"
                and row["lease_until"] > _now()
            )
        )

    def status(self, run_id):
        row = self.dao.lookup(run_id)
        if not row:
            return None
        state = row["progress"]["state"]
        if row["run_state"] in ("superseded", "replaced"):
            state["progress"].update(status="invalid", stage="该批次已替换")
        if state["progress"]["status"] == "running" and state["deadline"] < time():
            state["progress"].update(
                status="failed", stage="核实任务已超时，将排队重试"
            )
        return state

    def usable(self, excluded):
        row = self.dao.lookup(check_job=True)
        if not row or row["valid_until"] and row["valid_until"] <= _now():
            return None
        meta = row["progress"]
        deps = run_cache.dependencies(
            self.store, self.doc, meta["deps"]["roster"], excluded
        )
        if meta["read_version"] != deps["read_version"]:
            return None
        return row

    def claim(self, deps, request_id=None, *, batch_key=None, attempts=0):
        run_id = (
            digest([self.scope, self.doc["job_id"], request_id])[:32]
            if request_id
            else uuid4().hex
        )
        seconds = self.settings.recommendation_batch_seconds
        data = {
            "state": {
                "signature": deps["signature"],
                "deadline": time() + seconds + 30,
                "progress": {
                    "run_id": run_id,
                    "status": "running",
                    "stage": "三组六路并行检索",
                    "started_at": run_cache.now(),
                    "finished_at": None,
                    "completed": 0,
                    "total": 0,
                    "reused": 0,
                },
            },
            "actor": self.settings.resume_actor,
            "deps": deps,
            "limit": DISPLAY_LIMIT,
            "batch_key": batch_key,
            "attempts": attempts,
            "attempt_progress": deps.get("progress"),
            "source_key": self.doc.get("source_key"),
        }
        result = self.dao.claim(
            data, run_id, seconds=seconds, manual=request_id is not None
        )
        if not result or result[0]["signature"] != deps["signature"]:
            raise run_cache.conflict()
        return result

    def update(self, state, **values):
        state["progress"].update(**values)
        if "status" in values and values["status"] != "running":
            state["progress"]["finished_at"] = run_cache.now()
        self.dao.update(state, state["progress"])

    def load_decisions(self, keys):
        result = {}
        try:
            with run_cache.connect(self.settings, self.doc["job_id"]) as fast:
                result = fast.load_decisions(keys)
        except (BusinessError, RedisError):
            pass
        result.update(
            self.dao.outcomes({i: k for i, k in keys.items() if i not in result})
        )
        return result

    def current(self):
        row = self.dao.lookup()
        if (
            not row
            or not row["scan_complete"]
            or row["valid_until"]
            and row["valid_until"] <= _now()
        ):
            return None
        return self.batch(row["request_key"], row=row)

    def batch(self, run_id, *, request=None, row=None, review=False):
        if not row:
            row = self.dao.lookup(run_id)
        if not row or not row["active_slot"] or row["request_key"] != run_id:
            return None
        info = row["progress"]
        size = request.page_size if request else None
        start = (
            (min(request.page_no, 1 + max(0, info["count"] - 1) // size) - 1) * size
            if request
            else None
        )
        if review:
            start = request.offset
        page = self.dao.read_members(row["id"], start=start, size=size, review=review)
        people = {r["talent_id"]: _entry(r) for r in page}
        return {
            **row["route_stats"],
            **{
                k: info[k]
                for k in ("deps", "complete", "generated_at", "reused", "elapsed_ms")
            },
            "people": people,
            "run_id": run_id,
            "warnings": row["missing_parts"] or [],
            "ordered": [r["talent_id"] for r in page if r["full_rank"]],
            "content_rev": row["content_rev"],
            "last_searched_at": info.get("last_searched_at"),
            "covered_progress": info.get("covered_progress"),
            "recall_covered": info.get("recall_covered"),
            "page_start": start,
            "count": info["count"],
        }

    def commit(self, state, batch, decisions):
        run_id = batch["run_id"]
        if state["deadline"] < time():
            self.update(state, status="failed", stage="核实已超时")
            return False
        expiry = _expires(self.doc)
        rows, results, content = _items(
            self.doc, batch, self.settings.resume_actor, expiry
        )
        meta = {
            k: batch[k]
            for k in (
                "deps",
                "complete",
                "generated_at",
                "reused",
                "elapsed_ms",
                "warnings",
                "project_count_version",
            )
        }
        complete = batch["complete"]
        current = self.dao.lookup()
        previous = current["progress"] if current else {}
        covered = (
            batch.get("covered_progress", batch["deps"].get("progress"))
            if complete
            else previous.get("covered_progress")
        )
        meta.update(
            count=min(len(batch["ordered"]), DISPLAY_LIMIT),
            route_stats={k: batch.get(k) for k in ("coverage", "funnel", "requests")},
            read_version=batch["deps"]["read_version"],
            last_searched_at=batch.get("previous_search") or batch["generated_at"],
            covered_progress=covered,
            recall_covered=batch.get("recall_covered")
            or {
                q["query_id"]: covered
                for q in batch["requests"]
                if q["status"] == "completed"
            },
        )
        state["progress"].update(
            finished_at=batch["generated_at"],
            stage="核实完成"
            if complete
            else (
                "，".join(batch["funnel"].get("partial_reasons", ()))
                or "本次为部分推荐结果"
            ),
            status="completed" if complete else "partial",
        )
        try:
            published = self.dao.publish(
                run_id, state, meta, rows, results, content, expiry
            )
        except StaleRun as exc:
            raise run_cache.conflict() from exc
        if published and decisions:
            try:
                with (
                    run_cache.connect(self.settings, self.doc["job_id"]) as fast,
                    fast.redis.pipeline(transaction=False) as tx,
                ):
                    for key, result in decisions.items():
                        clean = {**result, "hard": _safe(result["hard"])}
                        tx.set(
                            fast._key("decision", key),
                            run_cache._encode(clean),
                            ex=fast.ttl,
                        )
                    tx.execute()
            except (BusinessError, RedisError):
                pass
        return published
