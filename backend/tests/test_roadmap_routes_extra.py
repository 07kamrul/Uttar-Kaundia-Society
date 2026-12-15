"""Extra roadmap route coverage: error paths (unknown timeframe/item, future
completion date, bad reorder, empty archive), update/move branches, status
no-ops, done-on-create notices, archive listing and the PDF export."""

from datetime import date, timedelta

import pytest
from sqlalchemy import select as sa_select

from app.core.security import create_access_token, hash_password
from app.models.admin import AdminRole, AdminUser
from app.models.notice import Notice

pytestmark = [pytest.mark.asyncio, pytest.mark.integration]


async def _admin_headers(db_session) -> dict:
    admin = AdminUser(
        email="roadmap-extra@x.com",
        password_hash=hash_password("pass12345"),
        name="Committee",
        role=AdminRole.EXECUTIVE_COMMITTEE,
    )
    db_session.add(admin)
    await db_session.commit()
    await db_session.refresh(admin)
    return {"Authorization": f"Bearer {create_access_token(str(admin.id), admin.role.value)}"}


async def _tfs(client, headers) -> dict:
    response = await client.get("/api/roadmap", headers=headers)
    assert response.status_code == 200
    return {tf["key"]: tf for tf in response.json()["timeframes"]}


async def _create(client, headers, tf_id, text, **extra) -> dict:
    response = await client.post(
        "/api/admin/roadmap/items", json={"timeframe_id": tf_id, "text": text, **extra}, headers=headers
    )
    assert response.status_code == 201, response.text
    return response.json()


def _items(body, key) -> list:
    return next(tf for tf in body["timeframes"] if tf["key"] == key)["items"]


async def test_create_rejects_unknown_timeframe(client, db_session):
    # Arrange
    headers = await _admin_headers(db_session)
    # Act
    response = await client.post(
        "/api/admin/roadmap/items", json={"timeframe_id": 9999, "text": "x"}, headers=headers
    )
    # Assert
    assert response.status_code == 400
    assert response.json()["detail"] == "Unknown roadmap timeframe."


async def test_create_done_item_sets_completed_and_publishes_notice(client, db_session):
    headers = await _admin_headers(db_session)
    tfs = await _tfs(client, headers)

    body = await _create(client, headers, tfs["short"]["id"], "রাস্তা মেরামত", status="done", notify=True)

    item = _items(body, "short")[0]
    assert item["status"] == "done" and item["completed_at"] is not None
    notices = (await db_session.execute(sa_select(Notice))).scalars().all()
    assert len(notices) == 1


async def test_second_item_gets_next_sort_order(client, db_session):
    headers = await _admin_headers(db_session)
    tfs = await _tfs(client, headers)
    await _create(client, headers, tfs["short"]["id"], "a", notify=False)

    body = await _create(client, headers, tfs["short"]["id"], "b", notify=False)

    assert [i["text"] for i in _items(body, "short")] == ["a", "b"]


async def test_update_unknown_item_returns_404(client, db_session):
    headers = await _admin_headers(db_session)

    response = await client.put("/api/admin/roadmap/items/9999", json={"text": "x"}, headers=headers)

    assert response.status_code == 404
    assert response.json()["detail"] == "Roadmap item not found."


async def test_update_moves_item_and_changes_fields(client, db_session):
    headers = await _admin_headers(db_session)
    tfs = await _tfs(client, headers)
    body = await _create(client, headers, tfs["short"]["id"], "পুরনো", notify=False)
    item_id = _items(body, "short")[0]["id"]
    long_text = "ক" * 100

    response = await client.put(
        f"/api/admin/roadmap/items/{item_id}",
        json={
            "timeframe_id": tfs["long"]["id"],
            "text": long_text,
            "owner": "সভাপতি",
            "note": "নোট",
            "target_date": "2027-01-01",
        },
        headers=headers,
    )

    assert response.status_code == 200
    moved = _items(response.json(), "long")[0]
    assert moved["text"] == long_text and moved["owner"] == "সভাপতি" and moved["note"] == "নোট"
    assert _items(response.json(), "short") == []


async def test_update_without_changes_returns_roadmap(client, db_session):
    headers = await _admin_headers(db_session)
    tfs = await _tfs(client, headers)
    body = await _create(client, headers, tfs["short"]["id"], "same", notify=False)
    item_id = _items(body, "short")[0]["id"]

    response = await client.put(f"/api/admin/roadmap/items/{item_id}", json={"text": "same"}, headers=headers)

    assert response.status_code == 200
    assert _items(response.json(), "short")[0]["text"] == "same"


async def test_status_rejects_future_completion_date(client, db_session):
    headers = await _admin_headers(db_session)
    tfs = await _tfs(client, headers)
    body = await _create(client, headers, tfs["short"]["id"], "x", notify=False)
    item_id = _items(body, "short")[0]["id"]
    future = (date.today() + timedelta(days=5)).isoformat()

    response = await client.post(
        f"/api/admin/roadmap/items/{item_id}/status",
        json={"status": "done", "completed_at": future},
        headers=headers,
    )

    assert response.status_code == 400
    assert response.json()["detail"] == "Completion date cannot be in the future."


async def test_status_same_value_is_noop_and_done_publishes_notice(client, db_session):
    headers = await _admin_headers(db_session)
    tfs = await _tfs(client, headers)
    body = await _create(client, headers, tfs["short"]["id"], "x", notify=False)
    item_id = _items(body, "short")[0]["id"]
    url = f"/api/admin/roadmap/items/{item_id}/status"

    noop = await client.post(url, json={"status": "planned"}, headers=headers)
    done = await client.post(url, json={"status": "done", "notify": True}, headers=headers)
    back = await client.post(url, json={"status": "in_progress"}, headers=headers)

    assert noop.status_code == 200 and _items(noop.json(), "short")[0]["status"] == "planned"
    assert done.status_code == 200 and _items(done.json(), "short")[0]["completed_at"] is not None
    assert back.status_code == 200 and _items(back.json(), "short")[0]["completed_at"] is None
    assert len((await db_session.execute(sa_select(Notice))).scalars().all()) == 1


async def test_delete_soft_deletes_item(client, db_session):
    headers = await _admin_headers(db_session)
    tfs = await _tfs(client, headers)
    body = await _create(client, headers, tfs["short"]["id"], "x", notify=False)
    item_id = _items(body, "short")[0]["id"]

    response = await client.delete(f"/api/admin/roadmap/items/{item_id}", headers=headers)
    again = await client.delete(f"/api/admin/roadmap/items/{item_id}", headers=headers)

    assert response.status_code == 200 and _items(response.json(), "short") == []
    assert again.status_code == 404


async def test_reorder_rejects_incomplete_list_and_accepts_full(client, db_session):
    headers = await _admin_headers(db_session)
    tfs = await _tfs(client, headers)
    tf_id = tfs["mid"]["id"]
    await _create(client, headers, tf_id, "a", notify=False)
    body = await _create(client, headers, tf_id, "b", notify=False)
    a_id, b_id = (i["id"] for i in _items(body, "mid"))

    bad = await client.post(
        "/api/admin/roadmap/reorder", json={"timeframe_id": tf_id, "item_ids": [a_id, a_id]}, headers=headers
    )
    good = await client.post(
        "/api/admin/roadmap/reorder", json={"timeframe_id": tf_id, "item_ids": [b_id, a_id]}, headers=headers
    )

    assert bad.status_code == 400
    assert bad.json()["detail"] == "Reorder must list every active item of the timeframe exactly once."
    assert good.status_code == 200
    assert [i["text"] for i in _items(good.json(), "mid")] == ["b", "a"]


async def test_archive_empty_returns_400(client, db_session):
    headers = await _admin_headers(db_session)

    response = await client.post("/api/admin/roadmap/archive", headers=headers)

    assert response.status_code == 400
    assert response.json()["detail"] == "Nothing to archive."


async def test_archive_only_done_then_list_cycles(client, db_session):
    headers = await _admin_headers(db_session)
    tfs = await _tfs(client, headers)
    await _create(client, headers, tfs["short"]["id"], "done one", status="done", notify=False)
    await _create(client, headers, tfs["short"]["id"], "open one", notify=False)

    archived = await client.post("/api/admin/roadmap/archive?only_done=true", headers=headers)
    listing = await client.get("/api/admin/roadmap/archive", headers=headers)
    current = await client.get("/api/roadmap", headers=headers)

    assert archived.status_code == 200 and archived.json()["archived"] == 1
    assert listing.status_code == 200
    cycles = listing.json()
    assert len(cycles) == 1 and cycles[0]["total"] == 1 and cycles[0]["done"] == 1
    assert [i["text"] for i in _items(current.json(), "short")] == ["open one"]


async def test_export_pdf_returns_attachment(client, db_session):
    headers = await _admin_headers(db_session)
    tfs = await _tfs(client, headers)
    await _create(client, headers, tfs["short"]["id"], "x", status="done", owner="o", note="n", notify=False)

    response = await client.get("/api/roadmap/export.pdf", headers=headers)

    assert response.status_code == 200
    assert response.headers["content-type"] == "application/pdf"
    assert "attachment" in response.headers["content-disposition"]
    assert response.content.startswith(b"%PDF")


async def test_admin_endpoints_require_auth(client):
    response = await client.post("/api/admin/roadmap/archive")

    assert response.status_code == 401
