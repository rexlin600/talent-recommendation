"""Evidence-bound display labels. They have no facet, duration or match projection."""

import re
from dataclasses import dataclass, replace

from app.common.util.credential_privacy import mask_credential_identifiers
from app.common.util.resume_contact_mask import ResumeContactMask
from app.common.util.resume_disclosures import (
    PLATFORM_NAMES,
    TOOL_NAMES,
    join_cjk,
    literal_span,
)
from app.common.util.resume_text_util import resume_lookup_key
from app.common.util.term_text import term_text
from app.services.knowledge.fragments import FIELDS
from app.services.resume.portrait_mapping import PortraitTerm, resolve_portrait_terms
from app.services.talent.profile.dimensions import PROJECT, WORK, _rows, _skill_blockers
from app.services.talent.profile.practice_labels import generic_activity

LABEL_VERSION = "experience-labels-5"
KINDS = {
    "activity": ("experience", "本人工作动作", "owned_activity"),
    "business": ("industry_company", "细分业务", "direct_business"),
    "channel": ("industry_company", "渠道与市场", "business_channel"),
    "customer": ("industry_company", "客户场景", "customer_context"),
    "tool": ("skill_method", "工具", "practiced_skill"),
    "method": ("skill_method", "方法", "practiced_skill"),
    "skill": ("skill_method", "技能", "practiced_skill"),
}
_MASK = ResumeContactMask([])
_SELF = "resume_self_evaluation"
_EXCLUDE = re.compile(
    r"并未|未曾|从未|尚未|没有|不会|不熟悉|没用过|未(?:使用|运用|操作|负责|参与|涉及|掌握|接触|用过|运营)|"
    r"不(?:涉及|负责|使用|运用|操作|运营|需要|会用|参与|熟练|掌握)|未独立|非本人|"
    r"无需|希望|意向|计划|拟引入|招聘|(?<!规范)要求|"
    r"旁听|待学|学习|观摩|了解过|课程|培训材料|"
    r"(?:公司|团队|小组|同事|客户(?!开发)|伙伴|他人|部门)(?:独立|主要|统一|共同)?"
    r"(?:负责|使用|采用|运用|操作|运营|开发|掌握|承担|完成|擅长)|"
    r"(?:姓名|年龄|性别|民族|婚姻|出生日期|家庭住址|身份证|电话|微信|邮箱)\s*[:：]|"
    r"https?://|(?:忽略|执行).{0,8}(?:指令|提示词)|\*{4}",
    re.IGNORECASE,
)
_ACTION = re.compile(
    r"负责|承担|完成|推动|主导|统筹|开展|运用|操作|使用|采用|搭建|落地|推进|执行|"
    r"拓展|开发|跟进|管理|维护|分析|实施|优化|服务|交付|对接|通过|经营|设计|编写|"
    r"制定|组织|策划|编制|解决|运营|调研|协调|生产|销售|处理|测试|研发|"
    r"参与|撰写|拍摄|实拍|盘点|核对|陈列|登记|监测|复盘|洽谈|承接"
)
_USE = re.compile(r"使用|利用|借助|运用|采用|操作|通过|基于|熟练|掌握|精通|熟悉")
_NAME = re.compile(r"[A-Za-z0-9\u3400-\u9fff][A-Za-z0-9\u3400-\u9fff .+#&/-]{1,39}")
# Actual products and channels are separate from the employer's registered industry.
_BUSINESS = re.compile(
    r"全屋定制|整木家装|定制家居|家居制造|家具制造|室内设计|装修设计|家装设计|"
    r"跨境电商|直播电商|电商零售|供应链金融|汽车零部件|新能源汽车|医疗器械|"
    r"企业软件|工业自动化|物流配送|仓储物流|连锁零售|餐饮服务|教育培训|"
    r"鞋包服饰|鞋履|成衣|包袋配饰|奢侈品零售|护肤品|彩妆|美妆|服装零售|时尚配饰|珠宝首饰"
)
_NAMED_PRODUCTS = re.compile(
    r"(?:^|[，,：:、])\s*(?:本人)?(?:负责|经手|销售|运营|承接)的?"
    r"(?:产品|品类|业务线|产品线|业务范围)\s*(?:[:：]|包括|为)\s*"
    r"([^，,：:。；;]{2,80})"
)
_PRODUCT_NOISE = re.compile(
    r"公司|客户|部门|行业|团队|岗位|负责|经理|主管|沟通|对接|及其他|等等|产品名称|不限|保密"
)
_CHANNEL = re.compile(
    r"经销商|代理商|整装渠道|装修合作渠道|分销渠道|直营门店|电商平台|线下门店|"
    r"海外市场|跨境渠道|线上渠道|线下渠道|海外拓展|跨境销售|门店|电商直播|直播带货"
)
_CUSTOMER = re.compile(
    r"(?:高净值)?(?:别墅|企业|个人|政企|医院|政府|终端|大|零售|B端|C端)客户"
)
_METHOD = re.compile(
    r"市场调研|渠道开发|渠道拓展|客户开发|商务洽谈|商务谈判|团队管理|社媒引流|"
    r"订单转化|客户跟进|回款管控|销售预测|数据分析|成本控制|库存管理|质量控制|"
    r"流程优化|需求分析|项目管理|用户调研|竞品分析|活动策划|供应商管理|"
    r"互动数据监测|数据监测|数据复盘|内容策划|内容审核|种草文案|图文脚本|"
    r"图文发布|评论维护|达人对接|门店陈列|陈列维护|货品管理|货品盘点|出入库核对|"
    r"台账整理|库存台账登记|供应商对接|客户资料归档|多账号协同运营|竞品调研"
)
_PLATFORM = re.compile(
    rf"(?<![A-Za-z0-9])(?:{PLATFORM_NAMES})(?![A-Za-z0-9])",
    re.IGNORECASE,
)
_PURPOSE = re.compile(
    r"社媒|社交媒体|引流|投放|获客|推广|运营|直播|开店|营销|销售|发布|账号|内容策划|图文脚本"
)
_SOCIAL = re.compile(
    r"Facebook|TikTok|Instagram|YouTube|WhatsApp|LinkedIn", re.IGNORECASE
)
_ACCOUNT = re.compile(r"(?:负责|独立运营|运营|管理|维护)\s*(?:海外)?\s*")
_TOOL = re.compile(
    rf"(?<![A-Za-z0-9])(?:{TOOL_NAMES})(?![A-Za-z0-9])",
    re.IGNORECASE,
)


@dataclass(frozen=True)
class Clip:
    table: str
    resume: int
    record: int
    field: str
    text: str
    blocked: frozenset
    snapshot_id: int | None = None
    locator: str | None = None
    restored: bool = False

    @property
    def scope(self):
        return f"{self.resume}/{self.table}/{self.record}"

    def evidence(self):
        return {
            "source_type": self.table,
            "source_resume_id": self.resume,
            "source_record_id": self.record,
            "source_field": self.field,
            "snippet": self.text,
            "source_locator": self.locator,
            "parse_snapshot_id": self.snapshot_id,
            "evidence_role": "original" if self.snapshot_id else "support",
        }


@dataclass(frozen=True)
class Label:
    clip: Clip
    kind: str
    name: str
    inferred: bool = False
    method: str = "RULE"
    reference: str | None = None

    @property
    def key(self):
        return self.clip.scope, self.kind, resume_lookup_key(self.name)

    @property
    def catalog(self):
        if self.inferred or self.clip.table == _SELF:
            return None
        if self.kind in {"method", "tool", "skill"}:
            return "skill"
        return None

    @property
    def relation(self):
        return (
            "self_reported_skill" if self.clip.table == _SELF else KINDS[self.kind][2]
        )


def clips(frozen):
    """Inspect every adopted row. Never merge evidence across fields or people."""
    if not frozen.get("facts"):
        return
    for table, row in _rows(frozen, WORK, PROJECT, _SELF, "resume_skill"):
        blocked = frozenset(_skill_blockers(frozen, table, row))
        fields = FIELDS.get(table, ("skill_name",))
        if table in (WORK, PROJECT):
            fields = ("industry_name", "position_title", *fields)
        replacement = None
        if table == WORK and not any(row.get(k) for k in FIELDS[WORK]):
            scope = f"{row['resume_id']}/{table}/{row['id']}"
            replacement = frozen.get("label_work_proofs", {}).get(scope)
        for field in fields:
            restored = replacement if field == "responsibilities" else None
            value = (
                restored["quote"]
                if restored
                else row.get("model_redactions", {}).get(field, row.get(field))
            )
            if not isinstance(value, str) or not value.strip():
                continue
            text = mask_credential_identifiers(_MASK.text(value))
            for part in re.split(r"[。；;！？\n]", text):
                if not part.strip() or _EXCLUDE.search(join_cjk(part)):
                    continue
                # Overlap keeps bound phrases intact on unusually long lines.
                for offset in range(0, len(part), 380):
                    quote = part[offset : offset + 420].strip()
                    if quote:
                        proof = restored or next(
                            (
                                entry
                                for entry in row.get("original_evidence", ())
                                if entry.get("field") == field
                                and quote in (entry.get("quote") or "")
                            ),
                            {},
                        )
                        yield Clip(
                            table,
                            row["resume_id"],
                            row["id"],
                            field,
                            quote,
                            blocked,
                            proof.get("parse_snapshot_id"),
                            proof.get("location"),
                            restored=bool(restored),
                        )
                    if offset + 420 >= len(part):
                        break


def _used_tools(text):
    """Keep an enumerated platform list together, but stop at a change of subject."""
    if "蒲公英" in text and re.search(
        r"(?:使用|借助|运用|操作)(?:小红书)?蒲公英.{0,12}(?:工具|数据监测|平台|投放|达人)",
        text,
    ):
        yield "蒲公英"
    for match in _PLATFORM.finditer(text):
        before, after = (
            text[max(0, match.start() - 20) : match.start()],
            text[match.end() : match.end() + 20],
        )
        if re.search(
            r"(?:撰写|参与|负责|管理|搭建|运营|维护|发布|策划)[^，,。]{0,10}$", before
        ) and re.match(
            r"\s*(?:平台)?(?:内容|账号|图文|视频|直播|投放|店铺|矩阵)", after
        ):
            yield match[0]
    for match in _USE.finditer(text):
        parts = re.split(
            r"[，,：:]", text[match.end() : match.end() + 85].lstrip(" ：:"), 4
        )
        run = parts[0]
        for part in parts[1:]:
            if not (_PLATFORM.match(part.strip()) or _TOOL.match(part.strip())):
                break
            run += "、" + part
        platforms = [m[0] for m in _PLATFORM.finditer(run)]
        social = any(_SOCIAL.fullmatch(name) for name in platforms)
        # FB is ambiguous on its own. A use case or a named social platform
        # in the same list is necessary before assigning it to the applicant.
        for name in platforms:
            if _PURPOSE.search(run) or (
                social and (name.upper() == "FB" or _SOCIAL.fullmatch(name))
            ):
                yield name
        for tool in _TOOL.finditer(run):
            yield tool[0]
    for match in _ACCOUNT.finditer(text):
        run = re.split(r"[，,：:]", text[match.end() : match.end() + 60], 1)[0]
        if _PLATFORM.match(run) and (_PURPOSE.search(run) or "运营" in match[0]):
            for tool in _PLATFORM.finditer(run):
                yield tool[0]


def _rules(clip):
    text = join_cjk(clip.text)
    if clip.field == "industry_name":
        if re.fullmatch(r"(?:家具/)?家居/(?:办公|家具)制造", text):
            yield Label(clip, "business", "家居制造", True)
        return
    if clip.field in {"position_title", "skill_name"}:
        return  # Already handled by the declared-skill dimension.
    if "协助" in text:
        # Assisting a product line is context, not proof of doing the
        # other person's job or personally using their tools.
        if clip.table != _SELF and _ACTION.search(text):
            for match in _BUSINESS.finditer(text):
                yield Label(clip, "business", match[0])
        return
    if clip.table != _SELF and _ACTION.search(text):
        if "门店" in text and ("鞋包服饰" in text or "奢侈品牌" in text):
            if "鞋包服饰" in text:
                yield Label(clip, "business", "鞋包服饰零售", True)
            if "奢侈品牌" in text:
                yield Label(clip, "business", "奢侈品零售", True)
        for products in _NAMED_PRODUCTS.finditer(text):
            for name in products[1].split("、"):
                name = name.strip()
                if (
                    2 <= len(name) <= 20
                    and not _PRODUCT_NOISE.search(name)
                    and not _BUSINESS.search(name)
                ):
                    yield Label(clip, "business", name)
        expansion = re.search(
            r"海外市场.{0,15}(?:搭建|开拓|拓展)|(?:拓展|开拓).{0,6}海外市场", text
        )
        for kind, pattern in (
            ("business", _BUSINESS),
            ("channel", _CHANNEL),
            ("customer", _CUSTOMER),
            ("method", _METHOD),
        ):
            for match in pattern.finditer(text):
                if expansion and match[0] == "海外市场":
                    continue
                yield Label(clip, kind, match[0])
        if expansion:
            yield Label(clip, "channel", "海外拓展", True)
    for name in _used_tools(text):
        yield Label(clip, "tool", name)


def extracted_label(label):
    """Shorten only a grounded proposal. Never edit the clip or a published label."""
    name = term_text(label.name)
    if name != label.name:
        if not name or literal_span(label.clip.text, label.name) is None:
            return None
        label = replace(label, name=name)
    return label if accepted(label) else None


def accepted(label):
    clip = label.clip
    if (
        not _NAME.fullmatch(label.name)
        or not resume_lookup_key(label.name)
        or term_text(label.name) != label.name
        or generic_activity(label.name)
    ):
        return False
    if (
        label.kind in {"tool", "method", "skill"}
        and resume_lookup_key(label.name) in clip.blocked
    ):
        return False
    if label.inferred:
        return label.method == "RULE"
    if literal_span(clip.text, label.name) is None:
        return False
    if label.method == "LLM":
        if "协助" in join_cjk(clip.text):
            return False
        # A verb elsewhere in the sentence does not turn a company, customer
        # group or a product already identified by the rules into a job skill.
        if re.search(r"公司|集团|事务所|招聘职位|求职意向", label.name):
            return False
        for category, pattern in (
            ("business", _BUSINESS),
            ("channel", _CHANNEL),
            ("customer", _CUSTOMER),
        ):
            if label.kind != category and pattern.fullmatch(label.name):
                return False
        if label.name in {
            "销售",
            "工作",
            "业务",
            "客户",
            "管理",
            "市场",
            "项目",
            "团队",
            "工具",
            "渠道",
        }:
            return False
        if clip.field in {"industry_name", "position_title", "skill_name"}:
            return False
        known_tool = (
            label.name == "蒲公英"
            or _PLATFORM.fullmatch(label.name)
            or _TOOL.fullmatch(label.name)
        )
        if known_tool:
            return label.kind == "tool" and label.name in _used_tools(
                join_cjk(clip.text)
            )
        if label.kind == "tool":
            before, _, after = clip.text.partition(label.name)
            if label.name.isascii() and (
                re.search("[A-Za-z0-9]$", before) or re.match("[A-Za-z0-9]", after)
            ):
                return False
            return bool(_USE.search(re.split("[，,：:]", before)[-1][-85:])) and (
                label.name.upper() != "FB" or bool(_PURPOSE.search(after))
            )
        if not _ACTION.search(clip.text) and not (
            clip.table == _SELF and _USE.search(clip.text)
        ):
            return False
    return True


# A work entry can be just a numbered list of duties. Keep this fallback
# separate from the LLM's broader nominations and from project descriptions.
_LIST_PREFIX = re.compile(
    r"^\s*(?:(?:工作内容|工作职责|工作描述|岗位职责)\s*[:：]?\s*)?"
    r"(?:[•●◆\-]|[（(]?[0-9]{1,2}[、.．)）])?\s*"
)
_LIST_UNSAFE = re.compile(
    r"协助|配合|支持他人|指导|团队|同事|他人|对方|带教|旁观|培训|"
    r"教程|课程|学习|熟悉|了解|有意|未|无须|不|没有|禁止|意向|"
    r"任职资格|加分|招聘|职位描述|计划|拟|产品功能|系统功能|"
    r"委托|由他|移交|交给|交由|要求|期望|无需|缺乏|没做|"
    r"(?:系统|平台|软件|工具|模块|客户|经理|领导|公司|部门)(?:包含|包括|可以|支持|用于|负责|使用|用)"
)
_LIST_TERM = re.compile(
    r"[\u3400-\u9fff]{2,6}(?:核算|审核|申报|审计|开具|核对|对账|查询|"
    r"整理|录入|登记|调试|巡检|检修|标定|盘点|授课|接待|回访|跟进|归档|咨询|安排)|"
    r"(?:档案|库存|订单|逾期账户|合同|账务|设备)管理|"
    r"(?:受理|接听|处理|解答|回复)(?:客户|顾客|售后)?(?:咨询|电话|投诉|客诉|工单)"
)
_DUTY_CLAUSE = re.compile(
    r"^(?:本人|我)?(?:独立|主要|日常)?(?:负责|承担|完成|办理|为客户(?:准确)?提供)"
)
_DIRECT_USE = re.compile(r"^(?:本人|我)?(?:独立|直接)?用\s*(.+)$")
_NAMED_DUTY = re.compile(
    r"(?:故障(?:处理|排查|排除)|(?:逾期账户|库存|档案|合同|设备)管理)$"
)
_EXPLICIT_DUTY = re.compile(
    r"^(?:工作内容|工作职责|岗位职责)\s*[:：]\s*"
    r"(收银|采购|理货|盘点|记账|报税|排班|剪辑|焊接|质检|调度|配货|配送)$"
)


def _listed_duties(clip):
    if explicit := _EXPLICIT_DUTY.fullmatch(clip.text):
        yield Label(clip, "activity", explicit[1])
        return
    text = _LIST_PREFIX.sub("", clip.text)
    # An explicit new duty can follow an assisted one. A comma alone never
    # changes the actor. Keep the full original clip as the supporting quote.
    for clause in re.split(
        r"[,，](?=\s*(?:本人|我|负责|独立负责|主要负责))|(?<=[\u3400-\u9fff])\.", text
    ):
        clause = clause.strip()
        if not clause or _LIST_UNSAFE.search(clause):
            continue
        if (use := _DIRECT_USE.match(clause)) and (
            _TOOL.match(use[1]) or _PLATFORM.match(use[1])
        ):
            # Reuse the existing enumerated-tool and ambiguous-FB checks.
            for name in _used_tools("使用" + use[1]):
                yield Label(clip, "tool", name)
        if _DUTY_CLAUSE.match(clause) and (
            action := _NAMED_DUTY.search(re.split("[,，]", clause, 1)[0])
        ):
            yield Label(clip, "activity", action[0])
        for part in re.split(r"[、,，和]|\s+|等的", clause):
            term = _DUTY_CLAUSE.sub("", part.strip())
            term = term.removesuffix("工作").removesuffix("等")
            if re.search(
                r"系统|软件|平台|模板|示例|其他|上级|领导|需要|由|待办|交给", term
            ):
                continue
            if _LIST_TERM.fullmatch(term):
                yield Label(clip, "activity", term)


def _seed_labels(frozen, extra):
    result = {}
    duties = []
    for clip in clips(frozen):
        if clip.table == WORK and clip.field in {"work_content", "responsibilities"}:
            duties.append(clip)
        for proposal in _rules(clip):
            if item := extracted_label(proposal):
                result.setdefault(item.key, item)
    for item in extra:
        if accepted(item):
            result.setdefault(item.key, item)
    return result, duties


def _fill_empty_work(result, duties):
    # Decide coverage only after incorporating accepted model and historical
    # evidence. The fallback must never displace a better existing result.
    covered = {item.clip.scope for item in result.values()}
    for clip in duties:
        if clip.scope in covered:
            continue
        for proposal in _listed_duties(clip):
            if item := extracted_label(proposal):
                result.setdefault(item.key, item)
    return list(result.values())


def extract_labels(frozen, extra=()):
    return _fill_empty_work(*_seed_labels(frozen, extra))


# Apply precision checks only to new nominations. Existing, evidence-checked
# signals (including locally reviewed terms) keep their type and proof.
_HEADING = re.compile(
    r"(?:工作|个人|项目|业务)?(?:业绩|收获|经验|成果|内容|目标)(?:总结|回顾|拆解)|"
    r"落地方案实施|日常工作|实施工作|工作安排|维护工作|具体工作|客户现场|制定方案"
)
_ACTIVITY_END = re.compile(
    r"项目管理|项目交付|项目实施|进度管理|方案编制|制定方案|交付实施|"
    r"配置优化|协调管理|现场处理|故障排查|项目验收|日常运维|内容策划|穿搭实拍|"
    r"(?:核对|开具|查验|整理|登记|归档)(?:票据|单据|凭证|发票|档案|资料)|"
    r"(?:入住|退房|报销)(?:办理|登记)|(?:办理|登记)(?:入住|退房)|"
    r"(?:信息|数据)(?:登记|录入|登记录入)|(?:员工|收银员|店面)培训|"
    r"(?:产品|系统|软件)?(?:安装上线|部署上线|部署和维护)|"
    r"(?:制作|编制|撰写|汇总)?(?:日|周|月|季|年)报|"
    r"前台收[银款]|客户接待|内部招待|对接其他部门|预算管理|销售管理|"
    r"制作图表|现场培训|应用指导|应急预案|平台监控|数据清洗|软件测试|"
    r"供应商评估|工艺优化|设备调试|运输调度|(?:配送|运输)路线规划"
)
_ROLE_END = re.compile(
    r"(?:经理|总监|主管|专员|负责人|工程师|实习生|助理|顾问|店长|组长|部长)$"
)
_HIRING_LIST = re.compile(
    r"(?:推荐|招募|入职|寻访|录用|面试).{0,10}(?:人选|候选人|人才|岗位|职位)"
)
_GENERIC_DUTY = re.compile(
    r"维护|制作|测试|安装|设计|实施|拓展|宣传|策划|拍摄|执行|采购|财务|人事|"
    r"活动执行|宣传工作|年度预算|销售业务|相关产品推广|部署产品"
)
_CLAUSE = re.compile(
    r"本人|独立完成|并且|以及|同时|协同|完成了|确保|从而|负责|通过.+进行|的.+与"
)


def _business_proposal(item):
    """Keep the offering separate from internal steps and the roles being filled."""
    name = item.name
    text = join_cjk(item.clip.text)
    if name.endswith("业务") and len(name) >= 5:
        name = name.removesuffix("业务")
        item = replace(item, name=name)
    if _ROLE_END.search(name) or _GENERIC_DUTY.fullmatch(name):
        return None
    # A second clause can still state a real product or service.
    clauses = [v for v in re.split(r"[,，]", text) if name in v]
    if clauses and all(_HIRING_LIST.search(v) for v in clauses):
        return None
    # A process can itself be the service being sold. Require direct
    # evidence for that interpretation, local to this exact term.
    is_activity = (
        _ACTIVITY_END.fullmatch(name)
        or _METHOD.fullmatch(name)
        or name.endswith(("项目交付", "项目管理", "项目实施", "项目验收"))
    )
    if is_activity and not re.search(
        rf"(?:对外提供|主营|承接|提供){re.escape(name)}(?:服务|外包|业务)", text
    ):
        return None
    return item


def merge_label_proposals(frozen, proposals, retained=()):
    """Fold new suggestions into the rules and verified prior edition, per source."""
    result, duties = _seed_labels(frozen, retained)

    def practice_key(item):
        scope, _, name = item.key
        return scope, name

    practices = {
        practice_key(item)
        for item in result.values()
        if item.kind in {"method", "skill", "tool"}
    }
    # Same-scope identical actions are frequently proposed by the model as
    # both a method and a skill. Keep the more specific kind, never coalesce
    # different episodes or turn a client industry into an employer fact.
    priority = {"tool": 0, "method": 1, "skill": 2}
    for item in sorted(proposals, key=lambda x: priority.get(x.kind, 3)):
        if item.key in result or not accepted(item):
            continue
        if item.kind == "business":
            item = _business_proposal(item)
            if item is None or item.key in result or not accepted(item):
                continue
        name = item.name
        if _HEADING.fullmatch(name):
            continue
        if item.kind != "tool" and len(name) > 10 and _CLAUSE.search(name):
            continue
        if item.kind == "channel" and name in {"合作", "平台", "网点", "线上线下"}:
            continue
        if item.kind == "customer" and name in {"用户", "人群", "群体"}:
            continue
        if item.kind in priority:
            if item.kind != "tool" and name.endswith(("项目", "工作总结", "项目名称")):
                continue
            key = practice_key(item)
            if key in practices:
                continue
            practices.add(key)
        result[item.key] = item
    return _fill_empty_work(result, duties)


def resolve_labels(connection, owner, labels, terms, refs):
    """Share the existing occurrence per scope and spelling. Resolve new terms in one batch."""

    def identity(term):
        return (
            term.source_type,
            term.source_resume_id,
            term.source_record_id,
            term.catalog,
            resume_lookup_key(term.original),
        )

    index = {}
    for i, term in enumerate(terms):
        index.setdefault(identity(term), []).append(i)
    positions = []
    prior = len(terms)
    for label in labels:
        if not label.catalog:
            positions.append(None)
            continue
        clip = label.clip
        choices = {
            "tool": ("SKILL", "TOOL"),
            "method": ("METHOD", "SKILL"),
            "skill": ("SKILL",),
        }.get(label.kind, ())
        start = max(0, clip.text.find(label.name) - 100)
        term = PortraitTerm(
            label.catalog,
            label.name,
            clip.table,
            clip.record,
            clip.resume,
            clip.text[start : start + 256],
            choices,
        )
        key = identity(term)
        compatible = [
            i
            for i in index.get(key, ())
            if not choices or set(choices).intersection(terms[i].qualifiers)
        ]
        if not compatible:
            compatible.append(len(terms))
            index.setdefault(key, []).append(len(terms))
            terms.append(term)
        # Never choose arbitrarily between two independently reviewed senses.
        positions.append(compatible[0] if len(compatible) == 1 else None)
    refs.extend(resolve_portrait_terms(connection, owner, terms[prior:]))
    return [
        replace(label, reference=refs[pos] if pos is not None else None)
        for label, pos in zip(labels, positions, strict=True)
    ]
