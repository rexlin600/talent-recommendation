import re
import unicodedata

from app.common.constants.validation_constants import EMAIL_RE, MOBILE_RE, PRIVATE_RE


def clean_keyword(value):
    return " ".join(
        unicodedata.normalize("NFKC", value or "").strip().casefold().split()
    )


def normalize_phone(value):
    match = MOBILE_RE.fullmatch(unicodedata.normalize("NFKC", value).strip())
    if match is None:
        return None
    return re.sub(r"\D", "", match.group())[-11:]


def scrub(value: str) -> str:
    return PRIVATE_RE.sub(
        "[联系方式]", EMAIL_RE.sub("[邮箱]", MOBILE_RE.sub("[电话]", value))
    )
