import unittest

from app.services.job.portrait.facts import (
    PortraitOriginal,
    prepare_portrait_inputs,
    revalidate_publication,
)
from app.services.job.portrait.rules import (
    project_conditions,
    published_hard_requirement,
)


def conditions(raw, *, summary=None, qualification=None, previous=()):
    inputs = prepare_portrait_inputs(
        {
            "id": 10,
            "title": "销售顾问",
            "facts_token": 1,
            "summary_text": summary,
            "qualification_text": qualification,
        },
        {},
        field_source_ids={"job_basic": 11, "job_duty": 12, "job_qualification": 13},
        original=PortraitOriginal(14, "input_text", raw),
        qualification_edited=False,
    )
    return project_conditions(revalidate_publication(inputs, previous))


class ScopedThresholdTests(unittest.TestCase):
    def test_historical_compound_and_text_echo_become_one_dated_requirement(self):
        first, second = "2 年以上零售店铺工作经验", "1 年以上管理经验"
        clause = f"{first}及 {second}"
        raw = "相关岗位/行业经验\t" + clause
        citation = {
            "source_table": "job_parse_snapshot",
            "source_id": "14",
            "field": "input_text",
            "line_no": 1,
            "quote": raw,
        }
        old_group = {
            "kind": "experience",
            "basis": "explicit",
            "tier": "hard",
            "label": first,
            "evidence": [citation],
            "rule": {
                "operator": "all",
                "same_experience": False,
                "terms": [
                    {"kind": "experience", "label": part} for part in (first, second)
                ],
            },
        }
        old_text = {
            "kind": "business_domain",
            "tier": "hard",
            "label": clause,
            "evidence": [citation],
        }
        rows = conditions(
            raw, summary=clause, qualification=clause, previous=[old_group, old_text]
        )
        relevant = [r for r in rows if any(first in e["quote"] for e in r["evidence"])]
        (group,) = relevant
        self.assertFalse(published_hard_requirement(group))
        self.assertEqual(group["rule"]["operator"], "all")
        self.assertFalse(group["rule"]["same_experience"])
        self.assertEqual(
            [(t["label"], t["min_value"], t["unit"]) for t in group["rule"]["terms"]],
            [("零售店铺", 2, "year"), ("管理", 1, "year")],
        )
        replayed = conditions(raw, summary=clause, qualification=clause, previous=rows)
        (regenerated,) = [r for r in replayed if r["label"] == clause]
        self.assertEqual(regenerated["rule"], group["rule"])
        disabled = conditions(raw, previous=[old_group | {"enabled": False}, old_text])
        self.assertFalse(any(published_hard_requirement(r) for r in disabled))

    def test_relaxation_and_next_mandatory_threshold_have_separate_scope(self):
        raw = "工作年限要求\t5年以上，不硬性要求，可柔性处理，核心至少2年以上纯销售经验"
        previous = [
            {
                "kind": "work_years",
                "label": "至少 5 年工作经验",
                "tier": "hard",
                "evidence": [
                    {
                        "source_table": "job_parse_snapshot",
                        "source_id": "14",
                        "field": "input_text",
                        "line_no": 1,
                        "quote": "5年以上",
                    }
                ],
            }
        ]
        rows = conditions(raw, previous=previous)
        self.assertFalse(any(published_hard_requirement(r) for r in rows))
        self.assertEqual(
            [
                (r["kind"], r["label"], r["min_value"])
                for r in rows
                if r["kind"] == "role" and r.get("min_value")
            ],
            [("role", "销售", 2)],
        )
        (tenure,) = [r for r in rows if r["kind"] == "work_years"]
        self.assertEqual((tenure["tier"], tenure["min_value"]), ("preferred", 5))
        self.assertIn("不硬性要求", tenure["evidence"][0]["quote"])
        unrelated = conditions("工作年限要求\t5年以上，其他条件可放宽")
        self.assertTrue(
            any(
                r["kind"] == "work_years" and published_hard_requirement(r)
                for r in unrelated
            )
        )

    def test_duplicate_source_keeps_one_scoped_pre_hire_experience_threshold(self):
        line = "要求:2 年+前端经验，精通 Vue"
        rows = conditions(
            line + "\n相关岗位/行业经验\t2 年+前端经验",
            summary=line,
            qualification="2 年+前端经验",
        )
        experience = [
            r
            for r in rows
            if r["kind"] in {"role", "experience"}
            and any("前端" in proof["quote"] for proof in r["evidence"])
        ]
        self.assertEqual(
            [(r["label"], r["min_value"], r["unit"]) for r in experience],
            [("前端", 2, "year")],
        )
        self.assertFalse(published_hard_requirement(experience[0]))
