"""Recover reusable occupational terms from an explicitly located piece of source text."""

import re
from dataclasses import dataclass

from app.common.util.resume_text_util import resume_lookup_key
from app.common.util.term_text import is_question, term_text


@dataclass(frozen=True)
class SkillTerm:
    label: str
    kind: str


# Cues apply to arbitrary vocabulary in the source; the software names also let
# us identify tools without a cue, e.g. "需 Excel、SQL 和 Power BI".
_NAMES = {
    "tool": (
        "Microsoft Office|MS Office|WPS Office|Power BI|PowerPoint|Excel|Word|"
        "Photoshop|Illustrator|InDesign|After Effects|Premiere Pro|AutoCAD|SolidWorks|"
        "Spring Boot|Spring Cloud|Spring Security|Visual Studio Code|Visual Studio|"
        "Redis|MySQL|PostgreSQL|MongoDB|SQL Server|Docker|Kubernetes|Jenkins|"
        "GitLab|GitHub|Git|Figma|Sketch|Tableau|MATLAB|SAP|用友NC|金蝶|广联达|"
        "CRM系统|ERP系统|WMS系统|CRM|ERP|WMS|ArcGIS|SPSS|Maven|3ds Max|Blender|Unity|"
        "抖音巨量引擎|巨量千川|巨量本地推|飞书多维表格|Jira|Rhino|Office|WPS|PPT|CAD"
    ),
    "skill": (
        "ES6+|HTML5|CSS3|HTML|CSS|C++|C#|.NET|Python|JavaScript|TypeScript|Java|SQL|"
        "客户关系管理|大客户开发|渠道开发|客户开发|渠道销售|市场调研|财务分析|财务核算|"
        "需求分析|业务分析|数据分析|项目管理|人力资源管理|供应链管理|"
        "机器学习|深度学习|模型蒸馏|大模型微调|销售谈判|软件测试|自动化测试"
    ),
    "method": "A/B测试|A/B 测试|六西格玛|精益生产|敏捷开发|Scrum|PDCA|FMEA|SWOT",
    "condition": "接受出差|适应出差|接受倒班|适应倒班|接受夜班|适应夜班|自备车辆",
}


def _alternatives(names):
    # Check the ASCII boundary once for the group. Repeating it per spelling
    # would run dozens of lookbehinds at every Chinese character.
    ordered = sorted(names.split("|"), key=len, reverse=True)
    patterns = []
    for ascii_start in (True, False):
        alts = [
            re.escape(name) + (r"(?![A-Za-z0-9+#])" if name[-1].isascii() else "")
            for name in ordered
            if name[0].isascii() == ascii_start
        ]
        if alts:
            prefix = r"(?<![A-Za-z0-9])" if ascii_start else ""
            patterns.append(prefix + "(?:" + "|".join(alts) + ")")
    return "|".join(patterns)


_FIRST_CHARS = "".join(
    sorted({s[0] for names in _NAMES.values() for s in names.split("|")})
)
_KNOWN = re.compile(
    rf"(?=[{re.escape(_FIRST_CHARS)}])(?:"
    + "|".join(rf"(?P<{kind}>{_alternatives(names)})" for kind, names in _NAMES.items())
    + ")",
    re.IGNORECASE,
)
_CUE = re.compile(
    r"(?:(?:熟练|独立|能够|可以|善于|擅长|熟悉|了解|掌握|精通|具备|具有|拥有|运用|使用|应用|负责|从事|完成|开展|实施|操作|执行|有(?!效))\s*)+"
)
_QUALIFIER = r"(?:(?:至少|不少于|累计|近)?\s*[0-9一二两三四五六七八九十半]+(?:\s*[-~至到]\s*[0-9一二两三四五六七八九十]+)?\s*(?:个?月|年)(?:及?以上|以下)?(?:的)?)"
_INTRO = re.compile(
    rf"^(?:[•·●\d、.)（(\s-]*)(?:(?:一定是|一定要|必须是|要求|必须|需要|优先|需(?!求)|须|具有|具备|拥有|熟悉|精通|熟练掌握|熟练使用|熟练操作|掌握|擅长|熟练|使用|操作|从事过|从事|做过|负责|有(?!效))\s*|{_QUALIFIER})+"
)
_END = re.compile(rf"(?:[者的]?优先(?:考虑)?|(?:者)?为佳|(?:的)?要求|{_QUALIFIER})+$")
_BOUNDARY = re.compile(
    r"[\n，,；;。！？：:、|（）()]+|(?<=[\u3400-\u9fff])(?:以及|或者|或|和|与|及)(?=[\u3400-\u9fffA-Za-z])"
)
_KIND_END = re.compile(
    r"(?:开发|管理|分析|设计|运营|维护|协调|推广|审核|核算|测试|调试|规划|策划|建模|编程|拍摄|剪辑|绘制|陈列|铺货|拓展|跟进|谈判|沟通|培训|采购|结算|排查|优化|配置|装配|安装|检修|盘点|加工|操作|集成|施工|修复|编写|调度|搭建|执行|投放|控制|监测|服务|写作|制作|统计|识别|处理|评估|销售|经营|交付|绘图|表达|焊接|研发|检测|验收|管理能力|沟通能力|能力|方法|技巧|工艺|算法|系统|平台|软件|工具|经验|经历|知识|流程|技术)$"
)
_INVALID = re.compile(
    r"联系方式|电话|微信|邮箱|大学|学院|有限公司|集团公司|先生|女士|岁|年龄|性别|"
    r"本科|大专|硕士|高中|学历|籍贯|户籍|普通话|英语|证书|驾驶证|资格证|"
    r"不限|无需|不要求|无经验|无相关|未接触|未使用|不会|不负责|不熟悉|"
    r"工作内容|任职要求|岗位要求|面议|优先考虑|上级|各种|相关工作|其他|其它|"
    r"^相关|具体|此类|较强|具备|能够|我们|公司要求|提供|如果|性格|吃苦耐劳|\bhttps?\b|薪资|福利|社会保险|工作时间|\d{5,}"
)
_GENERIC = {
    "策划",
    "流程",
    "审核",
    "处理",
    "盘点",
    "报表",
    "检查",
    "执行",
    "策划控制",
    "服务",
    "推广",
    "系统",
    "技术支持",
    "业务支持",
    "专业经验",
    "相关经验",
    "工作经验",
    "行业经验",
    "岗位经验",
    "经验",
    "能力",
    "专业知识",
    "工作技能",
    "软件",
    "工具",
    "业务",
    "工作",
    "技术",
    "技能",
    "培训工作",
    "办公",
    "语言",
    "接受",
    "管理",
    "操作",
    "熟练",
    "精通",
    "沟通",
    "经验要求",
    "岗位职责",
    "相关行业",
    "相关岗位",
    "英语",
    "计算机",
    "条件",
    "以上",
    "良好",
    "一般",
    "无",
}
_ALLOWED = re.compile(r"[\u3400-\u9fffA-Za-z0-9+#. /&_-]{2,48}\Z")

# A contrasting clause starts a new assertion. Do not split 包括但不限于.
CLAUSE_BREAK = re.compile(
    r"[\r\n,，。；;！？!?]+|(?<!不)但(?!不限于)(?:是)?|然而|"
    r"(?:而|并)(?=本人|我|必须|要求|未使用|不会|不熟悉|不需要|无需)"
)
DENIAL = re.compile(
    r"无需|并非|不要求|不需要|不强制|无经验|未(?:实际|曾)?(?:使用|掌握|接触|操作|负责|运用|采用)|"
    r"未曾|未能|并未|没有(?:使用|接触|掌握)|不(?:太|够)?(?:具备|会|能|熟悉|精通|了解|熟练|掌握|负责|使用|涉及)"
)


def extract_skill_terms(text, *, kind=None, declared=False) -> list[SkillTerm]:
    """Use the original wording, splitting lists and separating thresholds from names."""
    if not isinstance(text, str) or not text:
        return []
    kind = kind.lower() if kind else None
    found = {}
    for clause in CLAUSE_BREAK.split(text):
        if DENIAL.search(clause) or is_question(clause):
            continue
        for piece in _BOUNDARY.split(clause):
            value = piece.strip(" ·•*—-\t")
            if not value:
                continue
            # Catch unknown terms as whole noun phrases, including multiword tools.
            value = re.sub(
                r"^(?:第?\d{1,2}[.)．、]|[一二三四五六七八九十]+[、.．])\s*", "", value
            )
            value = term_text(value)
            actor = re.match(r"^(?:本人|我)\s*", value)
            if actor and _CUE.match(value, actor.end()):
                value = value[actor.end() :]
            cue = _CUE.match(value)
            phrase = value[cue.end() :] if cue and not declared else value
            phrase = _END.sub("", _INTRO.sub("", phrase)).strip()
            for part in re.split(
                r"(?<!\bA)/|\s+(?:and|or)\s+", phrase, flags=re.IGNORECASE
            ):
                part = re.split(
                    r"进行|用来|用于|完成了?|的编写|等(?:常用|技术|工具|编程语言|软件|语言|框架)?$",
                    part.strip(),
                    maxsplit=1,
                )[0].strip()
                part = term_text(part)
                if not part:
                    continue
                known = list(_KNOWN.finditer(part))
                exact = next((m for m in known if m.span() == (0, len(part))), None)
                if known and not exact:
                    # Keep a more specific occupational expression when its tail
                    # qualifies a known term, e.g. '软件测试经验' versus '软件测试'.
                    for match in known:
                        found.setdefault(
                            resume_lookup_key(match[0]),
                            SkillTerm(match[0], match.lastgroup),
                        )
                named = bool(_KIND_END.search(part))
                if not (exact or named or declared or cue):
                    continue
                if (
                    not _ALLOWED.fullmatch(part)
                    or part in _GENERIC
                    or _INVALID.search(part)
                ):
                    continue
                if re.search(
                    r"^(?:了|和|或|并|及|为|在|对|向|从|各项|其他|做好|促进|初步|务内容|切实|强化|协同|积极)|落实实施|工作审核|措施|不仅|限于|包括|并|针对|每[年月周日次]|总结|各种|其它|提前|不间断|不断|有关|方面|参与|过程|确保|能够|进行|跟上|通过|力求|与|以及|主要|后续|协助|撰写了|学习|等|已|以及|工作中|实践中|及时|众多|个人|需要|需要|[我你他]|^求|负责|本次|总体|负责|所在",
                    part,
                ):
                    continue
                if re.search(r"[\u3400-\u9fff]\s+[\u3400-\u9fff]", part) or re.search(
                    r"(设计|管理|执行|策划|开发).+\1", part
                ):
                    continue
                if (
                    "的" in part
                    or part.isdecimal()
                    or re.search(
                        r"[0-9]{7,}|(?:以上|以下)|年及?|^[一二三四五六七八九十]+[年月]",
                        part,
                    )
                ):
                    continue
                technical = re.fullmatch(
                    r"(?=.*[A-Za-z])[A-Za-z0-9.+#&-]+(?: [A-Za-z0-9.+#&-]+){0,3}", part
                )
                if exact:
                    typed = exact.lastgroup
                elif known and (not named or any(m[0][0].isascii() for m in known)):
                    continue
                elif part.endswith(("经验", "经历")) and len(part) >= 4:
                    typed = "experience"
                elif (declared or cue or named and len(part) >= 4) and (
                    technical or named or declared and kind in {"tool", "method"}
                ):
                    typed = kind or (
                        "tool"
                        if part.endswith(("软件", "系统", "平台", "工具"))
                        else "skill"
                    )
                else:
                    continue
                if len(part) > (
                    40 if technical else 14 if declared else 10
                ) or re.search(
                    r"中的|较好|并且|同时|等多|等相关|应具|可能|可接受|比如", part
                ):
                    continue
                found.setdefault(resume_lookup_key(part), SkillTerm(part, typed))
    return list(found.values())
