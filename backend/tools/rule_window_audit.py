"""Compare evidence rules with the active local window, without creating a run."""

from collections import Counter

from app.services.recommendation import decision, parallel_funnel
from app.services.recommendation.es_jobs import require_job
from app.services.recommendation.es_live import _active
from app.services.recommendation.materialized import Materialized
from app.services.recommendation.parallel_pages import _excluded
from app.services.recommendation.parallel_search import checked, snapshot
from app.services.recommendation.parallel_verification import Verifier
from app.services.recommendation.plan import criteria, valid_plan
from tools.profile_recommendation_rules import _ready_jobs

MAX_PAIRS = 50_000


def count_keywords(counts, unit):
    """One job or episode. Never count a directory association as a sourced sector."""
    counts["total"] += 1
    position = bool(unit.get("position_keywords"))
    action = bool(unit.get("position_action_keywords"))
    industry = bool(unit.get("industry_keywords"))
    directory = bool(unit.get("position_industry_codes"))
    skill = bool(unit.get("skill_keywords"))
    counts["position"] += int(position)
    counts["action"] += int(action)
    counts["position_or_action"] += int(position or action)
    counts["industry"] += int(industry)
    counts["directory_only"] += int(directory and not industry)
    counts["industry_missing"] += int(not (industry or directory))
    counts["skill"] += int(skill)
    counts["with_source_tags"] += int(
        any(item["basis"] == "source_tag" for item in unit.get("occupation_basis", ()))
    )
    empty = not (position or action or industry or directory or skill)
    counts["empty"] += int(empty)
    # Do not equate absence of a description with an extraction failure.
    if empty:
        has_description = any(
            unit.get(k)
            for k in (
                "title",
                "duties",
                "position",
                "role",
                "activities",
                "outcomes",
                "environment",
                "business",
                "context",
            )
        )
        counts["unmatched_description" if has_description else "no_description"] += 1


def _duty_evidence(scored_core, critical, findings):
    """Count people with evidence once per job. Never include the source text."""
    supported = {
        key
        for key in scored_core
        if findings[key]["state"] == "supported"
        and findings[key]["material"] == "complete"
        and findings[key]["evidence_refs"]
    }
    if supported & critical:
        return "key_evidence"
    return "nonkey_evidence_only" if supported else "no_core_evidence"


def _people(store, pit):
    """One snapshot and one read per profile. Don't fetch cards or original files."""
    after = None
    while True:
        page = checked(
            store.client.search(
                pit=pit,
                query=_active(store.today),
                size=40,
                sort=["_shard_doc"],
                search_after=after,
                source_excludes=[
                    "source_content",
                    "experiences.source_content",
                    "roster_publication",
                    "sync_meta",
                    "card",
                    "basic.display_name",
                    "portrait.summary_text",
                ],
                allow_partial_search_results=False,
            )
        )
        pit["id"] = page.get("pit_id", pit["id"])
        hits = page["hits"]["hits"]
        if not hits:
            return
        for hit in hits:
            yield hit["_source"]
        after = hits[-1]["sort"]


class _Comparison:
    def __init__(self, engine, store, doc, roster):
        self.doc = doc
        self.store = store
        self.excluded = _excluded(store, doc["job_id"])
        self.cache = Materialized(store, engine, doc)
        row = self.cache.usable(self.excluded)
        if (
            not row
            or not row["progress"]["complete"]
            or row["progress"]["deps"]["roster"] != roster
        ):
            raise StaleWindow
        self.window = row["id"]
        self.routes = row["route_stats"]["funnel"]["routes"]
        self.published = row["progress"]["count"]
        self.members = {
            r["talent_id"]: r for r in self.cache.dao.read_members(self.window)
        }
        self.verifier = Verifier(doc, *criteria(doc), store.today)
        self.scored_core = {
            item["requirement_id"]
            for item in doc["score_policy"]["items"]
            if item["tier"] == "core" and item["points"] > 0
        }
        self.critical = {
            key
            for group in doc["execution_plan"]["key_groups"].values()
            for key in group
        }
        self.stats = Counter(
            recalled=len(self.members),
            recommended=self.published,
            qualified=0,
            allowed_unknown=0,
            qualified_recalled=0,
            qualified_outside_recall=0,
            key_evidence=0,
            nonkey_evidence_only=0,
            no_core_evidence=0,
            review_recalled=0,
            review=0,
            eligible=0,
            eligible_outside_recall=0,
            scored=0,
            zero_score=0,
            single_core=0,
            positive_outside_recall=0,
            window_mismatches=0,
        )
        self.eligible = {}
        self.seen = set()

    def visit(self, person):
        owner = person["talent_id"]
        if owner in self.excluded:
            self.stats["feedback_or_withdrawal"] += 1
            return
        entry = {"document": person}
        findings = self.verifier.verify(entry)
        gate = entry["qualification"]
        member = self.members.get(owner)
        if member:
            self.seen.add(owner)
            if member["check_summary"]["qualification"] != gate:
                self.stats["window_mismatches"] += 1
        if gate not in parallel_funnel.PASSED:
            self.stats[gate] += 1
            expected = {"insufficient": "review", "conflict": "excluded"}.get(gate)
            if member and member["decision"] != expected:
                self.stats["window_mismatches"] += 1
            return
        self.stats["qualified"] += 1
        self.stats["allowed_unknown"] += int(gate == "allowed_unknown")
        self.stats["qualified_recalled"] += int(member is not None)
        self.stats["qualified_outside_recall"] += int(member is None)
        evidence = _duty_evidence(self.scored_core, self.critical, findings)
        self.stats[evidence] += 1
        if member:
            self.stats[evidence + "_recalled"] += 1
        result = decision.decide(self.doc["execution_plan"], findings)
        status = result["status"]
        self.stats[status] += 1
        policy = self.doc["score_policy"]
        total, core, preferred, bonus = parallel_funnel.points(policy, result)
        if member:
            self.stats["scored"] += 1
            self.stats["zero_score"] += int(total == 0)
            self.stats["single_core"] += int(
                parallel_funnel.duty_support(policy, result)[0] == 1
            )
            self.stats["review_recalled"] += int(status == "review")
            if member["decision"] in ("eligible", "reserve"):
                actual = "eligible"
            else:
                actual = (
                    "mismatch" if member["decision"] == "gap" else member["decision"]
                )
            if (
                actual != status
                or member["profile_version"] != person["profile_version"]
            ):
                self.stats["window_mismatches"] += 1
            earned = (member["score_detail"] or {}).get("earned")
            if earned or all(
                item["material"] == "complete" for item in findings.values()
            ):
                if earned != {
                    "total": total,
                    "match_earned": core,
                    "preferred_earned": preferred,
                    "bonus_earned": bonus,
                }:
                    self.stats["window_mismatches"] += 1
            elif member["check_summary"].get("decision") != result:
                self.stats["window_mismatches"] += 1
            self.eligible[owner] = {
                "qualification": gate,
                "decision": result,
                "recall_tie": person["recall_tie"],
                # A query rank differs from the rank after merging a route.
                "ranks": member["check_summary"]["ranks"],
            }
        else:
            self.stats["eligible_outside_recall"] += int(status == "eligible")
            self.stats["positive_outside_recall"] += int(total > 0)

    def finish(self):
        row = self.cache.usable(_excluded(self.store, self.doc["job_id"]))
        if not row or row["id"] != self.window:
            raise StaleWindow
        ordered = parallel_funnel.order(self.eligible, self.doc["score_policy"])
        ranks = {owner: n for n, owner in enumerate(ordered, 1)}
        self.stats["window_mismatches"] += int(
            min(len(ordered), parallel_funnel.DISPLAY_LIMIT) != self.published
        )
        for owner, member in self.members.items():
            rank = ranks.get(owner)
            position = rank if rank and rank <= parallel_funnel.DISPLAY_LIMIT else None
            if (
                owner not in self.seen
                or member["position"] != position
                or member["full_rank"] != rank
                or (
                    rank
                    and self.eligible[owner]["decision"]["status"] == "eligible"
                    and member["decision"] != ("eligible" if position else "reserve")
                )
            ):
                self.stats["window_mismatches"] += 1
        return self.stats


class StaleWindow(RuntimeError):
    """A missing, expired or superseded window cannot support a comparison."""


class PairBudgetExceeded(ValueError):
    """Choose a single job or a smaller local dataset."""


def compare(engine, store, job_id=None):
    with snapshot(store) as (pit, roster):
        count = checked(
            store.client.search(
                pit=pit,
                query=_active(store.today),
                size=0,
                track_total_hits=True,
                allow_partial_search_results=False,
            )
        )
        pit["id"] = count.get("pit_id", pit["id"])
        population = count["hits"]["total"]["value"]
        jobs = []
        for jid in [job_id] if job_id is not None else _ready_jobs(store):
            jobs.append(jid)
            if len(jobs) * max(population, 1) > MAX_PAIRS:
                raise PairBudgetExceeded
        if not jobs:
            raise StaleWindow
        audits = {}
        coverage = {k: Counter() for k in ("job", "work", "project")}
        routes = {}
        for jid in jobs:
            doc = require_job(store, jid)
            if not valid_plan(doc):
                raise StaleWindow
            audits[jid] = _Comparison(engine, store, doc, roster)
            count_keywords(coverage["job"], doc)
            for route in audits[jid].routes:
                counts = routes.setdefault(route["id"], Counter())
                counts[route["status"]] += 1
                counts["jobs_with_hits"] += int(bool(route["distinct"]))
                for k in (
                    "distinct",
                    "exclusive",
                    "qualified",
                    "verified",
                    "single_core",
                    "zero_score",
                    "recommended",
                ):
                    counts[k] += route.get(k, 0)
        seen = set()
        for person in _people(store, pit):
            if person["talent_id"] in seen:
                raise StaleWindow
            seen.add(person["talent_id"])
            for unit in person.get("experiences", ()):
                if unit["kind"] in ("work", "project") and not (
                    unit.get("matching") or {}
                ).get("historical"):
                    count_keywords(coverage[unit["kind"]], unit)
            for audit in audits.values():
                audit.visit(person)
        if len(seen) != population:
            raise StaleWindow
        results = {jid: audit.finish() for jid, audit in audits.items()}
    with snapshot(store) as (_, current):
        if current != roster:
            raise StaleWindow
    totals = Counter()
    for result in results.values():
        totals.update(result)
    return {
        "people": population,
        "pairs": population * len(jobs),
        "keyword_coverage": coverage,
        "routes": routes,
        "jobs": results,
        "totals": totals,
    }, not (
        totals["window_mismatches"]
        or totals["eligible_outside_recall"]
        or totals["positive_outside_recall"]
        or totals["invalid"]
    )
