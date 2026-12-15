from pydantic_settings import SettingsConfigDict

from app.core.config import Settings


class ResumeTestSettings(Settings):
    """Use only explicit test inputs, even when uv already loaded .env."""

    model_config = SettingsConfigDict(env_file=None)
    resume_parser_cloud_enabled: bool = False
    dashscope_compatible_base_url: str = (
        "https://cloud.example.invalid/compatible-mode/v1"
    )

    @classmethod
    def settings_customise_sources(cls, settings_cls, *, init_settings, **sources):
        return (init_settings,)
