"""Conservative lexical clues for looking up experience terms in enabled catalogs."""

import re
from collections import defaultdict
from dataclasses import dataclass

from app.common.util.knowledge_util import catalog_array
from app.common.util.project_industry_context import employer_nature_label
from app.common.util.resume_text_util import resume_lookup_key

_CLAUSES = re.compile(r"[。！？；;，,\n]+")
_TITLE_PARTS = re.compile(r"[()\[\]/／、|]+")
_TITLE_QUALIFIERS = re.compile(r"(?<=\()[^()]+(?=\))|(?<=\[)[^\[\]]+(?=\])")
_POSITION_QUALIFIER = re.compile(r"^(?:高级|资深|初级|见习)|(?:岗位|一职|工作)$")
_CONTEXT_ONLY = re.compile(
    r"未曾|没有|并非|不涉及|未涉及|计划|打算|未来|希望|岗位要求|职位要求|"
    r"任职要求|任职资格|招聘要求|候选人|例如|竞品|对标|假设|参照|培训对象|不负责"
)
_REQUIREMENTS = re.compile(r"(?:岗位要求|职位要求|任职要求|任职资格|招聘要求)\s*[:：]")
_NEGATED = re.compile(
    r"^(?:本人|我)?(?:并不|尚?未|不)(?:在|担任|任职|从事|负责|参与|承担|开展|面向|服务|开发|建设)"
)
_OWN_ROLE = re.compile(
    r"^(?:本人|我)?(?:曾任|现任|担任|任职为|任命为|出任|任|兼任)\s*(.+)$"
)
_OWN_TASK = re.compile(
    r"^(?:本人|我)?(?:主要|独立|直接)?(?:负责|承担|从事|开展)\s*(.+)$"
)
_LIST_ITEM = re.compile(r"^\s*(?:\d{1,2}[.、)]\s*|[-•●]\s*)")
_INDUSTRY_LEFT = re.compile(
    r"(?:在|负责|参与|承担|开展|从事|专注于|服务于|支持|服务|面向|涉及|适用|针对|"
    r"开发|使用|研发|建设|搭建|主营|属于|提供|运营|为|给|对接|行业[:：]|领域[:：]|业务[:：]|"
    r"\(|\[|/|：|:)\s*$"
)
_INDUSTRY_RIGHT = re.compile(
    r"^(?:的|行业|产业|领域|项目|客户|平台|系统|产品|业务|事业部|工艺|研发|"
    r"设计|销售|售后|开发|生产|解决方案|产线|设备|测试|专员|工程师|技术支持|"
    r"经理|顾问|助理|服务|运营|接待|[a-z]{2,}\s*(?:系统|项目|产品|研发|开发)|"
    r"\)|\]|/|：|:)"
)
_GENERIC_INDUSTRY = frozenset(
    {
        "研发",
        "技术",
        "营销",
        "服务",
        "软件",
        "培训",
        "人力资源",
        "种植",
        "加工",
        "制造",
        "检测",
        "设计",
    }
)
_INDUSTRY_CLIENT = re.compile(r"^(?:行业|领域|产业)?(?:客户|客群|企业客户)")
_FIELDS = {
    "responsibilities": "responsibility",
    "work_content": "activity",
    "project_content": "activity",
    "work_achievements": "achievement",
    "project_achievements": "achievement",
}


@dataclass(frozen=True)
class ExperienceClue:
    basis: str
    snippet: str
    term: str
    match: str
    relationship: str | None = None


def function_redirect(rules):
    refs = {
        str(rule["ref"]) for rule in catalog_array(rules)
        if isinstance(rule, dict) and rule.get("canonical") is True
        and rule.get("catalog") == "function" and rule.get("relation") == "EQUIVALENT"
        and rule.get("enabled", True) and rule.get("ref")
    }
    return next(iter(refs)) if len(refs) == 1 else None


def canonical_catalog_entry(code, entries):
    """Follow verified redirects without conflating an ancestor and a canonical concept."""
    seen = set()
    while code and (current := str(code)) not in seen:
        entry = entries.get(current)
        if not entry:
            return None
        code = entry.get("canonical_ref") or entry.get("standard_code")
        if not code or str(code) == current:
            return entry
        seen.add(current)
    return None


def catalog_term_index(entries):
    """For each normalized term keep all canonical names or, when absent, all aliases."""
    names, aliases = defaultdict(set), defaultdict(set)
    for entry in entries:
        code = entry["concept_code"]
        names[resume_lookup_key(entry["concept_name"])].add(code)
        aliases_list = entry["aliases"] if isinstance(entry["aliases"], list) else []
        for alias in aliases_list:
            if isinstance(alias, str) and (key := resume_lookup_key(alias)):
                aliases[key].add(code)
    return {
        term: tuple(sorted(codes)) for term, codes in (aliases | names).items() if term
    }


def _narratives(row):
    for field, basis in _FIELDS.items():
        text = _REQUIREMENTS.split(row.get(field) or "", maxsplit=1)[0]
        for source in _CLAUSES.split(text):
            snippet = source.strip()
            key = _LIST_ITEM.sub("", resume_lookup_key(snippet))
            if key and not _CONTEXT_ONLY.search(key) and not _NEGATED.search(key):
                yield basis, snippet, key


def position_clues(row):
    """Treat a job title or own role statement as stronger than work resembling a role."""
    for field, basis in (("position_title", "title"), ("role_name", "role")):
        if text := (row.get(field) or "").strip():
            key = resume_lookup_key(text)
            if _CONTEXT_ONLY.search(key) or _NEGATED.search(key):
                continue
            yield ExperienceClue(basis, text, key, "exact")
            head = key.partition("(")[0].partition("[")[0].strip()
            # A catalog category can itself contain a separator, such as 党务/党群.
            parts = (*_TITLE_QUALIFIERS.findall(key), *_TITLE_PARTS.split(key))
            for part in dict.fromkeys(value.strip() for value in parts):
                stripped = _POSITION_QUALIFIER.sub("", part).strip()
                for term in dict.fromkeys((part, stripped)):
                    if len(term) >= 2 and term != key:
                        match = "exact" if term == head == part else "context"
                        yield ExperienceClue(basis, text, term, match)
    for basis, snippet, key in _narratives(row):
        role = _OWN_ROLE.fullmatch(key)
        task = _OWN_TASK.fullmatch(key)
        if matched := role or task:
            term = _POSITION_QUALIFIER.sub("", matched[1]).strip()
            if 3 <= len(term) <= 48 and not _CONTEXT_ONLY.search(term):
                yield ExperienceClue(
                    "role" if role else basis, snippet, term, "context"
                )


def industry_pattern(index):
    # Longest alternatives lead so a more specific concept supersedes its embedded alias.
    terms = {
        key
        for key in index
        if len(key) >= 2
        and key not in _GENERIC_INDUSTRY
        and not employer_nature_label(key)
        and (len(key) >= 3 or not key.isascii())
    }
    return (
        re.compile("|".join(map(re.escape, sorted(terms, key=lambda t: (-len(t), t)))))
        if terms
        else None
    )


def industry_clues(row, pattern):
    if pattern is None:
        return
    texts = [
        (basis, text, resume_lookup_key(text))
        for field, basis in (
            ("position_title", "title"),
            ("role_name", "role"),
            ("project_name", "project_title"),
        )
        if (text := (row.get(field) or "").strip())
    ]
    texts.extend(_narratives(row))
    for basis, snippet, key in texts:
        if _CONTEXT_ONLY.search(key) or _NEGATED.search(key):
            continue
        for result in pattern.finditer(key):
            left, right = key[: result.start()], key[result.end() :].lstrip()
            if (not left or _INDUSTRY_LEFT.search(left)) and (
                not right or _INDUSTRY_RIGHT.match(right)
            ):
                relationship = (
                    "customer_industry"
                    if _INDUSTRY_CLIENT.match(right)
                    else "possible_context"
                )
                yield ExperienceClue(basis, snippet, result[0], "context", relationship)
