"""Hiring categories; parent_code alone expresses the language hierarchy.

This roster defines the initial recruiting grouping, not linguistic status.
Use the internal kind for lookup-only terms independently of the display tag.
"""

MAJOR = {'LAXSMVVMEZIV': '汉语', 'LAYLDSXLBJHP': '普通话', 'LAUMRJEPU63D': '英语', 'LA7P2F62A7IJ': '日语', 'LAQWFJAFR53G': '韩语', 'LA5NDMJFK7Z2': '法语', 'LAPMLRENLU5E': '德语', 'LAF7LFCJSZCV': '俄语', 'LA3BB37Q3AHZ': '西班牙语', 'LAE7L2U2WO6B': '阿拉伯语', 'LAJ5475EU6V7': '葡萄牙语'}

DIALECT_KINDS = ("方言", "方言区", "地区称谓")
LANGUAGE_TAGS = ("大语种", "小语种", "方言", "标准语")
SEARCH_ALIASES = {"LAYLDSXLBJHP": ("汉语",)}


def recruitment_tags(code, kind):
    if kind in DIALECT_KINDS:
        return ["方言"]
    tags = ["大语种" if code in MAJOR else "小语种"]
    return ["标准语"] if kind == "标准语" else tags


def normalize_language_tags(values):
    if len(values) != 1 or values[0] not in LANGUAGE_TAGS:
        raise ValueError("请选择一个语种标签")
    return list(values)
