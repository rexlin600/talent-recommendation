import re

MAX_SIGNED_ID = 9_223_372_036_854_775_807
IDENTIFIER_PATTERN = r"^[1-9][0-9]{0,18}$"

MOBILE_RE = re.compile(r"(?<!\d)(?:\+?86[ -]?)?1[3-9]\d(?:[ -]?\d){8}(?!\d)")
EMAIL_RE = re.compile(r"[\w.%+-]+@[\w.-]+\.[A-Za-z]{2,}", re.ASCII)
PRIVATE_RE = re.compile(
    r"(?i)(?:微信号?|wechat|qq|固定电话|联系电话|电话|手机(?:号码?)?|电子邮箱|邮箱|phone|mobile|e-mail)"
    r"\s*[:：]\s*[^,，;；\n]+"
)
