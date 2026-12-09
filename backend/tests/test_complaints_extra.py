"""Complaints: extra coverage for ownership checks, evidence upload/download,
land-form validation, admin list/detail, status transitions, letter PDFs and
the membership figures of the service-standard endpoint."""

import json
from datetime import UTC, date, datetime

import pytest
import pytest_asyncio
from httpx import AsyncClient
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.config import get_settings
from app.core.security import create_access_token, hash_password
from app.models.admin import AdminRole, AdminUser
from app.models.complaint import Complaint
from app.models.member import Member, MemberStatus
from app.models.membership_appeal import MembershipApplication

pytestmark = pytest.mark.asyncio

PNG_BYTES = b"\x89PNG\r\n\x1a\n" + b"\x00" * 16
LAND_FORM = {
    "complainant_name": "আবেদনকারী",
    "land_location": "কাউন্দিয়া",
    "dag_no": "১২৩",
    "khatian_no": "৪৫",
    "accused_party": "প্রতিবেশী",
    "incident_description": "বর্জ্য ফেলা হচ্ছে",
    "incident_date": "2026-10-01",
    "disclaimer_acknowledged": True,
    "consent": True,
}


async def _make_member(
    db_session: AsyncSession, *, email: str, nid: str, mobile: str
) -> dict:
    member = Member(
        member_id=f"KAM-{nid[-4:]}",
        status=MemberStatus.APPROVED,
        full_name=f"Member {email}",
        father_or_husband="Father",
        mother="Mother",
        dob="1990-01-01",
        nationality="Bangladeshi",
        occupation="Farmer",
        nid=nid,
        mobile=mobile,
        gender="পুরুষ",
        email=email,
        admission_fee="1000",
        subscription="500",
        receipt_no="R-1",
        payment_method="cash",
        submission_date="2026-01-01",
    )
    db_session.add(member)
    await db_session.commit()
    await db_session.refresh(member)
    token = create_access_token(str(member.id), "member")
    return {"member": member, "headers": {"Authorization": f"Bearer {token}"}}


@pytest_asyncio.fixture
async def owner(db_session: AsyncSession) -> dict:
    return await _make_member(
        db_session, email="owner@example.com", nid="1234567890", mobile="01700000001"
    )


@pytest_asyncio.fixture
async def stranger(db_session: AsyncSession) -> dict:
    return await _make_member(
        db_session, email="other@example.com", nid="9876543210", mobile="01700000002"
    )


@pytest_asyncio.fixture
async def committee(db_session: AsyncSession) -> dict:
    admin = AdminUser(
        email="committee@example.com",
        password_hash=hash_password("adminpass123"),
        name="Committee",
        role=AdminRole.EXECUTIVE_COMMITTEE,
    )
    db_session.add_all([admin])
    await db_session.commit()
    return {
        "admin": admin,
        "headers": {
            "Authorization": f"Bearer {create_access_token(str(admin.id), 'executive_committee')}"
        },
    }


@pytest.fixture
def upload_root(tmp_path, monkeypatch):
    monkeypatch.setattr(get_settings(), "upload_dir", str(tmp_path))
    return tmp_path


async def _submit(client: AsyncClient, headers: dict, **overrides) -> dict:
    payload = {"category": "other", "subject": "বিষয়", "details": "বিবরণ", **overrides}
    response = await client.post(
        "/api/member/complaints", json=payload, headers=headers
    )
    assert response.status_code == 200, response.text
    return response.json()


async def _submit_land(
    client: AsyncClient, headers: dict, *, files=None, **form
) -> dict:
    response = await client.post(
        "/api/member/complaints/land-protection",
        data={"form_data": json.dumps({**LAND_FORM, **form})},
        files=files,
        headers=headers,
    )
    assert response.status_code == 200, response.text
    return response.json()


# ---------------------------------------------------------------------------
# Constants
# ---------------------------------------------------------------------------


async def test_constants_expose_categories_and_emergency_contacts(client, owner):
    response = await client.get("/api/complaints/constants", headers=owner["headers"])

    assert response.status_code == 200
    body = response.json()
    assert {c["key"] for c in body["categories"]} >= {"land", "service", "other"}
    assert {c["number"] for c in body["emergency_contacts"]} == {"999", "109"}
    assert body["anti_retaliation_notice"]


async def test_constants_require_authentication(client, owner):
    response = await client.get("/api/complaints/constants")

    assert response.status_code in (401, 403)


# ---------------------------------------------------------------------------
# Land-protection form validation
# ---------------------------------------------------------------------------


async def test_land_complaint_rejects_non_json_form_data(client, owner):
    response = await client.post(
        "/api/member/complaints/land-protection",
        data={"form_data": "{not json"},
        headers=owner["headers"],
    )

    assert response.status_code == 422
    assert response.json()["detail"] == "form_data must be valid JSON"


async def test_land_complaint_requires_consent(client, owner):
    response = await client.post(
        "/api/member/complaints/land-protection",
        data={"form_data": json.dumps({**LAND_FORM, "consent": False})},
        headers=owner["headers"],
    )

    assert response.status_code == 422
    assert response.json()["detail"] == "Consent is required"


async def test_land_complaint_with_evidence_is_downloadable_by_owner(
    client, owner, upload_root
):
    created = await _submit_land(
        client,
        owner["headers"],
        files={"evidence": ("proof.png", PNG_BYTES, "image/png")},
    )

    assert created["has_evidence"] is True
    download = await client.get(
        f"/api/member/complaints/{created['id']}/evidence/download",
        headers=owner["headers"],
    )

    assert download.status_code == 200
    assert download.content == PNG_BYTES


async def test_land_complaint_rejects_evidence_with_wrong_signature(
    client, owner, upload_root
):
    response = await client.post(
        "/api/member/complaints/land-protection",
        data={"form_data": json.dumps(LAND_FORM)},
        files={"evidence": ("proof.png", b"definitely not a png", "image/png")},
        headers=owner["headers"],
    )

    assert response.status_code == 422
    assert "does not match" in response.json()["detail"]


# ---------------------------------------------------------------------------
# Member detail ownership
# ---------------------------------------------------------------------------


async def test_member_detail_unknown_complaint_returns_404(client, owner):
    response = await client.get("/api/member/complaints/9999", headers=owner["headers"])

    assert response.status_code == 404
    assert response.json()["detail"] == "Complaint not found"


async def test_member_cannot_read_someone_elses_complaint(client, owner, stranger):
    created = await _submit(client, owner["headers"])

    response = await client.get(
        f"/api/member/complaints/{created['id']}", headers=stranger["headers"]
    )

    assert response.status_code == 403
    assert response.json()["detail"] == "Not your complaint"


# ---------------------------------------------------------------------------
# Evidence download
# ---------------------------------------------------------------------------


async def test_evidence_download_by_committee_admin(
    client, owner, committee, upload_root
):
    created = await _submit_land(
        client,
        owner["headers"],
        files={"evidence": ("proof.png", PNG_BYTES, "image/png")},
    )

    response = await client.get(
        f"/api/member/complaints/{created['id']}/evidence/download",
        headers=committee["headers"],
    )

    assert response.status_code == 200
    assert response.content == PNG_BYTES


async def test_evidence_download_denied_to_other_member(
    client, owner, stranger, upload_root
):
    created = await _submit_land(
        client,
        owner["headers"],
        files={"evidence": ("proof.png", PNG_BYTES, "image/png")},
    )

    response = await client.get(
        f"/api/member/complaints/{created['id']}/evidence/download",
        headers=stranger["headers"],
    )

    assert response.status_code == 403
    assert response.json()["detail"] == "Not your complaint"


async def test_evidence_download_unknown_complaint_returns_404(client, owner):
    response = await client.get(
        "/api/member/complaints/9999/evidence/download", headers=owner["headers"]
    )

    assert response.status_code == 404


async def test_evidence_download_without_file_returns_404(client, owner):
    created = await _submit(client, owner["headers"])

    response = await client.get(
        f"/api/member/complaints/{created['id']}/evidence/download",
        headers=owner["headers"],
    )

    assert response.status_code == 404
    assert response.json()["detail"] == "No evidence file"


async def test_evidence_download_reports_file_missing_on_disk(
    client, db_session, owner, upload_root
):
    created = await _submit(client, owner["headers"])
    complaint = await db_session.get(Complaint, created["id"])
    complaint.evidence_path = "complaints/ghost.png"
    await db_session.commit()

    response = await client.get(
        f"/api/member/complaints/{created['id']}/evidence/download",
        headers=owner["headers"],
    )

    assert response.status_code == 404
    assert response.json()["detail"] == "File missing on disk"


# ---------------------------------------------------------------------------
# Land form PDF branches and corrupt stored form data
# ---------------------------------------------------------------------------


async def test_land_form_pdf_unknown_complaint_returns_404(client, owner):
    response = await client.get(
        "/api/member/complaints/9999/land-form.pdf", headers=owner["headers"]
    )

    assert response.status_code == 404


async def test_land_form_pdf_denied_to_other_member(client, owner, stranger):
    created = await _submit_land(client, owner["headers"])

    response = await client.get(
        f"/api/member/complaints/{created['id']}/land-form.pdf",
        headers=stranger["headers"],
    )

    assert response.status_code == 403


async def test_land_form_pdf_rejects_ordinary_complaint(client, owner):
    created = await _submit(client, owner["headers"])

    response = await client.get(
        f"/api/member/complaints/{created['id']}/land-form.pdf",
        headers=owner["headers"],
    )

    assert response.status_code == 404
    assert response.json()["detail"] == "Not a land-protection complaint"


async def test_corrupt_stored_form_data_is_tolerated(client, db_session, owner):
    created = await _submit_land(client, owner["headers"])
    complaint = await db_session.get(Complaint, created["id"])
    complaint.form_data = "{corrupt"
    await db_session.commit()

    detail = await client.get(
        f"/api/member/complaints/{created['id']}", headers=owner["headers"]
    )
    pdf = await client.get(
        f"/api/member/complaints/{created['id']}/land-form.pdf",
        headers=owner["headers"],
    )

    assert detail.status_code == 200
    assert detail.json()["form_data"] is None
    assert pdf.status_code == 200
    assert pdf.content.startswith(b"%PDF")


# ---------------------------------------------------------------------------
# Admin list / detail
# ---------------------------------------------------------------------------


async def test_admin_list_and_status_filter(client, owner, committee):
    first = await _submit(client, owner["headers"], subject="প্রথম")
    await _submit(client, owner["headers"], subject="দ্বিতীয়")
    await client.post(
        f"/api/admin/complaints/{first['id']}/acknowledge",
        json={},
        headers=committee["headers"],
    )

    everything = await client.get("/api/admin/complaints", headers=committee["headers"])
    acknowledged = await client.get(
        "/api/admin/complaints?status_filter=acknowledged", headers=committee["headers"]
    )

    assert len(everything.json()) == 2
    assert [c["subject"] for c in acknowledged.json()] == ["প্রথম"]


async def test_admin_list_rejects_unknown_status_filter(client, committee):
    response = await client.get(
        "/api/admin/complaints?status_filter=bogus", headers=committee["headers"]
    )

    assert response.status_code == 422
    assert response.json()["detail"].startswith("status must be one of:")


async def test_admin_detail_returns_complaint_and_404s_unknown(
    client, owner, committee
):
    created = await _submit(client, owner["headers"])

    found = await client.get(
        f"/api/admin/complaints/{created['id']}", headers=committee["headers"]
    )
    missing = await client.get(
        "/api/admin/complaints/9999", headers=committee["headers"]
    )

    assert found.status_code == 200
    assert found.json()["complaint_no"] == created["complaint_no"]
    assert found.json()["complainant_name"] == "Member owner@example.com"
    assert missing.status_code == 404


async def test_admin_endpoints_reject_member_token(client, owner):
    created = await _submit(client, owner["headers"])

    response = await client.get(
        f"/api/admin/complaints/{created['id']}", headers=owner["headers"]
    )

    assert response.status_code in (401, 403)


# ---------------------------------------------------------------------------
# Transitions
# ---------------------------------------------------------------------------


async def test_acknowledge_twice_is_conflict(client, owner, committee):
    created = await _submit(client, owner["headers"])
    url = f"/api/admin/complaints/{created['id']}/acknowledge"
    await client.post(url, json={}, headers=committee["headers"])

    response = await client.post(url, json={}, headers=committee["headers"])

    assert response.status_code == 409
    assert response.json()["detail"] == "Already acknowledged"


async def test_assign_unknown_admin_returns_404(client, owner, committee):
    created = await _submit(client, owner["headers"])

    response = await client.post(
        f"/api/admin/complaints/{created['id']}/assign",
        json={"admin_id": 9999},
        headers=committee["headers"],
    )

    assert response.status_code == 404
    assert response.json()["detail"] == "Admin not found"


async def test_assign_moves_complaint_to_investigating_and_names_assignee(
    client, owner, committee
):
    created = await _submit(client, owner["headers"])

    response = await client.post(
        f"/api/admin/complaints/{created['id']}/assign",
        json={"admin_id": committee["admin"].id},
        headers=committee["headers"],
    )

    assert response.status_code == 200, response.text
    assert response.json()["status"] == "investigating"
    assert response.json()["assigned_admin_name"] == "Committee"


async def test_update_after_resolution_is_conflict(client, owner, committee):
    created = await _submit(client, owner["headers"])
    headers = committee["headers"]
    await client.post(
        f"/api/admin/complaints/{created['id']}/resolve",
        json={"resolution_note": "done"},
        headers=headers,
    )

    response = await client.post(
        f"/api/admin/complaints/{created['id']}/update",
        json={"note": "late"},
        headers=headers,
    )

    assert response.status_code == 409
    assert response.json()["detail"] == "Complaint is closed"


async def test_first_update_moves_acknowledged_complaint_to_investigating(
    client, owner, committee
):
    created = await _submit(client, owner["headers"])
    headers = committee["headers"]
    await client.post(
        f"/api/admin/complaints/{created['id']}/acknowledge", json={}, headers=headers
    )

    response = await client.post(
        f"/api/admin/complaints/{created['id']}/update",
        json={"note": "দেখছি"},
        headers=headers,
    )

    assert response.status_code == 200
    assert response.json()["status"] == "investigating"
    assert response.json()["first_update_at"] is not None


async def test_resolve_twice_is_conflict(client, owner, committee):
    created = await _submit(client, owner["headers"])
    url = f"/api/admin/complaints/{created['id']}/resolve"
    await client.post(url, json={"resolution_note": "ok"}, headers=committee["headers"])

    response = await client.post(
        url, json={"resolution_note": "again"}, headers=committee["headers"]
    )

    assert response.status_code == 409
    assert response.json()["detail"] == "Already resolved"


async def test_close_requires_resolved_complaint(client, owner, committee):
    created = await _submit(client, owner["headers"])

    response = await client.post(
        f"/api/admin/complaints/{created['id']}/close", headers=committee["headers"]
    )

    assert response.status_code == 409
    assert response.json()["detail"] == "Only a resolved complaint can be closed"


async def test_reject_marks_complaint_rejected_with_reason(client, owner, committee):
    created = await _submit(client, owner["headers"])

    response = await client.post(
        f"/api/admin/complaints/{created['id']}/reject",
        json={"resolution_note": "এখতিয়ারের বাইরে"},
        headers=committee["headers"],
    )

    assert response.status_code == 200, response.text
    body = response.json()
    assert body["status"] == "rejected"
    assert body["resolution_note"] == "এখতিয়ারের বাইরে"
    assert body["resolved_at"] is not None


async def test_reject_after_resolution_is_conflict(client, owner, committee):
    created = await _submit(client, owner["headers"])
    headers = committee["headers"]
    await client.post(
        f"/api/admin/complaints/{created['id']}/resolve",
        json={"resolution_note": "ok"},
        headers=headers,
    )

    response = await client.post(
        f"/api/admin/complaints/{created['id']}/reject",
        json={"resolution_note": "no"},
        headers=headers,
    )

    assert response.status_code == 409
    assert response.json()["detail"] == "Complaint already closed"


async def test_update_after_rejection_is_conflict(client, owner, committee):
    created = await _submit(client, owner["headers"])
    headers = committee["headers"]
    await client.post(
        f"/api/admin/complaints/{created['id']}/reject",
        json={"resolution_note": "no"},
        headers=headers,
    )

    response = await client.post(
        f"/api/admin/complaints/{created['id']}/update",
        json={"note": "x"},
        headers=headers,
    )

    assert response.status_code == 409


# ---------------------------------------------------------------------------
# Letter PDF
# ---------------------------------------------------------------------------


async def test_letter_pdf_for_open_complaint_is_acknowledgement(
    client, owner, committee
):
    created = await _submit(client, owner["headers"])

    response = await client.get(
        f"/api/admin/complaints/{created['id']}/letter.pdf",
        headers=committee["headers"],
    )

    assert response.status_code == 200
    assert response.headers["content-type"] == "application/pdf"
    assert response.content.startswith(b"%PDF")
    assert (
        f"{created['complaint_no']}-letter.pdf"
        in response.headers["content-disposition"]
    )


async def test_letter_pdf_for_resolved_complaint_is_settlement(
    client, owner, committee
):
    created = await _submit(client, owner["headers"])
    headers = committee["headers"]
    await client.post(
        f"/api/admin/complaints/{created['id']}/resolve",
        json={"resolution_note": "সমাধান"},
        headers=headers,
    )

    response = await client.get(
        f"/api/admin/complaints/{created['id']}/letter.pdf", headers=headers
    )

    assert response.status_code == 200
    assert response.content.startswith(b"%PDF")


async def test_letter_pdf_unknown_complaint_returns_404(client, committee):
    response = await client.get(
        "/api/admin/complaints/9999/letter.pdf", headers=committee["headers"]
    )

    assert response.status_code == 404


# ---------------------------------------------------------------------------
# Service standard: membership figures
# ---------------------------------------------------------------------------


def _application(
    number: str, submitted: datetime, reviewed: datetime
) -> MembershipApplication:
    return MembershipApplication(
        application_no=number,
        full_name="আবেদনকারী",
        father_name="পিতা",
        mother_name="মাতা",
        mobile="01711111111",
        email=f"{number}@example.com",
        ownership_type="individual",
        consent=True,
        sla_due_at=date(2026, 2, 1),
        submitted_at=submitted,
        reviewed_at=reviewed,
    )


async def test_service_standard_reports_live_membership_review_figures(
    client, db_session, owner
):
    utc = UTC
    db_session.add_all(
        [
            _application(
                "APP-1",
                datetime(2026, 1, 5, tzinfo=utc),
                datetime(2026, 1, 6, tzinfo=utc),
            ),
            _application(
                "APP-2",
                datetime(2026, 1, 5, tzinfo=utc),
                datetime(2026, 8, 1, tzinfo=utc),
            ),
        ]
    )
    await db_session.commit()

    response = await client.get(
        "/api/governance/service-standard", headers=owner["headers"]
    )

    assert response.status_code == 200, response.text
    standards = {s["key"]: s for s in response.json()["standards"]}
    live = standards["membership_review"]["live"]
    assert live["total"] == 2
    assert live["met"] == 1
    assert live["met_pct"] == 50.0
    assert live["avg_working_days"] > 0
    assert standards["complaint_acknowledgement"]["live"] is None
    assert standards["petition_response"]["live"] is None
