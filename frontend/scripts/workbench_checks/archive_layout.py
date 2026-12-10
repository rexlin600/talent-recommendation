"""Layout contracts shared by résumé and talent archive views."""

from playwright.sync_api import Locator, expect

INTENT_FIELDS = (
    ("expectedCity", "期望城市"),
    ("salaryText", "期望薪资"),
    ("noticePeriodDays", "到岗时间"),
    ("expectedIndustry", "期望行业"),
    ("expectedTitle", "期望岗位"),
)
PORTRAIT_CHAPTERS = [
    "教育经历",
    "求职意向",
    "行业与企业",
    "岗位与职能",
    "经历与项目",
    "证书与语言",
    "技能与方法",
    "风险提示",
]


def has_target_fill(locator: Locator) -> bool:
    return locator.evaluate(
        "node => !['transparent', 'rgba(0, 0, 0, 0)'].includes(getComputedStyle(node).backgroundColor)"
    )


def expect_portrait_chapters(drawer: Locator) -> None:
    navigation = drawer.get_by_role("navigation", name="人才画像目录", exact=True)
    expect(navigation).to_be_visible()
    expect(navigation.get_by_role("button")).to_have_count(len(PORTRAIT_CHAPTERS))
    for index, chapter in enumerate(PORTRAIT_CHAPTERS):
        expect(navigation.get_by_role("button").nth(index)).to_contain_text(chapter)
    expect(drawer.locator(".portrait-chapter > header > h3")).to_have_text(
        PORTRAIT_CHAPTERS
    )


def _check_intent_group(group: Locator, fields: tuple[tuple[str, str], ...]) -> None:
    expect(group.locator("dt")).to_have_text([label for _, label in fields])
    cells = group.locator("[data-field-key]")
    assert cells.evaluate_all("cells => cells.map(cell => cell.dataset.fieldKey)") == [
        key for key, _ in fields
    ]
    assert not has_target_fill(group), (
        "Intent groups should have a transparent background."
    )
    assert cells.evaluate_all("""cells => cells.every(cell => {
        const label = cell.querySelector("dt");
        const value = cell.querySelector("dd");
        const labelBox = label.getBoundingClientRect();
        const valueBox = value.getBoundingClientRect();
        return labelBox.right <= valueBox.left + 1
            && labelBox.bottom > valueBox.top && valueBox.bottom > labelBox.top
            && labelBox.width > 0 && valueBox.width > 0
            && parseFloat(getComputedStyle(label).fontSize) < parseFloat(getComputedStyle(value).fontSize);
    })"""), "Every intent field should have a smaller label to the left of its value."
    assert cells.evaluate_all("""cells => {
        const list = cells[0].closest(".talent-intents");
        const width = parseFloat(getComputedStyle(list).inlineSize);
        const columns = width > 540 ? cells.length : width > 350 ? 2 : 1;
        const boxes = cells.map(cell => cell.getBoundingClientRect());
        return boxes.slice(1).every((box, index) => {
            const previous = boxes[index];
            if ((index + 1) % columns === 0) return previous.bottom <= box.top + 1;
            return Math.abs(previous.top - box.top) <= 1 && previous.right <= box.left + 1;
        });
    }"""), (
        "Intent pairs should flow left to right and wrap between pairs on narrow panels."
    )


def check_intent_presentation(row: Locator) -> None:
    primary = row.locator(".talent-intent-primary")
    secondary = row.locator(".talent-intent-secondary")
    for group, fields in ((primary, INTENT_FIELDS[:3]), (secondary, INTENT_FIELDS[3:])):
        _check_intent_group(group, fields)
    primary_box, secondary_box = primary.bounding_box(), secondary.bounding_box()
    assert primary_box and secondary_box
    assert primary_box["y"] + primary_box["height"] <= secondary_box["y"] + 1
    assert not has_target_fill(row), "Intent rows should have a transparent background."
