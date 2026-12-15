"""Keep the prompt's examples within the parser's real evidence contracts."""

import json
import re
import unittest

from app.common.util.resume_file_util import SourceText
from app.common.util.resume_mapping_util import (
    mapping_instruction,
    validate_mapped_profile,
)
from app.prompts.job import read_prompt as job_prompt
from app.services.job.mapping import _allowed


class ArchiveMappingPromptTests(unittest.TestCase):
    def test_job_examples_use_accepted_evidence_keys_and_exact_source(self):
        blocks = re.findall(
            r"^```json\n(.*?)^```$",
            job_prompt("struct_mapping"),
            re.MULTILINE | re.DOTALL,
        )
        seen = set()
        for request, response in zip(blocks[::2], blocks[1::2], strict=True):
            source = {
                item["id"]: item["text"] for item in json.loads(request)["segments"]
            }
            for candidate in json.loads(response)["candidates"]:
                seen.add(candidate["field"])
                self.assertTrue(_allowed(candidate["field"]), candidate)
                self.assertEqual(
                    source[candidate["segment"]].count(candidate["quote"]), 1
                )
                self.assertIn(candidate["value"], candidate["quote"])
        self.assertTrue(
            {
                "responsibilities",
                "content_items",
                "work_location",
                "preferred_requirements",
            }
            <= seen
        )

    def test_resume_does_not_allow_derived_internal_or_unproved_values(self):
        *_, schema = re.findall(
            r"^```json\n(.*?)^```$", mapping_instruction(), re.MULTILINE | re.DOTALL
        )
        schema = json.loads(schema)["$defs"]
        self.assertNotIn("reportedAge", schema["Basic"]["properties"])
        self.assertNotIn("workDurationYears", schema["Basic"]["properties"])
        self.assertNotIn("archiveProficiencyCode", schema["Skill"]["properties"])
        self.assertNotIn("fileId", schema["Link"]["properties"])
        self.assertIn("proficiencyCode", schema["Skill"]["properties"])
        self.assertNotIn("description", schema["Basic"])
        self.assertNotIn("description", schema["Basic"]["properties"]["name"])
        self.assertIn("description", schema["Basic"]["properties"]["genderCode"])

        source = SourceText("姓名：林样例\n年龄：28岁\n证书：示例证书\n有效期：非长期")
        raw = json.dumps(
            {
                "profile": {
                    "basic": {"name": "林样例", "reportedAge": 28, "birthYear": 1998},
                    "certificates": [{"certificateName": "示例证书", "perpetual": 1}],
                },
                "evidence": [
                    {"field": "basic.name", "quote": "姓名：林样例"},
                    {"field": "basic.reportedAge", "quote": "年龄：28岁"},
                    {"field": "basic.birthYear", "quote": "年龄：28岁"},
                    {
                        "field": "certificates.0.certificateName",
                        "quote": "证书：示例证书",
                    },
                    {"field": "certificates.0.perpetual", "quote": "有效期：非长期"},
                ],
            },
            ensure_ascii=False,
        )
        profile, _, _ = validate_mapped_profile(raw, source)
        self.assertIsNone(profile.basic.reported_age)
        self.assertIsNone(profile.basic.birth_year)
        self.assertIsNone(profile.certificates[0].perpetual)
