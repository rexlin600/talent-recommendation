import json
import unittest
from datetime import date
from types import SimpleNamespace

from app.common.facets import facet_for_job_kind
from app.common.util.resume_file_util import source_text
from app.common.util.resume_mapping_util import (
    map_local_profile,
    validate_mapped_profile,
)
from app.common.util.work_pattern_util import is_simple_travel_condition
from app.dao.job.requirements import requirement_uses
from app.schemas.talent.occupational_facts import OccupationalFacts, OccupationalIntent
from app.services.job.knowledge import work_area_city_code
from app.services.job.portrait.basic_requirements import basic_requirements
from app.services.job.portrait.facts import (
    prepare_portrait_inputs,
    revalidate_publication,
    validated_conditions,
)
from app.services.job.portrait.rules import condition_metadata, project_conditions
from app.services.recommendation.demographic_qualification import PublishedDemographics
from app.services.recommendation.job_fit import catalog_criteria, compare_criteria
from app.services.recommendation.rules import (
    expected_hard_ids,
    recommendation_criteria,
    summarize_criteria,
)
from app.services.talent.profile.occupational_facts import _current_location


def publish(qualifications, cities=()):
    inputs = prepare_portrait_inputs(
        {"qualification_text": qualifications},
        {
            "job_work_address": [
                {"id": index + 10, "work_city": city, "city_code": code}
                for index, (city, code) in enumerate(cities)
            ]
        },
        field_source_ids={"job_qualification": 21, "job_duty": 19},
    )
    rows = project_conditions(validated_conditions(inputs, '{"conditions":[]}'))
    for index, row in enumerate(rows, 1):
        gate, rank, recall = requirement_uses(row)
        row.update(
            id=index,
            use_gate=gate,
            use_rank=rank,
            use_recall=recall,
            facet_code=facet_for_job_kind(row["kind"], row["label"]),
        )
        row.update(condition_metadata(row))
    return rows


def assess(rows, city=None, code=None, intents=(), header=None):
    basic = PublishedDemographics(
        10, 2, 70, current_location_raw=city, current_city_code=code
    )
    occupation = OccupationalFacts(
        experiences=[],
        industry_durations=[],
        credentials=[],
        job_intent_options=[
            OccupationalIntent(
                **option,
                source={
                    "resume_id": "10",
                    "revision": 2,
                    "source_type": "resume_intent",
                    "record_id": "71",
                },
            )
            for option in intents
        ],
    )
    return compare_criteria(
        SimpleNamespace(feature_groups=[], occupational_facts=occupation),
        recommendation_criteria(rows),
        None,
        date(2026, 1, 2),
        strict=True,
        job_header=header,
        demographics=basic,
    )


class ResumeResidenceAndTravelTests(unittest.TestCase):
    def test_local_and_model_require_explicit_current_answers(self):
        source = source_text(
            "Current residence: São Paulo, Brasil\n求职意向\n期望职位：销售\n"
            "出差意愿：接受\n每月最多可出差天数：8天\n期望职位：客服\nWilling to travel: No"
        )
        profile, evidence, warnings = map_local_profile(source)
        self.assertFalse(warnings)
        self.assertEqual(profile.basic.current_location, "São Paulo, Brasil")
        self.assertEqual(
            [
                (
                    intent.expected_title,
                    intent.travel_acceptance,
                    intent.max_travel_days_per_month,
                )
                for intent in profile.intents
            ],
            [("销售", True, 8), ("客服", False, None)],
        )
        mapped = {
            "profile": profile.model_dump(
                mode="json", by_alias=True, exclude_unset=True
            ),
            "evidence": [
                {"field": item.field, "quote": item.quote} for item in evidence
            ],
        }
        validated, _, warnings = validate_mapped_profile(json.dumps(mapped), source)
        self.assertFalse(warnings)
        self.assertEqual(validated.basic, profile.basic)
        self.assertEqual(validated.intents, profile.intents)

    def test_reject_employment_history_and_inverted_or_unrelated_model_quotes(self):
        source = source_text(
            "姓名：合成候选人\n籍贯：广州\n求职意向\n期望城市：巴黎\n"
            "不接受出差\n工作经历\n工作城市：巴黎\n出差意愿：接受\n曾每月出差8天"
        )
        profile, _, _ = map_local_profile(source)
        self.assertIsNone(profile.basic.current_location)
        [intent] = profile.intents
        self.assertFalse(intent.travel_acceptance)
        self.assertIsNone(intent.max_travel_days_per_month)
        for quote in ("接受出差", "出差意愿：接受"):
            mapped = {
                "profile": {
                    "basic": {"name": "合成候选人", "currentLocation": "巴黎"},
                    "intents": [{"travelAcceptance": True, "maxTravelDaysPerMonth": 8}],
                },
                "evidence": [
                    {"field": "basic.name", "quote": "姓名：合成候选人"},
                    {"field": "basic.currentLocation", "quote": "巴黎"},
                    {"field": "intents.0.travelAcceptance", "quote": quote},
                    {
                        "field": "intents.0.maxTravelDaysPerMonth",
                        "quote": "曾每月出差8天",
                    },
                ],
            }
            validated, _, warnings = validate_mapped_profile(json.dumps(mapped), source)
            self.assertTrue(warnings)
            self.assertIsNone(validated.basic.current_location)
            self.assertEqual(validated.intents, [])

    def test_inconsistent_or_invalid_availability_preserves_other_fields(self):
        for answer in (
            "出差意愿：接受\n出差意愿：不接受",
            "不接受出差\n每月可出差天数：10",
            "每月可出差天数：32",
        ):
            profile, _, _ = map_local_profile(
                source_text("求职意向\n期望职位：销售\n" + answer)
            )
            [intent] = profile.intents
            self.assertEqual(intent.expected_title, "销售")
            self.assertIsNone(intent.travel_acceptance)
            self.assertIsNone(intent.max_travel_days_per_month)


class WorkAreaTests(unittest.TestCase):
    def test_municipalities_and_directly_administered_cities(self):
        self.assertEqual(
            work_area_city_code({"province_code": "110000", "district_code": "110105"}),
            "110000",
        )
        self.assertEqual(
            work_area_city_code({"province_code": "420000", "district_code": "429006"}),
            "429006",
        )
        self.assertEqual(work_area_city_code({"district_code": "510104"}), "510100")

    def test_work_area_accepts_positive_evidence_from_either_source(self):
        rows = publish("", (("四川省/成都市/锦江区", "510100"),))
        header = {
            "portrait_token": "v",
            "work_city": "四川省/成都市/锦江区",
            "work_city_code": "510100",
        }
        [rule] = catalog_criteria(header, rows, enforce_published_hard=True)
        self.assertEqual([rule], recommendation_criteria(rows))
        self.assertEqual((rule.kind, rule.required), ("group", True))
        basic = {field.kind: field.entries for field in basic_requirements(rows)}
        self.assertFalse(basic["expected_city"])
        self.assertNotIn("travel", basic)
        [area] = basic["current_location"]
        self.assertEqual((area.label, area.use), ("四川省/成都市", "qualification"))
        [proof] = area.evidence
        self.assertEqual(
            (proof.source_table, proof.field, proof.quote),
            ("job_work_address", "work_city", "四川省/成都市/锦江区"),
        )
        self.assertEqual(assess(rows, "成都市武侯区", "510107")[0].state, "supported")
        for label in ("成都市", "四川省/成都市/武侯区", "成都市武侯区"):
            self.assertEqual(assess(rows, label)[0].state, "supported")
            self.assertEqual(
                assess(rows, intents=[{"location": {"raw": label}}])[0].state,
                "supported",
            )
        for label in ("四川省", "新成都市", "成都市出差", "四川省/绵阳市", "武侯区"):
            self.assertEqual(assess(rows, label)[0].state, "unknown")
            self.assertEqual(
                assess(rows, intents=[{"location": {"raw": label}}])[0].state, "unknown"
            )
        for current in ("510100", "510700", None):
            for expected in ("510100", "610100", None):
                intents = [{"location": {"code": expected}}] if expected else []
                [result] = assess(
                    rows, "居住地" if current else None, current, intents=intents
                )
                state = (
                    "supported"
                    if "510100" in (current, expected)
                    else "gap"
                    if current and expected
                    else "unknown"
                )
                self.assertEqual(result.state, state, (current, expected))
                self.assertFalse(result.allow_unknown)
                self.assertEqual(
                    {t.facet_code for t in result.terms},
                    {"INTENT.CITY", "BASIC.LOCATION"},
                )
                if state == "unknown":
                    self.assertFalse(result.evidence)
                else:
                    self.assertTrue(result.evidence)

    def test_multiple_addresses_use_one_gate_per_job_and_deduplicate_by_city(self):
        rows = publish(
            "",
            (
                ("四川省/成都市/锦江区", "510100"),
                ("四川省/成都市/武侯区", "510100"),
                ("四川省/绵阳市", "510700"),
            ),
        )
        [rule] = recommendation_criteria(rows)
        self.assertTrue(rule.required)
        self.assertEqual(rule.operator, "any")
        self.assertEqual(
            [o.ref for o in rule.options], ["510100", "510100", "510700", "510700"]
        )
        self.assertEqual(assess(rows, "成都市", "510100")[0].state, "supported")
        self.assertEqual(assess(rows, "绵阳市", "510700")[0].state, "supported")
        self.assertEqual(assess(rows, "西安市", "610100")[0].state, "unknown")
        self.assertEqual(
            assess(rows, "西安市", "610100", [{"location": {"code": "610100"}}])[
                0
            ].state,
            "gap",
        )
        self.assertEqual(
            assess(
                rows,
                "西安市",
                "610100",
                [{"location": {"code": "610100"}}, {"location": {"code": "510700"}}],
            )[0].state,
            "supported",
        )

    def test_explicit_district_and_waiver_override_the_default_city(self):
        cities = (("四川省/成都市/武侯区", "510100"),)
        rows = publish("必须现居锦江区", cities)
        [rule] = recommendation_criteria(rows)
        self.assertEqual((rule.subject, rule.required), ("锦江区", True))
        self.assertFalse(expected_hard_ids(publish("所在地：不限", cities)))
        self.assertEqual(
            {
                rule.kind
                for rule in recommendation_criteria(publish("期望城市：上海市", cities))
            },
            {"group"},
        )

    def test_revalidation_preserves_manual_residence_override(self):
        inputs = prepare_portrait_inputs(
            {},
            {
                "job_work_address": [
                    {"id": 10, "work_city": "成都市", "city_code": "510100"}
                ]
            },
            field_source_ids={},
        )
        for enabled in (True, False):
            edited = {
                "kind": "current_location",
                "label": "绵阳市",
                "enabled": enabled,
                "adjustment": {"baseline": None},
            }
            rows = revalidate_publication(inputs, [edited])
            self.assertEqual(
                [r for r in rows if r["kind"] == "current_location"], [edited]
            )


class ExpectedCityTests(unittest.TestCase):
    def test_no_structured_area_or_explicit_candidate_requirement(self):
        for label in ("工作地点：深圳市", "期望城市：不限", "所在地：不限", "无需出差"):
            rows = publish(label)
            self.assertEqual(expected_hard_ids(rows), set())
            self.assertFalse(any(field.entries for field in basic_requirements(rows)))

    def test_explicit_city_targets_share_one_gate_and_keep_both_evidence_sources(self):
        rows = publish("期望城市：上海或苏州，所在地：北京", (("深圳市", "440300"),))
        criteria = recommendation_criteria(rows)
        summary = summarize_criteria(criteria, requirements=rows)
        fields = {field.kind: field.entries for field in summary.basic_requirements}
        [city] = fields["current_location"]
        self.assertEqual(set(city.label.split(" 或 ")), {"上海", "苏州", "北京"})
        self.assertEqual(expected_hard_ids(rows), {city.requirement_id})
        self.assertEqual(len(summary.hard), 1)
        self.assertEqual(summary.rules[0].policy.evidence_scope, "current")
        for dest, home, sources in [
            ("苏州", "北京", {"resume_intent", "resume_basic"}),
            ("上海", None, {"resume_intent"}),
            (None, "北京", {"resume_basic"}),
            ("北京", "上海", {"resume_basic", "resume_intent"}),
            (None, None, set()),
        ]:
            with self.subTest(dest=dest, home=home):
                intents = [{"location": {"raw": dest}}] if dest else []
                [match] = assess(rows, home, intents=intents)
                self.assertEqual(match.state, "supported" if sources else "unknown")
                self.assertEqual({e.source_type for e in match.evidence}, sources)
                self.assertFalse(match.allow_unknown)

    def test_matching_checks_all_current_intents_and_preserves_region_precision(self):
        rows = publish("期望工作城市必须为上海市")
        [city] = [row for row in rows if row["kind"] == "expected_city"]
        city["concept_code"] = "310000"
        self.assertTrue(city["use_gate"])
        same = {"location": {"name": "上海市浦东新区", "code": "310115"}}
        other = {"location": {"name": "深圳市", "code": "440300"}}
        for intents, state in [
            ([], "unknown"),
            ([other], "gap"),
            ([other, same], "supported"),
            ([dict(same, preference="excluded")], "unknown"),
            ([dict(same, reported_on="2027-01-01")], "unknown"),
        ]:
            [result] = assess(rows, "深圳市", "440300", intents=intents)
            self.assertTrue(result.required)
            self.assertFalse(result.allow_unknown)
            self.assertEqual(result.state, state)

    def test_only_explicit_cities_gate_and_preferences_keep_their_tier(self):
        for label in ("要求候选人期望城市为上海", "期望城市为上海"):
            [rule] = recommendation_criteria(publish(label))
            self.assertEqual(
                (rule.kind, rule.subject, rule.required), ("group", "上海", True)
            )
        rows = publish("期望城市：Paris, France")
        [match] = assess(rows, intents=[{"location": {"raw": "Paris,France"}}])
        self.assertEqual(match.state, "supported")
        rows = publish("期望城市：上海市优先")
        self.assertEqual(expected_hard_ids(rows), set())
        [rule] = recommendation_criteria(rows)
        self.assertEqual((rule.tier, rule.use), ("preferred", "ranking"))


class ResidenceAndTravelTests(unittest.TestCase):
    def test_neighboring_demographics_and_joined_conditions_preserve_their_own_requirements(
        self,
    ):
        cities = (("深圳市", "440300"),)
        rows = publish("年龄18-35岁，必须当地人，要求出差", cities)
        self.assertEqual(
            {rule.kind for rule in recommendation_criteria(rows) if rule.required},
            {"age_declaration", "group"},
        )
        for phrase in (
            "必须是本地人并能接受出差",
            "必须能出差且现居本地",
            "Must live in Paris, France, and be willing to travel",
        ):
            with self.subTest(phrase=phrase):
                rows = publish(phrase, cities)
                self.assertEqual(
                    {
                        rule.kind
                        for rule in recommendation_criteria(rows)
                        if rule.required
                    },
                    {"group"},
                )
        rows = publish("必须是当地人且愿意出差者优先", cities)
        self.assertEqual(
            {rule.kind: rule.tier for rule in recommendation_criteria(rows)},
            {"group": "hard", "work_schedule": "preferred"},
        )

    def test_explicit_local_requirement_accepts_intent_and_keeps_administrative_precision(
        self,
    ):
        rows = publish("仅限当地人", (("深圳市", "440300"),))
        [criterion] = recommendation_criteria(rows)
        self.assertTrue(criterion.needs_basic_facts)
        self.assertTrue(criterion.required)
        self.assertEqual({t.ref for t in criterion.options}, {"440300"})
        self.assertEqual(
            {e.source_table for e in criterion.job_evidence},
            {"job_qualification", "job_work_address"},
        )
        for city, code, state in [
            ("深圳市南山区", "440305", "supported"),
            ("广州市", "440100", "gap"),
            ("广东省", "440000", "unknown"),
            (None, None, "unknown"),
        ]:
            with self.subTest(city=city):
                [result] = assess(
                    rows,
                    city,
                    code,
                    intents=[{"location": {"name": "深圳市", "code": "440300"}}],
                    header={"work_city": "深圳市", "work_city_code": "440300"},
                )
                self.assertEqual(result.state, "supported")
                self.assertFalse(result.allow_unknown)
                self.assertEqual(result.terms[0].state, state)
                self.assertIn("resume_intent", {p.source_type for p in result.evidence})

    def test_no_work_address_or_multiple_addresses(self):
        rows = publish("必须是本地人", ())
        [result] = assess(rows, "深圳市", "440300")
        self.assertEqual((result.required, result.state), (True, "unknown"))
        rows = publish("必须在当地居住", (("深圳市", "440300"), ("上海市", "310000")))
        [criterion] = recommendation_criteria(rows)
        self.assertTrue(criterion.needs_basic_facts)
        self.assertEqual(criterion.operator, "any")
        self.assertEqual(len(criterion.options), 4)
        self.assertEqual(assess(rows, "上海市", "310100")[0].state, "supported")
        self.assertEqual(assess(rows, "北京市", "110100")[0].state, "unknown")

    def test_mandatory_residence_does_not_consume_neighboring_conditions(self):
        rows = publish("现居地：上海，需本科；必须接受出差")
        self.assertEqual(
            [row["label"] for row in rows if row["kind"] == "current_location"],
            ["上海"],
        )
        self.assertIn("work_schedule", [row["kind"] for row in rows])
        rows = publish("现居地：厦门或福州")
        self.assertEqual(assess(rows, "福州")[0].state, "supported")
        self.assertEqual(assess(rows, "厦门")[0].state, "supported")

    def test_full_names_outside_the_region_catalog_and_published_raw_revision(self):
        for city in (
            "Paris, France",
            "Portland, OR",
            "São Paulo, Brasil",
            "東京都",
            "서울특별시",
            "دبي",
        ):
            with self.subTest(city=city):
                rows = publish(f"Must reside in {city}")
                [result] = assess(rows, city.upper().replace(", ", ","))
                self.assertEqual((result.required, result.state), (True, "supported"))
                self.assertEqual(result.evidence[0].source_type, "resume_basic")
                self.assertEqual(assess(rows, city + " West")[0].state, "unknown")
        self.assertEqual(
            assess(publish("必须现居Paris, France"), "Paris, Texas")[0].state, "unknown"
        )
        frozen = {
            "primary_resume_id": 10,
            "sources": [{"resume_id": 10, "revision": 2}],
            "facts": {
                "resume_basic": [
                    {"resume_id": 11, "id": 71, "current_location": "北京"},
                    {
                        "resume_id": 10,
                        "id": 70,
                        "current_location_raw": "São Paulo, Brasil",
                    },
                ]
            },
        }
        residence = _current_location(frozen)
        self.assertIsNone(residence["code"])
        self.assertEqual(residence["label"], "São Paulo, Brasil")
        self.assertEqual(residence["source"]["record_id"], "70")

    def test_travel_day_boundary_explicit_answers_only(self):
        for label in (
            "必须接受每月出差至少10天",
            "必须接受出差，每月不少于10天",
            "Must travel at least 10 days per month",
        ):
            rows = publish(label)
            [criterion] = recommendation_criteria(rows)
            self.assertFalse(criterion.needs_basic_facts)
            self.assertFalse(criterion.required)
            self.assertEqual(criterion.tier, "preferred")
            [travel] = [b for b in basic_requirements(rows) if b.kind == "travel"]
            self.assertEqual(travel.entries[0].requirement_id, criterion.requirement_id)
            for accepts, maximum, state in [
                (True, 10, "supported"),
                (None, 12, "supported"),
                (True, 9, "gap"),
                (False, None, "gap"),
                (None, 0, "gap"),
                (None, None, "unknown"),
                (True, None, "unknown"),
                (True, 0, "unknown"),
            ]:
                with self.subTest(label=label, accepts=accepts, maximum=maximum):
                    [result] = assess(
                        rows,
                        intents=[
                            {
                                "travel_acceptance": accepts,
                                "max_travel_days_per_month": maximum,
                            }
                        ],
                    )
                    self.assertEqual(result.state, state)
                    self.assertFalse(result.allow_unknown)
                    if state == "supported":
                        self.assertEqual(
                            result.evidence[0].source_type, "resume_intent"
                        )
        self.assertFalse(is_simple_travel_condition("接受每月出差至少32天"))
        self.assertFalse(is_simple_travel_condition("接受长期出差"))
        self.assertFalse(is_simple_travel_condition("接受出差或轮班"))

    def test_travel_answer_is_scoped_to_the_intended_vacancy(self):
        rows = publish("必须能出差")
        abroad = {"location": {"raw": "Paris, France"}, "travel_acceptance": True}
        home = {"location": {"raw": "Paris, Texas"}, "travel_acceptance": False}
        for work_city, state in [
            ("Paris, France", "supported"),
            ("Paris, Texas", "gap"),
            ("Paris", "unknown"),
        ]:
            with self.subTest(work_city=work_city):
                [result] = assess(
                    rows, intents=[abroad, home], header={"work_city": work_city}
                )
                self.assertEqual(result.state, state)

    def test_preferences_are_ranked_and_unrelated_facts_leave_basic_requirements_unrestricted(
        self,
    ):
        rows = publish("当地人优先；可接受出差者优先", (("深圳市", "440300"),))
        basic = {b.kind: b.entries for b in basic_requirements(rows)}
        for kind in ("current_location", "travel"):
            self.assertEqual(
                [(e.tier, e.use) for e in basic[kind]], [("preferred", "ranking")]
            )
        self.assertFalse(basic["expected_city"])
        self.assertFalse(any(rule.required for rule in recommendation_criteria(rows)))
        for label in (
            "出差补贴",
            "无需出差",
            "有出差经验",
            "仅限本地户籍",
            "本地户籍优先",
            "必须长期在上海工作",
            "必须接受夜班或轮班",
        ):
            with self.subTest(label=label):
                rows = publish(label)
                self.assertFalse(
                    any(
                        b.entries
                        for b in basic_requirements(rows)
                        if b.kind in {"expected_city", "current_location", "travel"}
                    )
                )
