"""Separate evidence-backed preferences from notes retained only in the job description."""

import re
from dataclasses import dataclass, replace
from functools import lru_cache
from unicodedata import normalize


@dataclass(frozen=True)
class Check:
    key: str
    mode: str
    guidance: str
    minimum: int = 0
    maximum: int | None = None
    branches: tuple = ()

    @property
    def automatic(self):
        return self.mode == "automatic"


def clean(label):
    text = normalize("NFKC", label).lower()
    return re.sub(r"\s+", "", re.sub(r"[—–~]|(?<=\d)至(?=\d)", "-", text)).strip("。;")


_SECTORS = {
    "珠宝": r"珠宝|黄金首饰|金银首饰|金饰",
    "奢侈品": r"奢侈品|奢品",
    "中高端设计师品牌": r"中高端设计师品牌|高端设计师品牌",
    "商业地产": "商业地产",
    "写字楼": "写字楼",
    "购物中心": "购物中心",
    "3c数码": r"3c数码|3c电子|3c产品|数码产品|消费电子|3c",
}
_ACTIVITIES = {
    "销售": r"销售|导购|零售|售卖",
    "零售": r"零售|门店销售|导购|专柜销售|柜台销售",
    "招商运营": r"招商(?:及|与|和|、|兼)?运营",
    "直播": r"直播|主播|助播",
}


def _branches(text):
    """An OR of branches. Each branch needs a sector AND activity in the same job."""
    groups = []
    # A trailing shared activity can apply to a list of alternative sectors.
    alternatives = re.split("或者|或", text)
    if len(alternatives) > 1 and all(
        s in _SECTORS for item in alternatives[:-1] for s in item.split("、")
    ):
        alternatives = ["、".join(alternatives)]
    for choice in alternatives:
        part = choice.removesuffix("经验")
        activity = next((a for a in _ACTIVITIES if part.endswith(a)), None)
        if not activity:
            return ()
        sectors = part.removesuffix(activity).split("、")
        if not all(sector in _SECTORS for sector in sectors):
            return ()
        groups.extend((_SECTORS[s], _ACTIVITIES[activity]) for s in sectors)
    return tuple(groups)


@lru_cache(maxsize=1024)
def parse_check(text):
    label = clean(text)
    if (
        re.search(
            r"试岗|[纹文]身|个人能力(?:较为)?突出|形象良好|个人沟通表达以及明确的职业规划",
            label,
        )
        or re.fullmatch(r"介意.+内催等经历", label)
        or label.startswith("简历+电话初筛即核验乙方背景")
    ):
        return Check("note", "source", "仅保留岗位原文。")
    if label in {"公办学校", "公办院校", "公办高校"}:
        return Check(
            "public", "automatic", "核对同一段学历对应院校的办学性质与名录依据。"
        )
    if label in {"之前做纯管理的不要", "不要纯管理经验", "纯管理勿投"}:
        return Check(
            "operations",
            "automatic",
            "核对本人实际拣货、理货、分拣等一线作业，管理团队不能替代实操。",
        )
    if m := re.fullmatch(r"(\d+)-(\d+)年(以上)?(.+经验)", label):
        a, b = int(m[1]), int(m[2])
        if a > b or b <= 0:
            return None
        if m[3]:
            return Check(
                "ambiguous_years",
                "conflict",
                f"「{a}–{b}年以上」同时表示区间和下限，需招聘方校准年限后再判断。",
            )
        if choices := _branches(m[4]):
            return Check(
                "duration",
                "automatic",
                f"同段任职须同时证明品类和职能。各替代分支分别核算 {a}–{b} 年，重叠月份不重复。",
                a * 12,
                b * 12,
                choices,
            )
    if (m := re.fullmatch(r"([1-9]\d*)年以上(.+经验)", label)) and (
        choices := _branches(m[2])
    ):
        return Check(
            "duration",
            "automatic",
            f"同一段任职需证明行业场景和职责，去重后至少 {m[1]} 年。",
            int(m[1]) * 12,
            None,
            choices,
        )
    if re.fullmatch(
        r"只看甲方经验:(?:电销、电话客服、话务员、客服热线)(?:\(非金融行业亦可\))?",
        label,
    ):
        return Check(
            "principal",
            "automatic",
            "在同一段任职中核对甲方身份和电销、电话客服、话务员或客服热线岗位。",
        )
    if re.fullmatch(r"(?:调剂员正式)?中药房、代煎中心相关经验", label):
        return Check(
            "pharmacy",
            "automatic",
            "核对中药房或代煎中心实际任职和相关工作，专业、课程、求职意向不计。",
        )
    if re.fullmatch(r"(?:门店)?店长:家装旧改、局改施工管理经验", label):
        return Check(
            "construction", "automatic", "同段家装旧改或局改任职中核实施工管理职责。"
        )
    if re.fullmatch(r"(?:家装)?设计师:家装旧改、局改(?:toc|to-c|2c)设计经验", label):
        return Check(
            "design",
            "automatic",
            "同段家装旧改或局改任职中核实面向个人客户的设计职责。",
        )
    return None


def preference_check(row):
    """Only fully automatic positive evidence can add a preference hit."""
    if row.get("tier") == "preferred":
        check = check_for(row | {"tier": "hard"})
        if check and check.automatic:
            return check
    return None


def check_for(row):
    if (
        row.get("tier") != "hard"
        or row.get("basis") != "explicit"
        or row.get("kind")
        not in {"experience", "other", "school_tier", "education_mode"}
        or not row.get("enabled", True)
        or row.get("rule")
        or row.get("experience_group")
        or any(
            row.get(k) is not None
            for k in (
                "min_value",
                "max_value",
                "recency_months",
                "min_proficiency_code",
            )
        )
    ):
        return None
    if row["kind"] == "education_mode":
        if row["label"] == "统招本科" and any(
            re.fullmatch(
                r"公办(?:学校|高校|院校)[,，、\s]+统招本科", p.get("quote", "")
            )
            for p in row.get("evidence", ())
            if p.get("source_table") == "job_parse_snapshot"
        ):
            return Check(
                "admission",
                "automatic",
                "须在同一段公办本科经历中举证统招。全日制不能替代统招。",
                minimum=3,
            )
        return None
    check = parse_check(row["label"])
    if check and check.key == "public" and row.get("school_degree") == "本科":
        check = replace(
            check,
            minimum=3,
            guidance="核对本人本科院校的公办性质。统招和办学性质分别举证。",
        )
    return check
