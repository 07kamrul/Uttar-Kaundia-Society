"""Baseline security headers for every HTTP response.

Pure ASGI middleware (not ``BaseHTTPMiddleware``) so streaming responses and
the static ``/uploads`` mount are not buffered. Headers are added with
``setdefault`` semantics: a route or mount that already set one keeps its value.
"""

from starlette.datastructures import MutableHeaders
from starlette.types import ASGIApp, Message, Receive, Scope, Send

UPLOADS_PREFIX = "/uploads"
# Swagger/ReDoc load their own scripts and styles; `default-src 'none'` would
# blank them, so they skip the CSP (but keep every other header).
DOCS_PATHS = frozenset({"/docs", "/redoc", "/openapi.json", "/docs/oauth2-redirect"})
# One year, deliberately WITHOUT includeSubDomains: the API lives on a
# subdomain of a shared parent domain, and that directive would pin HTTPS on
# every sibling host for the whole period.
HSTS_MAX_AGE_SECONDS = 31_536_000

# API responses are JSON/PDF, never documents that load sub-resources.
API_CSP = "default-src 'none'; frame-ancestors 'none'"

_BASE_HEADERS: tuple[tuple[str, str], ...] = (
    ("X-Content-Type-Options", "nosniff"),
    ("Referrer-Policy", "no-referrer"),
)
# Not applied to /uploads: the web app previews uploaded PDFs/images in
# iframes from another origin, which DENY / frame-ancestors would break.
_API_ONLY_HEADERS: tuple[tuple[str, str], ...] = (
    ("X-Frame-Options", "DENY"),
    ("Content-Security-Policy", API_CSP),
)


def _is_uploads_path(path: str) -> bool:
    # Exact segment match: `/uploadsfoo` is not the uploads mount.
    return path == UPLOADS_PREFIX or path.startswith(f"{UPLOADS_PREFIX}/")


def _headers_for(path: str) -> tuple[tuple[str, str], ...]:
    if _is_uploads_path(path):
        return _BASE_HEADERS
    if path in DOCS_PATHS:
        return (*_BASE_HEADERS, ("X-Frame-Options", "DENY"))
    return (*_BASE_HEADERS, *_API_ONLY_HEADERS)


def _is_https(scope: Scope, request_headers: dict[str, str]) -> bool:
    return (
        scope.get("scheme") == "https"
        or request_headers.get("x-forwarded-proto", "").lower() == "https"
    )


class SecurityHeadersMiddleware:
    def __init__(self, app: ASGIApp) -> None:
        self.app = app

    async def __call__(self, scope: Scope, receive: Receive, send: Send) -> None:
        if scope["type"] != "http":
            await self.app(scope, receive, send)
            return

        request_headers = {
            k.decode("latin-1").lower(): v.decode("latin-1")
            for k, v in scope["headers"]
        }
        is_https = _is_https(scope, request_headers)
        pairs = _headers_for(scope.get("path", ""))

        async def send_with_headers(message: Message) -> None:
            if message["type"] == "http.response.start":
                headers = MutableHeaders(scope=message)
                for name, value in pairs:
                    if name not in headers:
                        headers[name] = value
                if is_https and "Strict-Transport-Security" not in headers:
                    headers["Strict-Transport-Security"] = (
                        f"max-age={HSTS_MAX_AGE_SECONDS}"
                    )
            await send(message)

        await self.app(scope, receive, send_with_headers)
