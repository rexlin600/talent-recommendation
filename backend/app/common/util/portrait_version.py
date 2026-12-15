"""Prevent an older generator from replacing a newer published portrait."""

import re

from sqlalchemy import Integer, case, cast, func, true


def _numbered(version):
    return re.fullmatch(r"(.*\D)([0-9]+)", version or "")


def newer_generator(stored, current):
    prior, running = _numbered(stored), _numbered(current)
    return bool(
        prior and running and prior[1] == running[1] and int(prior[2]) > int(running[2])
    )


def supported_generator(column, current):
    """SQL equivalent of 'not newer_generator'; also admits unversioned legacy rows."""
    running = _numbered(current)
    if not running:
        return true()
    prefix = running[1]
    number = case(
        (
            column.regexp_match("^" + re.escape(prefix) + "[0-9]+$"),
            cast(func.substr(column, len(prefix) + 1), Integer),
        ),
        else_=0,
    )
    return number <= int(running[2])
