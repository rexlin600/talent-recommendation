import json
import unittest
from datetime import date

from app.common.util.resume_file_util import SourceText
from app.common.util.resume_mapping_util import map_local_profile
from app.services.talent.profile.intent_facts import intent_facts


def frozen_intents(*rows):
    return {
        "primary_resume_id": 17,
        "sources": [
            {"resume_id": 12, "revision": 1},
            {"resume_id": 17, "revision": 7},
        ],
        "facts": {"resume_intent": rows},
    }


class IntentFactsTests(unittest.TestCase):
    def test_alternatives_keep_their_own_city_role_and_terms(self):
        facts = intent_facts(
            frozen_intents(
                {
                    "id": 41,
                    "resume_id": 17,
                    "is_primary": 1,
                    "expected_title": "渠道销售",
                    "expected_position_concept_code": "ZW001234",
                    "expected_function": "经销商拓展",
                    "expected_function_concept_code": "ZN000123",
                    "expected_city": "上海市/浦东新区",
                    "expected_city_raw": "上海浦东",
                    "expected_city_code": "310115",
                    "expected_industry": "新能源汽车",
                    "expected_industry_concept_code": "HY000188",
                    "salary_text": "1.5万至1.8万/月（可协商）",
                    "salary_min": "15000.00",
                    "salary_max": "18000.00",
                    "salary_currency": "CNY",
                    "salary_period": 1,
                    "salary_months": 13,
                    "notice_period_days": 0,
                    "expected_job_type": 1,
                    "preference_note": "优先考虑整车厂，暂不考虑纯电销岗位",
                    "work_arrangement": "每周两天可远程",
                    "available_on": "2027-02-01",
                    "reported_on": "2026-12-01",
                },
                {
                    "id": 42,
                    "resume_id": 17,
                    "is_primary": 0,
                    "expected_title": "采购助理",
                    "expected_city_raw": "苏州",
                    "expected_job_type": 4,
                    "salary_max": "120000.00",
                    "salary_period": 2,
                },
            )
        )

        self.assertEqual(
            facts,
            [
                {
                    "role": {"name": "渠道销售", "conceptCode": "ZW001234"},
                    "function": {"name": "经销商拓展", "conceptCode": "ZN000123"},
                    "location": {
                        "name": "上海市/浦东新区",
                        "raw": "上海浦东",
                        "code": "310115",
                    },
                    "industry": {"name": "新能源汽车", "conceptCode": "HY000188"},
                    "salary": {
                        "text": "1.5万至1.8万/月（可协商）",
                        "min": "15000.00",
                        "max": "18000.00",
                        "currency": "CNY",
                        "period": 1,
                        "months": 13,
                        "flexible": True,
                    },
                    "noticePeriodDays": 0,
                    "workType": 1,
                    "preferenceNote": "优先考虑整车厂，暂不考虑纯电销岗位",
                    "workArrangement": "每周两天可远程",
                    "availableOn": "2027-02-01",
                    "reportedOn": "2026-12-01",
                    "isPrimary": True,
                    "source": {
                        "resumeId": "17",
                        "revision": 7,
                        "sourceType": "resume_intent",
                        "recordId": "41",
                        "snippet": "优先考虑整车厂，暂不考虑纯电销岗位",
                    },
                },
                {
                    "role": {"name": "采购助理"},
                    "location": {"raw": "苏州"},
                    "salary": {"max": "120000.00", "period": 2},
                    "workType": 4,
                    "source": {
                        "resumeId": "17",
                        "revision": 7,
                        "sourceType": "resume_intent",
                        "recordId": "42",
                        "snippet": "采购助理",
                    },
                },
            ],
        )
        self.assertEqual(json.loads(json.dumps(facts)), facts)

    def test_empty_historical_or_unattributed_options_do_not_become_current(self):
        current = {
            "id": 42,
            "resume_id": 17,
            "salary_min": "0.00",
            "notice_period_days": 0,
            "created_at": "2026-12-02T00:00:00",
            "updated_at": "2026-12-03T00:00:00",
        }
        frozen = frozen_intents(
            {
                "id": 4,
                "resume_id": 12,
                "expected_title": "过往意向",
                "supplement_id": 7,
            },
            {
                "id": 41,
                "resume_id": 17,
                "is_primary": 1,
                "expected_title": "  ",
                "reported_on": "2026-12-01",
            },
            current,
        )

        self.assertEqual(
            intent_facts(frozen),
            [
                {
                    "salary": {"min": "0.00"},
                    "noticePeriodDays": 0,
                    "source": {
                        "resumeId": "17",
                        "revision": 7,
                        "sourceType": "resume_intent",
                        "recordId": "42",
                    },
                }
            ],
        )
        self.assertEqual(intent_facts({**frozen, "sources": []}), [])

    def test_compound_legacy_text_and_unclassified_qualifiers_are_preserved(self):
        [fact] = intent_facts(
            frozen_intents(
                {
                    "id": 41,
                    "resume_id": 17,
                    "expected_title": "开发、测试",
                    "expected_city": "杭州或上海",
                    "salary_text": "薪资不面议",
                    "preference_note": "具体安排待沟通，联系电话 ****",
                }
            )
        )
        self.assertEqual(fact["role"], {"name": "开发、测试"})
        self.assertEqual(fact["location"], {"name": "杭州或上海"})
        self.assertEqual(fact["salary"], {"text": "薪资不面议"})
        self.assertEqual(fact["source"]["snippet"], "具体安排待沟通，联系电话 ****")
        self.assertNotIn("isPrimary", fact)


class LocalIntentParsingTests(unittest.TestCase):
    def test_local_parser_keeps_new_fields_with_each_intent(self):
        raw = (
            "求职意向\n"
            "期望职位：渠道销售  期望城市：上海市\n"
            "工作安排：每周两天可远程  求职偏好：优先考虑整车厂\n"
            "可到岗时间：2027年2月1日\n到岗周期：2周\n"
            "意向披露日期：2026/12/1\n"
            "期望职位：采购助理\n期望城市：苏州市\n"
            "意向工作安排：到岗后全程现场\n"
            "最早到岗日期：2027-03-05\n求职意向日期：2026-12-03\n"
            "求职备注：暂不考虑外派\n"
            "工作经历\n公司：合成科技\n工作安排：跟进每周库存\n"
        )
        profile, evidence, _ = map_local_profile(SourceText(raw))
        sales, procurement = profile.intents

        self.assertEqual(
            (sales.expected_title, sales.expected_city), ("渠道销售", "上海市")
        )
        self.assertEqual(sales.work_arrangement, "每周两天可远程")
        self.assertEqual(sales.preference_note, "优先考虑整车厂")
        self.assertEqual(sales.available_on, date(2027, 2, 1))
        self.assertEqual(sales.notice_period_days, 14)
        self.assertEqual(sales.reported_on, date(2026, 12, 1))
        self.assertEqual(
            (procurement.expected_title, procurement.expected_city),
            ("采购助理", "苏州市"),
        )
        self.assertEqual(procurement.work_arrangement, "到岗后全程现场")
        self.assertEqual(procurement.preference_note, "暂不考虑外派")
        self.assertEqual(procurement.available_on, date(2027, 3, 5))
        self.assertIsNone(procurement.notice_period_days)
        self.assertEqual(procurement.reported_on, date(2026, 12, 3))

        proof = {item.field: item.quote for item in evidence}
        self.assertEqual(proof["intents.0.availableOn"], "可到岗时间：2027年2月1日")
        self.assertEqual(proof["intents.1.preferenceNote"], "求职备注：暂不考虑外派")
        self.assertTrue(all(quote in raw for quote in proof.values()))

    def test_local_parser_distinguishes_partial_dates_from_notice(self):
        profile, _, _ = map_local_profile(
            SourceText(
                "求职意向：测试工程师\n"
                "可到岗时间：2027\n意向披露日期：2026年12月\n"
                "到岗所需天数：2027\n"
            )
        )
        [intent] = profile.intents
        self.assertIsNone(intent.available_on)
        self.assertIsNone(intent.reported_on)
        self.assertEqual(intent.notice_period_days, 2027)

    def test_exact_date_and_day_count_can_appear_in_either_order(self):
        profile, _, _ = map_local_profile(
            SourceText(
                "期望职位：仓库管理员\n到岗时间：随时到岗\n可到岗时间：2027-03-05\n"
            )
        )
        [intent] = profile.intents
        self.assertEqual(intent.available_on, date(2027, 3, 5))
        self.assertEqual(intent.notice_period_days, 0)
