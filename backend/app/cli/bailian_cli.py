from math import isfinite
from typing import Any, Literal

import httpx

from app.core.config import Settings
from app.exception.errors import MissingSetting
from app.services.knowledge.metering import provider_call


class BailianClient:
    def __init__(
        self,
        settings: Settings,
        http: httpx.Client,
        *,
        timeout: httpx.Timeout | None = None,
    ) -> None:
        if settings.dashscope_api_key is None:
            raise MissingSetting("DASHSCOPE_API_KEY")
        self.settings = settings
        self.http = http
        self.timeout = timeout
        self.headers = {
            "Authorization": f"Bearer {settings.dashscope_api_key.get_secret_value()}"
        }

    def chat(
        self, messages: list[dict[str, Any]], *, max_tokens: int, vision: bool = False
    ) -> str:
        model = (
            self.settings.dashscope_vision_model
            if vision
            else self.settings.dashscope_chat_model
        )
        result = self._post(
            self.settings.dashscope_compatible_base_url,
            "chat/completions",
            {"model": model, "messages": messages, "max_tokens": max_tokens},
        )
        return result["choices"][0]["message"]["content"]

    def chat_json(
        self,
        messages: list[dict[str, Any]],
        *,
        model: str,
        max_tokens: int,
        domain: str = "job",
        operation: str = "portrait",
    ) -> tuple[str | None, str | None]:
        with provider_call(domain, operation, model) as stats:
            result = self._post(
                self.settings.dashscope_compatible_base_url,
                "chat/completions",
                {
                    "model": model,
                    "messages": messages,
                    "max_tokens": max_tokens,
                    "response_format": {"type": "json_object"},
                    "temperature": 0,
                    "enable_thinking": False,
                },
            )
            stats["usage"] = result.get("usage")
        choice = result["choices"][0]
        message = choice["message"]
        if not isinstance(message, dict):
            raise TypeError("Invalid chat response message")
        content = message.get("content")
        finish_reason = choice.get("finish_reason")
        if (content is not None and not isinstance(content, str)) or (
            finish_reason is not None and not isinstance(finish_reason, str)
        ):
            raise TypeError("Invalid chat response content")
        return content, finish_reason

    def embed(
        self, text: str, *, text_type: Literal["query", "document"]
    ) -> list[float]:
        return self.embed_many([text], text_type=text_type)[0]

    def embed_many(
        self,
        texts: list[str],
        *,
        text_type: Literal["query", "document"],
        domain: Literal["job", "talent", "diagnostics"] = "diagnostics",
    ) -> list[list[float]]:
        if not 1 <= len(texts) <= 10:
            raise ValueError("The embedding request must contain one to ten texts")
        with provider_call(
            domain,
            "embedding_" + text_type,
            self.settings.dashscope_embedding_model,
        ) as meter:
            result = self._post(
                self.settings.dashscope_http_base_url,
                "services/embeddings/text-embedding/text-embedding",
                {
                    "model": self.settings.dashscope_embedding_model,
                    "input": {"texts": texts},
                    "parameters": {
                        "dimension": self.settings.dashscope_embedding_dimension,
                        "text_type": text_type,
                    },
                },
            )
            meter["usage"] = result.get("usage")
        embeddings = result["output"]["embeddings"]
        if (
            not isinstance(embeddings, list)
            or len(embeddings) != len(texts)
            or not all(isinstance(row, dict) for row in embeddings)
        ):
            raise ValueError("Embedding response count does not match the request")
        indexes = [row.get("text_index") for row in embeddings]
        if any(index is not None for index in indexes):
            if not all(type(index) is int for index in indexes) or set(indexes) != set(
                range(len(texts))
            ):
                raise ValueError("Embedding response has invalid text indexes")
            embeddings = sorted(embeddings, key=lambda row: row["text_index"])
        vectors = [row["embedding"] for row in embeddings]
        if any(
            not isinstance(vector, list)
            or len(vector) != self.settings.dashscope_embedding_dimension
            or not all(
                type(value) in (int, float) and isfinite(value) for value in vector
            )
            for vector in vectors
        ):
            raise ValueError("Embedding response has an incompatible vector")
        return vectors

    def rerank(
        self, query: str, documents: list[str], *, top_n: int
    ) -> list[dict[str, Any]]:
        result = self._post(
            self.settings.dashscope_http_base_url,
            "services/rerank/text-rerank/text-rerank",
            {
                "model": self.settings.dashscope_rerank_model,
                "input": {"query": query, "documents": documents},
                "parameters": {"top_n": top_n, "return_documents": False},
            },
        )
        return result["output"]["results"]

    def _post(
        self, base_url: str, path: str, payload: dict[str, Any]
    ) -> dict[str, Any]:
        response = self.http.post(
            f"{base_url.rstrip('/')}/{path}",
            headers=self.headers,
            json=payload,
            timeout=self.timeout or self.settings.dashscope_timeout_seconds,
        )
        response.raise_for_status()
        return response.json()
