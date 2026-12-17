"""Public counts, quotas and ordering when lanes overlap or a request is absent."""

from datetime import date
from unittest import TestCase

from app.services.recommendation import (
    parallel_funnel,
    parallel_queries,
    parallel_search,
)
from app.services.recommendation.plan import BUDGET, ROUTES


def query(route, owners, *, requirement=None, index=0):
    request = parallel_queries.Query(
        route=route,
        query_id=f"{route}-{index}",
        limit=BUDGET["extra" if requirement else "base"],
        requirements=[requirement] if requirement else [],
        status="completed",
    )
    request.hits = {
        i: {"rank": n, "proof_key": f"proof-{i}"} for n, i in enumerate(owners, 1)
    }
    request.depth = len(request.hits)
    return request


def document(points=70):
    row = {
        "label": "指定工作经历",
        "tier": "preferred",
        "requirement_id": "1",
        "enabled": True,
        "use_gate": False,
        "use_rank": True,
    }
    return {
        "execution_plan": {"condition_routes": [row]},
        "score_policy": {
            "match_points": points,
            "items": [row | {"points": 100 - points}],
        },
    }


def batch_of(*requests):
    people = parallel_search.combine(requests)
    for entry in people.values():
        entry["qualification"] = "confirmed"
        entry["decision"] = {
            "grade": "full",
            "items": {"1": {"state": "unknown"}},
        }
    return {"people": people, "requests": [r.report() for r in requests]}


class RankingContracts(TestCase):
    def test_promotion_after_global_limit_weight_change_and_exclusion(self):
        # Each lane stays within its positive limit. More than 500 people pass globally.
        data = batch_of(
            *[
                query(route, range(n * 100 + 1, n * 100 + 101))
                for n, route in enumerate(ROUTES[:6])
            ]
        )
        person = data["people"][600]
        person["decision"] = {
            "grade": "partial",
            "items": {"1": {"state": "supported"}},
        }
        ranked, first = parallel_funnel.aggregate(data, document(90))
        self.assertEqual((len(ranked), ranked[-1]), (600, 600))
        self.assertEqual(
            (first.overall.decision_pass, first.overall.recommended), (600, 500)
        )
        self.assertEqual(sum(r.recommended for r in first.routes), 500)
        tail = ranked[500]
        after, refill = parallel_funnel.aggregate(
            data, document(90), excluded=[ranked[0]]
        )
        self.assertEqual(after[:500], ranked[1:501])
        self.assertEqual(after[499], tail)
        self.assertEqual(
            (refill.overall.distinct, refill.overall.recommended), (599, 500)
        )
        changed, last = parallel_funnel.aggregate(data, document(60))
        self.assertEqual(changed[0], 600)
        self.assertEqual(last.overall.recommended, 500)
        self.assertEqual(len(data["people"]), 600)
        self.assertEqual(
            parallel_funnel.points(document(60)["score_policy"], person["decision"])[0],
            7600,
        )

    def test_overlaps_group_union_disjoint_exits_and_global_added(self):
        data = batch_of(
            query("B1", [1, 2, 3, 4, 5]),
            query("B2", [2, 3, 6]),
            query("D1", [1, 3]),
            query("D1", [3, 4, 7, 8], requirement="1", index=1),
            query("D2", [4, 7, 8, 9], requirement="1", index=1),
        )
        people = data["people"]
        for owner, state in [
            (1, "conflict"),
            (2, "invalid"),
            (3, "insufficient"),
            (4, "allowed_unknown"),
        ]:
            people[owner]["qualification"] = state
            if owner != 4:
                del people[owner]["decision"]
        people[5]["decision"]["grade"] = "no_match"
        people[6]["decision"]["grade"] = "insufficient"
        people[7]["decision"]["items"]["1"]["state"] = "supported"
        for owner, reason in [(8, "failed"), (9, "unfinished")]:
            del people[owner]["decision"]
            people[owner]["error"] = reason
        order, funnel = parallel_funnel.aggregate(data, document())
        self.assertEqual(order, [7, 4])
        row = funnel.overall
        self.assertEqual(
            (row.hits, row.distinct, row.qualified, row.decision_pass, row.recommended),
            (17, 9, 6, 2, 2),
        )
        self.assertEqual(
            (row.confirmed, row.allowed_unknown, row.failed, row.unfinished),
            (5, 1, 1, 1),
        )
        self.assertEqual(
            (row.extra_count, row.global_added, row.final_added), (5, 3, 1)
        )
        self.assertEqual(
            (
                row.mismatch,
                row.missing_core,
                row.insufficient,
                row.invalid,
                row.conflict,
            ),
            (1, 1, 1, 1, 1),
        )
        self.assertEqual((funnel.groups[1].distinct, funnel.groups[3].distinct), (6, 6))
        self.assertEqual(
            (funnel.routes[6].distinct, funnel.routes[6].added_count), (5, 3)
        )
        self.assertEqual(funnel.routes[6].recommended, 2)
        self.assertEqual(len(people[3]["hits"]), 4)
        self.assertEqual(len(people[3]["ranks"]), 3)
        self.assertEqual(
            [
                (c.hits, c.overlap, c.global_added, c.supported, c.unknown)
                for c in funnel.condition_queries
            ],
            [(4, 2, 2, 1, 1), (4, 1, 3, 1, 1)],
        )
        self.assertEqual(row.status, "partial")

    def test_extra_quota_cannot_displace_base_or_award_more_than_one_rank_per_lane(
        self,
    ):
        base = query("D1", range(1, 101))
        extra = [
            query(
                "D1",
                [1, *range(101 + 29 * i, 130 + 29 * i)],
                requirement="1",
                index=i + 1,
            )
            for i in range(6)
        ]
        data = batch_of(base, *extra)
        people = data["people"]
        self.assertTrue(set(base.hits) <= set(people))
        self.assertEqual(len(people), 100 + BUDGET["extra_per_route"])
        self.assertTrue(any(q.truncated for q in extra))
        self.assertEqual(people[1]["ranks"], {"D1": 1})
        self.assertEqual(len(people[1]["hits"]), 7)
        extra[0].hits[1]["proof_key"] = "other publication"
        with self.assertRaises(parallel_search.IncompleteSearch):
            parallel_search.combine([base, *extra])

    def test_failed_request_suppresses_comparison_and_skips_are_not_zero(self):
        failed = query("B2", [])
        failed.fail("检索失败")
        skipped = query("A1", [])
        skipped.skip("行业未确认")
        base = query("B1", [2])
        data = batch_of(base, failed, skipped, query("D1", [1], requirement="1"))
        _, funnel = parallel_funnel.aggregate(data, document())
        self.assertTrue(funnel.partial_reasons)
        self.assertTrue(funnel.comparison_reason)
        self.assertIsNone(funnel.overall.global_added)
        self.assertIsNone(funnel.condition_queries[0].global_added)
        self.assertEqual(funnel.routes[0].status, "skipped")
        self.assertIsNone(funnel.requests[2].hit_count)
        self.assertIsNone(funnel.requests[1].hit_count)

    def test_unrestricted_empty_plan_never_falls_back_to_scanning_talents(self):
        baseline = {
            key: []
            for key in (
                "titles",
                "roles",
                "aliases",
                "nearby",
                "functions",
                "function_codes",
                "industries",
                "actions",
                "work_tokens",
                "practice_refs",
                "business",
                "business_codes",
                "business_refs",
                "skills",
                "terms",
            )
        }
        doc = {"execution_plan": {"baseline": baseline, "condition_routes": []}}
        tasks = parallel_queries.requests(doc, date.today())
        self.assertEqual([q.route for q in tasks], list(ROUTES))
        self.assertTrue(all(q.status == "skipped" and not q.body for q in tasks))
        baseline["actions"] = ["搭建直营网点"]
        tasks = parallel_queries.requests(doc, date.today())
        for q in tasks:
            if q.status == "ready":
                self.assertLessEqual(q.limit, BUDGET["base"])
                self.assertNotIn("match_all", str(q.body))
        self.assertEqual([q.route for q in tasks if q.status == "ready"], ["B2"])
