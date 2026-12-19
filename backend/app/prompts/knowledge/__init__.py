"""Compose only the knowledge review instructions relevant to this request."""

from functools import cache
from importlib.resources import files
from typing import Literal

ReviewStage = Literal["judge", "verify"]
_STAGES = {"judge": "批量初审", "verify": "独立复核"}
_SCOPES = {"岗位消歧", "实体身份", "概念范围"}


@cache
def read_prompt(name: Literal["review", "search", "catalog"]) -> str:
    return files(__package__).joinpath(f"{name}.md").read_text(encoding="utf-8").strip()


@cache
def review_prompt(stage: ReviewStage, catalog: str | None) -> str:
    """Keep common rules and one section for each of the two decisions."""
    if catalog == "position":
        scope = "岗位消歧"
    elif catalog in {"company", "school", "region", "certificate"}:
        scope = "实体身份"
    else:
        scope = "概念范围"
    intro, *parts = read_prompt("review").split("\n## ")
    sections = {part.partition("\n")[0]: part for part in parts}
    choices = set(_STAGES.values()) | _SCOPES
    if len(sections) != len(parts) or not choices.issubset(sections):
        raise ValueError("知识库审核模板缺少分区或标题重复")
    excluded = choices - {_STAGES[stage], scope}
    if catalog != "skill":
        excluded.add("技能类别")
    if scope == "概念范围" and catalog:
        sections[scope] = (
            "\n".join(
                line
                for line in sections[scope].splitlines()
                if not line.startswith("- ") or line.startswith(f"- {catalog} ")
            )
            + "\n"
        )
    return "\n## ".join([intro, *(v for k, v in sections.items() if k not in excluded)])
