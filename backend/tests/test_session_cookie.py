"""Refresh-token session: HttpOnly cookie for the web app, body token for mobile."""

import pytest
import pytest_asyncio
from httpx import AsyncClient
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.security import create_access_token, create_refresh_token, hash_password
from app.core.session_cookie import CSRF_HEADER, CSRF_HEADER_VALUE, REFRESH_COOKIE_NAME
from app.models.admin import AdminUser
from app.models.credential import MemberCredential
from app.models.member import Member, MemberStatus

pytestmark = pytest.mark.asyncio

ADMIN_LOGIN = {"identifier": "admin@example.com", "password": "adminpass123"}
CSRF = {CSRF_HEADER: CSRF_HEADER_VALUE}


def _set_cookie_header(response) -> str:
    headers = [v for k, v in response.headers.multi_items() if k.lower() == "set-cookie"]
    matching = [h for h in headers if h.startswith(f"{REFRESH_COOKIE_NAME}=")]
    assert matching, f"no {REFRESH_COOKIE_NAME} cookie in {headers}"
    return matching[0]


def _cookie_value(response) -> str:
    return _set_cookie_header(response).split(";", 1)[0].split("=", 1)[1]


async def _refresh_with_cookie(client: AsyncClient, value: str, headers: dict | None = None):
    return await client.post(
        "/api/refresh",
        headers={"Cookie": f"{REFRESH_COOKIE_NAME}={value}", **(headers or {})},
    )


@pytest_asyncio.fixture
async def member_credential(db_session: AsyncSession) -> MemberCredential:
    member = Member(
        member_id="KAM-0001", status=MemberStatus.APPROVED, full_name="Test Member",
        father_or_husband="F", mother="M", dob="1990-01-01", nationality="Bangladeshi",
        occupation="Farmer", nid="1234567890", mobile="01700000000", gender="পুরুষ",
        email="member@example.com", admission_fee="1000", subscription="500",
        receipt_no="R-1", payment_method="cash", submission_date="2026-01-01",
    )
    db_session.add(member)
    await db_session.flush()
    credential = MemberCredential(
        member_id=member.id, username="kam-0001",
        password_hash=hash_password("memberpass1"), must_change_password=False,
    )
    db_session.add(credential)
    await db_session.commit()
    return credential


async def test_login_sets_httponly_strict_refresh_cookie(client, admin_user) -> None:
    response = await client.post("/api/login", json=ADMIN_LOGIN)

    assert response.status_code == 200
    cookie = _set_cookie_header(response).lower()
    assert "httponly" in cookie
    assert "secure" in cookie
    assert "samesite=strict" in cookie
    assert "path=/api/refresh" in cookie


async def test_refresh_with_cookie_issues_new_session(client, admin_user) -> None:
    login = await client.post("/api/login", json=ADMIN_LOGIN)

    response = await _refresh_with_cookie(client, _cookie_value(login), CSRF)

    assert response.status_code == 200
    body = response.json()
    assert body["access_token"]
    assert body["role"] == "executive_committee"
    assert body["permissions"]
    assert _cookie_value(response)  # rotated cookie


async def test_refresh_cookie_without_csrf_header_is_rejected(client, admin_user) -> None:
    login = await client.post("/api/login", json=ADMIN_LOGIN)

    response = await _refresh_with_cookie(client, _cookie_value(login))

    assert response.status_code == 403


async def test_refresh_without_any_token_is_unauthorized(client) -> None:
    response = await client.post("/api/refresh", headers=CSRF)

    assert response.status_code == 401


async def test_refresh_rejects_access_token(client, admin_user: AdminUser) -> None:
    access = create_access_token(str(admin_user.id), admin_user.role.value)

    response = await _refresh_with_cookie(client, access, CSRF)

    assert response.status_code == 401


async def test_refresh_rejects_revoked_token_version(
    client, db_session: AsyncSession, admin_user: AdminUser
) -> None:
    token = create_refresh_token(str(admin_user.id), admin_user.role.value, admin_user.token_version)
    admin_user.token_version += 1
    await db_session.commit()

    response = await _refresh_with_cookie(client, token, CSRF)

    assert response.status_code == 401


async def test_refresh_with_body_token_supports_mobile(
    client, member_credential: MemberCredential
) -> None:
    token = create_refresh_token(str(member_credential.member_id), "member", 0)

    response = await client.post("/api/refresh", json={"refresh_token": token})

    assert response.status_code == 200
    assert response.json()["role"] == "member"
    assert response.json()["refresh_token"]


async def test_member_login_sets_cookie(client, member_credential) -> None:
    response = await client.post(
        "/api/login", json={"identifier": "kam-0001", "password": "memberpass1"}
    )

    assert response.status_code == 200
    assert _cookie_value(response)


async def test_logout_clears_refresh_cookie(client) -> None:
    response = await client.post("/api/logout", headers=CSRF)

    assert response.status_code == 204
    cookie = _set_cookie_header(response).lower()
    assert "max-age=0" in cookie or "expires=thu, 01 jan 1970" in cookie


async def test_change_password_rotates_refresh_cookie(
    client, member_credential: MemberCredential
) -> None:
    access = create_access_token(str(member_credential.member_id), "member", 0)

    response = await client.post(
        "/api/member/change-password",
        json={"current_password": "memberpass1", "new_password": "brandnew99"},
        headers={"Authorization": f"Bearer {access}"},
    )

    assert response.status_code == 200
    assert _cookie_value(response) == response.json()["refresh_token"]


async def test_successful_login_is_audited_without_secrets(
    client, db_session: AsyncSession, admin_user: AdminUser
) -> None:
    from sqlalchemy import select

    from app.models.audit_log import AuditLog

    await client.post("/api/login", json=ADMIN_LOGIN)

    rows = (await db_session.execute(select(AuditLog).where(AuditLog.action == "auth.login"))).scalars().all()
    assert len(rows) == 1
    assert rows[0].actor_admin_id == admin_user.id
    assert rows[0].entity_id == str(admin_user.id)
    assert "adminpass123" not in (rows[0].detail or "")


async def test_failed_login_writes_no_audit_row(client, db_session: AsyncSession, admin_user) -> None:
    from sqlalchemy import select

    from app.models.audit_log import AuditLog

    await client.post("/api/login", json={"identifier": "admin@example.com", "password": "wrong"})

    assert (await db_session.execute(select(AuditLog))).scalars().all() == []


async def test_web_login_gets_no_refresh_token_in_body(client, admin_user) -> None:
    # The web app identifies itself with the CSRF header; its refresh token
    # lives only in the HttpOnly cookie, never in script-readable JSON.
    response = await client.post("/api/login", json=ADMIN_LOGIN, headers=CSRF)

    assert response.status_code == 200
    assert response.json()["refresh_token"] == ""
    assert _cookie_value(response)


async def test_web_refresh_gets_no_refresh_token_in_body(client, admin_user) -> None:
    login = await client.post("/api/login", json=ADMIN_LOGIN, headers=CSRF)

    response = await _refresh_with_cookie(client, _cookie_value(login), CSRF)

    assert response.json()["refresh_token"] == ""
    assert response.json()["access_token"]


async def test_mobile_login_still_gets_refresh_token_in_body(client, admin_user) -> None:
    response = await client.post("/api/login", json=ADMIN_LOGIN)

    assert response.json()["refresh_token"]


async def test_cookie_refresh_from_foreign_origin_is_rejected(client, admin_user) -> None:
    login = await client.post("/api/login", json=ADMIN_LOGIN)

    response = await _refresh_with_cookie(
        client, _cookie_value(login), {**CSRF, "Origin": "https://evil.example"}
    )

    assert response.status_code == 403
