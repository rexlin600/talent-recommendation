"""Exact live ordering, evidence editions and an opt-in isolated two-shard test."""

import os
import random
import unittest
from datetime import date, timedelta
from time import perf_counter
from types import SimpleNamespace
from unittest.mock import patch
from urllib.parse import urlsplit
from uuid import uuid4

from elasticsearch.helpers import bulk

from app.common.enums.job_enums import JobStatus
from app.core.config import Settings
from app.core.search.connection import create_elasticsearch
from app.exception.errors import BusinessError
from app.services.job.search.documents import JOB_MAPPING
from app.services.recommendation import es_live, es_rank
from app.services.recommendation.es_evidence import (
    LIGHT_FIELDS,
    consistent,
    fingerprint,
    read_proofs,
    split_talent,
)
from app.services.recommendation.es_rank import MISS, Checked, Checks, Leaders
from app.services.recommendation.es_store import RecommendationStore
from app.services.recommendation.es_windows import FEEDBACK_MAPPING, WINDOW_MAPPING
from app.services.recommendation.funnel import FunnelCounts
from app.services.recommendation.job_fit import Criterion
from app.services.recommendation.occupational_index import (
    OCCUPATIONAL_INDEX_VERSION,
    posting_tokens,
    query_tokens,
)
from app.services.recommendation.rules import match_order
from app.services.search.es_sync import _mapping
from app.services.talent.search.documents import _FACTS, TALENT_MAPPING


def candidate(owner, preferred=(0, 0, 0), bonus=(0, 0, 0), score=0):
    return {
        "talent_id": owner,
        "recall_score": score,
        "score_detail": {"preferred_hits": list(preferred), "tag_hits": list(bonus)},
    }


class ExactRankTests(unittest.TestCase):
    def test_ties_keep_all_lower_order_tiebreakers_and_current_score(self):
        top = Leaders(1, 1)
        self.assertFalse(top.dominated([], []))
        first = candidate(2, (0, 1, 0), (0, 0, 1))
        check = Checked.pack(first)
        top.offer(first, check, 0)
        self.assertTrue(top.dominated([0], [100]))
        self.assertTrue(top.dominated([1], [0]))
        self.assertFalse(top.dominated([1], [1]))
        self.assertFalse(top.dominated([2], [0]))
        for row, score, winner in (
            (candidate(1, (0, 1, 0), (0, 0, 1)), 0, 1),
            (first, 0.1, 2),
            (candidate(3, (1, 0, 0), (0, 0, 1)), 0, 3),
        ):
            top.offer(row, Checked.pack(row), score)
            self.assertEqual(top.selected(3)[2][0].pointer["talent_id"], winner)
        view = check.unpack(0.5)
        view["score_detail"]["preferred_hits"][0] = 999
        self.assertEqual(check.unpack(0.25), first | {"recall_score": 0.25})

    def test_exact_reference_equals_merged_pruned_slices_even_beyond_window(self):
        rng = random.Random(951)
        rows = [
            candidate(
                i,
                [rng.randrange(3) for _ in range(3)],
                [rng.randrange(2) for _ in range(3)],
                rng.choice([0, 0.02, 0.03]),
            )
            for i in range(1, 1032)
        ]
        expected = sorted(rows, key=match_order)[:500]
        rng.shuffle(rows)
        for page in (1, 3, 13, 14, 999):
            with self.subTest(page=page):
                top = Leaders(page, 37)
                pruned = 0
                for shard in range(4):
                    part = Leaders(page, 37)
                    for item in rows[shard::4]:
                        detail = item["score_detail"]
                        if part.dominated(detail["preferred_hits"], detail["tag_hits"]):
                            pruned += 1
                            continue
                        part.offer(item, Checked.pack(item), item["recall_score"])
                    top.merge(part)
                total, actual_page, seats = top.selected(len(rows))
                self.assertEqual((total, actual_page), (500, min(page, 14)))
                start = (actual_page - 1) * 37
                self.assertEqual(
                    [s.pointer for s in seats], expected[start : start + 37]
                )
                if page == 1:
                    self.assertGreater(pruned, 0)
        self.assertEqual(Leaders(99, 20).selected(0), (0, 1, []))

    def test_positive_and_negative_memo_entries_expire_and_evict_by_recency(self):
        cache = Checks(lifetime=5)
        with patch.object(es_rank, "monotonic", return_value=10) as now:
            cache.put(None, "hard")
            self.assertIs(cache.get(None), MISS)
            self.assertEqual(cache.used, 0)
            cache.put("a", "hard")
            cache.put("b", "occupation")
            cache.limit = cache.used
            self.assertEqual(cache.get("a"), "hard")
            cache.put("c", "occupation")
            self.assertIs(cache.get("b"), MISS)
            self.assertEqual(cache.get("c"), "occupation")
            check = Checked.pack(candidate(4))
            cache.put("a", check)
            self.assertIs(cache.get("a"), check)
            self.assertIs(cache.get("c"), MISS)
            self.assertLessEqual(cache.used, cache.limit)
            now.return_value = 15
            self.assertIs(cache.get("a"), MISS)
            self.assertEqual(cache.used, 0)
            cache.limit = 1
            cache.put("huge", check)
            self.assertIs(cache.get("huge"), MISS)


def document(owner, *, title="销售岗", duty=None):
    episode = {
        "kind": "work",
        "source": {
            "resume_id": str(owner),
            "revision": 1,
            "source_type": "resume_work_experience",
            "record_id": str(owner),
        },
        "historical": False,
        "position": title,
        "responsibilities": duty,
        "industries": [],
        "skills": [],
    }
    facts = {
        "occupational_facts": {
            "experiences": [episode],
            "credentials": [],
            "industry_durations": [],
            "job_intent_options": [],
        },
        "feature_groups": [],
        "facet_version": 1,
        "lexicon_version": 1,
        "total_work_months": 12,
        "work_evidence": [],
    }
    terms = posting_tokens(_FACTS.validate_python(facts))
    return {
        "tenant_id": 0,
        "talent_id": owner,
        "active": True,
        "profile_version": 1,
        "generation": 1,
        "index_version": OCCUPATIONAL_INDEX_VERSION,
        "facts": facts,
        "basics": None,
        "card": {"display_name": "测试", "profile_summary": {}},
        **{k + "_tokens": sorted(v) for k, v in terms.items()},
    }


class EvidenceTests(unittest.TestCase):
    def setUp(self):
        self.enterContext(patch.object(es_live, "memo", Checks()))

    def test_independent_stage_rejection_only_applies_to_identical_rule_and_day(self):
        store = SimpleNamespace(talents="t", today=date(2026, 12, 13))
        # Missing stage evidence is eligible. Exercise the negative memo with
        # two independent, source-backed exclusions on the same current person.
        source = document(1)
        source["facts"]["occupational_facts"]["experiences"][0].update(
            ongoing=True, employment_type=3
        )
        source["facts"]["stage_facts"] = {
            "observed_on": store.today.isoformat(),
            "claims": [
                {
                    "stage": "在校生",
                    "year": store.today.year,
                    "evidence": {
                        "resume_id": "1",
                        "record_id": "1",
                        "revision": 1,
                        "source_type": "resume_education",
                        "snippet": "在读",
                    },
                }
            ],
        }
        light, proof = split_talent(source)
        pointer = light | {
            "channels": {"position"},
            "supplemental": False,
            "fallback": False,
        }

        def run(job, text):
            rule = Criterion(
                text,
                True,
                text,
                "candidate_stage",
                requirement_id=str(job),
                term_id=str(job + 10),
                tier="hard",
            )
            with patch.object(es_live, "recommendation_criteria", return_value=[rule]):
                matcher = es_live._Matcher(
                    store,
                    {
                        "job_id": job,
                        "header": {"title": "销售岗"},
                        "requirements": [],
                        "expansions": [],
                    },
                )
            counts = FunnelCounts()
            with patch.object(
                es_live, "read_proofs", side_effect=lambda _, ps: [proof] * len(ps)
            ):
                list(matcher.process([(pointer, 0)], counts, Leaders(1, 10)))
            self.assertEqual(counts.hard_rejected, 1)
            self.assertEqual(counts.hard_reasons, {text: 1})
            return counts.checked, counts.reused

        self.assertEqual(run(1, "不接受实习生"), (1, 0))
        self.assertEqual(run(2, "不接受实习生"), (0, 1))
        self.assertEqual(run(3, "不接受在校生"), (1, 0))
        store.today += timedelta(days=1)
        self.assertEqual(run(1, "不接受实习生"), (1, 0))

    def test_qualified_bound_is_rechecked_when_page_expands(self):
        store = SimpleNamespace(talents="t", today=date(2026, 12, 13))
        matcher = es_live._Matcher(
            store,
            {
                "job_id": 9,
                "header": {"title": "销售岗"},
                "requirements": [],
                "expansions": [],
            },
        )
        light, proof = split_talent(document(2))
        p = light | {"channels": {"position"}, "supplemental": False, "fallback": False}
        winner = candidate(1, (1, 0, 0))
        # A preference only breaks ties within the same occupational strength.
        winner["score_detail"]["occupational_hits"] = matcher.verify(proof, None)[
            "score_detail"
        ]["occupational_hits"]
        for page, expected in ((1, (1, 1)), (1, (0, 1)), (2, (1, 0)), (2, (0, 0))):
            top, counts = Leaders(page, 1), FunnelCounts()
            top.offer(winner, Checked.pack(winner), 0)
            with patch.object(
                es_live, "read_proofs", side_effect=lambda _, ps: [proof] * len(ps)
            ):
                list(matcher.process([(p, 0)], counts, top))
            self.assertEqual((counts.checked, counts.pruned), expected)
            self.assertEqual(counts.qualified, 1)
            if page == 2:
                self.assertEqual(top.selected(2)[2][0].pointer["talent_id"], 2)

    def test_channel_attribution_counts_people_once_and_preserves_raw_sources(self):
        examples = (
            (["business"], {"industry"}, False, True),
            (["industry"], {"industry"}, False, True),
            (["industry", "business"], {"industry"}, False, True),
            (["lexical_proof", "skill_hint", "lexical"], {"lexical"}, True, True),
            (["skill_hint"], {"lexical"}, True, False),
            (["skill", "vector"], {"skill", "vector"}, True, True),
            (["vector", "fallback"], {"vector"}, False, True),
            (
                ["work_content", "lexical_proof"],
                {"work_content", "lexical"},
                False,
                True,
            ),
        )
        shards = (FunnelCounts(), FunnelCounts())
        for owner, (raw, channels, additional, accepted) in enumerate(examples, 1):
            counts = shards[owner % 2]
            pointer = es_live._pointer(
                {"_id": f"0:{owner}", "matched_queries": raw}, counts
            )
            self.assertEqual(pointer["channels"], channels)
            self.assertEqual(pointer["supplemental"], additional)
            self.assertEqual(pointer["recall_channels"], sorted(raw))
            if accepted:
                es_live._accepted(counts, pointer)
        combined = FunnelCounts()
        for counts in shards:
            es_live._merge_counts(combined, counts)
        result = combined.result(perf_counter())
        self.assertEqual((result.candidate_count, result.qualified_count), (8, 7))
        self.assertEqual(
            (result.supplemental_count, result.supplemental_qualified), (3, 2)
        )
        self.assertEqual(
            (
                result.business_count,
                result.direct_industry_count,
                result.industry_count,
            ),
            (2, 2, 3),
        )
        self.assertEqual((result.skill_hint_count, result.lexical_count), (2, 3))
        self.assertEqual(result.skill_hint_qualified, 1)
        self.assertEqual(result.exclusive_channels, {"industry": 3, "lexical": 1})
        self.assertEqual(
            result.eligible_channels,
            {"industry": 3, "lexical": 2, "skill": 1, "vector": 2, "work_content": 1},
        )

    def test_republication_without_version_change_still_invalidates_proofs(self):
        doc = document(1, duty="会员卡销售") | {"kb_evidence": {"source": "test"}}
        light, evidence = split_talent(doc)
        self.assertNotIn("facts", light)
        self.assertNotIn("kb_evidence", light)
        self.assertIn("card", light)
        self.assertNotIn("card", evidence)
        self.assertEqual(evidence["practices"][0]["roles"], ["销售"])
        self.assertEqual(consistent(evidence, light), evidence)
        self.assertEqual(fingerprint(doc), fingerprint(dict(reversed(doc.items()))))
        for edited in (
            doc | {"kb_evidence": {"source": "changed"}},
            doc | {"generation": 2},
            doc | {"facts": document(1, duty="前台接待")["facts"]},
        ):
            updated, proof = split_talent(edited)
            self.assertNotEqual(updated["proof_key"], light["proof_key"])
            with self.assertRaises(BusinessError):
                consistent(proof, light)
        for change in ({"tenant_id": 1}, {"talent_id": 2}, {"profile_version": 2}):
            with self.assertRaises(BusinessError):
                consistent(evidence | change, light)

    def test_single_read_of_primary_documents_checks_every_evidence_digest(self):
        pointers, documents = [], {}
        for owner in (1, 2):
            light, proof = split_talent(document(owner))
            pointers.append(light)
            documents[str(owner)] = light | proof
        store = SimpleNamespace(talents="talents")
        with patch(
            "app.services.recommendation.es_evidence._mget",
            side_effect=[
                documents,
                {},
                {"1": documents["1"], "2": documents["2"] | {"proof_key": "stale"}},
            ],
        ) as read:
            self.assertEqual(read_proofs(store, pointers), list(documents.values()))
            self.assertEqual(read.call_count, 1)
            self.assertEqual(read.call_args.args[1], store.talents)
            for _ in range(2):
                with self.assertRaises(BusinessError):
                    read_proofs(store, pointers)


@unittest.skipUnless(
    os.environ.get("RECOMMENDATION_ES_TEST") == "1", "Needs local Elasticsearch"
)
class TwoShardPITTests(unittest.TestCase):
    def setUp(self):
        prefix = "test_rec_plan_b_" + uuid4().hex
        settings = Settings(
            recommendation_es_prefix=prefix,
            recommendation_vector_enabled=False,
            recommendation_funnel_enabled=True,
        )
        self.assertIn(
            urlsplit(settings.elasticsearch_url).hostname,
            {"localhost", "127.0.0.1", "::1"},
        )
        client = self.enterContext(create_elasticsearch(settings))
        self.enterContext(patch.object(es_live, "memo", Checks()))
        store = self.store = RecommendationStore(client, settings)
        for index, mapping in (
            (store.jobs, JOB_MAPPING),
            (
                store.talents,
                _mapping(
                    TALENT_MAPPING,
                    practices={"type": "object", "enabled": False},
                    **LIGHT_FIELDS,
                ),
            ),
            (store.feedback, FEEDBACK_MAPPING),
            (store.windows, WINDOW_MAPPING),
        ):
            self.assertTrue(index.startswith(prefix + "_"))
            client.indices.create(
                index=index,
                mappings=mapping,
                settings={
                    "number_of_shards": 2 if index == store.talents else 1,
                    "number_of_replicas": 0,
                },
            )
            self.addCleanup(client.indices.delete, index=index)

    def test_two_shard_pit_all_pages_feedback_and_501st_refill_equal_full_sort(self):
        self._check_refill(current=False)

    def test_two_shard_pruning_and_late_evidence_preserve_the_501st_refill(self):
        self._check_refill(current=True)

    def _check_refill(self, *, current):
        store = self.store
        header = {"title": "销售岗"}
        job = {
            "job_id": 8,
            "tenant_id": 0,
            "status": JobStatus.RECRUITING,
            "ready": True,
            "facts_token": 1,
            "portrait_token": "test",
            "title": header["title"],
            "index_version": OCCUPATIONAL_INDEX_VERSION,
            "header": header,
            "facet_version": 1,
            "lexicon_version": 1,
            "criteria": {"hard": [], "preferred": [], "bonus": []},
            "requirements": [],
            "expansions": [],
            "query_tokens": {k: sorted(v) for k, v in query_tokens(header, []).items()},
            "lexical_terms": [],
            "concepts": [],
            "skill_refs": ["demo"],
            "boosts": {},
        }
        store.client.index(index=store.jobs, id="0:8", document=job, refresh=True)
        actions = []
        for owner in range(502, 0, -1):
            if owner == 502:
                doc = document(owner, title="前台") | {"skills": ["demo"]}
            elif owner == 501:
                doc = document(owner, title="店员", duty="会员卡销售")
            else:
                doc = document(owner)
                if owner == 500:
                    doc["skills"] = ["demo"]
            light, evidence = split_talent(doc, store.today if current else None)
            actions.append(
                {
                    "_index": store.talents,
                    "_id": f"0:{owner}",
                    "_source": light | evidence,
                }
            )
        bulk(store.client, actions, refresh=True)
        # Disable the funnel so a missed posting cannot also mask a reference row.
        reference_store = RecommendationStore(
            store.client,
            store.settings.model_copy(update={"recommendation_funnel_enabled": False}),
        )
        reference_store.today = store.today
        reference = sorted(
            es_live.evaluate(reference_store, job, FunnelCounts()), key=match_order
        )
        expected = [row["talent_id"] for row in reference]
        self.assertEqual(expected, [500, *range(1, 500), 501])

        def page(number):
            return es_live.live_page(
                store, 8, SimpleNamespace(page_no=number, page_size=50)
            )

        with patch.object(es_live, "_scan", wraps=es_live._scan) as scan:
            first = page(1)
            self.assertCountEqual(
                [call.kwargs.get("partition") for call in scan.call_args_list],
                [{"id": 0, "max": 2}, {"id": 1, "max": 2}],
            )
        self.assertEqual(
            (first.funnel.base_count, first.funnel.qualified_count), (502, 501)
        )
        self.assertEqual(first.funnel.occupation_rejected, 1)
        if current:
            self.assertEqual(first.funnel.early_occupation_count, 1)
            self.assertEqual(first.funnel.rank_input_count, 501)
            self.assertEqual(first.funnel.proof_count, 0)
            self.assertEqual(first.funnel.eligible_channels["skill"], 1)
            self.assertIn("scan", first.funnel.search_ms)
            self.assertIn("ranking", first.funnel.phase_ms)
            self.assertIn("window_write", first.funnel.phase_ms)
        self.assertEqual(
            (first.funnel.supplemental_count, first.funnel.supplemental_qualified),
            (2, 1),
        )
        pages = [first, *(page(i) for i in range(2, 11))]
        self.assertTrue(all(p.total == 500 for p in pages))
        self.assertEqual(
            [int(c.talent_id) for p in pages for c in p.items], expected[:500]
        )
        self.assertEqual(pages[-1].funnel.reused_count, 501 if current else 502)
        self.assertEqual(pages[-1].funnel.supplemental_qualified, 1)
        store.client.index(
            index=store.feedback,
            id="0:8:500",
            refresh=True,
            document={"tenant_id": 0, "job_id": 8, "talent_id": 500, "verdict": 1},
        )
        self.assertEqual([int(c.talent_id) for c in page(1).items], expected[1:51])
        last = page(99)
        self.assertEqual((last.page_no, last.total), (10, 500))
        self.assertEqual([int(c.talent_id) for c in last.items], expected[-50:])
        # An evidence-only revision must invalidate a cached negative verdict.
        light, proof = split_talent(
            document(502) | {"skills": ["demo"]}, store.today if current else None
        )
        store.client.index(
            index=store.talents, id="0:502", document=light | proof, refresh=True
        )
        recovered = page(1)
        self.assertEqual(recovered.items[0].talent_id, "502")
        # A prepared card can be memoized, but even on a memo hit the
        # real-time window read must revalidate the published digest.
        self.assertEqual(recovered.funnel.proof_count, 0 if current else 1)
        self.assertEqual(recovered.funnel.checked_count, 1)
        self.assertEqual(recovered.funnel.reused_count, 500)
