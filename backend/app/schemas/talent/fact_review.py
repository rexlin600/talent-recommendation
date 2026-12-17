"""Review contract for person-level, cited facts. No job or customer fields."""

from datetime import date
from typing import Literal

from pydantic import Field, model_validator

from app.schemas.common.identifiers import RecordId
from app.schemas.common.model import ApiModel
from app.schemas.job.scoring import Limit, RequestKey, Section

ReviewState = Literal[
    "pending", "approved", "published", "rejected", "revoked", "invalid"
]


class ReviewedValue(ApiModel):
    """确认标准定义及其有明确依据的值。"""

    code: str = Field(
        pattern=r"^[A-Z][A-Z0-9_.]{1,47}$", description="已注册的事实编码"
    )
    part: str = Field(pattern=r"^[a-z][a-z0-9_]{0,47}$", description="该事实的属性编码")
    version: int = Field(ge=1, description="本次确认使用的标准定义版本")
    value_code: str | None = Field(
        None, min_length=1, max_length=64, description="明确披露的枚举值或标准目录编码"
    )
    value_num: Limit | None = Field(None, description="换算至定义单位的数值")
    value_date: date | None = Field(None, description="证据明确到日的实际日期")
    unit: str | None = Field(None, max_length=16, description="与定义一致的标准单位")
    valid_from: date | None = Field(None, description="材料明确的有效期起始日")
    valid_to: date | None = Field(None, description="材料明确的有效期截止日")

    @model_validator(mode="after")
    def check(self):
        from app.common.fact_definitions import definition

        spec = definition(self.code, self.part)
        if (
            not spec
            or self.version != spec.version
            or spec.unit != self.unit
            or (self.value_num is not None) != (spec.operator == "range")
            or (self.value_date is not None) != (spec.operator == "on_or_after")
            or (self.value_code is not None) != (spec.operator == "in")
            or (self.valid_from and self.valid_to and self.valid_from > self.valid_to)
        ):
            raise ValueError("请按当前事实定义核对证据、值、单位和生效时间。")
        if self.value_code:
            import re

            if not re.fullmatch(r"[a-zA-Z0-9._:+/-]{1,64}", self.value_code):
                raise ValueError("请使用标准编码。")
            if self.part == "license_class" and not re.fullmatch(
                r"[A-Z][1-9]?", self.value_code
            ):
                raise ValueError("请输入准驾车型编码。")
            if self.part == "accepted" and self.value_code not in ("true", "false"):
                raise ValueError("请明确本人接受或拒绝。")
        return self


class FactReviewAction(ApiModel):
    """以审核人当前看到的材料做并发校验。"""

    request_id: RequestKey = Field(description="审核请求的幂等键")
    expected_version: int = Field(ge=1, description="审核页读取的行版本")
    evidence_digest: str = Field(
        pattern=r"^[0-9a-f]{64}$", description="当前已核实的资料修订和证据摘要"
    )
    action: Literal["approve", "reject", "revoke"] = Field(
        description="核准、驳回或撤回"
    )
    reason: str = Field(
        min_length=2, max_length=512, description="本次审核的依据或纠错原因"
    )
    value: ReviewedValue | None = Field(
        None, description="仅核准时填写已登记的属性与本人事实值"
    )


class FactReviewItem(ApiModel):
    """本人资料产生的事实候选和当前发布状态。"""

    id: RecordId = Field(description="审核记录编号")
    talent_id: RecordId = Field(description="所属人才编号")
    state: ReviewState = Field(description="待核、待发布、已发布、驳回、撤回或已失效")
    row_version: int = Field(description="当前审核版本")
    section: Section = Field(description="证据所属资料章节")
    description: str | None = Field(None, description="来源仍有效时显示的独立事实")
    evidence: str | None = Field(None, description="当前可核实的脱敏原文")
    revision: int = Field(description="证据所在资料修订号")
    evidence_digest: str = Field(description="本次审核所绑定的来源与正文摘要")
    value: ReviewedValue | None = Field(None, description="已核准的事实属性和值")
    reason: str | None = Field(None, description="最近一次审核或失效说明")
    profile_version: int | None = Field(None, description="已写入信号的画像版本")


class FactDefinitionView(ApiModel):
    """可用于核实的已登记人才事实定义。"""

    semantic: bool = Field(False, description="是否允许用本人经历语义补充检索")
    code: str = Field(description="事实编码")
    part: str = Field(description="属性编码")
    title: str = Field(description="属性名称")
    operator: Literal["evidence", "range", "in", "on_or_after"] = Field(
        description="声明、数值、枚举或日期"
    )
    sections: list[Section] = Field(description="可接受的本人证据范围")
    unit: str | None = Field(None, description="标准数值单位")
    version: int = Field(description="当前定义版本")


class FactReviewPage(ApiModel):
    """授权范围内的事实审核列表、可选属性与后续游标。"""

    items: list[FactReviewItem] = Field(description="审核记录，失去授权的原文不返回")
    definitions: list[FactDefinitionView] = Field(description="可用的标准定义")
    next_cursor: RecordId | None = Field(None, description="下一页起始游标")
