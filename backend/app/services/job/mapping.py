"""Use an LLM to find source facts and normalize them with the job parser."""

import json
import re
from collections.abc import Callable, Sequence
from dataclasses import dataclass

from pydantic import BaseModel, ConfigDict, Field, ValidationError

from app.common.enums.job_enums import JobQualityStatus
from app.prompts.job import read_prompt
from app.schemas.job.archive import (
    JOB_DETAIL_TABLES,
    JobProfileFields,
    JobProfileInputSections,
)
from app.services.job.document import JobDocument
from app.services.job.parsing import ParsedJob, parse_job_document
from app.services.job.parsing.observations import (
    FIELD_ALIASES,
    FORM_CONTACT_FIELDS,
    FORM_INTERVIEW_FIELDS,
    FORM_STAGE_FIELDS,
    Observation,
    extract_observations,
    structure_text,
)
from app.services.job.parsing.values import archive_text, compact_text

_MAX_CANDIDATES = 260
_MAX_MODEL_OUTPUT = 300_000
_INTERVIEW = re.compile(r"(?:form_)?interview_([1-9][0-9]{0,2})(?:_([a-z_]+))?")
_INTERVIEW_ORDINALS = ("", "一", "二", "三", "四", "五", "六", "七", "八", "九", "十")
_INTERVIEW_NAMES = {"初试": 1, "复试": 2, "终试": 3}
_SALARY_CUE = r"薪资|薪酬|薪水|工资|[月年日时]薪|底薪|人民币|美元|港币|欧元|英镑|元\s*/|/\s*(?:月|年|日|天|小时)|salary|pay"
_SCHEDULE_CUE = r"班次|排班|作息|工作时间|上下班|上班|下班|工作日|双休|单休|轮休|夜班|早班|白班|晚班|倒班|schedule|shift"
_ONBOARDING_CUE = r"入职|到岗|报[到道]|入司|上岗|onboard"
_STAGE_CUES = {
    "probation": r"试用",
    "trial": r"试岗|试工|试班",
    "training": r"岗前|入职培训|岗训|培训(?:期|时长|周期|\s*[0-9一二三四五六七八九十两])|(?:参加|接受|安排).{0,8}培训",
}
_TITLE_CUE = (
    r"岗位|职位|招聘|招募|诚聘|招收|寻求|寻找|\b(?:hiring|looking for|vacancy)\b|"
    r"专员|工程师|设计师|分析师|经理|顾问|主管|负责人|助理|实习生|开发|运营|销售|司机|"
    r"技师|工人|[焊钳电普车铣]工|驾驶员|操作员|调度|文员|组长|班长|店长|主播|"
    r"服务员|会计|编辑|前台|保安|库管|采购|翻译|客服|"
    r"\b(?:engineer|designer|analyst|manager|assistant|developer|specialist|intern)\b"
)
_MONEY_FIELDS = {"salary", "salary_min", "salary_max"}
_COUNT_CUES = {
    "open_headcount": r"待招|缺口|还(?:差|缺|需|招)|尚(?:缺|需)|vacanc",
    "planned_headcount": r"计划|拟招|招聘|需求|要招|seeking|headcount",
}
_CLAUSE_BREAK = re.compile(r"[，。；;!?！？]|(?<!\d),|,(?!\d)")
_RELATED_ANCHORS = (
    {
        "salary",
        "salary_min",
        "salary_max",
        "salary_period",
        "salary_currency",
        "salary_notes",
        "compensation",
    },
    {"schedule_text", "start_time", "end_time", "break_text", "rest_text"},
    {"experience", "work_years_min", "work_years_max", "related_experience"},
    {"work_location", "work_city", "address_detail", "form_work_location"},
    {"responsibilities", "summary_text", "introduction", "work_context"},
    {"company_name", "customer_name", "industry_name"},
    {"onboarding_notes", "onboarding_timeline", "materials", "need_offer"},
    {
        "skill",
        "required_skill",
        "tool",
        "language",
        "certificate",
        "major",
        "other_requirements",
    },
    {"benefit_notes", "other_benefit_notes", "compensation"},
)
_TYPED_TEXT_CUES = {
    "title": _TITLE_CUE,
    "company_name": r"用(?:工|人)|招聘单位|雇主|公司|企业|employer|company",
    "industry_name": r"行业|领域|industry|sector",
    "contact_name": r"招聘(?:对接人|负责人|联系人)|联系人",
    "contact_department": r"部门",
    "contact_role": r"角色|职务",
    "contact_notes": r"联系人|联系说明|招聘对接",
    "work_context": r"工作环境|作业|交通不便|夜班|露天|井下|噪音|粉尘",
    **_COUNT_CUES,
    "headcount_change_note": r"缺口|名额调整|变更|补招|追加|新增",
    "position_coefficient": r"(?:岗位|职位)系数",
    "performance_coefficient": r"绩效系数",
    "salary": _SALARY_CUE,
    "salary_min": r"薪资(?:下限|最小值)|最低(?:薪资|工资)|起薪",
    "salary_max": r"薪资(?:上限|最大值)|最高(?:薪资|工资)",
    "salary_period": _SALARY_CUE,
    "schedule_text": _SCHEDULE_CUE,
    "start_time": _SCHEDULE_CUE,
    "end_time": _SCHEDULE_CUE,
    "break_text": r"工间|午休|休息|break",
    "rest_text": r"休假|休息|双休|单休|轮休|排休|调休|days? off",
    "education_level_min": r"学历|毕业|学位|专科|大专|本科|硕士|博士|高中|中专|degree|education",
    "experience": r"经验|从业|工作|任职|年限|experience",
    "work_years_min": r"经验|从业|工作|任职|年限|experience",
    "work_years_max": r"经验|从业|工作|任职|年限|experience",
    "public_display": r"C\s*端|候选人(?:展示|可见)|公开|发布",
    "display_customer_name": r"客户(?:公司)?名称|客户名",
    "accepts_self_study": r"自考",
    "accepts_interns": r"实习生",
    "accepts_fresh_graduates": r"应届|毕业生",
    "need_offer": r"offer",
    "materials": _ONBOARDING_CUE,
    "onboarding_notes": _ONBOARDING_CUE,
    "onboarding_timeline": _ONBOARDING_CUE,
    **_STAGE_CUES,
}
_SECTION_NAMES = {table: name for name, table in JOB_DETAIL_TABLES.items()} | {
    "job_work_schedule": "work_time",
    "job_employment_plan": "work_plan",
}


class JobMappingError(ValueError):
    def __init__(self) -> None:
        super().__init__("已保留岗位原文，模型映射结果未能通过校验，可重试解析。")


class _Candidate(BaseModel):
    """模型从岗位原文提取的单个字段候选。"""

    model_config = ConfigDict(strict=True, extra="forbid", hide_input_in_errors=True)

    field: str = Field(
        description="候选值对应的岗位字段名",
        min_length=1,
        max_length=70,
        pattern=r"^[a-z][a-z_\d]*$",
    )
    segment: int = Field(description="原文片段序号，从 1 开始", ge=1)
    quote: str = Field(description="对应原文的直接引文", min_length=1, max_length=1000)
    value: str = Field(description="原文中提取的字段值", min_length=1, max_length=1000)


class _Candidates(BaseModel):
    """模型返回的岗位字段候选与职责摘要。"""

    model_config = ConfigDict(strict=True, extra="forbid", hide_input_in_errors=True)

    candidates: list[dict] = Field(
        description="待逐条校验的原始候选列表", max_length=_MAX_CANDIDATES
    )
    duty_summary: str | None = Field(
        default=None, description="岗位职责摘要，原文没有依据时为空"
    )


@dataclass(frozen=True)
class _Segment:
    text: str
    observation: Observation


def _source_segments(
    document: JobDocument, known: Sequence[Observation], text: str
) -> list[_Segment]:
    if document.fields:
        return [_Segment(item.value, item) for item in known]
    by_line = {item.line: item for item in known if item.field and not item.inferred}
    return [
        _Segment(value, by_line.get(line, Observation("", "", value, line)))
        for line, value in enumerate(text.splitlines(), 1)
        if value.strip()
    ]


def _allowed(field: str) -> bool:
    if field in FIELD_ALIASES or field in FORM_STAGE_FIELDS.values():
        return True
    if field.startswith("form_client_contact_"):
        return (
            field.removeprefix("form_client_contact_") in FORM_CONTACT_FIELDS.values()
        )
    if match := _INTERVIEW.fullmatch(field):
        return (
            field.startswith("form_")
            and match[2] in FORM_INTERVIEW_FIELDS.values()
            or not field.startswith("form_")
            and match[2] is None
        )
    return False


def _same_interview_round(round_no: int, text: str) -> bool:
    labels = [str(round_no)]
    if round_no < len(_INTERVIEW_ORDINALS):
        labels.append(_INTERVIEW_ORDINALS[round_no])
    return bool(
        re.search(
            rf"(?<![0-9一二三四五六七八九十])(?:第)?(?:{'|'.join(labels)})\s*(?:轮|面)",
            text,
        )
        or any(
            label in text and number == round_no
            for label, number in _INTERVIEW_NAMES.items()
        )
    )


def _scope_matches(candidate: _Candidate, segment: _Segment) -> bool:
    field = candidate.field
    anchor = segment.observation
    if anchor.field == field:
        return (
            compact_text(anchor.value) == compact_text(candidate.value)
            or field not in _TYPED_TEXT_CUES
        )
    if (
        anchor.field
        and not anchor.inferred
        and not any(
            field in group and anchor.field in group for group in _RELATED_ANCHORS
        )
        and not _matching_record_group(field, anchor.field)
    ):
        return False
    cue = _TYPED_TEXT_CUES.get(field)
    if cue and not re.search(cue, candidate.quote, re.IGNORECASE):
        return False
    if field.startswith("form_client_contact_"):
        return bool(
            re.search(r"客户(?:侧|方)?(?:负责人|联系人|对接人)", candidate.quote)
        )
    if match := _INTERVIEW.fullmatch(field):
        if anchor_round := _INTERVIEW.fullmatch(anchor.field):
            return anchor_round[1] == match[1]
        return _same_interview_round(int(match[1]), candidate.quote)
    return True


def _matching_record_group(field: str, anchor: str) -> bool:
    if field.startswith("form_client_contact_") and anchor.startswith(
        "form_client_contact_"
    ):
        return True
    match = _INTERVIEW.fullmatch(field)
    known = _INTERVIEW.fullmatch(anchor)
    return match is not None and known is not None and match[1] == known[1]


def _intact_amount(field: str, value: str, before: str, after: str) -> bool:
    if field not in _MONEY_FIELDS:
        return True
    amount = re.search(r"\d", value)
    if amount is None:
        return True
    if re.search(
        r"(?:[$¥￥€£]|人民币|美元|港币|欧元|英镑|不低于|不高于|至少|至多|起薪|[月年日时]薪|每月|每年|每日|每小时)\s*$|"
        r"\d\s*(?:[kKwW千万]|元)?\s*[-~～—–至到]\s*$",
        before,
    ):
        return False
    if re.match(
        r"\s*(?:[kKwW](?![a-zA-Z])|[元千万]|人民币|美元|港币|欧元|英镑|[+＋]|"
        r"(?:及)?(?:以上|以下)|起(?:薪|步)?|/(?:月|年|日|天|小时)|"
        r"[-~～—–至到]\s*\d)",
        after,
    ):
        return False
    clause = _CLAUSE_BREAK.split(before + value[: amount.start()])[-1]
    stage = list(
        re.finditer(
            r"试用(?:期)?|试岗|试工|培训期间|正式(?:上岗|入职)?|转正(?:后)?", clause
        )
    )
    return not stage or stage[-1][0].startswith(("正式", "转正"))


def _numeric_context(
    field: str, value: str, before: str, after: str, anchored: bool
) -> bool:
    if field in _COUNT_CUES:
        if re.search(r"(?:[-−+＋]|至少|至多|不少于|不超过)\s*$", before) or re.match(
            r"\s*(?:[~～—–至到-]\s*[0-9一二三四五六七八九十两]|多人|左右|以上|以下)",
            after,
        ):
            return False
        if not anchored:
            clause = _CLAUSE_BREAK.split(before)[-1]
            labels = [
                (match.end(), name)
                for name, cue in _COUNT_CUES.items()
                for match in re.finditer(cue, clause, re.IGNORECASE)
            ]
            return bool(labels and max(labels)[1] == field)
    if field in _MONEY_FIELDS and not anchored:
        clause = _CLAUSE_BREAK.split(before)[-1] + value + _CLAUSE_BREAK.split(after)[0]
        return bool(re.search(_TYPED_TEXT_CUES[field], clause, re.IGNORECASE))
    return True


def _ground(candidate: _Candidate, segments: Sequence[_Segment]) -> Observation | None:
    if not _allowed(candidate.field) or candidate.segment > len(segments):
        return None
    segment = segments[candidate.segment - 1]
    quote = candidate.quote.strip()
    value = candidate.value.strip()
    if (
        not quote
        or not value
        or segment.text.count(quote) != 1
        or value not in quote
        or not _scope_matches(candidate, segment)
    ):
        return None
    # Evidence needs the whole value and its qualifiers. A selected suffix of
    # a number or of a negated value cannot serve as evidence for the shorter value.
    start = segment.text.index(quote) + quote.index(value)
    end = start + len(value)
    before, after = segment.text[:start], segment.text[end:]
    if (
        value[0].isdigit()
        and before
        and (before[-1].isdigit() or re.search(r"\d\.$", before))
        or value[-1].isdigit()
        and after
        and (after[0].isdigit() or re.match(r"\.\d", after))
        or candidate.field in _TYPED_TEXT_CUES
        and before.endswith(("不", "未", "非"))
        or not _intact_amount(candidate.field, value, before, after)
        or not _numeric_context(
            candidate.field,
            value,
            before,
            after,
            segment.observation.field == candidate.field,
        )
    ):
        return None
    if candidate.field == "title" and compact_text(value) in {
        "招聘",
        "招聘信息",
        "职位信息",
        "岗位信息",
        "职位描述",
        "岗位描述",
        "岗位职责",
        "任职要求",
    }:
        return None
    return Observation(
        field=candidate.field,
        label=(
            segment.observation.label
            if segment.observation.field == candidate.field
            else ""
        ),
        value=value,
        line=segment.observation.line,
        evidence_quote=quote,
    )


@dataclass
class _ValidatedCandidates:
    accepted: list[Observation]
    rejected: int
    duty_summary: str | None = None


def _validate_candidates(
    output: str, segments: Sequence[_Segment]
) -> _ValidatedCandidates:
    if len(output) > _MAX_MODEL_OUTPUT:
        raise JobMappingError()
    result = _Candidates.model_validate_json(output)
    accepted = []
    rejected = 0
    seen: set[tuple[str, int, str]] = set()
    for item in result.candidates:
        try:
            candidate = _Candidate.model_validate(item)
        except ValidationError:
            rejected += 1
            continue
        if not (observation := _ground(candidate, segments)):
            rejected += 1
            continue
        key = (observation.field, observation.line, observation.value)
        if key not in seen:
            accepted.append(observation)
            seen.add(key)
    return _ValidatedCandidates(accepted, rejected, result.duty_summary)


def _normalized(
    document: JobDocument,
    known: Sequence[Observation],
    candidates: _ValidatedCandidates,
) -> ParsedJob:
    anchored = {item.field for item in known if item.field and not item.inferred}
    modeled = [item for item in candidates.accepted if item.field not in anchored]
    modeled_fields = {item.field for item in modeled}
    result = parse_job_document(
        document,
        observations=[
            *(
                item
                for item in known
                if not item.inferred or item.field not in modeled_fields
            ),
            *modeled,
        ],
    )
    summary = candidates.duty_summary
    summary_lines = summary.strip().splitlines() if summary else []
    if (
        summary_lines
        and 0 < len(summary.strip()) <= 100
        and archive_text(summary) == summary.strip()
        and (
            len(summary_lines) == 1
            or len(summary_lines) <= 5
            and all(
                re.match(rf"^{index}[.、)）]\s*\S", line)
                for index, line in enumerate(summary_lines, 1)
            )
        )
        and result.snapshot["parsed_json"]["evidence"].get("summary_text")
    ):
        result.profile["summary_text"] = summary.strip()
        result.snapshot["parsed_json"]["profile"]["summary_text"] = summary.strip()
        result.snapshot["parsed_json"]["dutySummaryOrigin"] = "llm"
    JobProfileFields.model_validate(result.profile)
    JobProfileInputSections.model_validate(
        {_SECTION_NAMES[key]: rows for key, rows in result.details.items()}
    )
    if candidates.rejected:
        result.snapshot["quality_findings"].append(
            {
                "code": "MAPPING_EVIDENCE_REJECTED",
                "field": "",
                "message": f"已剔除 {candidates.rejected} 条格式无效或缺少原文证据的模型候选。",
            }
        )
    result.snapshot["parsed_json"]["mapping"] = {
        "strategy": "llm_evidence",
        "groundedCandidates": len(candidates.accepted),
        "rejectedCandidates": candidates.rejected,
    }
    return result


def map_job_document(
    document: JobDocument, generate: Callable[[str, str], tuple[str, bool]]
) -> ParsedJob:
    """Map source observations then run the same typed validation as job editing."""
    text = structure_text(document)
    known = extract_observations(document, text)
    segments = _source_segments(document, known, text)
    payload = json.dumps(
        {
            "segments": [
                {"id": index, "label": segment.observation.label, "text": segment.text}
                for index, segment in enumerate(segments, 1)
            ]
        },
        ensure_ascii=False,
    )
    prompt = read_prompt("struct_mapping")
    best = None
    best_rank = (-1, -1, 0)
    for instruction in (
        prompt,
        f"{prompt}\n\n{read_prompt('struct_mapping_additional')}",
    ):
        output, truncated = generate(instruction, payload)
        if truncated:
            continue
        try:
            candidates = _validate_candidates(output, segments)
            result = _normalized(document, known, candidates)
        except (ValidationError, JobMappingError, RecursionError):
            continue
        complete = result.snapshot["quality_status"] != JobQualityStatus.BLOCKED
        if complete and not candidates.rejected:
            return result
        rank = (int(complete), len(candidates.accepted), -candidates.rejected)
        if rank > best_rank:
            best, best_rank = result, rank
    if best is not None:
        return best
    # A complete native spreadsheet already has field and row boundaries.
    # Never reuse partial model output or infer a title from the first line.
    if (
        document.fields
        and document.locator.get("format") in {"xlsx", "csv"}
        and document.locator.get("extraction_method", "native") == "native"
        and document.extraction_complete
        and not document.warnings
        and {"title", "responsibilities"}
        <= {item.field for item in known if not item.inferred}
    ):
        try:
            result = _normalized(document, known, _ValidatedCandidates([], 0))
        except (ValidationError, RecursionError):
            raise JobMappingError() from None
        parsed = result.snapshot["parsed_json"]
        if (
            result.snapshot["quality_status"] == JobQualityStatus.PASSED
            and result.profile.get("responsibilities")
            and all(
                parsed["evidence"].get(key) for key in ("title", "responsibilities")
            )
            and not any(
                finding["code"] in {"CONFLICTING_VALUES", "STRUCTURE_TEXT_LIMIT"}
                for finding in result.snapshot["quality_findings"]
            )
        ):
            parsed["mapping"] = {
                "strategy": "spreadsheet_fields",
                "fallbackReason": "STRUCTURE_INVALID",
            }
            result.snapshot["quality_findings"].append(
                {
                    "code": "SPREADSHEET_FIELDS_USED",
                    "field": "",
                    "message": "两次模型映射均未通过校验，已按原表字段及行列证据解析。",
                }
            )
            return result
    raise JobMappingError()
