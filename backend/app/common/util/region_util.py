"""Compare administrative region codes at the precision recorded by both sides."""

MUNICIPALITIES = frozenset({"110000", "120000", "310000", "500000"})


def city_scope_code(code: str) -> str | None:
    """Project a six-digit region to its city, keeping the original for exact checks."""
    if (
        not isinstance(code, str)
        or len(code) != 6
        or not code.isascii()
        or not code.isdigit()
        or code[0] == "0"
    ):
        return None
    province = code[:2] + "0000"
    if province in MUNICIPALITIES:
        return province
    if code == province:
        return None
    # Province-administered counties such as 429006 do not share a city 429000.
    if code[2:4] == "90":
        return None if code.endswith("00") else code
    return code[:4] + "00"


def _region_precision(code):
    if len(code) == 6 and code.endswith("0000"):
        return 2
    if len(code) == 6 and code.endswith("00"):
        return 4
    return len(code)


def regions_agree(target, actual):
    target_length = _region_precision(target)
    actual_length = _region_precision(actual)
    common = min(actual_length, target_length)
    if target[:common] != actual[:common]:
        return False
    return True if actual_length >= target_length else None
