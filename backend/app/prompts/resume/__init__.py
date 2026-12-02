"""Maintainable prompts for resume transcription and structured extraction."""

from functools import lru_cache
from importlib.resources import files
from typing import Literal

ResumePrompt = Literal[
    "transcription", "document_request", "profile_extraction", "profile_repair"
]


@lru_cache
def read_prompt(name: ResumePrompt) -> str:
    return (
        files(__package__)
        .joinpath(f"resume_{name}_prompt.md")
        .read_text(encoding="utf-8")
        .strip()
    )
