"""Guard source identity, retrieval-only hints and automatic directory expansion."""

from dataclasses import replace
from types import SimpleNamespace
from unittest import TestCase
from unittest.mock import patch

from app.common.util.resume_text_util import resume_lookup_key
from app.schemas.resume.profile import ResumeProfile
from app.services.knowledge.judge import prepare
from app.services.knowledge.model_review import Verdict
from app.services.knowledge.occupational_terms import (
    adds_scope,
    component_path,
    directional_values,
    episode_declarations,
    industry_context,
    publishable_skill,
    role_label,
)
from app.services.knowledge.review_context import boundary
from app.services.knowledge.term_groups import Term
from app.services.knowledge.work_tags import attach, extract, tag_key
from app.services.recommendation.kb_projection import Catalog
from app.services.recommendation.occupation_terms import episode_terms, job_terms
from app.services.recommendation.plan import _baseline
from app.services.resume.mapping_index import occurrence_values
from tests.test_knowledge_review_prompts import ROW, SETTINGS


def terms(kind, labels):
    result = object.__new__(Catalog)
    result.labels = labels
    result.names = {resume_lookup_key(label): code for code, label in labels.items()}
    result.kinds = {code: "SKILL" for code in labels} if kind == "skill" else {}
    result.industry_links = {"p1": ["i1"]}
    return result


def lookup():
    return {
        "industry": terms("industry", {"i1": "母婴消费品", "i2": "零售"}),
        "position": terms(
            "position", {"p1": "渠道销售", "p2": "门店导购", "p3": "运营专员"}
        ),
        "skill": terms("skill", {"s1": "Spring Boot", "s2": "客户关系维护"}),
    }.__getitem__


class OccupationalCoverage(TestCase):
    def test_unique_bound_tool_survives_the_portrait_projection_without_editing_raw_type(
        self,
    ):
        from app.dao.talent.profile import _freeze_skill_kinds, source_manifest
        from app.services.talent.profile.dimensions import _skills

        entry = {
            "concept_code": "W",
            "skill_kind": "TOOL",
            "concept_name": "Word",
            "aliases": ["MS Word", "WD"],
        }

        def project(spelling, entries):
            row = {
                "id": 1,
                "resume_id": 2,
                "skill_type": 1,
                "concept_code": "W",
                "skill_name": spelling,
            }
            frozen = {
                "primary_resume_id": 2,
                "facts": {"resume_skill": [row]},
                "sources": [],
                "knowledge": {
                    "skill": {
                        "W": {"label": "Word", "reference": "W", "qualifier": "TOOL"}
                    }
                },
            }
            with patch("app.dao.talent.profile._catalog_entries", return_value=entries):
                _freeze_skill_kinds(None, frozen)
            self.assertEqual(row["skill_type"], 1)
            return frozen, next(_skills(frozen))

        for spelling in ("Word", "MS WORD"):
            frozen, skill = project(spelling, [entry])
            self.assertEqual((skill["concept_code"], skill["kind"]), ("W", "tool"))
            self.assertEqual(
                source_manifest(frozen)["catalog_fields"]["resume_skill"]["1"][
                    "resolved_skill_kind"
                ],
                "TOOL",
            )
        for spelling, entries in (
            ("WD", [entry]),
            ("Other Word", [entry]),
            ("MS Word", [entry, entry | {"concept_code": "W2"}]),
            ("Word", []),
            ("Word", [entry | {"skill_kind": "EXPERIENCE"}]),
        ):
            with self.subTest(spelling=spelling, entries=len(entries)):
                frozen, skill = project(spelling, entries)
                self.assertIsNone(skill["concept_code"])
                self.assertNotIn(
                    "resolved_skill_kind", frozen["facts"]["resume_skill"][0]
                )

    def test_work_industry_materials_match_the_searchable_fields(self):
        from app.services.talent.search import material_summary

        def markers(kind="work", **fields):
            doc = {"experiences": [{"kind": kind, **fields}]}
            material_summary(doc)
            return set(doc["coverage_keys"]) - {"material-1"}

        for key in ("industry_keywords", "industry_topic_codes", "employer_industries"):
            self.assertEqual(markers(**{key: ["零售"]}), {"industry_hint"})
            self.assertFalse(markers("project", **{key: ["零售"]}))
        self.assertFalse(markers(position_industry_codes=["i1"]))
        self.assertEqual(
            markers(employer_industry_codes=["i2"], industry_topic_codes=["i1"]),
            {"industry"},
        )

    def test_registered_project_topic_and_skill_phrase_do_not_prove_a_job(self):
        catalog = lookup()
        title = {"kind": "project", "project_name": "渠道销售"}
        topics = episode_terms(title, catalog)
        self.assertEqual(topics["position_topic_codes"], ["p1"])
        self.assertFalse(topics["position_keys"])
        self.assertFalse(topics["skill_topic_codes"])
        for product in ("渠道销售管理系统", "渠道销售平台开发"):
            fields = episode_terms(title | {"project_name": product}, catalog)
            self.assertNotIn("p1", fields["position_topic_codes"])
            self.assertNotIn("渠道销售", fields["position_action_keywords"])
        catalog = {
            "position": terms("position", {}),
            "industry": terms("industry", {}),
            "skill": terms("skill", {"s": "现场交付"}),
        }.__getitem__
        fields = episode_terms(
            {"kind": "project", "outcomes": ["本人完成现场交付"]}, catalog
        )
        self.assertIn("现场交付", fields["position_action_keywords"])
        self.assertFalse(fields["position_keys"])
        self.assertNotIn(
            "现场交付",
            episode_terms(
                {"kind": "project", "outcomes": ["团队负责现场交付"]}, catalog
            )["position_action_keywords"],
        )

    def test_automatic_compound_duty_can_supply_keywords_but_not_the_whole_condition(
        self,
    ):
        from app.services.job.portrait.rules import comparable_problem

        def case(label):
            doc = {"title": "专员", "duties": [{"text": label}]}
            doc.update(job_terms(doc, lookup()))
            row = {
                "kind": "responsibility_scope",
                "label": label,
                "id": "5",
                "use": "review",
                "use_recall": False,
                "basis": "explicit",
                "enabled": True,
                "evidence": [{"source_table": "job_duty", "quote": label}],
            }
            row["review_reason"] = comparable_problem(row)
            return doc, row

        doc, row = case("负责客户关系维护、跟进客户回访")
        baseline = _baseline(doc, [row])
        self.assertEqual(baseline["skill_groups"], [["s2"]])
        self.assertNotIn(row["label"], baseline["duties"])
        for change in (
            {"enabled": False},
            {"evidence": []},
            {"adjustment": "review"},
            {"review_reason": "请人工核实"},
        ):
            self.assertFalse(_baseline(doc, [row | change])["skill_groups"], change)
        self.assertFalse(
            _baseline(doc, [row, row | {"enabled": False}])["skill_groups"]
        )
        doc["condition_context"] = {"unavailable": ["5"]}
        self.assertFalse(_baseline(doc, [row])["skill_groups"])
        doc, row = case("无需客户关系维护、仅跟进客户回访")
        self.assertFalse(_baseline(doc, [row])["skill_groups"])

    def test_fuzzy_scope_guard_applies_to_candidates_and_follow_up_lookup(self):
        for catalog, term, option in (
            ("skill", "PS", "PS主图制作"),
            ("skill", "PR", "PR剪辑"),
            ("skill", "付款审核", "网银付款审核"),
            ("skill", "促销员管理", "促销员培训与现场督导"),
            ("industry", "新能源", "新能源汽车"),
            ("major", "平面设计", "计算机平面设计"),
            ("position", "后勤", "后勤主管"),
        ):
            with self.subTest(term=term):
                self.assertTrue(adds_scope(catalog, term, option))
        for cat, a, b in (
            ("skill", "文书处理", "文书处理能力"),
            ("industry", "新闻", "新闻业"),
            ("major", "教育技术", "教育技术学"),
        ):
            self.assertFalse(adds_scope(cat, a, b))
        from app.services.knowledge.alignment import Option

        narrower = Option("s", "网银付款审核", "SKILL")
        index = SimpleNamespace(
            exact={"网银付款审核": {"s"}},
            blocked=set(),
            entries={"s": narrower},
            retrieve=lambda *_: (
                [],
                [{"reference": "s", "label": narrower.label, "qualifier": "SKILL"}],
                False,
            ),
        )
        term = Term("skill", "付款审核", (replace(ROW, qualifiers=("SKILL",)),))
        prepared = prepare(SETTINGS, term, index)
        self.assertEqual(prepared.groups[0]["options"], [])
        self.assertFalse(prepared.expand(1, ["网银付款审核"]))
        self.assertEqual(
            prepared.resolve(
                {1: Verdict(group=1, action="BIND", target="1", reason="invalid")}
            )
            .results[0]
            .verdict.action,
            "UNCERTAIN",
        )

    def test_wrongly_typed_acronym_cannot_fall_back_to_a_specific_task(self):
        index = SimpleNamespace(
            exact={"ps": {"tool"}},
            blocked=set(),
            retrieve=lambda *_: (
                [],
                [{"reference": "other", "label": "PS主图制作", "qualifier": "SKILL"}],
                True,
            ),
        )
        term = Term("skill", "PS", (replace(ROW, qualifiers=("SKILL", "METHOD")),))
        result = prepare(SETTINGS, term, index)
        self.assertFalse(result.groups)
        self.assertEqual(result.resolve({}).results[0].verdict.action, "UNCERTAIN")

    def test_ellipsis_reuses_one_scoped_name_without_publishing_a_global_alias(self):
        self.assertEqual(industry_context("医疗设备/器械", "器械"), "医疗器械")
        self.assertFalse(industry_context("设备/器械", "器械"))
        self.assertFalse(industry_context("医疗设备/器械、器械", "器械"))
        self.assertEqual(
            industry_context("专业服务、汽车4S店 / 经销商", "经销商"), "汽车经销商"
        )
        self.assertFalse(industry_context("培训、经销商", "经销商"))
        self.assertFalse(industry_context("汽车4S店/经销商、经销商", "经销商"))
        row = replace(
            ROW,
            path="intents.0.expectedIndustryConceptCode.part.2",
            context="专业服务、汽车4S店/经销商",
            lookup_label="汽车经销商",
        )
        term = Term("industry", "经销商", (row,))
        self.assertEqual(boundary(term, row), "ordinary")
        self.assertEqual(
            boundary(
                term,
                replace(
                    row, path="work.1.industryConceptCode", context="服务客户，所学专业"
                ),
            ),
            "indirect",
        )
        self.assertEqual(
            boundary(term, replace(row, context="不需要该行业经验")), "indirect"
        )
        for refs, expected in (
            ({"i2"}, "BIND"),
            ({"i1", "i2"}, "UNCERTAIN"),
            (set(), "UNCERTAIN"),
        ):
            index = SimpleNamespace(
                exact={"汽车经销商": refs},
                blocked=set(),
                retrieve=lambda *_: ([], [], False),
            )
            proposal = prepare(SETTINGS, term, index)
            self.assertFalse(proposal.groups)
            (result,) = proposal.resolve({}).results
            self.assertEqual(result.verdict.action, expected)
            if expected == "BIND":
                self.assertEqual(result.verdict.target, "i2")

    def test_sector_publication_groups_distinct_explicit_intents_and_never_uses_one_twice(
        self,
    ):
        index = SimpleNamespace(
            exact={}, blocked=set(), retrieve=lambda *_: ([], [], False)
        )
        row = replace(
            ROW,
            path="intents.0.expectedIndustryConceptCode",
            context="会计",
            signals=("会计",),
        )
        for origin, may_create in ((1, False), (2, True)):
            another = replace(
                row,
                id=2,
                owner=origin,
                origin=origin,
                context="销售",
                signals=("销售",),
            )
            plan = prepare(SETTINGS, Term("industry", "新能源", (row, another)), index)
            self.assertTrue(plan.groups)
            self.assertEqual({g["canCreate"] for g in plan.groups}, {may_create})
            if may_create:
                self.assertEqual(len(plan.groups), 1)
                self.assertEqual(plan.groups[0]["independent"], 2)
                self.assertEqual(plan.groups[0]["signals"], [])

    def test_new_declared_role_needs_local_sector_and_consensus(self):
        index = SimpleNamespace(
            exact={},
            blocked=set(),
            industry_codes={"i1"},
            industry_names={},
            retrieve=lambda *_: ([], [], False),
        )
        row = replace(ROW, sector=("i1", "母婴消费品"))
        for evidence, allowed in (
            (row, True),
            (replace(row, path="intents.0.expectedPositionConceptCode"), False),
            (replace(row, sector=("", "尚不明确")), False),
            (replace(row, relation="hard"), False),
        ):
            p = prepare(
                SETTINGS, Term("position", "母婴渠道拓展经理", (evidence,)), index
            )
            self.assertEqual(p.groups[0]["canCreate"], allowed)
            self.assertNotIn("i1", str(p.groups))
            k = p.groups[0]["group"]
            d = p.resolve({k: Verdict(group=k, action="CREATE", reason="独立职责岗位")})
            self.assertEqual(
                d.results[0].verdict.action, "CREATE" if allowed else "UNCERTAIN"
            )
            if allowed:
                self.assertEqual(d.industry_codes, ("i1",))

    def test_intents_and_projects_have_separate_locators_and_revalidate_edits(self):
        profile = ResumeProfile.model_validate(
            {
                "intents": [
                    {
                        "expectedTitle": "运营专员、渠道销售",
                        "expectedIndustry": "零售、母婴消费品",
                    }
                ],
                "projects": [
                    {
                        "projectName": "试点",
                        "responsibilities": "项目角色：渠道销售；项目行业：母婴消费品。",
                    },
                    {
                        "projectName": "外包",
                        "responsibilities": "同事担任渠道销售。本人没有担任项目经理。",
                    },
                ],
            }
        )
        items = {item["path"]: item for item in occurrence_values(profile)}
        self.assertEqual(sum(component_path(k) for k in items), 6)
        p = "projects.0.positionConceptCode.declared.0"
        self.assertEqual(items[p]["original"], "渠道销售")
        self.assertFalse(any(key.startswith("projects.1.") for key in items))
        self.assertNotIn("intents.0.expectedPositionConceptCode", items)
        self.assertIsNone(profile.intents[0].expected_position_concept_code)
        self.assertIsNone(profile.projects[0].position_concept_code)
        profile.projects[0].responsibilities += "本人只参加培训。"
        new = {item["path"]: item for item in occurrence_values(profile)}
        self.assertNotEqual(items[p]["source_hash"], new[p]["source_hash"])
        protected = {
            item["path"]
            for item in occurrence_values(
                profile,
                protected={
                    "intents.0.expectedPositionConceptCode",
                    "projects.0.positionConceptCode",
                },
            )
        }
        self.assertIn("intents.0.expectedPositionConceptCode", protected)
        self.assertNotIn(p, protected)

    def test_labels_and_technical_spellings_are_not_loosely_rewritten(self):
        self.assertEqual(directional_values("C/C++工程师", "position"), ())
        self.assertEqual(directional_values("无法确认", "industry"), ())
        self.assertEqual(role_label("销售（海外）", workplace="广州"), "销售（海外）")
        self.assertEqual(
            role_label("渠道销售-广州", workplace="广东省/广州市"), "渠道销售"
        )
        self.assertEqual(
            list(
                episode_declarations(
                    {"project_content": "客户所属行业：金融。团队担任销售。"}
                )
            ),
            [],
        )
        for label in (
            "必须会开车，能出差",
            "驾驶证",
            "熟练掌握Spring Boot",
            "2025年3月",
            "基本技能",
            "保育员",
            "项目经理",
            "五险一金",
            "公积金",
        ):
            self.assertFalse(publishable_skill(label))
        self.assertTrue(publishable_skill("Spring Boot"))
        self.assertTrue(publishable_skill("公积金缴存申报"))
        self.assertTrue(publishable_skill("促销员管理"))
        self.assertIn(
            ("position", "responsibilities", "项目经理"),
            list(episode_declarations({"responsibilities": "本人担任项目经理"})),
        )

    def test_sector_cannot_be_changed_by_context_or_by_a_model_candidate(self):
        from app.services.knowledge.alignment import Option

        self.assertTrue(adds_scope("position", "超市收银员", "餐饮收银/前台"))
        self.assertFalse(adds_scope("position", "超市收银员", "商超收银员"))
        self.assertFalse(adds_scope("position", "超市收银员", "收银员"))
        index = SimpleNamespace(
            exact={"收银员": {"common"}, "餐饮收银/前台": {"food"}},
            entries={
                "common": Option("common", "收银员", None),
                "food": Option("food", "餐饮收银/前台", None),
            },
            blocked=set(),
            retrieve=lambda *_: (
                [],
                [{"reference": "food", "label": "餐饮收银/前台", "qualifier": None}],
                False,
            ),
        )
        term = Term("position", "超市收银员", (ROW,))
        plan = prepare(SETTINGS, term, index)
        self.assertFalse(plan.groups)
        self.assertEqual(plan.resolve({}).results[0].verdict.target, "common")
        for row in (
            replace(ROW, relation="hard"),
            replace(ROW, path="intents.0.expectedPositionConceptCode"),
        ):
            guarded = prepare(SETTINGS, replace(term, rows=(row,)), index)
            self.assertFalse(guarded.groups[0]["options"])
            self.assertFalse(guarded.expand(1, ["餐饮收银/前台"]))
        index.exact["收银员"].add("another")
        self.assertTrue(prepare(SETTINGS, term, index).groups)

    def test_late_role_cue_displaces_a_weaker_topic_without_leaving_a_stale_code(self):
        index = lookup()
        names = {f"r{n}": f"渠道{n}运营" for n in range(14)}
        positions = terms(
            "position",
            names | {"test": "测试工程师", "build": "建筑项目经理/项目负责人"},
        )
        positions.names["项目负责人"] = "build"
        lookup_role = {
            "position": positions,
            "industry": index("industry"),
            "skill": index("skill"),
        }.__getitem__
        entry = {
            "kind": "work",
            "position": "商务专员",
            "activities": [
                *names.values(),
                "作为项目负责人，负责业务协调",
                "执行软件测试",
            ],
        }
        result = episode_terms(entry, lookup_role)
        self.assertEqual(len(result["position_keywords"]), 12)
        self.assertIn("商务专员", result["position_keywords"])
        self.assertIn("测试工程师", result["position_keywords"])
        self.assertNotIn("build", result["position_topic_codes"])
        self.assertEqual(
            set(result["position_topic_codes"]),
            {
                term["code"]
                for term in result["occupation_basis"]
                if term["kind"] == "position" and term["code"]
            },
        )
        self.assertEqual(result, episode_terms(entry, lookup_role))
        structured = episode_terms(
            {"kind": "project", "role": "项目负责人"}, lookup_role
        )
        self.assertEqual(structured["position_keywords"], ["项目负责人"])
        self.assertFalse(structured["position_topic_codes"])
        contextual = episode_terms(
            {"kind": "project", "activities": ["作为项目负责人，协调进度"]}, lookup_role
        )
        self.assertEqual(contextual["position_keywords"], ["项目负责人"])
        self.assertFalse(contextual["position_topic_codes"])

    def test_staged_roles_are_local_to_their_project_and_keep_their_qualifiers(self):
        text = "前期本人担任第二负责人，后期担任项目主任。曾担任学生会办公室主任。"
        fields = {"project_content": text}
        self.assertEqual(
            list(episode_declarations(fields)),
            [("position", "project_content", "项目主任")],
        )
        unit = {"kind": "project", "activities": [text]}
        actual = episode_terms(unit, lookup())
        self.assertEqual(
            actual["position_keywords"],
            ["第二负责人", "项目主任", "学生会办公室主任"],
        )
        self.assertFalse(actual["position_keys"])
        self.assertFalse(actual["position_topic_codes"])
        self.assertFalse(actual["industry_keywords"])
        self.assertNotIn("position", unit)
        known = {
            "position": terms("position", {"p1": "项目主任", "p2": "办公室主任"}),
            "industry": terms("industry", {"i1": "教育"}),
            "skill": terms("skill", {}),
        }
        indexed = episode_terms(unit, known.__getitem__)
        self.assertEqual(indexed["position_topic_codes"], ["p1"])
        self.assertFalse(indexed["industry_keywords"])
        for phrase in (
            "地区\t任职岗位\t项目主任、其他职位",
            "在该项目中担任项目主任 负责质量管理",
        ):
            entry = episode_terms(unit | {"activities": [phrase]}, known.__getitem__)
            self.assertEqual(entry["position_topic_codes"], ["p1"])
            self.assertFalse(entry["position_keys"])
        tutoring = episode_terms(
            unit | {"activities": ["负责学生课后作业辅导"]}, known.__getitem__
        )
        self.assertEqual(tutoring["industry_keywords"], ["教育"])
        for phrase in (
            "团队曾担任项目主任",
            "本人未担任项目主任",
            "计划后期担任项目主任",
            "客户在项目中担任项目主任",
            "合作单位经理曾担任项目主任",
            "负责项目主任培训",
            "担任项目主任助理",
            "同事负责，协助项目主任",
            "未担任第二负责人",
        ):
            self.assertNotIn(
                ("position", "project_content", "项目主任"),
                list(episode_declarations({"project_content": phrase})),
            )
            self.assertNotIn(
                "项目主任",
                episode_terms(unit | {"activities": [phrase]}, known.__getitem__)[
                    "position_keywords"
                ],
                phrase,
            )

    def test_joint_work_cues_must_share_an_affirmative_statement(self):
        index = lookup()
        catalog = {
            "position": terms("position", {"p1": "酒店前台", "p2": "工程制图"}),
            "industry": terms("industry", {"i2": "酒店"}),
            "skill": index("skill"),
        }

        def scan(text):
            return episode_terms(
                {"kind": "work", "activities": [text]}, catalog.__getitem__
            )

        role = scan("开房、退房")
        self.assertEqual(role["position_topic_codes"], ["p1"])
        self.assertEqual(role["industry_topic_codes"], ["i2"])
        self.assertFalse(role["position_keys"])
        self.assertEqual(scan("负责绘图及放样")["position_topic_codes"], ["p2"])
        self.assertFalse(scan("开发开房、退房系统")["industry_keywords"])
        for phrase in (
            "开房",
            "退房手续",
            "未参与绘图及放样",
            "开发开房、退房系统",
            "开房。退房",
            "同事负责开房、退房",
        ):
            self.assertFalse(scan(phrase)["position_keywords"], phrase)

    def test_work_tags_never_assert_employer_or_practice(self):
        html = """<div class="new-work-experiences__item">
            <div class="new-work-experiences__work-name">合成甲公司</div>
            <div class="new-work-experiences__work-job"><span class="new-work-experiences__work-job-title">经理</span></div>
            <div class="new-work-experiences__tags"><span>渠道销售</span><span>Spring Boot</span>
            <span>零售</span><span>企业客户</span><span>未使用Python</span></div></div>"""
        snapshot = {"items": extract(html.encode()), "sha256": "v1", "format": 1}
        records = [
            (
                "resume_work_experience",
                {"id": 7, "company_name": "合成甲公司", "position_title": "经理"},
            )
        ]
        self.assertNotIn("合成", str(snapshot))
        self.assertEqual(attach(snapshot, "v2", records), {})
        self.assertEqual(
            attach(
                snapshot, "v1", records + [(records[0][0], records[0][1] | {"id": 8})]
            ),
            {},
        )
        self.assertFalse(
            attach(dict(snapshot, items=snapshot["items"] * 2), "v1", records)
        )
        tags = attach(snapshot, "v1", records)[7]
        self.assertNotIn(tag_key("企业客户"), tags)
        unit = {"kind": "work"}
        fields = episode_terms(unit, lookup(), tags=tags)
        self.assertEqual(fields["position_topic_codes"], ["p1"])
        self.assertEqual(fields["industry_topic_codes"], ["i2"])
        self.assertEqual(fields["skill_topic_codes"], ["s1"])
        self.assertEqual(fields["position_keys"], [])
        self.assertEqual(unit, {"kind": "work"})
        self.assertFalse(
            episode_terms({"kind": "project"}, lookup(), tags=tags)["occupation_basis"]
        )
        self.assertFalse(
            episode_terms(
                unit | {"matching": {"historical": True}}, lookup(), tags=tags
            )["occupation_basis"]
        )

    def test_duties_contribute_controlled_action_names_without_asserting_a_job(self):
        lookup_term = lookup()
        job = job_terms(
            {
                "title": "渠道销售",
                "basic": {"industry_name": "母婴消费品"},
                "duties": [{"text": "负责维护新老客户。"}],
            },
            lookup_term,
        )
        self.assertIn("客户关系维护", job["position_action_keywords"])
        self.assertIn("p1", job["position_topic_codes"])
        unit = {
            "kind": "project",
            "activities": ["客户关系维护。团队使用Spring Boot。"],
        }
        fields = episode_terms(unit, lookup_term)
        self.assertIn("客户关系维护", fields["position_action_keywords"])
        self.assertNotIn("s1", fields["skill_topic_codes"])
        self.assertEqual(fields["position_keys"], [])
        self.assertEqual(fields["position_keywords"], [])
        self.assertEqual(
            episode_terms(unit, lookup_term, reviewed={"position": ["p3", "inactive"]})[
                "position_topic_codes"
            ],
            ["p3"],
        )

    def test_new_position_name_recognized_in_job_and_project_without_assigning_a_title(
        self,
    ):
        catalog = lookup()
        position = catalog("position")
        position.labels["p4"] = "景观设计"
        position.names["景观设计"] = "p4"
        doc = {"duties": [{"text": "负责景观设计和资料整理"}]}
        project = {"kind": "project", "activities": ["完成景观设计。"]}
        for fields in (job_terms(doc, catalog), episode_terms(project, catalog)):
            self.assertIn("p4", fields["position_topic_codes"])
            self.assertIn("景观设计", fields["position_action_keywords"])
            self.assertEqual(fields["position_keys"], [])
        for text in (
            "从未负责景观设计",
            "同事负责景观设计",
            "由技术组负责景观设计",
            "应聘景观设计师",
        ):
            fields = episode_terms(project | {"activities": [text]}, catalog)
            self.assertNotIn("p4", fields["position_topic_codes"])

    def test_combined_role_heading_seeds_alternatives_only_if_enabled(self):
        doc = {
            "title": "渠道销售/门店导购",
            "basic": {"industry_name": "零售"},
            "duties": [],
        }
        doc.update(job_terms(doc, lookup()))
        row = {
            "id": "3",
            "label": doc["title"],
            "kind": "role",
            "use": "recall",
            "enabled": True,
            "use_recall": False,
            "basis": "explicit",
        }
        self.assertTrue(
            {"渠道销售", "门店导购"} <= set(_baseline(doc, [row])["titles"])
        )
        for changed in (row | {"enabled": False}, row | {"adjustment": "review"}):
            plan = _baseline(doc, [changed])
            self.assertEqual(plan["titles"], [])
            self.assertEqual(plan["role_topics"], [])
        doc["condition_context"] = {"unavailable": ["3"]}
        self.assertFalse(_baseline(doc, [row])["titles"])
