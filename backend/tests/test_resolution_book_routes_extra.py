"""Resolution Book: covers the remaining route helpers not reached by the
other resolution-book suites (the audit+notice helper and the recording
file-type fallback)."""

import pytest
from sqlalchemy import select

from app.api.routes import resolution_book as rb_routes
from app.models.audit_log import AuditLog
from app.models.notice import Notice
from app.models.resolution_book import Meeting, MeetingRecording
from tests.test_meetings_quorum import _admin_headers, _meeting_payload

pytestmark = pytest.mark.asyncio


async def _create_meeting(client, headers) -> dict:
    response = await client.post(
        "/api/resolution-book/meetings",
        json=_meeting_payload([], 0),
        headers=headers,
    )
    assert response.status_code == 201, response.text
    return response.json()


@pytest.mark.integration
async def test_audit_and_notice_records_audit_and_publishes_notice(
    client, db_session, admin_user
):
    # Arrange
    headers = await _admin_headers(client)
    created = await _create_meeting(client, headers)
    meeting = await db_session.get(Meeting, created["id"])

    # Act
    await rb_routes._audit_and_notice(
        db_session, admin_user, meeting, "meeting_test", "বিস্তারিত",
        notify=True, notice_body="নোটিশ", title="সভার নোটিশ",
    )
    await db_session.commit()

    # Assert
    actions = set(await db_session.scalars(select(AuditLog.action)))
    titles = set(await db_session.scalars(select(Notice.title)))
    assert "meeting_test" in actions
    assert "সভার নোটিশ" in titles


@pytest.mark.integration
async def test_audit_and_notice_without_notify_skips_notice(
    client, db_session, admin_user
):
    # Arrange
    headers = await _admin_headers(client)
    created = await _create_meeting(client, headers)
    meeting = await db_session.get(Meeting, created["id"])
    before = len((await db_session.scalars(select(Notice))).all())

    # Act
    await rb_routes._audit_and_notice(
        db_session, admin_user, meeting, "meeting_quiet", "x", notify=False
    )
    await db_session.commit()

    # Assert
    after = len((await db_session.scalars(select(Notice))).all())
    assert after == before


@pytest.mark.integration
async def test_upload_recording_unknown_type_falls_back_to_chat_log(
    client, db_session, admin_user, monkeypatch
):
    # Arrange
    headers = await _admin_headers(client)
    created = await _create_meeting(client, headers)

    async def fake_save(upload, meeting_no):
        return ("rb/fake.bin", "fake.bin", 4, "mystery")

    monkeypatch.setattr(rb_routes, "_save_recording", fake_save)

    # Act
    response = await client.post(
        f"/api/resolution-book/meetings/{created['id']}/recordings",
        files={"file": ("fake.bin", b"abcd", "application/octet-stream")},
        headers=headers,
    )

    # Assert
    assert response.status_code == 201, response.text
    recording = (await db_session.scalars(select(MeetingRecording))).one()
    assert recording.file_type == rb_routes.RECORDING_CHAT_LOG
