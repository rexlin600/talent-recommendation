"""Supplement a new parse with attributable, literal skill disclosures."""

import re
from collections import Counter, defaultdict
from dataclasses import dataclass

from app.common.util.resume_disclosures import declared_tool, join_cjk
from app.common.util.resume_file_util import SourceText
from app.common.util.resume_text_util import resume_lookup_key
from app.schemas.resume.profile import ResumeProfile, Skill
from app.schemas.resume.response import EvidenceItem
from app.services.knowledge.mentions import extract_mentions

_HEADER = re.compile(
    r"^(?P<name>专业技能|个人技能|办公技能|职业技能|掌握技能|技能(?:与工具)?|软件技能|使用工具|工具|擅长技能)"
    r"\s*[:：]\s*(?P<text>.+)$"
)
_SECTION = re.compile(
    r"^(?:岗位要求|任职资格|招聘要求|应聘要求|职位要求|职位描述)\s*[:：]?\s*$"
)
_UNSAFE = re.compile(
    r"(?:职位|岗位|任职|招聘)(?:要求|资格|条件)|团队成员|应聘者|候选人须|需(?:要)?(?:熟练|精通|掌握|熟悉)"
)
_GRADE = r"(?:入门|初级|了解|基础|掌握|熟悉|熟练|精通|专业级|专家)"
_DECLARATION = re.compile(
    rf"^[•·●\d、.) -]{{0,8}}(?:(?:本人|我)?(?:能|能够|可|擅长|曾)?{_GRADE}"
    rf"|[a-zA-Z+#.0-9 ]{{1,32}}[:：/（( -]?\s*{_GRADE}[）)]?[。.]?$)"
)
_CONTENT = re.compile(
    r"^(?:(?:work|projects)\.\d+\.(?:responsibilities|workContent|workAchievements|projectContent|projectAchievements)"
    r"|evaluation\.(?:strengths|specialties|summary))$"
)
_LEVEL_PREFIX = re.compile(
    rf"^(?:但|并|且)?(?:本人|我)?{_GRADE}(?:使用|运用|操作|应用|掌握)?\s*"
)
_LEVEL_SUFFIX = re.compile(rf"\s*[:：/（( -]?\s*{_GRADE}[）)]?[。.]?$")
_NEGATIVE = re.compile(
    r"^(?:(?:从未|未曾|尚未|未|不)(?:使用|掌握|操作|熟悉|接触|参与)|不会|不要求|不需要|无需|"
    r"(?:团队|公司|客户|同事|部门)(?:成员|使用|擅长|负责|操作|掌握)|岗位要求|招聘要求|需(?:要)?(?:掌握|熟练|精通))"
    r"|(?:不熟悉|未掌握|未使用)$"
)
_SKILL_FIELD = re.compile(r"^skills\.(\d+)\.(.+)$")
_LINE = re.compile(r"[^\r\n]+")
_MAX_SKILLS = 150
_MAX_PROOF = 400


@dataclass(frozen=True, slots=True)
class _Disclosure:
    label: str
    skill_type: int
    grade: int | None
    quote: str
    offset: int


def _disclosures(source: SourceText, evidence):
    # The current transcript is authoritative. Never concatenate fields to infer
    # agency or a level. A literal excerpt may omit the subject or a negation.
    supported = {ev.quote.strip() for ev in evidence if _CONTENT.fullmatch(ev.field)}
    blocked = False
    for item in _LINE.finditer(source.value):
        quote = item.group().strip()
        if _SECTION.fullmatch(quote):
            blocked = True
            continue
        header = _HEADER.fullmatch(quote)
        if header or quote in {"自我评价", "工作经历", "项目经历"}:
            blocked = False
        if blocked or not quote or len(quote) > 1000 or _UNSAFE.search(quote):
            continue
        if not header and not _DECLARATION.match(quote) and quote not in supported:
            continue
        raw = header["text"] if header else quote
        tool = header and header["name"] in {"工具", "使用工具"}
        for hit in extract_mentions(
            raw, declared=bool(header), kind="tool" if tool else None
        ):
            if hit.kind not in {"skill", "tool", "method"}:
                continue
            if hit.relation not in {"practiced_skill", "self_reported_skill"}:
                continue
            # Keep practice-only evidence tied to its work/project episode.
            # Repeating it as a self-report would conflate distinct relations.
            if not header and hit.proficiency_code is None:
                continue
            if (
                raw[hit.start : hit.end] != hit.label
                or not hit.label.strip()
                or len(hit.label) > 192
            ):
                continue
            yield _Disclosure(
                hit.label,
                2 if tool or hit.kind == "tool" else 1,
                hit.proficiency_code,
                quote,
                item.start() + item.group().index(quote),
            )


def supplement_skills(
    profile: ResumeProfile,
    evidence: list[EvidenceItem],
    raw_text: str | None,
    *,
    source: SourceText | None = None,
    historical: bool = False,
) -> tuple[ResumeProfile, list[EvidenceItem]]:
    """Append only proven skills. Never infer a grade from frequency or duration.

    For a fresh parse, clean local list items such as '精通 Python' when the
    same quoted declaration independently supports that split. Existing
    authoritative rows and user-confirmed historical fields must stay intact.
    """
    if not raw_text or len(evidence) >= _MAX_PROOF:
        return profile, evidence
    source = (
        source
        if source is not None and source.value == raw_text
        else SourceText(raw_text)
    )
    mentions = defaultdict(list)
    for mention in _disclosures(source, evidence):
        if key := resume_lookup_key(mention.label):
            mentions[key].append(mention)
    if not mentions and (historical or not profile.skills):
        return profile, evidence
    by_path = {item.field: item for item in evidence}
    rows = []
    additions = []
    indexes = {}
    keys = Counter(resume_lookup_key(s.skill_name) for s in profile.skills)

    def level(group):
        values = {m.grade: m for m in group if m.grade is not None}
        return next(iter(values.values())) if len(values) == 1 else None

    def proof(index, field, hit):
        additions.append(
            source.evidence(f"skills.{index}.{field}", hit.quote, hit.offset)
        )

    for pos, skill in enumerate(profile.skills):
        key = resume_lookup_key(skill.skill_name)
        path = f"skills.{pos}."
        name_proof = by_path.get(path + "skillName")
        # A labelled local list may have retained a leading proficiency verb
        # or a negated entry. Only reconsider that exact, unbound list item.
        if (
            not historical
            and name_proof
            and (
                _HEADER.fullmatch(name_proof.quote)
                or skill.skill_name in re.split(r"\s*[,，、;；]\s*", name_proof.quote)
            )
            and skill.skill_name in name_proof.quote
            and not (
                skill.concept_code
                or skill.archive_proficiency_code is not None
                or skill.proficiency_code
                or skill.years_of_experience is not None
                or skill.last_used_date
            )
        ):
            quote = name_proof.quote
            # Qualifiers can cover a whole list, e.g. 未使用 SQL、Python.
            if _NEGATIVE.search(skill.skill_name) or any(
                _NEGATIVE.search(run.strip()) and skill.skill_name in run.split("、")
                for run in re.split(r"[:：,，;；。]", quote)
            ):
                continue
            phrase = _LEVEL_SUFFIX.sub("", _LEVEL_PREFIX.sub("", skill.skill_name))
            phrase = re.sub(r"^(?:擅长|使用|运用|会使用)\s*", "", phrase)
            components = re.split(r"\s*(?:与|和|及|/|、|以及)\s*", phrase)
            if all(declared_tool(part, join_cjk(quote)) for part in components):
                if len(components) > 1:
                    continue  # The bounded disclosure pass records each literal tool.
                if phrase != skill.skill_name and keys[resume_lookup_key(phrase)]:
                    continue
                key = resume_lookup_key(phrase)
                skill = skill.model_copy(update={"skill_name": phrase, "skill_type": 2})
            if len(components) > 1 and all(
                any(
                    m.quote == name_proof.quote
                    for m in mentions.get(resume_lookup_key(part), ())
                )
                for part in components
            ):
                continue
            clean = resume_lookup_key(phrase)
            group = [
                hit for hit in mentions.get(clean, ()) if hit.quote == name_proof.quote
            ]
            if group and (clean == key or not keys[clean]):
                key = clean
                skill = skill.model_copy(
                    update={
                        "skill_name": group[0].label,
                        "skill_type": group[0].skill_type,
                    }
                )
        new_pos = len(rows)
        indexes[pos] = new_pos
        if (
            not historical
            and not skill.proficiency_code
            and skill.archive_proficiency_code is None
            and keys[key] <= 1
            and name_proof
            and path + "proficiencyCode" not in by_path
            and (item := level(mentions.get(key, ())))
            and name_proof.quote in item.quote
            and len(evidence) + len(additions) < _MAX_PROOF
        ):
            skill = skill.model_copy(update={"proficiency_code": item.grade})
            proof(new_pos, "proficiencyCode", item)
        rows.append(skill)

    used = {resume_lookup_key(s.skill_name) for s in rows}
    for key, group in mentions.items():
        if key in used or len({hit.skill_type for hit in group}) != 1:
            continue
        graded = level(group)
        if (
            len(rows) >= _MAX_SKILLS
            or len(evidence) + len(additions) + 2 + bool(graded) > _MAX_PROOF
        ):
            break
        hit = graded or group[0]
        index = len(rows)
        rows.append(
            Skill(
                skill_name=hit.label,
                skill_type=hit.skill_type,
                proficiency_code=graded.grade if graded else 0,
            )
        )
        if not graded and any(m.grade for m in group):
            # Do not make one of several conflicting grades authoritative via
            # the archive's existing single-quote recovery pass.
            additions.append(
                source.evidence(
                    f"skills.{index}.skillName",
                    hit.label,
                    hit.offset + hit.quote.index(hit.label),
                )
            )
        else:
            proof(index, "skillName", hit)
        proof(index, "skillType", hit)
        if graded:
            proof(index, "proficiencyCode", graded)
    if profile.skills == rows:
        return profile, evidence
    saved = []
    for item in evidence:
        if m := _SKILL_FIELD.fullmatch(item.field):
            old = int(m[1])
            if old not in indexes:
                continue
            if old != indexes[old]:
                item = item.model_copy(
                    update={"field": f"skills.{indexes[old]}.{m[2]}"}
                )
        saved.append(item)
    return profile.model_copy(update={"skills": rows}), [*saved, *additions]
