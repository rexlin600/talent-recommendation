"""Prompts for résumé transcription and structured mapping."""

from functools import lru_cache
from importlib.resources import files
from typing import Literal

ResumePrompt = Literal[
    "parse_visual",
    "parse_file",
    "struct_mapping",
    "struct_mapping_additional",
]


@lru_cache
def read_prompt(name: ResumePrompt) -> str:
    return (
        files(__package__)
        .joinpath(f"{name}_prompt.md")
        .read_text(encoding="utf-8")
        .strip()
    )


def mapping_system_instruction(instruction: str, *, repair: bool) -> str:
    if repair:
        return f"{instruction}\n\n{read_prompt('struct_mapping_additional')}"
    return instruction
