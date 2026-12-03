"""Recover explicitly reported proficiency only from this parse's skill-name evidence."""

import re
import unicodedata
from collections import Counter, defaultdict

from pydantic import ValidationError

from app.schemas.resume.profile import ResumeProfile, Skill
from app.schemas.resume.response import EvidenceItem

_FIELD = re.compile(r"skills\.(\d{1,6})\.(?:skillName|skill_name)$")
_LEVELS = {"了解": 1, "掌握": 2, "熟练": 3, "精通": 4, "专家": 5}
_GRADE = r"(了解|掌握|熟练|精通|专家)(?:使用|运用|操作|应用|掌握)?"
_PREFIX = re.compile(r"^(?:本人|我)?\s*" + _GRADE + r"\s*(.+)$")
_SUFFIX = re.compile(r"^(.+?)\s*[:/：-]?\s*" + _GRADE + r"$")
_HEADER = re.compile(
    r"^(?:办公技能|专业技能|个人技能|掌握技能|技能(?:与工具)?|工具|软件技能)\s*:\s*"
)
_LIST_TAIL = re.compile(r"\s*等(?:常用)?(?:办公软件|软件|工具|技能)?$")
_SEPARATOR = re.compile(r"\s*(?:、|/|和|与|及)\s*")
_REQUIREMENT = re.compile(
    r"招聘|岗位要求|岗位职责|任职要求|须(?:要|具备)|需要|应具备|希望|计划|目标是|预计|团队成员须"
)


def _normalized(text: str) -> str:
    return " ".join(unicodedata.normalize("NFKC", text).casefold().split())


def _levels(sentence: str, names: set[str]) -> dict[str, set[int]]:
    result = defaultdict(set)
    if _REQUIREMENT.search(sentence):
        return result
    previous = None
    for part in sentence.split(","):
        clause = _HEADER.sub("", part.strip())
        if prefix := _PREFIX.fullmatch(clause):
            grade, group = prefix.groups()
        elif suffix := _SUFFIX.fullmatch(clause):
            group, grade = suffix.groups()
            previous = None
        else:
            group, grade = clause, previous
        tokens = _SEPARATOR.split(_LIST_TAIL.sub("", group).strip())
        if not grade or not all(token in names for token in tokens):
            previous = None
            continue
        for token in tokens:
            result[token].add(_LEVELS[grade])
        # A following unqualified item can continue an explicit list, e.g. 熟练 A，B.
        if prefix:
            previous = grade
    return result


def restore_skill_levels(
    profile: ResumeProfile, evidence: list[EvidenceItem], raw_text: str | None
) -> tuple[ResumeProfile, list[EvidenceItem]]:
    if not raw_text or not profile.skills:
        return profile, evidence
    names = [_normalized(skill.skill_name) for skill in profile.skills]
    occurrences = Counter(names)
    known = set(names)
    sentences = []
    requirement_section = False
    for line in raw_text.splitlines():
        line = _normalized(line)
        if not line or _HEADER.match(line):
            requirement_section = False
        if line.endswith(":") and _REQUIREMENT.search(line):
            requirement_section = True
        # Preserve these matches so a quote found in both a requirements block and a
        # personal statement cannot silently take its meaning from the other occurrence.
        for sentence in re.split(r"[。！？；;]+", line):
            if sentence.strip():
                sentences.append(
                    ("岗位要求：" if requirement_section else "") + sentence.strip()
                )
    existing_fields = {entry.field for entry in evidence}
    supported = defaultdict(dict)
    for entry in evidence:
        path = _FIELD.fullmatch(entry.field)
        if not path or (index := int(path[1])) >= len(names):
            continue
        name = names[index]
        if (
            profile.skills[index].proficiency_code
            or occurrences[name] != 1
            or f"skills.{index}.proficiencyCode" in existing_fields
            or f"skills.{index}.proficiency_code" in existing_fields
        ):
            continue
        quote = _normalized(entry.quote).rstrip("。；;.!?")
        quoted_grades = _levels(quote, known).get(name, set())
        if len(quoted_grades) != 1:
            continue
        # Also verify the surrounding source, in case the supplied quote omitted
        # a negation, a job requirement, or a different person's attribution.
        matching = [s for s in sentences if quote in s]
        if matching and all(
            _levels(s, known).get(name) == quoted_grades for s in matching
        ):
            supported[index][next(iter(quoted_grades))] = entry
    skills = list(profile.skills)
    additions = []
    for index, grades in supported.items():
        if len(grades) == 1:
            grade, entry = next(iter(grades.items()))
            skills[index] = skills[index].model_copy(update={"proficiency_code": grade})
            additions.append(
                entry.model_copy(update={"field": f"skills.{index}.proficiencyCode"})
            )
    if not additions:
        return profile, evidence
    return profile.model_copy(update={"skills": skills}), [*evidence, *additions]


def backfilled_skill_indexes(backfill):
    """Only names actually added by this attempt may supply a historical grade."""
    accepted = set(backfill["filled"])
    conflicts = set(backfill["conflicts"])
    indexes = {}
    for origin, destination in backfill["paths"].items():
        source = _FIELD.fullmatch(origin)
        target = _FIELD.fullmatch(destination)
        if (
            source
            and target
            and destination in accepted
            and f"skills.{source[1]}.proficiencyCode" not in conflicts
        ):
            indexes[int(source[1])] = int(target[1])
    return indexes


def matched_skill_disclosures(
    rows, snapshot_skills, snapshot_evidence, raw_text, *, backfilled_indexes=None
):
    """Check current rows against the whole applied parse or its accepted row mapping."""
    if (
        not isinstance(snapshot_skills, list)
        or not isinstance(snapshot_evidence, list)
        or not any(not r["proficiency_code"] for r in rows)
    ):
        return {}
    try:
        profile = ResumeProfile(skills=snapshot_skills)
        by_position = {row["sort_no"]: row for row in rows}
        indexes = backfilled_indexes
        if indexes is None:
            if len(rows) != len(profile.skills) or any(
                row["sort_no"] != i for i, row in enumerate(rows)
            ):
                return {}
            indexes = {i: i for i in range(len(rows))}
        matched = {}
        for source, target in indexes.items():
            row = by_position.get(target)
            if row is None or source >= len(profile.skills):
                continue
            skill = Skill.model_validate({k: row.get(k) for k in Skill.model_fields})
            if skill == profile.skills[source]:
                matched[source] = row
        if backfilled_indexes is None and len(matched) != len(rows):
            return {}
        entries = [
            EvidenceItem.model_validate(e)
            for e in snapshot_evidence
            if isinstance(e, dict) and str(e.get("field", "")).startswith("skills.")
        ]
    except ValidationError:
        return {}
    derived, evidence = restore_skill_levels(profile, entries, raw_text)
    by_field = {e.field: e for e in evidence[len(entries) :]}
    disclosures = {}
    for index, row in matched.items():
        proof = by_field.get(f"skills.{index}.proficiencyCode")
        if proof:
            disclosures[row["id"]] = {
                "level": derived.skills[index].proficiency_code,
                "quote": proof.quote,
                "location": proof.location,
            }
    return disclosures
