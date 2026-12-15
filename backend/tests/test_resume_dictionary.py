import unittest
from unittest.mock import Mock, patch

from sqlalchemy import create_engine, text

from app.dao.knowledge.regions import region_options
from app.schemas.resume.profile import Intent, ResumeProfile
from app.services.resume.dictionary import (
    normalize_resume_dictionaries,
    resume_dictionary_labels,
    selected_resume_education_terms,
    selected_resume_regions,
    write_reviewed_demographics,
)
from app.services.resume.mapping_index import occurrence_values, same_occurrence


class ResumeDictionaryTests(unittest.TestCase):
    def normalize(self, source, entries, reviewed=None):
        profile = ResumeProfile.model_validate(source)
        with patch("app.services.resume.dictionary._catalog_entries") as read:
            read.side_effect = lambda _, catalog, *args, **kwargs: entries.get(
                catalog.name, []
            )
            output = normalize_resume_dictionaries(Mock(), profile, reviewed)
        self.assertEqual(profile, ResumeProfile.model_validate(source))
        return output

    def test_source_scoped_review_preserves_an_active_reference_without_an_alias(self):
        source = {
            "work": [{"positionTitle": "采购助理"}],
            "projects": [{"positionTitle": "采购助理"}],
        }
        entries = {
            "kb_position": [
                {
                    "concept_code": "ZW0000000001",
                    "concept_name": "采购助理",
                    "aliases": [],
                },
                {
                    "concept_code": "ZW0000000002",
                    "concept_name": "采购专员",
                    "aliases": [],
                },
            ],
        }
        reviewed = {"work.0.positionConceptCode": "ZW0000000002"}
        profile = self.normalize(source, entries, reviewed)
        self.assertEqual(profile.work[0].position_concept_code, "ZW0000000002")
        self.assertEqual(profile.projects[0].position_concept_code, "ZW0000000001")
        entries["kb_position"].pop()
        profile = self.normalize(source, entries, reviewed)
        self.assertEqual(profile.work[0].position_concept_code, "ZW0000000001")

    def test_ignored_review_suppresses_automatic_mapping_only_for_that_path(self):
        profile = self.normalize(
            {"work": [{"companyName": "同名机构"}, {"companyName": "同名机构"}]},
            {"kb_company": [{"id": 88, "company_name": "同名机构", "aliases": []}]},
            {"work.0.companyId": None},
        )
        self.assertEqual([row.company_id for row in profile.work], [None, "88"])

    def test_explicit_alias_is_scoped_to_education_level(self):
        entries = {
            "kb_school": [{"id": 1, "school_name": "门业学院", "aliases": []}],
            "kb_major": [
                {
                    "major_code": "MA0000000001",
                    "major_name": "工程及技术",
                    "aliases": ["工程技术"],
                    "catalog_kind": "高职专科",
                },
                {
                    "major_code": "MA0000000002",
                    "major_name": "工程技术",
                    "aliases": [],
                    "catalog_kind": "本科",
                },
            ],
        }
        profile = self.normalize(
            {
                "education": [
                    {
                        "schoolName": "⻔业学院",
                        "majorName": "工程技术",
                        "educationLevel": 2,
                    },
                    {"majorName": "工程技术", "educationLevel": 3},
                    {"majorName": "未知专业"},
                ]
            },
            entries,
        )
        self.assertEqual(profile.education[0].school_name, "⻔业学院")
        self.assertEqual(profile.education[0].school_id, "1")
        self.assertEqual(
            [item.major_concept_code for item in profile.education],
            ["MA0000000001", "MA0000000002", None],
        )

    def test_conflicting_codes_ambiguity_and_existing_reference(self):
        entries = {
            "kb_position": [
                {
                    "concept_code": "ZW0000000001",
                    "concept_name": "采购助理",
                    "aliases": ["采购专员助理"],
                },
                {
                    "concept_code": "ZW0000000002",
                    "concept_name": "行政助理",
                    "aliases": ["办公室助理"],
                },
                {
                    "concept_code": "ZW0000000003",
                    "concept_name": "综合助理",
                    "aliases": ["办公室助理"],
                },
            ]
        }
        profile = self.normalize(
            {
                "intents": [
                    {
                        "expectedTitle": "采购助理",
                        "expectedPositionConceptCode": "ZW0000000002",
                    },
                    {"expectedTitle": "办公室助理"},
                    {
                        "expectedTitle": "办公室助理",
                        "expectedPositionConceptCode": "ZW0000000003",
                    },
                    {"expectedPositionConceptCode": "ZW0000000002"},
                    {"expectedPositionConceptCode": "ZW0000000099"},
                    {
                        "expectedTitle": "完全不同的岗位",
                        "expectedPositionConceptCode": "ZW0000000001",
                    },
                ]
            },
            entries,
        )
        self.assertEqual(
            [item.expected_position_concept_code for item in profile.intents],
            ["ZW0000000001", None, "ZW0000000003", "ZW0000000002", None, None],
        )

    def test_explicit_education_choices_must_match_name_and_catalog(self):
        profile = ResumeProfile.model_validate(
            {
                "education": [
                    {
                        "schoolName": "合成大学",
                        "schoolId": "1",
                        "majorName": "行政管理",
                        "majorConceptCode": "MA0000000002",
                        "educationLevel": 3,
                    },
                    {
                        "schoolName": "另一所大学",
                        "schoolId": "1",
                        "majorName": "行政管理",
                        "majorConceptCode": "MA0000000002",
                        "educationLevel": 2,
                    },
                ]
            }
        )
        reviewed = {
            "education.0.schoolId": None,
            "education.0.majorConceptCode": "MA0000000001",
            "education.1.schoolId": None,
            "education.1.majorConceptCode": "MA0000000003",
        }
        entries = {
            "kb_school": [{"id": 1, "school_name": "合成大学"}],
            "kb_major": [
                {
                    "major_code": "MA0000000002",
                    "major_name": "行政管理",
                    "catalog_kind": "职业本科",
                }
            ],
        }
        with patch("app.services.resume.dictionary._catalog_entries") as read:
            read.side_effect = lambda _, catalog, **kwargs: entries[catalog.name]
            self.assertEqual(
                selected_resume_education_terms(Mock(), profile, reviewed),
                {
                    "education.0.schoolId": "1",
                    "education.0.majorConceptCode": "MA0000000002",
                },
            )

    def test_expected_city_preserves_text_and_resolves_only_unique_regions(self):
        source = {
            "intents": [
                {"expectedCity": " ［深圳］ "},
                {"expectedCity": "广东省"},
                {"expectedCity": "朝阳区", "expectedCityCode": "110105"},
                {"expectedCity": "深圳、广州"},
                {"expectedCity": "未知地区", "expectedCityCode": "440300"},
                {"expectedCityCode": "440300"},
                {"expectedCityCode": "999999"},
                {"expectedCity": "深圳市", "expectedCityCode": "440100"},
            ]
        }
        regions = {
            "kb_region": [
                {"region_code": code, "region_name": name, "aliases": aliases}
                for code, name, aliases in (
                    ("440000", "广东省", ["广东"]),
                    ("440100", "广州市", ["广州", "深圳、广州"]),
                    ("440300", "深圳市", ["深圳"]),
                    ("110105", "朝阳区", None),
                    ("220104", "朝阳区", None),
                )
            ]
        }
        result = self.normalize(source, regions)
        self.assertEqual(
            [item.expected_city_raw for item in result.intents],
            [item.get("expectedCity") for item in source["intents"]],
        )
        self.assertEqual(
            [item.expected_city for item in result.intents],
            ["深圳市", "广东省", None, None, None, None, None, "深圳市"],
        )
        self.assertEqual(
            [item.expected_city_code for item in result.intents],
            ["440300", "440000", None, None, None, None, None, "440300"],
        )

    def test_expected_city_uses_parent_codes_to_disambiguate_districts(self):
        regions = {
            "kb_region": [
                {
                    "region_code": code,
                    "region_name": name,
                    "aliases": aliases,
                    "parent_code": parent,
                }
                for code, name, aliases, parent in (
                    ("110000", "北京市", ["北京"], None),
                    ("110105", "朝阳区", None, "110000"),
                    ("220100", "长春市", ["长春"], "220000"),
                    ("220104", "朝阳区", None, "220100"),
                    ("440000", "广东省", ["广东"], None),
                    ("440300", "深圳市", ["深圳"], "440000"),
                    ("440309", "龙华区", None, "440300"),
                )
            ]
        }
        cases = {
            "[北京-朝阳区]": "110105",
            "［长春－朝阳区］": "220104",
            "广东 — 深圳市 — 龙华区": "440309",
            "广东/深圳市/龙华区": "440309",
            "深圳-龙华区": "440309",
            "北京-龙华区": None,
            "北京-深圳市": None,
            "深圳--龙华区": None,
        }
        source = {"intents": [{"expectedCity": city} for city in cases]}
        result = self.normalize(source, regions)
        self.assertEqual(
            [item.expected_city_raw for item in result.intents], list(cases)
        )
        self.assertEqual(
            [item.expected_city_code for item in result.intents], list(cases.values())
        )
        self.assertEqual(
            [item.expected_city for item in result.intents],
            ["朝阳区", "朝阳区", "龙华区", "龙华区", "龙华区", None, None, None],
        )

    def test_scoped_region_review_persists_without_overwriting_source(self):
        entries = {
            "kb_region": [
                {
                    "region_code": "110000",
                    "region_name": "北京市",
                    "aliases": ["北京"],
                    "parent_code": None,
                },
                {
                    "region_code": "110105",
                    "region_name": "朝阳区",
                    "aliases": [],
                    "parent_code": "110000",
                },
                {
                    "region_code": "220104",
                    "region_name": "朝阳区",
                    "aliases": [],
                    "parent_code": "220100",
                },
                {
                    "region_code": "510100",
                    "region_name": "成都市",
                    "aliases": ["成都", "四川成都"],
                    "parent_code": "510000",
                },
            ]
        }
        profile = self.normalize(
            {
                "basic": {"currentLocation": "朝阳区"},
                "intents": [{"expectedCity": "朝阳区"}, {"expectedCity": "四川成都"}],
            },
            entries,
        )
        before = list(occurrence_values(profile))
        self.assertEqual(
            [(row["path"], row["status"]) for row in before],
            [
                ("basic.currentCityCode", "pending"),
                ("intents.0.expectedCityCode", "pending"),
                ("intents.1.expectedCityCode", "mapped"),
            ],
        )
        write_reviewed_demographics(
            profile, {"basic.currentCityCode"}, "110105", "朝阳区"
        )
        saved = self.normalize(
            profile.model_dump(), entries, {"basic.currentCityCode": "110105"}
        )
        self.assertEqual(saved.basic.current_city_code, "110105")
        self.assertEqual(saved.basic.current_location_raw, "朝阳区")
        self.assertIsNone(saved.intents[0].expected_city_code)
        self.assertEqual(saved.intents[1].expected_city, "成都市")
        self.assertTrue(same_occurrence(before[0], next(occurrence_values(saved))))

    def test_demographics_normalize_without_losing_originals_on_roundtrip(self):
        raw_location = "北京 朝阳区（住址距工作地 1.2km）"
        source = {
            "basic": {"ethnicity": " 汉 ", "currentLocation": raw_location},
            "intents": [{"expectedTitle": "运维", "expectedCity": "[北京-朝阳区]"}],
        }
        entries = {
            "kb_ethnicity": [
                {"ethnicity_code": "HA", "ethnicity_name": "汉族", "aliases": ["汉"]}
            ],
            "kb_region": [
                {
                    "region_code": "110000",
                    "region_name": "北京市",
                    "aliases": ["北京"],
                    "parent_code": None,
                },
                {
                    "region_code": "110105",
                    "region_name": "朝阳区",
                    "aliases": [],
                    "parent_code": "110000",
                },
            ],
        }
        result = self.normalize(source, entries)
        self.assertEqual(
            (result.basic.ethnicity, result.basic.ethnicity_raw), ("汉族", " 汉 ")
        )
        self.assertEqual(result.basic.ethnicity_code, "HA")
        self.assertEqual(
            (result.basic.current_location, result.basic.current_city_code),
            ("朝阳区", "110105"),
        )
        self.assertEqual(result.basic.current_location_raw, raw_location)
        self.assertEqual(self.normalize(result.model_dump(), entries), result)
        before = list(occurrence_values(ResumeProfile.model_validate(source)))
        after = list(occurrence_values(result))
        self.assertTrue(
            all(
                same_occurrence(old, new)
                for old, new in zip(before, after, strict=True)
            )
        )
        self.assertEqual([row["status"] for row in before], ["pending"] * 3)
        self.assertEqual(
            [row["status"] for row in after], ["pending", "mapped", "mapped"]
        )

        edited = result.model_dump()
        edited["basic"].update(ethnicity="未记录", ethnicity_raw=None)
        edited["intents"][0].update(expected_city=None, expected_city_raw=None)
        result = self.normalize(edited, entries)
        self.assertEqual(
            (result.basic.ethnicity, result.basic.ethnicity_raw), (None, "未记录")
        )
        self.assertIsNone(result.intents[0].expected_city)
        self.assertIsNone(result.intents[0].expected_city_raw)
        self.assertIsNone(result.intents[0].expected_city_code)

    def test_ethnicity_requires_source_and_resolves_human_review_by_path(self):
        raw = "合成多义名称"
        entries = {
            "kb_ethnicity": [
                {"ethnicity_code": "HA", "ethnicity_name": "汉族", "aliases": [raw]},
                {"ethnicity_code": "HU", "ethnicity_name": "回族", "aliases": [raw]},
            ]
        }
        source = {
            "basic": {"ethnicity": raw, "ethnicityCode": "HA", "nativePlace": "北京"}
        }
        pending = self.normalize(source, entries)
        self.assertEqual(
            (pending.basic.ethnicity, pending.basic.ethnicity_raw), (None, raw)
        )
        self.assertIsNone(pending.basic.ethnicity_code)
        self.assertEqual(list(occurrence_values(pending)), [])
        reviewed = self.normalize(
            pending.model_dump(), entries, {"basic.ethnicityCode": "HU"}
        )
        self.assertEqual(
            (reviewed.basic.ethnicity, reviewed.basic.ethnicity_code), ("回族", "HU")
        )
        self.assertEqual(list(occurrence_values(reviewed)), [])
        absent = self.normalize(
            {"basic": {"nativePlace": "北京", "ethnicityCode": "HA"}}, entries
        )
        self.assertIsNone(absent.basic.ethnicity_code)
        self.assertEqual(list(occurrence_values(absent)), [])

    def test_region_lookup_is_optional_and_exposes_canonical_label(self):
        profile = ResumeProfile.model_validate(
            {
                "basic": {"ethnicity": "汉族"},
                "intents": [{"expectedCity": "深圳", "expectedCityCode": "440300"}],
            }
        )
        engine = create_engine("sqlite://")
        self.addCleanup(engine.dispose)
        with engine.begin() as connection:
            missing = normalize_resume_dictionaries(connection, profile)
            self.assertEqual(
                (missing.basic.ethnicity, missing.basic.ethnicity_code), ("汉族", "HA")
            )
            self.assertEqual(missing.basic.ethnicity_raw, "汉族")
            self.assertIsNone(missing.intents[0].expected_city)
            self.assertEqual(missing.intents[0].expected_city_raw, "深圳")
            self.assertIsNone(missing.intents[0].expected_city_code)
            self.assertEqual(resume_dictionary_labels(connection, profile), {})

            connection.execute(
                text(
                    "CREATE TABLE kb_region (region_code TEXT PRIMARY KEY, region_name TEXT, "
                    "parent_code TEXT, level_no INTEGER, state INTEGER, is_deleted INTEGER)"
                )
            )
            connection.execute(
                text(
                    "INSERT INTO kb_region VALUES ('440300', '深圳市', '440000', 2, 1, 0)"
                )
            )
            self.assertEqual(
                resume_dictionary_labels(connection, profile),
                {"region": {"440300": "深圳市"}},
            )

            connection.execute(
                text(
                    "INSERT INTO kb_region VALUES "
                    "('440000', '广东省', NULL, 1, 1, 0), "
                    "('320000', '江苏省', NULL, 1, 1, 0), "
                    "('320100', '南京市', '320000', 2, 1, 0), "
                    "('320106', '鼓楼区', '320100', 3, 1, 0), "
                    "('350000', '福建省', NULL, 1, 1, 0), "
                    "('350100', '福州市', '350000', 2, 1, 0), "
                    "('350102', '鼓楼区', '350100', 3, 1, 0), "
                    "('110000', '北京市', NULL, 1, 1, 0), "
                    "('110108', '海淀区', '110000', 3, 1, 0), "
                    "('460000', '海南省', NULL, 1, 1, 0), "
                    "('469001', '五指山市', '460000', 3, 1, 0), "
                    "('440309', '龙华区', '440300', 3, 2, 0)"
                )
            )
            profile.basic.current_city_code = "320106"
            profile.intents.extend(
                Intent(expected_city_code=code)
                for code in ("320000", "350102", "110108", "469001", "440309", "999999")
            )
            labels = resume_dictionary_labels(connection, profile)
            self.assertEqual(
                labels["regionPath"],
                {
                    "110108": "北京市/海淀区",
                    "320000": "江苏省",
                    "320106": "江苏省/南京市/鼓楼区",
                    "350102": "福建省/福州市/鼓楼区",
                    "440300": "广东省/深圳市",
                    "469001": "海南省/五指山市",
                },
            )
            self.assertEqual(labels["region"]["440309"], "龙华区")
            self.assertNotIn("999999", labels["region"])

    def test_region_options_and_manual_selections_require_an_enabled_path(self):
        engine = create_engine("sqlite://")
        self.addCleanup(engine.dispose)
        with engine.begin() as connection:
            connection.execute(
                text(
                    "CREATE TABLE kb_region (region_code TEXT PRIMARY KEY, region_name TEXT, "
                    "parent_code TEXT, level_no INTEGER, state INTEGER, is_deleted INTEGER, aliases JSON)"
                )
            )
            connection.execute(
                text(
                    "INSERT INTO kb_region VALUES "
                    "('110000', '北京市', NULL, 1, 1, 0, '[\"北京\"]'), "
                    "('110105', '朝阳区', '110000', 3, 1, 0, NULL), "
                    "('220000', '吉林省', NULL, 1, 1, 0, NULL), "
                    "('220100', '长春市', '220000', 2, 1, 0, NULL), "
                    "('220104', '朝阳区', '220100', 3, 1, 0, NULL), "
                    "('440000', '广东省', NULL, 1, 1, 0, NULL), "
                    "('440300', '深圳市', '440000', 2, 2, 0, NULL), "
                    "('440309', '龙华区', '440300', 3, 1, 0, NULL), "
                    "('440100', '广州市', '440000', 2, 1, 1, NULL)"
                )
            )
            options = {option.code: option for option in region_options(connection)}
            self.assertEqual(
                set(options),
                {"110000", "110105", "220000", "220100", "220104", "440000"},
            )
            self.assertEqual(options["110000"].aliases, ["北京"])
            self.assertEqual(options["110105"].parent_code, "110000")
            profile = ResumeProfile.model_validate(
                {
                    "basic": {
                        "currentLocation": "北京市/朝阳区",
                        "currentCityCode": "110105",
                    },
                    "intents": [
                        {
                            "expectedCity": "吉林省/长春市/朝阳区",
                            "expectedCityCode": "220104",
                        },
                        {"expectedCity": "北京市/朝阳区", "expectedCityCode": "220104"},
                        {
                            "expectedCity": "广东省/深圳市/龙华区",
                            "expectedCityCode": "440309",
                        },
                        {
                            "expectedCity": "朝阳区",
                            "expectedCityCode": "110105",
                            "expectedCityRaw": "朝阳",
                        },
                    ],
                }
            )
            self.assertEqual(
                selected_resume_regions(connection, profile),
                {
                    "basic.currentCityCode": "110105",
                    "intents.0.expectedCityCode": "220104",
                },
            )

    def test_skill_and_certificate_qualifiers_prevent_mismatches(self):
        entries = {
            "kb_skill": [
                {
                    "concept_code": "TOOL1",
                    "concept_name": "合成工具",
                    "aliases": ["共同名"],
                    "skill_kind": "TOOL",
                },
                {
                    "concept_code": "SKILL1",
                    "concept_name": "合成能力",
                    "aliases": ["共同名"],
                    "skill_kind": "SKILL",
                },
            ],
            "kb_certificate": [
                {
                    "id": 17,
                    "certificate_name": "合成资质",
                    "aliases": [],
                    "issuer_name": "甲机构",
                },
                {
                    "id": 18,
                    "certificate_name": "合成资质",
                    "aliases": [],
                    "issuer_name": "乙机构",
                },
            ],
        }
        profile = self.normalize(
            {
                "skills": [
                    {"skillName": "共同名", "skillType": 1},
                    {"skillName": "共同名", "skillType": 2},
                ],
                "certificates": [
                    {"certificateName": "合成资质", "issuerName": "乙机构"},
                    {"certificateName": "合成资质"},
                ],
            },
            entries,
        )
        self.assertEqual(
            [item.concept_code for item in profile.skills], ["SKILL1", "TOOL1"]
        )
        self.assertEqual(
            [item.certificate_id for item in profile.certificates], ["18", None]
        )
