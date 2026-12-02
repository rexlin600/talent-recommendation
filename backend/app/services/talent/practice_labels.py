"""Read explicitly named activities in structured experience descriptions."""

import re

# Résumé editors and document converters preserve these list/paragraph boundaries.
_ENTRY = re.compile(
    r"(?:^|[\n；;。])\s*(?:[•●◆\-]|[（(]?[0-9]{1,2}[、.．)）])?\s*"
    r"(?P<label>[\u3400-\u9fffA-Za-z]{3,18})\s*[:：]\s*"
    r"(?P<action>[^\n；;。]{4,})"
)
# A label names a practice. Generic section titles such as 工作内容 do not.
_ACTIVITY = re.compile(
    r"管理|优化|测试|制定|策划|统筹|谈判|审[查核]|结算|运营|协调|撰写|规划|"
    r"验收|整理|支持|安排|联调|排查|跟进|筛选|拓展|搭建|设计|开发|分析|"
    r"实施|维护|培训|采购|核算|沟通|调试|研发|验证|监测|推广|接待"
)
_NEGATED = re.compile(
    r"未(?:曾|能|负责|参与|掌握)|暂无|不(?:负责|涉及|熟悉|会)|无需|待学习"
)


def practice_labels(value: str | None) -> list[tuple[str, str]]:
    """Return a label only alongside the action that the source actually describes."""
    results = []
    for match in _ENTRY.finditer(value or ""):
        label, action = match.group("label", "action")
        if (
            label.endswith(("部分", "部分工作", "工作内容", "相关工作"))
            or not _ACTIVITY.search(label)
            or _NEGATED.search(label + action[:12])
        ):
            continue
        quote = match.group().lstrip("\n；;。 ").strip()
        results.append((label, quote[:500]))
    return results
