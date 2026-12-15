from enum import StrEnum


class ResponseStatus(StrEnum):
    """接口调用结果，ok 表示成功，error 表示失败。"""

    OK = "ok"
    ERROR = "error"
