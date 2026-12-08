"""Compare administrative region codes at the precision recorded by both sides."""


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
