"""Extra route coverage for app/api/routes/committee_registry.py.

Covers the read endpoints (overview, post history, vacancy list with SLA),
term CRUD error paths, and the full resignation / removal / decision
workflow including its 404/403/409/422 guards and member emails.
"""

from datetime import datetime, timedelta, timezone

import pytest
from httpx import AsyncClient

from app.api.routes import committee_registry as registry_routes
from app.core.security import create_access_token
from app.models.member import MEMBER_CLASS_GENERAL, Member, MemberStatus

pytestmark = [pytest.mark.asyncio, pytest.mark.integration]

TODAY = datetime.now(timezone.utc).date()
BASE = "/api/committee-registry"


def _member_headers(member: Member) -> dict:
    return {"Authorization": f"Bearer {create_access_token(str(member.id), 'member')}"}


async def _admin_headers(client: AsyncClient) -> dict:
    response = await client.post(
        "/api/admin/login", json={"email": "admin@example.com", "password": "adminpass123"}
    )
    assert response.status_code == 200
    return {"Authorization": f"Bearer {response.json()['access_token']}"}


async def _make_member(db_session, n: int, **kw) -> Member:
    member = Member(
        status=MemberStatus.APPROVED,
        full_name=f"Member {n}",
        father_or_husband="Father",
        mother="Mother",
        dob="1990-01-01",
        nationality="Bangladeshi",
        occupation="Job",
        nid=f"98765432100{n}",
        mobile=f"0175829043{n}",
        gender="পুরুষ",
        email=kw.pop("email", f"reg{n}@example.com"),
        admission_fee="500",
        subscription="100",
        receipt_no=f"RX-{n}",
        payment_method="Cash",
        submission_date="2026-01-01",
        member_class=MEMBER_CLASS_GENERAL,
        **kw,
    )
    db_session.add(member)
    await db_session.commit()
    await db_session.refresh(member)
    return member


@pytest.fixture
def sent_emails(monkeypatch) -> list:
    calls: list = []

    async def fake_send_with_retries(factory, *args, **kwargs):
        calls.append(factory)
        return True

    monkeypatch.setattr(registry_routes, "send_with_retries", fake_send_with_retries)
    return calls


async def _create_term(client, admin, post_key, member_id, **extra) -> dict:
    payload = {"post_key": post_key, "member_id": member_id, "term_start": str(TODAY), **extra}
    response = await client.post(f"{BASE}/terms", json=payload, headers=admin)
    assert response.status_code == 201, response.text
    return response.json()


async def _file_resignation(client, admin, post_key, member_id) -> dict:
    response = await client.post(
        f"{BASE}/posts/{post_key}/resignation", json={"member_id": member_id}, headers=admin
    )
    assert response.status_code == 201, response.text
    return response.json()


# ---------------------------------------------------------------------------
# Unit
# ---------------------------------------------------------------------------


@pytest.mark.unit
async def test_member_briefs_returns_empty_dict_for_no_ids(db_session):
    # Act
    result = await registry_routes._member_briefs(db_session, [None, None])

    # Assert
    assert result == {}


@pytest.mark.unit
async def test_member_brief_returns_none_for_missing_or_absent_member(db_session):
    # Act / Assert
    assert await registry_routes._member_brief(db_session, None) is None
    assert await registry_routes._member_brief(db_session, 999_999) is None


# ---------------------------------------------------------------------------
# Reads
# ---------------------------------------------------------------------------


async def test_overview_flags_caretaker_as_routine_work_only_and_lists_open_vacancy(
    client: AsyncClient, db_session, admin_user
):
    # Arrange
    admin = await _admin_headers(client)
    member = await _make_member(db_session, 1)
    await _create_term(client, admin, "president", member.id, is_caretaker=True, notes="interim")
    await _file_resignation(client, admin, "president", member.id)

    # Act
    response = await client.get(BASE, headers=_member_headers(member))

    # Assert
    assert response.status_code == 200
    body = response.json()
    president = next(p for p in body["posts"] if p["key"] == "president")
    assert president["status"] == "caretaker"
    assert president["routine_work_only"] is True
    assert president["warning"] is None
    assert president["open_vacancy"] is True
    assert body["open_vacancies"][0]["member"]["id"] == member.id


async def test_overview_requires_authentication(client: AsyncClient):
    # Act
    response = await client.get(BASE)

    # Assert
    assert response.status_code == 401


async def test_post_history_lists_terms_with_holder(client: AsyncClient, db_session, admin_user):
    # Arrange
    admin = await _admin_headers(client)
    first = await _make_member(db_session, 1)
    second = await _make_member(db_session, 2)
    old = await _create_term(client, admin, "treasurer", first.id)
    new = await _create_term(client, admin, "treasurer", second.id)

    # Act
    response = await client.get(f"{BASE}/posts/treasurer/history", headers=admin)

    # Assert
    assert response.status_code == 200
    body = response.json()
    assert body["post_key"] == "treasurer"
    ids = {item["id"]: item for item in body["items"]}
    assert ids[old["id"]]["replaced_by_term_id"] == new["id"]
    assert ids[new["id"]]["holder"]["id"] == second.id


async def test_post_history_rejects_unknown_post_key(client: AsyncClient, admin_user):
    # Arrange
    admin = await _admin_headers(client)

    # Act
    response = await client.get(f"{BASE}/posts/emperor/history", headers=admin)

    # Assert
    assert response.status_code == 422
    assert "Unknown post key" in response.json()["detail"]


async def test_list_vacancies_includes_response_sla_for_removal_cases(
    client: AsyncClient, db_session, admin_user, sent_emails
):
    # Arrange
    admin = await _admin_headers(client)
    member = await _make_member(db_session, 1)
    await _create_term(client, admin, "president", member.id)
    vacancy = await _file_resignation(client, admin, "president", member.id)
    notice = await client.post(
        f"{BASE}/vacancies/{vacancy['id']}/removal-notice",
        json={"investigation_note": "  documented findings  "},
        headers=admin,
    )
    assert notice.status_code == 200

    # Act
    response = await client.get(f"{BASE}/vacancies", headers=admin)

    # Assert
    assert response.status_code == 200
    body = response.json()
    assert body["total"] == 1
    item = body["items"][0]
    assert item["vacancy_type"] == "removal"
    assert item["investigation_note"] == "documented findings"
    assert "response_sla" in item


async def test_list_vacancies_forbidden_for_member(client: AsyncClient, db_session):
    # Arrange
    member = await _make_member(db_session, 1)

    # Act
    response = await client.get(f"{BASE}/vacancies", headers=_member_headers(member))

    # Assert
    assert response.status_code in (401, 403)


# ---------------------------------------------------------------------------
# Term CRUD
# ---------------------------------------------------------------------------


async def test_create_term_rejects_unknown_post(client: AsyncClient, db_session, admin_user):
    # Arrange
    admin = await _admin_headers(client)
    member = await _make_member(db_session, 1)

    # Act
    response = await client.post(
        f"{BASE}/terms",
        json={"post_key": "emperor", "member_id": member.id, "term_start": str(TODAY)},
        headers=admin,
    )

    # Assert
    assert response.status_code == 422
    assert "Unknown post key" in response.json()["detail"]


async def test_create_term_returns_404_for_missing_member(client: AsyncClient, admin_user):
    # Arrange
    admin = await _admin_headers(client)

    # Act
    response = await client.post(
        f"{BASE}/terms",
        json={"post_key": "president", "member_id": 424242, "term_start": str(TODAY)},
        headers=admin,
    )

    # Assert
    assert response.status_code == 404
    assert response.json()["detail"] == "Member not found."


async def test_create_term_honours_explicit_term_end(client: AsyncClient, db_session, admin_user):
    # Arrange
    admin = await _admin_headers(client)
    member = await _make_member(db_session, 1)
    end = TODAY + timedelta(days=30)

    # Act
    body = await _create_term(client, admin, "president", member.id, term_end=str(end))

    # Assert
    assert body["term_end"] == str(end)


async def test_multi_seat_post_supersedes_only_when_all_seats_filled(
    client: AsyncClient, db_session, admin_user
):
    # Arrange
    admin = await _admin_headers(client)
    members = [await _make_member(db_session, n) for n in (1, 2, 3)]

    # Act
    first = await _create_term(client, admin, "executive_member", members[0].id)
    await _create_term(client, admin, "executive_member", members[1].id)
    await _create_term(client, admin, "executive_member", members[2].id)
    history = (await client.get(f"{BASE}/posts/executive_member/history", headers=admin)).json()

    # Assert
    replaced = [i for i in history["items"] if i["replaced_by_term_id"] is not None]
    assert len(replaced) == 1
    assert replaced[0]["id"] == first["id"] or replaced[0]["member_id"] in (
        members[0].id,
        members[1].id,
    )


async def test_update_term_changes_notes_and_caretaker(client: AsyncClient, db_session, admin_user):
    # Arrange
    admin = await _admin_headers(client)
    member = await _make_member(db_session, 1)
    term = await _create_term(client, admin, "president", member.id)

    # Act
    response = await client.put(
        f"{BASE}/terms/{term['id']}",
        json={"notes": "updated", "is_caretaker": True},
        headers=admin,
    )

    # Assert
    assert response.status_code == 200
    body = response.json()
    assert body["notes"] == "updated"
    assert body["is_caretaker"] is True
    assert body["status"] == "caretaker"


async def test_update_term_returns_404_for_missing_term(client: AsyncClient, admin_user):
    # Arrange
    admin = await _admin_headers(client)

    # Act
    response = await client.put(f"{BASE}/terms/99999", json={"notes": "x"}, headers=admin)

    # Assert
    assert response.status_code == 404
    assert response.json()["detail"] == "Term not found."


# ---------------------------------------------------------------------------
# Resignation
# ---------------------------------------------------------------------------


async def test_member_can_self_file_resignation(client: AsyncClient, db_session, admin_user):
    # Arrange
    admin = await _admin_headers(client)
    member = await _make_member(db_session, 1)
    await _create_term(client, admin, "president", member.id)

    # Act
    response = await client.post(
        f"{BASE}/posts/president/resignation",
        json={"note": "personal reasons"},
        headers=_member_headers(member),
    )

    # Assert
    assert response.status_code == 201
    body = response.json()
    assert body["status"] == "pending_acknowledgement"
    assert body["vacancy_type"] == "resignation"
    assert body["member_id"] == member.id
    assert body["note"] == "personal reasons"


async def test_admin_resignation_requires_member_id(client: AsyncClient, admin_user):
    # Arrange
    admin = await _admin_headers(client)

    # Act
    response = await client.post(f"{BASE}/posts/president/resignation", json={}, headers=admin)

    # Assert
    assert response.status_code == 422
    assert "member_id" in response.json()["detail"]


async def test_resignation_returns_404_when_member_does_not_hold_post(
    client: AsyncClient, db_session
):
    # Arrange
    member = await _make_member(db_session, 1)

    # Act
    response = await client.post(
        f"{BASE}/posts/president/resignation", json={}, headers=_member_headers(member)
    )

    # Assert
    assert response.status_code == 404
    assert "does not hold this post" in response.json()["detail"]


async def test_resignation_rejects_unknown_post(client: AsyncClient, db_session):
    # Arrange
    member = await _make_member(db_session, 1)

    # Act
    response = await client.post(
        f"{BASE}/posts/emperor/resignation", json={}, headers=_member_headers(member)
    )

    # Assert
    assert response.status_code == 422


# ---------------------------------------------------------------------------
# Vacancy workflow guards
# ---------------------------------------------------------------------------


async def test_acknowledge_missing_vacancy_returns_404(client: AsyncClient, admin_user):
    # Arrange
    admin = await _admin_headers(client)

    # Act
    response = await client.post(f"{BASE}/vacancies/9999/acknowledge", headers=admin)

    # Assert
    assert response.status_code == 404
    assert response.json()["detail"] == "Vacancy not found."


async def test_removal_notice_emails_member_and_blocks_reissue(
    client: AsyncClient, db_session, admin_user, sent_emails
):
    # Arrange
    admin = await _admin_headers(client)
    member = await _make_member(db_session, 1)
    await _create_term(client, admin, "president", member.id)
    vacancy = await _file_resignation(client, admin, "president", member.id)
    url = f"{BASE}/vacancies/{vacancy['id']}/removal-notice"

    # Act
    first = await client.post(url, json={"investigation_note": "findings"}, headers=admin)
    second = await client.post(url, json={"investigation_note": "again"}, headers=admin)

    # Assert
    assert first.status_code == 200
    assert first.json()["status"] == "investigation"
    assert first.json()["response_deadline"] is not None
    assert len(sent_emails) == 1
    assert second.status_code == 409
    assert "already issued" in second.json()["detail"]


async def test_removal_notice_requires_investigation_note(client: AsyncClient, admin_user):
    # Arrange
    admin = await _admin_headers(client)

    # Act
    response = await client.post(
        f"{BASE}/vacancies/1/removal-notice", json={"investigation_note": ""}, headers=admin
    )

    # Assert
    assert response.status_code == 422


async def test_removal_notice_skips_email_when_member_has_no_email(
    client: AsyncClient, db_session, admin_user, sent_emails
):
    # Arrange
    admin = await _admin_headers(client)
    member = await _make_member(db_session, 1, email="")
    await _create_term(client, admin, "president", member.id)
    vacancy = await _file_resignation(client, admin, "president", member.id)

    # Act
    response = await client.post(
        f"{BASE}/vacancies/{vacancy['id']}/removal-notice",
        json={"investigation_note": "findings"},
        headers=admin,
    )

    # Assert
    assert response.status_code == 200
    assert sent_emails == []


async def test_member_response_forbidden_for_other_member(
    client: AsyncClient, db_session, admin_user
):
    # Arrange
    admin = await _admin_headers(client)
    holder = await _make_member(db_session, 1)
    other = await _make_member(db_session, 2)
    await _create_term(client, admin, "president", holder.id)
    vacancy = await _file_resignation(client, admin, "president", holder.id)

    # Act
    response = await client.post(
        f"{BASE}/vacancies/{vacancy['id']}/member-response",
        json={"response": "not me"},
        headers=_member_headers(other),
    )

    # Assert
    assert response.status_code == 403
    assert "Only the accused member" in response.json()["detail"]


async def test_member_response_conflicts_without_open_window(
    client: AsyncClient, db_session, admin_user
):
    # Arrange
    admin = await _admin_headers(client)
    holder = await _make_member(db_session, 1)
    await _create_term(client, admin, "president", holder.id)
    vacancy = await _file_resignation(client, admin, "president", holder.id)

    # Act
    response = await client.post(
        f"{BASE}/vacancies/{vacancy['id']}/member-response",
        json={"response": "early"},
        headers=_member_headers(holder),
    )

    # Assert
    assert response.status_code == 409
    assert "right-to-respond" in response.json()["detail"]


async def test_full_removal_flow_ends_term_and_emails_decision(
    client: AsyncClient, db_session, admin_user, sent_emails
):
    # Arrange
    admin = await _admin_headers(client)
    holder = await _make_member(db_session, 1)
    term = await _create_term(client, admin, "president", holder.id)
    vacancy = await _file_resignation(client, admin, "president", holder.id)
    vid = vacancy["id"]
    await client.post(
        f"{BASE}/vacancies/{vid}/removal-notice",
        json={"investigation_note": "findings"},
        headers=admin,
    )
    responded = await client.post(
        f"{BASE}/vacancies/{vid}/member-response",
        json={"response": "  my defence  "},
        headers=_member_headers(holder),
    )
    assert responded.status_code == 200
    assert responded.json()["member_response"] == "my defence"

    # Act
    decided = await client.post(
        f"{BASE}/vacancies/{vid}/decide",
        json={"decision": "removed", "note": "upheld"},
        headers=admin,
    )

    # Assert
    assert decided.status_code == 200
    body = decided.json()
    assert body["status"] == "decided"
    assert body["decision"] == "removed"
    assert body["decision_note"] == "upheld"
    assert len(sent_emails) == 2
    history = (await client.get(f"{BASE}/posts/president/history", headers=admin)).json()
    ended = next(i for i in history["items"] if i["id"] == term["id"])
    assert ended["term_end"] == str(TODAY)


async def test_acknowledged_resignation_can_be_retained(
    client: AsyncClient, db_session, admin_user, sent_emails
):
    # Arrange
    admin = await _admin_headers(client)
    holder = await _make_member(db_session, 1)
    await _create_term(client, admin, "president", holder.id)
    vacancy = await _file_resignation(client, admin, "president", holder.id)
    ack = await client.post(f"{BASE}/vacancies/{vacancy['id']}/acknowledge", headers=admin)
    assert ack.status_code == 200

    # Act
    response = await client.post(
        f"{BASE}/vacancies/{vacancy['id']}/decide", json={"decision": "retained"}, headers=admin
    )

    # Assert
    assert response.status_code == 200
    assert response.json()["decision"] == "retained"
    assert len(sent_emails) == 1


async def test_decide_conflicts_on_pending_vacancy(client: AsyncClient, db_session, admin_user):
    # Arrange
    admin = await _admin_headers(client)
    holder = await _make_member(db_session, 1)
    await _create_term(client, admin, "president", holder.id)
    vacancy = await _file_resignation(client, admin, "president", holder.id)

    # Act
    response = await client.post(
        f"{BASE}/vacancies/{vacancy['id']}/decide", json={"decision": "removed"}, headers=admin
    )

    # Assert
    assert response.status_code == 409
    assert "can be decided" in response.json()["detail"]


async def test_decide_rejects_invalid_decision_value(client: AsyncClient, admin_user):
    # Arrange
    admin = await _admin_headers(client)

    # Act
    response = await client.post(
        f"{BASE}/vacancies/1/decide", json={"decision": "maybe"}, headers=admin
    )

    # Assert
    assert response.status_code == 422
