"""One document of source excerpts per adopted work or project record."""

from app.services.search.semantic_content import Item, Passage, clean, sentences


def _tasks(unit, field):
    for i, value in enumerate(unit.get(field) or ()):
        for line in sentences(value, personal=True):
            yield Item(line, f"{field}[{i}]")


def _context(unit):
    # Industry normalization can add labels to context. Only keep the
    # original channels/scenes and project stack after a personal task.
    direct = {
        ref["path"]
        for ref in unit.get("source_refs", ())
        if not ref.get("relationship")
    }
    for i, value in enumerate(unit.get("context", ())):
        path = f"context[{i}]"
        if path in direct and (label := clean(value)):
            yield Item(label, path)
    if unit["kind"] == "project" and "environment" in direct:
        for value in unit.get("environment", ()):
            if label := clean(value):
                yield Item(label, "environment")


def passage(unit):
    fields = (
        ("role",)
        if unit["kind"] == "project"
        else ("position", "role", "function_name")
    )
    headings = (Item(clean(unit.get(key)), key) for key in fields)
    result = Passage(
        headings, [_tasks(unit, "activities"), _tasks(unit, "outcomes")], _context(unit)
    )
    result.add_activities(("activities[", "outcomes["))
    return result


def render(unit):
    return passage(unit).text()
