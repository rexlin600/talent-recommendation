"""Episode-local retrieval vocabulary. No inference here is a verified qualification."""

import re
from collections import defaultdict

from app.common.util.search_document import KEY, STORED, position_key
from app.services.job.portrait.duties import ACTION
from app.services.knowledge.occupational_terms import (
    ROLE_SUBJECT,
    episode_declarations,
    role_label,
    scoped_position_alias,
    term_parts,
)
from app.services.knowledge.work_activities import (
    ARTIFACT_WORK,
    PRODUCT_FEATURE,
    duty_topics,
)

# One fixed projection for any new label. The trace holds field paths and
# controlled spellings, never a second copy of the resume or JD.
TERM_FIELDS = {
    "position_keys": KEY,
    "position_keywords": KEY,
    "industry_keywords": KEY,
    "skill_keywords": KEY,
    "position_topic_codes": KEY,
    "industry_topic_codes": KEY,
    "skill_topic_codes": KEY,
    "position_industry_codes": KEY,
    "position_action_keywords": KEY,
    "occupation_basis": STORED,
}
_GENERIC = frozenset(
    [
        "个人",
        "工作",
        "项目",
        "公司",
        "客户",
        "团队",
        "要求",
        "经验",
        "能力",
        "业务",
        "行业",
        "管理",
        "产品",
        "主管",
        "负责",
        "支持",
        "专员",
        "经理",
        "总监",
        "技术",
        "系统",
        "软件",
        "平台",
        "运营",
        "销售",
        "服务",
        "组织",
        "沟通",
        "工程师",
        "设计",
        "协助",
        "行政",
        "开发",
        "处理",
        "维护",
        "相关",
        "材料",
        "培训",
        "活动",
        "分析",
        "其他",
        "其它",
        "不限",
        "技能",
        "人员",
        "实习",
        "一般",
    ]
)
_NEGATIVE = re.compile(
    r"(?:未曾|未实际|未|没有|不曾|无需|不|从未)(?:参与|负责|担任|从事|使用|做过|接受|掌握|具备|涉及|接触|要求|熟悉|会)"
    r"|(?:希望|期望|计划|准备|正在学习|培训课程|只参加培训|仅参加培训|不属于|非本人|他人负责|同事负责|团队负责|团队使用|公司招聘|客户要求|招聘要求)"
    r"|(?:无|没有).{0,18}(?:经验|经历)|(?:无关|并非|不考虑|禁止|不需要)"
)
_FOREIGN = re.compile(
    r"客户(?:为|是|所属|行业)|面向|为.{1,22}(?:提供|开发|实施)|派驻|派遣|外包|驻场|驻点|服务于|供应商为|对接.{1,14}客户"
)
_OTHER = re.compile(
    r"团队(?:成员|负责|开发|使用)|同事|协助.{1,10}(?:经理|总监|主管|工程师)|招聘.{0,8}(?:人员|岗位|工程师)|其他成员"
)
_GENERIC_SECTORS = frozenset(
    [
        "咨询",
        "销售",
        "客服",
        "服务",
        "办公",
        "网络",
        "研发",
        "研究",
        "测试",
        "数据",
        "设计",
        "支持",
        "配送",
        "合同",
        "软件",
        "运营",
        "采购",
        "客户",
        "业务",
        "教学",
        "人员",
        "产品",
        "质量",
        "安全",
        "后勤",
        "资产",
        "设备",
        "文档",
        "直播",
        "机电",
        "客户服务",
    ]
)
_TITLE_PAIR = re.compile(r"([^()（）]{2,36})\s*[(（]([^()（）]{2,40})[)）]")
_CLAUSE = re.compile(r"[。；;！？!?|\n]+")
# These suffixes describe work. Match the entire object + action against a
# published position or alias, never use the suffix alone or infer seniority.
_OCCUPATIONAL_ACTIVITY = re.compile(
    r"[㐀-鿿a-z0-9]{2,12}(?:设计|开发|分析|测试|运营|销售|营销|投放|推广|策划|调研|"
    r"咨询|审计|核算|测量|测绘|采购|施工|维护|运维|管理|制作|实施|监理|规划|支持|"
    r"调试|检测|维修|编辑|审核|验收|招标|投标|核保|理赔|布线|陈列|配送|加工|"
    r"采集|调度|安装|装配|报关|招商|策展|跟单|服务|巡检|评估|研究|教学|"
    r"结算|交付|评审|编制|执行|拓展|巡查|盘点|结账|对账)"
)
_OTHER_ACTIVITY = re.compile(
    r"由.{1,12}负责|配合.{0,8}(?:部门|团队|同事)|客户(?:从事|负责|需要)|"
    r"(?:客户|团队|组员|甲方|乙方|上级|下属|导师|合作方)(?:在?项目中|曾经?|前期|后期){0,2}(?:担任|任职|作为)|"
    r"(?:参与|负责|协助)?招聘.{0,12}(?:人才|主管|设计师|工程师)|任职资格|应聘"
)
_ROLE_LEAD = (
    r"(?:^|[，,：:】\t])\s*(?:[一二三四五六七八九十\d]{1,2}[、.）)]\s*)?"
    rf"{ROLE_SUBJECT}(?:担任|任职|作为|(?:项目|本人|任职)?(?:职务|岗位|职位|角色))\s*[为：:]?\s*"
)
# These are role and sector search hints only. Each cue must be present in the
# SAME episode and may only point to an enabled, uniquely resolved concept.
_ROOM_SERVICE = r"(?:(?:开房|办理入住|入住登记)[、,，/和及与或\s]{1,3}(?:办理)?退房|退房[、,，/和及与或\s]{1,3}开房)"
_ROLES = (
    (r"仓库管理|仓库盘点|出入库|入库.{0,8}出库|库存盘点|收发货|库管", "仓库管理员"),
    (r"前端(?:开发|工程)|前端页面|网页开发|前端组件", "前端开发工程师"),
    (r"编写测试用例|执行测试用例|自动化测试|软件测试|功能测试|回归测试", "测试工程师"),
    (r"服务器运维|系统运维|运维工程|网络运维", "运维工程师"),
    (r"项目交付|项目进度管理|项目管理|项目统筹", "项目经理"),
    (r"海报设计|宣传物料设计|平面设计|视觉设计|排版设计", "平面设计师"),
    (r"客服|处理客诉|客户投诉|客户咨询|接听.{0,8}来电|电话回访", "客服专员"),
    (r"渠道销售|渠道拓展|经销商开发|开发经销商|招商签约", "渠道销售"),
    (r"门店导购|商品导购|进店顾客|到店顾客|商品陈列", "导购员"),
    (r"开发新客户|向客户销售|拜访客户|销售签单", "销售代表"),
    (r"数据分析|数据建模|数据可视化", "数据分析师"),
    (r"视频剪辑|视频后期制作|影视剪辑", "视频剪辑"),
    (r"物业管家|业主服务|服务业主", "物业管家"),
    (r"前台接待|办理入住|入住登记", "前台接待员"),
    (_ROOM_SERVICE, "酒店前台"),
    (r"(?:画图|制图|绘图)(?:和|及|与|、)放样|施工放样(?:和|及|与|、)制图", "工程制图"),
    (r"电商运营|店铺运营|电商平台运营|网店运营", "电商运营"),
    (r"公众号运营|新媒体运营|短视频运营", "新媒体运营"),
    (r"记账凭证|会计核算|财务报表|纳税申报", "会计"),
    (r"采购询价|供应商开发|采购订单", "采购专员"),
    (r"筛选简历|简历筛选|招聘面试|招聘渠道", "招聘专员"),
    (r"产品原型|产品需求文档|产品迭代", "产品经理"),
    (r"施工管理|施工组织|施工现场|现场施工|施工进度|施工方案", "施工员"),
    (r"工程造价|竣工结算|工程量清单|工程预算", "造价员"),
    (r"图纸绘制|绘制图纸|深化设计|施工图设计", "绘图员"),
    (r"活动策划|策划活动|活动执行|活动推广|活动方案", "活动策划"),
    (r"内容策划|撰写文案|文案撰写|策划文案", "文案策划"),
    (r"品牌推广|市场推广|策划推广|营销策划", "市场推广"),
    (r"直播运营|直播策划|直播间运营|直播复盘", "直播运营"),
    (r"后端开发|后端接口|后台开发|服务端开发|接口开发", "后端开发"),
    (r"系统实施|系统上线|软件部署|系统调试|实施交付", "实施工程师"),
    (r"调试设备|设备调试|设备维护|设备维修", "设备工程师"),
    (r"培训讲师|培训授课|讲授课程|课程开发", "培训讲师"),
    (r"招标文件编制|投标文件编制|编制.{0,4}标书|负责.{0,3}招投标", "招投标专员"),
    (r"担任项目负责人|本人负责整个项目|项目总负责人", "项目负责人"),
    (r"软件开发|客户端开发|系统功能开发|小程序开发", "软件开发工程师"),
)
_SECTORS = (
    (r"制造业|生产制造|生产车间|工厂生产|生产线|制造工厂", "制造业"),
    (r"商超|连锁门店|零售|便利店|超市|门店销售", "零售"),
    (r"物流配送|冷链物流|货运|仓储|仓库物流", "仓储物流"),
    (r"经销汽车|汽车销售|4s店|汽车经销", "汽车经销"),
    (r"汽车保险|车险|保险销售|保单续保", "保险"),
    (r"物业管理|物业服务|小区业主|物业管家|案场物业", "物业管理"),
    (r"餐厅|餐馆|餐饮|后厨", "餐饮"),
    (r"酒店|客房预订|办理入住", "酒店"),
    (_ROOM_SERVICE, "酒店"),
    (r"电商|网店|淘宝|天猫|拼多多|京东商城", "电子商务"),
    (r"互联网|移动应用|移动端开发|网站开发|小程序开发", "互联网"),
    (r"食品|奶粉|乳制品|婴幼儿配方乳粉|预包装食品", "食品"),
    (r"服装|服饰|女装|男装|童装", "服装"),
    (r"广告投放|广告设计|广告制作|广告营销", "广告"),
    (r"房地产开发|楼盘开发", "房地产开发"),
    (r"楼盘销售|房地产销售|地产项目|房产中介", "房地产"),
    (
        r"工程施工|建筑施工|土建|施工图|施工现场|建筑工程|竣工验收|建筑设计|桥梁工程|市政工程|房屋建筑",
        "建筑业",
    ),
    (r"建设工程施工|道路施工|市政施工|桥梁施工", "工程施工"),
    (r"律师事务所|代理诉讼|法律咨询|法律服务", "法律服务"),
    (r"医疗器械|医疗设备生产|医用耗材", "医疗器械"),
    (r"软件开发|系统开发|平台开发|接口开发|前端开发|后端开发|数据库设计", "软件开发"),
    (r"医院|临床|医护|疾病诊疗|医疗机构", "医疗"),
    (
        (
            r"课程教学|学生(?:授课|辅导|(?:寒假|暑期|暑假|课后)?作业|家长.{0,5}续课)|辅导学生|"
            r"培训学校|教研|教学设计|对外汉语(?:教学|听说)|学生咨询答疑"
        ),
        "教育",
    ),
    (r"银行业务|信贷业务|贷款审批|授信|金融服务", "金融"),
)
_SIGNALS = tuple(
    (re.compile(expr, re.IGNORECASE), name) for expr, name in _ROLES + _SECTORS
)
_LITERAL = re.compile(r"[㐀-鿿A-Za-z0-9+. #&/·()（）_-]{2,56}")
_MAX = {"industry": 14, "position": 12, "skill": 24}


def _role_priority(field, basis):
    if field in {"title", "position", "role"} or basis in {"reviewed", "declaration"}:
        return 3
    if basis in {"source_tag", "cue"}:
        return 2
    return 1


def affirmative(text):
    for sentence in _CLAUSE.split((text or "")[:4096]):
        if sentence and not _NEGATIVE.search(sentence):
            yield sentence


class _Terms:
    def __init__(self, lookup):
        self.lookup = lookup
        self.fields = defaultdict(dict)
        self.basis = []
        self.seen = set()

    def _replace_weaker_role(self, field, basis):
        """A late explicit role or controlled cue can displace an incidental mention."""
        priority = _role_priority(field, basis)
        if priority == 1:
            return False
        weakest = min(
            (v for v in reversed(self.basis) if v["kind"] == "position"),
            key=lambda v: _role_priority(v["field"], v["basis"]),
        )
        if priority <= _role_priority(weakest["field"], weakest["basis"]):
            return False
        self.basis.remove(weakest)
        self.fields["position_keywords"].pop(weakest["key"])
        self.fields["position_topic_codes"].pop(weakest["code"], None)
        self.seen.remove(("position", weakest["key"], False))
        return True

    def put(
        self, kind, source, raw, *, basis="literal", code=None, direct=False, proof=()
    ):
        if not raw:
            return
        catalog = self.lookup(kind)
        code = code if code in catalog.labels else catalog.resolve(raw)
        label = catalog.labels.get(code) or raw.strip()
        if kind == "position" and code and scoped_position_alias(raw, label):
            # Keep the literal clue. One branch of a combined alias is not proof
            # of the sector of the other branch.
            label, code = raw.strip(), None
        word = position_key(label)
        if not word or len(word) < 2 or not direct and word in _GENERIC:
            return
        if not code and (not _LITERAL.fullmatch(label) or re.search(r"\d{5}", word)):
            return
        if kind == "skill" and (
            not code or catalog.kinds.get(code) not in {"METHOD", "TOOL", "SKILL"}
        ):
            return
        linked = basis == "position_directory"
        tokens = self.fields[kind + "_keywords"]
        if (kind, word, linked) in self.seen:
            return
        if (
            not linked
            and len(tokens) >= _MAX[kind]
            and (kind != "position" or not self._replace_weaker_role(source, basis))
        ):
            return
        self.seen.add((kind, word, linked))
        if not linked:
            tokens[word] = None
        if code:
            field = "position_industry_codes" if linked else kind + "_topic_codes"
            self.fields[field][code] = None
        self.basis.append(
            {"kind": kind, "key": word, "code": code, "field": source, "basis": basis}
        )
        if proof:
            self.basis[-1]["matched"] = list(proof)

    def known(self, kind, source, code, **opts):
        if name := self.lookup(kind).labels.get(code):
            self.put(kind, source, name, code=code, **opts)

    def title(self, value, field, *, city=None, job=False, code=None):
        if not value or _NEGATIVE.search(value):
            return
        names = self.lookup("position")
        title = role_label(value, workplace=city)
        choices = term_parts(title, known=names.names) if job else (title,)
        if job and (
            "/" in title and re.search(r"(?i)c/|ui/ux|b/s|c/s|java/|ai/|web/", title)
        ):
            choices = (title,)
        if code:
            self.known("position", field, code, direct=True)
        for item in choices:
            if not item or len(item) > 56:
                continue
            # Only a verified category or an identical annotation can be removed.
            if (
                not job
                and (pair := _TITLE_PAIR.fullmatch(item))
                and (
                    (code and names.resolve(pair[2]) == code)
                    or position_key(pair[1]) == position_key(pair[2])
                )
            ):
                item = pair[1].strip()
            if len(item) >= 2 and field in ("title", "position"):
                self.fields["position_keys"][position_key(item)] = None
            self.put("position", field, item, direct=True)
            self.scan(field, item, can_role=True, skill=False)
        if code:
            self.directory(code, field)

    def directory(self, code, field):
        linked = getattr(self.lookup("position"), "industry_links", {}).get(code, ())
        if 0 < len(linked) <= 3:
            for value in linked:
                self.known("industry", field, value, basis="position_directory")

    def scan(self, field, value, *, can_role=False, skill=True):
        if not value or not isinstance(value, str):
            return
        for text in affirmative(value):
            if _OTHER.search(text) or _OTHER_ACTIVITY.search(text):
                continue
            activity_source = field.startswith(("activities.", "duties.", "outcomes."))
            if activity_source:
                for activity in duty_topics(text):
                    self.action(activity, field, "activity")
                if field.startswith("duties."):
                    for action in ACTION.finditer(text):
                        self.action(action[0], field)
            # Project clients may describe the project but never the employer.
            foreign = bool(_FOREIGN.search(text))
            product = bool(
                PRODUCT_FEATURE.search(text)
                or ARTIFACT_WORK.search(text)
                or field == "project_name"
                and re.search(r"系统|模块|平台|软件|应用|工具", text)
            )
            for kind in ("position", "industry", "skill"):
                if kind == "skill" and not skill or kind == "industry" and foreign:
                    continue
                if kind == "position" and not (
                    can_role or activity_source or field == "project_name"
                ):
                    continue
                for code, spelling in self.lookup(kind).mentions(text):
                    if (
                        spelling in _GENERIC
                        or len(spelling) < 2
                        or kind == "industry"
                        and spelling in _GENERIC_SECTORS
                    ):
                        continue
                    if (
                        kind in {"position", "skill"}
                        and (activity_source or field == "project_name")
                        and not product
                        and _OCCUPATIONAL_ACTIVITY.fullmatch(spelling)
                    ):
                        # A registered action/object pair is a retrieval topic.
                        # A project name cannot prove a role or skill practice.
                        if kind == "position":
                            self.put(
                                kind,
                                field,
                                spelling,
                                code=code,
                                basis="catalog_activity",
                            )
                            self.action(spelling, field, "activity")
                            continue
                        if self.lookup(kind).kinds.get(code) in {"SKILL", "METHOD"}:
                            self.action(spelling, field, "activity")
                    if kind == "position" and (not can_role or product):
                        continue
                    if (
                        kind == "position"
                        and field.startswith("activities.")
                        and not re.search(
                            rf"{_ROLE_LEAD}{re.escape(spelling)}(?=$|[\s，,：:（(、]|负责|承担|开展)",
                            text,
                            re.IGNORECASE,
                        )
                    ):
                        continue
                    self.put(kind, field, spelling, code=code)
            for n, (pattern, hint) in enumerate(_SIGNALS):
                kind = "position" if n < len(_ROLES) else "industry"
                if (
                    kind == "industry"
                    and (foreign or (product and hint not in {"互联网", "软件开发"}))
                ) or not (match := pattern.search(text)):
                    continue
                if kind == "position" and (
                    not self.lookup(kind).resolve(hint)
                    or field in {"company", "industry_name", "employer_industries"}
                    or product
                    and hint
                    not in {
                        "软件开发工程师",
                        "前端开发工程师",
                        "后端开发",
                        "实施工程师",
                        "测试工程师",
                    }
                ):
                    continue
                self.put(kind, field, hint, basis="cue", proof=[match[0]])

    def action(self, word, source, basis="action"):
        actions = self.fields["position_action_keywords"]
        if len(actions) >= 32 or word in actions or word == "使用":
            return
        actions[word] = None
        self.basis.append(
            {
                "kind": "action",
                "key": word,
                "code": None,
                "field": source,
                "basis": basis,
            }
        )

    def supplement(self, unit):
        """Only fill topics on the same episode. Prevent crossing actors or employers."""
        for n, event in enumerate(unit.get("events", ())):
            if (
                event.get("actor") not in {"self", "unspecified"}
                or event.get("polarity") != "positive"
            ):
                continue
            for action in event.get("actions", ()):
                if ACTION.fullmatch(action):
                    self.action(action, f"events.{n}")
        if not self.fields["industry_keywords"] and unit.get("kind") == "project":
            for item in tuple(self.basis):
                if item["kind"] == "position" and item["code"]:
                    self.directory(item["code"], item["field"])

    def sector(self, source, raw):
        names = self.lookup("industry")
        for part in term_parts(raw, known=names.names):
            if part in {"Al", "其他", "其它", "不限"} or _NEGATIVE.search(part):
                continue
            self.put("industry", source, part, direct=True)
            self.scan(source, part, skill=False)

    def result(self):
        return {
            k: list(self.fields[k]) for k in TERM_FIELDS if k != "occupation_basis"
        } | {"occupation_basis": self.basis}


def job_terms(doc, lookup, *, city=None, reviewed=()):
    out = _Terms(lookup)
    basic = doc.get("basic") or {}
    locations = [
        r.get("work_city") for r in doc.get("addresses", ()) if r.get("work_city")
    ]
    title = doc.get("title") or (doc.get("header") or {}).get("title")
    if not city and locations:
        city = next(
            (c for c in locations if role_label(title, workplace=c) != title),
            locations[0],
        )
    out.sector("industry_name", basic.get("industry_name"))
    out.known(
        "industry", "industry_name", basic.get("industry_concept_code"), direct=True
    )
    for category, code in reviewed:
        if category in ("position", "industry"):
            out.known(
                category,
                "title" if category == "position" else "industry_name",
                code,
                direct=True,
            )
    out.title(title, "title", job=True, city=city, code=basic.get("title_concept_code"))
    for n, row in enumerate(doc.get("duties", ())[:40]):
        out.scan(f"duties.{n}", row.get("text"))
    return out.result()


def episode_terms(unit, lookup, *, reviewed=None, tags=()):
    out = _Terms(lookup)
    if (unit.get("matching") or {}).get("historical"):
        return out.result()
    for i in unit.get("employer_industry_codes", ()):
        out.known("industry", "employer_industry_codes", i, direct=True)
    for name in unit.get("employer_industries", ()):
        out.sector("employer_industries", name)
    out.known(
        "industry",
        "company",
        unit.get("employer_industry_hint_code"),
        basis="sector_name",
    )
    code = unit.get("position_code") or unit.get("position_hint_code")
    out.title(unit.get("position"), "position", city=unit.get("work_city"), code=code)
    out.title(unit.get("role"), "role")
    for kind, refs in (reviewed or {}).items():
        for ref in refs:
            out.known(kind, "declaration", ref, basis="reviewed", direct=True)
    for p in unit.get("practiced_skills", ()):
        out.known("skill", "practiced_skills", p.get("concept_code"))
    if unit.get("kind") == "work" and tags:
        for kind in ("position", "industry", "skill"):
            names = lookup(kind)
            for code in dict.fromkeys(names.tag_refs.get(tag) for tag in tags):
                if code and names.labels.get(code) not in _GENERIC:
                    out.known(kind, "work_tags", code, basis="source_tag")
    for field in ("project_name", "department"):
        out.scan(field, unit.get(field), can_role=field == "department", skill=False)
    if unit.get("kind") == "work" and not any(
        _FOREIGN.search(unit.get(f) or "")
        for f in ("department", "position", "role", "company")
    ):
        out.scan("company", unit.get("company"), skill=False)
    for field in ("activities", "outcomes", "environment", "context", "business"):
        for n, part in enumerate((unit.get(field) or [])[:40]):
            if field == "activities" and isinstance(part, str):
                for kind, _, label in episode_declarations(
                    {"responsibilities": part}, for_search=True
                ):
                    out.put(
                        kind, f"activities.{n}", label, basis="declaration", direct=True
                    )
            out.scan(
                f"{field}.{n}",
                part,
                can_role=field == "activities",
                skill=field in ("activities", "outcomes", "environment"),
            )
    out.supplement(unit)
    if not code:
        for item in tuple(out.basis):
            if (
                item["kind"] == "position"
                and item["code"]
                and item["field"] in ("position", "role")
            ):
                out.directory(item["code"], item["field"])
    return out.result()
