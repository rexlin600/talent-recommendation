"""各业务域共用的 API 数据约束和字段序列化规则。"""

from decimal import Decimal
from typing import Annotated, Literal

from pydantic import BaseModel, ConfigDict, Field, StringConstraints
from pydantic.alias_generators import to_camel

Reason = Annotated[
    str, StringConstraints(strip_whitespace=True, min_length=1, max_length=1000)
]
Name = Annotated[str, StringConstraints(strip_whitespace=True, max_length=192)]
RequiredName = Annotated[Name, StringConstraints(min_length=1)]
LongText = Annotated[str, StringConstraints(max_length=16000)]
Salary = Annotated[Decimal, Field(ge=0, max_digits=12, decimal_places=2)]
Precision = Literal[1, 2, 3]


class ApiModel(BaseModel):
    """接收 Python 字段名和 camelCase 别名，拒绝未声明字段。"""

    model_config = ConfigDict(
        alias_generator=to_camel, populate_by_name=True, extra="forbid"
    )
