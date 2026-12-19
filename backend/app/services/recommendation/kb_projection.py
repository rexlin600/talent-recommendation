"""Resolve published occupational facts against a single offline KB snapshot.

Only a unique active name / alias can supply a missing code. Candidate skills,
products and channels have their own retrieval fields and cannot change facts.
"""

import re
from collections import defaultdict
from dataclasses import replace
from functools import cached_property
from weakref import WeakKeyDictionary

from sqlalchemy import select

from app.common.util.resume_text_util import resume_lookup_key
from app.dao.knowledge.catalog import (
    active_terms,
    catalog_table,
    current_lexicon_version,
)
from app.schemas.talent.occupational_facts import ExperienceIndustry
from app.services.knowledge.concepts import (
    _VAGUE_POSITION_NAMES,
    concept_expansions,
    position_equivalent_codes,
    position_family_codes,
)

# A SQLAlchemy transaction (not a pooled connection) owns exactly one view of
# the catalogs. No references to the transaction are retained by the values.
_SNAPSHOTS = WeakKeyDictionary()


class Catalog:
    """A collision has no winner, except for an exact canonical spelling."""

    def __init__(self, connection, kind):
        _, kb, _ = catalog_table(kind)
        columns = kb.c
        query = select(
            columns.concept_code, columns.concept_name, columns.aliases
        ).where(*active_terms(kb))
        if kind == "skill":
            query = query.where(
                columns.skill_kind.in_(("SKILL", "METHOD", "TOOL", "EXPERIENCE"))
            )
        self.kinds = {}
        self.industry_links = {}
        if kind == "skill":
            query = query.add_columns(columns.skill_kind)
        elif kind == "position":
            query = query.add_columns(columns.parent_code, columns.industry_json)
        exact, aliases = {}, {}
        self.labels = {}
        self.parents = {}
        for code, label, other, *qualifier in connection.execute(query):
            if kind == "position":
                self.parents[code] = qualifier[0]
                if len(qualifier) > 1 and isinstance(qualifier[1], list):
                    self.industry_links[code] = tuple(
                        dict.fromkeys(
                            value
                            for value in qualifier[1]
                            if isinstance(value, str) and value
                        )
                    )
            elif kind == "skill":
                self.kinds[code] = qualifier[0]
            self.labels[code] = label
            self._add(exact, label, code)
            if isinstance(other, list):
                for alias in other:
                    self._add(aliases, alias, code)
        self.names = aliases | exact
        if kind == "position":
            for vague in _VAGUE_POSITION_NAMES:
                self.names.pop(vague, None)

    @staticmethod
    def _add(index, spelling, code):
        if not isinstance(spelling, str):
            return
        key = resume_lookup_key(spelling)
        if key and index.setdefault(key, code) != code:
            index[key] = None

    def resolve(self, label):
        if isinstance(label, str) and label:
            return self.names.get(resume_lookup_key(label))
        return None

    @cached_property
    def tag_refs(self):
        from app.services.knowledge.work_tags import tag_key

        return {
            tag_key(word): code
            for word, code in self.names.items()
            if code and len(word) > 1
        }

    @cached_property
    def _lengths(self):
        sizes = defaultdict(set)
        for name in self.names:
            if len(name) >= 2:
                sizes[name[0]].add(len(name))
        return {key: sorted(values, reverse=True) for key, values in sizes.items()}

    def mentions(self, text):
        """Longest exact spelling per span. Ambiguous aliases mask shorter terms."""
        text = resume_lookup_key(text)
        end = 0
        for start, initial in enumerate(text):
            if start < end:
                continue
            for size in self._lengths.get(initial, ()):
                stop = start + size
                name = text[start:stop]
                if stop > len(text) or name not in self.names:
                    continue
                # An ASCII fragment in a longer identifier is not a skill
                # (JavaScript, MySQL, CRM2). Chinese may touch either edge.
                if not _bounded(text, start, stop):
                    continue
                end = stop
                if code := self.names[name]:
                    yield code, name
                break


def _identifier(char):
    return char.isascii() and (char.isalnum() or char in "_+#")


def _bounded(text, start, stop):
    return not (
        (start and _identifier(text[start]) and _identifier(text[start - 1]))
        or (
            stop < len(text) and _identifier(text[stop - 1]) and _identifier(text[stop])
        )
    )


def contains_name(text, name):
    """Look up one normalized spelling with the same boundaries as the catalog."""
    offset = text.find(name)
    while offset != -1:
        if _bounded(text, offset, offset + len(name)):
            return True
        offset = text.find(name, offset + 1)
    return False


def catalog(connection, kind):
    transaction = connection.get_transaction()
    if transaction is not None and (
        cached := _SNAPSHOTS.get(transaction, {}).get(kind)
    ):
        return cached
    value = Catalog(connection, kind)
    # The SELECT may have started an implicit transaction.
    _SNAPSHOTS.setdefault(connection.get_transaction(), {})[kind] = value
    return value


def normalize_job(connection, header):
    """Use only a sourced occupation label. Never infer the employer from a duty."""
    target = header.get("occupational_target") or {}
    updated, missing_industries = {}, set()
    title_code = None
    for field, kind in (("positions", "position"), ("industries", "industry")):
        for index, item in enumerate(target.get(field, ())):
            proof = item.get("evidence") or {}
            if item.get("concept_code") or not proof.get("quote"):
                continue
            if not (code := catalog(connection, kind).resolve(item["label"])):
                continue
            if field not in updated:
                updated[field] = list(target[field])
            updated[field][index] = dict(item, concept_code=code)
            if kind == "industry":
                missing_industries.add(("industry", code))
            elif proof.get("field") == "title" and not header.get("title_concept_code"):
                title_code = code
    if not updated:
        return header
    result = dict(header, occupational_target=target | updated)
    version = header.get("comparison_lexicon_version") or current_lexicon_version(
        connection
    )
    if title_code:
        result.update(
            title_concept_code=title_code,
            position_family_codes=position_family_codes(
                connection, version, title_code
            ),
            position_equivalent_codes=position_equivalent_codes(
                connection, version, title_code
            ),
        )
    if missing_industries:
        neighbors = dict(header.get("industry_neighbors") or {})
        for (_, code), related in concept_expansions(
            connection, version, missing_industries
        ).items():
            neighbors[code] = frozenset(
                linked
                for kind, linked, grade, _ in related
                if kind == "industry" and grade in {"NARROWER", "BROADER"}
            )
        result["industry_neighbors"] = neighbors
    return result


# A named institution in the employment field is different from a bank
# mentioned in a project or a list of customers. Anchor both ends, including
# branch/card-centre suffixes. Do not assign a duration or infer a skill.
_EMPLOYER_SECTOR = re.compile(
    r"[㐀-鿿]{2,24}(?P<sector>银行|消费金融)(?:股份有限公司|有限责任公司|有限公司)?"
    r"(?:[㐀-鿿]{0,10}(?:支行|分行|营业部|信用卡中心))?"
)
_UNVERIFIED_EMPLOYER = re.compile(
    r"校园|模拟|私人银行|网上银行|外包|派遣|劳务|^驻|派驻|驻场|驻点|项目|客户|合作|服务商|代理|实训|培训|对接|非银行|服务于"
)

# These values are for retrieval only. Never attach them to a confirmed
# occupation, company, review decision, duration or scoring predicate.
_TITLE_PAIR = re.compile(r"([^()（）/]{2,32})\s*[(（]([^()（）]{2,48})[)）]")
_SECTOR_NAME = re.compile(
    r"[㐀-鿿]{2,28}?(?P<sector>汽车销售|医疗器械|物业管理|房地产开发|电子商务|"
    r"人力资源服务|软件开发|财产保险|人寿保险|食品|服装|服饰|餐饮|药房|旅行社|物流|广告)"
    r"(?:连锁|集团)?(?:股份有限公司|有限责任公司|有限公司)(?:[㐀-鿿]{2,10}分公司)?"
)


def title_hint(lookup, title, city=None):
    """Match the full main role, never a substring or the parenthetical label."""
    if not title:
        return None
    match = _TITLE_PAIR.fullmatch(title)
    parts = city and re.fullmatch(r"(.{2,32}?)\s*[-—·]\s*([㐀-鿿]{2,12})", title)
    if not (parts or match):
        return None
    positions = lookup("position")
    # Do not split an ambiguous or already catalogued full spelling.
    if resume_lookup_key(title) in positions.names:
        return None
    if parts and parts[2].removesuffix("市") in {
        area.removesuffix("市") for area in re.split(r"[/、\s]", city)
    }:
        return positions.resolve(parts[1])
    if match:
        role = positions.resolve(match[1])
        category = positions.resolve(match[2])
        if not role or not category:
            return None
        # The board prints the title and category together. A category can
        # corroborate the literal main title but never supply another role.
        parent = positions.parents.get(role)
        other = positions.parents.get(category)
        if (
            role == category
            or parent == category
            or other == role
            or (parent and parent == other and parent in positions.labels)
        ):
            return role
    return None


def work_recall_hints(unit, lookup):
    """Resolve current, same-employment search keys outside the fact payload."""
    if unit["kind"] != "work" or (unit.get("matching") or {}).get("historical"):
        return
    if not unit.get("position_code") and (
        code := title_hint(lookup, unit.get("position"))
    ):
        unit["position_hint_code"] = code
    if (
        unit.get("employer_industries")
        or unit.get("employer_industry_codes")
        or any(
            item.get("relationship") in {"employer_industry", "work_industry"}
            for item in (unit.get("matching") or {}).get("industries", ())
        )
    ):
        return
    employer = re.sub(r"\s+", "", unit.get("company") or "")
    match = _SECTOR_NAME.fullmatch(employer)
    if not match or _UNVERIFIED_EMPLOYER.search(employer):
        return
    if any(
        re.search(r"驻场|驻点|派遣|外包|派驻", unit.get(k) or "")
        for k in ("department", "position", "role")
    ):
        return
    if code := lookup("industry").resolve(match["sector"]):
        unit["employer_industry_hint_code"] = code


def _employer_industry(connection, episode):
    if (
        episode.kind != "work"
        or episode.source.source_type != "resume_work_experience"
        or not episode.company
        or any(
            re.search(r"驻场|外包|派遣|驻点", text or "")
            for text in (episode.position, episode.role, episode.department)
        )
        or any(
            claim.relationship in {"employer_industry", "work_industry"}
            and claim.concept_code
            for claim in episode.industries
        )
    ):
        return None
    name = re.sub(r"\s+", "", episode.company)
    match = _EMPLOYER_SECTOR.fullmatch(name)
    if not match or _UNVERIFIED_EMPLOYER.search(name):
        return None
    industry = catalog(connection, "industry")
    if code := industry.resolve(match["sector"]):
        return ExperienceIndustry(
            relationship="employer_industry",
            origin="resume_field",
            name=industry.labels[code],
            raw_name=match["sector"],
            concept_code=code,
            evidence=episode.company[:500],
        )
    return None


def _normalize_episode(connection, episode):
    if episode.historical or episode.source.source_type not in {
        "resume_work_experience",
        "resume_project_experience",
    }:
        return episode
    changes = {}
    for kind, label, field in (
        ("position", episode.position or episode.role, "position_code"),
    ):
        if (
            label
            and not getattr(episode, field)
            and (code := catalog(connection, kind).resolve(label))
        ):
            changes[field] = code
    for i, claim in enumerate(episode.industries):
        if claim.concept_code or not claim.evidence.strip():
            continue
        industry = catalog(connection, "industry")
        code = industry.resolve(claim.name) or industry.resolve(claim.raw_name)
        if code:
            if "industries" not in changes:
                changes["industries"] = list(episode.industries)
            changes["industries"][i] = claim.model_copy(update={"concept_code": code})
    updated = episode.model_copy(update=changes) if changes else episode
    if employer := _employer_industry(connection, updated):
        return updated.model_copy(
            update={"industries": [*updated.industries, employer]}
        )
    return updated


def normalize_occupations(connection, facts):
    occupation = facts.occupational_facts
    experiences = [
        _normalize_episode(connection, row) for row in occupation.experiences
    ]
    if all(
        new is old for new, old in zip(experiences, occupation.experiences, strict=True)
    ):
        return facts
    return replace(
        facts,
        occupational_facts=occupation.model_copy(update={"experiences": experiences}),
    )


def normalize_people(connection, people):
    """Use the very same normalization for the exhaustive SQL comparison."""
    return {
        owner: (normalize_occupations(connection, facts), basics)
        for owner, (facts, basics) in people.items()
    }
