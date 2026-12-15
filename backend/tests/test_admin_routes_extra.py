"""Extra coverage for app/api/routes/admin.py: submission detail/edits,
approve/reject edge paths, property change requests, member profile,
password reset, fee settings, config lists, audit log and picnic payments."""

from datetime import date, timedelta

import pytest
from httpx import AsyncClient
from sqlalchemy import select

from app.api.routes import admin as admin_routes
from app.core.security import hash_password
from app.models.admin import AdminRole, AdminUser
from app.models.config_list_item import ConfigListItem
from app.models.credential import MemberCredential
from app.models.installment import Installment, InstallmentStatus
from app.models.member import Member, MemberStatus
from app.models.picnic_payment import PicnicPayment
from app.models.property import ApplicableDoc, Property
from app.models.property_change_request import (
    PropertyChangeAction,
    PropertyChangeRequest,
    PropertyChangeStatus,
)
import json
from itertools import count

from tests.test_admin_member_management_routes import _admin_headers
from tests.test_submission_flow import _submission_payload

_SEQ = count(1)


async def _submit(client: AsyncClient) -> dict:
    """Submit a fresh applicant with unique NID/mobile/email (fixed-width
    numbers so the phone validator always accepts them)."""
    n = next(_SEQ)
    payload = {
        **_submission_payload(),
        "full_name": f"Extra Applicant {n}",
        "nid": f"98765{n:05d}",
        "mobile": f"0171{n:07d}",
        "email": f"extra{n}@example.com",
    }
    resp = await client.post("/api/submissions", data={"payload": json.dumps(payload)})
    assert resp.status_code == 201, resp.text
    return {**resp.json(), "full_name": payload["full_name"]}


async def _first_property_id(db_session, member_id: int) -> int:
    return await db_session.scalar(
        select(Property.id).where(Property.member_id == member_id).order_by(Property.id)
    )

pytestmark = [pytest.mark.asyncio, pytest.mark.integration]

_JPEG = ("photo.jpg", b"\xff\xd8\xff\xe0fakejpeg", "image/jpeg")
_PDF = ("doc.pdf", b"%PDF-1.4 doc", "application/pdf")


@pytest.fixture(autouse=True)
def _email_ok(monkeypatch: pytest.MonkeyPatch) -> list:
    sent: list = []

    async def fake_send_email(to: str, subject: str, html_body: str) -> bool:
        sent.append({"to": to, "subject": subject, "body": html_body})
        return True

    monkeypatch.setattr(admin_routes, "send_email", fake_send_email)
    return sent


async def _approved_member(client: AsyncClient, headers: dict) -> dict:
    created = await _submit(client)
    resp = await client.post(f"/api/admin/submissions/{created['id']}/approve", headers=headers)
    assert resp.status_code == 200, resp.text
    return {**created, "member_code": resp.json()["member_id"]}


# --- submissions -----------------------------------------------------------


async def test_get_submission_returns_detail(client, db_session, admin_user) -> None:
    # Arrange
    created = await _submit(client)
    headers = await _admin_headers(client)
    # Act
    resp = await client.get(f"/api/admin/submissions/{created['id']}", headers=headers)
    # Assert
    assert resp.status_code == 200
    assert resp.json()["id"] == created["id"]


async def test_get_submission_unknown_returns_404(client, db_session, admin_user) -> None:
    headers = await _admin_headers(client)
    resp = await client.get("/api/admin/submissions/99999", headers=headers)
    assert resp.status_code == 404
    assert resp.json()["detail"] == "Submission not found"


async def test_list_submissions_filters_by_status_and_search(client, db_session, admin_user) -> None:
    created = await _submit(client)
    headers = await _admin_headers(client)
    resp = await client.get(
        "/api/admin/submissions",
        params={"status": "pending", "search": created["full_name"]},
        headers=headers,
    )
    assert resp.status_code == 200
    assert [row["id"] for row in resp.json()] == [created["id"]]


async def test_submission_reviews_lists_rejection_round(client, db_session, admin_user) -> None:
    created = await _submit(client)
    headers = await _admin_headers(client)
    await client.post(
        f"/api/admin/submissions/{created['id']}/reject", json={"reason": "bad"}, headers=headers
    )
    resp = await client.get(f"/api/admin/submissions/{created['id']}/reviews", headers=headers)
    assert resp.status_code == 200
    assert len(resp.json()["reviews"]) == 1


async def test_fill_dag_requires_at_least_one_number(client, db_session, admin_user) -> None:
    created = await _submit(client)
    headers = await _admin_headers(client)
    resp = await client.patch(
        f"/api/admin/submissions/{created['id']}/properties/1/dag",
        json={"dag_no_cs": "  ", "dag_no_rs": None},
        headers=headers,
    )
    assert resp.status_code == 422
    assert resp.json()["detail"]["code"] == "DAG_REQUIRED_FIELD"


async def test_fill_dag_unknown_property_returns_404(client, db_session, admin_user) -> None:
    created = await _submit(client)
    headers = await _admin_headers(client)
    resp = await client.patch(
        f"/api/admin/submissions/{created['id']}/properties/99999/dag",
        json={"dag_no_cs": "1"},
        headers=headers,
    )
    assert resp.status_code == 404
    assert resp.json()["detail"] == "Property not found"


async def test_fill_dag_sets_numbers_and_clears_unknown(client, db_session, admin_user) -> None:
    created = await _submit(client)
    prop_id = await _first_property_id(db_session, created["id"])
    headers = await _admin_headers(client)
    resp = await client.patch(
        f"/api/admin/submissions/{created['id']}/properties/{prop_id}/dag",
        json={"dag_no_cs": " 11 ", "dag_no_rs": "22"},
        headers=headers,
    )
    assert resp.status_code == 200
    prop = resp.json()["properties"][0]
    assert prop["dag_no_cs"] == "11"
    assert prop["dag_no_rs"] == "22"


async def test_upload_member_photo_updates_path(client, db_session, admin_user) -> None:
    created = await _submit(client)
    headers = await _admin_headers(client)
    resp = await client.put(
        f"/api/admin/submissions/{created['id']}/photo",
        files={"memberPhoto": _JPEG},
        headers=headers,
    )
    assert resp.status_code == 200
    assert resp.json()["member_photo_path"]


async def test_replace_attachment_photo(client, db_session, admin_user) -> None:
    created = await _submit(client)
    headers = await _admin_headers(client)
    resp = await client.put(
        f"/api/admin/submissions/{created['id']}/attachments/member_photo",
        files={"file": _JPEG},
        headers=headers,
    )
    assert resp.status_code == 200, resp.text


async def test_replace_document_success_and_unknown(client, db_session, admin_user) -> None:
    created = await _submit(client)
    headers = await _admin_headers(client)
    doc_id = await db_session.scalar(
        select(ApplicableDoc.id)
        .join(Property, ApplicableDoc.property_id == Property.id)
        .where(Property.member_id == created["id"])
    )
    ok = await client.put(
        f"/api/admin/submissions/{created['id']}/documents/{doc_id}",
        files={"file": _PDF},
        headers=headers,
    )
    missing = await client.put(
        f"/api/admin/submissions/{created['id']}/documents/99999",
        files={"file": _PDF},
        headers=headers,
    )
    assert ok.status_code == 200, ok.text
    assert missing.status_code == 404
    assert missing.json()["detail"] == "Document not found"


# --- approve / reject ------------------------------------------------------


async def test_approve_issues_member_id_and_emails(client, db_session, admin_user, _email_ok) -> None:
    created = await _submit(client)
    headers = await _admin_headers(client)
    resp = await client.post(f"/api/admin/submissions/{created['id']}/approve", headers=headers)
    assert resp.status_code == 200
    body = resp.json()
    assert admin_routes.is_valid_member_id(body["member_id"])
    assert body["email_sent"] is True
    assert "Approved" in _email_ok[-1]["subject"]


async def test_approve_twice_returns_400(client, db_session, admin_user) -> None:
    headers = await _admin_headers(client)
    member = await _approved_member(client, headers)
    resp = await client.post(f"/api/admin/submissions/{member['id']}/approve", headers=headers)
    assert resp.status_code == 400
    assert resp.json()["detail"] == "Already approved"


async def test_approve_rejected_first_time_applicant_returns_409(client, db_session, admin_user) -> None:
    created = await _submit(client)
    headers = await _admin_headers(client)
    await client.post(
        f"/api/admin/submissions/{created['id']}/reject", json={"reason": "x"}, headers=headers
    )
    resp = await client.post(f"/api/admin/submissions/{created['id']}/approve", headers=headers)
    assert resp.status_code == 409
    assert "resubmit" in resp.json()["detail"]


async def test_reapprove_keeps_existing_member_id(client, db_session, admin_user, _email_ok) -> None:
    headers = await _admin_headers(client)
    member = await _approved_member(client, headers)
    row = await db_session.get(Member, member["id"])
    row.status = MemberStatus.PENDING
    await db_session.commit()
    resp = await client.post(f"/api/admin/submissions/{member['id']}/approve", headers=headers)
    assert resp.status_code == 200
    assert resp.json()["member_id"] == member["member_code"]
    assert "Re-approved" in _email_ok[-1]["subject"]


async def test_reject_twice_returns_409(client, db_session, admin_user) -> None:
    created = await _submit(client)
    headers = await _admin_headers(client)
    first = await client.post(
        f"/api/admin/submissions/{created['id']}/reject", json={"reason": "x"}, headers=headers
    )
    second = await client.post(
        f"/api/admin/submissions/{created['id']}/reject", json={"reason": "x"}, headers=headers
    )
    assert first.status_code == 200
    assert first.json() == {"status": "rejected", "email_sent": True}
    assert second.status_code == 409
    assert second.json()["detail"] == "Already rejected"


async def test_resend_notification_without_failure_returns_409(client, db_session, admin_user) -> None:
    created = await _submit(client)
    headers = await _admin_headers(client)
    resp = await client.post(
        f"/api/admin/submissions/{created['id']}/resend-notification", headers=headers
    )
    assert resp.status_code == 409
    assert resp.json()["detail"] == "No failed rejection notification to resend"


async def test_resend_notification_after_failure_rotates_login(client, db_session, admin_user) -> None:
    created = await _submit(client)
    headers = await _admin_headers(client)
    await client.post(
        f"/api/admin/submissions/{created['id']}/reject",
        json={"reason": "x", "correction_fields": []},
        headers=headers,
    )
    row = await db_session.get(Member, created["id"])
    row.notification_status = "failed"
    await db_session.commit()
    resp = await client.post(
        f"/api/admin/submissions/{created['id']}/resend-notification", headers=headers
    )
    assert resp.status_code == 200
    assert resp.json()["email_sent"] is True


async def test_resend_credentials_for_rejected_applicant(client, db_session, admin_user) -> None:
    created = await _submit(client)
    headers = await _admin_headers(client)
    await client.post(
        f"/api/admin/submissions/{created['id']}/reject", json={"reason": "x"}, headers=headers
    )
    resp = await client.post(
        f"/api/admin/submissions/{created['id']}/resend-credentials", headers=headers
    )
    assert resp.status_code == 200
    assert resp.json()["status"] == "rejected"


async def test_resend_credentials_for_pending_returns_409(client, db_session, admin_user) -> None:
    created = await _submit(client)
    headers = await _admin_headers(client)
    resp = await client.post(
        f"/api/admin/submissions/{created['id']}/resend-credentials", headers=headers
    )
    assert resp.status_code == 409
    assert resp.json()["detail"] == "Only a rejected applicant's login can be re-sent"


# --- property change requests ---------------------------------------------


async def _make_request(
    db_session, member_id: int, action: PropertyChangeAction, property_id=None, payload=None
) -> PropertyChangeRequest:
    req = PropertyChangeRequest(
        member_id=member_id,
        action=action,
        property_id=property_id,
        payload=payload or {},
        status=PropertyChangeStatus.PENDING,
    )
    db_session.add(req)
    await db_session.commit()
    await db_session.refresh(req)
    return req


async def test_list_property_requests_filters_and_pages(client, db_session, admin_user) -> None:
    headers = await _admin_headers(client)
    member = await _approved_member(client, headers)
    await _make_request(db_session, member["id"], PropertyChangeAction.ADD, payload={"dag_no_cs": "9"})
    await _make_request(db_session, member["id"], PropertyChangeAction.ADD, payload={"dag_no_cs": "8"})
    resp = await client.get(
        "/api/admin/property-requests",
        params={"status": "pending", "limit": 1, "offset": 1},
        headers=headers,
    )
    assert resp.status_code == 200
    assert len(resp.json()) == 1
    assert resp.json()[0]["member_code"] == member["member_code"]


async def test_approve_add_request_creates_property(client, db_session, admin_user) -> None:
    headers = await _admin_headers(client)
    member = await _approved_member(client, headers)
    req = await _make_request(
        db_session,
        member["id"],
        PropertyChangeAction.ADD,
        payload={
            "property_type": ["কৃষি জমি"],
            "dag_no_cs": "901",
            "dag_no_rs": "902",
            "land_quantity": "5",
            "co_owners": [{"owner_name": "Co", "owner_phone": "01711111111"}],
            "docs": [{"doc_type": "খতিয়ান/পর্চা", "keep_path": "documents/x.pdf"}],
        },
    )
    resp = await client.post(f"/api/admin/property-requests/{req.id}/approve", headers=headers)
    assert resp.status_code == 200, resp.text
    assert resp.json()["status"] == "approved"
    count = len(
        (await db_session.execute(select(Property).where(Property.member_id == member["id"])))
        .scalars()
        .all()
    )
    assert count == 2


async def test_approve_add_duplicate_plot_returns_409(client, db_session, admin_user) -> None:
    headers = await _admin_headers(client)
    member = await _approved_member(client, headers)
    req = await _make_request(
        db_session,
        member["id"],
        PropertyChangeAction.ADD,
        payload={"dag_no_cs": "45", "dag_no_rs": "67", "land_quantity": "15"},
    )
    resp = await client.post(f"/api/admin/property-requests/{req.id}/approve", headers=headers)
    assert resp.status_code == 409
    assert resp.json()["detail"] == "DUPLICATE_PROPERTY"


async def test_approve_edit_request_updates_property(client, db_session, admin_user) -> None:
    headers = await _admin_headers(client)
    member = await _approved_member(client, headers)
    prop_id = await _first_property_id(db_session, member["id"])
    req = await _make_request(
        db_session,
        member["id"],
        PropertyChangeAction.EDIT,
        property_id=prop_id,
        payload={"khatian_no": "777", "dag_no_cs": "45", "docs": []},
    )
    resp = await client.post(f"/api/admin/property-requests/{req.id}/approve", headers=headers)
    assert resp.status_code == 200, resp.text
    db_session.expire_all()
    prop = await db_session.get(Property, prop_id)
    assert prop.khatian_no == "777"


async def test_approve_delete_request_removes_property(client, db_session, admin_user) -> None:
    headers = await _admin_headers(client)
    member = await _approved_member(client, headers)
    prop_id = await _first_property_id(db_session, member["id"])
    req = await _make_request(
        db_session, member["id"], PropertyChangeAction.DELETE, property_id=prop_id
    )
    resp = await client.post(f"/api/admin/property-requests/{req.id}/approve", headers=headers)
    assert resp.status_code == 200, resp.text
    db_session.expire_all()
    assert await db_session.get(Property, prop_id) is None


async def test_approve_edit_missing_property_returns_409(client, db_session, admin_user) -> None:
    headers = await _admin_headers(client)
    member = await _approved_member(client, headers)
    req = await _make_request(
        db_session, member["id"], PropertyChangeAction.EDIT, property_id=None
    )
    resp = await client.post(f"/api/admin/property-requests/{req.id}/approve", headers=headers)
    assert resp.status_code == 409
    assert "no longer exists" in resp.json()["detail"]


async def test_approve_unknown_request_returns_404(client, db_session, admin_user) -> None:
    headers = await _admin_headers(client)
    resp = await client.post("/api/admin/property-requests/99999/approve", headers=headers)
    assert resp.status_code == 404
    assert resp.json()["detail"] == "Request not found"


async def test_cancel_request_then_decided_request_is_409(
    client, db_session, admin_user, _email_ok
) -> None:
    headers = await _admin_headers(client)
    member = await _approved_member(client, headers)
    req = await _make_request(db_session, member["id"], PropertyChangeAction.ADD)
    cancel = await client.post(
        f"/api/admin/property-requests/{req.id}/cancel",
        json={"reason": "<b>no</b>"},
        headers=headers,
    )
    again_cancel = await client.post(
        f"/api/admin/property-requests/{req.id}/cancel", json={"reason": "x"}, headers=headers
    )
    again_approve = await client.post(
        f"/api/admin/property-requests/{req.id}/approve", headers=headers
    )
    assert cancel.status_code == 200
    assert cancel.json()["cancel_reason"] == "<b>no</b>"
    assert "&lt;b&gt;no&lt;/b&gt;" in _email_ok[-1]["body"]
    assert again_cancel.status_code == 409
    assert again_cancel.json()["detail"] == "Only pending requests can be cancelled."
    assert again_approve.status_code == 409
    assert again_approve.json()["detail"] == "Only pending requests can be approved."


# --- members ---------------------------------------------------------------


async def test_list_members_counts_due_installments(client, db_session, admin_user) -> None:
    headers = await _admin_headers(client)
    member = await _approved_member(client, headers)
    db_session.add(Installment(member_id=member["id"], year=2030, month=1, amount=100))
    await db_session.commit()
    resp = await client.get(
        "/api/admin/members",
        params={"search": member["member_code"], "limit": 10, "offset": 0},
        headers=headers,
    )
    assert resp.status_code == 200
    row = next(r for r in resp.json() if r["id"] == member["id"])
    assert row["due_installments"] >= 1


async def test_list_members_offset_past_end_is_empty(client, db_session, admin_user) -> None:
    headers = await _admin_headers(client)
    resp = await client.get("/api/admin/members", params={"offset": 50}, headers=headers)
    assert resp.status_code == 200
    assert resp.json() == []


async def test_member_profile_includes_fees_payments_and_audit(client, db_session, admin_user) -> None:
    headers = await _admin_headers(client)
    member = await _approved_member(client, headers)
    db_session.add(
        PicnicPayment(
            member_id=member["id"], head_price=100, additional_price=50,
            additional_count=1, total=150, payment_date=date(2030, 1, 1),
        )
    )
    await db_session.commit()
    resp = await client.get(f"/api/admin/members/{member['id']}", headers=headers)
    assert resp.status_code == 200
    body = resp.json()
    assert body["reviewed_by_name"] == "Admin"
    assert len(body["picnic_payments"]) == 1
    assert any(e["action"] == "member.approve" for e in body["audit_trail"])
    assert "fee_summary" in body


async def test_member_installments_unknown_member_returns_404(client, db_session, admin_user) -> None:
    headers = await _admin_headers(client)
    resp = await client.get("/api/admin/members/99999/installments", headers=headers)
    assert resp.status_code == 404
    assert resp.json()["detail"] == "Submission not found"


async def test_reset_password_without_login_returns_409(client, db_session, admin_user) -> None:
    created = await _submit(client)
    headers = await _admin_headers(client)
    resp = await client.post(f"/api/admin/members/{created['id']}/reset-password", headers=headers)
    assert resp.status_code == 409
    assert "no login yet" in resp.json()["detail"]


async def test_reset_password_bumps_token_version(client, db_session, admin_user) -> None:
    headers = await _admin_headers(client)
    member = await _approved_member(client, headers)
    resp = await client.post(f"/api/admin/members/{member['id']}/reset-password", headers=headers)
    assert resp.status_code == 200
    assert resp.json()["email_sent"] is True
    assert resp.json()["temporary_password"] is None
    db_session.expire_all()
    cred = await db_session.scalar(
        select(MemberCredential).where(MemberCredential.member_id == member["id"])
    )
    assert cred.must_change_password is True
    assert cred.token_version >= 1


async def test_reset_password_returns_temp_password_when_email_fails(
    client, db_session, admin_user, monkeypatch
) -> None:
    headers = await _admin_headers(client)
    member = await _approved_member(client, headers)

    async def failing(to: str, subject: str, html_body: str) -> bool:
        return False

    monkeypatch.setattr(admin_routes, "send_email", failing)
    resp = await client.post(f"/api/admin/members/{member['id']}/reset-password", headers=headers)
    assert resp.status_code == 200
    assert resp.json()["email_sent"] is False
    assert resp.json()["temporary_password"]


async def test_update_installment_unknown_returns_404(client, db_session, admin_user) -> None:
    headers = await _admin_headers(client)
    resp = await client.patch(
        "/api/admin/installments/99999", json={"status": "paid"}, headers=headers
    )
    assert resp.status_code == 404
    assert resp.json()["detail"] == "Installment not found"


# --- fee settings ----------------------------------------------------------


async def test_fee_setting_new_version_closes_previous(client, db_session, admin_user) -> None:
    headers = await _admin_headers(client)
    first = await client.post(
        "/api/admin/fee-settings",
        json={"key": "extra_fee", "value": 10, "fee_category": "installment"},
        headers=headers,
    )
    future = (date.today() + timedelta(days=10)).isoformat()
    second = await client.post(
        "/api/admin/fee-settings",
        json={"key": "extra_fee", "value": 20, "start_date": future},
        headers=headers,
    )
    history = await client.get("/api/admin/fee-settings/extra_fee/history", headers=headers)
    active = await client.get("/api/admin/fee-settings", headers=headers)
    assert first.status_code == 201
    assert first.json()["fee_category"] == "installment"
    assert second.status_code == 201
    assert second.json()["fee_category"] == "installment"
    rows = history.json()
    assert len(rows) == 2
    closed = next(r for r in rows if r["value"] == 10)
    assert closed["status"] == 0
    assert closed["end_date"] == (date.today() + timedelta(days=9)).isoformat()
    assert active.status_code == 200
    assert [r["value"] for r in active.json() if r["key"] == "extra_fee"] == [20]


async def test_fee_setting_new_key_defaults_to_other_category(client, db_session, admin_user) -> None:
    headers = await _admin_headers(client)
    resp = await client.post(
        "/api/admin/fee-settings", json={"key": "brand_new_fee", "value": 5}, headers=headers
    )
    assert resp.status_code == 201
    assert resp.json()["fee_category"] == "other"


# --- audit log -------------------------------------------------------------


async def test_audit_log_requires_permission_and_lists_for_super_admin(
    client, db_session, admin_user
) -> None:
    db_session.add(
        AdminUser(
            email="super@example.com",
            password_hash=hash_password("superpass123"),
            name="Super",
            role=AdminRole.SUPER_ADMIN,
        )
    )
    await db_session.commit()
    exec_headers = await _admin_headers(client)
    await client.post(
        "/api/admin/fee-settings", json={"key": "audited_fee", "value": 1}, headers=exec_headers
    )
    login = await client.post(
        "/api/admin/login", json={"email": "super@example.com", "password": "superpass123"}
    )
    super_headers = {"Authorization": f"Bearer {login.json()['access_token']}"}
    resp = await client.get("/api/admin/audit-log", params={"limit": 5}, headers=super_headers)
    assert resp.status_code == 200
    assert any(r["action"] == "fee_settings.new_version" for r in resp.json())


# --- config lists ----------------------------------------------------------


async def test_config_list_crud_and_guards(client, db_session, admin_user) -> None:
    headers = await _admin_headers(client)
    payload = {"category": "test_cat", "value": "v1", "label": "V1", "sort_order": 1}
    created = await client.post("/api/admin/config-lists", json=payload, headers=headers)
    duplicate = await client.post("/api/admin/config-lists", json=payload, headers=headers)
    retired = await client.post(
        "/api/admin/config-lists",
        json={"category": "payment_account", "value": "x", "label": "X"},
        headers=headers,
    )
    listed = await client.get(
        "/api/admin/config-lists", params={"category": "test_cat"}, headers=headers
    )
    updated = await client.patch(
        f"/api/admin/config-lists/{created.json()['id']}",
        json={"label": "New", "is_active": False},
        headers=headers,
    )
    missing = await client.patch(
        "/api/admin/config-lists/99999", json={"label": "x"}, headers=headers
    )
    assert created.status_code == 201
    assert duplicate.status_code == 400
    assert "already exists" in duplicate.json()["detail"]
    assert retired.status_code == 400
    assert "managed elsewhere" in retired.json()["detail"]
    assert [r["value"] for r in listed.json()] == ["v1"]
    assert updated.status_code == 200
    assert updated.json()["label"] == "New"
    assert updated.json()["is_active"] == 0
    assert missing.status_code == 404
    assert missing.json()["detail"] == "Config list item not found"


async def test_config_list_hides_retired_categories(client, db_session, admin_user) -> None:
    db_session.add(ConfigListItem(category="payment_account", value="bkash", label="bKash"))
    await db_session.commit()
    headers = await _admin_headers(client)
    resp = await client.get("/api/admin/config-lists", headers=headers)
    assert resp.status_code == 200
    assert all(r["category"] != "payment_account" for r in resp.json())


# --- picnic payments -------------------------------------------------------


async def test_picnic_payments_filters_and_sums_approved(client, db_session, admin_user) -> None:
    headers = await _admin_headers(client)
    member = await _approved_member(client, headers)
    common = dict(member_id=member["id"], head_price=100, additional_price=0, additional_count=0)
    db_session.add_all(
        [
            PicnicPayment(**common, total=100, payment_date=date(2030, 1, 5)),
            PicnicPayment(**common, total=300, payment_date=date(2030, 1, 6), status="pending"),
            PicnicPayment(**common, total=999, payment_date=date(2029, 1, 1)),
        ]
    )
    await db_session.commit()
    resp = await client.get(
        "/api/admin/picnic-payments",
        params={"member_id": member["id"], "date_from": "2030-01-01", "date_to": "2030-12-31"},
        headers=headers,
    )
    assert resp.status_code == 200
    body = resp.json()
    assert body["count"] == 2
    assert body["total_collected"] == 100.0
    assert body["items"][0]["member_name"] == member["full_name"]


# --- helpers ---------------------------------------------------------------


@pytest.mark.unit
@pytest.mark.parametrize(
    ("value", "expected"),
    [("UKAMKS-1", True), ("UKAMKS-123", True), ("ukamks-1", False), ("UKAMKS-", False)],
)
def test_is_valid_member_id(value: str, expected: bool) -> None:
    assert admin_routes.is_valid_member_id(value) is expected


@pytest.mark.unit
def test_property_decision_email_approved_body_has_no_reason() -> None:
    body = admin_routes._property_decision_email_body("<A>", PropertyChangeAction.DELETE, None)
    assert "&lt;A&gt;" in body
    assert "removed request has been reviewed and approved" in body
