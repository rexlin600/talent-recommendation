"""Evidence and concept validation for the portrait's experience enhancement."""

import re
from difflib import SequenceMatcher
from itertools import combinations
from typing import Literal

from pydantic import Field, ValidationError

from app.common.constants.talent_constants import CONFIDENCE_ONLY_EXPERIENCE_CATALOGS
from app.common.util.experience_catalog import _CONTEXT_ONLY, _NEGATED, _REQUIREMENTS
from app.common.util.project_industry_context import employer_nature_label
from app.common.util.resume_text_util import resume_compact_key, resume_lookup_key
from app.schemas.common.model import ApiModel
from app.schemas.resume.parsing import SEMANTIC_RELATIONS
from app.schemas.talent.profile_assistance import AssistanceEvidence, AssistanceItem
from app.services.resume.archive_semantics import (
    _MIN_CONFIDENCE,
    _MIN_RELEVANCE,
    resolve_grounded_semantics,
)
from app.services.talent.profile.dimensions import _DIRECT_ACTOR, _NON_USE, _TEAM_USAGE

MAX_TOKENS = 2200
_WORK = "resume_work_experience"
_PROJECT = "resume_project_experience"
_FIELDS = {
    _WORK: (
        "responsibilities",
        "work_content",
        "work_achievements",
        "company_name",
        "position_title",
        "role_name",
        "industry_name",
        "function_name",
    ),
    _PROJECT: (
        "responsibilities",
        "project_content",
        "project_achievements",
        "tech_stack",
        "project_name",
        "company_name",
        "position_title",
        "role_name",
        "industry_name",
        "function_name",
    ),
}
_STRUCTURED = (
    ("industry", "industry_name", "industry_concept_code", "work_industry"),
    ("position", "position_title", "position_concept_code", "stated_role"),
    ("function", "function_name", "function_concept_code", "stated_role"),
)
_SKILL_RELATIONS = {
    "resume_performed": "practiced_skill",
    "resume_assisted": "practiced_skill",
    "resume_self_reported": "self_reported_skill",
    "resume_team_only": "team_environment",
}
_UNCERTAIN = {"non_practical", "alternative_group"}
_NARRATIVE_FIELDS = {
    "responsibilities",
    "work_content",
    "project_content",
    "work_achievements",
    "project_achievements",
    "tech_stack",
}
_CLASSIFICATION_CONTENT = ("responsibilities", "work_content", "project_content")
_CLASSIFICATION_OUTCOMES = ("work_achievements", "project_achievements")
_CLASSIFICATION_NARRATIVE = {*_CLASSIFICATION_CONTENT, *_CLASSIFICATION_OUTCOMES}
_CLASSIFICATION_FIELDS = {
    "industry": {"industry_name", "project_name"},
    "position": {"position_title", "role_name"},
}
_CLASSIFICATION_CONFIDENCE = {
    "work_industry": {
        "industry_name": 0.95,
        **dict.fromkeys(_CLASSIFICATION_CONTENT, 0.88),
    },
    "direct_business": {
        "responsibilities": 0.90,
        "work_content": 0.88,
        "project_content": 0.88,
        **dict.fromkeys(_CLASSIFICATION_OUTCOMES, 0.81),
    },
    "employer_industry": dict.fromkeys(_CLASSIFICATION_CONTENT, 0.84),
    "customer_industry": dict.fromkeys(_CLASSIFICATION_NARRATIVE, 0.78),
    "project_context": {
        "industry_name": 0.94,
        "project_name": 0.85,
        **dict.fromkeys(_CLASSIFICATION_CONTENT, 0.83),
        **dict.fromkeys(_CLASSIFICATION_OUTCOMES, 0.77),
    },
    "stated_role": {
        "position_title": 0.96,
        "role_name": 0.94,
        **dict.fromkeys(_CLASSIFICATION_CONTENT, 0.90),
    },
    "owned_role": {
        "responsibilities": 0.89,
        "work_content": 0.86,
        "project_content": 0.86,
        **dict.fromkeys(_CLASSIFICATION_OUTCOMES, 0.80),
    },
    "assisted_role": {
        **dict.fromkeys(_CLASSIFICATION_CONTENT, 0.78),
        **dict.fromkeys(_CLASSIFICATION_OUTCOMES, 0.75),
    },
}
_CLASSIFICATION_CUES = {
    "work_industry": r"(?:所属|任职)行业|(?:在|从事).{1,35}(?:行业|任职|工作)|\bworked in\b",
    "direct_business": r"负责|从事|主导|承担|经营|分管|\bled\b|\bmanaged\b|\bresponsible for\b",
    "employer_industry": (
        r"(?:雇主|公司|任职机构).{0,16}(?:行业|主营|专营|从事|业务|属于|生产|提供)"
        r"|\bemployer industry\b|\bcompany speciali[sz]es in\b"
    ),
    "customer_industry": r"客户|客群|甲方|对接|服务于|^(?:为|给)|\b(?:clients?|customers?)\b",
    "project_context": r"项目|领域|场景|面向|系统|平台|产品|\b(?:project|platform|system|product)\b",
    "stated_role": (
        r"曾任|现任|兼任|担任|出任|任职为|(?:职位|职称|角色)\s*[:：]|\b(?:served|worked) as\b"
    ),
    "owned_role": r"负责|主导|承担|独立|主持|主管|分管|带领|\bled\b|\bowned\b|\bmanaged\b|\bresponsible for\b",
    "assisted_role": r"协助|配合|参与|支持|协作|\b(?:assisted|supported|contributed to)\b",
}
_INFERRED_CLASSIFICATION_RELATIONS = {"owned_role", "assisted_role"}
_WORK_INFERENCE_RELATIONS = {
    "industry": {"direct_business"},
    "position": _INFERRED_CLASSIFICATION_RELATIONS,
    "skill": {"practiced_skill"},
}
_WORK_GROUNDED_RELATIONS = {
    "industry": {"work_industry", "employer_industry", "direct_business"},
    "position": {"stated_role", "owned_role", "assisted_role"},
    "skill": {"practiced_skill", "self_reported_skill"},
}
_WORK_INFERENCE_CONTEXT = {
    "company_name",
    "position_title",
    "role_name",
    "function_name",
}
_CLASSIFICATION_CLAUSE = re.compile(r"[。！？；;，,\n]")
_CLASSIFICATION_EXCLUDED = re.compile(
    r"尚未|从未|(?:未|没有|不)(?:曾|直接|实际)?(?:任职|担任|负责|参与|协助|承担|主导|从事|服务|面向|使用)"
    r"|^(?:本人|我)?(?:未来|希望|打算|计划|拟)(?:成为|担任|从事|负责|参与|任职|进入)"
    r"|\b(?:did not|never|plan(?:ned)? to|requirements?)\b",
    re.IGNORECASE,
)
_OTHER_ACTOR = re.compile(
    r"^(?:团队|项目组|同事|客户|供应商|公司)(?:主要|直接|独立)?"
    r"(?:负责|主导|承担|主持|使用|协助|参与|配合|支持)"
    r"|^(?:the )?(?:team|colleague|client|vendor|company)\b",
    re.IGNORECASE,
)
_ACTION = re.compile(
    r"负责|主导|承担|处理|办理|编写|录入|设计|开发|测试|核验|校验|复核|对账|"
    r"审核|审批|分析|合并|清洗|统计|排查|部署|安装|配置|维护|加工|生产|销售|"
    r"施工|采集|调试|交付|管理|组织|制定|实施|完成|整理|协助|配合|"
    r"\b(?:reviewed|processed|built|designed|developed|tested|analy[sz]ed|"
    r"managed|implemented|operated|prepared|maintained|reconciled)\b",
    re.IGNORECASE,
)
_GENERIC_DUTY = re.compile(
    r"日常工作|相关工作|各项工作|领导交办|其他事项|完成任务|协助团队"
)
_ASSISTED_ACTION = re.compile(_CLASSIFICATION_CUES["assisted_role"], re.IGNORECASE)
_CLIENT_CONTEXT = re.compile(
    r"(?:为|给|面向|对接)[^，。]{0,24}客户|服务于|\bfor (?:a |the )?clients?\b",
    re.IGNORECASE,
)
_OBSERVATIONS = {
    "business_scope": (
        "业务范围",
        {"responsibilities", "work_content", "project_content"},
    ),
    "responsibility": ("职责", {"responsibilities", "work_content", "project_content"}),
    "outcome": ("成果", {"work_achievements", "project_achievements"}),
}
_STRONG_RULE_SCORE = 0.85
_CLAUSE = re.compile(r"[。！？；;\n]")
_GROUP_STACK = re.compile(r"(?:团队|小组|项目组|同事)(?:共同|统一|的技术栈|使用)")
_PERSON_SUBJECT = re.compile(r"^(?:本人|我(?!们|司|方|国)|个人|\bi\b)", re.IGNORECASE)
_TEAM_SUBJECT = re.compile(
    r"^(?:本?(?:团队|项目组|小组)|(?:the )?team\b)", re.IGNORECASE
)
_CONTEXT_SUBJECT = re.compile(r"^(?:项目|公司|客户|供应商|系统|平台)(?=使用|采用|运用)")
_WORK_TASK_VERB = re.compile(
    r"制作|编制|生成|搭建|构建|编写|设计|开发|实现|部署|安装|配置|维护|迁移|排查|"
    r"核对|核验|校验|复核|对账|审核|验收|测试|处理|汇总|整理|清洗|统计|分析|"
    r"录入|检查|修订|生产|采集|调试|交付|归档|"
    r"\b(?:created|built|prepared|designed|implemented|deployed|reviewed|verified|"
    r"reconciled|tested|analy[sz]ed|processed|configured|maintained)\b",
    re.IGNORECASE,
)
_SKILL_USE = re.compile(
    r"使用|运用|采用|利用|借助|通过|操作|用(?!户|途|量)|驾驶|焊接|装配|实施|"
    r"\b(?:used|using|applied|applies|operated|ran)\b",
    re.IGNORECASE,
)
_SKILL_DECLARATION = re.compile(r"自述|掌握|擅长|了解|熟悉|精通|熟练|能够|会用")
_TOOL_USE_PREFIX = re.compile(
    r"使用了?|运用|采用|利用|借助|通过|操作|用(?!户|途|量)|在|\b(?:used|using|with|via)\b",
    re.IGNORECASE,
)
_REFERENTIAL_TASK = re.compile(
    r"上述|前述|同一|(?:这|那|该)(?:家|个|张|份|项(?!目)|笔|条|组|批|套|次)|"
    r"该报告|该报表|该周报|该看板|该结果|"
    r"\b(?:the same|the above|this report|this task)\b",
    re.IGNORECASE,
)
_TASK_QUANTITY = re.compile(
    r"\d+(?:\.\d+)?\s*(?:家|个|份|项|条|笔|张|次|套|台|%|％)?"
    r"|[零〇一二两三四五六七八九十百千万亿]+(?:家|个|份|项|条|笔|张|次|套|台)"
)


class _DraftTask(ApiModel):
    evidence_id: str = Field(min_length=1, max_length=32)
    action: str = Field(min_length=1, max_length=32)
    object: str = Field(min_length=2, max_length=128)


class _Draft(ApiModel):
    catalog: Literal["industry", "position", "function", "skill"]
    raw_term: str | None = Field(default=None, max_length=192)
    lookup_term: str = Field(min_length=1, max_length=192)
    relation: str = Field(min_length=1, max_length=40)
    evidence_ids: list[str] = Field(min_length=1, max_length=4)
    basis: str = Field(min_length=1, max_length=128)
    inferred: bool = Field(default=False, strict=True)
    evidence_tasks: list[_DraftTask] = Field(default_factory=list, max_length=4)
    skill_kind: Literal["SKILL", "TOOL", "METHOD"] | None = None
    usage: (
        Literal[
            "resume_performed",
            "resume_assisted",
            "resume_self_reported",
            "resume_team_only",
            "resume_training",
            "resume_intent",
            "resume_unspecified",
        ]
        | None
    ) = None
    polarity: Literal["positive", "negative", "unclear"] | None = None
    logic_quote: str | None = Field(default=None, max_length=500)


class _DraftEpisode(ApiModel):
    experience_ref: str
    candidates: list[dict] = Field(max_length=18)
    observations: list[dict] = Field(default_factory=list, max_length=3)


class _DraftResponse(ApiModel):
    experiences: list[object]


class _DraftObservation(ApiModel):
    category: Literal["business_scope", "responsibility", "outcome"]
    evidence_id: str = Field(max_length=32)
    excerpt: str = Field(min_length=2, max_length=300)


def _row_clips(row, fields, *, safe_text, display_value):
    clips = {}
    originals = row.get("original_evidence", ())
    for field in fields:
        excerpts = [
            (item["quote"], item.get("location"), "original")
            for item in originals
            if item.get("field") == field and isinstance(item.get("quote"), str)
        ]
        excerpts.append((display_value(row, field), None, "structured"))
        for raw, location, origin in excerpts:
            if quote := safe_text(raw):
                clips.setdefault(
                    (field, quote),
                    {
                        "field": field,
                        "quote": quote,
                        "origin": origin,
                        "location": safe_text(location)[:256] if location else None,
                    },
                )
    first_by_field = {}
    for key in clips:
        first_by_field.setdefault(key[0], key)
    selected = set(list(dict.fromkeys((*first_by_field.values(), *clips)))[:14])
    return [clip for key, clip in clips.items() if key in selected]


def _rule_options(episode, safe_text):
    if episode is None:
        return {}
    return {
        catalog: [
            {
                "conceptCode": item.concept_code,
                "name": safe_text(item.name),
                **(
                    {"confidence": item.confidence}
                    if catalog in CONFIDENCE_ONLY_EXPERIENCE_CATALOGS
                    else {"weight": item.weight}
                ),
                "relation": item.relationship,
                "evidenceRelations": sorted(
                    {ref.relationship for ref in item.evidence if ref.relationship}
                ),
                "fields": sorted(
                    {ref.source_field for ref in item.evidence if ref.source_field}
                ),
            }
            for item in getattr(episode, f"{catalog}_candidates")
            if item.concept_code is not None
        ]
        for catalog in ("industry", "position", "function", "skill")
    }


def _work_inference_catalogs(clips, existing, options):
    if not any(_personal_action(clip) for clip in clips):
        return []
    covered = {
        item["catalog"]
        for item in existing
        if item.get("conceptCode")
        and item["relation"] in _WORK_GROUNDED_RELATIONS.get(item["catalog"], ())
    }
    for catalog, accepted in _WORK_GROUNDED_RELATIONS.items():
        if any(
            item["relation"] in accepted
            or accepted.intersection(item["evidenceRelations"])
            # A deterministic position hit can have an unqualified title or responsibility.
            or catalog == "position"
            for item in options.get(catalog, ())
        ):
            covered.add(catalog)
    unresolved = _WORK_INFERENCE_RELATIONS.keys() - covered
    if len({clip["field"] for clip in clips if _inference_support(clip)}) < 2:
        unresolved.discard("industry")
    return sorted(unresolved)


def _review_needed(clips, existing, options):
    narrative = [clip for clip in clips if clip["field"] in _NARRATIVE_FIELDS]
    if not narrative:
        return False
    structured_quotes = {
        _compact(clip["quote"]) for clip in narrative if clip["origin"] == "structured"
    }
    if any(
        clip["origin"] == "original"
        and not any(_compact(clip["quote"]) in text for text in structured_quotes)
        for clip in narrative
    ):
        return True
    covered = {item["catalog"] for item in existing}
    fields = set()
    for catalog, candidates in options.items():
        score = (
            "confidence" if catalog in CONFIDENCE_ONLY_EXPERIENCE_CATALOGS else "weight"
        )
        if len(candidates) == 1 and candidates[0][score] >= _STRONG_RULE_SCORE:
            covered.add(catalog)
            fields.update(candidates[0]["fields"])
    return not (
        {"industry", "position"} <= covered
        and all(clip["field"] in fields for clip in narrative)
    )


def prepare_experience_semantics(frozen, occupation, *, safe_text, display_value):
    """Select evidence gaps after the source and deterministic rules have been read."""
    revisions = {row["resume_id"]: row["revision"] for row in frozen["sources"]}
    primary = frozen["primary_resume_id"]
    knowledge = frozen.get("knowledge", {})
    archived = knowledge.get("archived_semantics", {})
    partial = set(knowledge.get("partial_archive_semantics", ()))
    rule_episodes = {
        f"{item.source.resume_id}/{item.source.source_type}/{item.source.record_id}": item
        for item in occupation.experiences
    }
    source_refs = {}
    episodes = {}
    for table, fields in _FIELDS.items():
        for row in frozen["facts"].get(table, ()):
            resume = row["resume_id"]
            if resume not in revisions or (
                resume != primary and not row.get("supplement_id")
            ):
                continue
            locator = f"{resume}/{table}/{row['id']}"
            rule_episode = rule_episodes.get(locator)
            complete_archive = locator in archived and locator not in partial
            archived_catalogs = {item["catalog"] for item in archived.get(locator, ())}
            missing_catalogs = [
                catalog
                for catalog in sorted(
                    CONFIDENCE_ONLY_EXPERIENCE_CATALOGS - archived_catalogs
                )
                if rule_episode is None
                or not any(
                    item.concept_code
                    for item in getattr(rule_episode, f"{catalog}_candidates")
                )
            ]
            clips = _row_clips(
                row, fields, safe_text=safe_text, display_value=display_value
            )
            narrative_fields = (
                _CLASSIFICATION_NARRATIVE if complete_archive else _NARRATIVE_FIELDS
            )
            if any(clip["field"] in narrative_fields for clip in clips):
                if not complete_archive:
                    missing_catalogs = []
            else:
                named_fields = {
                    clip["field"]
                    for clip in clips
                    if not (
                        clip["field"] == "industry_name"
                        and employer_nature_label(clip["quote"])
                    )
                }
                missing_catalogs = [
                    catalog
                    for catalog in missing_catalogs
                    if _CLASSIFICATION_FIELDS[catalog] & named_fields
                ]
                if not missing_catalogs:
                    continue
            existing = []
            for catalog, field, reference, relation in _STRUCTURED:
                label = safe_text(display_value(row, field))
                if label and (code := row.get(reference)):
                    if catalog == "industry" and table == _PROJECT:
                        relation = "project_context"
                    existing.append(
                        {
                            "catalog": catalog,
                            "name": label,
                            "conceptCode": code,
                            "relation": relation,
                        }
                    )
            existing.extend(
                {
                    "catalog": item["catalog"],
                    "name": safe_text(item["name"]),
                    "conceptCode": item["conceptCode"],
                    "relation": item["relation"],
                }
                for item in archived.get(locator, ())
            )
            if rule_episode:
                existing.extend(
                    {
                        "catalog": "skill",
                        "name": safe_text(skill.name),
                        "conceptCode": skill.concept_code,
                        "relation": "practiced_skill",
                    }
                    for skill in rule_episode.skills
                    if skill.concept_code
                )
            # The archived and deterministic projections may refer to the same
            # skill. Keep one grounding in the request, preserving distinct relations.
            seen = {}
            for item in existing:
                identity = (
                    item["catalog"],
                    item.get("conceptCode") or item["name"],
                    item["relation"],
                )
                seen.setdefault(identity, item)
            existing = list(seen.values())
            options = _rule_options(rule_episode, safe_text)
            inference_catalogs = (
                _work_inference_catalogs(clips, existing, options)
                if table == _WORK
                else []
            )
            if complete_archive:
                missing_catalogs = sorted(
                    set(missing_catalogs) | set(inference_catalogs)
                )
                if not missing_catalogs:
                    continue
            if not (
                missing_catalogs
                or inference_catalogs
                or _review_needed(clips, existing, options)
            ):
                continue
            employer = knowledge.get("company", {}).get(str(row.get("company_id")), {})
            main_business = (
                safe_text(employer.get("main_business") or "") if table == _WORK else ""
            )
            ref = f"x{len(episodes) + 1}"
            proof = {f"{ref}.e{i}": clip for i, clip in enumerate(clips, 1)}
            episodes[ref] = {
                "input": {
                    "experienceRef": ref,
                    "sourceRef": source_refs.setdefault(
                        resume, f"s{len(source_refs) + 1}"
                    ),
                    "kind": "work" if table == _WORK else "project",
                    "scope": "current" if resume == primary else "historical",
                    "evidence": [
                        {
                            "id": key,
                            "field": clip["field"],
                            "quote": clip["quote"],
                            "origin": clip["origin"],
                        }
                        for key, clip in proof.items()
                    ],
                    "existing": existing,
                    "ruleCandidates": options,
                    **(
                        {"inferenceCatalogs": inference_catalogs}
                        if inference_catalogs
                        else {}
                    ),
                    **(
                        {"companyDirectory": {"mainBusiness": main_business}}
                        if main_business
                        else {}
                    ),
                    **(
                        {"missingCatalogs": missing_catalogs}
                        if missing_catalogs
                        else {}
                    ),
                },
                "source": {
                    "resumeId": str(resume),
                    "revision": revisions[resume],
                    "sourceType": table,
                    "recordId": str(row["id"]),
                    "supplementId": str(row["supplement_id"])
                    if row.get("supplement_id")
                    else None,
                },
                "reference": locator,
                "proof": proof,
            }
    return episodes


def _compact(text):
    return "".join(text.split()).casefold()


def _allows_personal_action(clause, *, assisted=None):
    return (
        assisted is None or bool(_ASSISTED_ACTION.search(clause)) == assisted
    ) and not (
        _GENERIC_DUTY.search(clause)
        or _CLASSIFICATION_EXCLUDED.search(clause)
        or _NEGATED.search(clause)
        or _CONTEXT_ONLY.search(clause)
        or _OTHER_ACTOR.search(clause)
        or _CONTEXT_SUBJECT.match(clause)
        or _TEAM_SUBJECT.match(clause)
        or _TEAM_USAGE.search(clause)
        or _NON_USE.search(clause)
    )


def _personal_action(clip, *, assisted=None, own_business=False):
    if clip["field"] not in _CLASSIFICATION_NARRATIVE:
        return False
    text = _REQUIREMENTS.split(clip["quote"], maxsplit=1)[0]
    return any(
        len(_compact(clause)) >= 8
        and _ACTION.search(clause)
        and _allows_personal_action(clause, assisted=assisted)
        and (not own_business or not _CLIENT_CONTEXT.search(clause))
        for part in _CLASSIFICATION_CLAUSE.split(text)
        if (clause := part.strip())
    )


def _inference_support(clip):
    return _personal_action(clip) or clip["field"] in _WORK_INFERENCE_CONTEXT


def _inferred_evidence(item, episode, clips):
    if (
        item.catalog not in episode["input"].get("inferenceCatalogs", ())
        or item.relation not in _WORK_INFERENCE_RELATIONS.get(item.catalog, ())
        or item.raw_term is not None
    ):
        return []
    assisted = None
    if item.relation in _INFERRED_CLASSIFICATION_RELATIONS:
        assisted = item.relation == "assisted_role"
    elif item.catalog == "skill":
        assisted = item.usage == "resume_assisted"
    actions = [
        clip
        for clip in clips
        if _personal_action(
            clip, assisted=assisted, own_business=item.catalog == "industry"
        )
    ]
    if not actions or item.catalog != "industry":
        return actions
    context = [clip for clip in clips if clip["field"] in _WORK_INFERENCE_CONTEXT]
    evidence = actions + context
    if (
        len({clip["field"] for clip in evidence}) < 2
        or len({_compact(clip["quote"]) for clip in evidence}) < 2
    ):
        return []
    return evidence


def _classification_clip_supports(clip, relation, terms, *, allow_inference):
    text = _REQUIREMENTS.split(clip["quote"], maxsplit=1)[0]
    narrative = clip["field"] in _CLASSIFICATION_NARRATIVE
    for clause in _CLASSIFICATION_CLAUSE.split(text):
        clause = clause.strip()
        if (
            not clause
            or _NEGATED.search(clause)
            or _CLASSIFICATION_EXCLUDED.search(clause)
            or (narrative and _CONTEXT_ONLY.search(clause))
        ):
            continue
        has_term = any(term in _compact(clause) for term in terms)
        if not narrative:
            if has_term:
                return True
            continue
        if not re.search(_CLASSIFICATION_CUES[relation], clause, re.IGNORECASE):
            continue
        if relation in {"direct_business", "owned_role", "assisted_role"} and (
            _OTHER_ACTOR.search(clause)
        ):
            continue
        if relation in {"work_industry", "direct_business"} and re.search(
            _CLASSIFICATION_CUES["customer_industry"], clause, re.IGNORECASE
        ):
            continue
        if relation == "owned_role" and re.search(
            _CLASSIFICATION_CUES["assisted_role"], clause, re.IGNORECASE
        ):
            continue
        if has_term or allow_inference:
            return True
    return False


def _classification_proof(item, episode, raw_term, lookup):
    weights = _CLASSIFICATION_CONFIDENCE[item.relation]
    cited_ids = set(item.evidence_ids)
    terms = {_compact(term) for term in (raw_term, lookup) if term}
    infer_role = (
        not raw_term
        and episode["input"]["kind"] == "project"
        and item.relation in _INFERRED_CLASSIFICATION_RELATIONS
    )
    supporting = []
    for key, clip in episode["proof"].items():
        field = clip["field"]
        if field not in weights or (
            field == "industry_name"
            and item.relation == "project_context"
            and episode["input"]["kind"] == "work"
        ):
            continue
        cited = key in cited_ids
        if _classification_clip_supports(
            clip, item.relation, terms, allow_inference=cited and infer_role
        ):
            supporting.append((clip, cited))
    if not any(cited for _, cited in supporting):
        return 0.0, []
    supporting.sort(key=lambda proof: -weights[proof[0]["field"]])
    strongest = supporting[:4]
    if not any(cited for _, cited in strongest):
        strongest[-1] = next(proof for proof in supporting if proof[1])
    return weights[strongest[0][0]["field"]], [clip for clip, _ in strongest]


def _skill_context(evidence, term):
    clauses = [
        (clip["field"], clause)
        for clip in evidence
        for clause in _CLAUSE.split(clip["quote"])
        if _compact(term) in _compact(clause)
    ]
    team_only = any(
        (_TEAM_USAGE.search(clause) or _GROUP_STACK.search(clause))
        and not _DIRECT_ACTOR.search(clause)
        for _, clause in clauses
    )
    personal_context = any(
        field in _NARRATIVE_FIELDS - {"tech_stack"}
        and not _NON_USE.search(clause)
        and (
            not (_TEAM_USAGE.search(clause) or _GROUP_STACK.search(clause))
            or _DIRECT_ACTOR.search(clause)
        )
        for field, clause in clauses
    )
    negative_context = bool(clauses) and all(
        field == "tech_stack" or _NON_USE.search(clause) for field, clause in clauses
    )
    return team_only, personal_context, negative_context


def _score_checks(item, clip, clause, term):
    if item.catalog == "function":
        direct = resume_compact_key(term) in resume_compact_key(clause)
        if clip["field"] == "function_name":
            stated = item.relation == "stated_role" and direct
            return stated, stated
        if (
            clip["field"] not in _CLASSIFICATION_NARRATIVE
            or not (_ACTION.search(clause) or _WORK_TASK_VERB.search(clause))
            or not _allows_personal_action(
                clause, assisted=item.relation == "assisted_role"
            )
        ):
            return False, False
        return direct, bool(_PERSON_SUBJECT.match(clause))

    if clip["field"] not in _CLASSIFICATION_NARRATIVE or (
        resume_compact_key(term) not in resume_compact_key(clause)
    ):
        return False, False
    own = bool(_PERSON_SUBJECT.match(clause))
    team = _TEAM_SUBJECT.match(clause) or _TEAM_USAGE.search(clause)
    if item.usage == "resume_team_only":
        return bool(team and not own), bool(_TEAM_SUBJECT.match(clause) and not own)
    if not own and (
        team or _OTHER_ACTOR.match(clause) or _CONTEXT_SUBJECT.match(clause)
    ):
        return False, False
    if item.usage in {"resume_performed", "resume_assisted"}:
        task = _WORK_TASK_VERB.search(clause)
        used = task or (
            _SKILL_USE.search(clause) and not _SKILL_DECLARATION.search(clause)
        )
        if not used or not _allows_personal_action(
            clause, assisted=item.usage == "resume_assisted"
        ):
            return False, False
    return True, own


def _task_object_key(text):
    compact = resume_compact_key(text)
    compact = _TASK_QUANTITY.sub("", compact)
    compact = re.sub(r"周度|月度|季度", lambda match: match[0][:-1], compact)
    compact = re.sub(r"(周|月|年)报(?:告|表)", r"\1报", compact)
    compact = re.sub(r"各个?|每个?", "", compact)
    return "".join(char for char in compact if char.isalnum())


def _tool_binds_task(before_action, term):
    tool_key = resume_compact_key(term)
    bound = False
    for cue in _TOOL_USE_PREFIX.finditer(before_action):
        matches = resume_compact_key(before_action[cue.end() :]).startswith(tool_key)
        if cue[0] != "在" or matches:
            bound = matches
    return bound


def _verified_task(item, task, clip, term):
    if clip["field"] not in _CLASSIFICATION_NARRATIVE or not _WORK_TASK_VERB.fullmatch(
        task.action
    ):
        return None
    target = _task_object_key(task.object)
    if len(target) < 3 or target == _task_object_key(term):
        return None
    action = re.escape(task.action)
    pair = re.compile(rf"{action}\s*(?:了|的|过)?\s*{re.escape(task.object)}")
    negates_action = re.compile(
        rf"(?:不|未|还没|不会|无需|计划|拟|打算)(?:实际|能)?\s*{action}"
    )
    assisted = item.relation == "assisted_role" or item.usage == "resume_assisted"
    text = _REQUIREMENTS.split(clip["quote"], maxsplit=1)[0]
    for sentence in _CLAUSE.split(text):
        if _REFERENTIAL_TASK.search(sentence):
            continue
        clauses = [part.strip() for part in _CLASSIFICATION_CLAUSE.split(sentence)]
        named_function = item.catalog == "function" and any(
            _score_checks(item, clip, clause, term)[0] for clause in clauses
        )
        for clause in clauses:
            if (
                (task_match := pair.search(clause)) is None
                or negates_action.search(clause)
                or not _allows_personal_action(clause, assisted=assisted)
            ):
                continue
            if (
                item.catalog == "skill"
                and not _score_checks(item, clip, clause, term)[0]
            ):
                continue
            if (
                item.catalog == "skill"
                and item.skill_kind == "TOOL"
                and not _tool_binds_task(clause[: task_match.start()], term)
            ):
                continue
            return target, resume_compact_key(task.action), named_function
    return None


def _independent_tasks(item, cited, term):
    if item.relation == "stated_role":
        return False
    if item.catalog == "skill" and (
        item.logic_quote
        or item.polarity != "positive"
        or item.usage not in {"resume_performed", "resume_assisted"}
    ):
        return False
    tasks = {}
    for task in item.evidence_tasks:
        if task.evidence_id in tasks or (clip := cited.get(task.evidence_id)) is None:
            continue
        if verified := _verified_task(item, task, clip, term):
            tasks[task.evidence_id] = verified
    # Different fields or IDs can still describe the same work. Favor precision
    # when one target is a shorter form or near-duplicate of the other.
    return any(
        (
            item.catalog == "skill"
            or (left_named and right_named)
            or left_action == right_action
        )
        and left not in right
        and right not in left
        and SequenceMatcher(None, left, right, autojunk=False).ratio() < 0.72
        for (left, left_action, left_named), (
            right,
            right_action,
            right_named,
        ) in combinations(tasks.values(), 2)
    )


def _evidence_checks(item, evidence, term):
    for clip in evidence:
        text = _REQUIREMENTS.split(clip["quote"], maxsplit=1)[0]
        for part in _CLASSIFICATION_CLAUSE.split(text):
            yield _score_checks(item, clip, part.strip(), term)


def _evidence_scores(item, cited, raw_term, lookup):
    term = (raw_term or lookup) if item.catalog == "skill" else lookup
    strongest = max(map(sum, _evidence_checks(item, cited.values(), term)), default=0)
    points = strongest + _independent_tasks(item, cited, term)
    confidence = round(_MIN_CONFIDENCE + points * (1 - _MIN_CONFIDENCE) / 4, 2)
    return {"relevance": _MIN_RELEVANCE, "confidence": confidence}


def _verified_candidate(raw, episode, safe_text):
    raw = {
        key: value
        for key, value in raw.items()
        if key not in {"relevance", "confidence"}
    }
    try:
        item = _Draft.model_validate(raw)
    except ValidationError:
        return None
    missing_catalogs = episode["input"].get("missingCatalogs")
    if missing_catalogs and item.catalog not in missing_catalogs:
        return None
    if item.relation not in SEMANTIC_RELATIONS[item.catalog] or (
        item.relation == "work_industry" and episode["input"]["kind"] == "project"
    ):
        return None
    if any(key not in episode["proof"] for key in item.evidence_ids):
        return None
    cited = {key: episode["proof"][key] for key in item.evidence_ids}
    evidence = list(cited.values())
    raw_term = safe_text(item.raw_term) if item.raw_term else None
    lookup, basis = safe_text(item.lookup_term), safe_text(item.basis)
    if item.catalog == "skill" and not item.inferred and not raw_term:
        return None
    if (
        not basis
        or not resume_lookup_key(lookup)
        or "****" in lookup
        or lookup != item.lookup_term.strip()
    ):
        return None
    if item.raw_term and (
        raw_term != item.raw_term.strip()
        or "****" in raw_term
        or not any(_compact(raw_term) in _compact(clip["quote"]) for clip in evidence)
    ):
        return None
    if item.catalog == "industry" and employer_nature_label(lookup):
        return None
    if not any(
        clip["field"] in _NARRATIVE_FIELDS
        or _compact(raw_term or lookup) in _compact(clip["quote"])
        for clip in evidence
    ):
        return None
    if item.inferred:
        evidence = _inferred_evidence(item, episode, evidence)
        if not evidence:
            return None
        scores = {"confidence": _MIN_CONFIDENCE}
        if item.catalog == "skill":
            if (
                item.skill_kind not in {"SKILL", "METHOD"}
                or item.usage not in {"resume_performed", "resume_assisted"}
                or item.polarity != "positive"
                or item.logic_quote
            ):
                return None
            scores["relevance"] = _MIN_CONFIDENCE
    elif item.catalog in CONFIDENCE_ONLY_EXPERIENCE_CATALOGS:
        confidence, evidence = _classification_proof(item, episode, raw_term, lookup)
        if confidence < _MIN_CONFIDENCE:
            return None
        scores = {"confidence": confidence}
    else:
        scores = _evidence_scores(item, cited, raw_term, lookup)
    result = {
        "catalog": item.catalog,
        "rawTerm": raw_term,
        "lookupTerm": lookup,
        "relation": item.relation,
        "basis": basis,
        **({"inferred": True} if item.inferred else {}),
        **scores,
        "qualifiers": [],
        "evidence": [
            {
                "field": clip["field"],
                "snippet": clip["quote"],
                "location": clip["location"],
                "origin": clip["origin"],
            }
            for clip in evidence
        ],
    }
    if item.catalog == "skill":
        if not (item.skill_kind and item.usage and item.polarity):
            return None
        term = raw_term or lookup
        team_only, personal_context, negative_context = _skill_context(evidence, term)
        if item.relation == "practiced_skill" and not item.inferred:
            personal_context = personal_context and any(
                direct for direct, _ in _evidence_checks(item, evidence, term)
            )
        personal_context = personal_context or item.inferred
        result.update(
            skillKind=item.skill_kind,
            usage=item.usage,
            polarity=item.polarity,
            qualifiers=[item.skill_kind],
        )
        if item.logic_quote:
            logic = safe_text(item.logic_quote)
            if not logic or not any(
                _compact(logic) in _compact(clip["quote"]) for clip in evidence
            ):
                return None
            result["logicQuote"] = logic
            if any(separation in logic for separation in ("或", "任选", "二选一")):
                result["status"] = "alternative_group"
        if (
            item.polarity != "positive"
            or _SKILL_RELATIONS.get(item.usage) != item.relation
            or item.relation == "practiced_skill"
            and not personal_context
        ):
            if negative_context or team_only and not personal_context:
                result.setdefault("status", "non_practical")
            else:
                return None
        if item.relation == "team_environment" and (not team_only or personal_context):
            return None
    elif any(
        value is not None
        for value in (item.skill_kind, item.usage, item.polarity, item.logic_quote)
    ):
        return None
    return result


def _validated_observation(raw, episode, safe_text):
    try:
        item = _DraftObservation.model_validate(raw)
    except ValidationError:
        return None
    if not (clip := episode["proof"].get(item.evidence_id)):
        return None
    label, fields = _OBSERVATIONS[item.category]
    excerpt = safe_text(item.excerpt)
    if (
        clip["origin"] != "original"
        or clip["field"] not in fields
        or excerpt != item.excerpt.strip()
        or "****" in excerpt
        or excerpt not in clip["quote"]
        or any(
            _compact(excerpt) in _compact(other["quote"])
            for other in episode["proof"].values()
            if other["origin"] == "structured"
        )
    ):
        return None
    return AssistanceItem(
        task="experience",
        category=item.category,
        title=label,
        detail=excerpt,
        evidence=[
            AssistanceEvidence.model_validate(
                episode["source"]
                | {
                    "field": clip["field"],
                    "snippet": excerpt,
                    "location": clip["location"],
                }
            )
        ],
    )


def _validate_draft_episode(item, episode, *, safe_text):
    candidates = [
        result
        for candidate in item.candidates
        if (result := _verified_candidate(candidate, episode, safe_text)) is not None
    ]
    observations = []
    if not episode["input"].get("missingCatalogs"):
        observations = [
            result
            for candidate in item.observations
            if (result := _validated_observation(candidate, episode, safe_text))
            is not None
        ]
    complete = len(candidates) == len(item.candidates) and len(observations) == len(
        item.observations
    )
    return "completed" if complete else "partial", candidates, observations


def validate_experience_response(raw, episodes, *, safe_text):
    draft = _DraftResponse.model_validate_json(raw)
    by_ref = {}
    for row in draft.experiences:
        if isinstance(row, dict):
            key = row.get("experienceRef", row.get("experience_ref"))
            if isinstance(key, str) and key in episodes:
                by_ref[key] = None if key in by_ref else row

    matched = {}
    for key, episode in episodes.items():
        if (row := by_ref.get(key)) is None:
            continue
        try:
            item = _DraftEpisode.model_validate(row)
        except ValidationError:
            continue
        matched[key] = _validate_draft_episode(item, episode, safe_text=safe_text)
    return matched


def resolve_talent_semantics(
    engine, episodes, candidates_by_id, *, model, prompt_version
):
    grounded = {
        episodes[key]["reference"]: candidates
        for key, (_, candidates) in candidates_by_id.items()
        if candidates
    }
    bound, catalog_digest = {}, None
    if grounded:
        with engine.connect() as connection:
            bound, catalog_digest = resolve_grounded_semantics(
                connection,
                grounded,
                confidence_only_catalogs=CONFIDENCE_ONLY_EXPERIENCE_CATALOGS,
            )
    results = {}
    for key, episode in episodes.items():
        status, _ = candidates_by_id.get(key, ("unavailable", []))
        results[episode["reference"]] = {
            "status": status,
            "source": episode["source"],
            **bound.get(episode["reference"], {}),
        }
        existing = {
            (item["catalog"], item["conceptCode"], item["relation"])
            for item in episode["input"]["existing"]
        }
        published = results[episode["reference"]]
        if "accepted" in published:
            accepted = [
                item
                for item in published["accepted"]
                if (item["catalog"], item["conceptCode"], item["relation"])
                not in existing
            ]
            grounded_catalogs = {
                item["catalog"]
                for item in accepted
                if not item.get("inferred")
                and item["relation"]
                in _WORK_GROUNDED_RELATIONS.get(item["catalog"], ())
            }
            published["accepted"] = [
                item
                for item in accepted
                if not item.get("inferred") or item["catalog"] not in grounded_catalogs
            ]
    states = {episode["status"] for episode in results.values()}
    status = (
        "insufficient"
        if not states
        else "unavailable"
        if states == {"unavailable"}
        else "completed"
        if states == {"completed"}
        else "partial"
    )
    return {
        "version": 1,
        "model": model,
        "promptVersion": prompt_version,
        "status": status,
        "catalogDigest": catalog_digest,
        "experiences": results,
    }, grounded


def with_talent_semantics(frozen, result):
    if not result["experiences"]:
        return frozen
    knowledge = dict(frozen["knowledge"])
    accepted, nonpractice = {}, {}
    for ref, episode in result["experiences"].items():
        outcomes = [
            item
            for decision in ("accepted", "unresolved", "diagnostics")
            for item in episode.get(decision, ())
        ]
        if candidates := episode.get("accepted"):
            accepted[ref] = candidates
            for item in candidates:
                lane = item["catalog"]
                if knowledge.get(lane) is frozen["knowledge"].get(lane):
                    knowledge[lane] = dict(knowledge.get(lane, {}))
                code = item["conceptCode"]
                knowledge[lane].setdefault(
                    code,
                    {
                        "label": item["name"],
                        "reference": code,
                        "qualifier": item.get("qualifier"),
                    },
                )
        blockers = {
            resume_lookup_key(name)
            for item in outcomes
            if item["catalog"] == "skill"
            and (
                item["relation"] == "team_environment"
                or item.get("status") in _UNCERTAIN
            )
            for name in (item.get("rawTerm"), item.get("lookupTerm"), item.get("name"))
            if name
        }
        if blockers:
            nonpractice[ref] = sorted(blockers)
    if accepted:
        knowledge["talent_semantics"] = accepted
    if nonpractice:
        knowledge["talent_nonpractice_terms"] = nonpractice
    if accepted or nonpractice:
        return frozen | {"knowledge": knowledge}
    return frozen
