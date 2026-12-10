from app.core.config import Settings


def _settings(cors_origins: str) -> Settings:
    return Settings(app_env="test", cors_origins=cors_origins)


def test_cors_origins_list_splits_and_trims_whitespace() -> None:
    settings = _settings(" https://a.example , https://b.example ,, ")

    assert settings.cors_origins_list == ["https://a.example", "https://b.example"]


def test_cors_origins_list_strips_trailing_slash_so_browser_origin_matches() -> None:
    settings = _settings("https://kaundiaui.example/,http://localhost:2001/")

    assert settings.cors_origins_list == [
        "https://kaundiaui.example",
        "http://localhost:2001",
    ]
