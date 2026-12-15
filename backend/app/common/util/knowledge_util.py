"""词库 JSON 数组和业务来源的匹配方式，供写入与回显共用。"""

import json

from app.common.util.resume_text_util import resume_lookup_key


def catalog_array(value) -> list:
    if isinstance(value, str):
        value = json.loads(value)
    return value or []


def match_method(item, label, aliases) -> str | None:
    if item.get("mapping_method"):
        return item["mapping_method"]
    if item.get("review_id"):
        return "manual"
    if item.get("auto_revision"):
        return "auto"
    if item["status"] != "mapped":
        return None
    if label and resume_lookup_key(item["original"]) == resume_lookup_key(label):
        return "name"
    if any(
        resume_lookup_key(item["original"]) == resume_lookup_key(x)
        for x in aliases
        if isinstance(x, str)
    ):
        return "alias"
    return "direct"
