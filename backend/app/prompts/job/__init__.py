"""Prompts for job transcription, structured mapping and portrait generation."""

from functools import cache
from importlib.resources import files
from typing import Literal

JobPrompt = Literal[
    "parse_visual",
    "parse_file",
    "struct_mapping",
    "struct_mapping_additional",
    "job_portrait",
]


@cache
def read_prompt(name: JobPrompt) -> str:
    filename = "job_portrait.md" if name == "job_portrait" else f"{name}_prompt.md"
    return files(__package__).joinpath(filename).read_text(encoding="utf-8").strip()
