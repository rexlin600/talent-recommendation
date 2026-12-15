"""Source-pinned calibration hints for recruiters."""

import re
import unicodedata

_SECTION = re.compile(
    r"^[一二三四五六七八九十]+、(?:基础及客户信息|岗位职责|任职资格|岗位信息)"
)
_PROJECT = re.compile(r"^[一二三四五六七八九十]+、项目信息")
_DECLARATIONS = {
    "学历": (
        r"(?:最低)?学历(?:要求)?[\s:]*不限",
        r"(?:学历(?:要求)?[\s:]*|全日制)(?:全日制)?(?:中专|大专|本科|硕士|博士)",
    ),
    "专业": (
        r"(?:所学)?专业要求[\s:]*不限",
        r"(?:所学)?专业(?:要求|必须)[\s:]*(?:对口|相关|一致)",
    ),
}
_DUTY_CONFLICTS = (
    (r"党建|党务|宣传", r"党建|党务|宣传|党群|新媒体", "资产权证管理"),
    (r"软件|数据开发|大数据|算法", r"软件|开发|数据|算法|代码", "光伏电站运维"),
)
_PROJECT_EXPERIENCE = {"experience", "role", "industry", "function", "project"}


def _notice(kind, message, *lines, requirement_id=None):
    return {
        "kind": kind,
        "message": message,
        "lines": sorted({n for n in lines if n and n > 0}),
        "requirement_id": str(requirement_id) if requirement_id else None,
    }


def _source_lines(archive):
    source = archive.get("input_text") or archive.get("raw_text") or ""
    return {
        i: unicodedata.normalize("NFKC", line).strip()
        for i, line in enumerate(source.splitlines(), 1)
    }


def project_requirements(archive, conditions):
    """Keep provenance for rankable experience preferences from shared JD text."""
    lines = _source_lines(archive)
    project_lines = set()
    in_project = False
    for i, line in lines.items():
        if _PROJECT.match(line):
            in_project = True
        elif _SECTION.match(line):
            in_project = False
        elif in_project:
            project_lines.add(i)
    if not project_lines:
        return {}
    sources = {}
    for item in conditions:
        if item["kind"] not in _PROJECT_EXPERIENCE or not item.get("enabled", True):
            continue
        if not item.get("use_rank") and item.get("tier") != "hard":
            continue
        if (item.get("adjustment") or {}).get("original_differs"):
            continue
        proofs = item.get("evidence") or ()
        if not proofs or not all(
            p.get("source_table") == "job_parse_snapshot"
            and p.get("line_no") in project_lines
            and (
                not archive.get("snapshot_id")
                or str(p.get("source_id")) == str(archive["snapshot_id"])
            )
            for p in proofs
        ):
            continue
        sources[str(item["id"])] = [p["line_no"] for p in proofs]
    return sources


def source_notices(archive, target, conditions, *, project_sources=None):
    lines = _source_lines(archive)
    from app.services.job.portrait.project_scope import ambiguous_headings

    if ambiguous := ambiguous_headings(archive.get("title"), lines):
        yield _notice(
            "scope",
            "项目含多个岗位的专属要求，未能唯一归属，请逐项核对。未明确归属的内容保留在原文中。",
            *ambiguous,
        )
    for name, (open_pattern, limited_pattern) in _DECLARATIONS.items():
        open_at = next(
            (i for i, text in lines.items() if re.match(open_pattern, text)), None
        )
        limited_at = next(
            (
                i
                for i, text in lines.items()
                if re.search(limited_pattern, text)
                and not re.search(r"不要求|无需|优先|可放宽|不限制", text)
            ),
            None,
        )
        if open_at and limited_at:
            yield _notice(
                "conflict",
                f"{name}同时出现明确要求和不限，请核对原文中的适用范围。",
                open_at,
                limited_at,
            )

    required = [
        item
        for item in conditions
        if item.get("enabled", True) and item.get("required_for_recommendation")
    ]
    ages = {
        item["label"]: next((p.get("line_no") for p in item.get("evidence", ())), None)
        for item in required
        if item["kind"] == "age_declaration"
    }
    if len(ages) > 1:
        yield _notice(
            "conflict",
            "多处年龄范围不同，当前同时生效。请确认是否应取交集。",
            *ages.values(),
        )
    title = archive.get("title") or ""

    def line_of(pattern):
        return next(
            (i for i, text in lines.items() if re.search(pattern, text, re.IGNORECASE)),
            None,
        )

    for first, other, message in (
        (
            r"试岗\s*\d+\s*天",
            r"^试岗期[\s:]+关",
            "项目与岗位的试岗说明不一致，试岗不参与匹配。",
        ),
        (
            r"一律不要外包/乙方",
            r"近1年乙方经验排除",
            "乙方经历的时间范围不一致，不参与匹配。",
        ),
        (
            r"半年以上带货直播",
            r"一年以上直播带货",
            "直播年限同时出现半年和一年，仅用于排序。",
        ),
        (r"橘朵朵", r"橘多多", "企业名称存在两种写法，不参与匹配。"),
        (
            r"西安区",
            r"西安(?!区)",
            "西安区与西安市可能混淆，核对岗位地址和名称，暂按已登记城市筛选。",
        ),
    ):
        a, b = line_of(first), line_of(other)
        if a and b:
            yield _notice("conflict", message, a, b)
    if line := line_of(r"\d+\s*[—–\-~至]\s*\d+\s*年以上.{0,25}经验"):
        yield _notice(
            "conflict", "经验年限同时出现区间和下限，请核实年限及是否有上限。", line
        )
    duties = "\n".join(
        [
            *(archive.get("responsibilities") or ()),
            *(archive.get("content_items") or ()),
        ]
    )
    labels = {entry["label"] for entry in target["work_content"]}
    for occupation, keyword, activity in _DUTY_CONFLICTS:
        if (
            re.search(occupation, title)
            and not re.search(keyword, duties)
            and activity in labels
        ):
            yield _notice(
                "scope", f"岗位名称与「{activity}」职责方向不同，请核对所属岗位。"
            )
    if not labels and duties.strip():
        yield _notice(
            "duties",
            "已有职责原文，尚未识别可匹配的工作内容。请核对本人任务和业务对象。",
        )

    if project_sources is None:
        project_sources = project_requirements(archive, conditions)
    for item in conditions:
        if proof_lines := project_sources.get(str(item.get("id"))):
            yield _notice(
                "scope",
                f"「{item['label']}」来自项目公共栏，作为相关经历参与排序。",
                *proof_lines,
                requirement_id=item["id"],
            )


def blocked_notices(conditions):
    for row in conditions:
        if (policy := row.get("policy")) and not policy.executable:
            yield _notice(
                "blocked",
                getattr(policy, "guidance", None)
                or f"「{row['label']}」无法自动判断，会阻止推荐。请校准为可验证的硬条件或核对是否属于招聘流程。",
                *(p.get("line_no") for p in row.get("evidence", ())),
                requirement_id=row.get("id"),
            )
