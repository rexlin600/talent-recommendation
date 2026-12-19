"""Offline, reproducible selection of local materials. No samples or paths are persisted."""

import contextlib
import hashlib
import heapq
import logging
import os
import re
import subprocess
import tempfile
import warnings
from collections import Counter
from pathlib import Path

from sqlalchemy import create_engine

from app.common.util.resume_file_util import docx_text
from app.core.config import Settings
from app.schemas.resume.profile import ResumeProfile
from app.services.job.parsing import extract_job_documents, parse_job_document
from app.services.resume.parsing import Parser

SEED = b"recommendation-rules-6.1/20261218/"


def sample(root: Path, limits: dict[str, int]):
    selected = {suffix: [] for suffix in limits}
    total = Counter()
    for base, _, files in os.walk(root):
        for filename in files:
            if filename.startswith((".", "~$")):
                continue
            suffix = filename.rsplit(".", 1)[-1].lower()
            if suffix not in limits:
                continue
            path = Path(base, filename)
            total[suffix] += 1
            digest = hashlib.sha256(
                SEED + path.relative_to(root).as_posix().encode("utf-8")
            ).digest()
            item = -int.from_bytes(digest), path
            heap = selected[suffix]
            if len(heap) >= limits[suffix] and item <= heap[0]:
                continue
            if path.is_symlink():
                continue
            if len(heap) < limits[suffix]:
                heapq.heappush(heap, item)
            else:
                heapq.heappushpop(heap, item)
    if any(len(selected[k]) < n for k, n in limits.items()):
        raise ValueError("样本不足，无法按指定分层抽取")
    return [
        path
        for _, path in sorted(
            (p for heap in selected.values() for p in heap), reverse=True
        )
    ], dict(total)


RESUMES = {"html": 871, "pdf": 124, "jpg": 3, "docx": 1, "png": 1}


@contextlib.contextmanager
def local_only():
    # Silence third-party extraction diagnostics. They may include source text.
    level = logging.root.manager.disable
    try:
        logging.disable(logging.CRITICAL)
        with warnings.catch_warnings():
            warnings.simplefilter("ignore")
            yield
    finally:
        logging.disable(level)


@contextlib.contextmanager
def vision(enabled):
    """macOS Vision is optional. Pass bytes via stdin, never source paths."""
    if not enabled:
        yield None
        return
    with tempfile.TemporaryDirectory() as folder:
        binary = Path(folder) / "reader"
        subprocess.run(
            ["swiftc", Path(__file__).with_name("vision.swift"), "-o", binary],
            check=True,
            timeout=120,
        )
        yield binary


def supplement(blob, ext, reader):
    if ext == "docx":
        return docx_text(blob), True
    if not reader:
        return None

    def read(image):
        return subprocess.run(
            [reader],
            input=image,
            stdout=subprocess.PIPE,
            stderr=subprocess.DEVNULL,
            check=True,
            timeout=90,
        ).stdout.decode("utf8")

    if ext in ("png", "jpg"):
        return read(blob), True
    if ext == "pdf":
        from io import BytesIO

        import pypdfium2 as pdfium

        pages, complete = [], True
        with pdfium.PdfDocument(blob) as doc:
            if not 0 < len(doc) <= 40:
                return None
            for idx in range(len(doc)):
                with contextlib.closing(doc[idx]) as page:
                    scale = min(3.0, 3000 / max(page.get_size()))
                    with (
                        contextlib.closing(page.render(scale=scale)) as bmp,
                        bmp.to_pil() as pic,
                        BytesIO() as out,
                    ):
                        pic.convert("RGB").save(out, "JPEG", quality=90, optimize=True)
                        text = read(out.getvalue())
                        if not text.strip() and pic.convert("L").getextrema()[0] < 210:
                            complete = False
                        pages.append(text)
        return "\n".join(pages), complete
    return None


def jobs(source):
    for owner, path in enumerate(source, 1):
        documents = extract_job_documents(path.read_bytes(), "job.xlsx")
        if len(documents) != 1:
            raise ValueError("每个文件须对应一个岗位")
        yield owner, parse_job_document(documents[0]), documents[0].raw_text


def profiles(source, reader, counters):
    engine = create_engine("sqlite:///:memory:")
    parser = Parser(
        Settings(
            _env_file=None, resume_parser_cloud_enabled=False, dashscope_api_key=None
        ),
        engine,
    )
    seen = set()
    try:
        for owner, path in enumerate(source, 1):
            ext = path.suffix[1:].lower()
            counters[ext + ".attempted"] += 1
            record = {"file_extension": ext, "file_name": "material." + ext}
            try:
                blob = path.read_bytes()
                key = hashlib.sha256(blob).digest()
                if key in seen:
                    counters["duplicate_bytes"] += 1
                    continue
                seen.add(key)
                result = parser.parse(record, owner, blob)
                # Match the archive writer. A PDF text layer can produce an
                # empty Pydantic object even when the file is readable by OCR.
                if result.failure_code in {"CLOUD_REQUIRED", "NO_PROFILE"} or (
                    not result.failure_code and result.profile == ResumeProfile()
                ):
                    counters[ext + ".needs_text"] += 1
                    if value := supplement(blob, ext, reader):
                        value, complete = value
                        if not value.strip():
                            counters[ext + ".unreadable"] += 1
                            continue
                        result = parser.parse(
                            record | {"reusable_raw_text": value}, owner, None
                        )
                        result.extraction_complete = (
                            result.extraction_complete and complete
                        )
                        if (
                            result.profile
                            and result.profile != ResumeProfile()
                            and not result.failure_code
                        ):
                            counters[ext + ".supplemented"] += 1
                if (
                    result.failure_code
                    or not result.profile
                    or result.profile == ResumeProfile()
                ):
                    counters[ext + "." + str(result.failure_code or "no_profile")] += 1
                    continue
            except Exception as exc:  # noqa: BLE001 — retain failed formats by type only.
                counters[ext + "." + type(exc).__name__] += 1
                continue
            p = result.profile
            # An occurrence in a transcript does not prove ownership or scope.
            counters["with_industry_field_hint"] += bool(
                re.search(
                    r"(?:公司行业|所属行业|企业行业|雇主行业|所在行业)\s*[:：\s]"
                    r'|"(?:industry|industryName|companyIndustry)"\s*:\s*"[^"]+"',
                    result.raw_text or "",
                )
            )
            counters[ext + ".parsed"] += 1
            counters["profiles"] += 1
            counters["work"] += len(p.work)
            counters["project"] += len(p.projects)
            counters["with_work"] += bool(p.work)
            counters["with_project"] += bool(p.projects)
            counters["with_experience"] += bool(p.work or p.projects)
            counters["with_text"] += any(
                r.responsibilities
                or getattr(r, "work_content", None)
                or getattr(r, "project_content", None)
                for r in p.work + p.projects
            )
            counters["warnings"] += bool(result.warnings)
            counters["incomplete"] += not result.extraction_complete
            yield owner, p, result.extraction_complete
    finally:
        engine.dispose()
