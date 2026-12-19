"""Batch-local candidate lookup over enabled names and aliases, preserving collisions."""

import re
from collections import Counter, defaultdict
from dataclasses import asdict

from sqlalchemy import inspect, literal, select

from app.common.util.resume_text_util import resume_lookup_key as key
from app.common.util.term_text import is_filler
from app.dao.knowledge.catalog import active_terms, catalog_table
from app.services.knowledge.alignment import Option, Vocabulary, grams
from app.services.knowledge.governance import trusted_groups

GENERIC = {
    "ai",
    "pm",
    "ps",
    "pr",
    "id",
    "it",
    "office",
    "管理",
    "销售",
    "分析",
    "主管",
    "经理",
    "经验",
    "工程师",
    "其他",
    "工具",
    "能力",
}
NOISE = {"任职资格", "任职要求", "岗位职责", "岗位要求", "其他事项", "其他要求"}


def structural_noise(catalog, word):
    return (
        word in NOISE
        or is_filler(word)
        or (
            catalog in {"position", "skill", "major", "industry"}
            and word
            in {
                "其它",
                "其他",
                "不限",
                "暂无",
                "无要求",
                "不限专业",
                "专业不限",
                "未填写",
            }
        )
        or (
            catalog == "skill"
            and bool(
                re.fullmatch(
                    r"(?:19|20)\d{2}(?:年|[./-]\d{1,2}月?)(?:\s*[-至~—]\s*(?:至今|(?:19|20)\d{2}(?:年|[./-]\d{1,2}月?)))?",
                    word,
                )
            )
        )
        or (
            catalog == "position"
            and word
            in {
                "其他职位",
                "其它职位",
                "其他岗位",
                "其它岗位",
                "全职",
                "实习",
                "兼职",
                "兼职全职",
                "全职兼职",
                "兼职全职实习",
                "全职兼职实习",
            }
        )
    )


def catalog_rows(c, cat, *, with_context=False):
    spec, kb, _ = catalog_table(cat)
    cols = [
        kb.c[spec.reference],
        kb.c[spec.label],
        kb.c.aliases,
        kb.c[spec.qualifier] if spec.qualifier else literal(None),
    ]
    if with_context:
        cols.extend(
            (
                kb.c.get("parent_code", literal(None)),
                kb.c.description if cat in {"position", "industry"} else literal(None),
            )
        )
    for ref, label, aliases, *rest in c.execute(select(*cols).where(*active_terms(kb))):
        yield str(ref), label, aliases or [], *rest


class CatalogIndex:
    """One consistent, short-lived snapshot per batch. Ambiguous matches stay ambiguous."""

    def __init__(self, c, cat):
        self.entries = {}
        self.parents = {}
        self.descriptions = {}
        self.exact = defaultdict(set)
        self.blocked = set()
        self.confirmed_drafts = {}
        self.cities = set()
        self.industry_codes = set()
        self.industry_names = defaultdict(set)
        self.groups_with_children = set()
        if cat == "position" and inspect(c).has_table("kb_region"):
            areas = defaultdict(set)
            parents = {}
            for code, label, aliases, _, parent, _ in catalog_rows(
                c, "region", with_context=True
            ):
                parents[code] = str(parent or "")
                for text_value in (label, *aliases):
                    if isinstance(text_value, str) and len(text_value) > 1:
                        areas[code].add(key(text_value))
                        areas[code].add(key(text_value.removesuffix("市")))
            for code, names in areas.items():
                self.cities.update(names)
                self.cities.update(
                    f"{parent}-{child}"
                    for parent in areas.get(parents[code], ())
                    for child in names
                )
        if cat == "position" and inspect(c).has_table("kb_industry"):
            for code, label, aliases, _ in catalog_rows(c, "industry"):
                self.industry_codes.add(code)
                for name in (label, *aliases):
                    if isinstance(name, str):
                        self.industry_names[key(name)].add(code)
        self.compact = defaultdict(set)
        options = []
        for ref, label, aliases, q, parent, description in catalog_rows(
            c, cat, with_context=True
        ):
            o = Option(ref, label, q)
            self.entries[ref] = o
            if parent:
                self.parents[ref] = str(parent)
                self.groups_with_children.add(str(parent))
            if description:
                self.descriptions[ref] = description
            if label:
                options.append((o, aliases))
            for spelling in [label, *aliases]:
                if not isinstance(spelling, str):
                    continue
                k = key(spelling)
                self.exact[k].add(ref)
                self.compact[k.replace(" ", "")].add(ref)
        if cat in {"industry", "position"}:
            _, table, _ = catalog_table(cat)
            for value in c.scalars(
                select(table.c.concept_name).where(
                    table.c.is_deleted == 0, table.c.state != 1
                )
            ):
                if value and key(value) not in self.exact:
                    self.blocked.add(key(value))
        self.vocab = Vocabulary(options)
        if cat == "skill":
            from sqlalchemy import text

            _, kb, _ = catalog_table("skill")
            rows = c.execute(select(kb).where(kb.c.is_deleted == 0)).mappings().all()
            witnesses = defaultdict(set)
            for code, subject in c.execute(
                text("""SELECT DISTINCT SUBSTR(path,9),subject_type
                FROM ops_kb_mapping_occurrence WHERE catalog='skill' AND path LIKE 'mention.%'
                AND is_active AND status='pending' AND review_id IS NULL""")
            ):
                witnesses[code].add(subject)
            for row in rows:
                norm = key(row["concept_name"])
                if row["state"] == 2 and norm not in self.exact:
                    self.blocked.add(norm)
            for proposal in trusted_groups(rows, witnesses):
                self.confirmed_drafts[key(proposal["name"])] = proposal

    def retrieve(self, catalog, word, qualifiers, cues=()):
        q = {key(v) for v in qualifiers}

        def eligible(ref):
            return ref in self.entries and (
                not q or key(self.entries[ref].qualifier or "") in q
            )

        exact = self.exact.get(word, set())
        permitted = sorted(ref for ref in exact if eligible(ref))
        collision = bool(exact) and len(permitted) != 1

        extra = set(cues) - {
            "本人",
            "使用",
            "负责",
            "参与",
            "熟练",
            "精通",
            "要求",
            "协助",
        }
        extra = {cue for cue in extra if cue not in word}

        def affinity(ref):
            entry = self.entries[ref]
            parent = self.entries.get(self.parents.get(ref))
            description = self.descriptions.get(ref, "")
            return sum(
                2 * (cue in entry.label)
                + int(bool(parent and cue in parent.label))
                + (cue in description)
                for cue in extra
            )

        candidates = list(permitted)
        # A shared alias does not exhaust the possible senses. For example,
        # 酒店前台 may be a better local option than any owner of the alias 前台.
        if not exact or (collision and catalog in {"position", "industry", "skill"}):
            candidates.extend(
                sorted(
                    ref
                    for ref in self.compact.get(word.replace(" ", ""), ())
                    if eligible(ref)
                )
            )
            tokens = grams(word)
            hits = Counter(i for g in tokens for i in self.vocab.index.get(g, ()))
            latin = word.isascii() and len(word) <= 6
            if not latin:
                best = self.vocab.nearest(catalog, word, qualifiers)
                if best and eligible(best.reference):
                    candidates.append(best.reference)
            ranked = {}
            for i, count in hits.items():
                o, name, n = self.vocab.entries[i]
                if latin and not re.search(
                    rf"(?<![a-z0-9]){re.escape(word)}(?![a-z0-9])", name
                ):
                    continue
                if count * 2 < min(n, len(tokens)) or (
                    count < 2
                    and (name.isascii() or word not in name and name not in word)
                ):
                    continue
                if not eligible(o.reference) and (catalog != "skill" or count < 2):
                    continue
                # Other skill types may be shown for recall only. Rank whole
                # spellings ahead of incidental overlaps, independent of SQL order.
                score = (eligible(o.reference), word in name, count / (n + len(tokens)))
                ranked[o.reference] = max(ranked.get(o.reference, ()), score)
            candidates.extend(sorted(sorted(ranked), key=ranked.get, reverse=True)[:60])
        candidates = list(dict.fromkeys(candidates))
        if extra and catalog in {"position", "industry"}:
            candidates.sort(key=affinity, reverse=True)
            # Keep room for exact alternatives even with numerous contextual hits.
            keep = [ref for ref in candidates if ref in exact][:5]
            candidates = list(dict.fromkeys(keep + candidates))
        return (
            permitted,
            [asdict(self.entries[r]) for r in candidates[:8]],
            collision or word in self.blocked,
        )
