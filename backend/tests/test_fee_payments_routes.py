"""Route tests for member fee payments, the fee-type catalog and the admin ledger."""

from datetime import date, timedelta

import pytest
from httpx import AsyncClient
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.security import create_access_token
from app.models.admin import AdminRole, AdminUser
from app.models.fee_payment import FeePayment
from app.models.fee_settings import FeeSetting
from app.models.member import Member
from app.models.picnic_payment import PicnicPayment

pytestmark = pytest.mark.asyncio


async def _seed_member(db_session: AsyncSession, email: str) -> Member:
    member = Member(
        status="approved",
        full_name=email.split("@")[0].title(),
        father_or_husband="father",
        mother="mother",
        dob="1990-01-01",
        nationality="Bangladeshi",
        occupation="job",
        nid=str(abs(hash(email)) % 10**10),
        mobile="0170000000",
        gender="male",
        email=email,
        admission_fee="2000",
        subscription="100",
        receipt_no="r",
        payment_method="cash",
        submission_date="2026-01-01",
    )
    db_session.add(member)
    await db_session.commit()
    await db_session.refresh(member)
    return member


def _member_auth(member: Member) -> dict[str, str]:
    return {"Authorization": f"Bearer {create_access_token(str(member.id), 'member')}"}


async def _admin_auth(
    db_session: AsyncSession, role: AdminRole = AdminRole.SUPER_ADMIN
):
    admin = AdminUser(
        email=f"{role.value}-fp@example.com",
        password_hash="x",
        name="Ledger Admin",
        role=role,
    )
    db_session.add(admin)
    await db_session.commit()
    await db_session.refresh(admin)
    return {"Authorization": f"Bearer {create_access_token(str(admin.id), role.value)}"}


def _body(**overrides) -> dict:
    return {
        "fee_type": "donation",
        "amount": "300.00",
        "payment_date": date.today().isoformat(),
        **overrides,
    }


CATALOG_SETTING_KEYS = (
    "fee_installment_amount",
    "fee_picnic_amount",
    "fee_maintenance_amount",
    "fee_development_amount",
)


def _catalog_settings(maintenance: int, start: date) -> list[FeeSetting]:
    # The resolver is all-or-nothing, so every catalog key must be configured.
    return [
        FeeSetting(
            key=key,
            value=maintenance if key == "fee_maintenance_amount" else 1,
            unit="taka",
            start_date=start,
        )
        for key in CATALOG_SETTING_KEYS
    ]


async def test_fee_types_requires_authentication(client: AsyncClient) -> None:
    response = await client.get("/api/member/fee-types")

    assert response.status_code in (401, 403)


async def test_fee_types_resolves_configured_amount_and_nulls_the_rest(
    client: AsyncClient, db_session: AsyncSession
) -> None:
    member = await _seed_member(db_session, "catalog@example.com")
    db_session.add_all(_catalog_settings(250, date(2000, 1, 1)))
    await db_session.commit()

    response = await client.get("/api/member/fee-types", headers=_member_auth(member))

    assert response.status_code == 200
    by_key = {row["key"]: row for row in response.json()}
    assert by_key["maintenance"]["default_amount"] == 250.0
    assert by_key["maintenance"]["unit"] == "taka"
    assert by_key["donation"] == {
        "key": "donation",
        "default_amount": None,
        "unit": None,
    }
    assert by_key["development"]["default_amount"] == 1.0


async def test_fee_types_respects_payment_date_version(
    client: AsyncClient, db_session: AsyncSession
) -> None:
    member = await _seed_member(db_session, "versions@example.com")
    db_session.add_all(_catalog_settings(400, date(2030, 1, 1)))
    await db_session.commit()

    before = await client.get(
        "/api/member/fee-types",
        params={"payment_date": "2029-12-31"},
        headers=_member_auth(member),
    )
    after = await client.get(
        "/api/member/fee-types",
        params={"payment_date": "2030-01-01"},
        headers=_member_auth(member),
    )

    before_row = next(r for r in before.json() if r["key"] == "maintenance")
    after_row = next(r for r in after.json() if r["key"] == "maintenance")
    assert before_row["default_amount"] is None
    assert after_row["default_amount"] == 400.0
    assert after_row["unit"] == "taka"


async def test_fee_types_readable_by_admin_account(
    client: AsyncClient, db_session: AsyncSession
) -> None:
    headers = await _admin_auth(db_session)

    response = await client.get("/api/member/fee-types", headers=headers)

    assert response.status_code == 200
    assert {row["key"] for row in response.json()} >= {"donation", "extra"}


async def test_member_creates_fee_payment_and_lists_it_newest_first(
    client: AsyncClient, db_session: AsyncSession
) -> None:
    member = await _seed_member(db_session, "payer@example.com")
    headers = _member_auth(member)

    older = await client.post(
        "/api/member/fee-payments",
        json=_body(payment_date="2026-01-10", note="older"),
        headers=headers,
    )
    newer = await client.post(
        "/api/member/fee-payments",
        json=_body(payment_date="2026-02-10", receipt_no="R-2"),
        headers=headers,
    )
    listing = await client.get("/api/member/fee-payments", headers=headers)

    assert older.status_code == 201
    assert newer.status_code == 201
    created = newer.json()
    assert created["member_id"] == member.id
    assert created["fee_type"] == "donation"
    assert created["receipt_no"] == "R-2"
    assert created["status"] == "approved"
    assert listing.status_code == 200
    assert [row["payment_date"] for row in listing.json()] == [
        "2026-02-10",
        "2026-01-10",
    ]


async def test_member_list_excludes_other_members_payments(
    client: AsyncClient, db_session: AsyncSession
) -> None:
    mine = await _seed_member(db_session, "mine@example.com")
    other = await _seed_member(db_session, "other@example.com")
    db_session.add(
        FeePayment(
            member_id=other.id,
            fee_type="extra",
            amount=10,
            payment_date=date(2026, 1, 1),
        )
    )
    await db_session.commit()

    response = await client.get("/api/member/fee-payments", headers=_member_auth(mine))

    assert response.status_code == 200
    assert response.json() == []


async def test_create_rejects_future_payment_date(
    client: AsyncClient, db_session: AsyncSession
) -> None:
    member = await _seed_member(db_session, "future@example.com")
    tomorrow = (date.today() + timedelta(days=1)).isoformat()

    response = await client.post(
        "/api/member/fee-payments",
        json=_body(payment_date=tomorrow),
        headers=_member_auth(member),
    )

    assert response.status_code == 422
    assert response.json()["detail"] == "Payment date cannot be in the future."


async def test_create_rejects_unknown_fee_type(
    client: AsyncClient, db_session: AsyncSession
) -> None:
    member = await _seed_member(db_session, "unknown@example.com")

    response = await client.post(
        "/api/member/fee-payments",
        json=_body(fee_type="nonsense"),
        headers=_member_auth(member),
    )

    assert response.status_code == 422
    assert "Unknown fee type" in str(response.json()["detail"])


@pytest.mark.parametrize("method", ["get", "post"])
async def test_fee_manager_cannot_use_member_fee_payments(
    client: AsyncClient, db_session: AsyncSession, method: str
) -> None:
    headers = await _admin_auth(db_session, AdminRole.EXECUTIVE_COMMITTEE)
    kwargs = {"json": _body()} if method == "post" else {}

    response = await getattr(client, method)(
        "/api/member/fee-payments", headers=headers, **kwargs
    )

    assert response.status_code == 403
    assert response.json()["detail"] == "Fee managers cannot make member payments."


async def test_member_fee_payments_require_authentication(client: AsyncClient) -> None:
    response = await client.get("/api/member/fee-payments")

    assert response.status_code in (401, 403)


async def test_member_token_without_member_row_is_rejected(
    client: AsyncClient, db_session: AsyncSession
) -> None:
    headers = {"Authorization": f"Bearer {create_access_token('99999', 'member')}"}

    response = await client.get("/api/member/fee-payments", headers=headers)

    assert response.status_code == 403
    assert "not linked to a member profile" in response.json()["detail"]


async def test_admin_ledger_filters_and_totals_without_picnic(
    client: AsyncClient, db_session: AsyncSession
) -> None:
    a = await _seed_member(db_session, "ledgera@example.com")
    b = await _seed_member(db_session, "ledgerb@example.com")
    db_session.add_all(
        [
            FeePayment(
                member_id=a.id,
                fee_type="donation",
                amount=100,
                payment_date=date(2026, 1, 5),
            ),
            FeePayment(
                member_id=a.id,
                fee_type="donation",
                amount=50,
                payment_date=date(2026, 3, 5),
            ),
            FeePayment(
                member_id=b.id,
                fee_type="extra",
                amount=70,
                payment_date=date(2026, 2, 5),
            ),
            FeePayment(
                member_id=b.id,
                fee_type="extra",
                amount=900,
                payment_date=date(2026, 2, 6),
                status="rejected",
            ),
        ]
    )
    await db_session.commit()
    headers = await _admin_auth(db_session)

    everything = await client.get(
        "/api/admin/fee-payments", params={"fee_type": "extra"}, headers=headers
    )
    by_member = await client.get(
        "/api/admin/fee-payments",
        params={
            "member_id": a.id,
            "fee_type": "donation",
            "date_from": "2026-02-01",
            "date_to": "2026-12-31",
        },
        headers=headers,
    )

    assert everything.status_code == 200
    body = everything.json()
    assert body["count"] == 2
    assert body["total_collected"] == 70.0  # rejected row listed, not totalled
    assert {i["source"] for i in body["items"]} == {"fee_payment"}
    assert by_member.json()["count"] == 1
    assert by_member.json()["total_collected"] == 50.0
    assert by_member.json()["items"][0]["member_name"] == a.full_name


async def test_admin_ledger_merges_picnic_rows_and_counts_approved_only(
    client: AsyncClient, db_session: AsyncSession
) -> None:
    member = await _seed_member(db_session, "picnic@example.com")
    db_session.add_all(
        [
            FeePayment(
                member_id=member.id,
                fee_type="donation",
                amount=100,
                payment_date=date(2026, 1, 5),
            ),
            PicnicPayment(
                member_id=member.id,
                head_price=500,
                additional_price=300,
                additional_count=2,
                total=1100,
                payment_date=date(2026, 2, 5),
            ),
            PicnicPayment(
                member_id=member.id,
                head_price=500,
                additional_price=300,
                additional_count=0,
                total=500,
                payment_date=date(2026, 3, 5),
                status="pending",
            ),
        ]
    )
    await db_session.commit()
    headers = await _admin_auth(db_session)

    response = await client.get("/api/admin/fee-payments", headers=headers)

    assert response.status_code == 200
    body = response.json()
    assert body["count"] == 3
    assert body["total_collected"] == 1200.0  # pending picnic excluded
    picnic = [i for i in body["items"] if i["source"] == "picnic_payment"]
    assert all(i["id"] < 0 and i["fee_type"] == "picnic" for i in picnic)
    assert any("2 additional" in i["note"] for i in picnic)
    dates = [i["payment_date"] for i in body["items"]]
    assert dates == sorted(dates, reverse=True)


async def test_admin_ledger_requires_permission(
    client: AsyncClient, db_session: AsyncSession
) -> None:
    member = await _seed_member(db_session, "nopriv@example.com")

    response = await client.get("/api/admin/fee-payments", headers=_member_auth(member))

    assert response.status_code in (401, 403)
