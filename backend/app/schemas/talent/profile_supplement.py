from typing import Annotated, Literal

from pydantic import Field, StringConstraints

from app.schemas.common.identifiers import RecordId
from app.schemas.common.model import ApiModel

SupplementSource = Literal[
    "resume_certificate",
    "resume_award",
    "resume_skill",
    "resume_language",
    "resume_education",
    "resume_work_experience",
    "resume_project_experience",
]


class SupplementSourceKey(ApiModel):
    """补充材料的来源定位和修订号。"""

    source_type: SupplementSource = Field(description="业务来源类型或记录表名")
    resume_id: RecordId = Field(description="简历 ID")
    record_id: RecordId = Field(description="来源表中的记录 ID")
    revision: int = Field(strict=True, ge=0, description="当前记录修订号，更新时需校验")
    content_hash: str = Field(
        pattern=r"^[0-9a-f]{64}$", description="输入内容的校验摘要"
    )
    supplement_id: RecordId | None = Field(
        default=None, description="关联的人才画像补充采纳记录 ID"
    )


class SupplementCandidate(SupplementSourceKey):
    """可由其他简历补充的事实。"""

    source_file_name: str | None = Field(
        default=None, description="补充事实所属简历的脱敏文件名"
    )
    label: str = Field(description="面向用户展示的名称")
    detail: str = Field(description="补充说明")


class SupplementDecision(SupplementSourceKey):
    """采纳或撤销指定来源的补充事实。"""

    adopt: bool = Field(strict=True, description="是否采纳此条补充事实")
    reason: Annotated[
        str, StringConstraints(strip_whitespace=True, min_length=1, max_length=500)
    ] = Field(description="审核决定或处理结果的依据")
