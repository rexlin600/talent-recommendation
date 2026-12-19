"""De-identified work examples, exercised through parser, projection and publication."""

import json
import unittest
from dataclasses import replace
from unittest.mock import Mock, patch

from app.common.util.resume_backfill import backfill_profile
from app.common.util.resume_file_util import SourceText
from app.common.util.resume_mapping_util import validate_structured_mapping
from app.common.util.resume_platform_work import (
    platform_descriptions,
    recover_platform_work,
)
from app.dao.talent.profile import _match_original_experience_evidence
from app.schemas.resume.parsing import ParseOutcome
from app.schemas.resume.profile import ResumeProfile
from app.services.resume.parsing import Parser
from app.services.talent.profile.dimensions import WORK, generate_dimensions
from app.services.talent.profile.display import published_labels
from app.services.talent.profile.facts import _Evidence, _label_signals
from app.services.talent.profile.label_tasks import run_tasks
from app.services.talent.profile.labels import clips, extract_labels, resolve_labels
from app.services.talent.profile.worker import ProfileWorker
from app.services.talent.search.source import _source_excerpt
from tests.resume_settings import ResumeTestSettings
from tools.portrait_label_rollout import classify

_DESCRIPTION = (
    "独立负责全屋定制、整木家装业务，完成海外市场从0到1搭建，统筹市场调研、渠道开发、客户销售、团队管理。\n"
    "运用FB、TikTok社媒引流，开发B端装修合作渠道，拓展高净值别墅客户。\n"
    '搭建本地化销售流程，管理业务对接团队。\n维护本地B端合作资源。\n记录"反馈"。'
)
_EXPORT = {
    "orgName": "示例设计有限公司",
    "jobTitle": "营销负责人",
    "jobSubTitle": "海外市场/销售",
    "description": _DESCRIPTION,
    "industryName": "建筑/土木/市政设计",
    "timeLabel": "2025.11 - 2026.11 (1年)",
    "workSkillTags": [{"name": "门店导购"}],
}
_ROW = {
    "companyName": _EXPORT["orgName"],
    "positionTitle": _EXPORT["jobTitle"],
    "industryName": _EXPORT["industryName"],
    "startDate": "2025-11-01",
    "startPrecision": 2,
    "endDate": "2026-11-01",
    "endPrecision": 2,
}


def transcript(*rows):
    return "简历导出\n" + json.dumps(
        {"workExperiences": list(rows or [_EXPORT]), "job": {"title": "门店导购"}},
        ensure_ascii=False,
        indent=2,
    )


def frozen():
    return {
        "primary_resume_id": 7,
        "sources": [{"resume_id": 7, "revision": 4}],
        "knowledge": {},
        "facts": {
            WORK: [
                {
                    "resume_id": 7,
                    "id": 1,
                    "responsibilities": _DESCRIPTION,
                    "position_title": "营销负责人",
                    "industry_name": "建筑/土木/市政设计",
                },
                {
                    "resume_id": 7,
                    "id": 2,
                    "position_title": "渠道销售",
                    "industry_name": "家具/家居/办公制造",
                    "responsibilities": "负责区域渠道布局与客户开发，通过经销商、整装渠道拓展合作。跟进商务洽谈。",
                },
            ]
        },
    }


class PlatformWorkTests(unittest.TestCase):
    def test_parser_backfill_and_retrieval_use_the_literal_json_proof(self):
        settings = ResumeTestSettings().model_copy(
            update={"resume_parser_cloud_enabled": True}
        )
        parser = Parser(settings, Mock())
        base = ResumeProfile.model_validate({"work": [_ROW]})
        raw = transcript()
        with patch.object(
            parser,
            "_map_source",
            return_value=ParseOutcome(profile=base.model_copy(deep=True)),
        ):
            outcome = parser.parse(
                {"id": 7, "file_extension": "html", "reusable_raw_text": raw}, 1, None
            )
        self.assertEqual(outcome.profile.work[0].responsibilities, _DESCRIPTION)
        self.assertEqual(raw, outcome.raw_text)
        check = outcome.experience_coverage["rows"][0]
        self.assertEqual(check["state"], "recovered")
        self.assertEqual(check["hintCount"], 1)
        self.assertNotIn("TikTok", json.dumps(check))
        self.assertEqual(json.loads(raw[check["offset"] : check["end"]]), _DESCRIPTION)
        proof = next(
            e for e in outcome.evidence if e.field == "work.0.responsibilities"
        )
        self.assertIn(proof.quote, raw)
        self.assertEqual(json.loads(proof.quote), _DESCRIPTION)
        self.assertNotIn(
            "门店导购", [row.position_title for row in outcome.profile.work]
        )
        anchors = [
            SourceText(raw).evidence(f"work.0.{key}", _ROW[key])
            for key in ("companyName", "positionTitle")
        ]
        anchors.extend(
            SourceText(raw).evidence(f"work.0.{key}", _EXPORT["timeLabel"])
            for key in ("startDate", "startPrecision", "endDate", "endPrecision")
        )
        result = backfill_profile(base, outcome.profile, [proof, *anchors], raw)
        self.assertEqual(result.filled, ("work.0.responsibilities",))
        self.assertFalse(result.conflicts)
        self.assertFalse(
            backfill_profile(
                result.profile, outcome.profile, [proof, *anchors], raw
            ).filled
        )
        parsed = [outcome.profile.work[0].model_dump(mode="json")]
        row = dict(parsed[0], id=11, resume_id=7)
        by_row = _match_original_experience_evidence(
            {WORK: [row]}, parsed, [], [proof.model_dump()]
        )
        self.assertTrue(by_row)
        excerpt = _source_excerpt(raw, row, next(iter(by_row.values())))
        self.assertIn("TikTok", excerpt)
        self.assertNotIn("门店导购", excerpt)

    def test_cloud_decoded_description_and_quote_are_aligned_before_validation(self):
        supplied = [
            {"field": "work.0." + name, "quote": value}
            for name, value in _ROW.items()
            if name in {"companyName", "positionTitle", "industryName"}
        ]
        supplied.extend(
            {"field": "work.0." + name, "quote": _EXPORT["timeLabel"]}
            for name in ("startDate", "startPrecision", "endDate", "endPrecision")
        )
        supplied.append({"field": "work.0.responsibilities", "quote": _DESCRIPTION})
        raw = transcript()
        response = {
            "profile": {"work": [_ROW | {"responsibilities": _DESCRIPTION}]},
            "evidence": supplied,
        }
        result = validate_structured_mapping(json.dumps(response), SourceText(raw))
        self.assertEqual(result.profile.work[0].responsibilities, _DESCRIPTION)
        self.assertTrue(all(item.quote in raw for item in result.evidence))
        response["profile"]["work"][0]["responsibilities"] = "编造的额外工作"
        result = validate_structured_mapping(json.dumps(response), SourceText(raw))
        self.assertNotEqual(result.profile.work[0].responsibilities, "编造的额外工作")

    def test_ambiguity_truncation_and_existing_fields_are_preserved(self):
        self.assertFalse(platform_descriptions(transcript(_EXPORT, _EXPORT), [_ROW]))
        self.assertFalse(platform_descriptions(transcript(), [_ROW, _ROW]))
        self.assertFalse(platform_descriptions(transcript()[:-80], [_ROW]))
        self.assertFalse(
            platform_descriptions(transcript(), [_ROW | {"startDate": "2024-11-01"}])
        )
        self.assertFalse(
            platform_descriptions(transcript(), [_ROW | {"companyName": "其他单位"}])
        )
        self.assertFalse(platform_descriptions(transcript() + transcript(), [_ROW]))
        profile = ResumeProfile.model_validate(
            {"work": [_ROW | {"workContent": "已确认内容"}]}
        )
        evidence = []
        recover_platform_work(profile, evidence, SourceText(transcript()))
        self.assertIsNone(profile.work[0].responsibilities)
        self.assertFalse(evidence)
        profile.work[0].work_content = None
        recover_platform_work(
            profile, evidence, SourceText(transcript(), extraction_complete=False)
        )
        self.assertFalse(evidence)


class LabelTests(unittest.TestCase):
    def test_company_and_product_names_cannot_escape_their_categories(self):
        from app.services.talent.profile.labels import Label, accepted

        source = frozen()
        source["facts"][WORK][0]["work_content"] = (
            "负责示例家装有限公司的全屋定制业务，开发企业客户。"
        )
        clip = next(c for c in clips(source) if c.field == "work_content")
        for kind, word in (
            ("business", "示例家装有限公司"),
            ("activity", "全屋定制"),
            ("skill", "全屋定制"),
            ("business", "企业客户"),
        ):
            self.assertFalse(accepted(Label(clip, kind, word, method="LLM")))

    def test_specialized_prompt_transport_and_invalid_provider_envelope(self):
        import httpx

        from app.core.config import Settings
        from app.services.talent.profile.assistance import ProfileAssistanceService

        calls = []

        def provider(request):
            prompt, user = json.loads(request.content)["messages"]
            batch = json.loads(user["content"])
            self.assertIn("episodeRef", prompt["content"])
            calls.append(batch["task"])
            if batch["task"] == "skills":
                return httpx.Response(200, json={"choices": []})
            payload = {
                "episodes": [
                    {"episodeRef": e["episodeRef"], "items": []}
                    for e in batch["episodes"]
                ]
            }
            return httpx.Response(
                200, json={"choices": [{"message": {"content": json.dumps(payload)}}]}
            )

        settings = Settings(
            _env_file=None,
            dashscope_api_key="unit-test",
            talent_profile_model_enabled=True,
            talent_profile_labels_model_enabled=True,
        )
        service = ProfileAssistanceService(
            settings, transport=httpx.MockTransport(provider)
        )
        self.assertTrue(service.label_signature())
        result, status = service.generate_labels(frozen())
        self.assertEqual(result, [])
        self.assertCountEqual(calls, ["business", "skills", "skills"])
        self.assertEqual(status["skills"]["status"], "partial")
        disabled = ProfileAssistanceService(
            settings.model_copy(update={"talent_profile_labels_model_enabled": False})
        )
        self.assertIsNone(disabled.label_signature())

    def test_product_lists_separate_explicit_ownership_from_requirements(self):
        source = frozen()
        source["facts"][WORK] = [
            {
                "resume_id": 7,
                "id": 1,
                "work_content": "本人负责的产品线包括光学镜头、工业相机。",
            },
            {
                "resume_id": 7,
                "id": 2,
                "work_content": "招聘要求，负责的产品线包括智能耳机。",
            },
        ]
        items = extract_labels(source)
        self.assertEqual([i.name for i in items], ["光学镜头", "工业相机"])
        self.assertTrue(all(i.kind == "business" and not i.catalog for i in items))

    def test_no_model_request_for_titles_or_explicit_skills_alone(self):
        source = frozen()
        source["facts"] = {
            WORK: [{"resume_id": 7, "id": 1, "position_title": "渠道销售"}],
            "resume_skill": [{"resume_id": 7, "id": 2, "skill_name": "Excel"}],
        }
        provider = Mock(side_effect=AssertionError("no narrative"))
        labels, status = run_tasks(source, provider)
        provider.assert_not_called()
        self.assertEqual(labels, [])
        self.assertEqual({item["status"] for item in status.values()}, {"insufficient"})

    def test_native_and_supplemental_tool_merge_and_retain_grade(self):
        from app.schemas.talent.profile import ProfileItem
        from app.services.talent.profile.service import _merge_practice

        proof = {
            "resume_id": "7",
            "revision": 4,
            "record_id": "1",
            "source_type": WORK,
            "snippet": "使用Excel",
        }
        practice = ProfileItem(
            label="Excel",
            detail="使用Excel",
            disclosed_level=3,
            fields=[{"key": "kind", "value": "实践记录", "label": "类别"}],
            evidence=[proof],
        )
        tool = ProfileItem(
            label="Excel",
            detail="使用Excel",
            fields=[{"key": "kind", "value": "工具", "label": "类别"}],
            evidence=[proof],
        )
        self.assertTrue(_merge_practice([practice], "Excel", tool))
        self.assertEqual(practice.disclosed_level, 3)
        self.assertEqual(practice.fields[0].value, "工具")
        self.assertEqual(len(practice.evidence), 1)

    def test_global_candidates_respect_tool_type_and_do_not_create_headings(self):
        from app.services.knowledge.skill_candidates import talent_skill_observations

        source = frozen()
        source["facts"][WORK][0]["work_content"] = (
            "体系搭建：负责执行多种工作。资源维护：负责整理上游产品。"
        )
        observations = list(
            talent_skill_observations(source, labels=extract_labels(source))
        )
        named = {obs.name: obs.kind for obs in observations}
        self.assertEqual(named["TikTok"], "TOOL")
        self.assertNotIn("体系搭建", named)
        self.assertNotIn("资源维护", named)

    def test_two_employers_retain_titles_and_only_grounded_terms(self):
        from datetime import datetime

        source = frozen()
        labels = extract_labels(source)
        by_name = {item.name: item for item in labels}
        dimensions = generate_dimensions(source, datetime(2026, 12, 18))
        actual = set(by_name) | {
            item["facts"]["raw"] for item in dimensions["position"]
        }
        # Compare separately. A customer segment is not proof of service delivery.
        cases = {
            "全屋定制": "全屋定制",
            "整木家装": "整木家装",
            "海外拓展": "海外拓展",
            "家居制造": "家居制造",
            "经销": "经销商",
            "营销负责人": "营销负责人",
            "渠道销售": "渠道销售",
            "FB": "FB",
            "TikTok": "TikTok",
        }
        self.assertFalse(set(cases.values()) - actual)
        self.assertNotIn("别墅装修服务", actual)
        self.assertIn("装修合作渠道", actual)
        self.assertIn("高净值别墅客户", actual)
        self.assertNotIn("全屋定制设计师", actual)
        self.assertNotIn("销售管理", by_name)
        self.assertNotIn("销售", by_name)
        self.assertEqual(by_name["FB"].kind, "tool")
        self.assertEqual(by_name["TikTok"].clip.record, 1)
        self.assertEqual(by_name["经销商"].clip.record, 2)
        self.assertFalse(by_name["全屋定制"].catalog)
        self.assertEqual(by_name["渠道开发"].catalog, "skill")
        evidence = _Evidence(source)
        keys = set()
        for signal, refs in _label_signals(labels):
            self.assertEqual(signal["publish_status"], "context")
            self.assertIsNone(signal.get("facet_code"))
            keys.add(signal["signal_key"])
            self.assertEqual(len(evidence.build(refs)), 1)
        self.assertEqual(len(labels), len(keys))

    def test_blockers_negative_unadopted_contacts_and_long_sources(self):
        source = frozen()
        source["facts"][WORK] = [
            {
                "id": 1,
                "resume_id": 7,
                "responsibilities": "团队使用TikTok引流。未使用FB推广。协助客户使用Excel。招聘负责全屋定制。"
                "联系方式 手机号 13812345678。使用FB完成数据统计。"
                + "负责日常事务，" * 110
                + "运用YouTube社媒引流。",
            },
            {"id": 2, "resume_id": 8, "responsibilities": "使用Python分析。"},
            {"id": 3, "resume_id": 7, "work_content": "运用TikTok引流。"},
        ]
        source["knowledge"]["talent_nonpractice_terms"] = {f"7/{WORK}/3": ["tiktok"]}
        self.assertTrue(all("13812345678" not in clip.text for clip in clips(source)))
        self.assertEqual(
            {label.name for label in extract_labels(source)}, {"YouTube", "社媒引流"}
        )

    def test_model_boundary_retry_cross_row_invention_and_partial(self):
        source = frozen()
        source["facts"][WORK][0]["responsibilities"] = "使用Metabase开展统计。"
        calls = []

        def provider(task, payload, tokens):
            self.assertEqual(task, "labels")
            calls.append(payload)
            if payload["task"] == "business":
                raise ValueError("truncated")
            units = payload["episodes"]
            if len(units) == 1:
                self.assertEqual(units[0]["episodeRef"], "r2")
                return '{"episodes":[{"episodeRef":"r2","items":[]}]}'
            ref = next(e["id"] for e in units[0]["evidence"] if "Metabase" in e["text"])
            other = units[1]["evidence"][0]["id"]
            item = {
                "kind": "tool",
                "rawTerm": "Metabase",
                "polarity": "positive",
                "evidenceId": ref,
            }
            return json.dumps(
                {
                    "episodes": [
                        {
                            "episodeRef": "r1",
                            "items": [
                                item,
                                item | {"rawTerm": "臆造工具"},
                                item | {"polarity": "negative"},
                                item | {"evidenceId": other},
                                item | {"kind": "activity"},
                            ],
                        }
                    ]
                }
            )

        labels, status = run_tasks(source, provider)
        self.assertEqual([item.name for item in labels], ["Metabase"])
        self.assertEqual(len(calls), 4)
        self.assertEqual(status["skills"]["status"], "completed")
        self.assertEqual(status["business"]["status"], "partial")
        self.assertEqual(status["business"]["missing"], ["r1", "r2"])
        self.assertTrue(
            all("resume_id" not in str(p) and "record_id" not in str(p) for p in calls)
        )

    def test_occurrences_are_scoped_reuse_existing_and_never_bind_inference(self):
        first = next(i for i in extract_labels(frozen()) if i.name == "TikTok")
        second = replace(first, clip=replace(first.clip, record=2))
        derived = replace(first, kind="activity", name="销售管理", inferred=True)
        terms, refs = [], []
        with patch(
            "app.services.talent.profile.labels.resolve_portrait_terms",
            return_value=["A", None],
        ) as resolve:
            resolved = resolve_labels(None, 1, [first, second, derived], terms, refs)
        self.assertEqual([x.reference for x in resolved], ["A", None, None])
        self.assertNotEqual(terms[0].path, terms[1].path)
        self.assertNotEqual(terms[0].source_hash, terms[1].source_hash)
        self.assertEqual(len(terms), 2)
        resolve.assert_called_once()
        with patch(
            "app.services.talent.profile.labels.resolve_portrait_terms", return_value=[]
        ):
            self.assertEqual(
                resolve_labels(None, 1, [first], terms, refs)[0].reference, "A"
            )
        self.assertEqual(len(terms), 2)

    def test_read_rejects_stale_clip_and_source(self):
        source = frozen()
        label = next(item for item in extract_labels(source) if item.name == "FB")
        signal, refs = next(_label_signals([label]))
        proof = refs[0] | {"redacted_snippet": label.clip.text}
        publication = {"build_meta": {"labels": {"count": 1}}}
        with patch(
            "app.services.talent.profile.display._published_records",
            return_value=[(signal, [proof])],
        ):
            self.assertEqual(published_labels(None, publication, source), [label])
            proof["source_record_id"] = 2
            self.assertFalse(published_labels(None, publication, source))
            proof["source_record_id"] = 1
            source["facts"][WORK][0]["responsibilities"] = "改动"
            self.assertFalse(published_labels(None, publication, source))

    def test_pending_review_cannot_reuse_an_old_binding(self):
        from app.common.enums.talent_enums import ProfileState
        from app.services.talent.profile.worker import FACET_VERSION, GENERATOR_VERSION

        row = {
            "state": ProfileState.UPDATE_PENDING,
            "generator_version": GENERATOR_VERSION,
            "input_digest": b"a",
            "facet_version": FACET_VERSION,
            "lexicon_version": 2,
            "source_manifest": {},
            "build_meta": {"labels": {"bindings": 1}},
        }
        self.assertFalse(ProfileWorker(Mock(), "test")._reusable(row, b"a", 2))

    def test_stock_screening(self):
        row = {
            "status": 3,
            "confirmed_at": True,
            "talent_id": 1,
            "resume_id": 7,
            "resume_primary_id": 7,
            "talent_state": 1,
            "retained": True,
            "guarded": False,
            "review": None,
            "portrait_state": 2,
            "published_resume_id": 7,
            "revision": 2,
            "published_resume_revision": 2,
            "file_id": 9,
            "labels": None,
        }
        work = [_ROW | {"body_size": 0}]
        snap = {"raw_text": transcript(), "warnings": [], "truncated": False}
        self.assertEqual(classify(row, work, snap), "retry")
        for change, expected in (
            ({"guarded": True}, "protected"),
            ({"review": 9}, "protected"),
            ({"resume_primary_id": 2}, "not_primary"),
            ({"revision": 4}, "stale"),
            ({"talent_state": 2}, "inactive"),
            ({"retained": False}, "inactive"),
        ):
            self.assertEqual(classify(row | change, work, snap), expected)
        self.assertEqual(classify(row, work, snap | {"truncated": True}), "inspect")
        self.assertEqual(classify(row, work, None), "inspect")
        self.assertEqual(classify(row, [], None), "rebuild")
