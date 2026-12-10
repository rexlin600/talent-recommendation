"""Assemble interview rounds and link each interviewer to the original round."""

import re

from app.common.enums.job_enums import InterviewMode

from .evidence import ParseState
from .values import ITEM_SEPARATOR, archive_text, compact_text, split_terms

_INTERVIEW_MODES = {
    "现场": InterviewMode.ON_SITE,
    "线下": InterviewMode.ON_SITE,
    "视频": InterviewMode.VIDEO,
    "电话": InterviewMode.PHONE,
}


def _rounds_from_prose(state: ParseState) -> dict[int, dict]:
    interview_rounds = {}
    for key in tuple(state.by_field):
        if not re.fullmatch(r"interview_[0-9]+", key) or not (
            item := state.collect(key)
        ):
            continue
        number = int(key.removeprefix("interview_"))
        if not number:
            state.review(key, "面试轮次须从 1 起。")
            continue
        if not (notes := archive_text(item.value)):
            continue
        row = {"round_no": number, "notes": notes}
        text = compact_text(notes)
        modes = {
            int(code) for marker, code in _INTERVIEW_MODES.items() if marker in text
        }
        if len(modes) == 1:
            row["mode"] = modes.pop()
        elif len(modes) > 1:
            state.review(key, "面试方式不唯一，请核对。")
        if re.search(r"当天反馈|当日反馈", text):
            row["feedback_days"] = 0
        elif feedback := re.search(r"([0-9]{1,4})[天日](?:内)?反馈", text):
            row["feedback_days"] = int(feedback[1])
        interview_rounds[number] = row
    return interview_rounds


def _rounds_from_form(
    state: ParseState,
) -> tuple[dict[int, dict], dict[int, list[str]]]:
    form_rounds = {}
    round_contacts = {}
    for key in tuple(state.by_field):
        if not key.startswith("form_interview_") or not (item := state.collect(key)):
            continue
        number, field_name = key.removeprefix("form_interview_").split("_", 1)
        round_no = int(number)
        row = form_rounds.setdefault(round_no, {"round_no": round_no})
        if field_name == "mode":
            text = compact_text(item.value).removesuffix("面试")
            if mode := _INTERVIEW_MODES.get(text):
                row["mode"] = int(mode)
            elif value := archive_text(item.value, 300):
                row["notes"] = f"面试形式：{value}"
        elif field_name == "feedback":
            text = compact_text(item.value)
            if text in {"当天", "当日", "立即", "当天反馈", "当日反馈"}:
                row["feedback_days"] = 0
            elif match := re.fullmatch(r"([0-9]{1,4})(?:天|日)(?:内)?(?:反馈)?", text):
                row["feedback_days"] = int(match[1])
            elif text and (value := archive_text(item.value)):
                row["notes"] = "\n".join(
                    filter(None, (row.get("notes"), f"反馈周期：{value}"))
                )
        elif field_name == "notes":
            if value := archive_text(item.value):
                row["notes"] = archive_text(
                    "\n".join(filter(None, (row.get("notes"), value)))
                )
        elif field_name == "contact_name":
            if names := split_terms(item.value, ITEM_SEPARATOR, 10, 128, unique=True):
                round_contacts[round_no] = names
        else:
            limit = {
                "interviewer_role": 128,
                "schedule_text": 300,
                "location_text": 300,
            }.get(field_name)
            state.set_text(field_name, item, limit, row)
    return form_rounds, round_contacts


def add_interviews_and_contacts(state: ParseState) -> None:
    interview_rounds = _rounds_from_prose(state)
    form_rounds, round_contacts = _rounds_from_form(state)
    # Structured form values take precedence for the same round.
    for number, illustrated in form_rounds.items():
        interview_rounds[number] = {**interview_rounds.get(number, {}), **illustrated}
    if (item := state.collect("interview_process")) and (
        text := archive_text(item.value)
    ):
        interview_rounds[0] = {"round_no": 0, "process_summary": text}
    if interview_rounds:
        state.details["job_interview"] = [
            interview_rounds[number] for number in sorted(interview_rounds)
        ]
    _add_contacts(state, form_rounds, round_contacts)


def _add_contacts(
    state: ParseState,
    form_rounds: dict[int, dict],
    round_contacts: dict[int, list[str]],
) -> None:
    public_contacts: dict[int, dict] = {}
    for item in state.observations:
        prefix = "form_client_contact_"
        if item.field.startswith(prefix):
            name = item.field.removeprefix(prefix)
            values = public_contacts.setdefault(item.line, {"contact_type": 1})
            state.set_text(name, item, 500 if name == "notes" else 128, values)
    contacts = [row for row in public_contacts.values() if row.get("name")]
    if item := state.collect("contact_name"):
        contact = {"contact_type": 3}
        state.set_text("name", item, 128, contact)
        for key, field, limit in (
            ("contact_department", "department", 128),
            ("contact_role", "role_name", 128),
            ("contact_notes", "notes", 500),
        ):
            state.set_text(field, state.collect(key), limit, contact)
        if contact.get("name"):
            contacts.append(contact)
    for round_no, names in sorted(round_contacts.items()):
        contacts.extend(
            {
                "contact_type": 2,
                "interview_round_no": round_no,
                "name": name,
                "role_name": form_rounds[round_no].get("interviewer_role"),
            }
            for name in names
        )
    if contacts:
        if len(contacts) > 100:
            state.review(
                "recruiting_contacts", "只生成前 100 个联系人，请对照原文核对。"
            )
        state.details["job_contact"] = [
            {"sort_order": index, **row} for index, row in enumerate(contacts[:100], 1)
        ]
