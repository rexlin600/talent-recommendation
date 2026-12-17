"""A source-only vacancy query and independently traceable occupational guidance."""

import re

from app.common.util.search_document import Redactor, text_key
from app.services.job.document import JobDocument
from app.services.job.parsing.observations import FIELD_ALIASES, extract_observations
from app.services.job.portrait.occupational_target import _title_subject
from app.services.search.semantic_content import (
    Item,
    Passage,
    clean,
    mentions,
    requirement_spans,
    sentences,
)

# Each fragment was reviewed with this exact occupation. Never copy a generic
# catalog description, accept a partial word match or generate duties from aliases.
REVIEWED_TASKS = {
    "导购": "向顾客介绍商品、解答购买问题并提供选购建议",
    "店长": "统筹门店日常经营，协调排班、现场服务和商品管理",
    "收银员": "办理商品或服务结算，按流程核对收款和退款记录并完成交班对账",
    "服务员": "接待顾客并提供用餐服务，按分工跟进点餐、上菜和服务区整理",
    "售后客服": "受理客户在购买或交付后的咨询和问题，记录诉求，并按流程跟进处理或转交",
    "客服专员": "受理客户咨询或业务问题，记录并跟进处理进度",
    "销售代表": "代表所服务的组织联系客户、介绍产品或服务并跟进商机和成交事项",
    "仓库管理员": "处理货物入库、存放、出库与盘点，维护库存记录并核对账实差异",
    "快递员": "按任务收取或送达货物，核对交付信息并记录签收或异常",
    "分拣员": "依作业要求辨识和处理货物，核对品项、数量及交接信息",
    "保洁员": "按作业要求清洁和维护指定区域，处理日常垃圾并保持环境整洁",
    "产品经理": "梳理用户和业务需求，明确产品方案及优先级",
    "前端开发工程师": "开发及维护面向用户的网页或应用界面，实现交互逻辑",
    "软件测试工程师": "根据软件需求设计和执行测试，记录并跟踪缺陷，验证修复及相关功能的回归结果",
    "数据分析师": "围绕业务问题整理和分析数据，核对数据口径，呈现结果并解释关键发现",
    "招聘专员": "对接招聘需求，寻找和筛选候选人，协调面试并跟进招聘流程",
    "出纳": "办理现金和银行收付款，登记收支日记账，核对资金余额及相关凭证",
    "会计": "审核和记录经济业务，维护账务资料",
}


def reviewed_task(name, description):
    task = REVIEWED_TASKS.get(name)
    if (
        not task
        or not description
        or not clean(description)
        or re.search(
            r"可能|通常|职责不明|不足以|不确定|以.{0,10}为准|不负责|不包含|未限定",
            description,
        )
    ):
        return None
    if name == "导购":
        description = description.removeprefix("在零售场景中")
    if description.startswith(task) and description[len(task) : len(task) + 1] in (
        "",
        "。",
        "，",
    ):
        return task
    return None


_RELEVANT = {
    "role",
    "function",
    "business_domain",
    "industry",
    "experience",
    "responsibility_scope",
    "project",
    "method",
    "tool",
    "skill",
}
_SOURCE_TABLES = {
    "job_basic",
    "job_duty",
    "job_work_content",
    "job_qualification",
    "job_parse_snapshot",
    "parse_snapshot",
}
_GENERIC_TITLE = re.compile(
    r"岗位(?:\s*#\d+)?|职位|员工|其他|不限|人员|职员|专员|经理|主管"
)
_TASKS = {"responsibilities", "content_items", "content_summary", "summary_text"}
_QUALIFICATIONS = {
    "related_experience",
    "position_requirement",
    "industry_requirement",
    "skill",
    "required_skill",
    "tool",
    "method",
    "major",
    "language",
    "preferred_requirements",
    "bonus_notes",
    "other_requirements",
}
_CONTEXT_FIELDS = ("position_category", "industry_name", "work_context")
_OCCUPATIONAL_FIELDS = _TASKS | _QUALIFICATIONS | set(_CONTEXT_FIELDS)
_FIELD_PREFIX = re.compile(
    r"^(?:"
    + "|".join(
        re.escape(label)
        for key in sorted(_OCCUPATIONAL_FIELDS)
        for label in FIELD_ALIASES[key]
    )
    + r")\s*[:：\t]\s*",
    re.IGNORECASE,
)
_SECTION_END = re.compile(
    r"^(?:[一二三四五六七八九十]+[、.．]|薪资|薪酬|福利|面试|入职|试岗|试用期|"
    r"岗位地址|(?:全部)?工作地[点址]|工作时间|联系方式|其他要求|以下不要|招聘人数)"
)


def _allowed(row):
    return (
        row.get("enabled")
        and row.get("use_recall")
        and row.get("use") not in ("review", "opportunity", "exclude")
        and row.get("basis") != "inferred"
        and row.get("tier") != "exclude"
        and not row["kind"].endswith("_exclusion")
    )


def _requirements(doc, scrub, title):
    """Use the published evidence, never assemble a sentence from standardized terms."""
    roles, muted = set(), set()
    industry_rule = False
    block_industry = False
    active = []
    retired = set((doc.get("condition_context") or {}).get("unavailable", ()))
    for i, row in enumerate(doc.get("requirements", ())):
        terms = row.get("terms") or [row]
        allow = _allowed(row) and str(row.get("requirement_id")) not in retired
        labels = set()
        for term in terms:
            kind = term["kind"]
            industry_rule |= kind == "industry"
            if kind == "industry" and not allow:
                # An inferred qualification is not evidence that the candidate
                # must have worked in this industry. A literal JD sector can
                # still describe the vacancy unless it was explicitly muted.
                block_industry |= (
                    row.get("basis") != "inferred"
                    or not row.get("enabled")
                    or row.get("tier") == "exclude"
                    or row.get("use") == "exclude"
                )
            label = (
                title if term.get("value_ref") == "title" else scrub(term.get("label"))
            )
            if kind == "role":
                roles.add(
                    (term.get("concept_code") or "")
                    if allow and label == title
                    else None
                )
            if kind in _RELEVANT and label:
                labels.add(label)
        if not allow:
            muted.update(labels)
        if allow and all(term["kind"] in _RELEVANT for term in terms):
            active.append((i, row, labels))

    items = []
    for i, row, labels in active:
        for j, ref in enumerate(row.get("source_refs", ())):
            # References into a duty or the title are already represented there.
            if not ref.get("quote") or ref.get("source_table") not in _SOURCE_TABLES:
                continue
            raw = _FIELD_PREFIX.sub("", scrub(ref["quote"]))
            for value in requirement_spans(raw, muted - labels):
                if value != title:
                    items.append(
                        Item(value, f"requirements[{i}].source_refs[{j}].quote")
                    )
    return items, roles, muted, industry_rule, block_industry


def _source_fields(doc, scrub, title):
    """Only read labeled occupational fields of this vacancy, never the whole JD."""
    raw = doc.get("source_content") or ""
    if not raw or not title:
        return
    fields = extract_observations(JobDocument(raw), raw)
    if any(
        field.field == "title"
        and not field.inferred
        and text_key(_title_subject(scrub(field.value)) or "") != text_key(title)
        for field in fields
    ):
        return
    lines = raw.splitlines()
    for field in fields:
        kind = field.field
        if field.inferred or not field.line or kind not in _OCCUPATIONAL_FIELDS:
            continue
        if field.label == "其他要求":
            continue
        # A form may continue onto the next section. Do not let arbitrary
        # following rows become part of an empty field or a single-line label.
        index = field.line - 1
        for offset, line in enumerate(field.value.splitlines()):
            if (offset and kind in _CONTEXT_FIELDS) or _SECTION_END.match(line):
                break
            if not offset and line not in lines[index]:
                index += 1  # standalone heading
            while index < len(lines) and not lines[index].strip():
                index += 1
            if index >= len(lines) or line not in lines[index]:
                break
            if not line.strip(" -—–_/：:"):
                break
            if value := scrub(line):
                yield kind, value, f"source_content[{index}]"
            index += 1


def passage(doc, position=None):
    extras = doc.get("archive_extras") or {}
    aliases = (extras.get("employer") or {}).get("aliases") or ()
    scrub = Redactor([doc.get("company"), *aliases]).scrub
    title = clean(_title_subject(scrub(doc.get("title"))))
    if _GENERIC_TITLE.fullmatch(title):
        title = ""
    requirements, roles, muted, industry_rule, block_industry = _requirements(
        doc, scrub, title
    )
    duties = doc.get("duties") or []
    tasks = [
        Item(line, f"duties[{i}]")
        for i, duty in enumerate(duties)
        for line in sentences(duty["text"])
    ]
    duty = extras.get("duty") or {}
    contexts = [
        Item(line, f"archive_extras.duty.work_context[{i}]")
        for i, value in enumerate(duty.get("work_context") or ())
        for line in sentences(scrub(value))
    ]
    basic = doc.get("basic") or {}
    industry = clean(scrub(basic.get("industry_name")))
    metadata = {key: [] for key in _CONTEXT_FIELDS}
    has_duty = bool(duties)
    for kind, value, path in _source_fields(doc, scrub, title):
        if kind == "industry_name":
            if block_industry or (industry and text_key(value) != text_key(industry)):
                continue
        elif kind not in _QUALIFICATIONS and any(
            mentions(value, term) for term in muted
        ):
            continue
        if kind in _CONTEXT_FIELDS:
            if clean(value):
                metadata[kind].append(Item(value, path))
        elif kind in _TASKS:
            # Respect edited duties and the existing multi-role selection.
            if not duties and None not in roles:
                has_duty = True
                tasks.extend(Item(line, path) for line in sentences(value))
        else:
            requirements.extend(
                Item(line, path) for line in requirement_spans(value, muted)
            )
    contexts.extend(item for group in metadata.values() for item in group)
    if not industry_rule and industry:
        contexts.append(Item(industry, "basic.industry_name"))
    allow_title = bool(title and not has_duty and roles and None not in roles)
    result = Passage(
        [Item(title, "title")] if title and title not in muted else [],
        [tasks, requirements],
        contexts,
        allow_title=allow_title,
    )
    result.add_activities(("duties[",), muted)
    # A role-only query is independent of the availability and wording of its
    # catalog entry. Only the separate expansion is conditional on the binding.
    if position is None:
        position = (doc.get("semantic_expansions") or {}).get("position")
    code = basic.get("title_concept_code")
    if (
        result.mode in ("title_only", "title_context")
        and position
        and len(roles) == 1
        and position.get("concept_code")
        and position.get("concept_code") in roles
        and (not code or code in roles)
        and position.get("quote")
        and position["quote"] == REVIEWED_TASKS.get(title)
        and not any(mentions(position["quote"], term) for term in muted)
    ):
        result.expansions["position"] = {
            "concept_code": position["concept_code"],
            "quote": position["quote"],
        }
    return result


def render(doc):
    return passage(doc).text()
