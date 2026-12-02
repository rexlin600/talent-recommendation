from enum import IntEnum


class ResumeStatus(IntEnum):
    PENDING = 1
    PARSING = 2
    PARSED = 3
    FAILED = 4
    REVIEW = 5
    INVALID = 6


class ParseStatus(IntEnum):
    PENDING = 1
    RUNNING = 2
    SUCCEEDED = 3
    FAILED = 4
    CANCELLED = 5


class ResumeChannel(IntEnum):
    MANUAL = 100
    BOSS = 201
    ZHILIAN = 202
    TONGCHENG = 203
    YUPAO = 204
    LAGOU = 205
    LIEPIN = 206
    JOB51 = 207
    GANJI = 208
    OTHER_RECRUITMENT = 209
    XIAOHONGSHU = 300
    KUAISHOU = 301
    DOUYIN = 302
    WECHAT = 303
    WEIBO = 304
    ZHIHU = 305
    OTHER_SOCIAL = 306
    BOSS_AUTOMATED = 401
    TONGCHENG_AUTOMATED = 402
    ZHILIAN_AUTOMATED = 403
    OTHER = 500

    @property
    def platform_code(self) -> int:
        if 201 <= self <= 208 or 300 <= self <= 305:
            return self.value
        return {401: 201, 402: 203, 403: 202}.get(self.value, self.OTHER.value)


class IngestMethod(IntEnum):
    UPLOAD = 1
    PLATFORM_DOWNLOAD = 2
    AUTOMATED = 3
    SOCIAL = 4
    OTHER = 5
