import json
import re
from decimal import Decimal

import pytest
from httpx import AsyncClient

from app.api.routes import admin as admin_routes
from app.models.admin import AdminUser
from tests.conftest import set_flag

pytestmark = pytest.mark.asyncio


def _submission_payload() -> dict:
    return {
        "full_name": "Test User",
        "father_or_husband": "Test Father",
        "mother": "Test Mother",
        "dob": "1990-01-01",
        "nationality": "Bangladeshi",
        "occupation": "Farmer",
        "nid": "1234567890",
        "mobile": "01700000000",
        "gender": "পুরুষ",
        "email": "member@example.com",
        "permanent_address": {
            "house": "12",
            "road": "Village Road",
            "post_office": "Savar",
            "upazila": "Savar",
            "district": "Dhaka",
        },
        "current_address": {
            "house": "12",
            "road": "Village Road",
            "post_office": "Savar",
            "upazila": "Savar",
            "district": "Dhaka",
        },
        "urgent_contact_name": "Contact Person",
        "urgent_contact_relation": "Brother",
        "urgent_contact_mobile": "01800000000",
        "urgent_contact_address": "Village Road",
        "properties": [
            {
                "property_type": ["কৃষি জমি"],
                "property_type_other": "",
                "khatian_no": "123",
                "dag_no_cs": "45",
                "dag_no_rs": "67",
                "land_quantity": "15",
                "my_share_quantity": "1",
                "ownership": "একক",
                "co_owners": [],
                "applicable_docs": [],
            }
        ],
        "nominees": [
            {"name": "Nominee One", "relation": "Son", "mobile": "01900000000", "address": "Village Road"}
        ],
        "admission_fee": "500",
        "subscription": "100",
        "receipt_no": "R-001",
        "payment_method": "Cash",
        "member_signature": "",
        "submission_date": "2026-09-15",
    }


async def test_submission_approval_member_id_login_flow(
    client: AsyncClient, admin_user: AdminUser, monkeypatch: pytest.MonkeyPatch
) -> None:
    sent_emails: list[dict] = []

    async def fake_send_email(to: str, subject: str, html_body: str) -> bool:
        sent_emails.append({"to": to, "subject": subject, "html_body": html_body})
        return True

    monkeypatch.setattr(admin_routes, "send_email", fake_send_email)

    # 1. Public submission
    response = await client.post(
        "/api/submissions",
        data={"payload": json.dumps(_submission_payload())},
    )
    assert response.status_code == 201
    submission = response.json()
    assert submission["status"] == "pending"
    member_pk = submission["id"]

    # 1b. Pending (unverified) member cannot log in yet — no credential exists
    pending_login = await client.post(
        "/api/member/login",
        json={"username": "any-username", "password": "any-password"},
    )
    assert pending_login.status_code == 401

    # 2. Admin login
    login_response = await client.post(
        "/api/admin/login", json={"email": "admin@example.com", "password": "adminpass123"}
    )
    assert login_response.status_code == 200
    admin_token = login_response.json()["access_token"]
    admin_headers = {"Authorization": f"Bearer {admin_token}"}

    # 3. Admin sees pending submission
    list_response = await client.get("/api/admin/submissions?status=pending", headers=admin_headers)
    assert list_response.status_code == 200
    assert any(item["id"] == member_pk for item in list_response.json())

    # 4. Approve submission -> member_id assigned
    approve_response = await client.post(
        f"/api/admin/submissions/{member_pk}/approve", headers=admin_headers
    )
    assert approve_response.status_code == 200
    generated_member_id = approve_response.json()["member_id"]
    assert generated_member_id.startswith("UKAMKS-")
    assert re.fullmatch(r"UKAMKS-\d+", generated_member_id)

    detail_response = await client.get(
        f"/api/admin/submissions/{member_pk}", headers=admin_headers
    )
    assert detail_response.status_code == 200
    assert detail_response.json()["status"] == "approved"
    assert detail_response.json()["member_id"] == generated_member_id

    # 5. Wrong password is rejected
    bad_login = await client.post(
        "/api/member/login",
        json={"username": generated_member_id.lower(), "password": "wrong-password"},
    )
    assert bad_login.status_code == 401

    # 6. Extract the temp password from the "sent" approval email and log in
    assert len(sent_emails) == 1
    match = re.search(r"Temporary password: <b>(.+?)</b>", sent_emails[0]["html_body"])
    assert match is not None
    temp_password = match.group(1)

    member_login = await client.post(
        "/api/member/login",
        json={"username": generated_member_id.lower(), "password": temp_password},
    )
    assert member_login.status_code == 200
    member_login_body = member_login.json()
    assert member_login_body["must_change_password"] is True
    member_token = member_login_body["access_token"]
    member_headers = {"Authorization": f"Bearer {member_token}"}

    # 7. Member can fetch own profile
    profile_response = await client.get("/api/member/me", headers=member_headers)
    assert profile_response.status_code == 200
    assert profile_response.json()["member_id"] == generated_member_id

    # 8. Member changes password
    change_response = await client.post(
        "/api/member/change-password",
        json={"current_password": temp_password, "new_password": "newpass123"},
        headers=member_headers,
    )
    assert change_response.status_code == 200
    # The old session is revoked; the fresh token returned by the call works.
    assert (await client.get("/api/member/me", headers=member_headers)).status_code == 401
    fresh_headers = {"Authorization": f"Bearer {change_response.json()['access_token']}"}
    assert (await client.get("/api/member/me", headers=fresh_headers)).status_code == 200

    relogin = await client.post(
        "/api/member/login",
        json={"username": generated_member_id.lower(), "password": "newpass123"},
    )
    assert relogin.status_code == 200
    assert relogin.json()["must_change_password"] is False


async def _submit_and_login(client: AsyncClient) -> tuple[int, dict]:
    response = await client.post(
        "/api/submissions",
        data={"payload": json.dumps(_submission_payload())},
    )
    login_response = await client.post(
        "/api/admin/login", json={"email": "admin@example.com", "password": "adminpass123"}
    )
    headers = {"Authorization": f"Bearer {login_response.json()['access_token']}"}
    return response.json()["id"], headers


async def test_reject_submission_emails_escaped_reason(
    client: AsyncClient, admin_user: AdminUser, monkeypatch: pytest.MonkeyPatch
) -> None:
    sent_emails: list[dict] = []

    async def fake_send_email(to: str, subject: str, html_body: str) -> bool:
        sent_emails.append({"to": to, "html_body": html_body})
        return True

    monkeypatch.setattr(admin_routes, "send_email", fake_send_email)
    member_pk, admin_headers = await _submit_and_login(client)

    reject_response = await client.post(
        f"/api/admin/submissions/{member_pk}/reject",
        json={"reason": "  image <b>missing</b>  "},
        headers=admin_headers,
    )

    assert reject_response.status_code == 200
    assert reject_response.json() == {"status": "rejected", "email_sent": True}
    assert sent_emails[0]["to"] == "member@example.com"
    assert "image &lt;b&gt;missing&lt;/b&gt;" in sent_emails[0]["html_body"]
    assert "Test User" in sent_emails[0]["html_body"]

    detail_response = await client.get(
        f"/api/admin/submissions/{member_pk}", headers=admin_headers
    )
    assert detail_response.json()["status"] == "rejected"
    assert detail_response.json()["rejection_reason"] == "image <b>missing</b>"


async def test_reject_submission_reports_email_failure_but_stays_rejected(
    client: AsyncClient, admin_user: AdminUser, monkeypatch: pytest.MonkeyPatch
) -> None:
    from app.services import email as email_service

    monkeypatch.setattr(email_service, "RETRY_BASE_DELAY_SECONDS", 0)

    async def failing_send_email(to: str, subject: str, html_body: str) -> bool:
        return False

    monkeypatch.setattr(admin_routes, "send_email", failing_send_email)
    member_pk, admin_headers = await _submit_and_login(client)

    reject_response = await client.post(
        f"/api/admin/submissions/{member_pk}/reject",
        json={"reason": "Incomplete documents"},
        headers=admin_headers,
    )

    assert reject_response.status_code == 200
    assert reject_response.json() == {"status": "rejected", "email_sent": False}
    detail_response = await client.get(
        f"/api/admin/submissions/{member_pk}", headers=admin_headers
    )
    assert detail_response.json()["status"] == "rejected"


async def test_failed_rejection_email_is_recorded_and_can_be_resent(
    client: AsyncClient, admin_user: AdminUser, monkeypatch: pytest.MonkeyPatch
) -> None:
    from app.services import email as email_service

    monkeypatch.setattr(email_service, "RETRY_BASE_DELAY_SECONDS", 0)
    attempts: list[int] = []
    deliver = {"ok": False}

    async def fake_send_email(to: str, subject: str, html_body: str) -> bool:
        attempts.append(1)
        return deliver["ok"]

    monkeypatch.setattr(admin_routes, "send_email", fake_send_email)
    member_pk, admin_headers = await _submit_and_login(client)

    reject = await client.post(
        f"/api/admin/submissions/{member_pk}/reject",
        json={"reason": "image are missing"},
        headers=admin_headers,
    )
    assert reject.json()["email_sent"] is False
    assert len(attempts) == email_service.MAX_SEND_ATTEMPTS
    detail = await client.get(f"/api/admin/submissions/{member_pk}", headers=admin_headers)
    assert detail.json()["notification_status"] == "failed"

    deliver["ok"] = True
    resend = await client.post(
        f"/api/admin/submissions/{member_pk}/resend-notification", headers=admin_headers
    )
    assert resend.status_code == 200
    assert resend.json() == {"status": "rejected", "email_sent": True}
    detail = await client.get(f"/api/admin/submissions/{member_pk}", headers=admin_headers)
    assert detail.json()["notification_status"] == "sent"

    again = await client.post(
        f"/api/admin/submissions/{member_pk}/resend-notification", headers=admin_headers
    )
    assert again.status_code == 409


async def test_resend_notification_rejects_non_rejected_submission(
    client: AsyncClient, admin_user: AdminUser
) -> None:
    member_pk, admin_headers = await _submit_and_login(client)

    resend = await client.post(
        f"/api/admin/submissions/{member_pk}/resend-notification", headers=admin_headers
    )

    assert resend.status_code == 409


@pytest.mark.parametrize("reason", ["", "   "])
async def test_reject_submission_requires_non_blank_reason(
    client: AsyncClient, admin_user: AdminUser, reason: str
) -> None:
    member_pk, admin_headers = await _submit_and_login(client)

    reject_response = await client.post(
        f"/api/admin/submissions/{member_pk}/reject",
        json={"reason": reason},
        headers=admin_headers,
    )

    assert reject_response.status_code == 422


async def test_admin_replaces_missing_attachment(
    client: AsyncClient, admin_user: AdminUser, tmp_path, monkeypatch: pytest.MonkeyPatch
) -> None:
    from app.services import storage

    monkeypatch.setattr(storage.settings, "upload_dir", str(tmp_path))
    response = await client.post(
        "/api/submissions",
        data={"payload": json.dumps(_submission_payload())},
    )
    member_pk = response.json()["id"]
    login_response = await client.post(
        "/api/admin/login", json={"email": "admin@example.com", "password": "adminpass123"}
    )
    admin_headers = {"Authorization": f"Bearer {login_response.json()['access_token']}"}

    replace_response = await client.put(
        f"/api/admin/submissions/{member_pk}/attachments/member_photo",
        files={"file": ("photo.jpg", b"\xff\xd8\xff\xe0fakejpeg", "image/jpeg")},
        headers=admin_headers,
    )

    assert replace_response.status_code == 200
    new_path = replace_response.json()["member_photo_path"]
    assert new_path.replace("\\", "/").startswith(f"photos/member_{member_pk}/")
    assert (tmp_path / new_path).is_file()


async def test_subscription_quote_endpoint_matches_configured_tiers(client: AsyncClient) -> None:
    response = await client.post(
        "/api/public/registration/subscription-quote", json={"land_size_decimal": "0.3"}
    )
    assert response.status_code == 200
    assert Decimal(response.json()["total"]) == Decimal("100")

    response = await client.post(
        "/api/public/registration/subscription-quote", json={"land_size_decimal": "3"}
    )
    assert Decimal(response.json()["total"]) == Decimal("140")


async def test_submission_ignores_client_sent_subscription_amount(
    client: AsyncClient, admin_user: AdminUser
) -> None:
    payload = _submission_payload()
    payload["properties"][0]["my_share_quantity"] = "3"
    # Tampered: the client sends a subscription amount that doesn't match the
    # tiered calculation for a 3-decimal share (100 base + 2 x 20 = 140,
    # per the constitutional ২০ টাকা per extra decimal).
    payload["subscription"] = "999999"

    response = await client.post("/api/submissions", data={"payload": json.dumps(payload)})
    assert response.status_code == 201
    member_pk = response.json()["id"]

    login_response = await client.post(
        "/api/admin/login", json={"email": "admin@example.com", "password": "adminpass123"}
    )
    admin_headers = {"Authorization": f"Bearer {login_response.json()['access_token']}"}
    detail_response = await client.get(
        f"/api/admin/submissions/{member_pk}", headers=admin_headers
    )
    assert Decimal(detail_response.json()["subscription"]) == Decimal("140")


async def test_admin_replaces_missing_document(
    client: AsyncClient, db_session, admin_user: AdminUser, tmp_path, monkeypatch: pytest.MonkeyPatch
) -> None:
    # A document slot with no file only exists when the proof rule is off
    # (legacy records); that is the case the admin replacement fixes.
    await set_flag(db_session, "reg_min_one_proof", False)
    from app.services import storage

    monkeypatch.setattr(storage.settings, "upload_dir", str(tmp_path))
    payload = _submission_payload()
    payload["properties"][0]["applicable_docs"] = [{"doc_type": "খতিয়ান/পর্চা"}]
    response = await client.post(
        "/api/submissions",
        data={"payload": json.dumps(payload)},
    )
    member_pk = response.json()["id"]
    login_response = await client.post(
        "/api/admin/login", json={"email": "admin@example.com", "password": "adminpass123"}
    )
    admin_headers = {"Authorization": f"Bearer {login_response.json()['access_token']}"}
    detail = (await client.get(f"/api/admin/submissions/{member_pk}", headers=admin_headers)).json()
    doc_id = detail["properties"][0]["applicable_docs"][0]["id"]

    replace_response = await client.put(
        f"/api/admin/submissions/{member_pk}/documents/{doc_id}",
        files={"file": ("porcha.pdf", b"%PDF-fake", "application/pdf")},
        headers=admin_headers,
    )

    assert replace_response.status_code == 200
    doc = replace_response.json()["properties"][0]["applicable_docs"][0]
    assert doc["file_path"].replace("\\", "/").startswith(
        f"documents/member_{member_pk}/khatian_porcha/"
    )
    assert (tmp_path / doc["file_path"]).is_file()


async def test_replace_document_rejects_doc_of_other_member(
    client: AsyncClient, admin_user: AdminUser
) -> None:
    response = await client.post(
        "/api/submissions",
        data={"payload": json.dumps(_submission_payload())},
    )
    member_pk = response.json()["id"]
    login_response = await client.post(
        "/api/admin/login", json={"email": "admin@example.com", "password": "adminpass123"}
    )
    admin_headers = {"Authorization": f"Bearer {login_response.json()['access_token']}"}

    replace_response = await client.put(
        f"/api/admin/submissions/{member_pk}/documents/999999",
        files={"file": ("porcha.pdf", b"%PDF-fake", "application/pdf")},
        headers=admin_headers,
    )

    assert replace_response.status_code == 404


async def test_replace_attachment_rejects_unknown_kind(
    client: AsyncClient, admin_user: AdminUser
) -> None:
    response = await client.post(
        "/api/submissions",
        data={"payload": json.dumps(_submission_payload())},
    )
    member_pk = response.json()["id"]
    login_response = await client.post(
        "/api/admin/login", json={"email": "admin@example.com", "password": "adminpass123"}
    )
    admin_headers = {"Authorization": f"Bearer {login_response.json()['access_token']}"}

    replace_response = await client.put(
        f"/api/admin/submissions/{member_pk}/attachments/passport",
        files={"file": ("photo.jpg", b"\xff\xd8", "image/jpeg")},
        headers=admin_headers,
    )

    assert replace_response.status_code == 422
