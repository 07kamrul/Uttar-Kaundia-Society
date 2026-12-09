"""Breached-password check (Have I Been Pwned range API, k-anonymity)."""

import hashlib

import httpx
import pytest
from httpx import AsyncClient
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.security import create_access_token, hash_password
from app.models.credential import MemberCredential
from app.models.member import Member, MemberStatus
from app.services import breached_password
from tests.conftest import set_flag

LEAKED = "password123!"
_LEAKED_SHA1 = hashlib.sha1(LEAKED.encode()).hexdigest().upper()


def _range_body(include_leaked: bool) -> str:
    lines = ["0018A45C4D1DEF81644B54AB7F969B88D65:1", "00D4F6E8FA6EECAD2A3AA415EEC418D38EC:2"]
    if include_leaked:
        lines.append(f"{_LEAKED_SHA1[5:]}:12345")
    return "\r\n".join(lines)


@pytest.fixture
def seen_prefixes(monkeypatch: pytest.MonkeyPatch) -> list[str]:
    seen: list[str] = []

    async def fake_fetch(prefix: str) -> str:
        seen.append(prefix)
        return _range_body(include_leaked=prefix == _LEAKED_SHA1[:5])

    monkeypatch.setattr(breached_password, "_fetch_range", fake_fetch)
    return seen


@pytest.mark.unit
async def test_leaked_password_is_detected_sending_only_hash_prefix(seen_prefixes) -> None:
    assert await breached_password.is_breached(LEAKED) is True
    assert seen_prefixes == [_LEAKED_SHA1[:5]]  # never the password or full hash


@pytest.mark.unit
async def test_unknown_password_is_not_breached(seen_prefixes) -> None:
    assert await breached_password.is_breached("a-very-unusual-passphrase-91x") is False


@pytest.mark.unit
async def test_service_outage_fails_open(monkeypatch: pytest.MonkeyPatch) -> None:
    async def boom(_prefix: str) -> str:
        raise httpx.ConnectError("down")

    monkeypatch.setattr(breached_password, "_fetch_range", boom)

    assert await breached_password.is_breached(LEAKED) is False


@pytest.mark.integration
async def test_change_password_rejects_breached_password_when_flag_on(
    client: AsyncClient, db_session: AsyncSession, seen_prefixes
) -> None:
    member = Member(
        member_id="KAM-0009", status=MemberStatus.APPROVED, full_name="M", father_or_husband="F",
        mother="M", dob="1990-01-01", nationality="Bangladeshi", occupation="X", nid="1234567890",
        mobile="01700000009", gender="পুরুষ", email="b@example.com", admission_fee="1000",
        subscription="500", receipt_no="R-9", payment_method="cash", submission_date="2026-01-01",
    )
    db_session.add(member)
    await db_session.flush()
    db_session.add(MemberCredential(member_id=member.id, username="kam-0009",
                                    password_hash=hash_password("oldpass123")))
    await db_session.commit()
    await set_flag(db_session, "password_breach_check", True)
    headers = {"Authorization": f"Bearer {create_access_token(str(member.id), 'member')}"}

    response = await client.post(
        "/api/member/change-password",
        json={"current_password": "oldpass123", "new_password": LEAKED},
        headers=headers,
    )

    assert response.status_code == 422
    assert response.json()["detail"]["code"] == "PASSWORD_BREACHED"
