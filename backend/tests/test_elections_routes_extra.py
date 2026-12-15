"""Extra coverage for app/api/routes/elections.py: full HTTP lifecycle,
transition guards, member views, ballots, complaints and the result sheet."""

from datetime import datetime, timedelta, timezone

import pytest
from httpx import AsyncClient
from sqlalchemy import select

from app.api.routes.elections import _confirmation_notice_body, _short, post_label, select_winners
from app.core.security import create_access_token
from app.models.committee_election import CommitteeTerm
from app.models.member import MEMBER_CLASS_GENERAL, MEMBER_CLASS_HONORARY_ASSOCIATE, Member, MemberStatus

pytestmark = pytest.mark.asyncio

TODAY = datetime.now(timezone.utc).date()
BASE = "/api/elections"


def _member_headers(member: Member) -> dict:
    return {"Authorization": f"Bearer {create_access_token(str(member.id), 'member')}"}


async def _admin_headers(client: AsyncClient) -> dict:
    response = await client.post(
        "/api/admin/login", json={"email": "admin@example.com", "password": "adminpass123"}
    )
    assert response.status_code == 200
    return {"Authorization": f"Bearer {response.json()['access_token']}"}


async def _make_member(db_session, n: int, *, member_class=MEMBER_CLASS_GENERAL) -> Member:
    member = Member(
        status=MemberStatus.APPROVED,
        full_name=f"Member {n}",
        father_or_husband="Father",
        mother="Mother",
        dob="1990-01-01",
        nationality="Bangladeshi",
        occupation="Job",
        nid=f"98765432100{n}",
        mobile=f"0171111222{n}",
        gender="পুরুষ",
        email=f"extra{n}@example.com",
        admission_fee="500",
        subscription="100",
        receipt_no=f"RX-{n}",
        payment_method="Cash",
        submission_date="2026-01-01",
        member_class=member_class,
    )
    db_session.add(member)
    await db_session.commit()
    await db_session.refresh(member)
    return member


def _windows(nom_offset: int = 0, vote_offset: int = 0) -> dict:
    return {
        "nomination_start": str(TODAY - timedelta(days=1) + timedelta(days=nom_offset)),
        "nomination_end": str(TODAY + timedelta(days=nom_offset)),
        "voting_start": str(TODAY + timedelta(days=max(nom_offset, vote_offset))),
        "voting_end": str(TODAY + timedelta(days=max(nom_offset, vote_offset) + 1)),
    }


async def _create(client, admin, **windows) -> int:
    payload = {"title": "Election 2026", **(windows or _windows())}
    response = await client.post(BASE, json=payload, headers=admin)
    assert response.status_code == 201
    return response.json()["id"]


# --------------------------------------------------------------------------- unit


@pytest.mark.unit
async def test_helpers_label_short_and_notice_wording():
    assert post_label("president") == "সভাপতি"
    assert post_label("unknown_post") == "unknown_post"
    assert _short("a" * 100).endswith("…") and len(_short("a" * 100)) == 80
    assert _short("ok") == "ok"
    assert "০টি" in _confirmation_notice_body(0, 0)
    assert "পুনর্নির্বাচন" in _confirmation_notice_body(1, 2)


@pytest.mark.unit
async def test_select_winners_skips_tie_and_zero_votes():
    tie = [{"nomination_id": 1, "votes": 2}, {"nomination_id": 2, "votes": 2}]
    assert select_winners("president", tie) == ([], 1)
    assert select_winners("president", [{"nomination_id": 1, "votes": 0}]) == ([], 1)
    winners, skipped = select_winners("president", [{"nomination_id": 1, "votes": 3}])
    assert [w["nomination_id"] for w in winners] == [1] and skipped == 0


# --------------------------------------------------------------------------- admin


@pytest.mark.integration
async def test_create_rejects_unordered_windows(client, db_session, admin_user):
    admin = await _admin_headers(client)
    payload = {
        "title": "Bad",
        "nomination_start": str(TODAY),
        "nomination_end": str(TODAY + timedelta(days=5)),
        "voting_start": str(TODAY + timedelta(days=1)),
        "voting_end": str(TODAY + timedelta(days=6)),
    }
    response = await client.post(BASE, json=payload, headers=admin)
    assert response.status_code == 422
    assert "Windows must be ordered" in response.json()["detail"]


@pytest.mark.integration
async def test_list_and_unknown_election_404(client, db_session, admin_user):
    admin = await _admin_headers(client)
    election_id = await _create(client, admin)
    listing = await client.get(BASE, headers=admin)
    assert listing.status_code == 200
    assert [e["id"] for e in listing.json()["items"]] == [election_id]
    missing = await client.post(f"{BASE}/9999/open-nominations", headers=admin)
    assert missing.status_code == 404
    assert missing.json()["detail"] == "Election not found."


@pytest.mark.integration
async def test_transition_guards_return_409(client, db_session, admin_user):
    admin = await _admin_headers(client)
    election_id = await _create(client, admin)
    for action in ("close-nominations", "open-voting", "tabulate", "confirm"):
        response = await client.post(f"{BASE}/{election_id}/{action}", headers=admin)
        assert response.status_code == 409
        assert "expected" in response.json()["detail"]
    pdf = await client.get(f"{BASE}/{election_id}/result-sheet.pdf", headers=admin)
    assert pdf.status_code == 409
    assert "after tabulation" in pdf.json()["detail"]


@pytest.mark.integration
async def test_open_voting_without_approved_candidates_409(client, db_session, admin_user):
    admin = await _admin_headers(client)
    election_id = await _create(client, admin)
    await client.post(f"{BASE}/{election_id}/open-nominations", headers=admin)
    closed = await client.post(f"{BASE}/{election_id}/close-nominations", headers=admin)
    assert closed.status_code == 200
    response = await client.post(f"{BASE}/{election_id}/open-voting", headers=admin)
    assert response.status_code == 409
    assert "approved candidates" in response.json()["detail"]


@pytest.mark.integration
async def test_cancel_then_cancel_again_409(client, db_session, admin_user):
    admin = await _admin_headers(client)
    election_id = await _create(client, admin)
    first = await client.post(f"{BASE}/{election_id}/cancel", headers=admin)
    assert first.status_code == 200 and first.json()["status"] == "cancelled"
    again = await client.post(f"{BASE}/{election_id}/cancel", headers=admin)
    assert again.status_code == 409


@pytest.mark.integration
async def test_decide_missing_nomination_and_complaint_404(client, db_session, admin_user):
    admin = await _admin_headers(client)
    nom = await client.post(f"{BASE}/nominations/999/decide", json={"approved": True}, headers=admin)
    assert nom.status_code == 404 and nom.json()["detail"] == "Nomination not found."
    comp = await client.post(
        f"{BASE}/complaints/999/decide", json={"status": "resolved", "resolution": "x"}, headers=admin
    )
    assert comp.status_code == 404 and comp.json()["detail"] == "Complaint not found."


# --------------------------------------------------------------------------- member


@pytest.mark.integration
async def test_self_nominate_guards(client, db_session, admin_user):
    admin = await _admin_headers(client)
    member = await _make_member(db_session, 1)
    honorary = await _make_member(db_session, 2, member_class=MEMBER_CLASS_HONORARY_ASSOCIATE)
    election_id = await _create(client, admin)
    url = f"{BASE}/{election_id}/nominations"
    body = {"post_key": "president"}

    not_open = await client.post(url, json=body, headers=_member_headers(member))
    assert not_open.status_code == 409 and "not open" in not_open.json()["detail"]

    await client.post(f"{BASE}/{election_id}/open-nominations", headers=admin)
    ineligible = await client.post(url, json=body, headers=_member_headers(honorary))
    assert ineligible.status_code == 403
    bad_post = await client.post(url, json={"post_key": "king"}, headers=_member_headers(member))
    assert bad_post.status_code == 422 and "Unknown post key" in bad_post.json()["detail"]
    ok = await client.post(url, json=body, headers=_member_headers(member))
    assert ok.status_code == 201 and ok.json()["status"] == "pending"
    dup = await client.post(url, json=body, headers=_member_headers(member))
    assert dup.status_code == 409 and "Already nominated" in dup.json()["detail"]


@pytest.mark.integration
async def test_self_nominate_outside_window_409(client, db_session, admin_user):
    admin = await _admin_headers(client)
    member = await _make_member(db_session, 1)
    election_id = await _create(client, admin, **_windows(nom_offset=5))
    await client.post(f"{BASE}/{election_id}/open-nominations", headers=admin)
    response = await client.post(
        f"{BASE}/{election_id}/nominations", json={"post_key": "president"}, headers=_member_headers(member)
    )
    assert response.status_code == 409
    assert "Outside the nomination window" in response.json()["detail"]


@pytest.mark.integration
async def test_full_lifecycle_vote_tabulate_confirm_and_pdf(client, db_session, admin_user):
    # Arrange
    admin = await _admin_headers(client)
    alice = await _make_member(db_session, 1)
    bob = await _make_member(db_session, 2)
    honorary = await _make_member(db_session, 3, member_class=MEMBER_CLASS_HONORARY_ASSOCIATE)
    election_id = await _create(client, admin)
    await client.post(f"{BASE}/{election_id}/open-nominations", headers=admin)
    pending_view = await client.get(f"{BASE}/{election_id}/me", headers=_member_headers(alice))
    assert pending_view.json()["eligibility_source"] == "live"
    nominate = await client.post(
        f"{BASE}/{election_id}/nominations",
        json={"post_key": "president", "statement": "Vote me"},
        headers=_member_headers(alice),
    )
    nom_id = nominate.json()["id"]
    rival = await client.post(
        f"{BASE}/{election_id}/nominations", json={"post_key": "president"}, headers=_member_headers(bob)
    )
    decided = await client.post(f"{BASE}/nominations/{nom_id}/decide", json={"approved": True}, headers=admin)
    assert decided.status_code == 200 and decided.json()["status"] == "approved"
    rejected = await client.post(
        f"{BASE}/nominations/{rival.json()['id']}/decide", json={"approved": False}, headers=admin
    )
    assert rejected.json()["status"] == "rejected"
    closed = await client.post(f"{BASE}/{election_id}/close-nominations", headers=admin)
    assert closed.json()["eligible_voters"] == 2
    late = await client.post(f"{BASE}/nominations/{nom_id}/decide", json={"approved": False}, headers=admin)
    assert late.status_code == 409

    early_vote = await client.post(
        f"{BASE}/{election_id}/vote", json={"post_key": "president", "nomination_id": nom_id},
        headers=_member_headers(bob),
    )
    assert early_vote.status_code == 409 and "Voting is not open" in early_vote.json()["detail"]
    opened = await client.post(f"{BASE}/{election_id}/open-voting", headers=admin)
    assert opened.json()["status"] == "voting"

    # Act: ballots
    vote_url = f"{BASE}/{election_id}/vote"
    ballot = {"post_key": "president", "nomination_id": nom_id}
    bad_post = await client.post(vote_url, json={**ballot, "post_key": "king"}, headers=_member_headers(bob))
    no_snapshot = await client.post(vote_url, json=ballot, headers=_member_headers(honorary))
    wrong_cand = await client.post(
        vote_url, json={**ballot, "nomination_id": rival.json()["id"]}, headers=_member_headers(bob)
    )
    cast = await client.post(vote_url, json=ballot, headers=_member_headers(bob))
    double = await client.post(vote_url, json=ballot, headers=_member_headers(bob))

    # Assert: ballots
    assert bad_post.status_code == 422
    assert no_snapshot.status_code == 403 and "frozen snapshot" in no_snapshot.json()["detail"]
    assert wrong_cand.status_code == 404 and "Candidate not found" in wrong_cand.json()["detail"]
    assert cast.status_code == 200 and cast.json() == {"voted": True, "post_key": "president"}
    assert double.status_code == 409 and "already voted" in double.json()["detail"]

    voting_view = (await client.get(f"{BASE}/{election_id}/me", headers=_member_headers(bob))).json()
    assert voting_view["eligibility_source"] == "snapshot" and voting_view["eligible"] is True
    assert voting_view["voted_posts"] == ["president"] and voting_view["results"] is None
    assert voting_view["candidates"][0]["candidates"][0]["nomination_id"] == nom_id
    honorary_view = (await client.get(f"{BASE}/{election_id}/me", headers=_member_headers(honorary))).json()
    assert honorary_view["eligible"] is False

    # Complaint filed and decided
    complaint = await client.post(
        f"{BASE}/{election_id}/complaints",
        json={"against": "Member 1", "subject": "Irregular", "details": "Details here"},
        headers=_member_headers(bob),
    )
    assert complaint.status_code == 201 and complaint.json()["status"] == "submitted"
    cid = complaint.json()["id"]
    decide = await client.post(
        f"{BASE}/complaints/{cid}/decide", json={"status": "resolved", "resolution": " Looked into "},
        headers=admin,
    )
    assert decide.status_code == 200 and decide.json()["status"] == "resolved"
    redecide = await client.post(
        f"{BASE}/complaints/{cid}/decide", json={"status": "rejected", "resolution": "x"}, headers=admin
    )
    assert redecide.status_code == 409

    tab = await client.post(f"{BASE}/{election_id}/tabulate", headers=admin)
    assert tab.status_code == 200 and tab.json()["eligible_voters"] == 2
    detail = (await client.get(f"{BASE}/{election_id}/admin", headers=admin)).json()
    assert detail["counts"]["president"]["votes_total"] == 1
    assert {n["member_name"] for n in detail["nominations"]} == {"Member 1", "Member 2"}
    assert detail["complaints"][0]["resolution"] == "Looked into"
    pdf = await client.get(f"{BASE}/{election_id}/result-sheet.pdf", headers=admin)
    assert pdf.status_code == 200 and pdf.headers["content-type"] == "application/pdf"
    results_view = (await client.get(f"{BASE}/{election_id}/me", headers=_member_headers(alice))).json()
    assert results_view["results"][0]["candidates"][0]["votes"] == 1

    confirm = await client.post(f"{BASE}/{election_id}/confirm", headers=admin)
    assert confirm.status_code == 200 and confirm.json()["status"] == "confirmed"
    terms = (await db_session.execute(select(CommitteeTerm))).scalars().all()
    assert [(t.post_key, t.member_id) for t in terms] == [("president", alice.id)]
    confirmed_pdf = await client.get(f"{BASE}/{election_id}/result-sheet.pdf", headers=admin)
    assert confirmed_pdf.status_code == 200 and confirmed_pdf.content.startswith(b"%PDF")
    cancel = await client.post(f"{BASE}/{election_id}/cancel", headers=admin)
    assert cancel.status_code == 409


@pytest.mark.integration
async def test_confirm_with_no_votes_fills_no_post(client, db_session, admin_user):
    admin = await _admin_headers(client)
    alice = await _make_member(db_session, 1)
    election_id = await _create(client, admin)
    await client.post(f"{BASE}/{election_id}/open-nominations", headers=admin)
    nom = await client.post(
        f"{BASE}/{election_id}/nominations", json={"post_key": "treasurer"}, headers=_member_headers(alice)
    )
    await client.post(f"{BASE}/nominations/{nom.json()['id']}/decide", json={"approved": True}, headers=admin)
    await client.post(f"{BASE}/{election_id}/close-nominations", headers=admin)
    await client.post(f"{BASE}/{election_id}/open-voting", headers=admin)
    await client.post(f"{BASE}/{election_id}/tabulate", headers=admin)
    confirm = await client.post(f"{BASE}/{election_id}/confirm", headers=admin)
    assert confirm.status_code == 200
    assert (await db_session.execute(select(CommitteeTerm))).scalars().all() == []


@pytest.mark.integration
async def test_vote_outside_voting_window_409(client, db_session, admin_user):
    admin = await _admin_headers(client)
    alice = await _make_member(db_session, 1)
    election_id = await _create(client, admin, **_windows(vote_offset=3))
    await client.post(f"{BASE}/{election_id}/open-nominations", headers=admin)
    nom = await client.post(
        f"{BASE}/{election_id}/nominations", json={"post_key": "president"}, headers=_member_headers(alice)
    )
    await client.post(f"{BASE}/nominations/{nom.json()['id']}/decide", json={"approved": True}, headers=admin)
    await client.post(f"{BASE}/{election_id}/close-nominations", headers=admin)
    await client.post(f"{BASE}/{election_id}/open-voting", headers=admin)
    response = await client.post(
        f"{BASE}/{election_id}/vote", json={"post_key": "president", "nomination_id": nom.json()["id"]},
        headers=_member_headers(alice),
    )
    assert response.status_code == 409
    assert "Outside the voting window" in response.json()["detail"]
