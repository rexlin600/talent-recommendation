"""Salvage independent extracted facts. Manual input always uses the strict schema."""

from dataclasses import dataclass
from functools import lru_cache
from typing import Any, get_args

from pydantic import ValidationError

from app.schemas.common.model import ApiModel
from app.schemas.resume.profile import FieldConflict, ResumeProfile
from app.schemas.resume.response import EvidenceItem

_SECTIONS = {
    "basic": "基本信息",
    "contacts": "联系方式",
    "education": "教育经历",
    "intents": "求职意向",
    "work": "工作经历",
    "projects": "项目经历",
    "certificates": "证书",
    "awards": "奖项",
    "languages": "语言能力",
    "skills": "技能",
    "evaluation": "自我评价",
    "links": "个人作品",
}
_FIELD_LABELS = {
    "name": "姓名",
    "birthYear": "出生日期",
    "birthMonth": "出生日期",
    "birthDay": "出生日期",
    "workStartYear": "首次工作时间",
    "workStartMonth": "首次工作时间",
    "startDate": "起止时间",
    "startPrecision": "起止时间",
    "endDate": "起止时间",
    "endPrecision": "起止时间",
    "isOngoing": "起止时间",
    "salaryMin": "薪资范围",
    "salaryMax": "薪资范围",
    "workIndex": "关联工作经历",
    "proficiencyCode": "熟练度",
    "url": "网址",
}


def _notice(section: str, field: str) -> str:
    label = _SECTIONS[section]
    if detail := _FIELD_LABELS.get(field):
        label += f"（{detail}）"
    return f"已跳过格式异常或相互冲突的字段，请核对{label}。"


@lru_cache(maxsize=1)
def optional_field_notices() -> frozenset[str]:
    """Only exact parser notices for non-identity facts can pass identity checks."""
    return frozenset(
        _notice(section, field.alias)
        for section, (model, _) in _sections().items()
        if section != "contacts"
        for field in model.model_fields.values()
        if section != "basic"
        or field.alias
        in {"birthDay", "birthMonth", "birthYear", "workStartMonth", "workStartYear"}
    )


@dataclass
class ExtractedProfile:
    profile: ResumeProfile
    # Input paths are generated exclusively from schema aliases and array offsets.
    issues: tuple[str, ...] = ()
    paths: dict[str, str] | None = None

    def path(self, original: str) -> str | None:
        return original if self.paths is None else self.paths.get(original)

    def retain(self, evidence: list[EvidenceItem]) -> None:
        if self.paths is not None:
            evidence[:] = [
                item.model_copy(update={"field": path})
                for item in evidence
                if (path := self.path(item.field)) is not None
            ]

    def warn(self, warnings: list[str]) -> None:
        for issue in self.issues:
            path = issue.partition(":")[0].split(".")
            notice = _notice(path[0], path[-1])
            if notice not in warnings:
                warnings.append(notice)


@lru_cache(maxsize=1)
def _sections() -> dict[str, tuple[type[ApiModel], int | None]]:
    schema = ResumeProfile.model_json_schema()["properties"]
    sections = {}
    for key, field in ResumeProfile.model_fields.items():
        args = get_args(field.annotation)
        model = args[0] if args else field.annotation
        sections[key] = (model, schema[key].get("maxItems"))
    return sections


def _validate_row(
    model: type[ApiModel], raw: Any, prefix: str, issues: dict[str, str]
) -> dict | None:
    if not isinstance(raw, dict):
        issues[prefix] = "model_type"
        return None
    fields = raw.copy()
    aliases = {field.alias for field in model.model_fields.values()}
    # Each iteration removes at least one field. A missing required field or
    # an unknown row constraint invalidates this row only.
    while fields:
        try:
            row = model.model_validate(fields)
        except ValidationError as exc:
            remove = set()
            for error in exc.errors(include_input=False, include_url=False):
                loc = error["loc"]
                conflict = error.get("ctx", {}).get("error")
                if isinstance(conflict, FieldConflict):
                    keys = conflict.fields
                elif loc and loc[0] in aliases:
                    keys = (loc[0],)
                else:
                    issues.setdefault(prefix, error["type"])
                    return None
                for key in keys:
                    issues.setdefault(f"{prefix}.{key}", error["type"])
                    if key in fields:
                        remove.add(key)
            if not remove:
                return None
            for key in remove:
                del fields[key]
        else:
            return row.model_dump(by_alias=True, exclude_unset=True, exclude_none=True)
    if any(field.is_required() for field in model.model_fields.values()):
        issues.setdefault(prefix, "missing")
    return None


def validate_extracted_profile(data: dict) -> ExtractedProfile:
    """Keep the fast path strict. On error rebuild and revalidate a bounded profile."""
    try:
        return ExtractedProfile(ResumeProfile.model_validate(data))
    except ValidationError:
        pass

    issues: dict[str, str] = {}
    cleaned = {}
    paths = {}
    work_indexes = {}
    for section, (model, limit) in _sections().items():
        if section not in data:
            continue
        source = data[section]
        if limit is None:
            row = _validate_row(model, source, section, issues)
            if row:
                cleaned[section] = row
                for key in row:
                    paths[f"{section}.{key}"] = f"{section}.{key}"
            continue
        if not isinstance(source, list):
            issues[section] = "list_type"
            continue
        if len(source) > limit:
            issues[section] = "too_long"
        rows = cleaned[section] = []
        for index, item in enumerate(source[:limit]):
            prefix = f"{section}.{index}"
            row = _validate_row(model, item, prefix, issues)
            if not row:
                continue
            if section == "work":
                work_indexes[index] = len(rows)
            if section == "projects" and "workIndex" in row:
                target = row.pop("workIndex")
                if target in work_indexes:
                    row["workIndex"] = work_indexes[target]
                else:
                    issues[f"{prefix}.workIndex"] = "missing_work"
                    if not row:
                        continue
            for key in row:
                paths[f"{prefix}.{key}"] = f"{section}.{len(rows)}.{key}"
            rows.append(row)

    intents = cleaned.get("intents", [])
    if sum(bool(row.get("isPrimary")) for row in intents) > 1:
        for original, path in list(paths.items()):
            if path.endswith(".isPrimary"):
                intents[int(path.split(".")[1])].pop("isPrimary")
                issues[original] = "multiple_primary"
                del paths[original]
    profile = ResumeProfile.model_validate(cleaned)
    return ExtractedProfile(
        profile, tuple(f"{k}:{v}" for k, v in issues.items()), paths
    )
