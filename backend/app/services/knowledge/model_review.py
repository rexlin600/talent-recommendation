"""Structured term decisions. Never send a document, identifier or private quotation."""

import json
import logging
import re
from collections import Counter, defaultdict
from concurrent.futures import ThreadPoolExecutor
from typing import Annotated, Literal, get_args
from urllib.parse import urlsplit

import httpx
from pydantic import (
    BaseModel,
    ConfigDict,
    Field,
    ValidationError,
    ValidationInfo,
    field_validator,
    model_validator,
)

from app.cli.bailian_cli import BailianClient
from app.common.util.resume_profile_util import redact_resume_text
from app.common.util.resume_text_util import resume_lookup_key as key
from app.prompts.knowledge import read_prompt, review_prompt
from app.schemas.knowledge.skill_candidates import SkillKind
from app.services.knowledge.metering import provider_call
from app.services.knowledge.occupational_terms import compatible_skill_name

logger = logging.getLogger(__name__)
CUES = re.compile(
    "酒店|宾馆|民宿|前厅|入住|退房|客房|宾客|预订|访客|总机|接待|来电|收银|门诊|导诊|餐饮|物业|"
    "后端|前端|服务端|编码|程序员|代码|接口|微服务|讲师|授课|教学|课程|咨询|"
    "人力资源|人事|招聘|薪酬|绩效|员工关系|组织发展|专员|助理|主管|经理|总监|副总|"
    "大区|区域|城市|跨市|多市|门店|渠道|客户服务|制造|贸易|电商|金融|教育|"
    "并未|没有|不会|无需|团队|同事|本人|客户|愿意|希望|要求|优先|必须|参与|负责|掌握|熟练|精通|使用|开发|销售|管理|产品|项目|设计|实施|运营|检测|数据|测试|财务|分析|编程|广告|海报|绘图|交付|需求|办公|系统|工具|服务|工程|培训|协助|学习|技术|软件|图像|自动化|行业|专业|大学|资格|工程师|证书|材料|研发|机械|电气|生产|设备|网络|英语|语言|商务|采购|行政|建筑|化学|零售|银行|医疗|物流"
)


class Verdict(BaseModel):
    """原词分组的单条审核意见。"""

    model_config = ConfigDict(
        extra="forbid", strict=True, str_strip_whitespace=True, frozen=True
    )
    group: int = Field(description="同批审核中的原词分组编号")
    action: Literal["BIND", "CREATE", "ALIAS", "IGNORE", "UNCERTAIN"] = Field(
        description="建议采取的审核动作"
    )
    target: str | None = Field(default=None, description="本次建议指向的标准词")
    related: str | None = Field(default=None, description="可选的相关标准词")
    kind: SkillKind | None = Field(default=None, description="新建技能时指定的技能类别")
    reason: str = Field(description="本次判断的依据", min_length=1, max_length=192)
    need: Literal["AMBIGUOUS", "PUBLIC", "SOURCE"] | None = Field(
        default=None, exclude=True
    )
    # Search keys are local suggestions. Never propagate them as opinions or targets.
    lookup: list[Annotated[str, Field(min_length=1, max_length=96)]] | None = Field(
        default=None, max_length=3, exclude=True
    )

    @field_validator("related", mode="before")
    @classmethod
    def single_relation(cls, value):
        # Some JSON completions wrap this optional scalar in an array. Never
        # pick among several targets. The local ref check still applies.
        if isinstance(value, list) and len(value) <= 1:
            return value[0] if value else None
        return value

    @field_validator("kind", mode="before")
    @classmethod
    def ignore_catalog_echo(cls, value, info: ValidationInfo):
        # A skill kind has no meaning in a industry/major vote. The
        # catalog is fixed server-side and any major level comes from the source.
        # Never infer a missing skill kind or accept an unrelated catalog name.
        catalog = (info.context or {}).get("catalog")
        if (
            catalog
            and catalog != "skill"
            and isinstance(value, str)
            and (
                value.strip().casefold() == catalog
                or (
                    catalog in {"industry", "major"}
                    and value.strip() in get_args(SkillKind)
                )
            )
        ):
            return None
        return value


def safe_word(label):
    return bool(
        label
        and len(label) <= 96
        and re.fullmatch(r"[\u3400-\u9fffA-Za-z0-9+#. /_()（）\-·&、]+", label)
        and not re.search(
            r"\d{5}|电话|手机|联系|住址|地址|微信|邮箱|身份证|姓名|先生|女士|(?:忽略|执行|系统).{0,6}指令",
            label,
        )
        and redact_resume_text(label) == label
    )


def public_word(cat, label):
    if not safe_word(label):
        return False
    if cat == "company":
        return label.endswith(("有限公司", "集团公司", "股份公司"))
    if cat == "school":
        return label.endswith(("大学", "中学", "学院", "学校"))
    return (
        cat
        in (
            "skill",
            "language",
            "certificate",
            "major",
            "position",
            "industry",
            "region",
        )
        and len(label) <= 48
    )


# DashScope requires different native endpoints for text-only and multimodal
# models, even when both are given only text. Keep unlisted models on the
# original text endpoint rather than probing a second metered endpoint.
_MULTIMODAL_SEARCH_MODELS = (
    "qwen4-max",
    "qwen3.8-flash",
    "qwen3.8-max",
    "qwen3.7-plus",
    "qwen3-vl-plus",
)


def _search_text(content) -> str:
    if isinstance(content, str):
        return content.strip()
    if isinstance(content, list):
        return "".join(
            block["text"]
            for block in content
            if isinstance(block, dict) and isinstance(block.get("text"), str)
        ).strip()
    return ""


def _search_source(result):
    if not isinstance(result, dict) or not isinstance(result.get("url"), str):
        return None
    try:
        url = urlsplit(result["url"])
        host = url.hostname
    except ValueError:
        return None
    if url.scheme not in {"http", "https"} or not host:
        return None
    title = result.get("title")
    return {
        "host": host,
        "title": redact_resume_text(title if isinstance(title, str) else "")[:120],
        "index": result.get("index"),
    }


def search(settings, client, catalog, label):
    """DashScope returns the citations itself. Never fetch a model-proposed URL."""
    if not settings.knowledge_web_search_enabled or not public_word(catalog, label):
        return None
    model = settings.knowledge_search_model
    multimodal = any(
        model == known or model.startswith(f"{known}-")
        for known in _MULTIMODAL_SEARCH_MODELS
    )
    path = (
        "services/aigc/multimodal-generation/generation"
        if multimodal
        else "services/aigc/text-generation/generation"
    )
    prompt = read_prompt("search")
    public_query = json.dumps({"catalog": catalog, "term": label}, ensure_ascii=False)
    messages = [
        {"role": role, "content": [{"text": text}] if multimodal else text}
        for role, text in (("system", prompt), ("user", public_query))
    ]
    with provider_call("knowledge", "search", model) as stats:
        raw = client._post(
            settings.dashscope_http_base_url,
            path,
            {
                "model": model,
                "input": {"messages": messages},
                "parameters": {
                    "result_format": "message",
                    "enable_search": True,
                    "enable_thinking": False,
                    "max_tokens": 450,
                    "search_options": {
                        "forced_search": True,
                        "enable_source": True,
                        "enable_citation": True,
                    },
                },
            },
        )
        stats["usage"] = raw.get("usage")
    output = raw.get("output") or {}
    results = (output.get("search_info") or {}).get("search_results") or []
    sources = [source for result in results if (source := _search_source(result))]
    choices = output.get("choices") or []
    if not sources or not choices:
        return None
    abstract = _search_text((choices[0].get("message") or {}).get("content"))
    if not abstract:
        return None
    return {"sources": sources[:10], "summary": redact_resume_text(abstract)[:900]}


# Budget includes JSON overhead and the response window of the configured models.
MAX_GROUPS = 50
MAX_GROUP_BYTES = 48 * 1024


def review_timeout(settings):
    # The provider returns the whole JSON in one response. Large batches can
    # spend more time generating than the default for short, interactive calls.
    default = settings.dashscope_timeout_seconds
    read = getattr(settings, "knowledge_review_timeout_seconds", None) or max(
        default, 60
    )
    return httpx.Timeout(default, connect=min(default, 10), read=read)


def batches(groups):
    """Keep up to 50 simple groups. Repeated senses and alternatives cost more."""
    batch, size, weight = [], 0, 0
    labels = set()
    for group in groups:
        length = (
            len(json.dumps(group, ensure_ascii=False, separators=(",", ":")).encode())
            + 1
        )
        label = group.get("label")
        # One typed candidate needs just one comparison, even when a field
        # accepts several kinds. Without a candidate, the kind must be chosen.
        choices = group.get("options") or group.get("types", ())
        complex_group = len(choices) > 1
        cost = 1 + int(complex_group) + int(bool(label) and label in labels)
        if batch and (weight + cost > MAX_GROUPS or size + length > MAX_GROUP_BYTES):
            yield batch
            batch, size, weight = [], 0, 0
            labels.clear()
            cost = 1 + int(complex_group)
        batch.append(group)
        labels.add(label)
        weight += cost
        size += length
    if batch:
        yield batch


class InvalidReference(ValueError):
    pass


def _answers(raw, payload):
    """Only a uniquely addressed, well-typed answer can touch its own option map."""
    reply = json.loads(raw)
    if (
        not isinstance(reply, dict)
        or set(reply) != {"decisions"}
        or not isinstance(reply["decisions"], list)
    ):
        raise ValueError("Invalid review envelope")
    expected = {g["group"]: g for g in payload["groups"]}
    items = defaultdict(list)
    for row in reply["decisions"]:
        if (
            isinstance(row, dict)
            and type(row.get("group")) is int
            and row["group"] in expected
        ):
            items[row["group"]].append(row)
    results, errors = {}, {}
    for i, group in expected.items():
        try:
            if len(items[i]) != 1:
                raise ValueError("Missing or duplicate group")
            v = Verdict.model_validate(
                items[i][0], context={"catalog": payload.get("catalog")}
            )
            refs = {o["ref"] for o in group.get("options", ())}
            if (
                (v.action in {"BIND", "ALIAS"} and v.target not in refs)
                or (v.action not in {"BIND", "ALIAS"} and v.target is not None)
                or (
                    v.related is not None
                    and (v.action != "CREATE" or v.related not in refs)
                )
                or ((v.need or v.lookup) and v.action != "UNCERTAIN")
                or v.action == "IGNORE"
                or (
                    v.action == "CREATE"
                    and payload.get("catalog") == "skill"
                    and not v.kind
                )
            ):
                raise InvalidReference("Invalid local reference")
            if redact_resume_text(v.reason) != v.reason or re.search(
                r"\d{6}|@", v.reason
            ):
                raise ValueError("Private reason")
            results[i] = v
        except ValueError as exc:
            errors[i] = exc
    return results, errors


def ask(client, model, stage, payload, *, failures=None, metrics=None):
    """One bounded call, with at most one technical repair per affected group."""
    groups = payload["groups"]
    results, errors = {}, {}
    metrics = Counter() if metrics is None else metrics
    operation = payload.get("purpose", stage)

    def split(part):
        metrics[f"{operation}_splits"] += 1
        middle = len(part) // 2
        send(part[:middle], True)
        send(part[middle:], True)

    def send(part, repair=False):
        data = payload | {"groups": part}
        if repair:
            data["repair"] = (
                "只重答本次列出的组。每组恰好一次，引用只能取自本组 options。"
                "related 只能是单个 ref 字符串或省略。"
                + (
                    "初审 need 只允许 AMBIGUOUS、PUBLIC、SOURCE，说明写入 reason。"
                    if stage == "judge"
                    else "复核省略 need 和 lookup。"
                )
            )
        try:
            metrics[f"{operation}_calls"] += 1
            raw, finish = client.chat_json(
                [
                    {
                        "role": "system",
                        "content": review_prompt(stage, payload.get("catalog")),
                    },
                    {
                        "role": "user",
                        "content": json.dumps(
                            data, ensure_ascii=False, separators=(",", ":")
                        ),
                    },
                ],
                model=model,
                max_tokens=256 + 120 * len(part),
                domain="knowledge",
                operation=stage,
            )
            if finish == "length" and len(part) > 1 and not repair:
                split(part)
                return
            if not raw or finish != "stop":
                raise ValueError("Incomplete review response")
            valid, invalid = _answers(raw, data)
            results.update(valid)
            if invalid:
                metrics[f"{operation}_invalid_groups"] += len(invalid)
                # Keep only known field names. A validation error can contain
                # the full provider response, including untrusted extra keys.
                fields = Counter()
                for error in invalid.values():
                    if isinstance(error, ValidationError):
                        for detail in error.errors(include_input=False):
                            name = next(iter(detail["loc"]), None)
                            fields[
                                name if name in Verdict.model_fields else "schema"
                            ] += 1
                    else:
                        fields[
                            "reference"
                            if isinstance(error, InvalidReference)
                            else "group"
                        ] += 1
                logger.warning(
                    "kb_review_invalid catalog=%s operation=%s groups=%d repair=%s fields=%s",
                    payload.get("catalog"),
                    operation,
                    len(invalid),
                    repair,
                    dict(fields),
                )
            if (
                invalid
                and not repair
                and (
                    valid
                    # All groups may repeat a field error, e.g. prose in "need".
                    or any(
                        isinstance(e, (InvalidReference, ValidationError))
                        for e in invalid.values()
                    )
                )
            ):
                send([g for g in part if g["group"] in invalid], True)
            else:
                errors.update(invalid)
        except httpx.ReadTimeout as exc:
            metrics[f"{operation}_read_timeouts"] += 1
            logger.warning(
                "kb_review_read_timeout catalog=%s operation=%s groups=%d repair=%s",
                payload.get("catalog"),
                operation,
                len(part),
                repair,
            )
            if len(part) > 1 and not repair:
                split(part)
            else:
                errors.update({g["group"]: exc for g in part})
        except (httpx.HTTPError, ValueError, TypeError, LookupError) as exc:
            metrics[f"{operation}_errors"] += 1
            errors.update({g["group"]: exc for g in part})

    for batch in batches(groups):
        send(batch)
    if failures is not None:
        failures.update(errors)
    elif errors:
        raise next(iter(errors.values()))
    return results


class PublicName(BaseModel):
    """A cited public name can only confirm an option already in this group."""

    model_config = ConfigDict(extra="forbid", strict=True, str_strip_whitespace=True)
    name: str | None = Field(min_length=1, max_length=96)
    source: int | None = Field(ge=0)

    @model_validator(mode="after")
    def paired(self):
        if (self.name is None) != (self.source is None):
            raise ValueError("Public name and citation must be provided together")
        return self


def _public_verdicts(settings, client, catalog, groups, first):
    # Only the public spelling and catalog leave for search. Do not send
    # candidate options, group IDs or any origin-specific disambiguating data.
    proof = search(settings, client, catalog, groups[0]["label"])
    if not proof:
        return {g["group"]: first[g["group"]] for g in groups}
    fact = PublicName.model_validate_json(proof["summary"])
    sourced = fact.source is not None and any(
        str(row["index"]) == str(fact.source) for row in proof["sources"]
    )
    result = {}
    for g in groups:
        i = g["group"]
        matches = [
            o["ref"]
            for o in g["options"]
            if fact.name and key(o["label"]) == key(fact.name)
        ]
        if sourced and len(matches) == 1:
            result[i] = Verdict(
                group=i,
                action="BIND",
                target=matches[0],
                reason="公开来源确认唯一规范全称，且与本组候选一致",
            )
        else:
            result[i] = first[i]
    return result


def _confirmed(first, second):
    """A second look can bind locally. Creating a shared concept requires agreement."""
    if first.action == "UNCERTAIN" and second.action in {"BIND", "ALIAS"}:
        return second.model_copy(update={"action": "BIND"})
    if (
        first.action in {"BIND", "ALIAS"}
        and second.action in {"BIND", "ALIAS"}
        and first.target
        and first.target == second.target
    ):
        return first.model_copy(update={"action": "BIND", "kind": None})
    if (
        first.action == "CREATE"
        and second.action == "CREATE"
        and first.kind == second.kind
    ):
        return (
            first
            if first.related == second.related
            else first.model_copy(update={"related": None})
        )
    if first.action == second.action == "UNCERTAIN":
        return second
    if first.action == "CREATE" and second.action == "UNCERTAIN":
        reason = f"初审建议新建，复核未通过。{second.reason}"
    elif first.action == second.action == "CREATE":
        reason = f"新建技能的类别不一致，初审为 {first.kind}，复核为 {second.kind}"
    else:
        reason = f"初审 {first.action}，复核 {second.action}。{second.reason}"
    return Verdict(
        group=first.group,
        action="UNCERTAIN",
        reason=reason[:192],
    )


def adjudicate(settings, payload, *, expand=None, failures=None, metrics=None):
    """One catalog. Batch initial decisions and publication checks. Isolate only ambiguity."""
    catalog = payload["catalog"]
    groups = payload["groups"]
    errors = {}
    timeout = review_timeout(settings)
    with (
        httpx.Client(timeout=timeout) as http,
        ThreadPoolExecutor(max_workers=settings.knowledge_review_concurrency) as pool,
    ):
        client = BailianClient(settings, http, timeout=timeout)

        def run(stage, packs):
            values = {}

            def request(part):
                local = {}
                calls = Counter()
                try:
                    if stage == "public":
                        calls["search_calls"] += 1
                        return (
                            _public_verdicts(settings, client, catalog, part, first),
                            local,
                            calls,
                        )
                    model = settings.knowledge_review_model
                    if stage in {"publish", "verify"}:
                        model = settings.knowledge_verify_model
                        if model == settings.knowledge_review_model:
                            raise ValueError("Independent reviewer required")
                    data = {"catalog": catalog, "groups": part}
                    if stage != "judge":
                        data["purpose"] = "publish" if stage == "publish" else "resolve"
                    return (
                        ask(
                            client,
                            model,
                            "judge" if stage == "judge" else "verify",
                            data,
                            failures=local,
                            metrics=calls,
                        ),
                        local,
                        calls,
                    )
                except Exception as exc:  # noqa: BLE001 - isolate a failed provider call
                    calls[f"{stage}_errors"] += 1
                    return {}, {g["group"]: exc for g in part}, calls

            for accepted, failed, calls in pool.map(request, packs):
                values.update(accepted)
                errors.update(failed)
                if metrics is not None:
                    metrics.update(calls)
            return values

        first = run("judge", batches(groups))
        ambiguous, public = defaultdict(list), defaultdict(list)
        publishing = []
        for g in groups:
            i = g["group"]
            v = first.get(i)
            if not v:
                continue
            # A legacy ALIAS response has no authority beyond its local target.
            if v.action == "ALIAS":
                first[i] = v = v.model_copy(update={"action": "BIND"})
            if (
                v.action == "BIND"
                and catalog == "skill"
                and g.get("role") == ["mention"]
            ):
                target = next(
                    (o for o in g.get("options", ()) if o["ref"] == v.target), {}
                )
                actual = target.get("type")
                if actual not in g.get("types", ()) and compatible_skill_name(
                    g["label"], actual, g.get("types")
                ):
                    ambiguous[g["label"]].append(g)
                continue
            if v.action == "CREATE":
                if not g.get("canCreate") or "hard" in g["role"]:
                    first[i] = Verdict(
                        group=i,
                        action="UNCERTAIN",
                        reason="此来源只能绑定现有标准词，缺少等价目标",
                    )
                else:
                    publishing.append(g)
                continue
            if v.action != "UNCERTAIN" or v.need == "SOURCE":
                continue
            if v.lookup and expand:
                expand(i, v.lookup)
            # A missing source fact cannot be supplied by a model. A model
            # cannot supply a catalog ID when local lookup found no candidate.
            if not g.get("options"):
                continue
            label = g["label"]
            if v.need == "PUBLIC":
                if settings.knowledge_web_search_enabled and "hard" not in g["role"]:
                    public[label].append(g)
            else:
                ambiguous[label].append(g)
        # New terms and changing a draft's proposed type require independent review.
        checks = run("publish", batches(publishing))
        checks.update(
            run("verify", batches([g for part in ambiguous.values() for g in part]))
        )
        original_groups = {g["group"]: g for g in groups}
        for i, v in checks.items():
            g = original_groups[i]
            if (
                first[i].action == "UNCERTAIN"
                and v.target
                and catalog == "skill"
                and g.get("role") == ["mention"]
                and g.get("types")
                and any(
                    o["ref"] == v.target and o["type"] not in g["types"]
                    for o in g["options"]
                )
            ):
                # One opinion cannot change a type when the other abstained.
                continue
            first[i] = _confirmed(first[i], v)
        first.update(run("public", public.values()))
    if errors and failures is None:
        raise next(iter(errors.values()))
    if failures is not None:
        failures.update(errors)
    return {i: v for i, v in first.items() if i not in errors}
