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
        limit=BUDGET["base"],
        requirements=[requirement] if requirement else [],
        status="completed",
    )
    request.hits = {
        i: {"rank": n, "proof_key": f"proof-{i}", "score": 1 / n}
        for n, i in enumerate(owners, 1)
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
            "items": [
                {"tier": "core", "requirement_id": "core1", "points": 30},
                {"tier": "core", "requirement_id": "core2", "points": points - 30},
                row | {"points": 100 - points},
            ],
        },
    }


def judgment(state="supported"):
    return {
        "state": state,
        "material": "complete",
        "evidence_refs": [{"scope_key": "x"}],
    }


def batch_of(*requests):
    people = parallel_search.combine(requests)
    for entry in people.values():
        entry["qualification"] = "confirmed"
        entry["decision"] = {
            "status": "eligible",
            "items": {
                "core1": judgment(),
                "core2": judgment(),
                "1": judgment("unknown"),
            },
        }
    return {"people": people, "requests": [r.report() for r in requests]}


class RankingContracts(TestCase):
    def test_duty_status_never_drops_a_qualified_candidate_even_at_zero_points(self):
        from app.services.recommendation.decision import decide

        data = batch_of(query("B2", [1, 2, 3, 4, 5, 6, 7]))
        people = data["people"]
        policy = document()["score_policy"]
        plan = {"checks": policy["items"], "key_groups": {}}
        # One positive, unknown, contradiction, missing material, qualification
        # conflict, explicitly allowed missing gate, and no traceable source.
        for owner, example in enumerate(
            [
                judgment(),
                judgment("unknown"),
                judgment("gap"),
                judgment() | {"material": "missing"},
                judgment(),
                judgment("conflict"),
                judgment() | {"evidence_refs": []},
            ],
            1,
        ):
            findings = {
                "core1": example,
                "core2": judgment("gap" if owner == 3 else "unknown"),
                "1": judgment("unknown"),
            }
            people[owner]["decision"] = decide(plan, findings)
        people[5]["qualification"] = "conflict"
        people[6]["qualification"] = "allowed_unknown"
        ranked, stats = parallel_funnel.aggregate(data, document())
        self.assertEqual(set(ranked), {1, 2, 3, 4, 6, 7})
        self.assertEqual(ranked[0], 1)
        self.assertEqual(ranked[-1], 3)
        f = stats.overall
        self.assertEqual((f.verified, f.recommended, f.zero_score), (6, 6, 5))
        self.assertEqual((f.supported_core, f.single_core, f.unproven_core), (1, 1, 5))
        self.assertEqual(people[4]["decision"]["status"], "incomplete")
        self.assertEqual(people[3]["decision"]["status"], "mismatch")

    def test_equal_score_prefers_independent_records_then_route_ranks_not_repeated_quotes(
        self,
    ):
        data = batch_of(query("C2", [1, 2, 3]), query("D2", [2]))
        people = data["people"]
        for identifier in (1, 2, 3):
            items = people[identifier]["decision"]["items"]
            items["core2"] = judgment("unknown")
            items["core1"]["evidence_refs"] += [
                {"scope_key": "y" if identifier == 3 else "x"}
            ] * 3
        policy = document()["score_policy"]
        self.assertEqual(parallel_funnel.order(people, policy), [3, 2, 1])
        self.assertEqual(
            parallel_funnel.duty_support(policy, people[3]["decision"]), (1, 2, 0)
        )
        self.assertEqual(
            parallel_funnel.duty_support(policy, people[1]["decision"]), (1, 1, 0)
        )

    def test_budget_for_two_thousand_jobs_counts_all_boundary_probes(self):
        from app.services.recommendation.plan import WINDOW_SIZE

        jobs = 2000
        probe = BUDGET["base"] + 1
        self.assertEqual(jobs * len(ROUTES) * BUDGET["base"], 2_400_000)
        self.assertEqual(jobs * WINDOW_SIZE, 400_000)
        es = len(set(ROUTES) - {"D1", "D2"}) + BUDGET["max_extra_requests"]
        self.assertEqual(jobs * es * probe, 4_824_000)
        vector = 1 + BUDGET["max_semantic_queries"]
        self.assertEqual(vector * (probe + BUDGET["max_depth"]), 1_803)

    def test_b2_scene_can_boost_once_but_cannot_admit_a_person_on_its_own(self):
        job = {
            "actions": ["开发"],
            "key_actions": [{"action": "开发", "objects": ["经销商"]}],
            "business_codes": ["milk"],
            "business": ["母婴门店", "奶粉"],
        }
        self.assertIsNone(
            parallel_queries._activity(dict(job, actions=[], key_actions=[]))
        )
        activity = parallel_queries._activity(job)["nested"]["query"]["bool"]
        self.assertEqual(len(activity["must"]), 1)
        key, scene = [b["constant_score"]["boost"] for b in activity["should"]]
        self.assertEqual((key, scene), (1.5, 0.75))
        self.assertGreater(4.5 + key, 3 + key + scene)

    def test_d1_repeated_owners_cannot_crowd_out_rare_queries(self):
        tasks = [
            query("D1", range(1, 202), requirement="10"),
            query("D1", [1, 2, 301], requirement="11", index=1),
            query("D1", [1, 2, 301, 302], requirement="12", index=2),
        ]
        probe = parallel_search._round_robin(tasks, 200)
        self.assertEqual(len(probe), 201)
        people = parallel_search.combine(tasks)
        self.assertEqual(len(people), 200)
        self.assertEqual(set(people), {*range(1, 199), 301, 302})
        self.assertEqual(probe[-1], 199)
        self.assertEqual(len(people[301]["hits"]), 2)
        self.assertTrue(tasks[0].truncated)

    def test_promotion_after_global_limit_weight_change_and_exclusion(self):
        # Each lane stays within its positive limit. More than 200 people pass globally.
        data = batch_of(
            *[
                query(route, range(n * 100 + 1, n * 100 + 101))
                for n, route in enumerate(ROUTES[:6])
            ]
        )
        person = data["people"][600]
        person["decision"] = {
            "status": "eligible",
            "items": {
                "core1": judgment(),
                "core2": judgment("unknown"),
                "1": judgment(),
            },
        }
        ranked, first = parallel_funnel.aggregate(data, document(90))
        self.assertEqual((len(ranked), ranked[-1]), (600, 600))
        self.assertEqual(
            (first.overall.decision_pass, first.overall.recommended), (600, 200)
        )
        self.assertEqual(sum(r.recommended for r in first.routes), 200)
        tail = ranked[200]
        after, refill = parallel_funnel.aggregate(
            data, document(90), excluded=[ranked[0]]
        )
        self.assertEqual(after[:200], ranked[1:201])
        self.assertEqual(after[199], tail)
        self.assertEqual(
            (refill.overall.distinct, refill.overall.recommended), (599, 200)
        )
        changed, last = parallel_funnel.aggregate(data, document(60))
        self.assertEqual(changed[0], 600)
        self.assertEqual(last.overall.recommended, 200)
        self.assertEqual(last.overall.reserve, 400)
        self.assertEqual(sum(x.exclusive_selected for x in last.routes), 200)
        self.assertEqual(len(data["people"]), 600)
        self.assertEqual(
            parallel_funnel.points(document(60)["score_policy"], person["decision"])[0],
            70,
        )

    def test_overlaps_group_union_disjoint_exits_and_global_added(self):
        data = batch_of(
            query("C2", [1, 2, 3, 4, 5]),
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
        people[5]["decision"]["status"] = "mismatch"
        people[6]["decision"]["status"] = "review"
        people[7]["decision"]["items"]["1"]["state"] = "supported"
        for owner, reason in [(8, "failed"), (9, "unfinished")]:
            del people[owner]["decision"]
            people[owner]["error"] = reason
        order, funnel = parallel_funnel.aggregate(data, document())
        self.assertEqual(order, [7, 4, 6, 5])
        row = funnel.overall
        self.assertEqual(
            (row.hits, row.distinct, row.qualified, row.decision_pass, row.recommended),
            (17, 9, 6, 2, 4),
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
        self.assertEqual((funnel.groups[1].distinct, funnel.groups[2].distinct), (6, 6))
        self.assertEqual(
            (funnel.routes[4].distinct, funnel.routes[4].added_count), (5, 3)
        )
        self.assertEqual(funnel.routes[4].recommended, 2)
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

    def test_semantic_probe_only_deepens_for_duplicates_unbound_hits_or_boundary_ties(
        self,
    ):
        from concurrent.futures import ThreadPoolExecutor
        from types import SimpleNamespace
        from unittest.mock import patch

        from app.services.recommendation import parallel_vector as vector

        cfg = SimpleNamespace(
            recommendation_vector_enabled=True,
            recommendation_vector_max_depth=400,
            recommendation_query_timeout_ms=5000,
        )
        store = SimpleNamespace(settings=cfg, today=date.today())

        def run(ids, *, tie=False, revoked=0):
            seen = []

            def search(_domain, _vectors, **kwargs):
                depth = kwargs["limit"]
                seen.append(depth)
                self.assertLessEqual(kwargs["timeout"], 2)
                self.assertEqual(kwargs["conditions"], {"qualification": True})
                return [
                    [
                        {
                            "resume_id": rid,
                            "rank": n,
                            "id": str(n),
                            "scope_type": "work",
                            "experience_id": n,
                            "score": 1.0 if tie else 1.0 - n / 1000,
                        }
                        for n, rid in enumerate(ids[:depth], 1)
                    ]
                ]

            def lookup(rids):
                return [
                    {"talent_id": i, "proof_key": str(i), "source_resume_ids": [i]}
                    for i in rids
                    if i != revoked
                ]

            q = parallel_queries.Query(
                route="D2", query_id="test", limit=200, semantic="负责渠道维护"
            )
            with (
                ThreadPoolExecutor(max_workers=2) as pool,
                patch.object(
                    vector, "job_conditions", return_value={"qualification": True}
                ),
                patch.object(
                    vector.milvus_live,
                    "_resources",
                    return_value=(SimpleNamespace(search=search), pool),
                ),
                patch.object(
                    vector.milvus_live,
                    "current_hit",
                    side_effect=lambda cfg, h, d: {"scope_id": h["id"]},
                ),
                patch.object(vector, "_temporary", return_value=[1.0]),
            ):
                task = vector.Batch(store, {}, [q], "test")
                task.collect(lookup)
            self.assertEqual(q.status, "completed", q.reason)
            return seen, q, parallel_search.combine([q])

        unique = list(range(1, 231))
        calls, q, people = run(unique)
        self.assertEqual(calls, [201])
        self.assertEqual(list(people), unique[:200])
        self.assertEqual(q.boundary["status"], "observed")
        self.assertFalse(q.boundary["tied"])

        calls, q, people = run([1] * 31 + list(range(2, 201)))
        self.assertEqual(calls, [201, 400])
        self.assertEqual(len(people), 200)
        self.assertEqual(q.depth, 230)
        self.assertEqual(len(q.hits[1]["scope_keys"]), 31)
        self.assertEqual(q.hits[1]["score"], 0.999)
        self.assertEqual(q.boundary["status"], "exhausted")
        calls, q, people = run(unique, revoked=25)
        self.assertNotIn(25, people)
        self.assertIn(201, people)
        self.assertEqual(calls, [201, 400])
        self.assertEqual(q.unbound, 1)
        calls, q, people = run(list(range(1, 451)), tie=True)
        self.assertEqual(calls, [201, 400])
        self.assertEqual(q.boundary["status"], "depth_limit")
        self.assertTrue(q.boundary["tied"])
        self.assertEqual(len(people), 200)

    def test_skill_group_and_quote_weights_cannot_cross_priority_bands(self):
        for count in range(1, 65):
            groups = [[f"skill-{i}"] for i in range(count)]
            expression = parallel_queries._skills([*groups, groups[0]])
            bands = expression["bool"]["should"]
            self.assertEqual(len(bands), count)
            for branch in bands:
                maximum = branch["dis_max"]
                self.assertEqual(maximum["tie_breaker"], 0)
                practice, tag = [
                    c["constant_score"]["boost"] for c in maximum["queries"]
                ]
                self.assertGreater(practice, count * tag)
                self.assertEqual((practice, tag), (count + 1, 1))
        item = {
            "phrases": ["市场营销"],
            "same_record": True,
            "sections": ["education"],
            "operator": "any",
            "fully_structured": True,
            "predicates": [
                {"path": "educations", "key": "major_name", "values": ["市场营销"]}
            ],
        }
        job = {
            "actions": ["开发"],
            "skills": ["sales"],
            "industries": ["milk"],
            "titles": ["销售"],
            "aliases": [],
            "nearby": [],
            "key_actions": [{"action": "开发", "objects": ["客户"]}],
        }
        body = parallel_queries._supplement(item, job, date.today())["bool"]

        def points(node):
            return [
                hit["constant_score"]["boost"] for hit in node["dis_max"]["queries"]
            ]

        self.assertEqual(points(body["must"][0]), [8, 4, 0])
        self.assertEqual(points(body["must"][1]), [3, 2, 1])
        script = body["should"][0]["script_score"]["script"]["source"]
        self.assertEqual(script, "0.5 * _score / (1.0 + _score)")
        for value in (0, 1, 1e3, 1e8):
            small = 0.5 * value / (1 + value)
            self.assertLess(3 + small, 4 + 1)
            self.assertLess(4 + 3 + small, 8 + 1)
            self.assertLess(2 + small, 3)

    def test_condition_lists_rotate_without_awarding_more_than_one_rank_per_lane(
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
        self.assertEqual(len(people), 200)
        self.assertGreater(len(set(base.hits) & people.keys()), 25)
        self.assertTrue(all(len(set(q.hits) & people.keys()) > 25 for q in extra))
        self.assertTrue(any(q.truncated for q in [base, *extra]))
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
        base = query("C2", [2])
        data = batch_of(base, failed, skipped, query("D1", [1], requirement="1"))
        _, funnel = parallel_funnel.aggregate(data, document())
        self.assertTrue(funnel.partial_reasons)
        self.assertTrue(all(r.exclusive_selected is None for r in funnel.routes))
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
