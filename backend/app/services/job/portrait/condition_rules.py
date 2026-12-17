"""The same allowed uses apply to manual specifications and search publication."""

import re

from app.common.fact_definitions import definition
from app.exception.error_codes import ErrorCode
from app.exception.errors import BusinessError
from app.services.job.portrait.declarations import (
    DECLARATION_KINDS,
    is_private_condition_text,
)

EXPERIENCE_KINDS = {
    "experience",
    "business_domain",
    "achievement",
    "project",
    "role",
    "industry",
    "responsibility_scope",
    "function",
    "client_sector",
}
SKILL_KINDS = {"skill", "tool", "method"}
SECTIONS = {
    "school_tier": ["education"],
    "major": ["education"],
    "education": ["education"],
    "education_mode": ["education"],
    "certificate": ["credential"],
    "work_schedule": ["intent"],
    "project": ["project"],
    "language": ["skill", "summary"],
    **{k: ["work", "project", "skill"] for k in SKILL_KINDS},
}


def check_manual_rule(row):
    spec = row["rule_spec"]
    if (
        row.get("tier") == "hard"
        or row["kind"]
        in DECLARATION_KINDS
        | {
            "candidate_stage",
            "risk",
            "salary",
            "availability",
            "work_mode",
            "employment_type",
        }
        or is_private_condition_text(row["label"])
        or any(
            is_private_condition_text(t["label"])
            for t in (row.get("rule") or {}).get("terms", ())
        )
    ):
        raise BusinessError(
            ErrorCode.INVALID_REQUEST,
            "补充要求仅适用于可核实的岗位优先条件、加分项或提示。",
        )
    if spec["purpose"] != "review" and re.search(
        r"^(?:排除|不招|不接受|禁止|不要|不得|谢绝|拒绝)|在校生|仅限应届",
        row["label"].strip(),
    ):
        raise BusinessError(ErrorCode.INVALID_REQUEST, "排除声明仅可作为核实提示。")
    if spec.get("experience_query") and (
        row["kind"] not in EXPERIENCE_KINDS | {"other"}
        or re.search(
            r"驾驶证|持证|证书|愿意|意愿|接受出差|学历|毕业院校|985|211",
            row["label"] + spec["experience_query"],
        )
    ):
        raise BusinessError(
            ErrorCode.INVALID_REQUEST,
            "仅可按具体工作行为查找相似经历。证照、学历及意愿需直接核实。",
        )
    if (
        row["kind"] == "other"
        and spec["purpose"] != "review"
        and not (spec.get("evidence_requirement") or spec.get("fact_code"))
    ):
        raise BusinessError(ErrorCode.INVALID_REQUEST, "首次提出的条件请填写核实依据。")
    if spec.get("fact_code") and row.get("rule"):
        raise BusinessError(
            ErrorCode.INVALID_REQUEST, "请在同一条条件中选择标准属性或子条件组。"
        )


def sections(row):
    spec = row.get("rule_spec") or {}
    if spec.get("sections"):
        return list(dict.fromkeys(spec["sections"]))
    d = definition(spec.get("fact_code"), spec.get("part"))
    if d:
        return list(d.sections)
    if row.get("rule"):
        return list(dict.fromkeys(s for t in row["rule"]["terms"] for s in sections(t)))
    return SECTIONS.get(row["kind"], ["work", "project"])


def recall_methods(row):
    if not row.get("enabled", True):
        return [], "已停用"
    if row.get("use_gate"):
        return ["路内过滤", "资格复核"], "按已采纳资料核对"
    if row.get("use") == "review":
        return ["提示核实"], row.get("review_reason") or "待核实"
    if not row.get("use_recall"):
        return ["仅核实"], "不单独发起召回"
    spec = row.get("rule_spec") or {}
    methods = []
    if (
        spec.get("fact_code")
        or row.get("concept_code")
        or row.get("certificate_id")
        or row["kind"] in {"school_tier", "work_schedule"}
        or row.get("rule")
    ):
        methods.append("精确检索")
    methods.append("原文")
    if (
        spec.get("experience_query")
        or row["kind"] in EXPERIENCE_KINDS
        and set(sections(row)) & {"work", "project"}
    ):
        methods.append("经历语义")
    return methods, "按本批材料覆盖核实"
