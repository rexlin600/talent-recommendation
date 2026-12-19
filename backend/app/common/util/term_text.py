"""Keep a contiguous term from conversational text, without touching its evidence."""

import re

# Whole utterances only. Never delete characters inside a name (饿了么、哈啰、吧台).
_PAUSE = r"[\s，,、。.!！?？~～…；;]"
_INTRO = r"(?:就是说|那就是|就是|然后|其实|这个|那个|[嗯呃])"
_FILLERS = re.compile(
    rf"(?:{_PAUSE}|{_INTRO}|[额啊哦噢喔哎欸诶呀哇吧嘛吗么呢呐哟啦哈唉咯嗨]|"
    r"那么|比如说|对吧|是吧|的话|之类的|等等|的|了)+"
)
_LEADING = re.compile(rf"^(?:{_INTRO}{_PAUSE}*)+")
_BEFORE_NAME = re.compile(rf"(?:{_INTRO}\s*){{1,3}}$")
_QUESTION = re.compile(rf"吗{_PAUSE}*$")
_TRAILING = re.compile(rf"[啊呀哦噢嘛呐哟]+{_PAUSE}*$")
# “吧” can be part of a place or brand, “呢” can denote fabric. Only trim
# attached ambiguous particles after a technical token or an occupational ending.
_OCCUPATIONAL_END = re.compile(
    r"(?:^[a-zA-Z][a-zA-Z0-9+#. -]*|工程师|经理|主管|总监|专员|前台|开发|设计|运营|管理|分析|"
    r"维护|审核|盘点|处理|测试|编程|平台|系统|软件|工具|技能|经验)$"
)
_AMBIGUOUS_TAIL = re.compile(rf"[吧呢啦]+{_PAUSE}*$")


def is_filler(value: str) -> bool:
    """A pause without a word is not a term. Punctuation alone is handled elsewhere."""
    return bool(_FILLERS.fullmatch(value) and re.search(r"[\u3400-\u9fff]", value))


def is_question(value: str) -> bool:
    """The interrogative 吗 must not be stripped to produce an assertion."""
    return bool(_QUESTION.search(value))


def before_term(text: str) -> str:
    """Keep the original prefix offsets when reading a cue such as 熟练使用那个."""
    return _BEFORE_NAME.sub("", text)


def term_text(value: str) -> str:
    """Trim only the outer edges of a proposed name, never a whole source sentence."""
    value = value.strip()
    if is_filler(value) or is_question(value):
        return ""
    name = _LEADING.sub("", value)
    name = _TRAILING.sub("", name).rstrip()
    if tail := _AMBIGUOUS_TAIL.search(name):
        stem = name[: tail.start()]
        if stem.endswith(" ") or _OCCUPATIONAL_END.search(stem):
            name = stem.rstrip()
    return "" if name != value and is_filler(name) else name
