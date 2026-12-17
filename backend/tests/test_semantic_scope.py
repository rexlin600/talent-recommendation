"""Independent semantic admissions require a current, individually cited work action."""

import unittest
from unittest.mock import Mock

from app.services.recommendation.compiled_match import MatchPlan, prepare_facts
from app.services.recommendation.relevance import occupation_relevance
from app.services.recommendation.semantic_match import ScopeVote, scope_votes
from tests.test_compiled_match import SECTOR, TODAY, person
from tests.test_recommendation_experience_proof import work

JOB = {"title": "分拣员"}
VOTE = ScopeVote("1/resume_work_experience/1", "分拣员", "position", 1, 0.87)


class SemanticScopeTests(unittest.TestCase):
    def test_current_scope_admitted_by_both_verifiers_without_relying_on_label(self):
        facts = person(work(role="电商拣货员", responsibilities="负责订单扫描上架"))
        baseline = occupation_relevance(JOB, facts, [])
        self.assertFalse(baseline)
        actual = occupation_relevance(JOB, facts, [], semantic=(VOTE,))
        self.assertEqual(actual["experience"].semantic_origin, "position")
        self.assertIn("订单扫描上架", actual["experience"].evidence.snippet)
        plan = MatchPlan(JOB, [], set())
        pkt = prepare_facts(facts)
        self.assertEqual(plan.evaluate(pkt, None, TODAY, semantic=(VOTE,))[2], actual)
        self.assertEqual(plan.evaluate(pkt, None, TODAY)[0], "occupation")
        self.assertEqual(
            MatchPlan(JOB, [SECTOR], {"3"}).evaluate(
                pkt, None, TODAY, semantic=(VOTE,)
            )[0],
            "hard",
        )

    def test_cross_record_unowned_and_wrong_object_cannot_prove_an_action(self):
        for f in [
            person(
                work(1, role="电商拣货员"), work(2, responsibilities="负责订单上架")
            ),
            person(
                work(1, role="电商运营"),
                work(2, responsibilities="本人负责商品分拣入库"),
            ),
            person(work(responsibilities="同事负责商品分拣入库")),
            person(work(responsibilities="没有货物分拣经验")),
            person(work(responsibilities="负责分拣机维修，了解仓库物流")),
            person(work(responsibilities="培训商品分拣员上架")),
        ]:
            self.assertFalse(occupation_relevance(JOB, f, [], semantic=(VOTE,)))
        prop = {"title": "资产招商"}
        self.assertFalse(
            occupation_relevance(
                prop,
                person(work(role="医药招商", responsibilities="负责医药招商加盟")),
                [],
                semantic=(VOTE,),
            )
        )
        bad_model = Mock()
        bad_model.score.side_effect = TimeoutError
        self.assertTrue(
            occupation_relevance(
                prop,
                person(work(role="物业管理", responsibilities="为商铺招租")),
                [],
                semantic=(VOTE,),
                local_model=bad_model,
            )
        )

    def test_on_the_job_action_and_object_must_survive_the_grade_gate(self):
        from app.services.recommendation.semantic_match import verify_episode

        for title, text, invalid in (
            ("银行客诉客服", "跟进处理信用卡投诉", "处理电商退货投诉"),
            ("银行客诉客服", "受理信用卡投诉", "开发银行客户投诉处理系统"),
            ("银行客诉客服", "跟进处理信用卡投诉", "银行客服系统用于处理客户投诉"),
            ("工单管理", "分派客服投诉工单", "负责开发客服工单处理系统"),
            ("综合维修工", "负责配电箱故障排查", "联系师傅维修空调"),
            ("党建宣传岗", "组织主题党日活动", "参加主题党日活动"),
            ("产品经理", "编写产品需求文档", "协助编写产品需求文档"),
            ("工单管理", "分派客服投诉工单", "处理施工单"),
            ("BI", "搭建经营看板", "查看经营看板"),
        ):
            with self.subTest(job=title):
                vote = ScopeVote(VOTE.scope, title, "position", 1, 0.9)
                model = Mock()
                model.score.side_effect = TimeoutError
                hit = verify_episode(
                    title, [work(responsibilities=text)], [vote], None, model=model
                )
                self.assertIsNotNone(hit)
                model.score.assert_called_once()
                self.assertIsNone(
                    verify_episode(
                        title,
                        [work(responsibilities=invalid)],
                        [vote],
                        None,
                        model=model,
                    )
                )
                model.score.assert_called_once()
                actual = occupation_relevance(
                    {"title": title},
                    person(work(responsibilities=text)),
                    [],
                    semantic=(vote,),
                )
                self.assertTrue(actual)
                self.assertIn(
                    next(iter(actual.values())).relevance_grade, ("S", "A", "B")
                )

    def test_outage_recovery_has_no_vector_credit_and_no_cached_verdict(self):
        from types import SimpleNamespace
        from unittest.mock import patch

        from app.services.recommendation import es_live
        from app.services.recommendation.semantic_match import RecallScores, TextScope

        profile = person(work(role="电商拣货员", responsibilities="负责订单扫描上架"))
        packet = SimpleNamespace(prepared=prepare_facts(profile))
        engine = Mock()
        roster = SimpleNamespace(owners=[7], pointers=[{}], engine=engine)
        scores = RecallScores({}, {})
        routes = {"lexical": [2]}
        store = SimpleNamespace(talents="local")
        with patch.object(es_live, "typed_packet", return_value=packet) as decode:
            for n in (0, 129):
                engine.mask.return_value = (1 << n) - 1
                es_live._recover_text(store, "分拣员", roster, {}, scores, routes)
                decode.assert_not_called()
            engine.mask.return_value = 1
            es_live._recover_text(store, "分拣员", roster, {}, scores, routes)
        self.assertEqual(routes, {"lexical": [2, 7]})
        self.assertEqual(dict(scores), {})
        self.assertIsInstance(scores.scopes[7][0], TextScope)
        p = {"semantic": scores.scopes[7], "proof_key": "confirmed"}
        self.assertIsNone(es_live._Matcher._ordinary_key(None, p))
        plan = MatchPlan(JOB, [], set())
        status, _, hits = plan.evaluate(
            packet.prepared, None, TODAY, semantic=p["semantic"]
        )
        self.assertIsNone(status)
        matched = hits["experience"]
        self.assertIsNone(matched.semantic_origin)
        self.assertIsNone(matched.semantic_rank)
        self.assertIsNone(matched.semantic_score)
        denied = MatchPlan(JOB, [SECTOR], {"3"})
        self.assertEqual(
            denied.evaluate(packet.prepared, None, TODAY, semantic=p["semantic"])[0],
            "hard",
        )

    def test_dining_management_requires_the_same_verified_role(self):
        job = {"title": "酒馆店长"}
        same = person(work(role="店长", responsibilities="负责餐厅日常运营"))
        separate = person(
            work(1, role="店长"),
            work(2, role="专员", responsibilities="负责餐厅日常运营"),
        )
        for facts, valid in (
            (same, True),
            (separate, False),
            (person(work(role="店长", responsibilities="学习餐厅运营")), False),
        ):
            hits = occupation_relevance(job, facts, [])
            self.assertEqual(
                any(x.target == "餐饮门店运营" for x in hits.values()), valid
            )

    def test_hints_only_from_retained_people_and_non_industry_queries(self):
        doc = JOB
        hit = {
            "talent_id": 1,
            "query_text": "分拣员",
            "job_segment_id": "j1",
            "segment_id": "t1",
            "scope_id": VOTE.scope,
            "query_type": "position",
            "rank": 1,
            "score": VOTE.score,
        }
        self.assertEqual(
            scope_votes(doc, [hit], {1}),
            {
                1: (
                    ScopeVote(
                        VOTE.scope,
                        VOTE.query,
                        VOTE.kind,
                        VOTE.rank,
                        VOTE.score,
                        "j1",
                        "t1",
                    ),
                )
            },
        )
        self.assertFalse(scope_votes(doc, [hit], {2}))
        for change in (
            {"scope_id": "talent"},
            {"query_type": "industry"},
            {"segment_id": None},
        ):
            self.assertFalse(scope_votes(doc, [hit | change], {1}))

    def test_shared_duty_requires_business_context_in_the_same_experience(self):
        for title, good in [("酒馆店长", "餐厅销售"), ("电信客服", "宽带销售")]:
            header = {
                "occupational_target": {
                    "positions": [{"label": title}],
                    "work_content": [{"label": "客户关系维护"}],
                }
            }
            unrelated = work(role="汽车销售", responsibilities="维护客户关系")
            other = work(2, role=good)
            relevant = work(role=good, responsibilities="维护客户关系")
            self.assertFalse(occupation_relevance(header, person(unrelated, other), []))
            self.assertIn(
                "experience", occupation_relevance(header, person(relevant), [])
            )

    def test_alternate_sales_title_must_have_relevant_channel(self):
        header = {
            "occupational_target": {
                "positions": [{"label": "导购"}, {"label": "香化行业销售"}],
            }
        }
        self.assertFalse(
            occupation_relevance(header, person(work(role="房地产销售")), [])
        )
        self.assertTrue(
            occupation_relevance(header, person(work(role="化妆品销售")), [])
        )
        self.assertTrue(occupation_relevance(header, person(work(role="导购")), []))

    def test_property_branch_is_not_consumer_store_management(self):
        job = {"title": "酒馆店长"}
        for role, duty in [
            ("二手房销售", "负责门店人员管理"),
            ("经纪人", "负责二手房门店业务日常管理"),
        ]:
            facts = person(work(role=role, responsibilities=duty))
            self.assertFalse(occupation_relevance(job, facts, [], semantic=(VOTE,)))
        direct = person(
            work(role="运营主管", responsibilities="管理直营门店和店员排班")
        )
        self.assertTrue(occupation_relevance(job, direct, [], semantic=(VOTE,)))
