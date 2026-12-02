"""Collect explicit descriptions of a project's business domain for catalog lookup."""

import re
from collections import defaultdict

_SENTENCE = re.compile(r"[。；;！？!?\n]")
_EXCLUDED = re.compile(
    r"并非|不是|并不|未曾|不涉及|未涉及|非本项目|未来|计划|打算|希望|"
    r"尚未|从未|(?:未|没有)(?:曾|实际)?(?:参与|参加|从事|开展|面向|服务|进入|涉及)|"
    r"拟(?:建|开发|上线)|意向|岗位要求|"
    r"不(?:属于|面向|服务于)|竞品|对标|类似|例如|举例|假设|如果|参考"
)
_EXPLICIT = re.compile(
    r"(?:所属行业|业务领域|行业类别|项目领域)\s*[：:]\s*([^：:，。；]{2,32})"
    r"|(?:面向|服务于|专注于?|聚焦|属于|深耕)([\u3400-\u9fffA-Za-z]{2,18}?)(?:行业|领域|客户|群体)"
)
_PRODUCT = re.compile(
    r"(?:一款|一套|一家|一个|作为|致力于|主营|专营|属于)([\u3400-\u9fffA-Za-z]{2,48})"
)
_SUFFIX = re.compile(
    r"(?:系列产品|品牌产品|产品类目|行业项目|业务项目|类产品|业务系统|项目|行业|领域|系列|产品|群体)$"
)
_PROJECT_ACTION = re.compile(r"(?:建设|开发|升级|实施|改造|上线)$")


def _phrases(value):
    """Keep complete named phrases; a brand substring alone cannot establish a sector."""
    value = value.strip()
    if not value:
        return []
    phrases = [value]
    reduced = _PROJECT_ACTION.sub("", value)
    if reduced != value:
        phrases.append(reduced)
    for candidate in tuple(phrases):
        stripped = _SUFFIX.sub("", candidate).removesuffix("的")
        if stripped:
            phrases.append(stripped)
    return list(dict.fromkeys(p for p in phrases if 2 <= len(p) <= 32))


def project_contexts(row):
    """Return source clauses and their candidate names, before validating a KB match."""
    name = (row.get("project_name") or "").strip()
    if _EXCLUDED.search(name):
        return
    if name:
        yield name, _phrases(name)
    sentences = [
        s
        for s in _SENTENCE.split(row.get("project_content") or "")
        if not _EXCLUDED.search(s)
    ]
    for original in (
        clause for sentence in sentences for clause in re.split(r"[,，]", sentence)
    ):
        clause = original.strip()
        if not clause:
            continue
        names = []
        for match in _EXPLICIT.finditer(clause):
            names.extend(_phrases(match[1] or match[2]))
        for match in _PRODUCT.finditer(clause):
            text = match[1]
            names.extend(_phrases(text))
            # “作为…的网络游戏” names the product itself after the possessive.
            if "的" in text:
                left, right = text.rsplit("的", 1)
                if right:
                    names.extend(_phrases(right))
                if right in {"品牌产品", "系列产品", "产品", "平台", "专营店"}:
                    names.extend(_phrases(left))
        if names:
            yield clause, list(dict.fromkeys(names))


def resolve_catalog_terms(phrases, entries):
    """Prefer an exact standard name; emit an alias only when it is unambiguous."""
    names, aliases = defaultdict(set), defaultdict(set)
    for entry in entries:
        code = entry["concept_code"]
        names[entry["concept_name"]].add(code)
        for alias in entry["aliases"] or ():
            if isinstance(alias, str):
                aliases[alias].add(code)
                if alias.endswith("行业") and len(alias) > 3:
                    aliases[alias[:-2]].add(code)
    resolved = {}
    for phrase in sorted(phrases):
        matches = names.get(phrase) or aliases.get(phrase)
        if matches and len(matches) == 1:
            resolved[phrase] = next(iter(matches))
    return resolved
