from pathlib import Path

from pydantic import Field, SecretStr
from pydantic_settings import BaseSettings, SettingsConfigDict
from sqlalchemy.engine import URL, make_url

from app.common.constants.resume_constants import DEFAULT_RESUME_ACTOR
from app.common.enums.storage_enums import ObjectStoreProvider
from app.exception.errors import MissingSetting

BACKEND_DIR = Path(__file__).resolve().parents[2]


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
    recommendation_es_index: str | None = Field(
        default=None, pattern=r"^[a-z][a-z0-9_-]{0,95}$"
    )
    recommendation_vector_enabled: bool = False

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
    dashscope_chat_model: str = "qwen-plus"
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
    job_portrait_model: str = Field(default="qwen3.8-flash", min_length=1, max_length=64)
    job_portrait_model_timeout_seconds: float = Field(default=30, gt=0, le=120)

    talent_profile_model_enabled: bool = True
    talent_profile_model: str = Field(
        default="qwen3.8-flash", min_length=1, max_length=64
    )
    talent_profile_model_timeout_seconds: float = Field(default=8, gt=0, le=12)

    resume_data_key: SecretStr | None = None
    resume_object_prefix: str = Field(
        default="resumes", pattern=r"^[A-Za-z0-9_-]{1,40}$"
    )
    resume_actor: str = Field(default=DEFAULT_RESUME_ACTOR, min_length=1, max_length=64)

    dashvector_endpoint: str | None = None
    dashvector_api_key: SecretStr | None = None
    dashvector_collection: str | None = None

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

    def require_database_url(self) -> URL:
        if self.database_url is None:
            raise MissingSetting("DATABASE_URL")
        return make_url(self.database_url.get_secret_value())
