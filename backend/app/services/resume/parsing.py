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
    REVIEW_FALLBACK,
    REVIEW_FILENAME,
    REVIEW_INVALID_CONTACT,
    REVIEW_MISSING,
    REVIEW_PROOF,
    REVIEW_SALUTATION,
    REVIEW_UNSUPPORTED_FIELDS,
)
from app.common.constants.validation_constants import EMAIL_RE, MOBILE_RE
from app.common.util.resume_disclosures import supplement_disclosures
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
from app.common.util.resume_header_identity import (
    name_differs_from_filename,
    recover_header_identity,
    scoped_biography,
)
from app.common.util.resume_mapping_util import (
    apply_html_template_fields,
    apply_source_demographics,
    map_local_profile,
    mapping_instruction,
    parse_structured_profile,
    preserves_verified_fields,
    restore_paired_pdf_rows,
    validate_structured_mapping,
)
from app.common.util.resume_pdf import check_pdf_order, empty_pdf_transcript, pdf_source
from app.common.util.resume_platform_work import recover_platform_work
from app.common.util.resume_profile_util import (
    has_reviewable_details,
    is_salutation,
    profile_has_sufficient_evidence,
)
from app.common.util.resume_recovery import validate_extracted_profile
from app.core.config import Settings
from app.exception.resume_errors import CloudError, ParseFailure
from app.schemas.resume.parsing import ParseOutcome, ParseStageConsumption, ResumeFormat
from app.services.resume.cloud import CloudResume
from app.services.resume.local_mapping import (
    initial_instruction,
    scoped_repair,
    try_local_mapping,
    useful_layout,
)
from app.services.resume.parse_consumption import measure_stage
from app.services.resume.platform_mapping import try_platform_mapping
from app.services.resume.skill_supplement import supplement_skills

logger = getLogger(__name__)


def _fallback_mapping(source: SourceText, *, empty_response: bool) -> ParseOutcome:
    profile, evidence, warnings = map_local_profile(source)
    # Generic local matching can find a referee's phone in the body. Rebuild
    # contacts only from the candidate's own header.
    profile.contacts.clear()
    evidence = [item for item in evidence if not item.field.startswith("contacts.")]
    recover_header_identity(profile, evidence, source, warnings=warnings)
    if not empty_response and profile_has_sufficient_evidence(
        profile, evidence, source.value
    ):
        warnings.append(REVIEW_PROOF)
    elif has_reviewable_details(profile, evidence, source.value) or (
        empty_response and any(item.field == "basic.name" for item in evidence)
    ):
        warnings.append(REVIEW_FALLBACK)
    else:
        raise ParseFailure("STRUCTURE_INVALID", source)
    return ParseOutcome(profile=profile, evidence=evidence, warnings=warnings)


class Parser:
    def __init__(self, settings: Settings, engine: Engine):
        self.settings = settings
        self.cloud = CloudResume(settings, engine)

    def cleanup(self, limit: int) -> dict[str, int]:
        return self.cloud.cleanup(limit)

    def _cloud_parser_version(self) -> str:
        return (
            self.settings.resume_mapping_model[: 64 - len(CLOUD_PROMPT_REVISION)]
            + CLOUD_PROMPT_REVISION
        )

    def parse(
        self,
        record: Mapping[str, Any],
        task_id: int,
        blob: bytes | None,
        *,
        restored_html: SourceText | None = None,
        on_extracted: Callable[[SourceText, str], bool] | None = None,
    ) -> ParseOutcome:
        parsing = ParseStageConsumption()
        mapping = ParseStageConsumption()
        outcome = self._parse(
            record,
            task_id,
            blob,
            parsing=parsing,
            mapping=mapping,
            restored_html=restored_html,
            on_extracted=on_extracted,
        )
        outcome.parsing = parsing
        if mapping.started_at is not None:
            outcome.mapping = mapping
        return outcome

    def _parse(
        self,
        record: Mapping[str, Any],
        task_id: int,
        blob: bytes | None,
        *,
        parsing: ParseStageConsumption,
        mapping: ParseStageConsumption,
        restored_html: SourceText | None,
        on_extracted: Callable[[SourceText, str], bool] | None,
    ) -> ParseOutcome:
        version = LOCAL_VERSION
        source = None
        fallback = None
        try:
            with measure_stage(parsing):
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
                    suffix = str(record.get("file_extension") or "").lower().lstrip(".")
                    if suffix in IMAGE_SUFFIXES:
                        source.pages = [(0, len(source.value), 1)]
                    elif suffix == "pdf":
                        # Reused text preserves the header but has no page offsets.
                        source.visual_header = True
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
                            MOBILE_RE.search(native.value)
                            or EMAIL_RE.search(native.value)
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
            with measure_stage(mapping):
                # A standalone conversation export can contain a name and a
                # contact exchange, but has no attached résumé to map.
                if any(
                    item.field == "chat" and item.quote == source.value
                    for item in source.html_observations
                ):
                    raise ParseFailure("NOT_RESUME", source)
                scoped = scoped_biography(source)
                if scoped is not source:
                    # Never let the mapper join an embedded résumé to the
                    # surrounding header. Preserve the unaltered source below.
                    profile, evidence, warnings = map_local_profile(scoped)
                elif platform := try_platform_mapping(source):
                    profile, evidence, warnings = platform
                elif self.settings.resume_parser_cloud_enabled:
                    version = self._cloud_parser_version()
                    mapped = self._map_source(task_id, source)
                    profile = mapped.profile
                    evidence, warnings = mapped.evidence, mapped.warnings
                    version = mapped.parser_version
                    assert profile is not None
                else:
                    profile, evidence, warnings = map_local_profile(source)
                coverage = None
                if not any(
                    "多人" in w or "非简历" in w for w in (*source.warnings, *warnings)
                ):
                    coverage = recover_platform_work(profile, evidence, source)
                    profile, evidence = supplement_skills(
                        profile, evidence, source.value, source=source
                    )
                    if (
                        scoped is source
                        and source.extraction_complete
                        and not source.html_observations
                    ):
                        supplement_disclosures(profile, evidence, source)
                if not (
                    profile.basic.name
                    and any(item.field == "basic.name" for item in evidence)
                ):
                    warnings.append(REVIEW_MISSING)
                elif is_salutation(profile.basic.name):
                    warnings.insert(0, REVIEW_SALUTATION)
                elif name_differs_from_filename(
                    profile.basic.name, record.get("file_name")
                ):
                    warnings.insert(0, REVIEW_FILENAME)
                return ParseOutcome(
                    profile=profile,
                    raw_text=source.value,
                    evidence=evidence,
                    warnings=list(dict.fromkeys([*source.warnings, *warnings])),
                    parser_version=version,
                    experience_coverage=coverage,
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
                return check_pdf_order(
                    native,
                    (
                        lambda: self.cloud.document(
                            record, task_id, blob, detected.suffix
                        )
                    )
                    if cloud_enabled
                    else None,
                )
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
            if kind == "pdf" and empty_pdf_transcript(contents):
                raise ParseFailure("TEXT_EMPTY")
        source = source_text(
            contents, ["模型转写已截断，请对照原件核对。"] if truncated else []
        )
        if kind == "image":
            source.pages = [(0, len(source.value), 1)]
        return source

    def _map_source(self, task_id: int, source: SourceText) -> ParseOutcome:
        local = try_local_mapping(source)
        if local is not None:
            return local
        try:
            mapped = self._map_cloud(task_id, source)
        except ParseFailure as error:
            if error.code != "STRUCTURE_INVALID":
                raise
            mapped = None

        # An empty response should not erase local facts. Explicit multi-person
        # and non-résumé warnings must survive even if no fields were extracted.
        if mapped is None or not (mapped.evidence or mapped.warnings):
            mapped = _fallback_mapping(source, empty_response=mapped is not None)
            from_cloud = False
        else:
            mapped.parser_version = self._cloud_parser_version()
            from_cloud = True

        profile = mapped.profile
        assert profile is not None
        evidence, warnings = mapped.evidence, mapped.warnings
        if from_cloud:
            recover_header_identity(profile, evidence, source, warnings=warnings)
        data = profile.model_dump(mode="json", by_alias=True, exclude_none=True)
        # Age and gender must be grounded in the document header.
        locally_validated = {"reportedAge", "genderCode"}
        for field in locally_validated:
            data["basic"].pop(field, None)
        local_paths = {f"basic.{field}" for field in locally_validated}
        evidence = [item for item in evidence if item.field not in local_paths]
        apply_source_demographics(data, source, evidence, warnings)
        if from_cloud:
            apply_html_template_fields(data, source, evidence, cloud_result=True)
            if not any(
                "多人" in warning or "非简历" in warning for warning in warnings
            ):
                restore_paired_pdf_rows(data, source, evidence)
        validated = validate_extracted_profile(data)
        validated.retain(evidence)
        validated.warn(warnings)
        if validated.issues:
            logger.warning(
                "Resume mapping validation task_id=%d operation=enrichment "
                "outcome=partial errors=%s",
                task_id,
                ",".join(validated.issues[:12]),
            )
        mapped.profile = validated.profile
        mapped.evidence = evidence
        return mapped

    def _map_cloud(self, task_id: int, source: SourceText) -> ParseOutcome:
        incomplete = None
        instruction = initial_instruction(source)
        patch = None
        diagnostics = ""
        for repair in (False, True):
            operation = "mapping_repair" if repair else "mapping"
            try:
                if patch:
                    raw, truncated = self.cloud.mapping(
                        task_id, *patch.request, repair=True, evidence_only=True
                    )
                else:
                    if repair:
                        instruction = mapping_instruction()
                        if diagnostics:
                            instruction += (
                                "\n\n上次校验未通过的字段及原因如下。请按原文核对，"
                                "无法确认的字段请省略，保留其他可取证字段。\n"
                                + diagnostics
                            )
                    raw, truncated = self.cloud.mapping(
                        task_id,
                        instruction,
                        source.value,
                        repair=repair,
                        layout=useful_layout(source),
                    )
            except CloudError as error:
                # An optional repair must not discard already verified fields.
                if incomplete is None or error.code == "CLOUD_LEASE_ENDED":
                    raise
                return incomplete
            if truncated:
                logger.warning(
                    "Resume mapping validation task_id=%d operation=%s outcome=truncated",
                    task_id,
                    operation,
                )
                continue
            try:
                if patch:
                    raw = patch.merge(raw)
                result = validate_structured_mapping(raw, source)
            except (ValueError, TypeError, RecursionError) as error:
                diagnostics = (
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
                        )[:12]
                    )
                    if isinstance(error, ValidationError)
                    else type(error).__name__
                )
                logger.warning(
                    "Resume mapping validation task_id=%d operation=%s outcome=invalid errors=%s",
                    task_id,
                    operation,
                    diagnostics,
                )
                continue
            if result.failure_code:
                raise ParseFailure(result.failure_code, source)
            invalid_contacts = REVIEW_INVALID_CONTACT in result.warnings
            unsupported_fields = REVIEW_UNSUPPORTED_FIELDS in result.warnings
            complete_proof = REVIEW_PROOF not in result.warnings
            diagnostics = ",".join(result.validation_issues[:12])
            if (
                diagnostics
                or invalid_contacts
                or unsupported_fields
                or not complete_proof
            ):
                logger.warning(
                    "Resume mapping validation task_id=%d operation=%s outcome=partial "
                    "invalid_contacts=%s unsupported_fields=%s incomplete_proof=%s "
                    "evidence_count=%d errors=%s",
                    task_id,
                    operation,
                    invalid_contacts,
                    unsupported_fields,
                    not complete_proof,
                    len(result.evidence),
                    diagnostics or "-",
                )
            if any("多人" in w or "非简历" in w for w in result.warnings):
                return result
            if (
                incomplete is not None
                and not patch
                and not preserves_verified_fields(incomplete, result)
            ):
                return incomplete
            if complete_proof:
                return result
            if not repair and not invalid_contacts and not unsupported_fields:
                patch = scoped_repair(raw, source, result)
            if result.evidence and (
                incomplete is None or len(result.evidence) > len(incomplete.evidence)
            ):
                incomplete = result
        if incomplete is not None:
            return incomplete
        raise ParseFailure("STRUCTURE_INVALID", source)
