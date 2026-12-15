"""Extra coverage for app/api/routes/membership_appeal.py: member self-service
(applications, documents, appeals, waivers, actions, corrections), admin queues
and their validation/conflict branches, the action workflow and arrears."""

from datetime import date, datetime, timedelta, timezone

import pytest
import pytest_asyncio
from fastapi import Response
from httpx import AsyncClient
from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession

import app.api.routes.membership_appeal as routes
from app.core.security import create_access_token, hash_password
from app.models.admin import AdminRole, AdminUser
from app.models.member import GOVERNANCE_STATUS_SUSPENDED, Member
from app.models.membership_appeal import (
    FeeWaiver,
    MembershipAction,
    MembershipApplication,
    MembershipAppeal,
)
from tests.test_membership_appeal import (  # noqa: F401  (pytest fixtures)
    _member_row,
    admin_headers,
    admin_id,
    fast_email,
    headers,
    member_headers,
)

pytestmark = [pytest.mark.asyncio, pytest.mark.integration]

APPLY_URL = "/api/member/membership-applications"
NOW = datetime.now(timezone.utc)


def _application_payload(**overrides) -> dict:
    data = {
        "full_name": "New Applicant",
        "father_name": "F",
        "mother_name": "M",
        "mobile": "01700000001",
        "email": "new@example.com",
        "ownership_type": "owner",
        "consent": True,
    }
    data.update(overrides)
    return data


async def _member(db: AsyncSession) -> Member:
    return (await db.execute(select(Member).where(Member.member_id == "KAM-0001"))).scalar_one()


async def _apply(client: AsyncClient, member_headers: dict) -> dict:
    response = await client.post(APPLY_URL, json=_application_payload(), headers=member_headers)
    assert response.status_code == 200, response.text
    return response.json()


async def _other_member_application(db: AsyncSession) -> MembershipApplication:
    other = _member_row(member_id="KAM-0002", mobile="01700000009", nid="999")
    db.add(other)
    await db.flush()
    application = MembershipApplication(
        application_no="KRMF-SD-OTHER-0001",
        full_name="Other",
        father_name="F",
        mother_name="M",
        mobile="01700000009",
        email="o@example.com",
        ownership_type="owner",
        consent=True,
        member_id=other.id,
        status="received",
        submitted_at=NOW,
        sla_due_at=date.today(),
    )
    db.add(application)
    await db.commit()
    return application


async def _action(db: AsyncSession, member_id: int, **overrides) -> MembershipAction:
    data = dict(member_id=member_id, type="suspend", reason="Dues", status="draft")
    data.update(overrides)
    action = MembershipAction(**data)
    db.add(action)
    await db.commit()
    await db.refresh(action)
    return action


async def _super_admin_headers(db: AsyncSession) -> dict:
    admin = AdminUser(
        email="super@example.com",
        password_hash=hash_password("superpass123"),
        name="Super",
        role=AdminRole.SUPER_ADMIN,
    )
    db.add(admin)
    await db.commit()
    return {"Authorization": f"Bearer {create_access_token(str(admin.id), 'super_admin')}"}


# ---------------------------------------------------------------------------
# Member: applications and documents
# ---------------------------------------------------------------------------


async def test_member_lists_own_applications_with_review_event(
    client: AsyncClient, member_headers, headers
) -> None:
    # Arrange
    created = await _apply(client, member_headers)
    await client.post(
        f"/api/admin/membership-applications/{created['id']}/reject",
        json={"reason": "Incomplete"},
        headers=headers,
    )

    # Act
    response = await client.get(APPLY_URL, headers=member_headers)

    # Assert
    assert response.status_code == 200
    body = response.json()
    assert len(body) == 1
    events = [e["event"] for e in body[0]["timeline"]]
    assert events == ["submitted", "reviewed_rejected"]
    assert body[0]["timeline"][1]["note"] == "Incomplete"


async def test_member_application_detail_returns_own_application(
    client: AsyncClient, member_headers
) -> None:
    created = await _apply(client, member_headers)

    response = await client.get(f"{APPLY_URL}/{created['id']}", headers=member_headers)

    assert response.status_code == 200
    assert response.json()["application_no"] == created["application_no"]


async def test_member_application_detail_missing_returns_404(
    client: AsyncClient, member_headers
) -> None:
    response = await client.get(f"{APPLY_URL}/99999", headers=member_headers)

    assert response.status_code == 404
    assert response.json()["detail"] == "Application not found"


async def test_upload_documents_requires_a_file(client: AsyncClient, member_headers) -> None:
    created = await _apply(client, member_headers)

    response = await client.post(
        f"{APPLY_URL}/{created['id']}/documents", headers=member_headers
    )

    assert response.status_code == 422
    assert response.json()["detail"] == "No document provided"


async def test_upload_documents_saves_both_files(
    client: AsyncClient, member_headers, monkeypatch
) -> None:
    # Arrange
    created = await _apply(client, member_headers)

    async def _fake_save(upload, folder):
        return f"{folder}/{upload.filename}"

    monkeypatch.setattr(routes, "save_upload_file", _fake_save)

    # Act
    response = await client.post(
        f"{APPLY_URL}/{created['id']}/documents",
        files={
            "nid_document": ("nid.pdf", b"%PDF-1.4", "application/pdf"),
            "ownership_document": ("own.pdf", b"%PDF-1.4", "application/pdf"),
        },
        headers=member_headers,
    )

    # Assert
    assert response.status_code == 200, response.text
    assert response.json() == {"saved": {"nid_document": True, "ownership_document": True}}
    detail = (await client.get(f"{APPLY_URL}/{created['id']}", headers=member_headers)).json()
    assert detail["has_nid_document"] and detail["has_ownership_document"]


async def test_upload_documents_to_others_application_is_forbidden(
    client: AsyncClient, member_headers, db_session: AsyncSession
) -> None:
    other = await _other_member_application(db_session)

    response = await client.post(
        f"{APPLY_URL}/{other.id}/documents",
        files={"nid_document": ("nid.pdf", b"%PDF", "application/pdf")},
        headers=member_headers,
    )

    assert response.status_code == 403
    assert response.json()["detail"] == "Not your application"


async def test_download_application_document_branches(
    client: AsyncClient, member_headers, db_session: AsyncSession, monkeypatch
) -> None:
    # Arrange
    created = await _apply(client, member_headers)
    application = await db_session.get(MembershipApplication, created["id"])
    application.nid_document_path = "membership/x/nid.pdf"
    await db_session.commit()

    async def _fake_response(relative_path, filename):
        return Response(content=relative_path.encode(), media_type="application/pdf")

    monkeypatch.setattr(routes, "upload_file_response", _fake_response)
    base = f"{APPLY_URL}/{created['id']}/documents"

    # Act
    nid = await client.get(f"{base}/nid/download", headers=member_headers)
    ownership = await client.get(f"{base}/ownership/download", headers=member_headers)
    unknown = await client.get(f"{base}/passport/download", headers=member_headers)

    # Assert
    assert nid.status_code == 200
    assert nid.content == b"membership/x/nid.pdf"
    assert ownership.status_code == 404
    assert ownership.json()["detail"] == "No document on file"
    assert unknown.status_code == 404
    assert unknown.json()["detail"] == "Unknown document kind"


async def test_download_others_document_is_forbidden(
    client: AsyncClient, member_headers, db_session: AsyncSession
) -> None:
    other = await _other_member_application(db_session)

    response = await client.get(
        f"{APPLY_URL}/{other.id}/documents/nid/download", headers=member_headers
    )

    assert response.status_code == 403
    assert response.json()["detail"] == "Not your document"


async def test_my_documents_lists_photos_and_application_files(
    client: AsyncClient, member_headers, db_session: AsyncSession, monkeypatch
) -> None:
    # Arrange
    member = await _member(db_session)
    member.member_photo_path = "members/photo.jpg"
    member.receipt_photo_path = "members/receipt.jpg"
    created = await _apply(client, member_headers)
    application = await db_session.get(MembershipApplication, created["id"])
    application.nid_document_path = "a/nid.pdf"
    application.ownership_document_path = "a/own.pdf"
    await db_session.commit()

    async def _fake_response(relative_path, filename):
        return Response(content=filename.encode())

    monkeypatch.setattr(routes, "upload_file_response", _fake_response)

    # Act
    listing = await client.get("/api/member/my-documents", headers=member_headers)
    photo = await client.get("/api/member/my-documents/photo/download", headers=member_headers)
    unknown = await client.get("/api/member/my-documents/nid/download", headers=member_headers)

    # Assert
    assert listing.status_code == 200
    kinds = [d["kind"] for d in listing.json()["documents"]]
    assert kinds == ["photo", "receipt", "nid", "ownership"]
    assert photo.status_code == 200
    assert photo.content == b"photo"
    assert unknown.status_code == 404
    assert unknown.json()["detail"] == "Unknown document kind"


# ---------------------------------------------------------------------------
# Member: appeals
# ---------------------------------------------------------------------------


async def test_appeal_requires_a_target(client: AsyncClient, member_headers) -> None:
    response = await client.post(
        "/api/member/appeals", json={"grounds": "Unfair"}, headers=member_headers
    )

    assert response.status_code == 422
    assert response.json()["detail"] == "Provide application_id or membership_action_id"


async def test_appeal_on_undecided_application_conflicts(
    client: AsyncClient, member_headers
) -> None:
    created = await _apply(client, member_headers)

    response = await client.post(
        "/api/member/appeals",
        json={"application_id": created["id"], "grounds": "Too slow"},
        headers=member_headers,
    )

    assert response.status_code == 409
    assert response.json()["detail"] == "Only a decided application can be appealed"


async def test_appeal_on_others_application_is_forbidden(
    client: AsyncClient, member_headers, db_session: AsyncSession
) -> None:
    other = await _other_member_application(db_session)

    response = await client.post(
        "/api/member/appeals",
        json={"application_id": other.id, "grounds": "x"},
        headers=member_headers,
    )

    assert response.status_code == 403


async def test_appeal_on_decided_application_without_date_conflicts(
    client: AsyncClient, member_headers, db_session: AsyncSession
) -> None:
    created = await _apply(client, member_headers)
    application = await db_session.get(MembershipApplication, created["id"])
    application.status = "rejected"
    application.reviewed_at = None
    await db_session.commit()

    response = await client.post(
        "/api/member/appeals",
        json={"application_id": created["id"], "grounds": "x"},
        headers=member_headers,
    )

    assert response.status_code == 409
    assert response.json()["detail"] == "No recorded decision date to appeal"


async def test_appeal_on_action_branches(
    client: AsyncClient, member_headers, db_session: AsyncSession
) -> None:
    # Arrange
    member = await _member(db_session)
    draft = await _action(db_session, member.id)
    decided = await _action(db_session, member.id, status="decided", decided_at=NOW)

    # Act
    missing = await client.post(
        "/api/member/appeals",
        json={"membership_action_id": 99999, "grounds": "x"},
        headers=member_headers,
    )
    undecided = await client.post(
        "/api/member/appeals",
        json={"membership_action_id": draft.id, "grounds": "x"},
        headers=member_headers,
    )
    filed = await client.post(
        "/api/member/appeals",
        json={"membership_action_id": decided.id, "grounds": "Unfair"},
        headers=member_headers,
    )
    mine = await client.get("/api/member/appeals", headers=member_headers)

    # Assert
    assert missing.status_code == 404
    assert missing.json()["detail"] == "Action not found"
    assert undecided.status_code == 409
    assert undecided.json()["detail"] == "Only a decided membership action can be appealed"
    assert filed.status_code == 200, filed.text
    assert filed.json()["status"] == "submitted"
    assert [a["id"] for a in mine.json()] == [filed.json()["id"]]


# ---------------------------------------------------------------------------
# Member: waivers, actions, corrections
# ---------------------------------------------------------------------------


async def test_waiver_blank_reason_rejected(client: AsyncClient, member_headers) -> None:
    response = await client.post(
        "/api/member/fee-waivers",
        json={"type": "waiver", "reason": "   "},
        headers=member_headers,
    )

    assert response.status_code == 422
    assert response.json()["detail"] == "Reason is required"


async def test_installment_waiver_round_trips_plan(client: AsyncClient, member_headers) -> None:
    plan = [{"month": "2026-01", "amount": 500}]

    created = await client.post(
        "/api/member/fee-waivers",
        json={"type": "installment", "reason": "Hardship", "months": 3, "installment_plan": plan},
        headers=member_headers,
    )
    listing = await client.get("/api/member/fee-waivers", headers=member_headers)

    assert created.status_code == 200, created.text
    assert created.json()["installment_plan"] == plan
    assert listing.json()[0]["installment_plan"] == plan


async def test_waiver_with_corrupt_plan_returns_none(
    client: AsyncClient, member_headers, db_session: AsyncSession
) -> None:
    member = await _member(db_session)
    db_session.add(
        FeeWaiver(member_id=member.id, type="installment", reason="r", installment_plan="{bad", status="pending")
    )
    await db_session.commit()

    response = await client.get("/api/member/fee-waivers", headers=member_headers)

    assert response.status_code == 200
    assert response.json()[0]["installment_plan"] is None


async def test_respond_to_action_rejects_closed_and_missing(
    client: AsyncClient, member_headers, db_session: AsyncSession
) -> None:
    member = await _member(db_session)
    draft = await _action(db_session, member.id)
    expired = await _action(
        db_session, member.id, status="noticed", response_deadline=date.today() - timedelta(days=1)
    )

    missing = await client.post(
        "/api/member/membership-actions/99999/response", json={"response": "x"}, headers=member_headers
    )
    closed = await client.post(
        f"/api/member/membership-actions/{draft.id}/response", json={"response": "x"}, headers=member_headers
    )
    late = await client.post(
        f"/api/member/membership-actions/{expired.id}/response", json={"response": "x"}, headers=member_headers
    )
    listing = await client.get("/api/member/membership-actions", headers=member_headers)

    assert missing.status_code == 404
    assert closed.status_code == 409
    assert closed.json()["detail"] == "This action is not open for a response"
    assert late.status_code == 409
    assert late.json()["detail"] == "The response deadline has passed"
    assert len(listing.json()) == 2


# ---------------------------------------------------------------------------
# Admin: application review
# ---------------------------------------------------------------------------


async def test_admin_list_filters_by_status_and_rejects_unknown(
    client: AsyncClient, member_headers, headers
) -> None:
    await _apply(client, member_headers)

    received = await client.get(
        "/api/admin/membership-applications?status_filter=received", headers=headers
    )
    approved = await client.get(
        "/api/admin/membership-applications?status_filter=approved", headers=headers
    )
    bad = await client.get("/api/admin/membership-applications?status_filter=bogus", headers=headers)

    assert received.status_code == 200 and len(received.json()) == 1
    assert approved.json() == []
    assert bad.status_code == 422
    assert bad.json()["detail"].startswith("status must be one of")


async def test_admin_detail_and_start_review_conflict(
    client: AsyncClient, member_headers, headers
) -> None:
    created = await _apply(client, member_headers)
    url = f"/api/admin/membership-applications/{created['id']}"

    detail = await client.get(url, headers=headers)
    first = await client.post(f"{url}/start-review", headers=headers)
    second = await client.post(f"{url}/start-review", headers=headers)

    assert detail.status_code == 200
    assert first.status_code == 200 and first.json()["status"] == "under_review"
    assert second.status_code == 409
    assert second.json()["detail"] == "Only a received application can move to review"


async def test_approve_conflicts_when_already_decided(
    client: AsyncClient, member_headers, headers
) -> None:
    first = await _apply(client, member_headers)
    second = await _apply(client, member_headers)
    base = "/api/admin/membership-applications"

    await client.post(f"{base}/{first['id']}/approve", json={}, headers=headers)
    again = await client.post(f"{base}/{first['id']}/approve", json={}, headers=headers)
    await client.post(f"{base}/{second['id']}/reject", json={"reason": "No"}, headers=headers)
    rejected = await client.post(f"{base}/{second['id']}/approve", json={}, headers=headers)

    assert again.status_code == 409
    assert again.json()["detail"] == "Already approved"
    assert rejected.status_code == 409
    assert rejected.json()["detail"] == "A rejected application cannot be approved"


async def test_reject_blank_reason_and_double_reject(
    client: AsyncClient, member_headers, headers, fast_email, monkeypatch
) -> None:
    created = await _apply(client, member_headers)
    url = f"/api/admin/membership-applications/{created['id']}/reject"

    async def _failing_send(**kwargs):
        return False

    monkeypatch.setattr(routes, "send_email", _failing_send)

    blank = await client.post(url, json={"reason": "  "}, headers=headers)
    rejected = await client.post(url, json={"reason": "Missing papers"}, headers=headers)
    again = await client.post(url, json={"reason": "Again"}, headers=headers)

    assert blank.status_code == 422
    assert blank.json()["detail"] == "Rejection reason is required"
    assert rejected.status_code == 200
    assert rejected.json()["notification_status"] == "failed"
    assert again.status_code == 409
    assert again.json()["detail"] == "Already rejected"


async def test_rejection_letter_pdf(client: AsyncClient, member_headers, headers) -> None:
    created = await _apply(client, member_headers)
    base = f"/api/admin/membership-applications/{created['id']}"
    await client.post(f"{base}/reject", json={"reason": "No"}, headers=headers)

    response = await client.get(f"{base}/letter.pdf", headers=headers)

    assert response.status_code == 200
    assert response.headers["content-type"] == "application/pdf"
    assert response.content.startswith(b"%PDF")


# ---------------------------------------------------------------------------
# Admin: waivers
# ---------------------------------------------------------------------------


async def test_admin_waiver_queue_filter_and_decide_conflicts(
    client: AsyncClient, member_headers, headers
) -> None:
    created = (
        await client.post(
            "/api/member/fee-waivers", json={"type": "waiver", "reason": "Hardship"}, headers=member_headers
        )
    ).json()

    pending = await client.get("/api/admin/fee-waivers?status_filter=pending", headers=headers)
    bad = await client.get("/api/admin/fee-waivers?status_filter=bogus", headers=headers)
    missing = await client.post(
        "/api/admin/fee-waivers/99999/decide", json={"status": "approved"}, headers=headers
    )
    decided = await client.post(
        f"/api/admin/fee-waivers/{created['id']}/decide",
        json={"status": "approved", "note": "ok"},
        headers=headers,
    )
    again = await client.post(
        f"/api/admin/fee-waivers/{created['id']}/decide", json={"status": "rejected"}, headers=headers
    )

    assert pending.json()[0]["member_name"] == "Test Member"
    assert bad.status_code == 422
    assert missing.status_code == 404
    assert missing.json()["detail"] == "Waiver not found"
    assert decided.status_code == 200
    assert decided.json()["status"] == "approved"
    assert decided.json()["member_name"] == "Test Member"
    assert again.status_code == 409
    assert again.json()["detail"] == "Waiver already decided"


# ---------------------------------------------------------------------------
# Admin: membership action workflow
# ---------------------------------------------------------------------------


async def test_action_workflow_create_notice_decide_suspends_member(
    client: AsyncClient, member_headers, headers, db_session: AsyncSession
) -> None:
    # Arrange
    member = await _member(db_session)

    # Act
    created = await client.post(
        "/api/admin/membership-actions",
        json={"member_id": member.id, "type": "suspend", "reason": "Dues"},
        headers=headers,
    )
    action_id = created.json()["id"]
    noticed = await client.post(
        f"/api/admin/membership-actions/{action_id}/notice", json={}, headers=headers
    )
    renotice = await client.post(
        f"/api/admin/membership-actions/{action_id}/notice", json={}, headers=headers
    )
    listing = await client.get("/api/admin/membership-actions?status_filter=noticed", headers=headers)
    decided = await client.post(
        f"/api/admin/membership-actions/{action_id}/decide",
        json={"decision": "Suspended", "confirm_action": True},
        headers=headers,
    )
    redecide = await client.post(
        f"/api/admin/membership-actions/{action_id}/decide", json={"decision": "x"}, headers=headers
    )
    cancel = await client.post(f"/api/admin/membership-actions/{action_id}/cancel", headers=headers)

    # Assert
    assert created.status_code == 200 and created.json()["member_name"] == "Test Member"
    assert noticed.status_code == 200
    assert noticed.json()["status"] == "noticed"
    assert noticed.json()["notification_email_sent"] is True
    assert renotice.status_code == 409
    assert renotice.json()["detail"] == "Only a draft action can be noticed"
    assert [a["id"] for a in listing.json()] == [action_id]
    assert decided.status_code == 200 and decided.json()["status"] == "decided"
    assert redecide.status_code == 409
    assert redecide.json()["detail"] == "Action already closed"
    assert cancel.status_code == 409
    assert cancel.json()["detail"] == "A decided action cannot be cancelled"
    await db_session.refresh(member)
    assert member.governance_status == GOVERNANCE_STATUS_SUSPENDED


async def test_action_cancel_and_missing_ids(
    client: AsyncClient, member_headers, headers, db_session: AsyncSession
) -> None:
    member = await _member(db_session)
    draft = await _action(db_session, member.id)

    cancelled = await client.post(f"/api/admin/membership-actions/{draft.id}/cancel", headers=headers)
    notice_missing = await client.post("/api/admin/membership-actions/99999/notice", json={}, headers=headers)
    decide_missing = await client.post(
        "/api/admin/membership-actions/99999/decide", json={"decision": "x"}, headers=headers
    )
    cancel_missing = await client.post("/api/admin/membership-actions/99999/cancel", headers=headers)
    bad_filter = await client.get("/api/admin/membership-actions?status_filter=bogus", headers=headers)
    empty = await client.get("/api/admin/membership-actions?status_filter=noticed", headers=headers)

    assert cancelled.status_code == 200
    assert cancelled.json()["status"] == "cancelled"
    assert cancelled.json()["member_name"] == "Test Member"
    for response in (notice_missing, decide_missing, cancel_missing):
        assert response.status_code == 404
        assert response.json()["detail"] == "Action not found"
    assert bad_filter.status_code == 422
    assert empty.json() == []


async def test_suspension_notice_unknown_member_returns_404(client: AsyncClient, headers) -> None:
    response = await client.post(
        "/api/admin/member-governance/99999/suspension-notice", json={"reason": "x"}, headers=headers
    )

    assert response.status_code == 404


# ---------------------------------------------------------------------------
# Admin: appeals
# ---------------------------------------------------------------------------


async def _decided_action_appeal(db: AsyncSession, decided_by: int | None) -> MembershipAppeal:
    member = await _member(db)
    action = await _action(db, member.id, status="decided", decided_at=NOW, decided_by_admin_id=decided_by)
    appeal = MembershipAppeal(
        membership_action_id=action.id,
        filed_by_member_id=member.id,
        grounds="Unfair",
        filed_at=NOW,
        window_expires_at=date.today() + timedelta(days=30),
        status="submitted",
    )
    db.add(appeal)
    await db.commit()
    await db.refresh(appeal)
    return appeal


async def test_appeal_assign_and_decide_branches(
    client: AsyncClient, member_headers, headers, admin_id, db_session: AsyncSession
) -> None:
    # Arrange
    other = AdminUser(
        email="rev@example.com", password_hash=hash_password("x" * 12), name="Reviewer",
        role=AdminRole.EXECUTIVE_COMMITTEE,
    )
    db_session.add(other)
    await db_session.commit()
    appeal = await _decided_action_appeal(db_session, decided_by=other.id)
    base = f"/api/admin/appeals/{appeal.id}"

    # Act
    undecidable = await client.post(
        f"{base}/decide", json={"status": "upheld", "decision": "x"}, headers=headers
    )
    no_reviewer = await client.post(f"{base}/assign", json={"reviewer_admin_id": 99999}, headers=headers)
    assigned_other = await client.post(f"{base}/assign", json={"reviewer_admin_id": admin_id}, headers=headers)
    wrong_reviewer_db = await db_session.get(MembershipAppeal, appeal.id)
    await db_session.refresh(wrong_reviewer_db)
    listing = await client.get("/api/admin/appeals?status_filter=under_review", headers=headers)
    bad_filter = await client.get("/api/admin/appeals?status_filter=bogus", headers=headers)
    decided = await client.post(
        f"{base}/decide", json={"status": "overturned", "decision": "Reinstated"}, headers=headers
    )
    again = await client.post(f"{base}/decide", json={"status": "upheld", "decision": "x"}, headers=headers)
    reassign = await client.post(f"{base}/assign", json={"reviewer_admin_id": admin_id}, headers=headers)

    # Assert
    assert undecidable.status_code == 409
    assert undecidable.json()["detail"] == "Assign a reviewer before deciding"
    assert no_reviewer.status_code == 404
    assert no_reviewer.json()["detail"] == "Reviewer not found"
    assert assigned_other.status_code == 200
    assert assigned_other.json()["reviewer_name"] == "Decider Admin"
    assert [a["id"] for a in listing.json()] == [appeal.id]
    assert listing.json()[0]["reviewer_name"] == "Decider Admin"
    assert bad_filter.status_code == 422
    assert decided.status_code == 200 and decided.json()["status"] == "overturned"
    assert again.status_code == 409
    assert again.json()["detail"] == "Appeal already decided"
    assert reassign.status_code == 409
    assert reassign.json()["detail"] == "Appeal already decided"


async def test_appeal_decide_by_non_assigned_reviewer_conflicts(
    client: AsyncClient, member_headers, headers, db_session: AsyncSession
) -> None:
    other = AdminUser(
        email="rev2@example.com", password_hash=hash_password("x" * 12), name="Reviewer2",
        role=AdminRole.EXECUTIVE_COMMITTEE,
    )
    db_session.add(other)
    await db_session.commit()
    appeal = await _decided_action_appeal(db_session, decided_by=None)
    appeal.assigned_reviewer_admin_id = other.id
    appeal.status = "under_review"
    await db_session.commit()

    response = await client.post(
        f"/api/admin/appeals/{appeal.id}/decide", json={"status": "upheld", "decision": "x"}, headers=headers
    )

    assert response.status_code == 409
    assert response.json()["detail"].startswith("Only the assigned reviewer")


async def test_appeal_missing_returns_404(client: AsyncClient, headers) -> None:
    assign = await client.post("/api/admin/appeals/99999/assign", json={"reviewer_admin_id": 1}, headers=headers)
    decide = await client.post(
        "/api/admin/appeals/99999/decide", json={"status": "upheld", "decision": "x"}, headers=headers
    )

    assert assign.status_code == 404 and assign.json()["detail"] == "Appeal not found"
    assert decide.status_code == 404 and decide.json()["detail"] == "Appeal not found"


# ---------------------------------------------------------------------------
# Admin: corrections and arrears
# ---------------------------------------------------------------------------


async def test_admin_correction_queue_and_decide(
    client: AsyncClient, member_headers, db_session: AsyncSession
) -> None:
    super_headers = await _super_admin_headers(db_session)
    created = (
        await client.post(
            "/api/member/data-correction-requests",
            json={"field": "mobile", "requested_value": "01711111111", "reason": "Changed"},
            headers=member_headers,
        )
    ).json()

    pending = await client.get(
        "/api/admin/data-correction-requests?status_filter=pending", headers=super_headers
    )
    bad = await client.get("/api/admin/data-correction-requests?status_filter=bogus", headers=super_headers)
    missing = await client.post(
        "/api/admin/data-correction-requests/99999/decide", json={"status": "applied"}, headers=super_headers
    )
    decided = await client.post(
        f"/api/admin/data-correction-requests/{created['id']}/decide",
        json={"status": "rejected", "admin_note": "No proof"},
        headers=super_headers,
    )
    again = await client.post(
        f"/api/admin/data-correction-requests/{created['id']}/decide",
        json={"status": "applied"},
        headers=super_headers,
    )

    assert pending.status_code == 200
    assert pending.json()[0]["member_name"] == "Test Member"
    assert bad.status_code == 422
    assert missing.status_code == 404 and missing.json()["detail"] == "Request not found"
    assert decided.status_code == 200 and decided.json()["status"] == "rejected"
    assert again.status_code == 409 and again.json()["detail"] == "Request already handled"


async def test_members_arrears_without_base_rate_reports_zero(
    client: AsyncClient, member_headers, db_session: AsyncSession
) -> None:
    super_headers = await _super_admin_headers(db_session)

    response = await client.get("/api/admin/members-arrears", headers=super_headers)

    assert response.status_code == 200, response.text
    body = response.json()
    assert isinstance(body["base_monthly"], float)
    item = next(i for i in body["items"] if i["full_name"] == "Test Member")
    assert item["paid_amount"] == 0.0
    assert item["arrears_amount"] >= 0.0


@pytest.mark.unit
@pytest.mark.xfail(strict=True, reason="BUG: _html_paragraphs interpolates user text (rejection/suspension reasons, appeal decisions) into email HTML without escaping")
def test_html_paragraphs_escapes_markup() -> None:
    html = routes._html_paragraphs("<b>hi</b>", "two")

    assert "<b>" not in html
    assert html.count("<p") == 2
