import json
from unittest import TestCase
from unittest.mock import Mock

from pydantic import ValidationError
from sqlalchemy import create_engine

from app.core.config import Settings
from app.schemas.resume.profile import Basic
from app.services.resume.parsing import Parser


class ResumeDemographicsTests(TestCase):
    def setUp(self):
        engine = create_engine("sqlite://")
        self.addCleanup(engine.dispose)
        self.parser = Parser(
            Settings(_env_file=None, resume_parser_cloud_enabled=False), engine
        )

    def parse(self, content, extension="txt"):
        outcome = self.parser.parse(
            {"file_extension": extension}, 1, content.encode("utf-8")
        )
        self.assertIsNotNone(outcome.profile, outcome.failure_code)
        return outcome

    def html(
        self, source, *, print_gender="", print_name="测试人员", age="30岁 (1994年5月)"
    ):
        return self.parse(
            f"""<!doctype html><html><body>
            <div class="resume-basic-new">
              <div class="resume-basic-new__name">测试人员</div>
              <div class="resume-basic-new__gender"><img src="{source}"></div>
              <div class="resume-basic-new__meta-item">{age}</div>
            </div>
            <div><span class="print-basic-info__name">{print_name}</span>
              <div class="print-basic-info__metaprint"><span>{print_gender}</span><span>求职</span></div>
            </div>
            </body></html>""",
            "html",
        )

    def test_html_preserves_the_disclosed_age_and_partial_birth_date(self):
        asset = "gender-female@2x.12345678901234567890abcdefabcdef.png"
        source = f"//fecdn3.zhaopin.cn/rd6_zhaopin_com/assets/{asset}"
        outcome = self.html(source)
        basic = outcome.profile.basic
        self.assertEqual(
            (
                basic.reported_age,
                basic.birth_year,
                basic.birth_month,
                basic.birth_day,
                basic.gender_code,
            ),
            (30, 1994, 5, None, 2),
        )
        self.assertEqual(outcome.parser_version, "resume-local-v21")
        proof = {item.field: item for item in outcome.evidence}
        for field in ("reportedAge", "birthYear", "birthMonth"):
            self.assertIn(proof[f"basic.{field}"].quote, outcome.raw_text)
        self.assertEqual(proof["basic.genderCode"].quote, asset)
        self.assertIn("图标属性", proof["basic.genderCode"].location)
        self.assertNotIn(asset, outcome.raw_text)
        self.assertNotIn(source, outcome.raw_text)

    def test_html_print_gender_matches_candidate_and_conflicts_require_review(self):
        source = "https://fecdn1.zhaopin.cn/rd6_zhaopin_com/assets/gender-female.png"
        outcome = self.html(source, print_gender="女")
        self.assertEqual(outcome.profile.basic.gender_code, 2)
        self.assertEqual(
            next(
                item.quote
                for item in outcome.evidence
                if item.field == "basic.genderCode"
            ),
            "女",
        )
        unrelated = self.html(source, print_gender="男", print_name="其他候选人")
        self.assertEqual(unrelated.profile.basic.gender_code, 2)
        conflict = self.html(source, print_gender="男")
        self.assertIsNone(conflict.profile.basic.gender_code)
        self.assertIsNone(
            next(
                (
                    item
                    for item in conflict.evidence
                    if item.field == "basic.genderCode"
                ),
                None,
            )
        )
        self.assertTrue(
            any("基本信息出现不同" in warning for warning in conflict.warnings)
        )

    def test_html_rejects_unrelated_assets_and_imprecise_age(self):
        for source in (
            "https://fecdn1.zhaopin.cn.example.test/rd6_zhaopin_com/assets/gender-female.png",
            "https://fecdn1.zhaopin.cn/other/assets/gender-female.png",
            "https://fecdn1.zhaopin.cn/rd6_zhaopin_com/assets/person-pink.png",
            "https://fecdn1.zhaopin.cn:443/rd6_zhaopin_com/assets/gender-female.png",
        ):
            with self.subTest(source=source):
                outcome = self.html(source, age="30-35岁")
                self.assertIsNone(outcome.profile.basic.gender_code)
                self.assertIsNone(outcome.profile.basic.reported_age)
                self.assertIsNone(outcome.profile.basic.birth_year)

    def test_labeled_age_and_gender_accept_split_and_inline_header_fields(self):
        for raw, expected_age, expected_gender in (
            ("姓名：测试人员\n年 龄：29\n性 别：男", 29, 1),
            ("姓名：测试人员\n年龄：\n29\n性别：\n女", 29, 2),
            ("姓名：测试人员\t年龄：29岁\t性别：女\t住址：测试市", 29, 2),
            ("姓名：测试人员 | 29岁 | 城市：测试市", 29, None),
        ):
            with self.subTest(raw=raw):
                outcome = self.parse(raw)
                self.assertEqual(outcome.profile.basic.reported_age, expected_age)
                self.assertEqual(outcome.profile.basic.gender_code, expected_gender)
                self.assertIsNone(outcome.profile.basic.birth_year)
                self.assertTrue(
                    all(item.quote in outcome.raw_text for item in outcome.evidence)
                )

    def test_text_does_not_infer_age_gender_or_prefer_conflicting_values(self):
        for raw in (
            "姓名：测试人员\n年龄：30—35岁\n工作经验：8年",
            "姓名：测试人员 | 家属31岁 | 工作经验：8年",
            "姓名：测试人员\n工作经历\n性别：女\n年龄：29岁",
            "姓名：测试人员\n年龄：121岁\n年龄：-5岁\n男士服饰",
            "姓名：测试人员\n年龄：29\n年龄：30\n性别：男\n性别：女",
            "姓名：测试人员\n姓名：另一个人\n年龄：29\n性别：男",
        ):
            with self.subTest(raw=raw):
                outcome = self.parse(raw)
                self.assertIsNone(outcome.profile.basic.reported_age)
                self.assertIsNone(outcome.profile.basic.gender_code)
                self.assertIsNone(outcome.profile.basic.birth_year)
        self.assertEqual(Basic(reportedAge=0).reported_age, 0)
        self.assertEqual(Basic(reportedAge=120).reported_age, 120)
        for age in (-1, 121, True, "29"):
            with self.assertRaises(ValidationError):
                Basic(reportedAge=age)

    def test_cloud_profile_uses_only_locally_verified_demographic_fields(self):
        self.parser.settings.resume_parser_cloud_enabled = True
        self.parser.cloud = Mock()
        self.parser.cloud.mapping.return_value = (
            json.dumps(
                {
                    "profile": {
                        "basic": {
                            "name": "测试人员",
                            "reportedAge": 99,
                            "genderCode": 2,
                        }
                    },
                    "evidence": [
                        {"field": "basic.name", "quote": "姓名：测试人员"},
                        {"field": "basic.reportedAge", "quote": "年龄：99岁"},
                        {"field": "basic.genderCode", "quote": "性别：女"},
                    ],
                }
            ),
            False,
        )
        result = self.parse(
            "姓名：测试人员\n年龄：29岁\n工作经历\n年龄：99岁\n性别：女"
        )
        self.assertEqual(result.profile.basic.reported_age, 29)
        self.assertIsNone(result.profile.basic.gender_code)
        self.assertEqual(
            next(
                item.quote
                for item in result.evidence
                if item.field == "basic.reportedAge"
            ),
            "年龄：29岁",
        )
        self.assertFalse(
            any(item.field == "basic.genderCode" for item in result.evidence)
        )
