"""Prompts for job transcription and structured mapping."""

from functools import cache
from importlib.resources import files
from typing import Literal

JobPrompt = Literal[
    "parse_visual", "parse_file", "struct_mapping", "struct_mapping_additional"
]


@cache
def read_prompt(name: JobPrompt) -> str:
    return (
        files(__package__)
        .joinpath(f"{name}_prompt.md")
        .read_text(encoding="utf-8")
        .strip()
    )
