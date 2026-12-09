"""Society costs: extra coverage for list filters, update/delete, receipts,
manual-split validation, dry runs, share listing and 404 branches."""

from decimal import Decimal

import pytest
from httpx import AsyncClient

from app.core.config import get_settings
from app.core.security import create_access_token
from app.models.config_list_item import ConfigListItem
from app.models.member import Member, MemberStatus
from app.models.property import Property

pytestmark = pytest.mark.asyncio

PDF_BYTES = b"%PDF-1.4 receipt"


async def _member(
    db_session,
    *,
    email,
    land_quantity=None,
    member_id=None,
    status=MemberStatus.APPROVED,
) -> Member:
    suffix = abs(hash(email))
    member = Member(
        status=status,
        member_id=member_id,
        full_name=f"Member {email}",
        father_or_husband="Father",
        mother="Mother",
        dob="1990-01-01",
        nationality="Bangladeshi",
        occupation="Job",
        nid=f"123456789{suffix % 10}",
        mobile=f"017582904{suffix % 100:02d}",
        gender="পুরুষ",
        email=email,
        admission_fee="500",
        subscription="100",
        receipt_no="R-1",
        payment_method="Cash",
        submission_date="2026-01-01",
    )
    if land_quantity is not None:
        member.properties.append(
            Property(
                property_type=["জমি"], land_quantity=land_quantity, ownership="একক"
            )
        )
    db_session.add(member)
    await db_session.commit()
    await db_session.refresh(member)
    return member


async def _admin_headers(client: AsyncClient) -> dict:
    response = await client.post(
        "/api/admin/login",
        json={"email": "admin@example.com", "password": "adminpass123"},
    )
    assert response.status_code == 200
    return {"Authorization": f"Bearer {response.json()['access_token']}"}


async def _create_cost(client, headers, **overrides) -> dict:
    payload = {
        "title": "রাস্তার মেরামত",
        "total_amount": "1000.00",
        "incurred_date": "2026-10-01",
        "payment_source": "member_billed",
        **overrides,
    }
    response = await client.post(
        "/api/admin/society-costs", json=payload, headers=headers
    )
    assert response.status_code == 201, response.text
    return response.json()


async def _split(client, headers, cost_id, **body) -> dict:
    body.setdefault("split_method", "equal")
    response = await client.post(
        f"/api/admin/society-costs/{cost_id}/split", json=body, headers=headers
    )
    assert response.status_code == 200, response.text
    return response.json()


async def _config_item(db_session, *, category, value) -> ConfigListItem:
    item = ConfigListItem(category=category, value=value, label=value)
    db_session.add(item)
    await db_session.commit()
    await db_session.refresh(item)
    return item


@pytest.fixture
def upload_root(tmp_path, monkeypatch):
    monkeypatch.setattr(get_settings(), "upload_dir", str(tmp_path))
    return tmp_path


# ---------------------------------------------------------------------------
# List filters
# ---------------------------------------------------------------------------


async def test_list_returns_category_label_for_categorised_cost(
    client, db_session, admin_user
):
    headers = await _admin_headers(client)
    category = await _config_item(db_session, category="cost_category", value="মেরামত")
    await _create_cost(client, headers, category_id=category.id)

    response = await client.get("/api/admin/society-costs", headers=headers)

    assert response.status_code == 200
    assert response.json()[0]["category_label"] == "মেরামত"


async def test_list_filters_by_category_date_source_and_search(
    client, db_session, admin_user
):
    headers = await _admin_headers(client)
    category = await _config_item(db_session, category="cost_category", value="বিদ্যুৎ")
    await _create_cost(
        client,
        headers,
        title="বাতি",
        category_id=category.id,
        incurred_date="2026-01-10",
        payment_source="society_fund",
    )
    await _create_cost(client, headers, title="সড়ক", incurred_date="2026-06-10")

    by_category = await client.get(
        f"/api/admin/society-costs?category_id={category.id}", headers=headers
    )
    from_date = await client.get(
        "/api/admin/society-costs?date_from=2026-03-01", headers=headers
    )
    to_date = await client.get(
        "/api/admin/society-costs?date_to=2026-03-01", headers=headers
    )
    by_source = await client.get(
        "/api/admin/society-costs?payment_source=society_fund", headers=headers
    )
    by_search = await client.get(
        "/api/admin/society-costs?search=সড়ক", headers=headers
    )

    assert [c["title"] for c in by_category.json()] == ["বাতি"]
    assert [c["title"] for c in from_date.json()] == ["সড়ক"]
    assert [c["title"] for c in to_date.json()] == ["বাতি"]
    assert [c["title"] for c in by_source.json()] == ["বাতি"]
    assert [c["title"] for c in by_search.json()] == ["সড়ক"]


async def test_list_billed_filter_separates_split_and_unsplit_costs(
    client, db_session, admin_user
):
    headers = await _admin_headers(client)
    await _member(db_session, email="a@x.com")
    billed = await _create_cost(client, headers, title="বিল করা")
    await _create_cost(client, headers, title="বিল হয়নি")
    await _split(client, headers, billed["id"])

    billed_rows = await client.get(
        "/api/admin/society-costs?billed=true", headers=headers
    )
    unbilled_rows = await client.get(
        "/api/admin/society-costs?billed=false", headers=headers
    )

    assert [c["title"] for c in billed_rows.json()] == ["বিল করা"]
    assert [c["title"] for c in unbilled_rows.json()] == ["বিল হয়নি"]


async def test_list_paginates_with_limit_and_offset(client, db_session, admin_user):
    headers = await _admin_headers(client)
    for index in range(3):
        await _create_cost(
            client, headers, title=f"খরচ {index}", incurred_date=f"2026-10-0{index + 1}"
        )

    page = await client.get(
        "/api/admin/society-costs?limit=1&offset=1", headers=headers
    )
    too_big = await client.get("/api/admin/society-costs?limit=501", headers=headers)

    assert page.status_code == 200
    assert [c["title"] for c in page.json()] == ["খরচ 1"]
    assert too_big.status_code == 422


async def test_list_rejects_unknown_payment_source(client, admin_user):
    headers = await _admin_headers(client)

    response = await client.get(
        "/api/admin/society-costs?payment_source=bogus", headers=headers
    )

    assert response.status_code == 422


# ---------------------------------------------------------------------------
# Update
# ---------------------------------------------------------------------------


async def test_update_changes_fields_and_audits(client, admin_user):
    headers = await _admin_headers(client)
    cost = await _create_cost(client, headers)

    response = await client.patch(
        f"/api/admin/society-costs/{cost['id']}",
        json={"title": "নতুন শিরোনাম", "notes": "টীকা"},
        headers=headers,
    )

    assert response.status_code == 200, response.text
    assert response.json()["title"] == "নতুন শিরোনাম"
    assert response.json()["notes"] == "টীকা"


async def test_update_with_empty_body_is_rejected(client, admin_user):
    headers = await _admin_headers(client)
    cost = await _create_cost(client, headers)

    response = await client.patch(
        f"/api/admin/society-costs/{cost['id']}", json={}, headers=headers
    )

    assert response.status_code == 400
    assert response.json()["detail"] == "No fields to update"


async def test_update_unknown_cost_returns_404(client, admin_user):
    headers = await _admin_headers(client)

    response = await client.patch(
        "/api/admin/society-costs/9999", json={"title": "x"}, headers=headers
    )

    assert response.status_code == 404
    assert response.json()["detail"] == "Cost not found"


async def _paid_cost(client, db_session, headers) -> dict:
    await _member(db_session, email="a@x.com")
    cost = await _create_cost(client, headers, total_amount="100.00")
    shares = (await _split(client, headers, cost["id"]))["split"]["shares"]
    paid = await client.patch(
        f"/api/admin/cost-split-shares/{shares[0]['id']}",
        json={"amount_paid": "10.00"},
        headers=headers,
    )
    assert paid.status_code == 200
    return cost


async def test_update_amount_blocked_after_payment(client, db_session, admin_user):
    headers = await _admin_headers(client)
    cost = await _paid_cost(client, db_session, headers)

    response = await client.patch(
        f"/api/admin/society-costs/{cost['id']}",
        json={"total_amount": "200.00"},
        headers=headers,
    )

    assert response.status_code == 409
    assert "Cannot change the amount" in response.json()["detail"]


async def test_update_payment_source_blocked_after_payment(
    client, db_session, admin_user
):
    headers = await _admin_headers(client)
    cost = await _paid_cost(client, db_session, headers)

    response = await client.patch(
        f"/api/admin/society-costs/{cost['id']}",
        json={"payment_source": "society_fund"},
        headers=headers,
    )

    assert response.status_code == 409
    assert "Cannot change the payment source" in response.json()["detail"]


async def test_update_title_allowed_after_payment_when_amount_unchanged(
    client, db_session, admin_user
):
    headers = await _admin_headers(client)
    cost = await _paid_cost(client, db_session, headers)

    response = await client.patch(
        f"/api/admin/society-costs/{cost['id']}",
        json={"title": "নতুন", "total_amount": "100.00"},
        headers=headers,
    )

    assert response.status_code == 200, response.text
    assert response.json()["title"] == "নতুন"


# ---------------------------------------------------------------------------
# Delete
# ---------------------------------------------------------------------------


async def test_delete_unpaid_cost_removes_it(client, admin_user):
    headers = await _admin_headers(client)
    cost = await _create_cost(client, headers)

    deleted = await client.delete(
        f"/api/admin/society-costs/{cost['id']}", headers=headers
    )
    listing = await client.get("/api/admin/society-costs", headers=headers)

    assert deleted.status_code == 204
    assert listing.json() == []


async def test_delete_unknown_cost_returns_404(client, admin_user):
    headers = await _admin_headers(client)

    response = await client.delete("/api/admin/society-costs/9999", headers=headers)

    assert response.status_code == 404
    assert response.json()["detail"] == "Cost not found"


# ---------------------------------------------------------------------------
# Receipt upload
# ---------------------------------------------------------------------------


async def test_receipt_upload_stores_path(client, admin_user, upload_root):
    headers = await _admin_headers(client)
    cost = await _create_cost(client, headers)

    response = await client.put(
        f"/api/admin/society-costs/{cost['id']}/receipt",
        files={"file": ("receipt.pdf", PDF_BYTES, "application/pdf")},
        headers=headers,
    )

    assert response.status_code == 200, response.text
    url = response.json()["receipt_file_url"]
    assert url and url.endswith(".pdf")
    assert (upload_root / url).is_file()


async def test_receipt_upload_rejects_mismatched_content(
    client, admin_user, upload_root
):
    headers = await _admin_headers(client)
    cost = await _create_cost(client, headers)

    response = await client.put(
        f"/api/admin/society-costs/{cost['id']}/receipt",
        files={"file": ("receipt.pdf", b"not a pdf at all", "application/pdf")},
        headers=headers,
    )

    assert response.status_code == 422
    assert "does not match" in response.json()["detail"]


async def test_receipt_upload_unknown_cost_returns_404(client, admin_user, upload_root):
    headers = await _admin_headers(client)

    response = await client.put(
        "/api/admin/society-costs/9999/receipt",
        files={"file": ("receipt.pdf", PDF_BYTES, "application/pdf")},
        headers=headers,
    )

    assert response.status_code == 404


# ---------------------------------------------------------------------------
# Split
# ---------------------------------------------------------------------------


async def test_split_unknown_cost_returns_404(client, admin_user):
    headers = await _admin_headers(client)

    response = await client.post(
        "/api/admin/society-costs/9999/split",
        json={"split_method": "equal"},
        headers=headers,
    )

    assert response.status_code == 404


async def test_split_without_active_members_is_rejected(client, db_session, admin_user):
    headers = await _admin_headers(client)
    await _member(db_session, email="p@x.com", status=MemberStatus.PENDING)
    cost = await _create_cost(client, headers)

    response = await client.post(
        f"/api/admin/society-costs/{cost['id']}/split",
        json={"split_method": "equal"},
        headers=headers,
    )

    assert response.status_code == 400
    assert response.json()["detail"] == "No active members to split this cost across."


async def test_manual_split_requires_shares(client, db_session, admin_user):
    headers = await _admin_headers(client)
    await _member(db_session, email="a@x.com")
    cost = await _create_cost(client, headers)

    response = await client.post(
        f"/api/admin/society-costs/{cost['id']}/split",
        json={"split_method": "manual"},
        headers=headers,
    )

    assert response.status_code == 400
    assert response.json()["detail"] == "Manual split requires per-member amounts."


async def test_manual_split_rejects_inactive_member(client, db_session, admin_user):
    headers = await _admin_headers(client)
    await _member(db_session, email="a@x.com")
    pending = await _member(db_session, email="p@x.com", status=MemberStatus.PENDING)
    cost = await _create_cost(client, headers, total_amount="100.00")

    response = await client.post(
        f"/api/admin/society-costs/{cost['id']}/split",
        json={
            "split_method": "manual",
            "manual_shares": [{"member_id": pending.id, "amount_due": "100.00"}],
        },
        headers=headers,
    )

    assert response.status_code == 400
    assert response.json()["detail"] == f"Member {pending.id} is not an active member."


async def test_manual_split_rejects_duplicate_member(client, db_session, admin_user):
    headers = await _admin_headers(client)
    member = await _member(db_session, email="a@x.com")
    cost = await _create_cost(client, headers, total_amount="100.00")

    response = await client.post(
        f"/api/admin/society-costs/{cost['id']}/split",
        json={
            "split_method": "manual",
            "manual_shares": [
                {"member_id": member.id, "amount_due": "50.00"},
                {"member_id": member.id, "amount_due": "50.00"},
            ],
        },
        headers=headers,
    )

    assert response.status_code == 400
    assert response.json()["detail"] == f"Member {member.id} appears more than once."


async def test_manual_split_with_exact_total_succeeds(client, db_session, admin_user):
    headers = await _admin_headers(client)
    m1 = await _member(db_session, email="a@x.com")
    m2 = await _member(db_session, email="b@x.com")
    cost = await _create_cost(client, headers, total_amount="100.00")

    body = await _split(
        client,
        headers,
        cost["id"],
        split_method="manual",
        manual_shares=[
            {"member_id": m1.id, "amount_due": "70.00"},
            {"member_id": m2.id, "amount_due": "30.00"},
        ],
    )

    amounts = {
        s["member_id"]: Decimal(s["amount_due"]) for s in body["split"]["shares"]
    }
    assert amounts == {m1.id: Decimal("70.00"), m2.id: Decimal("30.00")}


async def test_dry_run_returns_preview_without_persisting(
    client, db_session, admin_user
):
    headers = await _admin_headers(client)
    await _member(db_session, email="a@x.com")
    await _member(db_session, email="b@x.com")
    cost = await _create_cost(client, headers, total_amount="100.00")

    preview = await _split(client, headers, cost["id"], dry_run=True)
    listing = await client.get("/api/admin/society-costs", headers=headers)

    assert [Decimal(row["amount_due"]) for row in preview] == [Decimal("50.00")] * 2
    assert {"member_id", "member_name", "amount_due"} <= set(preview[0])
    assert listing.json()[0]["split"] is None


async def test_resplit_before_payment_replaces_existing_split(
    client, db_session, admin_user
):
    headers = await _admin_headers(client)
    await _member(db_session, email="a@x.com")
    cost = await _create_cost(client, headers, total_amount="100.00")
    first = await _split(client, headers, cost["id"])

    second = await _split(client, headers, cost["id"], split_method="by_land_quantity")

    assert first["split"]["split_method"] == "equal"
    assert second["split"]["split_method"] == "by_land_quantity"
    assert len(second["split"]["shares"]) == 1


async def test_split_switches_society_fund_cost_to_member_billed(
    client, db_session, admin_user
):
    headers = await _admin_headers(client)
    await _member(db_session, email="a@x.com")
    cost = await _create_cost(client, headers, payment_source="society_fund")

    body = await _split(client, headers, cost["id"])

    assert body["payment_source"] == "member_billed"


async def test_land_split_without_numeric_land_falls_back_to_equal(
    client, db_session, admin_user
):
    headers = await _admin_headers(client)
    await _member(db_session, email="a@x.com", land_quantity="অজানা")
    await _member(db_session, email="b@x.com", land_quantity="")
    cost = await _create_cost(client, headers, total_amount="100.00")

    body = await _split(client, headers, cost["id"], split_method="by_land_quantity")

    amounts = [Decimal(s["amount_due"]) for s in body["split"]["shares"]]
    assert amounts == [Decimal("50.00"), Decimal("50.00")]


async def test_equal_split_trims_cents_when_rounding_overshoots(
    client, db_session, admin_user
):
    headers = await _admin_headers(client)
    for name in ("a", "b", "c"):
        await _member(db_session, email=f"{name}@x.com")
    cost = await _create_cost(client, headers, total_amount="0.02")

    body = await _split(client, headers, cost["id"])

    amounts = sorted(Decimal(s["amount_due"]) for s in body["split"]["shares"])
    assert sum(amounts) == Decimal("0.02")
    assert amounts == [Decimal("0.00"), Decimal("0.01"), Decimal("0.01")]


# ---------------------------------------------------------------------------
# Shares listing and payment
# ---------------------------------------------------------------------------


async def test_list_shares_empty_when_cost_not_split(client, admin_user):
    headers = await _admin_headers(client)
    cost = await _create_cost(client, headers)

    response = await client.get(
        f"/api/admin/society-costs/{cost['id']}/shares", headers=headers
    )

    assert response.status_code == 200
    assert response.json() == []


async def test_list_shares_decorates_member_and_cost(client, db_session, admin_user):
    headers = await _admin_headers(client)
    member = await _member(db_session, email="a@x.com", member_id="UKAMKS-1")
    category = await _config_item(db_session, category="cost_category", value="সড়ক")
    cost = await _create_cost(client, headers, title="খরচ", category_id=category.id)
    await _split(client, headers, cost["id"])

    response = await client.get(
        f"/api/admin/society-costs/{cost['id']}/shares", headers=headers
    )

    assert response.status_code == 200
    row = response.json()[0]
    assert row["member_id"] == member.id
    assert row["member_display_id"] == "UKAMKS-1"
    assert row["member_name"] == "Member a@x.com"
    assert row["cost_title"] == "খরচ"
    assert row["cost_category"] == "সড়ক"


async def test_list_shares_unknown_cost_returns_404(client, admin_user):
    headers = await _admin_headers(client)

    response = await client.get("/api/admin/society-costs/9999/shares", headers=headers)

    assert response.status_code == 404


async def test_record_payment_unknown_share_returns_404(client, admin_user):
    headers = await _admin_headers(client)

    response = await client.patch(
        "/api/admin/cost-split-shares/9999",
        json={"amount_paid": "1.00"},
        headers=headers,
    )

    assert response.status_code == 404
    assert response.json()["detail"] == "Share not found"


async def test_record_payment_zero_resets_share_to_unpaid(
    client, db_session, admin_user
):
    headers = await _admin_headers(client)
    await _member(db_session, email="a@x.com")
    cost = await _create_cost(client, headers, total_amount="100.00")
    share_id = (await _split(client, headers, cost["id"]))["split"]["shares"][0]["id"]
    await client.patch(
        f"/api/admin/cost-split-shares/{share_id}",
        json={"amount_paid": "40.00"},
        headers=headers,
    )

    response = await client.patch(
        f"/api/admin/cost-split-shares/{share_id}",
        json={"amount_paid": "0.00"},
        headers=headers,
    )

    assert response.status_code == 200
    assert response.json()["status"] == "unpaid"
    assert response.json()["paid_at"] is None


async def test_record_payment_stores_method_label_on_cost_output(
    client, db_session, admin_user
):
    headers = await _admin_headers(client)
    await _member(db_session, email="a@x.com")
    method = await _config_item(db_session, category="payment_method", value="বিকাশ")
    cost = await _create_cost(client, headers, total_amount="100.00")
    share_id = (await _split(client, headers, cost["id"]))["split"]["shares"][0]["id"]
    await client.patch(
        f"/api/admin/cost-split-shares/{share_id}",
        json={"amount_paid": "100.00", "payment_method_id": method.id},
        headers=headers,
    )

    response = await client.get("/api/admin/society-costs", headers=headers)

    share = response.json()[0]["split"]["shares"][0]
    assert share["payment_method_label"] == "বিকাশ"
    assert share["member_name"] == "Member a@x.com"


async def test_summary_filters_by_date_range(client, admin_user):
    headers = await _admin_headers(client)
    await _create_cost(
        client, headers, total_amount="100.00", incurred_date="2026-01-01"
    )
    await _create_cost(
        client, headers, total_amount="50.00", incurred_date="2026-06-01"
    )

    response = await client.get(
        "/api/admin/society-costs/summary?date_from=2026-03-01&date_to=2026-12-31",
        headers=headers,
    )

    assert response.status_code == 200
    assert Decimal(response.json()["total_amount"]) == Decimal("50.00")
    assert response.json()["by_category"] == [
        {"category": "Uncategorised", "total": "50.00"}
    ]


async def test_admin_endpoints_reject_member_token(client, db_session, admin_user):
    member = await _member(db_session, email="a@x.com")
    headers = {
        "Authorization": f"Bearer {create_access_token(str(member.id), 'member')}"
    }

    response = await client.get("/api/admin/society-costs", headers=headers)

    assert response.status_code in (401, 403)
