"""Run conditional portrait inference over already-scoped résumé evidence."""

import json
import re
from collections import defaultdict
from concurrent.futures import ThreadPoolExecutor
from dataclasses import dataclass
from hashlib import sha256
from itertools import combinations

import httpx
from pydantic import Field

from app.cli.bailian_cli import BailianClient
from app.common.util.credential_privacy import mask_credential_identifiers
from app.common.util.resume_contact_mask import ResumeContactMask
from app.common.util.resume_text_util import resume_lookup_key
from app.core.config import Settings
from app.exception.errors import MissingSetting
from app.prompts.talent import label_prompt, read_prompt
from app.schemas.common.model import ApiModel
from app.schemas.talent.profile_assistance import (
    AssistanceEvidence,
    AssistanceItem,
    AssistanceRun,
    ProfileAssistance,
)
from app.services.talent.profile.label_tasks import TruncatedResponse, run_tasks
from app.services.talent.profile.semantics import (
    MAX_TOKENS,
    prepare_experience_semantics,
    resolve_talent_semantics,
    validate_experience_response,
)

_MAX_PARALLEL_REQUESTS = 4
_MAX_EXPERIENCE_BATCH_BYTES = 24 * 1024
_MAX_EXPERIENCE_BATCH_OUTPUT_TOKENS = 8192
_MAX_CONFLICT_PAIRS = 6
_MAX_ASSISTANCE_ITEMS = 20
_TASKS = ("experience", "conflicts")
_CONTACT_MASK = ResumeContactMask([])
_SENSITIVE_LINE = re.compile(
    r"(?:姓名|年龄|性别|民族|婚姻|出生日期|家庭住址|身份证)\s*[:：]"
)
_URL = re.compile(r"https?://[^\s，。；]+", re.IGNORECASE)
_WORK = "resume_work_experience"
_PROJECT = "resume_project_experience"
_COMPARABLE_FIELDS = {
    _WORK: ("responsibilities", "work_content", "work_achievements"),
    _PROJECT: ("responsibilities", "project_content", "project_achievements"),
}
_OUTCOME_FIELDS = {"work_achievements", "project_achievements"}
_CATALOG_LABELS = {
    "industry": "行业",
    "position": "岗位",
    "skill": "技能",
}
_MAPPING_REASONS = {
    "no_match": "词库暂无对应的启用词条。",
    "ambiguous_mapping": "词库匹配到多个有效词条。",
}
_PROVIDER_ERRORS = (
    httpx.HTTPError,
    MissingSetting,
    ValueError,
    TypeError,
    KeyError,
    IndexError,
)


class _ConflictDraft(ApiModel):
    pair_ref: str = Field(max_length=20)
    evidence_ids: list[str] = Field(min_length=2, max_length=2)


class _ConflictResponse(ApiModel):
    conflicts: list[_ConflictDraft] = Field(max_length=_MAX_CONFLICT_PAIRS)


@dataclass
class PortraitInference:
    semantics: dict
    grounded: dict
    assistance: ProfileAssistance


def _safe_text(value: str) -> str:
    text = "\n".join(
        line for line in value.splitlines() if not _SENSITIVE_LINE.search(line)
    )
    return mask_credential_identifiers(
        _CONTACT_MASK.text(_URL.sub("", text)) or ""
    ).strip()[:430]


def _display_value(row, field):
    raw = row.get("model_redactions", {}).get(field, row.get(field))
    return str(raw) if raw is not None else ""


def _event_key(row, table):
    """Match only strongly anchored events, not jobs with similar titles alone."""
    company_code = row.get("company_id")
    company = (
        str(company_code)
        if company_code
        else resume_lookup_key(row.get("company_name") or "")
    )
    title = resume_lookup_key(
        (
            row.get("position_concept_code")
            or row.get("position_title")
            or row.get("role_name")
            if table == _WORK
            else row.get("project_name")
        )
        or ""
    )
    start, end = row.get("start_date"), row.get("end_date")
    if (
        company
        and title
        and start
        and end
        and row.get("start_precision") in (2, 3)
        and row.get("end_precision") in (2, 3)
    ):
        return company, title, str(start)[:7], str(end)[:7]
    return None


def _conflict_evidence(frozen):
    """Send paired, potentially competing disclosures only."""
    revisions = {row["resume_id"]: row["revision"] for row in frozen["sources"]}
    primary = frozen["primary_resume_id"]
    pairs = {}
    proof = {}
    for table, fields in _COMPARABLE_FIELDS.items():
        events = defaultdict(list)
        for row in frozen["facts"].get(table, ()):
            resume = row["resume_id"]
            if resume not in revisions or (
                resume != primary and not row.get("supplement_id")
            ):
                continue
            if key := _event_key(row, table):
                events[key].append(row)
        for group in events.values():
            for left, right in combinations(group, 2):
                if left["resume_id"] == right["resume_id"]:
                    continue
                for field in fields:
                    values = [
                        _safe_text(_display_value(row, field)) for row in (left, right)
                    ]
                    keys = [resume_lookup_key(value) for value in values]
                    if not all(keys) or keys[0] in keys[1] or keys[1] in keys[0]:
                        continue
                    pair_ref = f"p{len(pairs) + 1}"
                    pair = {}
                    for index, row in enumerate((left, right)):
                        resume = row["resume_id"]
                        pair[f"{pair_ref}.e{index + 1}"] = AssistanceEvidence(
                            resume_id=str(resume),
                            revision=revisions[resume],
                            source_type=table,
                            record_id=str(row["id"]),
                            supplement_id=str(row["supplement_id"])
                            if row.get("supplement_id")
                            else None,
                            field=field,
                            snippet=values[index],
                        )
                    pairs[pair_ref] = {
                        "pairRef": pair_ref,
                        "field": field,
                        "evidence": [
                            {"id": key, "quote": ref.snippet}
                            for key, ref in pair.items()
                        ],
                    }
                    proof[pair_ref] = pair
                    if len(pairs) >= _MAX_CONFLICT_PAIRS:
                        return pairs, proof
    return pairs, proof


def _catalog_reviews(semantics):
    for episode in semantics["experiences"].values():
        for item in episode.get("unresolved", ()):
            if item.get("inferred") or not (
                reason := _MAPPING_REASONS.get(item["status"])
            ):
                continue
            label = _CATALOG_LABELS[item["catalog"]]
            term = item["lookupTerm"]
            yield AssistanceItem(
                task="experience",
                category="catalog_mapping",
                title=f"核对{label}词条 · {term}"[:96],
                detail=f"模型提名的{label}词条为「{term}」。{reason}请结合引文核对。",
                evidence=[
                    AssistanceEvidence.model_validate(
                        episode["source"]
                        | {key: clip[key] for key in ("field", "snippet", "location")}
                    )
                    for clip in item["evidence"]
                ],
            )


def request_payload(payload):
    """Serialize the exact provider input without synthetic whitespace."""
    return json.dumps(payload, ensure_ascii=False, separators=(",", ":"))


def _experience_batches(episodes):
    by_resume = defaultdict(dict)
    for key, episode in episodes.items():
        by_resume[episode["source"]["resumeId"]][key] = episode

    empty_size = len('{"experiences": []}')
    for resume_episodes in by_resume.values():
        batch = {}
        batch_size = empty_size
        for key, episode in resume_episodes.items():
            size = len(json.dumps(episode["input"], ensure_ascii=False).encode("utf-8"))
            if batch and batch_size + 2 + size > _MAX_EXPERIENCE_BATCH_BYTES:
                yield batch
                batch = {}
                batch_size = empty_size
            batch_size += size + (2 if batch else 0)
            batch[key] = episode
        yield batch


def _is_context_length_error(response: httpx.Response) -> bool:
    if response.status_code == 413:
        return True
    if response.status_code != 400:
        return False
    detail = response.text.casefold()
    return "context_length_exceeded" in detail or "range of input length" in detail


class ProfileAssistanceService:
    """Supplement only unresolved events and suggest reviews of paired evidence."""

    def __init__(self, settings: Settings, *, transport=None):
        self.settings = settings.model_copy(
            update={
                "dashscope_timeout_seconds": settings.talent_profile_model_timeout_seconds
            }
        )
        self.transport = transport
        self.model = settings.talent_profile_model
        self.prompt_versions = {
            task: sha256(read_prompt(task).encode()).hexdigest()[:16] for task in _TASKS
        }

    def signature(self):
        return {"model": self.model, "prompts": self.prompt_versions}

    def label_signature(self):
        if not (
            self.settings.talent_profile_model_enabled
            and self.settings.talent_profile_labels_model_enabled
        ):
            return None
        return sha256(read_prompt("labels").encode()).hexdigest()[:16]

    def generate_labels(self, frozen, *, previous=None):
        labels, tasks = run_tasks(frozen, self._request, previous=previous)
        # A repaired publication can contain work from different prompts.
        # Keep the provenance of already-complete runs unchanged.
        for key, run in tasks.items():
            if run.get("requests") and (
                not previous or previous[key]["status"] == "partial"
            ):
                run["prompt"] = self.label_signature()
        return labels, tasks

    def _request(self, task, payload, max_tokens):
        prompt = (
            label_prompt(payload["task"]) if task == "labels" else read_prompt(task)
        )
        with httpx.Client(
            transport=self.transport, trust_env=False, follow_redirects=False
        ) as http:
            raw, finish = BailianClient(self.settings, http).chat_json(
                [
                    {"role": "system", "content": prompt},
                    {
                        "role": "user",
                        "content": request_payload(payload),
                    },
                ],
                model=self.model,
                max_tokens=max_tokens,
                domain="talent",
                operation=task,
            )
        if finish == "length":
            raise TruncatedResponse("Model response exceeded the output budget")
        if not raw:
            raise ValueError("Incomplete model response")
        return raw

    def _experience_batch(self, episodes, *, retry_missing=True):
        try:
            raw = self._request(
                "experience",
                {"experiences": [episode["input"] for episode in episodes.values()]},
                min(MAX_TOKENS * len(episodes), _MAX_EXPERIENCE_BATCH_OUTPUT_TOKENS),
            )
            matched = validate_experience_response(raw, episodes, safe_text=_safe_text)
        except (TruncatedResponse, httpx.HTTPStatusError) as error:
            if isinstance(
                error, httpx.HTTPStatusError
            ) and not _is_context_length_error(error.response):
                return {}
            if len(episodes) == 1:
                return {}
            entries = list(episodes.items())
            middle = len(entries) // 2
            left = self._experience_batch(
                dict(entries[:middle]), retry_missing=retry_missing
            )
            right = self._experience_batch(
                dict(entries[middle:]), retry_missing=retry_missing
            )
            return left | right
        except _PROVIDER_ERRORS:
            return {}

        if retry_missing:
            missing = {
                key: episode for key, episode in episodes.items() if key not in matched
            }
            if missing:
                matched.update(self._experience_batch(missing, retry_missing=False))
        return matched

    def _conflicts(self, pairs, proof):
        try:
            raw = self._request("conflicts", {"pairs": list(pairs.values())}, 1200)
            response = _ConflictResponse.model_validate_json(raw)
        except _PROVIDER_ERRORS:
            return "unavailable", []
        suggestions = {}
        status = "completed"
        for item in response.conflicts:
            pair = proof.get(item.pair_ref, {})
            if not pair or set(item.evidence_ids) != pair.keys():
                status = "partial"
                continue
            evidence = list(pair.values())
            is_outcome = evidence[0].field in _OUTCOME_FIELDS
            suggestions[item.pair_ref] = AssistanceItem(
                task="conflicts",
                category="outcome_ownership" if is_outcome else "role_scope",
                title="核对同一经历的成果归属" if is_outcome else "核对同一经历的职责",
                detail="两份已采用的来源对同一经历给出可能冲突的说法，请核对引文。",
                evidence=evidence,
            )
        return status, list(suggestions.values())

    def _run(self, task, status):
        return AssistanceRun(
            task=task, status=status, prompt_version=self.prompt_versions[task]
        )

    def generate(self, frozen, occupation, engine):
        episodes = prepare_experience_semantics(
            frozen, occupation, safe_text=_safe_text, display_value=_display_value
        )
        pairs, proof = _conflict_evidence(frozen)
        matched = {}
        conflict_status, conflicts_found = "insufficient", []
        if episodes or pairs:
            with ThreadPoolExecutor(max_workers=_MAX_PARALLEL_REQUESTS) as pool:
                conflicts = (
                    pool.submit(self._conflicts, pairs, proof) if pairs else None
                )
                requests = [
                    pool.submit(self._experience_batch, batch)
                    for batch in _experience_batches(episodes)
                ]
                for request in requests:
                    matched.update(request.result())
                if conflicts is not None:
                    conflict_status, conflicts_found = conflicts.result()

        candidates, items = {}, []
        for key in episodes:
            if key in matched:
                status, proposed, observed = matched[key]
                candidates[key] = status, proposed
                items.extend(observed)

        semantics, grounded = resolve_talent_semantics(
            engine,
            episodes,
            candidates,
            model=self.model,
            prompt_version=self.prompt_versions["experience"],
        )
        unique = {}
        for item in (*conflicts_found, *items, *_catalog_reviews(semantics)):
            evidence_key = tuple(
                (ref.resume_id, ref.source_type, ref.record_id, ref.snippet)
                for ref in item.evidence
            )
            unique.setdefault(
                (item.task, item.category, item.detail, evidence_key), item
            )
        return PortraitInference(
            semantics=semantics,
            grounded=grounded,
            assistance=ProfileAssistance(
                model=self.model,
                runs=[
                    self._run("experience", semantics["status"]),
                    self._run("conflicts", conflict_status),
                ],
                items=list(unique.values())[:_MAX_ASSISTANCE_ITEMS],
            ),
        )
