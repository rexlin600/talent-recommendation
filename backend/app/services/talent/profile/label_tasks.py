"""Evidence-bound label extraction. Never reuse an ordinal against a different source."""

import json
from collections import Counter, defaultdict
from concurrent.futures import ThreadPoolExecutor
from hashlib import sha256
from time import monotonic

import httpx

from app.common.util.resume_disclosures import literal_span
from app.exception.errors import MissingSetting
from app.services.talent.profile.dimensions import PROJECT, WORK
from app.services.talent.profile.labels import Label, clips, extracted_label

TASKS = {
    "business": ("business", "customer", "channel"),
    "skills": ("tool", "method", "skill"),
}
# The output, rather than the provider's input window, is the limiting factor.
_MAX_EPISODES = 3
_MAX_CHARS = 320
_MAX_CLIPS = 12
_MAX_CALLS = 32
_MAX_SECONDS = 80
_MAX_SPLITS = 3


class TruncatedResponse(ValueError):
    """The provider stopped at its output limit."""


def evidence_layout(frozen):
    # Bind the local r/e ordinals to the exact ordered, adopted, masked excerpts.
    # Do not persist another copy of their text.
    digest = sha256()
    for clip in clips(frozen):
        digest.update(
            json.dumps(
                (clip.scope, clip.field, clip.text, clip.snapshot_id, clip.restored),
                ensure_ascii=False,
            ).encode()
        )
    return digest.hexdigest()


def task_groups(frozen):
    # Number the full source first, including context. A retry for r9 must never
    # renumber it r1, even when it is the only episode in the request.
    groups = defaultdict(dict)
    refs = {}
    for i, clip in enumerate(clips(frozen)):
        key = refs.setdefault(clip.scope, f"r{len(refs) + 1}")
        groups[key][f"e{i + 1}"] = clip
    groups = {
        key: group
        for key, group in groups.items()
        if any(
            clip.field not in {"industry_name", "position_title", "skill_name"}
            for clip in group.values()
        )
        or next(iter(group.values())).field == "skill_name"
    }
    experiences = {
        key: group
        for key, group in groups.items()
        if next(iter(group.values())).table in (WORK, PROJECT)
    }
    skill_groups = (
        groups
        if any(
            next(iter(group.values())).field != "skill_name"
            for group in groups.values()
        )
        else {}
    )
    return {"business": experiences, "skills": skill_groups}


def _batches(groups, *, by_resume):
    batch, chars, count, resume = {}, 0, 0, None
    for key, group in groups.items():
        current = next(iter(group.values())).resume
        length = sum(len(c.text) for c in group.values())
        # Prefer whole episodes. Very long episodes can span several requests.
        if batch and (
            (by_resume and current != resume)
            or len(batch) >= _MAX_EPISODES
            or chars + length > _MAX_CHARS
            or count + len(group) > _MAX_CLIPS
        ):
            yield batch
            batch, chars, count = {}, 0, 0
        resume = current
        for ref, clip in group.items():
            if batch and (chars + len(clip.text) > _MAX_CHARS or count >= _MAX_CLIPS):
                yield batch
                batch, chars, count = {}, 0, 0
            batch.setdefault(key, {})[ref] = clip
            chars += len(clip.text)
            count += 1
    if batch:
        yield batch


def _split(batch):
    # Isolate unrelated episodes before cutting a long episode at clip boundaries.
    key, entries = next(iter(batch.items()))
    rows = list(batch.items() if len(batch) > 1 else entries.items())
    if len(rows) < 2:
        return []
    mid = len(rows) // 2
    halves = [dict(rows[:mid]), dict(rows[mid:])]
    return halves if len(batch) > 1 else [{key: half} for half in halves]


def _item(item):
    if isinstance(item, dict):  # Compatible with the original reply format.
        item = [item.get(k) for k in ("evidenceId", "kind", "rawTerm", "polarity")]
    if (
        isinstance(item, list)
        and len(item) == 4
        and all(isinstance(v, str) for v in item)
    ):
        return item
    return None


def _validate(raw, task, batch, *, excerpt=None):
    results = json.loads(raw)
    # Some providers omit the envelope. Preserve the exact same item checks.
    # An unscoped list can only belong to a single requested group when every
    # item explicitly cites a clip in it. A bare [] never proves completion.
    if isinstance(results, dict) and set(results) == {"items"}:
        results = results["items"]
    if (
        isinstance(results, dict)
        and "episodeRef" in results
        and "episodes" not in results
    ):
        results = [results]
    if isinstance(results, list) and results:
        if all(isinstance(row, dict) and "episodeRef" in row for row in results):
            results = {"episodes": results}
        elif len(batch) == 1:
            key = next(iter(batch))
            if all(
                (parsed := _item(row)) and parsed[0] in batch[key] for row in results
            ):
                results = {"episodes": [{"episodeRef": key, "items": results}]}
    if not isinstance(results, dict) or not isinstance(results.get("episodes"), list):
        raise TypeError("Missing label episodes")
    good = {}
    seen = set()
    for episode in results["episodes"]:
        if not isinstance(episode, dict):
            continue
        key = episode.get("episodeRef")
        if not isinstance(key, str) or key not in batch:
            continue
        if key in seen:
            good.pop(key, None)
            continue
        seen.add(key)
        items = episode.get("items")
        if not isinstance(items, list) or len(items) > 32:
            continue
        values, scoped = [], False
        for raw_item in items:
            item = _item(raw_item)
            if item is None:
                break
            ref, kind, name, polarity = item
            if kind not in TASKS[task] or ref not in batch[key]:
                continue
            # A reply containing only invented or misattributed words is
            # not an empty answer. Keep that episode eligible for repair.
            name = name.strip()
            clip = batch[key][ref]
            if not name or literal_span(excerpt or clip.text, name) is None:
                continue
            if polarity == "negative":
                scoped = True
                continue
            if polarity != "positive":
                continue
            scoped = True
            proposal = Label(clip, kind, name, method="LLM")
            if label := extracted_label(proposal):
                values.append(label)
        else:
            if not items or scoped:
                good[key] = values
    return good


def _payload(task, batch):
    return {
        "task": task,
        "allowedKinds": list(TASKS[task]),
        "episodes": [
            {
                "episodeRef": key,
                "evidence": [
                    {"id": ref, "field": clip.field, "text": clip.text}
                    for ref, clip in entries.items()
                ],
            }
            for key, entries in batch.items()
        ],
    }


def _request(task, batch, request, *, excerpt=None):
    try:
        payload = _payload(task, batch)
        if excerpt is not None:
            (episode,) = payload["episodes"]
            (evidence,) = episode["evidence"]
            evidence["text"] = excerpt
        raw = request("labels", payload, 4096)
        good = _validate(raw, task, batch, excerpt=excerpt)
        return good, None if len(good) == len(batch) else "missing_episode"
    except httpx.TimeoutException:
        return {}, "timeout"
    except TruncatedResponse:
        return {}, "truncated"
    except httpx.HTTPStatusError as exc:
        return {}, f"http_{exc.response.status_code}"
    except httpx.HTTPError:
        return {}, "transport"
    except MissingSetting:
        return {}, "configuration"
    except json.JSONDecodeError:
        return {}, "invalid_json"
    except (
        ValueError,
        TypeError,
        KeyError,
        IndexError,
        AttributeError,
        RecursionError,
    ):
        return {}, "invalid_response"


def _distinct(groups):
    """One exact quote per episode. Never collapse separate jobs or title context."""
    unique, copies = {}, defaultdict(list)
    for key, entries in groups.items():
        seen = {}
        unique[key] = {}
        for ref, clip in entries.items():
            if clip.field not in {"industry_name", "position_title", "skill_name"}:
                first = seen.setdefault(clip.text, ref)
                if first != ref:
                    copies[first].append(ref)
                    continue
            unique[key][ref] = clip
    return unique, copies


def _windows(clip):
    # clips() caps the source at 420 characters. A 40-character overlap
    # preserves a maximum-length term even when a line has no punctuation.
    mid = len(clip.text) // 2
    return clip.text[: mid + 20], clip.text[mid - 20 :]


def _pass(task, groups, request, previous=None):
    if previous is not None and previous["status"] != "partial":
        return [], previous
    remaining = {key: dict(group) for key, group in groups.items()}
    if previous is not None:
        # Older publications only knew which r-IDs failed. New ones can
        # narrow a second repair to the outstanding clips of that episode.
        for key in list(remaining):
            if key not in previous["missing"]:
                del remaining[key]
            elif refs := previous.get("missingEvidence", {}).get(key):
                remaining[key] = {
                    ref: clip for ref, clip in groups[key].items() if ref in refs
                }
    results, errors = [], Counter()
    calls = answered = 0
    deadline = monotonic() + _MAX_SECONDS
    requested = len(remaining)
    input_count = sum(map(len, remaining.values()))
    unique, copies = _distinct(remaining)
    windows = {}

    def collect(batch, depth=0, retry=True, window=None):
        nonlocal calls, answered
        if calls >= _MAX_CALLS or monotonic() >= deadline:
            errors["budget"] += 1
            return
        calls += 1
        excerpt = window[1] if window else None
        good, error = _request(task, batch, request, excerpt=excerpt)
        # An explicit empty answer still covers this part, including when
        # the other half of the same evidence is outstanding.
        answered += len(good)
        for key, items in good.items():
            results.extend(items)
            for ref in batch[key]:
                if window:
                    windows[ref].remove(window[0])
                    if windows[ref]:
                        continue
                    del windows[ref]
                remaining[key].pop(ref)
                for copy in copies[ref]:
                    remaining[key].pop(copy)
        if not error:
            return
        errors[error] += 1
        if error in {"configuration", "http_401", "http_403"}:
            return
        pending = {key: entries for key, entries in batch.items() if key not in good}
        if depth < _MAX_SPLITS and error in {
            "timeout",
            "truncated",
            "invalid_json",
            "http_413",
            "missing_episode",
        }:
            halves = _split(pending) if not good else []
            if halves:
                for part in halves:
                    collect(part, depth + 1)
                return
        if retry:
            collect(pending, depth, retry=False, window=window)

    # A long single clip is isolated by _batches. Keep one original proof
    # and only mark it complete after both windows have been accounted for.
    for batch in _batches(unique, by_resume=task != "skills"):
        first_group = next(iter(batch.values()))
        ref, clip = next(iter(first_group.items()))
        if len(clip.text) <= _MAX_CHARS:
            collect(batch)
            continue
        parts = _windows(clip)
        pending = (previous or {}).get("missingWindows", {}).get(ref, [0, 1])
        windows[ref] = list(pending)
        for n in pending:
            collect(batch, window=(n, parts[n]))
    missing = {key: sorted(entries) for key, entries in remaining.items() if entries}
    return results, {
        "status": "partial" if missing else ("completed" if groups else "insufficient"),
        "missing": sorted(missing),
        "missingEvidence": missing,
        "missingWindows": windows,
        "requested": requested,
        "inputClips": input_count,
        "duplicateClips": sum(map(len, copies.values())),
        "requests": calls,
        "answeredParts": answered,
        "errors": dict(errors),
        "accepted": len({label.key for label in results}),
    }


def validate_previous(groups, previous):
    if not isinstance(previous, dict) or set(previous) != set(TASKS):
        return False
    for task, group in groups.items():
        row = previous[task]
        if not isinstance(row, dict):
            return False
        missing = row.get("missing", [])
        if (
            not isinstance(missing, list)
            or not all(isinstance(k, str) and k in group for k in missing)
            or len(set(missing)) != len(missing)
        ):
            return False
        expected = "partial" if missing else ("completed" if group else "insufficient")
        if row.get("status") != expected:
            return False
        if "missingEvidence" not in row and "missingWindows" not in row:
            continue  # Original per-episode publications.
        detail = row.get("missingEvidence")
        if not isinstance(detail, dict) or set(detail) != set(missing):
            return False
        for key, refs in detail.items():
            if (
                not isinstance(refs, list)
                or not refs
                or not all(isinstance(ref, str) and ref in group[key] for ref in refs)
                or len(set(refs)) != len(refs)
            ):
                return False
        windows = row.get("missingWindows", {})
        if not isinstance(windows, dict):
            return False
        if not windows:
            continue
        # A duplicate field consumes its first occurrence's window. Never
        # silently attribute an independent checkpoint to the duplicate.
        unique, _ = _distinct(
            {
                key: {ref: clip for ref, clip in group[key].items() if ref in refs}
                for key, refs in detail.items()
            }
        )
        long_refs = {
            ref
            for entries in unique.values()
            for ref, clip in entries.items()
            if len(clip.text) > _MAX_CHARS
        }
        for ref, parts in windows.items():
            if (
                ref not in long_refs
                or not isinstance(parts, list)
                or any(type(n) is not int for n in parts)
                or parts not in ([0], [1], [0, 1])
            ):
                return False
    return True


def run_tasks(frozen, request, *, previous=None):
    groups = task_groups(frozen)
    if previous is not None and not validate_previous(groups, previous):
        raise ValueError("Incompatible label coverage for this source")
    results, statuses = [], {}
    with ThreadPoolExecutor(max_workers=len(TASKS)) as pool:
        calls = {
            task: pool.submit(
                _pass, task, groups[task], request, previous and previous[task]
            )
            for task in TASKS
        }
        for task, future in calls.items():
            selected, statuses[task] = future.result()
            results.extend(selected)
    return results, statuses
