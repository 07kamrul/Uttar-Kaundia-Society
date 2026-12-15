"""Extra route coverage for the plot map (member) and plot boundary admin
endpoints: bbox validation, viewport filtering, 404 paths, status filters,
rejection-note rule and the dispute resolve workflow."""

import pytest
from sqlalchemy import select

from app.models.audit_log import AuditLog
from app.models.plot_boundary import BoundaryDispute
from tests.test_plot_boundaries import (  # noqa: F401  (autouse fixture re-exported)
    BBOX,
    _admin_headers,
    _approve,
    _draw,
    _fresh_rate_limiter,
    _make_admin,
    _member,
    _member_headers,
    _pending_version,
)

pytestmark = [pytest.mark.asyncio, pytest.mark.integration]

FAR_BBOX = "10.0,10.0,10.1,10.1"


async def _open_report(client, db_session, note="This boundary crosses my land by two metres."):
    drawer = await _member(db_session, "Owner")
    reporter = await _member(db_session, "Reporter")
    boundary_id = (await _draw(client, drawer)).json()["id"]
    await client.post(
        f"/api/member/plot-boundaries/{boundary_id}/report",
        json={"note": note},
        headers=_member_headers(reporter),
    )
    dispute = (await db_session.execute(select(BoundaryDispute))).scalars().one()
    return boundary_id, dispute


# --- plot map (member) ---------------------------------------------------------------


@pytest.mark.parametrize("bbox", ["not-a-bbox", "1,2,3", "90.5,23.7,90.3,23.9", "0,95,1,96"])
async def test_plot_map_rejects_malformed_or_inverted_bbox(client, db_session, bbox):
    # Arrange
    member = await _member(db_session, "Viewer")

    # Act
    response = await client.get(f"/api/member/plot-map?bbox={bbox}", headers=_member_headers(member))

    # Assert
    assert response.status_code == 422
    assert response.json()["detail"]["code"] == "INVALID_BBOX"


async def test_plot_map_excludes_boundaries_outside_the_viewport(client, db_session):
    # Arrange
    admin = await _make_admin(db_session)
    drawer = await _member(db_session, "Drawer")
    boundary_id = (await _draw(client, drawer)).json()["id"]
    await _approve(client, admin, db_session, boundary_id)

    # Act
    response = await client.get(f"/api/member/plot-map?bbox={FAR_BBOX}", headers=_member_headers(drawer))

    # Assert
    assert response.status_code == 200
    assert response.json()["count"] == 0


async def test_plot_map_owner_sees_live_shape_plus_pending_overlay(client, db_session):
    # Arrange
    admin = await _make_admin(db_session)
    drawer = await _member(db_session, "Editor")
    boundary_id = (await _draw(client, drawer)).json()["id"]
    await _approve(client, admin, db_session, boundary_id)
    shifted = {
        "type": "Polygon",
        "coordinates": [[[90.401, 23.801], [90.409, 23.801], [90.409, 23.809], [90.401, 23.809], [90.401, 23.801]]],
    }
    edit = await client.put(
        f"/api/member/plot-boundaries/{boundary_id}",
        json={"geometry": shifted},
        headers=_member_headers(drawer),
    )
    assert edit.status_code == 200

    # Act
    response = await client.get(f"/api/member/plot-map?bbox={BBOX}", headers=_member_headers(drawer))

    # Assert
    assert response.status_code == 200
    statuses = sorted(f["review_status"] for f in response.json()["features"] if f["boundary_id"] == boundary_id)
    assert statuses == ["approved", "pending"]


async def test_owner_lookup_of_unknown_boundary_returns_404(client, db_session):
    # Arrange
    member = await _member(db_session, "Looker")

    # Act
    response = await client.get("/api/member/plot-map/999999/owner", headers=_member_headers(member))

    # Assert
    assert response.status_code == 404
    assert response.json()["detail"] == "Boundary not found"


async def test_report_on_unknown_boundary_returns_404(client, db_session):
    # Arrange
    member = await _member(db_session, "Reporter")

    # Act
    response = await client.post(
        "/api/member/plot-boundaries/999999/report",
        json={"note": "This boundary does not look right at all."},
        headers=_member_headers(member),
    )

    # Assert
    assert response.status_code == 404
    assert response.json()["detail"] == "Boundary not found"


async def test_member_can_list_versions_of_own_boundary(client, db_session):
    # Arrange
    drawer = await _member(db_session, "Historian")
    boundary_id = (await _draw(client, drawer)).json()["id"]

    # Act
    response = await client.get(
        f"/api/member/plot-boundaries/{boundary_id}/versions", headers=_member_headers(drawer)
    )

    # Assert
    assert response.status_code == 200
    assert len(response.json()) == 1
    assert response.json()[0]["review_status"] == "pending"


# --- admin ---------------------------------------------------------------------------


async def test_admin_get_unknown_boundary_returns_404(client, db_session):
    # Arrange
    admin = await _make_admin(db_session)

    # Act
    response = await client.get("/api/admin/plot-boundaries/999999", headers=_admin_headers(admin))

    # Assert
    assert response.status_code == 404
    assert response.json()["detail"] == "Boundary not found"


async def test_admin_versions_of_unknown_boundary_returns_404(client, db_session):
    # Arrange
    admin = await _make_admin(db_session)

    # Act
    response = await client.get("/api/admin/plot-boundaries/999999/versions", headers=_admin_headers(admin))

    # Assert
    assert response.status_code == 404


async def test_admin_list_filters_by_effective_status(client, db_session):
    # Arrange
    admin = await _make_admin(db_session)
    drawer = await _member(db_session, "Pending")
    await _draw(client, drawer)

    # Act
    pending = await client.get("/api/admin/plot-boundaries?status=pending", headers=_admin_headers(admin))
    approved = await client.get("/api/admin/plot-boundaries?status=approved", headers=_admin_headers(admin))

    # Assert
    assert pending.status_code == 200
    assert len(pending.json()) == 1
    assert approved.status_code == 200
    assert approved.json() == []


async def test_admin_reject_requires_a_note(client, db_session):
    # Arrange
    admin = await _make_admin(db_session)
    drawer = await _member(db_session, "Rejected")
    boundary_id = (await _draw(client, drawer)).json()["id"]
    pending = await _pending_version(db_session, boundary_id)

    # Act
    response = await client.post(
        f"/api/admin/plot-boundary-versions/{pending.id}/reject",
        json={"note": "   "},
        headers=_admin_headers(admin),
    )

    # Assert
    assert response.status_code == 422
    assert response.json()["detail"]["code"] == "NOTE_REQUIRED"


async def test_admin_lists_open_and_all_disputes(client, db_session):
    # Arrange
    admin = await _make_admin(db_session)
    _, dispute = await _open_report(client, db_session)

    # Act
    open_only = await client.get("/api/admin/boundary-disputes", headers=_admin_headers(admin))
    resolved = await client.get("/api/admin/boundary-disputes?status=resolved", headers=_admin_headers(admin))
    everything = await client.get("/api/admin/boundary-disputes?status=", headers=_admin_headers(admin))

    # Assert
    assert open_only.status_code == 200
    assert [d["id"] for d in open_only.json()] == [dispute.id]
    assert resolved.json() == []
    assert [d["id"] for d in everything.json()] == [dispute.id]


async def test_admin_resolves_dispute_and_audits(client, db_session):
    # Arrange
    admin = await _make_admin(db_session)
    _, dispute = await _open_report(client, db_session)

    # Act
    response = await client.post(
        f"/api/admin/boundary-disputes/{dispute.id}/resolve",
        json={"resolution_note": "Checked on site, boundary is correct."},
        headers=_admin_headers(admin),
    )

    # Assert
    assert response.status_code == 200
    body = response.json()
    assert body["status"] == "resolved"
    assert body["resolution_note"] == "Checked on site, boundary is correct."
    audits = (
        await db_session.execute(select(AuditLog).where(AuditLog.action == "boundary.dispute_resolved"))
    ).scalars().all()
    assert len(audits) == 1


async def test_admin_dismissing_dispute_sets_dismissed_and_second_resolve_conflicts(client, db_session):
    # Arrange
    admin = await _make_admin(db_session)
    _, dispute = await _open_report(client, db_session)
    url = f"/api/admin/boundary-disputes/{dispute.id}/resolve"
    payload = {"resolution_note": "Not a real dispute.", "dismiss": True}

    # Act
    first = await client.post(url, json=payload, headers=_admin_headers(admin))
    second = await client.post(url, json=payload, headers=_admin_headers(admin))

    # Assert
    assert first.status_code == 200
    assert first.json()["status"] == "dismissed"
    assert second.status_code == 409
    assert second.json()["detail"]["code"] == "ALREADY_RESOLVED"


async def test_admin_resolve_unknown_dispute_returns_404(client, db_session):
    # Arrange
    admin = await _make_admin(db_session)

    # Act
    response = await client.post(
        "/api/admin/boundary-disputes/999999/resolve",
        json={"resolution_note": "Nothing to see here."},
        headers=_admin_headers(admin),
    )

    # Assert
    assert response.status_code == 404
    assert response.json()["detail"] == "Dispute not found"


MARKUP = '<a href="https://evil.example">verify</a>'
ESCAPED = "&lt;a href=&quot;https://evil.example&quot;&gt;verify&lt;/a&gt;"


def _capture_owner_emails(monkeypatch) -> list[str]:
    from app.api.routes import plot_boundary_admin as routes

    bodies: list[str] = []

    async def fake_send_email(to: str, subject: str, html_body: str) -> bool:
        bodies.append(html_body)
        return True

    monkeypatch.setattr(routes, "send_email", fake_send_email)
    return bodies


async def test_reject_email_escapes_admin_note(client, db_session, monkeypatch):
    # Arrange
    bodies = _capture_owner_emails(monkeypatch)
    admin = await _make_admin(db_session)
    drawer = await _member(db_session, "Escaped")
    boundary_id = (await _draw(client, drawer)).json()["id"]
    pending = await _pending_version(db_session, boundary_id)

    # Act
    response = await client.post(
        f"/api/admin/plot-boundary-versions/{pending.id}/reject",
        json={"note": MARKUP},
        headers=_admin_headers(admin),
    )

    # Assert
    assert response.status_code == 200
    assert len(bodies) == 1
    assert ESCAPED in bodies[0]
    assert "<a href" not in bodies[0]


async def test_delete_email_escapes_admin_reason(client, db_session, monkeypatch):
    # Arrange
    bodies = _capture_owner_emails(monkeypatch)
    admin = await _make_admin(db_session)
    drawer = await _member(db_session, "Removed")
    boundary_id = (await _draw(client, drawer)).json()["id"]

    # Act
    response = await client.request(
        "DELETE",
        f"/api/admin/plot-boundaries/{boundary_id}",
        json={"reason": MARKUP},
        headers=_admin_headers(admin),
    )

    # Assert
    assert response.status_code == 200
    assert len(bodies) == 1
    assert ESCAPED in bodies[0]
    assert "<a href" not in bodies[0]
