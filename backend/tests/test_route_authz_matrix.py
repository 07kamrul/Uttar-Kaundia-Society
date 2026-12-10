"""Authorization matrix: every API route that is not on the explicit public
allow-list must reject a request with no credentials, and one with a garbage
bearer token, with 401/403 - before doing any work.

A new route that forgets its auth dependency fails here, so the allow-list is
the single reviewed place where "this endpoint is public" is decided."""

import re

import pytest
from httpx import AsyncClient
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.config import Settings, get_settings
from app.main import app
from tests.conftest import set_flag

pytestmark = [pytest.mark.integration]

REJECTED = {401, 403}
GARBAGE_TOKEN = "Bearer not.a.real.jwt"
IGNORED_METHODS = {"HEAD", "OPTIONS"}

# (METHOD, path template) pairs that are public on purpose.
PUBLIC_ROUTES: frozenset[tuple[str, str]] = frozenset(
    {
        ("POST", "/api/login"),
        # Only expires the HttpOnly refresh cookie; nothing to protect.
        ("POST", "/api/logout"),
        ("POST", "/api/admin/login"),
        ("POST", "/api/member/login"),
        ("POST", "/api/forgot-password"),
        ("POST", "/api/reset-password"),
        ("POST", "/api/submissions"),
        ("GET", "/api/public/stats"),
        ("GET", "/api/public/registration-config"),
        ("GET", "/api/public/fee-settings"),
        ("POST", "/api/public/registration/subscription-quote"),
        ("GET", "/api/public/config-lists/{category}"),
        ("GET", "/api/public/notices"),
        ("GET", "/api/public/events"),
        ("GET", "/api/public/feature-flags"),
        ("GET", "/api/public/helpline"),
        ("GET", "/api/data/{name}"),
        ("GET", "/health"),
    }
)

# Routes whose auth is decided inside the handler (optional-auth), so the
# request must be otherwise valid to reach it. Anonymous access is off by
# default (see test_plot_map_anonymous_view_is_off_by_default).
REQUIRED_QUERY: dict[tuple[str, str], dict[str, str]] = {
    ("GET", "/api/member/plot-map"): {"bbox": "0,0,1,1"},
}

# Routes sitting behind a feature flag answer 404 FEATURE_DISABLED before the
# permission check while the flag is off. Switch them on so the matrix proves
# the permission guard that sits behind the flag.
FEATURE_FLAGS_TO_ENABLE = ("pay_verify_other_fees",)

_PATH_PARAM = re.compile(r"\{[^}]+\}")
_HTTP_METHODS = {"get", "post", "put", "patch", "delete"}


def _all_routes() -> set[tuple[str, str]]:
    """Every (METHOD, path template) the app serves, read from the public
    OpenAPI schema. (Iterating ``app.routes`` is not reliable: newer FastAPI
    wraps ``include_router`` in lazy private objects. No route in this app
    sets ``include_in_schema=False``, so the schema is complete.)"""
    paths = app.openapi()["paths"]
    return {
        (method.upper(), path)
        for path, operations in paths.items()
        for method in operations
        if method in _HTTP_METHODS
    }


def _protected_routes() -> list[tuple[str, str]]:
    return sorted(_all_routes() - PUBLIC_ROUTES)


def _concrete(path: str) -> str:
    return _PATH_PARAM.sub("1", path)


async def _failures(
    client: AsyncClient, db_session: AsyncSession, headers: dict[str, str]
) -> list[str]:
    for flag in FEATURE_FLAGS_TO_ENABLE:
        await set_flag(db_session, flag, True)
    failures: list[str] = []
    for method, path in _protected_routes():
        response = await client.request(
            method,
            _concrete(path),
            headers=headers,
            params=REQUIRED_QUERY.get((method, path)),
        )
        if response.status_code not in REJECTED:
            failures.append(f"{method} {path} -> {response.status_code}")
    return failures


def test_matrix_covers_a_meaningful_number_of_routes() -> None:
    # Guards against the matrix silently testing nothing (e.g. app.routes
    # changing shape).
    assert len(_protected_routes()) > 100


def test_public_allow_list_only_names_existing_routes() -> None:
    stale = sorted(PUBLIC_ROUTES - _all_routes())

    assert not stale, f"allow-list entries with no matching route: {stale}"


def test_plot_map_anonymous_view_is_off_by_default() -> None:
    # The owner popup carries personal contact details, so the optional-auth
    # map must stay private unless an operator opts in.
    default = Settings.model_fields["boundary_map_public_view"].default

    assert default is False


async def test_protected_routes_reject_requests_without_credentials(
    client: AsyncClient, db_session: AsyncSession, monkeypatch: pytest.MonkeyPatch
) -> None:
    monkeypatch.setattr(get_settings(), "boundary_map_public_view", False)

    failures = await _failures(client, db_session, headers={})

    assert not failures, "routes reachable without credentials:\n" + "\n".join(failures)


async def test_protected_routes_reject_a_garbage_bearer_token(
    client: AsyncClient, db_session: AsyncSession, monkeypatch: pytest.MonkeyPatch
) -> None:
    monkeypatch.setattr(get_settings(), "boundary_map_public_view", False)

    failures = await _failures(
        client, db_session, headers={"Authorization": GARBAGE_TOKEN}
    )

    assert not failures, "routes accepting a garbage token:\n" + "\n".join(failures)
