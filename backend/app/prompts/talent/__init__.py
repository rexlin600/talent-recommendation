"""Versioned prompts for conditional, evidence-based portrait assistance."""

from functools import lru_cache
from importlib.resources import files

_FILES = {
    "experience": "portrait_semantics_prompt.md",
    "conflicts": "portrait_conflicts_prompt.md",
    "labels": "portrait_labels_prompt.md",
}


@lru_cache
def read_prompt(task: str) -> str:
    return files(__package__).joinpath(_FILES[task]).read_text(encoding="utf-8").strip()


@lru_cache
def label_prompt(task: str) -> str:
    """Keep the shared evidence contract but only send one taxonomy and example."""
    sections = read_prompt("labels").split("\n## ")
    header, intro, *specialists, output = sections
    rules = {section.partition("\n")[0]: section for section in specialists}
    if len(specialists) != 2 or set(rules) != {"business", "skills"}:
        raise ValueError("画像专项模板的任务分区不完整")
    return "\n## ".join((header, intro, rules[task], output))
