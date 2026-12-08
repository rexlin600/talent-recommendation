"""Collect explicit descriptions of a project's business domain for catalog lookup."""

import re
from collections import defaultdict

from app.common.util.resume_text_util import resume_lookup_key

_EMPLOYER_NATURES = frozenset(
    {
        "国有企业",
        "国企",
        "国营企业",
        "国有独资",
        "央企",
        "中央企业",
        "国有控股",
        "民营企业",
        "民企",
        "私营企业",
        "集体企业",
        "股份制企业",
        "事业单位",
        "政府机关",
        "党政机关",
        "外资企业",
        "外企",
        "外商独资",
        "外商独资企业",
        "合资企业",
        "中外合资企业",
        "发债企业",
        "高新技术企业",
        "国家高新技术企业",
        "高新企业",
        "上市企业",
        "上市公司",
    }
)


def employer_nature_label(value: str | None) -> str | None:
    """Preserve exact employer attributes sometimes entered as résumé industries."""
    if value and resume_lookup_key(value) in _EMPLOYER_NATURES:
        return value.strip()
    return None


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


def explicit_project_industries(row):
    """Only an explicitly named business domain qualifies as an unstaged KB term."""
    for sentence in _SENTENCE.split(row.get("project_content") or ""):
        if _EXCLUDED.search(sentence):
            continue
        for clause in re.split(r"[,，]", sentence):
            for match in _EXPLICIT.finditer(clause):
                name = (match[1] or match[2]).strip()
                if name:
                    yield clause.strip(), name


def resolved_project_contexts(row, mapped_terms, catalog):
    """Resolve explicit project industry terms and the best mapped phrase per clause."""
    seen, explicit_quotes = set(), set()
    field_mappings = row.get("context_industry_codes", {})
    for quote, raw in explicit_project_industries(row):
        explicit_quotes.add(quote)
        code = field_mappings.get(raw, mapped_terms.get(raw))
        label = catalog.get(str(code), {}).get("label") or raw
        identity = code or label
        if (
            identity in seen
            or employer_nature_label(raw)
            or employer_nature_label(label)
        ):
            continue
        seen.add(identity)
        yield quote, raw, code, label

    if not mapped_terms:
        return
    for quote, names in project_contexts(row):
        if quote in explicit_quotes:
            continue
        for raw in sorted(names, key=len, reverse=True):
            code = mapped_terms.get(raw)
            term = catalog.get(str(code))
            if not term or employer_nature_label(term["label"]):
                continue
            if code not in seen:
                seen.add(code)
                yield quote, raw, code, term["label"]
            break


_DAIRY_ACTIVITY = re.compile(
    r"^(?:本人|我)?(?:曾|主要|长期|直接)?(?:负责|从事|开展|承担)(?:了)?"
    r"(?:公司|本部门)?(?P<sector>乳制品|奶制品|乳业|乳品加工)(?:行业)?(?:的)?"
    r"(?:渠道(?:销售|拓展|开发|运营)|品牌运营|市场(?:推广|营销)|生产|加工|销售|研发)"
    r"(?=$|工作|业务|事宜|流程|管理|及|和|与|、)"
)
_IN_SECTOR = re.compile(
    r"^(?:本人|我)?(?:曾|长期)?在(?P<sector>[㐀-鿿]{2,16}?)行业(?:任职|从事|工作)"
)


def work_industry_contexts(row):
    """Accept an explicitly stated line of work, without broadening client or product mentions."""
    for field in ("responsibilities", "work_content"):
        text = row.get(field) or ""
        requirements = re.search(
            r"(?m)^\s*(?:岗位要求|任职资格|任职要求)\s*[：:]\s*$", text
        )
        if requirements:
            text = text[: requirements.start()]
        for sentence in _SENTENCE.split(text):
            if _EXCLUDED.search(sentence) or re.search(
                r"岗位职责要求|任职要求|客户(?:企业|所在行业)|意在|应聘|招聘|预计|经验(?:不足|为零)|暂缺",
                sentence,
            ):
                continue
            for clause in re.split(r"[,，]", sentence):
                clause = clause.strip()
                match = _DAIRY_ACTIVITY.match(clause) or _IN_SECTOR.match(clause)
                if match:
                    yield clause, match["sector"]


_SECTOR_NAME = r"([㐀-鿿A-Za-z·]{2,24}?)"
_CLIENT = re.compile(
    r"客户(?:所属|所在)?行业\s*[：:]\s*([㐀-鿿A-Za-z·]{2,24})$"
    r"|(?:服务于?|面向|对接|拓展|负责)(?:的)?"
    + _SECTOR_NAME
    + r"(?:行业)?(?:客户|客群|企业客户)"
)
_DIRECT = re.compile(
    r"(?:本人|我)?(?:主要|直接)?(?:负责|从事|承担)(?:了)?"
    + _SECTOR_NAME
    + r"(?:行业(?:的)?|领域(?:的)?|业务(?:的)?(?:运营|销售|开发|管理)?$)"
)
_EMPLOYER = re.compile(
    r"(?:雇主|任职公司|本公司)(?:所属)?行业\s*[：:]\s*([㐀-鿿A-Za-z·]{2,24})$"
)


def career_industry_contexts(row):
    """Resolve relationship-qualified claims separately from a project's general domain."""
    for field in ("responsibilities", "work_content", "project_content"):
        text = re.split(
            r"(?:岗位要求|职位要求|任职资格|求职意向)\s*[：:]",
            row.get(field) or "",
            maxsplit=1,
        )[0]
        for sentence in _SENTENCE.split(text):
            if _EXCLUDED.search(sentence) or re.search(
                r"岗位要求|职位要求|任职资格", sentence
            ):
                continue
            for clause in re.split("[,，]", sentence):
                clause = clause.strip()
                if employer := _EMPLOYER.search(clause):
                    yield "employer", clause, employer[1].removesuffix("行业")
                    continue
                if re.search(
                    r"(?:未|没有|不|无需)(?:曾|直接)?(?:负责|承担|从事|服务|面向|对接|拓展)",
                    clause,
                ):
                    continue
                client = _CLIENT.match(
                    re.sub(r"^(?:本人|我)(?:主要|直接)?", "", clause)
                )
                if client:
                    yield (
                        "client",
                        clause,
                        (client[1] or client[2]).removesuffix("行业"),
                    )
                elif (
                    "客户" not in clause
                    and "客群" not in clause
                    and (
                        field != "project_content" or clause.startswith(("本人", "我"))
                    )
                    and (direct := _DIRECT.match(clause))
                ):
                    yield "business", clause, direct[1]


def industry_alias_names(alias):
    yield alias
    if alias.endswith("行业") and len(alias) > 3:
        yield alias[:-2]


def resolve_catalog_terms(phrases, entries):
    """Prefer an exact standard name; emit an alias only when it is unambiguous."""
    names, aliases = defaultdict(set), defaultdict(set)
    for entry in entries:
        code = entry["concept_code"]
        names[entry["concept_name"]].add(code)
        for alias in entry["aliases"] or ():
            if isinstance(alias, str):
                for name in industry_alias_names(alias):
                    aliases[name].add(code)
    resolved = {}
    for phrase in sorted(phrases):
        matches = names.get(phrase) or aliases.get(phrase)
        if matches and len(matches) == 1:
            resolved[phrase] = next(iter(matches))
    return resolved
