"""Session renewal and sign-out.

Web clients send the refresh token as the HttpOnly cookie (plus the CSRF
header); mobile clients send it in the JSON body. Each refresh re-reads the
account so role/permission changes and revocations (token_version bumps on
password change/reset) take effect immediately, and re-issues the refresh
token. Earlier refresh tokens are NOT individually revoked - that needs a
server-side session store (see the follow-up in the security notes).
"""

from fastapi import APIRouter, Body, Depends, HTTPException, Request, Response, status
from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession

from app.api.routes.auth import _admin_token_response, _member_token_response
from app.core.security import ADMIN_ROLES, decode_token, normalize_token_role, token_version_matches
from app.core.session_cookie import (
    clear_refresh_cookie,
    for_client,
    read_refresh_cookie,
    set_refresh_cookie,
)
from app.db.session import get_db
from app.models.admin import AdminUser
from app.models.credential import MemberCredential
from app.schemas.auth import RefreshRequest, TokenResponse

router = APIRouter(tags=["auth"])

_INVALID = "Invalid or expired session"


def _unauthorized() -> HTTPException:
    return HTTPException(status_code=status.HTTP_401_UNAUTHORIZED, detail=_INVALID)


def _refresh_payload(raw_token: str | None) -> tuple[dict, int]:
    if not raw_token:
        raise _unauthorized()
    payload = decode_token(raw_token)
    if payload is None or payload.get("type") != "refresh":
        raise _unauthorized()
    try:
        return payload, int(payload["sub"])
    except (KeyError, TypeError, ValueError):
        raise _unauthorized()


async def _renew(db: AsyncSession, payload: dict, subject_id: int) -> TokenResponse:
    if normalize_token_role(payload.get("role")) in ADMIN_ROLES:
        admin = await db.get(AdminUser, subject_id)
        if admin is None or not token_version_matches(payload, admin.token_version):
            raise _unauthorized()
        return await _admin_token_response(db, admin)

    credential = (
        await db.execute(select(MemberCredential).where(MemberCredential.member_id == subject_id))
    ).scalar_one_or_none()
    if credential is None or not token_version_matches(payload, credential.token_version):
        raise _unauthorized()
    return await _member_token_response(db, credential)


@router.post("/refresh", response_model=TokenResponse)
async def refresh_session(
    request: Request,
    response: Response,
    body: RefreshRequest | None = Body(default=None),
    db: AsyncSession = Depends(get_db),
) -> TokenResponse:
    from_cookie = read_refresh_cookie(request)
    raw_token = from_cookie or (body.refresh_token if body else None)
    payload, subject_id = _refresh_payload(raw_token)
    tokens = await _renew(db, payload, subject_id)
    if from_cookie:
        set_refresh_cookie(response, tokens.refresh_token)
    return for_client(request, tokens)


@router.post("/logout", status_code=status.HTTP_204_NO_CONTENT)
async def logout(response: Response) -> Response:
    clear_refresh_cookie(response)
    response.status_code = status.HTTP_204_NO_CONTENT
    return response
