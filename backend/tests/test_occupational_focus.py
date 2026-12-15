"""Occupational evidence must agree between projection, citation, and ranking."""

import unittest

from app.schemas.talent.occupational_facts import ExperienceIndustry
from app.services.recommendation.occupational_index import posting_tokens, query_tokens
from app.services.recommendation.relevance import (
    occupation_relevance,
    occupational_rank,
    practice_projection,
)
from tests.test_recommendation_relevance import profile


def job(title, *duties, industry=None):
    return {
        "occupational_target": {
            "positions": [{"label": title}],
            "industries": [{"label": industry}] if industry else [],
            "work_content": [{"label": item} for item in duties],
        }
    }


def sector(name):
    return ExperienceIndustry(
        name=name,
        relationship="employer_industry",
        origin="resume_field",
        evidence=name,
    )


class OccupationalFocusTests(unittest.TestCase):
    def verify(self, vacancy, person, grade):
        matches = occupation_relevance(vacancy, person, [])
        projected = occupation_relevance(
            vacancy, person, [], practices=practice_projection(person)
        )
        self.assertEqual(matches, projected)
        serialized = {
            key: hit.model_dump(by_alias=True, mode="json")
            for key, hit in matches.items()
        }
        self.assertEqual(occupational_rank(matches), occupational_rank(serialized))
        self.assertEqual(occupational_rank(matches)[0], "DCBAS".index(grade))
        if grade != "D":
            self.assertTrue(
                all(hit.relevance_grade == grade for hit in matches.values())
            )
            postings = posting_tokens(person)
            tokens = query_tokens(vacancy, [])
            self.assertTrue(any(postings[k] & tokens[k] for k in tokens))
        return matches

    def test_bank_service_distinguishes_specialist_practice_and_adjacent_duties(self):
        vacancy = job("银行客诉客服", "客户投诉处理", "客户咨询解答", industry="银行")
        bank = [sector("银行")]
        self.verify(
            vacancy,
            profile(
                position="客服专员", industries=bank, responsibilities="负责处理客诉"
            ),
            "S",
        )
        text = "引导客户办理业务 解答客户疑问 并处理客户意见和\n投诉"
        matches = self.verify(
            vacancy,
            profile(position="大堂经理", industries=bank, responsibilities=text),
            "A",
        )
        self.assertEqual(matches["experience"].target, "客户投诉处理")
        self.assertEqual(matches["experience"].evidence.snippet, text)
        self.verify(
            vacancy, profile(position="航空客服", responsibilities="受理投诉"), "B"
        )
        self.verify(vacancy, profile(position="普通客服"), "C")
        self.verify(vacancy, profile(position="会计", industries=bank), "D")
        self.verify(
            vacancy, profile(responsibilities="不负责处理客户意见及\n投诉"), "D"
        )

    def test_no_accidental_specialist_from_two_unrelated_jobs(self):
        vacancy = job("银行客诉客服", "客户投诉处理", industry="银行")
        person = profile(position="银行客服", industries=[sector("银行")])
        prior = profile(position="物业客服", responsibilities="负责处理客户投诉")
        episode = prior.occupational_facts.experiences[0]
        person.occupational_facts.experiences.append(
            episode.model_copy(
                update={"source": episode.source.model_copy(update={"record_id": "32"})}
            )
        )
        self.verify(vacancy, person, "B")
        client = sector("银行").model_copy(update={"relationship": "customer_industry"})
        self.verify(
            vacancy,
            profile(
                position="物业客服",
                industries=[client],
                responsibilities="负责受理客户投诉",
            ),
            "B",
        )

    def test_maintenance_requires_professional_support_and_has_recall_parity(self):
        vacancy = job("综合维修工", "客户投诉处理", "设备检修", "水电安装")
        self.verify(vacancy, profile(responsibilities="负责处理客户投诉"), "D")
        self.verify(
            vacancy,
            profile(position="强电工程师", responsibilities="负责设备保全工作"),
            "A",
        )
        self.verify(vacancy, profile(responsibilities="负责设备维修"), "B")
        self.verify(
            vacancy,
            profile(position="物业工程主管", responsibilities="形成工程维修单台账"),
            "C",
        )
        self.verify(vacancy, profile(responsibilities="协助设备检修"), "D")
        self.verify(vacancy, profile(responsibilities="安排设备维修人员招聘"), "D")

    def test_developer_specialization_is_literal_and_cannot_bleed_into_industry(self):
        vacancy = job("Java开发", "需求分析", industry="软件")
        self.verify(vacancy, profile(position="软件开发 （Java）"), "A")
        self.verify(vacancy, profile(position="Java开发工程师"), "A")
        self.verify(vacancy, profile(responsibilities="使用 Java 进行开发"), "B")
        for text in ("负责JavaScript开发", "熟悉Java开发", "培训Java开发人员"):
            self.verify(vacancy, profile(responsibilities=text), "D")
        self.verify(vacancy, profile(position="软件开发 （JavaScript）"), "D")
        self.verify(
            vacancy, profile(position="流程管理", industries=[sector("软件")]), "D"
        )
        self.verify(
            job("大数据开发", "方案设计"), profile(responsibilities="方案设计"), "D"
        )

    def test_adjacent_telecom_and_restaurant_evidence(self):
        position = job("电信客服", "套餐变更")
        self.verify(position, profile(responsibilities="根据客户需求推荐移动宽带"), "B")
        self.verify(position, profile(responsibilities="公司主营移动宽带"), "D")
        dining = job("服务员", industry="餐饮")
        self.verify(dining, profile(position="传菜服务员"), "A")
        self.verify(dining, profile(position="服务员"), "B")
        self.verify(dining, profile(industries=[sector("餐饮")]), "C")

    def test_old_projection_cannot_mask_a_literal_job_action(self):
        vacancy = job("区域销售")
        person = profile(responsibilities="负责区域销售工作")
        matches = occupation_relevance(vacancy, person, [])
        self.assertTrue(matches)
        projection = practice_projection(person)
        self.assertTrue(projection[0]["has_task"])
        for row in projection:
            row.pop("has_task")
        for old in (projection, []):
            self.assertEqual(
                occupation_relevance(vacancy, person, [], practices=old), matches
            )
