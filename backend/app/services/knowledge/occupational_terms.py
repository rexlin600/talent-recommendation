"""Normalise occupational spellings without changing their source or ownership."""

import re

from app.common.util.resume_text_util import resume_lookup_key as key

_INTENT = re.compile(r"^\s*[\[【]([^】\]]{2,20})[】\]]\s*(.+)$")
_LOCATION = re.compile(
    r"^(.{2,40}?)(?:\s*[-—·]\s*([㐀-鿿]{2,14})|[（(]([㐀-鿿]{2,14})[)）])$"
)
_SEPARATORS = re.compile(r"[、，,；;｜|\n]+")
_SKILL_TYPES = {"SKILL", "METHOD", "TOOL"}
# Source platforms compress parallel directions. Only expand a part when the
# ENTIRE alternative group is present. These aren't global catalog aliases.
_INDUSTRY_GROUPS = {
    "农/林/牧/渔": {"农": "农业", "林": "林业", "牧": "畜牧业", "渔": "渔业"},
    "汽车4s店/经销商": {"经销商": "汽车经销商"},
    "网络/信息安全": {"网络": "网络安全"},
    "培训/辅导服务": {"培训": "培训服务", "辅导服务": "辅导培训"},
    "医药批发/零售": {"零售": "药品零售"},
    "医疗设备/器械": {"器械": "医疗器械"},
    "休闲/娱乐": {"休闲": "休闲娱乐"},
    "电力/水利/热力/燃气": {"热力": "热力生产与供应", "燃气": "燃气生产与供应"},
}
_SCOPED_WORDS = {word for members in _INDUSTRY_GROUPS.values() for word in members}
_INDUSTRY_NAME = re.compile(
    r"[㐀-鿿]{1,14}(?:服务|能源|批发|制造|机械|设备|检测|安装|软件|硬件|材料|消费品|零售|传媒|物流|教育|产业)"
)


def industry_context(raw, word):
    """A repeated spelling in several unrelated groups must remain ambiguous."""
    meanings = set()
    for group in _SEPARATORS.split(raw or ""):
        clause = key(re.sub(r"\s*/\s*", "/", group.strip()))
        if word in clause.split("/"):
            meanings.add(_INDUSTRY_GROUPS.get(clause, {}).get(word, word))
    return next(iter(meanings)) if len(meanings) == 1 and word not in meanings else ""


_SECTOR_PREFIX = re.compile(
    r"^(?P<retail>连锁超市|超市|商超|便利店|百货|零售)|^(?P<food>餐饮|餐厅|饭店)|"
    r"^(?P<hotel>酒店|宾馆)|^(?P<building>建筑|土建)|^(?P<property>房地产|地产)|"
    r"^(?P<vehicle>汽车|汽修)|^(?P<medical>医疗|医院)|^(?P<bank>银行)|"
    r"^(?P<insurance>保险)|^(?P<logistics>物流|快递)"
)


def neutral_service_role(label):
    """Keep the business setting in the source. Only normalize an intact role."""
    prefix = _SECTOR_PREFIX.match(label)
    if prefix and (role := label[prefix.end() :]) in {
        "收银员",
        "理货员",
        "营业员",
        "接待员",
        "服务员",
        "前台接待员",
        "导购员",
    }:
        return role
    return None


def scoped_position_alias(spelling, target):
    """A partial name in a combined label cannot add a sector to a search hint."""
    word, name = key(spelling), key(target)
    return (
        "/" in name
        and word in name.split("/")
        and not _SECTOR_PREFIX.match(word)
        and any(_SECTOR_PREFIX.match(part) for part in name.split("/"))
    )


def adds_scope(catalog, original, target):
    """Reject a fuzzy option that adds a specialty or duty to a shorter name.

    Only use this after resolving approved names, aliases and explicit group
    expansions. Search can still use the original text as a clue.
    """
    word, name = key(original).replace(" ", ""), key(target).replace(" ", "")
    if not word or not name or word == name:
        return False
    if catalog == "skill":
        # An acronym may name a tool. It cannot establish a particular use of it.
        if (
            word.isascii()
            and re.search(r"[㐀-鿿]", name)
            and re.search(
                r"设计|制作|开发|复盘|管理|运营|应用|投放|剪辑|编辑|绘图|建模|实操",
                name,
            )
        ):
            return True
        if word in name:
            return not re.fullmatch(
                r"(?:使用|利用|运用)?"
                + re.escape(word)
                + r"(?:能力|经验|工具|软件|技能|方法|操作)?",
                name,
            )
        # One action does not authorize a second coordinated duty.
        if (
            len(name) > len(word)
            and re.search(r"与|及|和", name)
            and not re.search(r"与|及|和", word)
        ):
            return bool(
                set(name).intersection(word)
                and any(
                    x in name and x not in word
                    for x in (
                        "培训",
                        "督导",
                        "邀约",
                        "开发",
                        "制作",
                        "审批",
                        "研究",
                        "管理",
                        "执行",
                    )
                )
            )
    elif catalog == "industry" and word in name:
        return word not in name.split("/") and name not in (
            word + "业",
            word + "行业",
            word + "服务",
        )
    elif catalog == "major" and word in name:
        return name not in (word + "学", word + "技术", word + "专业")
    elif catalog == "position":
        source = _SECTOR_PREFIX.match(word)
        destination = _SECTOR_PREFIX.match(name)
        if source and destination and source.lastgroup != destination.lastgroup:
            return True
        if "/" in name:
            return False
        return any(
            level in name and level not in word
            for level in ("总监", "主管", "组长", "高级", "资深", "总经理", "负责人")
        )
    return False


def repeated_sector(label, rows):
    """An intention can corroborate a public industry name, never work experience."""
    return bool(
        _INDUSTRY_NAME.fullmatch(label)
        and not re.search(
            "求职|增值|综合|其他|相关|要求|不限|个人|业务|本人|招聘", label
        )
        and len(
            {
                r.independent
                for r in rows
                if r.source == "resume"
                and r.path.startswith("intents.")
                and ".expectedIndustryConceptCode" in r.path
            }
        )
        >= 2
    )


def revisit_sector(label, path, note):
    """Only revisit the structured sources for which new evidence is now usable."""
    return (
        (
            path.startswith(("intents.", "job.basic.industry_name."))
            and note == "原文有否定或归属冲突"
        )
        or path.startswith("intents.")
        and (key(label) in _SCOPED_WORDS or bool(_INDUSTRY_NAME.fullmatch(label)))
    )


_NO_CONCEPT = re.compile(
    r"^(?:本人|我们|能够|具有|具备|善于|擅长|负责|配合|协助|使用|熟悉|掌握|熟练|参与|根据|制定并|完成|公司|日常|其他|其它)"
    r"|[，,、；;：:。！？]|(?:及其|以及|等等|的能力|相关工作|工作内容|等工作|及其他|证书|资格证|从业证|驾照|驾驶证|建造师|上岗证)"
    r"|(?:^|[一二三四五六七八九十\d])级(?:证|职称)|[\d]{4}年|[一二三四五六七八九十\d]+年以上"
    r"|^.{1,6}(?:有限公司|公司|集团|大学|学校|学院)$"
)
_NOT_SKILL = re.compile(
    r"^.{0,16}(?:专员|经理|总监|主管|组长|店长|工程师|设计师|保育员|销售员|业务员|操作员|服务员|管理员|咨询师|分析师|会计师)$"
    r"|^(?:住房)?公积金$|^(?:社保|五险一金|五险|福利待遇|年终奖)$"
)
_GENERIC_SKILLS = frozenset(
    [
        "软件",
        "系统",
        "业务",
        "电脑",
        "项目",
        "产品",
        "岗位",
        "意愿",
        "技能",
        "其它",
        "其他",
        "个人",
        "负责",
        "要求",
        "相关",
        "综合",
        "专业能力",
        "工作能力",
        "业务能力",
        "基本技能",
        "技术能力",
        "相关经验",
        "工作经验",
        "业务流程",
        "软件操作",
    ]
)


def publishable_skill(label):
    """A draft or a mention may be useful evidence without being a reusable skill."""
    return bool(
        1 < len(key(label)) <= 48
        and key(label) not in _GENERIC_SKILLS
        and not _NO_CONCEPT.search(label)
        and not _NOT_SKILL.search(label.strip())
        and not re.fullmatch(r"[\d./_+\- ()年月日]+", label)
        and len(re.findall("[㐀-鿿]", label)) <= 12
    )


def role_label(text, *, intent=False, cities=(), workplace=None):
    """Strip presentation-only locations, never a free-text role or a specialty."""
    value = (text or "").strip()
    if intent:
        match = _INTENT.fullmatch(value)
        if match and key(match[1]) in cities:
            value = match[2].strip().rstrip("|｜").strip()
            value = re.sub(r"\s+(?:全职|兼职|实习){1,3}$", "", value).strip()
    if workplace and (m := _LOCATION.fullmatch(value)):
        place = m[2] or m[3]
        areas = [
            re.sub(
                r"(?:特别行政区|壮族自治区|回族自治区|维吾尔自治区|自治区|省|市)$",
                "",
                a,
            )
            for a in re.split(r"[/、\s]+", workplace)
            if a
        ]
        if place.removesuffix("市") in {*areas, "".join(areas[:2])}:
            value = m[1].strip()
    return value


def term_parts(label, *, known=()):
    """Prefer a registered slash name over splitting it into unrelated fragments."""
    result = []
    for value in _SEPARATORS.split(label or ""):
        value = value.strip()
        if not value:
            continue
        if key(value) in known or "/" not in value:
            result.append(value)
        else:
            result.extend(v.strip() for v in value.split("/") if v.strip())
    return tuple(dict.fromkeys(result))


def directional_values(label, catalog):
    """Keep registered combined titles and technical spellings such as C/C++ intact."""
    if catalog not in ("position", "industry"):
        return ()
    # A slash in a title often belongs to one published job category.
    parts = (
        term_parts(label) if catalog == "industry" else _SEPARATORS.split(label or "")
    )
    if catalog == "position" and "/" in label:
        # Never infer a missing prefix in e.g. 行政专员/助理 or break C/C++.
        match = _INTENT.fullmatch(label)
        title = (match[2] if match else label).strip().rstrip("|｜").strip()
        title = re.sub(r"\s+(?:全职|兼职|实习){1,3}$", "", title)
        choices = term_parts(title)
        if len(choices) > 1 and all(
            len(x) >= 2
            and re.search(
                r"员|师|岗|经理|专员|顾问|主播|店长|主管|前台|导购|司机|客服|文员|会计|技工|销售|运营|服务",
                x,
            )
            for x in choices
        ):
            prefix = label[: match.start(2)] if match else ""
            parts = [prefix + part for part in choices]
    values = tuple(dict.fromkeys(p.strip() for p in parts if p.strip()))
    return values if 1 < len(values) <= 24 else ()


def component_path(path):
    return bool(
        re.fullmatch(
            r"intents\.\d+\.expected(?:Industry|Position)ConceptCode\.part\.\d+"
            r"|(?:work|projects)\.\d+\.(?:industry|position)ConceptCode\.declared\.\d+",
            path,
        )
    )


ROLE_SUBJECT = (
    r"(?:(?:在?(?:本|此|该)?项目(?:中|期间)?|前期|中期|后期|初期|期间)\s*)?"
    r"(?:本人|个人|我)?(?:曾经|曾|先后)?"
)
_DECLARED = re.compile(
    r"(?:^|[。\r\n；;，,])\s*(?:[一二三四五六七八九十\d]{1,2}[、.）)]\s*)?"
    r"(?:(?P<industry>所属行业|项目行业|项目所属行业|公司所属行业|任职行业)\s*[：:]"
    rf"|(?:{ROLE_SUBJECT}(?:担任职务|担任角色|担任岗位|担任|任职为|任职岗位|所任岗位)"
    r"|(?:项目角色|项目职务|项目岗位|本人角色|本人岗位|职位名称|岗位名称)\s*[：:])\s*[：:]?)"
    r"\s*(?P<label>[a-zA-Z0-9+#.㐀-鿿 ]{2,32})(?=[，,。\r\n；;]|$)"
)
_ROLE_END = re.compile(
    r"(?:员|师|岗|经理|专员|主管|总监|总裁|厂长|店长|组长|负责人|顾问|主播|助理|会计|"
    r"导购|司机|客服|前台|文员|技工|销售|运营|开发|设计|测试|架构|工程|律师|医师|护士|老师|班长|"
    r"主任|科长|院长|校长|站长|队长|行长|部长|总工|主编|编辑|记者|翻译|教练|出纳|秘书|合伙人)$"
)
# A responsibility rank or a named campus assignment may describe a project.
# Publishing it as a general profession (or trimming the qualifier) is unsafe.
_LOCAL_ROLE = re.compile(
    r"^(?:(?:第[一二三123]|主要|分项|联合)?负责人$|(?:校|院|系)?(?:青协|学生会|团委|学生社团))"
)


def episode_declarations(fields, *, for_search=False):
    """Only the subject's named role or an explicit industry in the same entry."""
    seen = set()
    for field in ("role_name", "responsibilities", "work_content", "project_content"):
        value = fields.get(field)
        if not isinstance(value, str):
            continue
        if field == "role_name":
            labels = [("position", value.strip())]
        else:
            labels = (
                (
                    "industry" if match["industry"] else "position",
                    match["label"].strip(),
                )
                for match in _DECLARED.finditer(value[:1500])
            )
        for catalog, label in labels:
            if catalog == "position" and _LOCAL_ROLE.match(label) and not for_search:
                continue
            if (
                not publishable_role(label)
                or (
                    _NO_CONCEPT.search(label)
                    and not (catalog == "position" and label == "负责人")
                )
                or re.search(
                    r"[\d]{4}|他人|客户|团队担任|没有|未曾|并未|从未|协助|参与|负责(?!人)|岗位职责|工作内容|以及|有限公司|集团公司",
                    label,
                )
                or catalog == "position"
                and not _ROLE_END.search(label)
            ):
                continue
            item = (catalog, key(label))
            if item in seen or key(fields.get(catalog) or "") == item[1]:
                continue
            seen.add(item)
            yield catalog, field, label
            if len(seen) >= 8:
                return


def publishable_role(label):
    return bool(
        re.fullmatch(r"[㐀-鿿A-Za-z0-9+.# ]{2,32}", label)
        and not re.search(
            r"不限|希望|期望|招聘|薪资|工作地点|经验|兼职|实习生优先|若干|待遇|保底|急招|以上|以下|^\d+$",
            label,
        )
    )


def compatible_skill_name(label, actual, expected):
    """A unique literal skill has precedence over a machine's tool/method tag."""
    return (
        actual in _SKILL_TYPES
        and bool(expected)
        and set(expected) <= _SKILL_TYPES
        and len(key(label)) > 1
        and key(label)
        not in {"id", "ai", "ps", "pr", "pm", "cad", "ae", "go", "it", "office"}
    )


def same_skill_spelling(original, canonical, actual, expected):
    """A machine type can yield only to a known, unique name.

    Callers must already have resolved an active name or published alias.
    A longer spelling may add a vendor to a complete tool name, never
    abbreviate a concept, drop a version, or point to another product.
    """
    if (
        not original
        or not canonical
        or not compatible_skill_name(canonical, actual, expected)
    ):
        return False
    word, name = key(original), key(canonical)
    return word == name or bool(
        actual == "TOOL"
        and name.isascii()
        and len(name) >= 3
        and re.fullmatch(r"[a-z][a-z0-9]{1,23} " + re.escape(name), word)
    )
