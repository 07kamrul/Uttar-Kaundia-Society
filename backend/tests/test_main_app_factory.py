"""Tests for the create_app() application factory in app.main."""

import pytest
from httpx import ASGITransport, AsyncClient

from app.main import API_PREFIX, API_ROUTERS, app, create_app

EXPECTED_MIDDLEWARE_OUTER_TO_INNER = [
    "SecurityHeadersMiddleware",
    "TimingMiddleware",
    "GZipMiddleware",
    "CORSMiddleware",
    "CorsSafeErrorMiddleware",
]


def _route_signature(application) -> list[tuple[str | None, tuple[str, ...]]]:
    return [
        (getattr(route, "path", None), tuple(sorted(getattr(route, "methods", None) or [])))
        for route in application.routes
    ]


@pytest.mark.unit
def test_create_app_returns_a_new_instance_each_call() -> None:
    # Act
    first = create_app()
    second = create_app()

    # Assert
    assert first is not second
    assert first is not app


@pytest.mark.unit
def test_create_app_registers_the_same_routes_as_the_module_app() -> None:
    fresh = create_app()

    assert _route_signature(fresh) == _route_signature(app)


@pytest.mark.unit
def test_factory_app_exposes_the_same_openapi_paths_as_the_module_app() -> None:
    fresh = create_app()

    assert set(fresh.openapi()["paths"]) == set(app.openapi()["paths"])


@pytest.mark.unit
def test_every_documented_api_path_is_under_the_api_prefix() -> None:
    fresh = create_app()
    non_api_paths = {"/health"}

    paths = set(fresh.openapi()["paths"]) - non_api_paths

    assert API_ROUTERS
    assert paths
    assert all(path.startswith(f"{API_PREFIX}/") for path in paths)


@pytest.mark.unit
def test_middleware_order_keeps_cors_outside_the_error_handler() -> None:
    fresh = create_app()

    names = [middleware.cls.__name__ for middleware in fresh.user_middleware]

    assert names == EXPECTED_MIDDLEWARE_OUTER_TO_INNER


@pytest.mark.integration
async def test_factory_app_serves_health() -> None:
    # Arrange
    fresh = create_app()

    # Act
    async with AsyncClient(transport=ASGITransport(app=fresh), base_url="http://test") as client:
        response = await client.get("/health")

    # Assert
    assert response.status_code == 200
    assert response.json() == {"status": "ok"}


@pytest.mark.asyncio
@pytest.mark.parametrize("enabled,expected", [(False, 404), (True, 200)])
async def test_api_docs_follow_the_docs_setting(monkeypatch, enabled: bool, expected: int) -> None:
    from httpx import ASGITransport, AsyncClient

    from app import main
    from app.core.config import get_settings

    monkeypatch.setattr(get_settings(), "api_docs_enabled", enabled)
    application = main.create_app()

    async with AsyncClient(transport=ASGITransport(app=application), base_url="http://test") as c:
        assert (await c.get("/openapi.json")).status_code == expected
        assert (await c.get("/docs")).status_code == expected
