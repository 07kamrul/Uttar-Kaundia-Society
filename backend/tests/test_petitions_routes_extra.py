"""Extra route coverage for special-session petitions (app/api/routes/petitions.py)."""

import pytest
from httpx import AsyncClient
from sqlalchemy.exc import IntegrityError

from app.api.routes import petitions as petitions_routes
from app.models.member import GOVERNANCE_STATUS_SUSPENDED
from tests.test_meetings_quorum import _admin_headers, _make_member, _member_headers

pytestmark = [pytest.mark.asyncio, pytest.mark.integration]

PETITION = {"title": "  বিশেষ সভা  ", "justification": "  জরুরি বিষয়  "}


async def _file(client: AsyncClient, member) -> dict:
    response = await client.post("/api/petitions", json=PETITION, headers=_member_headers(member))
    assert response.status_code == 201, response.text
    return response.json()


@pytest.mark.unit
def test_short_truncates_long_text_with_ellipsis():
    assert petitions_routes._short("abc") == "abc"
    result = petitions_routes._short("x" * 100)
    assert len(result) == 80
    assert result.endswith("…")


async def test_create_petition_strips_fields_and_self_signs(client, db_session, admin_user):
    member = await _make_member(db_session, 41)

    body = await _file(client, member)

    assert body["title"] == "বিশেষ সভা"
    assert body["justification"] == "জরুরি বিষয়"
    assert body["signature_count"] == 1
    assert body["signers"][0]["name"] == "Quorum Member 41"
    assert body["status"] == "submitted"
    assert body["sla"] is not None


async def test_create_petition_rejects_suspended_member(client, db_session, admin_user):
    member = await _make_member(db_session, 42, governance_status=GOVERNANCE_STATUS_SUSPENDED)

    response = await client.post("/api/petitions", json=PETITION, headers=_member_headers(member))

    assert response.status_code == 403
    assert "Only eligible members" in response.json()["detail"]


async def test_create_petition_returns_409_when_number_allocation_keeps_colliding(
    client, db_session, admin_user, monkeypatch
):
    member = await _make_member(db_session, 43)

    async def _always_collide(*_args, **_kwargs):
        raise IntegrityError("insert", {}, Exception("unique"))

    monkeypatch.setattr(petitions_routes, "_insert_petition", _always_collide)

    response = await client.post("/api/petitions", json=PETITION, headers=_member_headers(member))

    assert response.status_code == 409
    assert response.json()["detail"] == "Could not allocate a petition number; please retry."


async def test_sign_petition_adds_signature_and_blocks_duplicate(client, db_session, admin_user):
    filer = await _make_member(db_session, 44)
    signer = await _make_member(db_session, 45)
    petition = await _file(client, filer)

    signed = await client.post(f"/api/petitions/{petition['id']}/sign", headers=_member_headers(signer))
    again = await client.post(f"/api/petitions/{petition['id']}/sign", headers=_member_headers(signer))

    assert signed.status_code == 200
    assert signed.json()["signature_count"] == 2
    assert {s["name"] for s in signed.json()["signers"]} == {"Quorum Member 44", "Quorum Member 45"}
    assert again.status_code == 409
    assert "already signed" in again.json()["detail"]


async def test_sign_petition_rejects_ineligible_member(client, db_session, admin_user):
    filer = await _make_member(db_session, 46)
    suspended = await _make_member(db_session, 47, governance_status=GOVERNANCE_STATUS_SUSPENDED)
    petition = await _file(client, filer)

    response = await client.post(
        f"/api/petitions/{petition['id']}/sign", headers=_member_headers(suspended)
    )

    assert response.status_code == 403
    assert "Only eligible members may sign" in response.json()["detail"]


async def test_sign_unknown_petition_returns_404(client, db_session, admin_user):
    member = await _make_member(db_session, 48)

    response = await client.post("/api/petitions/9999/sign", headers=_member_headers(member))

    assert response.status_code == 404
    assert response.json()["detail"] == "Petition not found."


async def test_sign_closed_petition_returns_409(client, db_session, admin_user):
    admin = await _admin_headers(client)
    filer = await _make_member(db_session, 49)
    signer = await _make_member(db_session, 50)
    petition = await _file(client, filer)
    await client.post(f"/api/petitions/{petition['id']}/reject", json={"reason": "no"}, headers=admin)

    response = await client.post(f"/api/petitions/{petition['id']}/sign", headers=_member_headers(signer))

    assert response.status_code == 409
    assert "rejected" in response.json()["detail"]


async def test_my_petitions_lists_only_own(client, db_session, admin_user):
    mine = await _make_member(db_session, 51)
    other = await _make_member(db_session, 52)
    await _file(client, mine)
    await _file(client, other)

    response = await client.get("/api/petitions/mine", headers=_member_headers(mine))

    assert response.status_code == 200
    items = response.json()["items"]
    assert len(items) == 1
    assert items[0]["submitted_by_member_id"] == mine.id
    assert "today" in response.json()


async def test_petition_progress_visible_to_filer_and_signer_only(client, db_session, admin_user):
    filer = await _make_member(db_session, 53)
    signer = await _make_member(db_session, 54)
    stranger = await _make_member(db_session, 55)
    petition = await _file(client, filer)
    await client.post(f"/api/petitions/{petition['id']}/sign", headers=_member_headers(signer))
    url = f"/api/petitions/{petition['id']}"

    as_filer = await client.get(url, headers=_member_headers(filer))
    as_signer = await client.get(url, headers=_member_headers(signer))
    as_stranger = await client.get(url, headers=_member_headers(stranger))

    assert as_filer.status_code == 200
    assert as_signer.status_code == 200
    assert as_signer.json()["signature_count"] == 2
    assert as_stranger.status_code == 403


async def test_list_petitions_filters_by_status(client, db_session, admin_user):
    admin = await _admin_headers(client)
    member = await _make_member(db_session, 56)
    kept = await _file(client, member)
    rejected = await _file(client, member)
    await client.post(f"/api/petitions/{rejected['id']}/reject", json={"reason": "x"}, headers=admin)

    response = await client.get("/api/petitions?petition_status=submitted", headers=admin)

    assert response.status_code == 200
    assert [p["id"] for p in response.json()["items"]] == [kept["id"]]


async def test_respond_petition_scheduled_then_finalized_blocks_changes(client, db_session, admin_user):
    admin = await _admin_headers(client)
    member = await _make_member(db_session, 57)
    petition = await _file(client, member)
    base = f"/api/petitions/{petition['id']}"

    scheduled = await client.post(
        f"{base}/respond",
        json={"committee_response": "  সভা ডাকা হবে ", "meeting_id": 7, "scheduled": True},
        headers=admin,
    )
    reject_after = await client.post(f"{base}/reject", json={"reason": "late"}, headers=admin)
    responded = await client.post(f"{base}/respond", json={"committee_response": "done"}, headers=admin)
    respond_again = await client.post(f"{base}/respond", json={"committee_response": "x"}, headers=admin)

    assert scheduled.status_code == 200
    assert scheduled.json()["status"] == "scheduled"
    assert scheduled.json()["committee_response"] == "সভা ডাকা হবে"
    assert scheduled.json()["meeting_id"] == 7
    assert reject_after.status_code == 409
    assert "can no longer be rejected" in reject_after.json()["detail"]
    assert responded.status_code == 200
    assert responded.json()["status"] == "responded"
    assert responded.json()["responded_at"] is not None
    assert respond_again.status_code == 409
    assert "responded" in respond_again.json()["detail"]


async def test_reject_petition_records_reason(client, db_session, admin_user):
    admin = await _admin_headers(client)
    member = await _make_member(db_session, 58)
    petition = await _file(client, member)

    response = await client.post(
        f"/api/petitions/{petition['id']}/reject", json={"reason": " " + "r" * 120 + " "}, headers=admin
    )

    assert response.status_code == 200
    assert response.json()["status"] == "rejected"
    assert response.json()["committee_response"] == "r" * 120


async def test_admin_actions_on_unknown_petition_return_404(client, db_session, admin_user):
    admin = await _admin_headers(client)

    respond = await client.post("/api/petitions/9999/respond", json={"committee_response": "x"}, headers=admin)
    reject = await client.post("/api/petitions/9999/reject", json={"reason": "x"}, headers=admin)

    assert respond.status_code == 404
    assert reject.status_code == 404
    assert reject.json()["detail"] == "Petition not found."


async def test_list_petitions_requires_admin(client, db_session, admin_user):
    member = await _make_member(db_session, 59)

    response = await client.get("/api/petitions", headers=_member_headers(member))

    assert response.status_code in (401, 403)
