"""Per-request wall time and ES-reported task time. Parallel work may overlap."""

from collections import Counter
from contextlib import contextmanager
from contextvars import ContextVar
from dataclasses import dataclass, field
from threading import Lock
from time import perf_counter


@dataclass
class Timings:
    wall: Counter = field(default_factory=Counter)
    search: Counter = field(default_factory=Counter)
    lock: Lock = field(default_factory=Lock)

    def add(self, name, ms, *, search=False):
        with self.lock:
            (self.search if search else self.wall)[name] += ms

    def result(self):
        return {k: round(v, 3) for k, v in self.wall.items()}


_current = ContextVar("recommendation_timings", default=None)


@contextmanager
def measure():
    times = Timings()
    token = _current.set(times)
    try:
        yield times
    finally:
        _current.reset(token)


@contextmanager
def phase(name):
    times = _current.get()
    if times is None:
        yield
        return
    start = perf_counter()
    try:
        yield
    finally:
        times.add(name, (perf_counter() - start) * 1000)


def search_time(name, response):
    times = _current.get()
    if times is not None and "took" in response:
        times.add(name, response["took"], search=True)
