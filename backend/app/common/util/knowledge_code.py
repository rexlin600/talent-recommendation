"""12 位知识库编码。学校、地区和企业沿用已有业务编码。"""

import re
from base64 import b32encode
from hashlib import sha256
from secrets import token_bytes

PREFIXES = {
    "position": "ZW",
    "industry": "HY",
    "function": "FN",
    "skill": "SK",
    "language": "LA",
    "major": "MA",
    "certificate": "CE",
}


def code_pattern(catalog: str) -> str:
    return "^" + PREFIXES[catalog] + "[A-Z0-9]{10}$"


def valid_code(catalog: str, code: str) -> bool:
    return re.fullmatch(code_pattern(catalog), code) is not None


def concept_code(catalog: str, key: str | None = None) -> str:
    """显式键用于可重放的导入和技能抽取，人工新建使用随机键。"""
    digest = token_bytes(7) if key is None else sha256(key.encode()).digest()
    return PREFIXES[catalog] + b32encode(digest)[:10].decode("ascii")
