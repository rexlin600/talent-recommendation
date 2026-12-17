"""Rules for identifying existing talent and presenting safe review evidence."""

import unittest
from datetime import datetime
from unittest.mock import Mock, patch

from cryptography.fernet import Fernet
from pydantic import SecretStr

from app.common.enums.resume_enums import ResumeStatus
from app.common.enums.talent_enums import MatchStatus
from app.common.util.resume_crypto_util import ResumeCrypto
from app.schemas.resume.profile import ResumeProfile
from app.services.talent import matching
from app.services.talent.identity import profile_prints

FETCHED_AT = datetime(2026, 12, 2)
CONTACT = "Case.Name@example.invalid"
PEER = 31
OTHER = 32


def profile(
    *, name="合成测试", email=CONTACT, birth_year=None, work_from=2020, work_to=2021
):
    return ResumeProfile.model_validate(
        {
            "basic": {"name": name, "birthYear": birth_year},
            "contacts": [{"contactType": 2, "value": email}] if email else [],
            "work": [
                {
                    "companyName": "合成公司",
                    "startDate": f"{work_from}-01-01",
                    "startPrecision": 1,
                    "endDate": f"{work_to}-01-01",
                    "endPrecision": 1,
                }
            ],
        }
    )


class TalentMatchingRuleTests(unittest.TestCase):
    def setUp(self):
        self.crypto = ResumeCrypto(SecretStr(Fernet.generate_key().decode()))
        self.connection = Mock()
        self.dao = self.enterContext(patch.object(matching, "dao", autospec=True))
        self.documents = []
        self.identities = []
        self.dao.candidate_rows.return_value = []
        self.dao.match_identities.side_effect = self.match_identities
        self.dao.matching_documents.side_effect = self.matching_documents
        self.row = {
            "id": 1,
            "status": ResumeStatus.PARSED,
            "identity_match_allowed": True,
            "fetched_at": FETCHED_AT,
            "confirmed_at": None,
        }

    def match_identities(self, _connection, keys, *, talent_ids=None):
        return [
            item
            for item in self.identities
            if (item["key_type"], item["key_variant"], item["key_hash"]) in keys
            and (talent_ids is None or item["talent_id"] in talent_ids)
        ]

    def matching_documents(self, _connection, talent_ids):
        return [doc for doc in self.documents if doc["talent_id"] in talent_ids]

    def add_source(self, record, talent_id=PEER, *, resume_id=2, available=True):
        self.documents.append(
            {
                "talent_id": talent_id,
                "resume_id": resume_id,
                "name": record.basic.name,
                "birth_year": record.basic.birth_year,
                "birth_month": record.basic.birth_month,
                "birth_day": record.basic.birth_day,
            }
        )
        self.identities.extend(
            {
                "talent_id": talent_id,
                "available": available,
                "source_resume_id": resume_id,
                "key_type": mark.key_type,
                "key_variant": mark.key_variant,
                "key_hash": mark.key_hash,
                "period_start": mark.period_start,
                "period_end": mark.period_end,
                "is_ongoing": mark.is_ongoing,
                "observed_at": FETCHED_AT,
            }
            for mark in profile_prints(self.crypto, record, FETCHED_AT)
        )

    def decide(self, record=None, *, eligible=True):
        return matching.evaluate_matches(
            self.connection,
            self.row,
            record or profile(),
            self.crypto,
            auto_eligible=eligible,
        )

    def test_permission_and_normalized_contact_are_required_before_lookup(self):
        self.row["identity_match_allowed"] = False
        self.assertEqual(self.decide().review_reason, "permission_required")
        self.row["identity_match_allowed"] = True
        self.assertEqual(
            self.decide(profile(email="unknown")).review_reason, "missing_contact"
        )
        self.dao.match_identities.assert_not_called()
        self.dao.candidate_rows.assert_not_called()

    def test_zero_external_matches_only_creates_when_auto_eligible(self):
        self.add_source(profile(), resume_id=self.row["id"])
        self.assertEqual(self.decide().outcome, "new")
        self.assertEqual(self.decide(eligible=False).review_reason, "profile_review")

    def test_email_aliases_and_duplicate_sources_count_each_category_once(self):
        self.add_source(profile())
        self.add_source(profile(), resume_id=3)
        match = self.decide(
            profile(email=CONTACT.lower(), work_from=2021, work_to=2022)
        )
        self.assertEqual((match.outcome, match.talent_id), ("existing", PEER))
        (candidate,) = match.candidates
        self.assertEqual(
            candidate.evidence,
            {
                "contact_types": ["EMAIL"],
                "corroborating_types": ["NAME", "WORK"],
                "conflicts": [],
                "can_confirm": True,
            },
        )
        self.assertEqual(self.decide(eligible=False).review_reason, "profile_review")

    def test_disjoint_dates_and_two_email_variants_do_not_qualify(self):
        self.add_source(profile())
        match = self.decide(profile(work_from=2017, work_to=2019))
        (candidate,) = match.candidates
        self.assertIsNone(match.outcome)
        self.assertEqual(candidate.evidence["corroborating_types"], ["NAME"])
        self.assertEqual(match.review_reason, "insufficient_corroboration")

    def test_education_and_project_corrobate_independently_without_name(self):
        facts = profile(name=None).model_dump(mode="json", exclude={"work"})
        facts["education"] = [
            {"school_name": "合成院校", "end_date": "2017-06-01", "end_precision": 2}
        ]
        facts["projects"] = [
            {
                "project_name": "合成项目",
                "start_date": "2021-01-01",
                "start_precision": 1,
            }
        ]
        source = ResumeProfile.model_validate(facts)
        self.add_source(source)
        match = self.decide(source)
        self.assertEqual((match.outcome, match.talent_id), ("existing", PEER))
        self.assertEqual(
            match.candidates[0].evidence["corroborating_types"],
            ["EDUCATION", "PROJECT"],
        )

    def test_hard_name_and_birth_conflicts_block_evidence_based_binding(self):
        self.add_source(profile(birth_year=1990))
        self.add_source(profile(name="姓名不一致", birth_year=1990), resume_id=3)
        match = self.decide(profile(birth_year=1992))
        (candidate,) = match.candidates
        self.assertIsNone(match.outcome)
        self.assertEqual(match.review_reason, "identity_conflict")
        self.assertFalse(candidate.evidence["can_confirm"])
        self.assertEqual(candidate.evidence["corroborating_types"], ["NAME", "WORK"])
        self.assertEqual(
            candidate.evidence["conflicts"], ["NAME_CONFLICT", "BIRTH_DATE_CONFLICT"]
        )

    def test_restricted_and_multiple_candidates_require_review(self):
        self.add_source(profile(), PEER, available=False)
        restricted = self.decide()
        self.assertEqual(restricted.review_reason, "restricted_candidate")
        self.assertFalse(restricted.candidates[0].evidence["can_confirm"])
        self.add_source(profile(), OTHER, resume_id=3)
        multiple = self.decide()
        self.assertIsNone(multiple.outcome)
        self.assertEqual(multiple.review_reason, "multiple_candidates")
        self.assertEqual([hit.talent_id for hit in multiple.candidates], [OTHER, PEER])

    def test_rejected_evidence_cannot_trigger_automatic_create_or_bind(self):
        self.dao.candidate_rows.return_value = [
            {"talent_id": PEER, "status": MatchStatus.REJECTED}
        ]
        self.add_source(profile())
        self.assertEqual(
            self.decide(), matching.Decision(review_reason="candidate_rejected")
        )
        self.identities.clear()
        self.assertEqual(
            self.decide(), matching.Decision(review_reason="candidate_rejected")
        )
        self.add_source(profile(), OTHER)
        match = self.decide()
        self.assertEqual(match.review_reason, "candidate_rejected")
        self.assertIsNone(match.outcome)
        self.assertEqual([hit.talent_id for hit in match.candidates], [OTHER])

    def test_locks_old_and_new_contact_fingerprints_without_experience_marks(self):
        existing = [
            {"key_type": "PHONE", "key_hash": b"old contact"},
            {"key_type": "COMPANY_NAME", "key_hash": b"old company"},
        ]
        self.dao.identity_rows.return_value = existing
        record = profile(email="Ｃase.Name＠example.invalid")
        normal = profile_prints(self.crypto, profile(), FETCHED_AT)
        self.assertEqual(profile_prints(self.crypto, record, FETCHED_AT), normal)
        expected = {b"old contact"} | {
            item.key_hash for item in normal if item.key_type == "EMAIL"
        }
        self.assertIs(
            matching.lock_identity_changes(
                self.connection, self.row, self.crypto, record
            ),
            existing,
        )
        self.dao.lock_buckets.assert_called_once_with(self.connection, expected)

    def test_unauthorized_profile_is_not_fingerprinted_until_explicit_grant(self):
        self.row["identity_match_allowed"] = False
        self.dao.identity_rows.return_value = [
            {"key_type": "PHONE", "key_hash": b"old"}
        ]
        record = profile()
        with patch.object(
            matching, "contact_prints", wraps=matching.contact_prints
        ) as prints:
            matching.lock_identity_changes(
                self.connection, self.row, self.crypto, record
            )
            prints.assert_not_called()
            self.dao.lock_buckets.assert_called_once_with(self.connection, {b"old"})
            matching.lock_identity_changes(
                self.connection, self.row, self.crypto, record, allowed=True
            )
            prints.assert_called_once_with(self.crypto, record.contacts[0])

    def test_public_review_rechecks_current_evidence_and_hides_stale_candidate(self):
        self.dao.candidate_rows.return_value = [
            {"talent_id": PEER, "status": MatchStatus.PENDING}
        ]
        people = {PEER: {"name": CONTACT, "available": True}}
        with patch.object(matching, "_public_people", return_value=people):
            candidates, reason = matching.public_review(
                self.connection, self.row, profile(), crypto=self.crypto
            )
            self.assertEqual((candidates, reason), ([], "profile_review"))
            self.add_source(profile())
            candidates, reason = matching.public_review(
                self.connection, self.row, profile(), crypto=self.crypto
            )
        (candidate,) = candidates
        self.assertEqual(reason, "profile_review")
        self.assertTrue(candidate.can_confirm)
        self.assertEqual(candidate.talent_id, str(PEER))
        self.assertNotIn(CONTACT, candidate.model_dump_json())

    def test_stored_public_evidence_is_whitelisted_and_fresh_eligibility_wins(self):
        self.dao.candidate_rows.return_value = [
            {
                "talent_id": PEER,
                "status": MatchStatus.PENDING,
                "matched_evidence": {
                    "contact_types": ["EMAIL", CONTACT],
                    "corroborating_types": None,
                    "can_confirm": True,
                    "keyHash": "secret-fingerprint",
                },
            }
        ]
        self.connection.scalars.return_value = [PEER]
        people = {PEER: {"name": "资料候选人", "available": False}}
        with patch.object(matching, "_public_people", return_value=people):
            candidates, reason = matching.public_review(
                self.connection, self.row, profile()
            )
        (candidate,) = candidates
        self.assertEqual(reason, "restricted_candidate")
        self.assertEqual(candidate.contact_types, ["EMAIL"])
        self.assertFalse(candidate.can_confirm)
        self.assertNotIn("secret-fingerprint", candidate.model_dump_json())
        self.assertNotIn(CONTACT, candidate.model_dump_json())
