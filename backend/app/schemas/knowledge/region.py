from typing import Literal

from pydantic import Field

from app.schemas.common.model import ApiModel


class RegionOption(ApiModel):
    """行政区划的标准编码、名称和上级关系。"""

    code: str = Field(description="标准词或业务类别编码")
    name: str = Field(description="行政区划名称")
    parent_code: str | None = Field(description="上级行政区划编码")
    level_no: Literal[1, 2, 3] = Field(description="层级编号")
    aliases: list[str] = Field(description="别名")
