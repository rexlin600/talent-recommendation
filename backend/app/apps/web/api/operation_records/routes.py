"""Shared operation-history endpoint, separate from parse attempts."""

from typing import Annotated

from fastapi import APIRouter, Path, Request

from app.apps.web.api.dependencies import get_job_service, get_resume_service
from app.apps.web.api.parameters import DocumentPurpose
from app.common.util.request_util import RequestId
from app.schemas.common.identifiers import RecordId
from app.schemas.common.operation_records import OperationRecord
from app.schemas.common.response import ApiResponse

router = APIRouter(prefix="/operation-records", tags=["操作记录"])


@router.get(
    "/{purpose}/{record_id}",
    operation_id="listOperationRecords",
    summary="查看操作记录",
)
def list_operation_records(
    purpose: Annotated[DocumentPurpose, Path(description="档案类型：简历或岗位")],
    record_id: Annotated[RecordId, Path(description="档案标识")],
    request: Request,
    request_id: RequestId,
) -> ApiResponse[list[OperationRecord]]:
    """读取指定简历或岗位的操作记录，按最新操作优先返回。"""
    if purpose == "resume":
        records = get_resume_service(request).activity(record_id)
    else:
        records = [
            OperationRecord.model_validate(row, from_attributes=True)
            for row in get_job_service(request).activity(int(record_id))
        ]
    return ApiResponse[list[OperationRecord]].ok(records, request_id)
