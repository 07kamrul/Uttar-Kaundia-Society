"""Every API response must carry baseline security headers (clickjacking,
MIME sniffing, referrer leakage). HSTS is only sent when the request arrived
over HTTPS, so local HTTP development is unaffected."""

import pytest
from httpx import ASGITransport, AsyncClient
from starlette.applications import Starlette
from starlette.requests import Request
from starlette.responses import PlainTextResponse, Response
from starlette.routing import Route

from app.core.security_headers import SecurityHeadersMiddleware

pytestmark = [pytest.mark.asyncio, pytest.mark.integration]

EXPECTED_HEADERS = {
    "x-content-type-options": "nosniff",
    "x-frame-options": "DENY",
    "referrer-policy": "no-referrer",
}


async def test_health_response_has_baseline_security_headers(
    client: AsyncClient,
) -> None:
    response = await client.get("/health")

    assert response.status_code == 200
    for name, value in EXPECTED_HEADERS.items():
        assert response.headers.get(name) == value, name


async def test_api_json_response_has_baseline_security_headers(
    client: AsyncClient,
) -> None:
    response = await client.get("/api/stats")

    for name, value in EXPECTED_HEADERS.items():
        assert response.headers.get(name) == value, name


async def test_error_response_keeps_security_headers(client: AsyncClient) -> None:
    response = await client.get("/api/this-route-does-not-exist")

    assert response.status_code == 404
    for name, value in EXPECTED_HEADERS.items():
        assert response.headers.get(name) == value, name


async def test_api_response_sets_restrictive_csp(client: AsyncClient) -> None:
    response = await client.get("/health")

    csp = response.headers.get("content-security-policy", "")
    assert "default-src 'none'" in csp
    assert "frame-ancestors 'none'" in csp


async def test_uploads_keep_nosniff_but_stay_embeddable_by_the_web_app(
    client: AsyncClient,
) -> None:
    # The web app previews uploaded PDFs/images in iframes from another
    # origin, so /uploads must not send X-Frame-Options / frame-ancestors.
    response = await client.get("/uploads/anything.png")

    assert response.status_code == 401
    assert response.headers.get("x-content-type-options") == "nosniff"
    assert "x-frame-options" not in response.headers
    assert "content-security-policy" not in response.headers


async def test_header_set_by_the_route_is_kept_and_not_duplicated() -> None:
    # /health sets no security header itself, so exercise the middleware on a
    # tiny app whose route already sets X-Frame-Options.
    async def endpoint(_request: Request) -> Response:
        return PlainTextResponse("ok", headers={"X-Frame-Options": "SAMEORIGIN"})

    wrapped = SecurityHeadersMiddleware(Starlette(routes=[Route("/x", endpoint)]))
    async with AsyncClient(
        transport=ASGITransport(app=wrapped), base_url="http://test"
    ) as client:
        response = await client.get("/x")

    assert response.headers.get_list("x-frame-options") == ["SAMEORIGIN"]
    assert response.headers.get("x-content-type-options") == "nosniff"


@pytest.mark.parametrize(
    ("headers", "expect_hsts"),
    [
        ({}, False),
        ({"x-forwarded-proto": "http"}, False),
        ({"x-forwarded-proto": "https"}, True),
        ({"x-forwarded-proto": "HTTPS"}, True),
    ],
)
async def test_hsts_is_sent_only_when_the_request_was_https(
    client: AsyncClient, headers: dict[str, str], expect_hsts: bool
) -> None:
    response = await client.get("/health", headers=headers)

    hsts = response.headers.get("strict-transport-security")
    if expect_hsts:
        # No includeSubDomains: the API sits on a subdomain of a shared parent
        # domain, and that directive would pin HTTPS on every sibling host.
        assert hsts == "max-age=31536000"
    else:
        assert hsts is None


async def test_swagger_docs_are_exempt_from_the_csp_but_not_from_framing_rules(
    client: AsyncClient,
) -> None:
    # `default-src 'none'` would blank Swagger UI (it loads scripts/styles).
    response = await client.get("/docs")

    assert "content-security-policy" not in response.headers
    assert response.headers.get("x-frame-options") == "DENY"


async def test_path_that_merely_starts_with_uploads_gets_api_protection(
    client: AsyncClient,
) -> None:
    response = await client.get("/uploadsfoo")

    assert response.headers.get("x-frame-options") == "DENY"
    assert "frame-ancestors 'none'" in response.headers.get(
        "content-security-policy", ""
    )


async def test_authenticated_api_response_is_not_cacheable(
    client: AsyncClient, admin_user
) -> None:
    from app.core.security import create_access_token

    token = create_access_token(str(admin_user.id), admin_user.role.value)

    response = await client.get("/api/stats", headers={"Authorization": f"Bearer {token}"})

    assert response.headers.get("cache-control") == "no-store"


async def test_login_response_is_not_cacheable(client: AsyncClient) -> None:
    response = await client.post("/api/login", json={"identifier": "x@example.com", "password": "nope"})

    assert response.headers.get("cache-control") == "no-store"


async def test_anonymous_public_response_keeps_its_cache_policy(client: AsyncClient) -> None:
    response = await client.get("/api/stats")

    assert response.headers.get("cache-control") != "no-store"


async def test_route_cache_control_wins_over_no_store() -> None:
    async def media(_: Request) -> Response:
        return PlainTextResponse("ok", headers={"Cache-Control": "private, max-age=600"})

    app = SecurityHeadersMiddleware(Starlette(routes=[Route("/api/thing", media)]))
    async with AsyncClient(transport=ASGITransport(app=app), base_url="http://test") as c:
        response = await c.get("/api/thing", headers={"Authorization": "Bearer t"})

    assert response.headers.get("cache-control") == "private, max-age=600"
