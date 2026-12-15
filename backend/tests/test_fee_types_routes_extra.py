"""Extra coverage for the admin fee-type catalog routes: 404/409 paths,
version validation per calculation type, calculator edge cases and the
grouping of multi-version history."""

from datetime import date, timedelta

import pytest
from httpx import AsyncClient

from app.core.security import create_access_token
from app.models.admin import AdminUser
from app.models.fee_settings import FeeSetting, FeeType

pytestmark = [pytest.mark.asyncio, pytest.mark.integration]


def _headers(admin: AdminUser) -> dict:
    return {"Authorization": f"Bearer {create_access_token(str(admin.id), admin.role.value)}"}


async def _create(client: AsyncClient, admin: AdminUser, key: str, calc: str) -> None:
    response = await client.post(
        "/api/admin/fee-types",
        json={"key": key, "label_bn": key, "label_en": key, "calculation_type": calc},
        headers=_headers(admin),
    )
    assert response.status_code == 201


async def test_create_duplicate_key_conflicts(client, admin_user) -> None:
    # Arrange
    await _create(client, admin_user, "gate_fee", "fixed")

    # Act
    response = await client.post(
        "/api/admin/fee-types",
        json={"key": "gate_fee", "label_bn": "x", "label_en": "x"},
        headers=_headers(admin_user),
    )

    # Assert
    assert response.status_code == 409
    assert "already exists" in response.json()["detail"]


@pytest.mark.parametrize(
    ("method", "path"),
    [
        ("put", "/api/admin/fee-types/missing"),
        ("get", "/api/admin/fee-types/missing/versions"),
        ("post", "/api/admin/fee-types/missing/versions"),
        ("post", "/api/admin/fee-types/missing/calculate"),
    ],
)
async def test_unknown_fee_type_returns_404(client, admin_user, method, path) -> None:
    # Act
    response = await client.request(method, path, json={}, headers=_headers(admin_user))

    # Assert
    assert response.status_code == 404
    assert response.json()["detail"] == "Fee type not found"


async def test_update_without_changes_returns_current_state(client, admin_user) -> None:
    # Arrange
    await _create(client, admin_user, "gate_fee", "fixed")

    # Act
    response = await client.put(
        "/api/admin/fee-types/gate_fee", json={"label_en": "gate_fee"}, headers=_headers(admin_user)
    )

    # Assert
    assert response.status_code == 200
    assert response.json()["label_en"] == "gate_fee"
    assert response.json()["payment_count"] == 0


@pytest.mark.parametrize(
    ("key", "calc", "payload", "detail"),
    [
        ("gate_fee", "fixed", {}, "value is required"),
        ("tier_fee", "tiered", {"base_amount": 1}, "base_amount, additional_rate and base_threshold are required"),
        (
            "tier_fee",
            "tiered",
            {"base_amount": 1, "additional_rate": 1, "base_threshold": 0},
            "base_threshold must be positive",
        ),
        ("head_fee_x", "head_additional", {"head_fee": 1}, "head_fee and additional_head_fee are required"),
    ],
)
async def test_version_create_validates_required_fields(client, admin_user, key, calc, payload, detail) -> None:
    # Arrange
    await _create(client, admin_user, key, calc)

    # Act
    response = await client.post(f"/api/admin/fee-types/{key}/versions", json=payload, headers=_headers(admin_user))

    # Assert
    assert response.status_code == 422
    assert response.json()["detail"] == detail


async def test_version_create_rejects_unsupported_calculation_type(client, admin_user, db_session) -> None:
    # Arrange
    db_session.add(FeeType(key="odd_fee", label_bn="x", label_en="x", calculation_type="weird"))
    await db_session.commit()

    # Act
    response = await client.post("/api/admin/fee-types/odd_fee/versions", json={"value": 1}, headers=_headers(admin_user))

    # Assert
    assert response.status_code == 422
    assert "Unsupported calculation type" in response.json()["detail"]


@pytest.mark.xfail(
    reason="BUG: list_fee_type_versions resets `current` instead of `current_unordered`, "
    "so older versions repeat the newest values",
    strict=True,
)
async def test_version_history_groups_each_start_date_with_its_own_values(client, admin_user, db_session) -> None:
    # Arrange
    db_session.add(FeeType(key="gate_fee", label_bn="x", label_en="x", calculation_type="fixed"))
    db_session.add_all(
        [
            FeeSetting(key="gate_fee", value=100, start_date=date(2020, 1, 1), end_date=date(2020, 12, 31), status=0),
            FeeSetting(key="gate_fee", value=200, start_date=date(2021, 1, 1)),
        ]
    )
    await db_session.commit()

    # Act
    response = await client.get("/api/admin/fee-types/gate_fee/versions", headers=_headers(admin_user))

    # Assert
    assert response.status_code == 200
    versions = response.json()
    assert [v["values"]["gate_fee"] for v in versions] == [200, 100]


async def test_version_history_empty_for_fee_type_without_rows(client, admin_user) -> None:
    # Arrange
    await _create(client, admin_user, "gate_fee", "fixed")

    # Act
    response = await client.get("/api/admin/fee-types/gate_fee/versions", headers=_headers(admin_user))

    # Assert
    assert response.status_code == 200
    assert response.json() == []


@pytest.mark.parametrize("calc", ["fixed", "tiered", "head_additional"])
async def test_calculate_without_active_version_conflicts(client, admin_user, calc) -> None:
    # Arrange
    await _create(client, admin_user, "new_fee", calc)
    payload = {"land_size": 2} if calc == "tiered" else {}

    # Act
    response = await client.post("/api/admin/fee-types/new_fee/calculate", json=payload, headers=_headers(admin_user))

    # Assert
    assert response.status_code == 409
    assert response.json()["detail"] == "No active version configured for 'new_fee'"


async def test_calculate_tiered_rejects_non_positive_land_size(client, admin_user) -> None:
    # Arrange
    await _create(client, admin_user, "tier_fee", "tiered")

    # Act
    response = await client.post(
        "/api/admin/fee-types/tier_fee/calculate", json={"land_size": 0}, headers=_headers(admin_user)
    )

    # Assert
    assert response.status_code == 422
    assert response.json()["detail"] == "land_size must be greater than zero"


async def test_calculate_tiered_within_threshold_charges_base_only(client, admin_user, db_session) -> None:
    # Arrange (conftest seeds monthly_subscription rates 100 / 20 / 1)
    db_session.add(FeeType(key="monthly_subscription", label_bn="x", label_en="x", calculation_type="tiered"))
    await db_session.commit()

    # Act
    response = await client.post(
        "/api/admin/fee-types/monthly_subscription/calculate", json={"land_size": 0.5}, headers=_headers(admin_user)
    )

    # Assert
    assert response.status_code == 200
    assert response.json()["total"] == 100
    assert response.json()["breakdown"]["extra_units"] == 0


async def test_calculate_head_additional_rejects_negative_heads(client, admin_user) -> None:
    # Arrange
    await _create(client, admin_user, "head_fee_x", "head_additional")

    # Act
    response = await client.post(
        "/api/admin/fee-types/head_fee_x/calculate", json={"additional_heads": -1}, headers=_headers(admin_user)
    )

    # Assert
    assert response.status_code in (422,)


@pytest.mark.parametrize(
    ("amount", "detail"),
    [
        (0, "amount must be greater than zero"),
        (5, "Amount is below the minimum (10.0)"),
        (500, "Amount is above the maximum (100.0)"),
    ],
)
async def test_calculate_variable_enforces_bounds(client, admin_user, db_session, amount, detail) -> None:
    # Arrange
    db_session.add(FeeType(key="gift_fee", label_bn="x", label_en="x", calculation_type="variable"))
    start = date.today() - timedelta(days=1)
    db_session.add_all(
        [
            FeeSetting(key="gift_fee_min", value=10, start_date=start),
            FeeSetting(key="gift_fee_max", value=100, start_date=start),
        ]
    )
    await db_session.commit()

    # Act
    response = await client.post(
        "/api/admin/fee-types/gift_fee/calculate", json={"amount": amount}, headers=_headers(admin_user)
    )

    # Assert
    assert response.status_code == 422
    assert response.json()["detail"] == detail


async def test_calculate_variable_without_bounds_echoes_amount(client, admin_user) -> None:
    # Arrange
    await _create(client, admin_user, "gift_fee", "variable")

    # Act
    response = await client.post(
        "/api/admin/fee-types/gift_fee/calculate", json={"amount": 42}, headers=_headers(admin_user)
    )

    # Assert
    assert response.status_code == 200
    assert response.json()["total"] == 42
    assert response.json()["breakdown"] == {"min": None, "max": None}
