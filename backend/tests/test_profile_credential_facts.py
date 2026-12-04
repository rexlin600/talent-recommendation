import json
import unittest
from datetime import date, datetime

from app.common.util.resume_file_util import SourceText
from app.common.util.resume_mapping_util import validate_mapped_profile
from app.services.talent.profile_credential_facts import credential_facts

TODAY = date(2026, 12, 3)


def certificate(name, **fields):
    return {
        "resume_id": 11,
        "id": 21,
        "certificate_name": name,
        **fields,
    }


def frozen(certificates=(), statement=None, work=None):
    return {
        "primary_resume_id": 11,
        "sources": [
            {"resume_id": 11, "revision": 4},
            {"resume_id": 12, "revision": 2},
        ],
        "facts": {
            "resume_certificate": certificates,
            "resume_self_evaluation": [
                {"resume_id": 11, "id": 31, "summary": statement}
            ],
            "resume_work_experience": [
                {"resume_id": 11, "id": 41, "responsibilities": work}
            ],
        },
    }


class CredentialFactsTests(unittest.TestCase):
    def test_cloud_excerpt_inside_a_denial_does_not_prove_possession(self):
        model_reply = json.dumps(
            {
                "profile": {"certificates": [{"certificateName": "C1驾驶证"}]},
                "evidence": [
                    {"field": "certificates.0.certificateName", "quote": "C1驾驶证"}
                ],
            }
        )
        for line in ("尚未取得C1驾驶证", "希望考取C1驾驶证", "岗位要求持有C1驾驶证"):
            with self.subTest(line=line):
                profile, _, _ = validate_mapped_profile(model_reply, SourceText(line))
                self.assertEqual(profile.certificates, [])
        profile, _, _ = validate_mapped_profile(
            model_reply, SourceText("本人持有C1驾驶证")
        )
        self.assertEqual(profile.certificates[0].certificate_name, "C1驾驶证")

    def test_keeps_class_scope_dates_and_source_without_claiming_verification(self):
        (fact,) = credential_facts(
            frozen(
                [
                    certificate(
                        "中华人民共和国机动车驾驶证",
                        certificate_id=91,
                        issuer_name="签发机关",
                        credential_scope="中国；准驾车型：Ｃ１、Ｄ",
                        issued_on="2022-01-02",
                        valid_from=date(2022, 1, 2),
                        valid_until="2028-01-02",
                    )
                ]
            ),
            datetime(2026, 12, 3, 14, 40),
        )
        self.assertEqual(fact["family"], "driver_license")
        self.assertEqual(fact["licenseClasses"], ["C1", "D"])
        self.assertEqual(fact["credentialScope"], "中国；准驾车型：Ｃ１、Ｄ")
        self.assertEqual(fact["issuerName"], "签发机关")
        self.assertEqual(fact["certificateId"], "91")
        self.assertEqual(fact["issuedOn"], "2022-01-02")
        self.assertEqual(fact["validFrom"], "2022-01-02")
        self.assertEqual(fact["validUntil"], "2028-01-02")
        self.assertEqual(fact["possessionStatus"], "reported")
        self.assertEqual(fact["validityStatus"], "valid")
        self.assertEqual(fact["verificationStatus"], "unverified")
        self.assertEqual(
            fact["source"],
            {
                "resumeId": "11",
                "revision": 4,
                "sourceType": "resume_certificate",
                "recordId": "21",
                "snippet": "中华人民共和国机动车驾驶证",
            },
        )

    def test_generic_license_claim_does_not_invent_a_class_or_validity(self):
        structured, stated = credential_facts(
            frozen([certificate("驾照", certificate_id=91)], statement="我有驾照。"),
            TODAY,
        )
        for fact in (structured, stated):
            self.assertEqual(fact["family"], "driver_license")
            self.assertEqual(fact["licenseClasses"], [])
            self.assertEqual(fact["possessionStatus"], "reported")
            self.assertEqual(fact["validityStatus"], "unknown")
            self.assertEqual(fact["verificationStatus"], "unverified")

    def test_keeps_only_approved_secondary_rows_and_keeps_historical_claim_separate(
        self,
    ):
        adopted, previous = credential_facts(
            frozen(
                [
                    certificate("C1驾照", resume_id=12),
                    certificate(
                        "C2驾照",
                        resume_id=12,
                        id=22,
                        supplement_id=51,
                        valid_until="2029-01-02",
                    ),
                ],
                statement="本人曾持有C1驾驶证。",
            ),
            TODAY,
        )
        self.assertEqual(adopted["licenseClasses"], ["C2"])
        self.assertEqual(adopted["source"]["supplementId"], "51")
        self.assertEqual(adopted["source"]["revision"], 2)
        self.assertEqual(adopted["possessionStatus"], "historical")
        self.assertEqual(adopted["validityStatus"], "valid")
        self.assertEqual(previous["possessionStatus"], "historical")
        self.assertEqual(previous["validityStatus"], "unknown")

    def test_date_and_note_states_stay_separate_from_possession(self):
        expected = (
            ({"valid_until": "2026-12-02"}, "expired"),
            ({"valid_until": "2026-12-03"}, "valid"),
            ({"valid_from": "2027-01-01"}, "not_yet_valid"),
            ({"issued_on": "2027-01-01", "valid_until": "2026-01-01"}, "unknown"),
            ({"validity_note": "长期有效"}, "valid"),
            ({"validity_note": "有效期至2028年1月"}, "unknown"),
            ({"validity_note": "已吊销", "valid_until": "2028-01-02"}, "revoked"),
            ({"validity_note": "暂扣", "valid_until": "2028-01-02"}, "suspended"),
            ({"validity_note": "已过期", "valid_until": "2028-01-02"}, "unknown"),
            ({"validity_note": "未吊销"}, "unknown"),
        )
        for fields, status in expected:
            with self.subTest(fields=fields):
                (fact,) = credential_facts(
                    frozen([certificate("驾照 C1", **fields)]), TODAY
                )
                self.assertEqual(fact["validityStatus"], status)
                self.assertEqual(fact["validityNote"], fields.get("validity_note"))
                self.assertEqual(fact["possessionStatus"], "reported")

    def test_applies_scope_classes_only_to_driver_licenses_and_keeps_conflicts_visible(
        self,
    ):
        forklift, other, conflict = credential_facts(
            frozen(
                [
                    certificate("叉车驾驶证"),
                    certificate("安全管理资格证", credential_scope="C1"),
                    certificate("C1驾照", credential_scope="C2"),
                ]
            ),
            TODAY,
        )
        self.assertEqual(forklift["family"], "other")
        self.assertEqual(other["family"], "other")
        self.assertEqual(other["licenseClasses"], [])
        self.assertEqual(conflict["family"], "driver_license")
        self.assertEqual(conflict["licenseClasses"], [])
        self.assertEqual(conflict["name"], "C1驾照")
        self.assertEqual(conflict["credentialScope"], "C2")

    def test_does_not_infer_license_from_grade_intent_driving_car_or_hiring_conditions(
        self,
    ):
        facts = credential_facts(
            frozen(
                [certificate("C1", certificate_id=91), certificate("C1驾照培训")],
                statement=(
                    "英语 C1。本人希望考取C1驾照；会开车，自带车；"
                    "本人尚未取得驾照；有驾照优先；"
                    "招聘要求：有驾照，三年经验；驾照：无。"
                ),
                work="负责陪同持有C1驾照的客户；岗位要求：销售，持有C1驾照。",
            ),
            TODAY,
        )
        self.assertEqual(facts, [])

    def test_extracts_only_attributable_assertions_from_free_text(self):
        claims = credential_facts(
            frozen(
                statement="1. 现持有Ｃ１类驾照（长期有效）；驾照：C2",
                work="须持有C1驾照。本人持有D驾驶证，负责驾驶车辆。",
            ),
            TODAY,
        )
        self.assertEqual(
            [claim["licenseClasses"] for claim in claims], [["C1"], ["C2"], ["D"]]
        )
        self.assertEqual(
            [claim["validityStatus"] for claim in claims],
            ["valid", "unknown", "unknown"],
        )
        self.assertEqual(claims[0]["source"]["snippet"], "现持有Ｃ１类驾照（长期有效）")

    def test_seeded_class_alias_requires_matching_issuer_and_class(self):
        source = frozen(
            [
                certificate("C1", certificate_id=91),
                certificate("C1", certificate_id=91, issuer_name="语言测评机构"),
                certificate("C2", certificate_id=91, issuer_name="示例车管所"),
                certificate("C1", certificate_id=91, issuer_name="示例车管所"),
                certificate("机动车驾驶证（小型自动挡汽车·C2）"),
            ]
        )
        source["knowledge"] = {
            "certificate": {
                "91": {
                    "label": "机动车驾驶证（小型汽车·C1）",
                    "qualifier": "示例车管所",
                }
            }
        }
        facts = credential_facts(source, TODAY)
        self.assertEqual([fact["licenseClasses"] for fact in facts], [["C1"], ["C2"]])

    def test_keeps_document_numbers_out_of_disclosures_and_sources(self):
        number = "１１０１０１ １９９００１０１ １２３Ｘ"
        license_number = "N-98765432100"
        (fact,) = credential_facts(
            frozen(
                [
                    certificate(
                        f"C1驾照，驾驶证号码：{license_number}",
                        credential_scope=f"中国；公民身份号码：{number}",
                        validity_note=f"有效期至2028-01-02；证件编号：{license_number}",
                    )
                ]
            ),
            TODAY,
        )
        self.assertEqual(fact["family"], "driver_license")
        self.assertEqual(fact["licenseClasses"], ["C1"])
        self.assertEqual(fact["credentialScope"], "中国；公民身份号码：****")
        self.assertEqual(fact["validityNote"], "有效期至2028-01-02；证件编号：****")
        self.assertEqual(fact["source"]["snippet"], "C1驾照，驾驶证号码：****")
