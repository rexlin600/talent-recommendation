"""Collect field evidence and build the archive snapshot for a single job."""

from collections import defaultdict
from collections.abc import Sequence
from dataclasses import dataclass, field, replace

from app.common.constants.job_constants import MAX_JOB_TEXT
from app.common.enums.job_enums import JobQualityStatus
from app.services.job.document import JobDocument

from .observations import (
    MULTILINE_FIELDS,
    Observation,
    extract_observations,
    structure_text,
)
from .values import archive_text, compact_text, snapshot_value


@dataclass(frozen=True)
class ParsedJob:
    profile: dict
    details: dict[str, list[dict]]
    snapshot: dict
    recruiting: dict = field(default_factory=dict)


class ParseState:
    """Keep SQL values and review evidence together while each section is parsed."""

    def __init__(
        self, document: JobDocument, observations: Sequence[Observation] | None
    ) -> None:
        self.document = document
        self.structure_text = structure_text(document)
        self.observations = (
            extract_observations(document, self.structure_text)
            if observations is None
            else observations
        )
        self.profile: dict = {}
        self.details: dict[str, list[dict]] = {}
        self.recruiting: dict = {}
        self.confidence: dict[str, float] = {}
        self.evidence: dict[str, list[dict]] = {}
        self.findings = [
            {"code": "EXTRACTION_WARNING", "field": "", "message": warning}
            for warning in document.warnings
        ]
        if len(document.raw_text) > MAX_JOB_TEXT:
            self.finding(
                "STRUCTURE_TEXT_LIMIT",
                "",
                "本次只解析前 120,000 个字符内的完整行，全部提取原文已保存在来源中。",
            )
        self.by_field: defaultdict[str, list[Observation]] = defaultdict(list)
        for item in self.observations:
            self.by_field[item.field].append(item)

    def finding(self, code: str, field_name: str, message: str) -> None:
        self.findings.append({"code": code, "field": field_name, "message": message})

    def quote(self, item: Observation) -> dict:
        return {
            "quote": (item.evidence_quote or item.value)[:1000],
            "value": item.value[:1000],
            "label": item.label,
            "locator": self.document.evidence_location(item.line),
        }

    def collect(self, field_name: str) -> Observation | None:
        """Preserve source quotes even when conflicting values prevent a selection."""
        candidates = self.by_field[field_name]
        if not candidates:
            return None
        self.evidence[field_name] = [self.quote(item) for item in candidates[:10]]
        comparable = {compact_text(item.value) for item in candidates}
        if len(comparable) > 1 and field_name in MULTILINE_FIELDS | {"work_location"}:
            return replace(
                candidates[0],
                value="\n".join(dict.fromkeys(item.value for item in candidates)),
            )
        if len(comparable) > 1:
            self.finding("CONFLICTING_VALUES", field_name, "原文包含不同值，请核对。")
            return None
        return candidates[0]

    def review(
        self, field_name: str, message: str = "未能确定标准值，请核对原文。"
    ) -> None:
        self.finding("AMBIGUOUS_VALUE", field_name, message)

    def record_profile(self, field_name: str, value, item: Observation) -> None:
        self.profile[field_name] = value
        self.confidence[field_name] = 0.65 if item.inferred else 1.0

    def set_text(
        self,
        field_name: str,
        item: Observation | None,
        limit: int | None = None,
        target: dict | None = None,
    ) -> None:
        if item is None or not (value := archive_text(item.value, limit)):
            return
        if target is None:
            self.record_profile(field_name, value, item)
        else:
            target[field_name] = value
        if len(item.value) > (limit or 16000):
            self.review(field_name, "字段超过可保存长度，已保留截取值与原文。")

    def result(self) -> ParsedJob:
        if not self.profile.get("title"):
            self.finding("TITLE_REQUIRED", "title", "未找到唯一、明确的岗位名称。")
            quality = JobQualityStatus.BLOCKED
        else:
            quality = JobQualityStatus.PASSED
        parsed = {
            "profile": snapshot_value(self.profile),
            "details": snapshot_value(self.details),
            "recruiting": self.recruiting,
            "evidence": self.evidence,
            "unknownFields": [self.quote(item) for item in self.by_field[""][:100]],
            "locator": dict(self.document.locator),
        }
        return ParsedJob(
            self.profile,
            self.details,
            {
                "raw_text": self.structure_text,
                "parsed_json": parsed,
                "field_confidence": self.confidence,
                "quality_status": int(quality),
                "quality_findings": self.findings,
            },
            self.recruiting,
        )
