from pydantic_settings import BaseSettings, SettingsConfigDict


class Settings(BaseSettings):
    model_config = SettingsConfigDict(env_file=".env", extra="ignore")

    ollama_address: str = "http://localhost:11434"
    ollama_model: str = "reefer/monicacodestral22b:latest"
    ollama_connect_timeout: float = 5.0
    ollama_read_timeout: float = 300.0
    host: str = "0.0.0.0"
    port: int = 8080


settings = Settings()
