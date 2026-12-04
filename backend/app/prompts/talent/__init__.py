"""Versioned prompts for conditional, evidence-based portrait assistance."""

from functools import lru_cache
from importlib.resources import files

_FILES = {
    "experience": "portrait_semantics_prompt.md",
    "conflicts": "portrait_conflicts_prompt.md",
}


@lru_cache
def read_prompt(task: str) -> str:
    return files(__package__).joinpath(_FILES[task]).read_text(encoding="utf-8").strip()
