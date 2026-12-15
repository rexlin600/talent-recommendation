"""Opt-in request diagnostics. Never retain headers, vector values, hits or identities."""

from contextlib import contextmanager
from contextvars import ContextVar
from time import perf_counter

_sink = ContextVar("recommendation_trace", default=None)


@contextmanager
def observe(sink):
    token = _sink.set(sink)
    try:
        yield
    finally:
        _sink.reset(token)


def event(name, **values):
    sink = _sink.get()
    if sink is not None:
        sink({"event": name, **values})


def elapsed(start):
    return round((perf_counter() - start) * 1000, 3)


class Attempt:
    """Propagate only the diagnostic sink into the worker, including late completions."""

    def __init__(self, sink, index, kind, depth, role):
        self.sink = sink
        self.data = {
            "event": "read",
            "lane": index,
            "kind": kind,
            "depth": depth,
            "role": role,
        }
        self.submitted = perf_counter()

    def run(self, operation, *args):
        token = _sink.set(self.sink)
        self.data["queue"] = elapsed(self.submitted)
        try:
            answer = operation(*args)
            self.data["outcome"] = "ok"
            return answer
        except Exception as exc:
            self.data["outcome"] = type(exc).__name__
            raise
        finally:
            self.data["total"] = elapsed(self.submitted)
            _sink.reset(token)
            self.sink(self.data)


def attempt(index, kind, depth, role):
    if (sink := _sink.get()) is not None:
        return Attempt(sink, index, kind, depth, role)
    return None


def submit(pool, lane, kind, depth, role, fn, *args):
    trace = attempt(lane, kind, depth, role)
    if trace is None:
        return pool.submit(fn, *args)
    return pool.submit(trace.run, fn, *args)
