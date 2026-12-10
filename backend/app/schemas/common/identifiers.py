"""Wire representation shared by API fields backed by positive BIGINT identifiers."""

from typing import Annotated

from pydantic import AfterValidator, StringConstraints

from app.common.constants.validation_constants import IDENTIFIER_PATTERN, MAX_SIGNED_ID


def _signed_bigint(value: str) -> str:
    if int(value) > MAX_SIGNED_ID:
        raise ValueError("ID 超出范围")
    return value


# Keep IDs as decimal strings so JavaScript clients retain all 64 bits of precision.
RecordId = Annotated[
    str,
    StringConstraints(pattern=IDENTIFIER_PATTERN),
    AfterValidator(_signed_bigint),
]
