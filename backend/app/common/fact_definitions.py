"""Versioned fact definitions. Customers supply values, never field names or DSL."""

import json
import re
from dataclasses import dataclass
from hashlib import sha256
from pathlib import Path


@dataclass(frozen=True)
class FactDefinition:
    code: str
    part: str
    title: str
    operator: str
    sections: tuple[str, ...]
    unit: str | None = None
    semantic: bool = False
    version: int = 1


def _load():
    data = json.loads(
        Path(__file__).with_name("fact_definitions.json").read_text(encoding="utf-8")
    )
    defs = {}
    for row in data:
        d = FactDefinition(**(row | {"sections": tuple(row["sections"])}))
        key = d.code, d.part
        if (
            key in defs
            or not re.fullmatch(r"[A-Z][A-Z0-9_.]{1,47}", d.code)
            or not re.fullmatch("[a-z][a-z0-9_]{0,47}", d.part)
            or d.version < 1
            or not d.title
            or not d.sections
            or set(d.sections)
            - {
                "work",
                "project",
                "education",
                "intent",
                "credential",
                "skill",
                "summary",
            }
            or d.operator not in {"evidence", "in", "range", "on_or_after"}
            or bool(d.unit) != (d.operator == "range")
            or d.semantic
            and set(d.sections) - {"work", "project"}
        ):
            raise ValueError(f"无效或重复的事实定义 {key}")
        defs[key] = d
    return defs, sha256(json.dumps(data, sort_keys=True).encode()).hexdigest()


DEFINITIONS, DEFINITIONS_DIGEST = _load()


def definition(code, part):
    return DEFINITIONS.get((code, part))
