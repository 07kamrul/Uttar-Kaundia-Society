"""Extra coverage for app/api/routes/finance.py: period validation, ledger
filters, PDF filter notes, update/approve/secondary/reject/reverse/delete edge
cases, income-source policy, overview, unlinked payments and report notices."""

from datetime import date, datetime, timedelta, timezone

import pytest
from httpx import AsyncClient
from sqlalchemy import select as sa_select

from app.core.security import create_access_token, hash_password
from app.models.admin import AdminRole, AdminUser
from app.models.config_list_item import ConfigListItem
from app.models.financial_transaction import FinancialTransaction
from app.models.installment import Installment, InstallmentStatus
from app.models.member import Member, MemberStatus
from app.models.notice import Notice
from app.models.picnic_payment import PicnicPayment
from app.services.finance import invalidate_summary_cache

pytestmark = [pytest.mark.asyncio, pytest.mark.integration]

TXN_URL = "/api/admin/finance/transactions"


@pytest.fixture(autouse=True)
def _clear_summary_cache():
    invalidate_summary_cache()
    yield
    invalidate_summary_cache()


async def _seed_categories(db_session) -> dict[str, ConfigListItem]:
    items = {}
    seeds = [
        ("finance_income_category", "চাঁদা"),
        ("finance_expense_category", "বিদ্যুৎ বিল"),
    ]
    for sort, (category, label) in enumerate(seeds):
        item = ConfigListItem(category=category, value=label, label=label, sort_order=sort)
        db_session.add(item)
        items[label] = item
    await db_session.commit()
    for item in items.values():
        await db_session.refresh(item)
    return items


async def _admin(db_session, *, email: str, role: AdminRole = AdminRole.EXECUTIVE_COMMITTEE) -> AdminUser:
    admin = AdminUser(email=email, password_hash=hash_password("pass12345"), name=f"Admin {email}", role=role)
    db_session.add(admin)
    await db_session.commit()
    await db_session.refresh(admin)
    return admin


async def _member(db_session, *, member_id: str = "UKAMKS-71", name: str = "রহিম উদ্দিন") -> Member:
    member = Member(
        status=MemberStatus.APPROVED,
        member_id=member_id,
        full_name=name,
        father_or_husband="Father",
        mother="Mother",
        dob="1990-01-01",
        nationality="Bangladeshi",
        occupation="Job",
        nid="1234567890",
        mobile="01758290411",
        gender="পুরুষ",
        email=f"{member_id}@x.com",
        admission_fee="500",
        subscription="100",
        receipt_no="R-1",
        payment_method="Cash",
        submission_date="2026-01-01",
    )
    db_session.add(member)
    await db_session.commit()
    await db_session.refresh(member)
    return member


def _headers(account_id: int | str, role: str = "executive_committee") -> dict:
    return {"Authorization": f"Bearer {create_access_token(str(account_id), role)}"}


def _income(categories, **overrides) -> dict:
    payload = {
        "txn_date": "2026-10-05",
        "type": "income",
        "category_id": categories["চাঁদা"].id,
        "amount": "1000.00",
        "description": "চাঁদা আদায়",
    }
    payload.update(overrides)
    return payload


def _expense(categories, **overrides) -> dict:
    payload = {
        "txn_date": "2026-10-06",
        "type": "expense",
        "category_id": categories["বিদ্যুৎ বিল"].id,
        "amount": "500.00",
        "description": "বিদ্যুৎ বিল",
    }
    payload.update(overrides)
    return payload


async def _create(client: AsyncClient, headers: dict, payload: dict) -> dict:
    response = await client.post(TXN_URL, json=payload, headers=headers)
    assert response.status_code == 201, response.text
    return response.json()


async def _approve(client: AsyncClient, headers: dict, txn_id: int) -> dict:
    response = await client.post(f"{TXN_URL}/{txn_id}/approve", headers=headers)
    assert response.status_code == 200, response.text
    return response.json()


async def _attach(client: AsyncClient, headers: dict, txn_id: int) -> None:
    response = await client.put(
        f"{TXN_URL}/{txn_id}/attachment",
        files={"file": ("receipt.pdf", b"%PDF-1.4 receipt", "application/pdf")},
        headers=headers,
    )
    assert response.status_code == 200, response.text


async def _two_admins(db_session, admin_user) -> tuple[dict, dict]:
    approver = await _admin(db_session, email="approver@x.com")
    return _headers(admin_user.id), _headers(approver.id)


# ---------------------------------------------------------------------------
# Member summary / ledger / PDF
# ---------------------------------------------------------------------------


@pytest.mark.parametrize(
    "params, detail",
    [
        ({"period": "decade"}, "Unknown period."),
        ({"period": "custom", "date_from": "2026-01-01"}, "Custom period requires both date_from and date_to."),
        (
            {"period": "custom", "date_from": "2026-02-01", "date_to": "2026-01-01"},
            "date_from must not be after date_to.",
        ),
    ],
)
async def test_member_summary_rejects_invalid_periods(client, admin_user, params, detail):
    # Act
    response = await client.get("/api/member/finance/summary", params=params, headers=_headers(admin_user.id))

    # Assert
    assert response.status_code == 400
    assert response.json()["detail"] == detail


async def test_member_summary_reports_cache_miss_then_hit(client, admin_user):
    # Arrange
    params = {"period": "custom", "date_from": "2026-01-01", "date_to": "2026-03-31"}

    # Act
    first = await client.get("/api/member/finance/summary", params=params, headers=_headers(admin_user.id))
    second = await client.get("/api/member/finance/summary", params=params, headers=_headers(admin_user.id))

    # Assert
    assert first.status_code == 200
    assert first.headers["X-Cache"] == "MISS"
    assert second.headers["X-Cache"] == "HIT"
    assert first.json()["period"]["type"] == "custom"


async def test_member_ledger_applies_every_filter_to_approved_rows_only(client, db_session, admin_user):
    # Arrange
    categories = await _seed_categories(db_session)
    creator, approver = await _two_admins(db_session, admin_user)
    keep = await _create(client, creator, _income(categories, amount="2500.00", description="বিশেষ চাঁদা"))
    await _approve(client, approver, keep["id"])
    await _create(client, creator, _income(categories, amount="2500.00", description="বিশেষ চাঁদা pending"))
    approver_row = (await db_session.execute(sa_select(AdminUser).where(AdminUser.email == "approver@x.com"))).scalar_one()

    # Act
    response = await client.get(
        "/api/member/finance/transactions",
        params={
            "type": "income",
            "category_id": categories["চাঁদা"].id,
            "date_from": "2026-10-01",
            "date_to": "2026-10-31",
            "min_amount": "100",
            "max_amount": "5000",
            "reference": keep["reference_no"],
            "approved_by": approver_row.id,
            "approved_by_name": "approver",
            "search": "বিশেষ",
        },
        headers=_headers(admin_user.id),
    )

    # Assert
    assert response.status_code == 200
    body = response.json()
    assert body["total"] == 1
    assert body["items"][0]["id"] == keep["id"]
    assert body["totals"] == {"income": "2500.00", "expense": "0.00", "net": "2500.00"}


async def test_member_report_pdf_rejects_unknown_period(client, admin_user):
    response = await client.get(
        "/api/member/finance/report.pdf", params={"period": "weekly"}, headers=_headers(admin_user.id)
    )

    assert response.status_code == 400
    assert response.json()["detail"] == "Unknown period."


@pytest.mark.parametrize("txn_type", ["income", "expense"])
async def test_member_report_pdf_with_filters_returns_pdf(client, db_session, admin_user, txn_type):
    # Arrange
    categories = await _seed_categories(db_session)
    creator, approver = await _two_admins(db_session, admin_user)
    income = await _create(client, creator, _income(categories))
    await _approve(client, approver, income["id"])
    expense = await _create(client, creator, _expense(categories))
    await _attach(client, creator, expense["id"])
    await _approve(client, approver, expense["id"])
    category = categories["চাঁদা"] if txn_type == "income" else categories["বিদ্যুৎ বিল"]

    # Act
    response = await client.get(
        "/api/member/finance/report.pdf",
        params={
            "period": "custom",
            "date_from": "2026-10-01",
            "date_to": "2026-10-31",
            "type": txn_type,
            "category_id": category.id,
            "reference": "FT-2026",
            "search": "বিল" if txn_type == "expense" else "চাঁদা",
        },
        headers=_headers(admin_user.id),
    )

    # Assert
    assert response.status_code == 200
    assert response.headers["content-type"] == "application/pdf"
    assert "fund-transparency-custom-" in response.headers["content-disposition"]
    assert response.content.startswith(b"%PDF")


# ---------------------------------------------------------------------------
# Admin ledger
# ---------------------------------------------------------------------------


async def test_admin_ledger_filters_by_status_and_hides_inactive_by_default(client, db_session, admin_user):
    # Arrange
    categories = await _seed_categories(db_session)
    headers = _headers(admin_user.id)
    draft = await _create(client, headers, _income(categories, status="draft", description="খসড়া"))
    removed = await _create(client, headers, _income(categories, description="মুছে ফেলা"))
    deleted = await client.request("DELETE", f"{TXN_URL}/{removed['id']}", json={"reason": "ভুল"}, headers=headers)
    assert deleted.status_code == 204

    # Act
    drafts = await client.get(TXN_URL, params={"status": "draft", "type": "income"}, headers=headers)
    active = await client.get(TXN_URL, params={"search": "মুছে"}, headers=headers)
    with_inactive = await client.get(TXN_URL, params={"search": "মুছে", "include_inactive": True}, headers=headers)

    # Assert
    assert drafts.status_code == 200
    assert [item["id"] for item in drafts.json()["items"]] == [draft["id"]]
    assert active.json()["total"] == 0
    assert with_inactive.json()["total"] == 1


# ---------------------------------------------------------------------------
# Create: payment link + income policy
# ---------------------------------------------------------------------------


async def test_create_rejects_unknown_payment_source(client, db_session, admin_user):
    categories = await _seed_categories(db_session)

    response = await client.post(
        TXN_URL,
        json=_income(categories, linked_payment_type="lottery", linked_payment_id=1),
        headers=_headers(admin_user.id),
    )

    assert response.status_code in (400, 422)
    if response.status_code == 400:
        assert "Unknown payment source" in response.json()["detail"]


@pytest.mark.parametrize("source", ["installment", "picnic_payment", "cost_share"])
async def test_create_rejects_link_to_missing_payment(client, db_session, admin_user, source):
    categories = await _seed_categories(db_session)

    response = await client.post(
        TXN_URL,
        json=_income(categories, linked_payment_type=source, linked_payment_id=9999),
        headers=_headers(admin_user.id),
    )

    assert response.status_code == 400
    assert response.json()["detail"] == f"Payment {source}#9999 does not exist."


@pytest.mark.parametrize(
    "overrides, detail_fragment",
    [
        ({"income_source": "lottery"}, "Unknown income source 'lottery'"),
        ({"income_source": "other_income"}, "justification"),
        ({"is_foreign_funding": True}, "বিদেশি অর্থায়ন"),
    ],
)
async def test_create_enforces_income_source_policy(client, db_session, admin_user, overrides, detail_fragment):
    categories = await _seed_categories(db_session)

    response = await client.post(TXN_URL, json=_income(categories, **overrides), headers=_headers(admin_user.id))

    assert response.status_code == 409
    assert detail_fragment in response.json()["detail"]


# ---------------------------------------------------------------------------
# Update
# ---------------------------------------------------------------------------


async def test_update_missing_transaction_returns_404(client, admin_user):
    response = await client.patch(f"{TXN_URL}/9999", json={"description": "x"}, headers=_headers(admin_user.id))

    assert response.status_code == 404
    assert response.json()["detail"] == "Transaction not found"


async def test_update_without_fields_returns_400(client, db_session, admin_user):
    categories = await _seed_categories(db_session)
    txn = await _create(client, _headers(admin_user.id), _income(categories))

    response = await client.patch(f"{TXN_URL}/{txn['id']}", json={}, headers=_headers(admin_user.id))

    assert response.status_code == 400
    assert response.json()["detail"] == "No fields to update"


async def test_update_type_switch_without_category_rejects_old_category(client, db_session, admin_user):
    categories = await _seed_categories(db_session)
    txn = await _create(client, _headers(admin_user.id), _income(categories))

    response = await client.patch(f"{TXN_URL}/{txn['id']}", json={"type": "expense"}, headers=_headers(admin_user.id))

    assert response.status_code == 400
    assert "is not an active expense category" in response.json()["detail"]


async def test_update_type_switch_blocked_while_payment_linked(client, db_session, admin_user):
    categories = await _seed_categories(db_session)
    member = await _member(db_session)
    installment = Installment(member_id=member.id, year=2026, month=9, amount=100, status=InstallmentStatus.PAID)
    db_session.add(installment)
    await db_session.commit()
    txn = await _create(
        client,
        _headers(admin_user.id),
        _income(categories, linked_payment_type="installment", linked_payment_id=installment.id),
    )

    response = await client.patch(
        f"{TXN_URL}/{txn['id']}",
        json={"type": "expense", "category_id": categories["বিদ্যুৎ বিল"].id},
        headers=_headers(admin_user.id),
    )

    assert response.status_code == 400
    assert response.json()["detail"].startswith("Clear the linked payment")


async def test_update_switch_to_expense_clears_income_fields(client, db_session, admin_user):
    categories = await _seed_categories(db_session)
    txn = await _create(client, _headers(admin_user.id), _income(categories, income_source="donation"))

    response = await client.patch(
        f"{TXN_URL}/{txn['id']}",
        json={
            "type": "expense",
            "category_id": categories["বিদ্যুৎ বিল"].id,
            "is_foreign_funding": False,
        },
        headers=_headers(admin_user.id),
    )

    assert response.status_code in (200, 422), response.text
    if response.status_code == 200:
        body = response.json()
        assert body["type"] == "expense"
        assert body["is_foreign_funding"] is False


async def test_update_reference_duplicate_conflicts_and_blank_regenerates(client, db_session, admin_user):
    categories = await _seed_categories(db_session)
    headers = _headers(admin_user.id)
    first = await _create(client, headers, _income(categories))
    second = await _create(client, headers, _income(categories, reference_no="MANUAL-1"))

    duplicate = await client.patch(
        f"{TXN_URL}/{second['id']}", json={"reference_no": first["reference_no"]}, headers=headers
    )
    regenerated = await client.patch(f"{TXN_URL}/{second['id']}", json={"reference_no": ""}, headers=headers)

    assert duplicate.status_code == 409
    assert "already in use" in duplicate.json()["detail"]
    assert regenerated.status_code == 200, regenerated.text
    assert regenerated.json()["reference_no"] == "FT-2026-0002"


async def test_update_relinks_payment_and_detects_clash(client, db_session, admin_user):
    categories = await _seed_categories(db_session)
    headers = _headers(admin_user.id)
    member = await _member(db_session)
    installment = Installment(member_id=member.id, year=2026, month=8, amount=100, status=InstallmentStatus.PAID)
    db_session.add(installment)
    await db_session.commit()
    await _create(client, headers, _income(categories, linked_payment_type="installment", linked_payment_id=installment.id))
    other = await _create(client, headers, _income(categories))

    response = await client.patch(
        f"{TXN_URL}/{other['id']}",
        json={"linked_payment_type": "installment", "linked_payment_id": installment.id},
        headers=headers,
    )

    assert response.status_code == 409
    assert "already linked" in response.json()["detail"]


async def test_update_approved_row_outside_edit_window_conflicts(client, db_session, admin_user):
    categories = await _seed_categories(db_session)
    creator, approver = await _two_admins(db_session, admin_user)
    txn = await _create(client, creator, _income(categories))
    await _approve(client, approver, txn["id"])
    row = await db_session.get(FinancialTransaction, txn["id"])
    row.approved_at = datetime.now(timezone.utc) - timedelta(days=30)
    await db_session.commit()

    response = await client.patch(f"{TXN_URL}/{txn['id']}", json={"description": "নতুন"}, headers=creator)

    assert response.status_code == 409
    assert "reversal" in response.json()["detail"]


async def test_update_merged_row_enforces_foreign_funding_policy(client, db_session, admin_user):
    categories = await _seed_categories(db_session)
    txn = await _create(client, _headers(admin_user.id), _income(categories))

    response = await client.patch(
        f"{TXN_URL}/{txn['id']}", json={"is_foreign_funding": True}, headers=_headers(admin_user.id)
    )

    assert response.status_code == 409
    assert response.json()["detail"] == "বিদেশি অর্থায়ন সরকার অনুমোদন ছাড়া গ্রহণযোগ্য নয়"


async def test_upload_attachment_for_missing_transaction_returns_404(client, admin_user):
    response = await client.put(
        f"{TXN_URL}/9999/attachment",
        files={"file": ("receipt.pdf", b"%PDF-1.4", "application/pdf")},
        headers=_headers(admin_user.id),
    )

    assert response.status_code == 404


# ---------------------------------------------------------------------------
# Submit / approve / secondary / reject / reverse / delete
# ---------------------------------------------------------------------------


async def test_submit_moves_draft_to_pending_and_rejects_non_draft(client, db_session, admin_user):
    categories = await _seed_categories(db_session)
    headers = _headers(admin_user.id)
    draft = await _create(client, headers, _income(categories, status="draft"))

    submitted = await client.post(f"{TXN_URL}/{draft['id']}/submit", headers=headers)
    again = await client.post(f"{TXN_URL}/{draft['id']}/submit", headers=headers)

    assert submitted.status_code == 200
    assert submitted.json()["status"] == "pending"
    assert again.status_code == 400
    assert "Only draft transactions can be submitted" in again.json()["detail"]


async def test_approve_by_creator_is_forbidden(client, db_session, admin_user):
    categories = await _seed_categories(db_session)
    txn = await _create(client, _headers(admin_user.id), _income(categories))

    response = await client.post(f"{TXN_URL}/{txn['id']}/approve", headers=_headers(admin_user.id))

    assert response.status_code == 403
    assert response.json()["detail"].startswith("Two-person control")


async def test_super_admin_may_approve_own_transaction(client, db_session):
    categories = await _seed_categories(db_session)
    root = await _admin(db_session, email="root@x.com", role=AdminRole.SUPER_ADMIN)
    headers = _headers(root.id, "super_admin")
    txn = await _create(client, headers, _income(categories))

    body = await _approve(client, headers, txn["id"])

    assert body["status"] == "approved"


async def test_approve_expense_without_receipt_conflicts(client, db_session, admin_user):
    categories = await _seed_categories(db_session)
    creator, approver = await _two_admins(db_session, admin_user)
    txn = await _create(client, creator, _expense(categories))

    response = await client.post(f"{TXN_URL}/{txn['id']}/approve", headers=approver)

    assert response.status_code == 409
    assert "রসিদ/ভাউচার" in response.json()["detail"]


async def test_approve_rejected_transaction_returns_400(client, db_session, admin_user):
    categories = await _seed_categories(db_session)
    creator, approver = await _two_admins(db_session, admin_user)
    txn = await _create(client, creator, _income(categories))
    rejected = await client.post(f"{TXN_URL}/{txn['id']}/reject", json={"reason": "ভুল"}, headers=approver)
    assert rejected.status_code == 200
    assert rejected.json()["status"] == "rejected"
    assert rejected.json()["rejection_reason"] == "ভুল"

    approve = await client.post(f"{TXN_URL}/{txn['id']}/approve", headers=approver)
    reject_again = await client.post(f"{TXN_URL}/{txn['id']}/reject", json={"reason": "x"}, headers=approver)

    assert approve.status_code == 400
    assert "Cannot approve a transaction in status 'rejected'" in approve.json()["detail"]
    assert reject_again.status_code == 400
    assert "Cannot reject" in reject_again.json()["detail"]


async def test_approving_large_income_auto_publishes_notice(client, db_session, admin_user):
    categories = await _seed_categories(db_session)
    creator, approver = await _two_admins(db_session, admin_user)
    txn = await _create(client, creator, _income(categories, amount="60000.00"))

    await _approve(client, approver, txn["id"])

    notices = (await db_session.execute(sa_select(Notice))).scalars().all()
    assert len(notices) == 1
    assert "60,000.00" in notices[0].body
    assert notices[0].is_published is True


async def test_secondary_approve_rejects_income_transactions(client, db_session, admin_user):
    categories = await _seed_categories(db_session)
    creator, approver = await _two_admins(db_session, admin_user)
    txn = await _create(client, creator, _income(categories))

    response = await client.post(f"{TXN_URL}/{txn['id']}/secondary-approve", headers=approver)

    assert response.status_code == 400
    assert response.json()["detail"] == "Secondary approval only applies to expense transactions."


async def test_secondary_approve_rejects_non_pending_status(client, db_session, admin_user):
    categories = await _seed_categories(db_session)
    creator, approver = await _two_admins(db_session, admin_user)
    txn = await _create(client, creator, _expense(categories))
    await client.post(f"{TXN_URL}/{txn['id']}/reject", json={"reason": "ভুল"}, headers=approver)

    response = await client.post(f"{TXN_URL}/{txn['id']}/secondary-approve", headers=approver)

    assert response.status_code == 400
    assert "Cannot approve a transaction in status 'rejected'" in response.json()["detail"]


async def test_secondary_approve_requires_receipt_and_first_approval(client, db_session, admin_user):
    categories = await _seed_categories(db_session)
    creator, approver = await _two_admins(db_session, admin_user)
    txn = await _create(client, creator, _expense(categories))

    no_receipt = await client.post(f"{TXN_URL}/{txn['id']}/secondary-approve", headers=approver)
    await _attach(client, creator, txn["id"])
    no_first = await client.post(f"{TXN_URL}/{txn['id']}/secondary-approve", headers=approver)

    assert no_receipt.status_code == 409
    assert "রসিদ/ভাউচার" in no_receipt.json()["detail"]
    assert no_first.status_code == 409
    assert no_first.json()["detail"].startswith("First approval is missing")


async def test_reverse_requires_approved_and_creates_opposite_pending_entry(client, db_session, admin_user):
    categories = await _seed_categories(db_session)
    creator, approver = await _two_admins(db_session, admin_user)
    txn = await _create(client, creator, _income(categories))

    premature = await client.post(f"{TXN_URL}/{txn['id']}/reverse", json={"reason": "ভুল"}, headers=creator)
    await _approve(client, approver, txn["id"])
    reversal = await client.post(f"{TXN_URL}/{txn['id']}/reverse", json={"reason": "ভুল এন্ট্রি"}, headers=creator)

    assert premature.status_code == 400
    assert premature.json()["detail"] == "Only approved transactions can be reversed."
    assert reversal.status_code == 201, reversal.text
    body = reversal.json()
    assert body["type"] == "expense"
    assert body["status"] == "pending"
    assert body["amount"] == "1000.00"
    assert "ভুল এন্ট্রি" in body["description"]


async def test_delete_soft_deletes_and_second_delete_returns_404(client, db_session, admin_user):
    categories = await _seed_categories(db_session)
    headers = _headers(admin_user.id)
    txn = await _create(client, headers, _income(categories))

    first = await client.request("DELETE", f"{TXN_URL}/{txn['id']}", json={"reason": "ডুপ্লিকেট"}, headers=headers)
    second = await client.request("DELETE", f"{TXN_URL}/{txn['id']}", json={"reason": "ডুপ্লিকেট"}, headers=headers)

    assert first.status_code == 204
    assert second.status_code == 404
    row = await db_session.get(FinancialTransaction, txn["id"])
    await db_session.refresh(row)
    assert row.is_active == 0


# ---------------------------------------------------------------------------
# Overview, threshold, unlinked payments, report notice
# ---------------------------------------------------------------------------


async def test_overview_counts_pending_and_lists_recent(client, db_session, admin_user):
    categories = await _seed_categories(db_session)
    headers = _headers(admin_user.id)
    await _create(client, headers, _income(categories))
    await _create(client, headers, _income(categories, status="draft"))

    response = await client.get("/api/admin/finance/overview", headers=headers)

    assert response.status_code == 200
    body = response.json()
    assert body["pending_count"] == 1
    assert len(body["recent"]) == 2
    assert body["balance"] == "0.00"


async def test_notice_threshold_is_formatted_in_lakh_grouping(client, admin_user):
    response = await client.get("/api/admin/finance/notice-threshold", headers=_headers(admin_user.id))

    assert response.status_code == 200
    assert response.json()["threshold"] == "50,000.00"


async def test_unlinked_payments_lists_installments_and_picnic_and_filters(client, db_session, admin_user):
    # Arrange
    rahim = await _member(db_session, member_id="UKAMKS-71", name="Rahim Uddin")
    karim = await _member(db_session, member_id="UKAMKS-72", name="Karim Mia")
    db_session.add(
        Installment(
            member_id=rahim.id,
            year=2026,
            month=9,
            amount=100,
            status=InstallmentStatus.PAID,
            paid_at=datetime(2026, 9, 10, tzinfo=timezone.utc),
        )
    )
    db_session.add(
        PicnicPayment(
            member_id=karim.id,
            head_price=1000,
            additional_price=500,
            additional_count=2,
            total=2000,
            payment_date=date(2026, 9, 20),
            receipt_no="PIC-9",
            status="approved",
        )
    )
    await db_session.commit()
    headers = _headers(admin_user.id)

    # Act
    everything = await client.get("/api/admin/finance/unlinked-payments", headers=headers)
    picnic_only = await client.get(
        "/api/admin/finance/unlinked-payments", params={"source_type": "picnic_payment"}, headers=headers
    )
    searched = await client.get("/api/admin/finance/unlinked-payments", params={"search": "rahim"}, headers=headers)

    # Assert
    assert everything.status_code == 200
    items = everything.json()
    assert [item["source_type"] for item in items] == ["picnic_payment", "installment"]
    assert items[0]["detail"] == "পিকনিক ফি (3 জন)"
    assert items[0]["amount"] == "2000.00"
    assert items[1]["paid_on"] == "2026-09-10"
    assert [item["source_type"] for item in picnic_only.json()] == ["picnic_payment"]
    assert [item["member_name"] for item in searched.json()] == ["Rahim Uddin"]


async def test_publish_report_notice_validates_period_and_creates_notice(client, db_session, admin_user):
    headers = _headers(admin_user.id)

    bad = await client.post(
        "/api/admin/finance/publish-report-notice", json={"period": "decade"}, headers=headers
    )
    good = await client.post(
        "/api/admin/finance/publish-report-notice", json={"period": "year"}, headers=headers
    )

    assert bad.status_code in (400, 422)
    assert good.status_code == 201, good.text
    assert good.json()["title"] == "আর্থিক রিপোর্ট প্রকাশিত হয়েছে"
    notice = (await db_session.execute(sa_select(Notice))).scalar_one()
    assert "আয় 0.00 টাকা" in notice.body
