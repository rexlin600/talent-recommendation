from enum import IntEnum


class ResumeStatus(IntEnum):
    """简历状态 1 待解析、2 解析中、3 已入库、4 解析失败、5 待复核、6 无效"""

    PENDING = 1
    PARSING = 2
    PARSED = 3  # 当前简历已确认入库。
    FAILED = 4
    REVIEW = 5
    INVALID = 6


class ParseStatus(IntEnum):
    """任务状态 1 待执行、2 执行中、3 成功、4 失败、5 已取消"""

    PENDING = 1
    RUNNING = 2
    SUCCEEDED = 3
    FAILED = 4
    CANCELLED = 5


class ResumeChannel(IntEnum):
    """建档渠道 100 手动导入、201 BOSS直聘、202 智联招聘、203 58同城、204 鱼泡网、205 拉勾网、206 猎聘、207 前程无忧、208 赶集网、209 其他招聘平台、300 小红书、301 快手、302 抖音、303 微信公众号、304 微博、305 知乎、306 其他新媒体、401 BOSS自动化、402 58同城自动化、403 智联招聘自动化、500 其他。"""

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
    """简历接入方式，1 手动上传、2 平台下载、3 自动化抓取、4 新媒体线索、5 其他。"""

    UPLOAD = 1
    PLATFORM_DOWNLOAD = 2
    AUTOMATED = 3
    SOCIAL = 4
    OTHER = 5
