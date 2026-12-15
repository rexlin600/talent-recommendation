"""Exact school identity only. No inference from level, funding, name or missing notes."""

import csv
from functools import cache
from hashlib import sha256
from pathlib import Path

SOURCE = "教育部《全国普通高等学校名单》2026-06-17"


@cache
def _directory():
    with Path(__file__).with_name("school_202606.csv").open(encoding="utf-8") as stream:
        return {
            (code, digest): (kind, authority)
            for code, digest, kind, authority in csv.reader(stream)
        }


def school_ownership(code, name):
    if not code or not name:
        return {}
    key = str(code), sha256(name.strip().encode()).hexdigest()[:32]
    match = _directory().get(key)
    if not match:
        return {}
    return {
        "ownership": match[0],
        "ownership_source": f"{SOURCE} · {code} · 主管部门 {match[1]}",
    }
