import logging
from typing import List

from pydantic_settings import BaseSettings, SettingsConfigDict

logger = logging.getLogger("quantstat.config")


class Settings(BaseSettings):
    APP_NAME: str = "QuantStat Bank API"
    APP_ENV: str = "development"
    API_SECRET_KEY: str = "dev-insecure-key-change-me"  # nosec B105
    # Comma-separated list of allowed CORS origins; empty = no browser-origin allowed
    ALLOWED_ORIGINS: str = ""
    CACHE_TTL_SECONDS: int = 300           # 5 menit untuk data historis
    QUOTE_CACHE_TTL_SECONDS: int = 60      # 60 detik untuk harga near-realtime
    OVERVIEW_CACHE_TTL_SECONDS: int = 300  # 5 menit untuk ringkasan sektor (batch)
    RISK_FREE_RATE: float = 0.06           # BI-Rate acuan standar (6,00%)
    MAX_MONTE_CARLO_ITERATIONS: int = 2000

    model_config = SettingsConfigDict(
        env_file=".env",
        env_file_encoding="utf-8",
        extra="ignore",
    )

    @property
    def is_production(self) -> bool:
        return self.APP_ENV.lower() == "production"

    @property
    def cors_origins(self) -> List[str]:
        return [o.strip() for o in self.ALLOWED_ORIGINS.split(",") if o.strip()]

    _DEV_FALLBACK_KEY = "dev-insecure-key-change-me"  # nosec B105

    def validate_production_secrets(self) -> None:
        """Raise at startup if production is running with the insecure dev default key."""
        if self.is_production and self.API_SECRET_KEY == self._DEV_FALLBACK_KEY:
            raise RuntimeError(
                "API_SECRET_KEY must be explicitly set in production. "
                "Do NOT use the default development key."
            )


settings = Settings()
