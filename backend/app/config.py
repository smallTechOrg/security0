from pathlib import Path
from pydantic_settings import BaseSettings, SettingsConfigDict
ROOT = Path(__file__).resolve().parents[2]
class Settings(BaseSettings):
    environment: str = "local"
    database_url: str = "sqlite:///./data/app.db"
    app_secret_key: str = "change-me"
    # LLM calls go only through router0, smallTech's OpenAI-compatible gateway. No key = LLM off
    # (report intelligence stays deterministic).
    router0_api_key: str = ""
    router0_base_url: str = "https://api.router0.smalltech.in/v1"
    router0_model: str = "claude-haiku-5-5"
    upi_id: str = ""  # UPI handle for QR payments, e.g. yourname@bank
    cors_origins: str = "http://127.0.0.1:5173,http://localhost:5173"
    default_budget_usd: float = 2.0
    demo_unlock_detailed: bool = True  # DEMO: detailed scans run without payment; set False to re-enable gating
    browser_recon_enabled: bool = True
    browser_headless: bool = True
    browser_timeout_ms: int = 15000
    browser_max_network_events: int = 100
    browser_artifacts_dir: str = "data/artifacts"
    model_config = SettingsConfigDict(env_file=(ROOT/'.env', ROOT/'backend/.env', '.env'), extra='ignore')
    @property
    def router0_key_present(self) -> bool: return bool(self.router0_api_key.strip())
settings = Settings()
