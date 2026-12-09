"""Orchestrate local extraction and optional Bailian resume parsing."""

from collections.abc import Callable, Mapping
from logging import getLogger
from pathlib import PurePath
from typing import Any

from pydantic import ValidationError
from sqlalchemy import Engine

from app.common.constants.resume_parser_constants import (
    CLOUD_PROMPT_REVISION,
    IMAGE_ENCODING_NOTICE,
    IMAGE_SUFFIXES,
    LOCAL_VERSION,
    MAX_MARKUP,
    REVIEW_INVALID_CONTACT,
    REVIEW_MISSING,
    REVIEW_PROOF,
    REVIEW_UNSUPPORTED_FIELDS,
)
from app.common.constants.validation_constants import EMAIL_RE, MOBILE_RE
from app.common.util.resume_file_util import (
    SourceText,
    decode_text,
    detect_format,
    docx_text,
    ensure_size,
    format_differs,
    html_source,
    mail_text,
    source_text,
    validate_pdf,
    vision_image,
    xml_text,
)
from app.common.util.resume_header_identity import recover_header_identity
from app.common.util.resume_mapping_util import (
    apply_html_template_fields,
    apply_source_demographics,
    map_local_profile,
    mapping_instruction,
    parse_structured_profile,
    validate_structured_mapping,
)
from app.common.util.resume_pdf import pdf_source
from app.common.util.resume_profile_util import profile_has_sufficient_evidence
from app.core.config import Settings
from app.exception.resume_errors import CloudError, ParseFailure
from app.schemas.resume.parsing import ParseOutcome, ResumeFormat
from app.schemas.resume.profile import ResumeProfile
from app.services.resume.cloud import CloudResume

logger = getLogger(__name__)


class Parser:
    def __init__(self, settings: Settings, engine: Engine):
        self.settings = settings
        self.cloud = CloudResume(settings, engine)

    def cleanup(self, limit: int) -> dict[str, int]:
        return self.cloud.cleanup(limit)

    def _cloud_parser_version(self) -> str:
        return self.settings.resume_mapping_model[:64 - len(CLOUD_PROMPT_REVISION)] + CLOUD_PROMPT_REVISION

    def parse(
        self,
        record: Mapping[str, Any],
        task_id: int,
        blob: bytes | None,
        *,
        restored_html: SourceText | None = None,
        on_extracted: Callable[[SourceText, str], bool] | None = None,
    ) -> ParseOutcome:
        version = LOCAL_VERSION
        source = None
        fallback = None
        mapped = None
        try:
            content = record.get("structured_content")
            if content is not None:
                return parse_structured_profile(content)
            reusable = record.get("reusable_raw_text")
            if isinstance(reusable, str) and reusable.strip():
                warnings = record.get("reusable_warnings") or []
                source = source_text(
                    reusable, [item for item in warnings if isinstance(item, str)]
                )
                if restored_html is not None and restored_html.value == reusable:
                    source.html_observations = restored_html.html_observations
                if (
                    str(record.get("file_extension") or "").lower().lstrip(".")
                    in IMAGE_SUFFIXES
                ):
                    source.pages = [(0, len(source.value), 1)]
            elif (record.get("credentials") or {}).get(
                "inputKind"
            ) == "paste" and blob is not None:
                source = source_text(blob.decode("utf-8"))
            else:
                if blob is None:
                    raise ParseFailure("ORIGINAL_MISSING")
                declared = (
                    str(
                        record.get("file_extension")
                        or PurePath(record.get("file_name") or "").suffix
                    )
                    .casefold()
                    .lstrip(".")
                )
                detected = detect_format(blob, declared)
                if detected.kind == "docx":
                    native = source_text(docx_text(blob))
                    if self.settings.resume_parser_cloud_enabled and (
                        MOBILE_RE.search(native.value) or EMAIL_RE.search(native.value)
                    ):
                        native.visual_header = True
                        source = native
                    elif native.value.strip():
                        fallback = native
                        fallback.extraction_complete = False
                        fallback.warnings.append(
                            "当前展示 Word 本地提取文本，完整转写仍待完成。"
                        )
                        if on_extracted is not None and not on_extracted(
                            fallback, version
                        ):
                            raise CloudError("CLOUD_LEASE_ENDED")
                if source is None:
                    source = self._extract(record, task_id, blob, detected)
                if format_differs(declared, detected):
                    notice = (
                        IMAGE_ENCODING_NOTICE
                        if detected.kind == "image" and declared in IMAGE_SUFFIXES
                        else "文件后缀与识别到的格式不同，请核对原件。"
                    )
                    source.warnings.append(notice)
            if not source.value.strip():
                raise ParseFailure("TEXT_EMPTY", source)
            if on_extracted is not None and not on_extracted(source, version):
                return ParseOutcome(
                    failure_code="LEASE_EXPIRED", failure_reason="解析租约已过期"
                )
            if self.settings.resume_parser_cloud_enabled:
                version = self._cloud_parser_version()
                try:
                    mapped = self._map_cloud(task_id, source)
                    profile = mapped.profile
                    evidence, warnings = mapped.evidence, mapped.warnings
                    assert profile is not None
                except ParseFailure as error:
                    if error.code != "STRUCTURE_INVALID":
                        raise
                    profile, evidence, warnings = map_local_profile(source)
                    # Rebuild the fallback identity using only the candidate's header.
                    # Generic local parsing can also find contact tokens in the résumé body.
                    profile.contacts.clear()
                    evidence = [
                        item
                        for item in evidence
                        if not item.field.startswith("contacts.")
                    ]
                    recover_header_identity(profile, evidence, source)
                    if not profile_has_sufficient_evidence(
                        profile, evidence, source.value
                    ):
                        raise
                    version = LOCAL_VERSION
                    warnings.append(REVIEW_PROOF)
                recover_header_identity(profile, evidence, source)
                data = profile.model_dump(mode="json", by_alias=True, exclude_none=True)
                locally_validated = {"reportedAge", "genderCode"}
                for field in locally_validated:
                    data["basic"].pop(field, None)
                local_paths = {f"basic.{field}" for field in locally_validated}
                evidence = [item for item in evidence if item.field not in local_paths]
                apply_source_demographics(data, source, evidence, warnings)
                if mapped is not None:
                    apply_html_template_fields(
                        data, source, evidence, cloud_result=True
                    )
                profile = ResumeProfile.model_validate(data)
            else:
                profile, evidence, warnings = map_local_profile(source)
            if not (
                profile.basic.name
                and any(item.field == "basic.name" for item in evidence)
            ):
                warnings.append(REVIEW_MISSING)
            return ParseOutcome(
                profile=profile,
                raw_text=source.value,
                evidence=evidence,
                warnings=list(dict.fromkeys([*source.warnings, *warnings])),
                parser_version=version,
            )
        except CloudError as error:
            retained = source or fallback
            return ParseOutcome(
                raw_text=retained.value if retained else None,
                warnings=retained.warnings if retained else [],
                failure_code=error.code,
                failure_reason=str(error),
                parser_version=self._cloud_parser_version(),
                transient=error.transient,
                extraction_complete=retained.extraction_complete if retained else False,
            )
        except ParseFailure as error:
            retained = error.source or source or fallback
            return ParseOutcome(
                raw_text=retained.value if retained else None,
                warnings=retained.warnings if retained else [],
                failure_code=error.code,
                failure_reason=str(error),
                parser_version=version,
                extraction_complete=retained.extraction_complete if retained else False,
            )

    def _extract(
        self,
        record: Mapping[str, Any],
        task_id: int,
        blob: bytes,
        detected: ResumeFormat,
    ) -> SourceText:
        kind = detected.kind
        cloud_enabled = self.settings.resume_parser_cloud_enabled
        if kind == "text":
            body = decode_text(blob[:MAX_MARKUP])
            warnings = (
                ["文本超过解析上限，仅保留开头内容。"] if len(blob) > MAX_MARKUP else []
            )
            return source_text(body, warnings)
        if kind == "html":
            markup = decode_text(blob[:MAX_MARKUP], sniff=True)
            warnings = (
                ["网页超过解析上限，仅保留开头内容。"] if len(blob) > MAX_MARKUP else []
            )
            return html_source(markup, warnings)
        if kind == "email" and detected.suffix in {"mht", "mhtml"}:
            return mail_text(blob)
        if kind == "xml":
            ensure_size(blob, MAX_MARKUP)
            return source_text(xml_text(blob))
        if kind == "pdf":
            validate_pdf(blob)
            native = pdf_source(
                blob,
                transcribe_image=(
                    lambda image: self.cloud.vision(task_id, image, "image/jpeg")
                )
                if cloud_enabled
                else None,
            )
            if native is not None:
                return native
        if kind == "image":
            image = vision_image(blob, encode=cloud_enabled)
        if not cloud_enabled:
            raise ParseFailure("CLOUD_REQUIRED")
        if kind == "image":
            contents, truncated = self.cloud.vision(task_id, image, "image/jpeg")
        else:
            contents, truncated = self.cloud.document(
                record, task_id, blob, detected.suffix
            )
        source = source_text(
            contents, ["模型转写已截断，请对照原件核对。"] if truncated else []
        )
        if kind == "image":
            source.pages = [(0, len(source.value), 1)]
        return source

    def _map_cloud(self, task_id: int, source: SourceText) -> ParseOutcome:
        incomplete = None
        instruction = mapping_instruction()
        for repair in (False, True):
            operation = "mapping_repair" if repair else "mapping"
            raw, truncated = self.cloud.mapping(
                task_id,
                instruction,
                source.value,
                repair=repair,
                layout=source.layout_lines or None,
            )
            if truncated:
                logger.warning(
                    "Resume mapping validation task_id=%d operation=%s outcome=truncated",
                    task_id,
                    operation,
                )
                continue
            try:
                result = validate_structured_mapping(raw, source)
            except (ValueError, TypeError, RecursionError) as error:
                reasons = (
                    ",".join(
                        sorted(
                            {
                                item["type"]
                                for item in error.errors(
                                    include_input=False,
                                    include_context=False,
                                    include_url=False,
                                )
                            }
                        )
                    )
                    if isinstance(error, ValidationError)
                    else type(error).__name__
                )
                logger.warning(
                    "Resume mapping validation task_id=%d operation=%s outcome=invalid errors=%s",
                    task_id,
                    operation,
                    reasons,
                )
                continue
            invalid_contacts = REVIEW_INVALID_CONTACT in result.warnings
            unsupported_fields = REVIEW_UNSUPPORTED_FIELDS in result.warnings
            complete_proof = REVIEW_PROOF not in result.warnings
            if invalid_contacts or unsupported_fields or not complete_proof:
                logger.warning(
                    "Resume mapping validation task_id=%d operation=%s outcome=partial "
                    "invalid_contacts=%s unsupported_fields=%s incomplete_proof=%s "
                    "evidence_count=%d",
                    task_id,
                    operation,
                    invalid_contacts,
                    unsupported_fields,
                    not complete_proof,
                    len(result.evidence),
                )
            if complete_proof:
                return result
            if result.evidence and (
                incomplete is None or len(result.evidence) > len(incomplete.evidence)
            ):
                incomplete = result
        if incomplete is not None:
            return incomplete
        raise ParseFailure("STRUCTURE_INVALID", source)
