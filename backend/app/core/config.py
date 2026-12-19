from pathlib import Path
from typing import Literal

from pydantic import Field, SecretStr
from pydantic_settings import BaseSettings, SettingsConfigDict
from sqlalchemy.engine import URL, make_url

from app.common.constants.resume_constants import DEFAULT_RESUME_ACTOR
from app.common.enums.storage_enums import ObjectStoreProvider
from app.core.vector.schema import CONTENT_VERSION
from app.exception.errors import MissingSetting

BACKEND_DIR = Path(__file__).resolve().parents[2]
LOCAL_JOB_RULES = "local-rules-v1"


class Settings(BaseSettings):
    model_config = SettingsConfigDict(
        env_file=BACKEND_DIR / ".env",
        env_file_encoding="utf-8",
        env_ignore_empty=True,
        extra="ignore",
    )

    web_host: str = "127.0.0.1"
    web_port: int = Field(default=8000, ge=1, le=65535)
    rpc_host: str = "127.0.0.1"
    rpc_port: int = Field(default=8001, ge=1, le=65535)

    database_url: SecretStr | None = None
    redis_url: SecretStr | None = None
    redis_ca_cert: Path | None = None
    elasticsearch_url: str | None = None
    elasticsearch_username: str | None = None
    elasticsearch_password: SecretStr | None = None
    elasticsearch_api_key: SecretStr | None = None
    elasticsearch_ca_cert: Path | None = None
    recommendation_es_prefix: str | None = Field(
        default=None, pattern=r"^[a-z][a-z0-9_-]{0,95}$"
    )
    recommendation_es_shards: int = Field(default=1, ge=1, le=1024)
    recommendation_es_batch_size: int = Field(default=200, ge=1, le=2000)
    # This workbench has one trusted service actor. Never trust client-supplied roles.
    recommendation_query_timeout_ms: int = Field(default=5000, ge=100, le=20000)
    recommendation_batch_seconds: int = Field(default=600, ge=10, le=3600)
    recommendation_run_ttl_seconds: int = Field(default=1800, ge=60, le=86400)
    recommendation_member_retention_days: int = Field(default=0, ge=0, le=3650)
    recommendation_parallel_job_ids: str = Field(
        default="*", pattern=r"^(?:\*|-|[1-9]\d*(?:,[1-9]\d*)*)$"
    )
    recommendation_condition_queries_enabled: bool = True
    recommendation_temporary_vectors_enabled: bool = True
    talent_fact_publication_enabled: bool = True
    recommendation_score_actors: str = DEFAULT_RESUME_ACTOR
    talent_fact_review_actors: str = DEFAULT_RESUME_ACTOR
    recommendation_vector_enabled: bool = False
    recommendation_vector_backend: Literal["milvus"] = "milvus"
    recommendation_vector_timeout_ms: int = Field(default=320, ge=20, le=5000)
    recommendation_vector_workers: int = Field(default=16, ge=8, le=64)
    recommendation_vector_max_depth: int = Field(default=400, ge=100, le=400)
    recommendation_funnel_enabled: bool = True
    recommendation_compiled_enabled: bool = True
    recommendation_collect_on_startup: bool = True
    recommendation_preload: bool = True
    recommendation_release_probe: bool = True
    recommendation_compact_receipt: bool = True
    recommendation_fact_cache_enabled: bool = True
    recommendation_bitmap_limit: int = Field(default=2048, ge=0, le=4096)

    object_store_provider: ObjectStoreProvider = "s3"
    object_store_endpoint: str | None = None
    object_store_bucket: str | None = None
    object_store_region: str = "us-east-1"
    object_store_access_key_id: SecretStr | None = None
    object_store_access_key_secret: SecretStr | None = None
    object_store_security_token: SecretStr | None = None
    object_store_use_cname: bool = False

    dashscope_api_key: SecretStr | None = None
    dashscope_compatible_base_url: str = (
        "https://dashscope.aliyuncs.com/compatible-mode/v1"
    )
    dashscope_http_base_url: str = "https://dashscope.aliyuncs.com/api/v1"
    dashscope_chat_model: str = "qwen3.8-flash"
    dashscope_vision_model: str = "qwen3-vl-plus"
    dashscope_embedding_model: str = "text-embedding-v4"
    dashscope_embedding_dimension: int = Field(default=1024, gt=0)
    dashscope_rerank_model: str = "qwen3-rerank"
    dashscope_timeout_seconds: float = Field(default=30, gt=0)

    resume_parser_cloud_enabled: bool = False
    resume_cloud_timeout_seconds: float | None = Field(
        default=None, gt=0, allow_inf_nan=False
    )
    resume_vision_model: str = "qwen3.8-flash"
    resume_vision_max_tokens: int = Field(default=16_384, gt=0)
    resume_document_model: str = "qwen-doc-turbo"
    resume_document_max_tokens: int = Field(default=24_576, gt=0)
    resume_mapping_model: str = "qwen3.8-flash"
    resume_mapping_max_tokens: int = Field(default=16_384, gt=0)
    resume_mapping_temperature: float = Field(default=0, ge=0, lt=2)
    resume_mapping_enable_thinking: bool = False
    job_parser_cloud_enabled: bool | None = None
    job_portrait_model_enabled: bool = True
    job_portrait_model: str = Field(
        default="qwen3.8-flash", min_length=1, max_length=64
    )
    job_portrait_model_timeout_seconds: float = Field(default=90, gt=0, le=120)

    knowledge_governance_mode: Literal["off", "shadow", "live"] = "live"
    knowledge_model_review_enabled: bool = True
    knowledge_review_model: str = "qwen3.8-flash"
    knowledge_verify_model: str = "deepseek-v4.1-flash-1214"
    knowledge_web_search_enabled: bool = True
    knowledge_search_model: str = "qwen3.8-flash"
    knowledge_review_concurrency: int = Field(default=4, ge=1, le=16)
    knowledge_review_timeout_seconds: float | None = Field(
        default=None, gt=0, allow_inf_nan=False
    )
    knowledge_refresh_enabled: bool = True

    talent_profile_workers: int = Field(default=3, ge=1, le=6)
    talent_profile_model_enabled: bool = True
    talent_profile_labels_model_enabled: bool = True
    talent_profile_model: str = Field(
        default="qwen3.8-flash", min_length=1, max_length=64
    )
    talent_profile_model_timeout_seconds: float = Field(default=8, gt=0, le=12)

    resume_data_key: SecretStr | None = None
    resume_object_prefix: str = Field(
        default="resumes", pattern=r"^[A-Za-z0-9_-]{1,40}$"
    )
    resume_actor: str = Field(default=DEFAULT_RESUME_ACTOR, min_length=1, max_length=64)

    # Domain publication can run while online semantic retrieval stays disabled.
    vector_index_enabled: bool = False
    # Opt in explicitly. An unavailable local encoder must never fall back to a remote provider.
    vector_local_bge_dir: Path | None = None
    vector_embedding_version: str = Field(
        default=CONTENT_VERSION, pattern=r"^[a-zA-Z0-9_.-]{1,64}$"
    )
    milvus_uri: str = "http://127.0.0.1:19530"
    milvus_token: SecretStr | None = None
    milvus_talent_index: Literal["FLAT", "HNSW", "IVF_FLAT"] = "FLAT"
    milvus_hnsw_m: int = Field(default=16, ge=4, le=64)
    milvus_hnsw_ef_construction: int = Field(default=200, ge=8, le=4096)
    milvus_hnsw_ef: int = Field(default=512, ge=16, le=8192)
    milvus_ivf_nlist: int = Field(default=4096, ge=1, le=65536)
    milvus_ivf_nprobe: int = Field(default=64, ge=1, le=65536)
    milvus_database: str = Field(
        default="talent_recommendation", pattern=r"^[a-zA-Z_][a-zA-Z0-9_]{0,127}$"
    )
    milvus_talent_collection: str = Field(
        default="talent_vector", pattern=r"^[a-zA-Z_][a-zA-Z0-9_]{0,127}$"
    )
    milvus_job_collection: str = Field(
        default="job_vector", pattern=r"^[a-zA-Z_][a-zA-Z0-9_]{0,127}$"
    )
    milvus_timeout_seconds: float = Field(default=10.0, gt=0, allow_inf_nan=False)

    xxl_job_admin_url: str | None = None
    xxl_job_access_token: SecretStr | None = None
    xxl_job_executor_url: str | None = None
    xxl_job_app_name: str = "talent-recommendation"
    xxl_job_advertise_url: str | None = None
    xxl_job_listen_host: str = "127.0.0.1"
    xxl_job_listen_port: int = Field(default=9999, ge=1, le=65535)
    xxl_job_log_dir: Path = BACKEND_DIR / ".runtime" / "xxl-job"

    @property
    def job_parser_cloud_active(self) -> bool:
        if self.job_parser_cloud_enabled is not None:
            return self.job_parser_cloud_enabled
        return self.resume_parser_cloud_enabled

    @property
    def job_portrait_available(self) -> bool:
        return self.job_portrait_model_enabled and (
            self.job_portrait_model == LOCAL_JOB_RULES
            or self.dashscope_api_key is not None
        )

    def require_database_url(self) -> URL:
        if self.database_url is None:
            raise MissingSetting("DATABASE_URL")
        return make_url(self.database_url.get_secret_value())
