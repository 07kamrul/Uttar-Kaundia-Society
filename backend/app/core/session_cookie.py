"""Refresh-token cookie for the web app.

The refresh token rides in an HttpOnly cookie so page JavaScript (and any XSS)
can never read it. It is scoped to the refresh path, Secure, and SameSite=Strict;
cookie-authenticated refreshes additionally require a custom header, which a
cross-site form cannot send and which forces a CORS preflight for fetch().
"""

from typing import TypeVar

from fastapi import HTTPException, Request, Response, status
from pydantic import BaseModel

from app.core.config import get_settings

REFRESH_COOKIE_NAME = "krmf_refresh"
REFRESH_COOKIE_PATH = "/api/refresh"
CSRF_HEADER = "X-Requested-With"
CSRF_HEADER_VALUE = "krmf"

_SECONDS_PER_DAY = 24 * 60 * 60


def set_refresh_cookie(response: Response, refresh_token: str) -> None:
    response.set_cookie(
        key=REFRESH_COOKIE_NAME,
        value=refresh_token,
        max_age=get_settings().refresh_token_expire_days * _SECONDS_PER_DAY,
        path=REFRESH_COOKIE_PATH,
        secure=True,
        httponly=True,
        samesite="strict",
    )


def clear_refresh_cookie(response: Response) -> None:
    response.delete_cookie(
        key=REFRESH_COOKIE_NAME,
        path=REFRESH_COOKIE_PATH,
        secure=True,
        httponly=True,
        samesite="strict",
    )


def is_web_client(request: Request) -> bool:
    """The web app sends the CSRF header on every session call; mobile does not."""
    return request.headers.get(CSRF_HEADER) == CSRF_HEADER_VALUE


_TokenModel = TypeVar("_TokenModel", bound=BaseModel)


def for_client(request: Request, tokens: _TokenModel) -> _TokenModel:
    """Web clients get an empty ``refresh_token`` in the body: theirs lives only
    in the HttpOnly cookie, out of reach of page script. Mobile keeps it."""
    if not is_web_client(request):
        return tokens
    return tokens.model_copy(update={"refresh_token": ""})


def _forbidden(detail: str) -> HTTPException:
    return HTTPException(status_code=status.HTTP_403_FORBIDDEN, detail=detail)


def read_refresh_cookie(request: Request) -> str | None:
    """The cookie value, after the CSRF header and Origin allow-list checks."""
    value = request.cookies.get(REFRESH_COOKIE_NAME)
    if not value:
        return None
    if not is_web_client(request):
        raise _forbidden("CSRF check failed")
    origin = request.headers.get("origin")
    if origin is not None and origin not in get_settings().cors_origins_list:
        raise _forbidden("CSRF check failed")
    return value
