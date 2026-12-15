"""Extra route coverage for app/api/routes/amendments.py: 404/403/409 guard
branches, status filtering, proposal numbering and the adoption certificate."""

from datetime import date

import pytest

from app.api.routes.amendments import AMENDMENT_PROPOSAL_PREFIX
from app.models.amendment import AmendmentProposal
from tests.test_amendments import (
    _attach,
    _decide,
    _headers,
    _member,
    _noticed_meeting,
    _propose,
    _seed_v1,
)

pytestmark = [pytest.mark.asyncio, pytest.mark.integration]

ADMIN = "executive_committee"


async def test_proposal_number_continues_after_highest_existing_sequence(
    client, db_session, admin_user
):
    # Arrange
    prefix = f"{AMENDMENT_PROPOSAL_PREFIX}-{date.today().year}-"
    for no in (f"{prefix}07", f"{prefix}junk"):
        db_session.add(
            AmendmentProposal(
                proposal_no=no, title="t", rationale="r", proposed_text="p",
                status="rejected", is_dissolution=False, required_majority="simple",
            )
        )
    await db_session.commit()
    member = await _member(db_session, email="seq@x.com")

    # Act
    proposal = await _propose(client, member)

    # Assert
    assert proposal["proposal_no"] == f"{prefix}08"


async def test_member_detail_unknown_proposal_returns_404(client, db_session):
    member = await _member(db_session, email="nf@x.com")

    response = await client.get(
        "/api/member/amendments/proposals/9999", headers=_headers(member.id, "member")
    )

    assert response.status_code == 404
    assert response.json()["detail"] == "Proposal not found"


async def test_member_cannot_view_or_withdraw_another_members_proposal(client, db_session):
    # Arrange
    owner = await _member(db_session, email="owner@x.com")
    other = await _member(db_session, email="other@x.com")
    proposal = await _propose(client, owner)
    url = f"/api/member/amendments/proposals/{proposal['id']}"

    # Act
    detail = await client.get(url, headers=_headers(other.id, "member"))
    withdraw = await client.post(f"{url}/withdraw", headers=_headers(other.id, "member"))

    # Assert
    assert detail.status_code == 403
    assert detail.json()["detail"] == "Not your proposal"
    assert withdraw.status_code == 403
    assert withdraw.json()["detail"] == "Not your proposal"


async def test_member_detail_shows_own_proposal(client, db_session):
    member = await _member(db_session, email="mine@x.com")
    proposal = await _propose(client, member)

    response = await client.get(
        f"/api/member/amendments/proposals/{proposal['id']}",
        headers=_headers(member.id, "member"),
    )

    assert response.status_code == 200
    assert response.json()["proposed_by_member_name"] == member.full_name


async def test_withdrawn_proposal_cannot_be_withdrawn_again(client, db_session):
    member = await _member(db_session, email="wd@x.com")
    proposal = await _propose(client, member)
    url = f"/api/member/amendments/proposals/{proposal['id']}/withdraw"
    await client.post(url, headers=_headers(member.id, "member"))

    response = await client.post(url, headers=_headers(member.id, "member"))

    assert response.status_code == 409
    assert "cannot be withdrawn" in response.json()["detail"]


async def test_admin_list_filters_by_status(client, db_session, admin_user):
    # Arrange
    member = await _member(db_session, email="flt@x.com")
    kept = await _propose(client, member, title="থাকবে")
    gone = await _propose(client, member, title="প্রত্যাহার")
    await client.post(
        f"/api/member/amendments/proposals/{gone['id']}/withdraw",
        headers=_headers(member.id, "member"),
    )

    # Act
    response = await client.get(
        "/api/admin/amendments/proposals?status=submitted",
        headers=_headers(admin_user.id, ADMIN),
    )

    # Assert
    assert response.status_code == 200
    assert [p["id"] for p in response.json()] == [kept["id"]]


async def test_attach_unknown_meeting_returns_404(client, db_session, admin_user):
    member = await _member(db_session, email="nm@x.com")
    proposal = await _propose(client, member)

    response = await client.post(
        f"/api/admin/amendments/proposals/{proposal['id']}/attach-meeting",
        json={"meeting_id": 4242},
        headers=_headers(admin_user.id, ADMIN),
    )

    assert response.status_code == 404
    assert response.json()["detail"] == "Meeting 4242 not found"


async def _adopted(client, db_session, admin_user, *, email, **overrides) -> dict:
    await _seed_v1(client, admin_user)
    member = await _member(db_session, email=email)
    proposal = await _propose(client, member, **overrides)
    meeting = await _noticed_meeting(db_session)
    await _attach(client, admin_user, proposal["id"], meeting.id)
    response = await _decide(client, admin_user, proposal["id"], votes_for=9, votes_against=1)
    assert response.status_code == 200, response.text
    return response.json()


async def test_decided_proposal_cannot_be_attached_decided_or_rejected(
    client, db_session, admin_user
):
    # Arrange
    adopted = await _adopted(client, db_session, admin_user, email="dn@x.com")
    meeting = await _noticed_meeting(db_session)
    base = f"/api/admin/amendments/proposals/{adopted['id']}"
    headers = _headers(admin_user.id, ADMIN)

    # Act
    attach = await client.post(f"{base}/attach-meeting", json={"meeting_id": meeting.id}, headers=headers)
    decide = await _decide(client, admin_user, adopted["id"])
    reject = await client.post(f"{base}/reject", json={"reason": "late"}, headers=headers)

    # Assert
    assert attach.status_code == 409
    assert "Cannot attach" in attach.json()["detail"]
    assert decide.status_code == 409
    assert "Cannot decide" in decide.json()["detail"]
    assert reject.status_code == 409
    assert "Cannot reject" in reject.json()["detail"]


async def test_decide_with_zero_votes_is_rejected(client, db_session, admin_user):
    member = await _member(db_session, email="zero@x.com")
    proposal = await _propose(client, member)
    meeting = await _noticed_meeting(db_session)
    await _attach(client, admin_user, proposal["id"], meeting.id)

    response = await _decide(client, admin_user, proposal["id"], votes_for=0, votes_against=0)

    assert response.status_code == 409
    assert response.json()["detail"] == "কমপক্ষে একটি ভোট রেকর্ড করা আবশ্যক।"


async def test_certificate_requires_adopted_proposal(client, db_session, admin_user):
    member = await _member(db_session, email="cert1@x.com")
    proposal = await _propose(client, member)

    response = await client.get(
        f"/api/admin/amendments/proposals/{proposal['id']}/certificate.pdf",
        headers=_headers(admin_user.id, ADMIN),
    )

    assert response.status_code == 409
    assert response.json()["detail"] == "শুধুমাত্র গৃহীত সংশোধনীর সনদপত্র তৈরি হয়।"


@pytest.mark.parametrize("is_dissolution", [False, True])
async def test_certificate_pdf_for_adopted_proposal(
    client, db_session, admin_user, is_dissolution
):
    # Arrange
    adopted = await _adopted(
        client, db_session, admin_user, email=f"cert-{is_dissolution}@x.com",
        is_dissolution=is_dissolution,
    )

    # Act
    response = await client.get(
        f"/api/admin/amendments/proposals/{adopted['id']}/certificate.pdf",
        headers=_headers(admin_user.id, ADMIN),
    )

    # Assert
    assert response.status_code == 200
    assert response.headers["content-type"] == "application/pdf"
    assert adopted["proposal_no"] in response.headers["content-disposition"]
    assert response.content.startswith(b"%PDF")
