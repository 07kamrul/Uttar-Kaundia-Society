"""Resolution Book: extra coverage for list/search filters, atomic-create
validation, meeting and resolution updates, recordings (upload, sniffing,
download), notice publishing, completion/quorum and open-vote choices."""

from datetime import UTC, datetime, timedelta

import pytest
from sqlalchemy import select

from app.api.routes import resolution_book as rb_routes
from app.core.config import get_settings
from app.models.audit_log import AuditLog
from app.models.notice import Notice
from app.models.resolution_book import MeetingRecording
from tests.test_meetings_quorum import _admin_headers, _make_members, _meeting_payload

pytestmark = pytest.mark.asyncio

MP4_BYTES = b"\x00\x00\x00\x18ftypmp42" + b"\x00" * 32
MP3_BYTES = b"ID3\x03\x00\x00" + b"\x00" * 32
PNG_BYTES = b"\x89PNG\r\n\x1a\n" + b"\x00" * 32
JPEG_BYTES = b"\xff\xd8\xff\xe0" + b"\x00" * 32
WAV_BYTES = b"RIFF\x00\x00\x00\x00WAVEfmt " + b"\x00" * 16
WEBP_BYTES = b"RIFF\x00\x00\x00\x00WEBPVP8 " + b"\x00" * 16
CHAT_BYTES = "10:01 সদস্য: শুভ সন্ধ্যা".encode()


@pytest.fixture
def upload_root(tmp_path, monkeypatch):
    monkeypatch.setattr(get_settings(), "upload_dir", str(tmp_path))
    return tmp_path


async def _create(client, headers, members, present=None, **overrides) -> dict:
    present = len(members) if present is None else present
    response = await client.post(
        "/api/resolution-book/meetings",
        json=_meeting_payload(members, present, **overrides),
        headers=headers,
    )
    assert response.status_code == 201, response.text
    return response.json()


def _resolution(**overrides) -> dict:
    return {
        "decision": "রাস্তা সংস্কার",
        "vote_for": 1,
        "vote_against": 0,
        "vote_neutral": 0,
        **overrides,
    }


async def _audit_actions(db_session) -> set[str]:
    return set(await db_session.scalars(select(AuditLog.action)))


# ---------------------------------------------------------------------------
# Reads
# ---------------------------------------------------------------------------


async def test_list_meetings_applies_filters_and_pagination(
    client, db_session, admin_user
):
    admin = await _admin_headers(client)
    await _create(client, admin, [], date="2026-01-10", meeting_type="online")
    await _create(client, admin, [], date="2026-06-10", meeting_type="offline")

    offline = await client.get(
        "/api/resolution-book/meetings?meeting_type=offline", headers=admin
    )
    ranged = await client.get(
        "/api/resolution-book/meetings?date_from=2026-03-01&date_to=2026-12-31",
        headers=admin,
    )
    paged = await client.get(
        "/api/resolution-book/meetings?limit=1&offset=1", headers=admin
    )
    completed = await client.get(
        "/api/resolution-book/meetings?meeting_status=completed", headers=admin
    )

    assert [m["meeting_type"] for m in offline.json()["items"]] == ["offline"]
    assert [m["date"] for m in ranged.json()["items"]] == ["2026-06-10"]
    assert paged.json()["total"] == 2 and len(paged.json()["items"]) == 1
    assert completed.json()["total"] == 2


async def test_list_meetings_rejects_unknown_type_filter(client, admin_user):
    admin = await _admin_headers(client)

    response = await client.get(
        "/api/resolution-book/meetings?meeting_type=bogus", headers=admin
    )

    assert response.status_code == 422


async def test_search_filters_by_meeting_type_and_dates(client, db_session, admin_user):
    admin = await _admin_headers(client)
    await _create(client, admin, [], date="2026-01-10", meeting_type="online")

    response = await client.get(
        "/api/resolution-book/search",
        params={
            "meeting_type": "offline",
            "date_from": "2026-01-01",
            "date_to": "2026-12-31",
        },
        headers=admin,
    )

    assert response.status_code == 200
    assert response.json()["total"] == 0


async def test_meeting_detail_unknown_id_returns_404(client, admin_user):
    admin = await _admin_headers(client)

    detail = await client.get("/api/resolution-book/meetings/9999", headers=admin)
    attendance = await client.get(
        "/api/resolution-book/meetings/9999/attendance", headers=admin
    )

    assert detail.status_code == 404
    assert attendance.status_code == 404


async def test_meeting_detail_names_creator_and_attendance_endpoint(
    client, db_session, admin_user
):
    admin = await _admin_headers(client)
    members = await _make_members(db_session, 2)
    meeting = await _create(client, admin, members)

    detail = await client.get(
        f"/api/resolution-book/meetings/{meeting['id']}", headers=admin
    )
    attendance = await client.get(
        f"/api/resolution-book/meetings/{meeting['id']}/attendance", headers=admin
    )

    assert detail.json()["created_by"] == "Admin"
    assert attendance.status_code == 200
    assert len(attendance.json()["attendance"]) == 2


async def test_export_pdf_unknown_meeting_returns_404(client, admin_user):
    admin = await _admin_headers(client)

    response = await client.get(
        "/api/resolution-book/meetings/9999/export.pdf", headers=admin
    )

    assert response.status_code == 404


async def test_export_pdf_includes_assignee_and_vote_modes(
    client, db_session, admin_user
):
    admin = await _admin_headers(client)
    members = await _make_members(db_session, 2)
    meeting = await _create(
        client,
        admin,
        members,
        time="10:30",
        resolutions=[
            _resolution(
                assigned_to_member_id=members[0].id, vote_mode="open", vote_for=2
            )
        ],
    )

    response = await client.get(
        f"/api/resolution-book/meetings/{meeting['id']}/export.pdf", headers=admin
    )

    assert response.status_code == 200
    assert response.content.startswith(b"%PDF-")
    assert "minutes-" in response.headers["content-disposition"]


# ---------------------------------------------------------------------------
# Atomic create validation
# ---------------------------------------------------------------------------


async def test_create_rejects_unknown_attendance_member(client, admin_user):
    admin = await _admin_headers(client)
    payload = _meeting_payload(
        [], 0, attendance=[{"member_id": 9999, "status": "present"}]
    )

    response = await client.post(
        "/api/resolution-book/meetings", json=payload, headers=admin
    )

    assert response.status_code == 400
    assert response.json()["detail"] == "Unknown member id(s): 9999"


async def test_create_rejects_unknown_chairperson_member(client, admin_user):
    admin = await _admin_headers(client)
    payload = _meeting_payload([], 0, chairperson_member_id=4242)

    response = await client.post(
        "/api/resolution-book/meetings", json=payload, headers=admin
    )

    assert response.status_code == 400
    assert "4242" in response.json()["detail"]


async def test_create_rejects_unknown_resolution_assignee(
    client, db_session, admin_user
):
    admin = await _admin_headers(client)
    members = await _make_members(db_session, 1)
    payload = _meeting_payload(
        members, 1, resolutions=[_resolution(assigned_to_member_id=777)]
    )

    response = await client.post(
        "/api/resolution-book/meetings", json=payload, headers=admin
    )

    assert response.status_code == 400
    assert response.json()["detail"] == "Unknown member id(s): 777"


async def test_create_rejects_tied_done_resolution_without_casting_vote(
    client, db_session, admin_user
):
    admin = await _admin_headers(client)
    members = await _make_members(db_session, 2)
    payload = _meeting_payload(
        members,
        2,
        resolutions=[_resolution(vote_for=1, vote_against=1, status="done")],
    )

    response = await client.post(
        "/api/resolution-book/meetings", json=payload, headers=admin
    )

    assert response.status_code == 409
    assert "casting vote" in response.json()["detail"]


async def test_create_below_quorum_needs_acknowledgement(
    client, db_session, admin_user
):
    admin = await _admin_headers(client)
    members = await _make_members(db_session, 6)

    rejected = await client.post(
        "/api/resolution-book/meetings",
        json=_meeting_payload(members, 2),
        headers=admin,
    )
    acknowledged = await client.post(
        "/api/resolution-book/meetings",
        json=_meeting_payload(members, 2, acknowledge_no_quorum=True),
        headers=admin,
    )

    assert rejected.status_code == 409
    assert "Quorum not met" in rejected.json()["detail"]
    assert acknowledged.status_code == 201, acknowledged.text
    assert acknowledged.json()["quorum_acknowledged"] is True
    assert "meeting.no_quorum_acknowledged" in await _audit_actions(db_session)


async def test_create_with_notify_publishes_notice(client, db_session, admin_user):
    admin = await _admin_headers(client)
    members = await _make_members(db_session, 1)

    await _create(client, admin, members, notify=True, resolutions=[_resolution()])

    notices = (await db_session.execute(select(Notice))).scalars().all()
    assert any("সভা" in n.title for n in notices)


async def test_create_without_resolutions_or_attendance_is_valid(client, admin_user):
    admin = await _admin_headers(client)

    meeting = await _create(client, admin, [], status="scheduled")

    assert meeting["resolutions"] == [] and meeting["attendance"] == []


# ---------------------------------------------------------------------------
# Meeting update
# ---------------------------------------------------------------------------


async def test_update_meeting_unknown_id_returns_404(client, admin_user):
    admin = await _admin_headers(client)

    response = await client.put(
        "/api/resolution-book/meetings/9999", json={"summary": "x"}, headers=admin
    )

    assert response.status_code == 404


async def test_update_meeting_with_no_effective_change_writes_no_audit(
    client, db_session, admin_user
):
    admin = await _admin_headers(client)
    meeting = await _create(client, admin, [])

    response = await client.put(
        f"/api/resolution-book/meetings/{meeting['id']}",
        json={"chairperson": meeting["chairperson"]},
        headers=admin,
    )

    assert response.status_code == 200
    assert "meeting.update" not in await _audit_actions(db_session)


async def test_update_meeting_changes_fields_and_audits(client, db_session, admin_user):
    admin = await _admin_headers(client)
    meeting = await _create(client, admin, [], date="2999-01-01")

    response = await client.put(
        f"/api/resolution-book/meetings/{meeting['id']}",
        json={"summary": "নতুন সারাংশ", "agenda": "নতুন এজেন্ডা"},
        headers=admin,
    )

    assert response.status_code == 200, response.text
    assert response.json()["summary"] == "নতুন সারাংশ"
    assert "meeting.update" in await _audit_actions(db_session)


async def test_update_meeting_past_edit_window_is_logged_as_correction(
    client, db_session, admin_user
):
    admin = await _admin_headers(client)
    meeting = await _create(client, admin, [], date="2025-01-01")

    response = await client.put(
        f"/api/resolution-book/meetings/{meeting['id']}",
        json={"summary": "সংশোধিত"},
        headers=admin,
    )

    assert response.status_code == 200, response.text
    assert "meeting.update_correction" in await _audit_actions(db_session)


async def test_update_next_meeting_date_publishes_notice(
    client, db_session, admin_user
):
    admin = await _admin_headers(client)
    meeting = await _create(client, admin, [], date="2999-01-01")

    response = await client.put(
        f"/api/resolution-book/meetings/{meeting['id']}",
        json={"next_meeting_date": "2999-02-01"},
        headers=admin,
    )

    assert response.status_code == 200, response.text
    assert response.json()["next_meeting_date"] == "2999-02-01"
    notices = (await db_session.execute(select(Notice))).scalars().all()
    assert any("2999" in (n.body or "") or "সভা" in n.title for n in notices)


async def test_update_to_completed_below_quorum_requires_acknowledgement(
    client, db_session, admin_user
):
    admin = await _admin_headers(client)
    members = await _make_members(db_session, 6)
    meeting = await _create(client, admin, members, present=2, status="scheduled")

    rejected = await client.put(
        f"/api/resolution-book/meetings/{meeting['id']}",
        json={"status": "completed"},
        headers=admin,
    )

    assert rejected.status_code == 409
    assert "Quorum not met" in rejected.json()["detail"]


# ---------------------------------------------------------------------------
# Attendance
# ---------------------------------------------------------------------------


async def test_bulk_attendance_rejects_unknown_member(client, db_session, admin_user):
    admin = await _admin_headers(client)
    meeting = await _create(client, admin, [])

    response = await client.post(
        f"/api/resolution-book/meetings/{meeting['id']}/attendance",
        json={"entries": [{"member_id": 31337, "status": "present"}]},
        headers=admin,
    )

    assert response.status_code == 400
    assert response.json()["detail"] == "Unknown member id(s): 31337"


async def test_bulk_attendance_unknown_meeting_returns_404(client, admin_user):
    admin = await _admin_headers(client)

    response = await client.post(
        "/api/resolution-book/meetings/9999/attendance",
        json={"entries": [{"member_id": 1, "status": "present"}]},
        headers=admin,
    )

    assert response.status_code == 404


async def test_bulk_attendance_replaces_previous_entries(
    client, db_session, admin_user
):
    admin = await _admin_headers(client)
    members = await _make_members(db_session, 2)
    meeting = await _create(client, admin, members, status="scheduled")

    response = await client.post(
        f"/api/resolution-book/meetings/{meeting['id']}/attendance",
        json={"entries": [{"member_id": members[0].id, "status": "absent"}]},
        headers=admin,
    )

    assert response.status_code == 200, response.text
    assert [a["status"] for a in response.json()["attendance"]] == ["absent"]
    assert "meeting.attendance" in await _audit_actions(db_session)


# ---------------------------------------------------------------------------
# Add / update resolution
# ---------------------------------------------------------------------------


async def test_add_resolution_numbers_sequentially(client, db_session, admin_user):
    admin = await _admin_headers(client)
    members = await _make_members(db_session, 2)
    meeting = await _create(client, admin, members, resolutions=[_resolution()])

    response = await client.post(
        f"/api/resolution-book/meetings/{meeting['id']}/resolutions",
        json=_resolution(
            decision="দ্বিতীয় সিদ্ধান্ত", assigned_to_member_id=members[0].id
        ),
        headers=admin,
    )

    assert response.status_code == 201, response.text
    numbers = sorted(r["resolution_no"] for r in response.json()["resolutions"])
    assert numbers == [1, 2]
    assert "resolution.create" in await _audit_actions(db_session)


async def test_add_resolution_unknown_meeting_returns_404(client, admin_user):
    admin = await _admin_headers(client)

    response = await client.post(
        "/api/resolution-book/meetings/9999/resolutions",
        json=_resolution(),
        headers=admin,
    )

    assert response.status_code == 404


async def test_add_resolution_rejects_votes_above_attendance(
    client, db_session, admin_user
):
    admin = await _admin_headers(client)
    members = await _make_members(db_session, 1)
    meeting = await _create(client, admin, members)

    response = await client.post(
        f"/api/resolution-book/meetings/{meeting['id']}/resolutions",
        json=_resolution(vote_for=5),
        headers=admin,
    )

    assert response.status_code == 422
    assert "Total votes must not exceed" in response.json()["detail"]


async def test_add_resolution_rejects_unknown_assignee(client, db_session, admin_user):
    admin = await _admin_headers(client)
    members = await _make_members(db_session, 1)
    meeting = await _create(client, admin, members)

    response = await client.post(
        f"/api/resolution-book/meetings/{meeting['id']}/resolutions",
        json=_resolution(assigned_to_member_id=555),
        headers=admin,
    )

    assert response.status_code == 400
    assert response.json()["detail"] == "Unknown member id(s): 555"


async def test_add_tied_done_resolution_requires_casting_vote(
    client, db_session, admin_user
):
    admin = await _admin_headers(client)
    members = await _make_members(db_session, 2)
    meeting = await _create(client, admin, members)

    response = await client.post(
        f"/api/resolution-book/meetings/{meeting['id']}/resolutions",
        json=_resolution(vote_for=1, vote_against=1, status="done"),
        headers=admin,
    )

    assert response.status_code == 409
    assert "casting vote" in response.json()["detail"]


async def _meeting_with_resolution(
    client, db_session, **resolution
) -> tuple[dict, dict, list]:
    admin = await _admin_headers(client)
    members = await _make_members(db_session, 2)
    meeting = await _create(
        client, admin, members, resolutions=[_resolution(vote_for=1, **resolution)]
    )
    return admin, meeting, members


async def test_update_resolution_unknown_id_returns_404(client, admin_user):
    admin = await _admin_headers(client)

    response = await client.put(
        "/api/resolution-book/resolutions/9999", json={"status": "done"}, headers=admin
    )

    assert response.status_code == 404
    assert response.json()["detail"] == "Resolution not found."


async def test_update_resolution_without_changes_returns_current(
    client, db_session, admin_user
):
    admin, meeting, _ = await _meeting_with_resolution(client, db_session)
    resolution = meeting["resolutions"][0]

    response = await client.put(
        f"/api/resolution-book/resolutions/{resolution['id']}",
        json={"decision": resolution["decision"], "vote_for": resolution["vote_for"]},
        headers=admin,
    )

    assert response.status_code == 200
    assert response.json()["resolution"]["decision"] == resolution["decision"]
    assert "resolution.update" not in await _audit_actions(db_session)


async def test_update_resolution_changes_decision_votes_and_assignee(
    client, db_session, admin_user
):
    admin, meeting, members = await _meeting_with_resolution(client, db_session)

    response = await client.put(
        f"/api/resolution-book/resolutions/{meeting['resolutions'][0]['id']}",
        json={
            "decision": "সংশোধিত সিদ্ধান্ত",
            "vote_for": 2,
            "task": "কাজ",
            "assigned_to_member_id": members[1].id,
        },
        headers=admin,
    )

    assert response.status_code == 200, response.text
    body = response.json()["resolution"]
    assert body["decision"] == "সংশোধিত সিদ্ধান্ত"
    assert body["vote_for"] == 2
    assert body["assigned_to"]["id"] == members[1].id


async def test_update_resolution_rejects_votes_above_attendance(
    client, db_session, admin_user
):
    admin, meeting, _ = await _meeting_with_resolution(client, db_session)

    response = await client.put(
        f"/api/resolution-book/resolutions/{meeting['resolutions'][0]['id']}",
        json={"vote_for": 3},
        headers=admin,
    )

    assert response.status_code == 422


async def test_update_resolution_tied_done_requires_casting_vote_then_accepts_one(
    client, db_session, admin_user
):
    admin = await _admin_headers(client)
    members = await _make_members(db_session, 2)
    meeting = await _create(
        client,
        admin,
        members,
        resolutions=[_resolution(vote_for=1, vote_against=1)],
    )
    url = f"/api/resolution-book/resolutions/{meeting['resolutions'][0]['id']}"

    rejected = await client.put(url, json={"status": "done"}, headers=admin)
    accepted = await client.put(
        url, json={"status": "done", "casting_vote": "for"}, headers=admin
    )

    assert rejected.status_code == 409
    assert accepted.status_code == 200, accepted.text
    assert accepted.json()["resolution"]["casting_vote"] == "for"


async def test_switching_to_secret_ballot_wipes_open_choices(
    client, db_session, admin_user
):
    admin, meeting, members = await _meeting_with_resolution(
        client, db_session, vote_mode="open"
    )
    resolution_id = meeting["resolutions"][0]["id"]
    recorded = await client.post(
        f"/api/resolution-book/resolutions/{resolution_id}/choices",
        json={"entries": [{"member_id": members[0].id, "choice": "for"}]},
        headers=admin,
    )
    assert recorded.status_code == 200, recorded.text

    response = await client.put(
        f"/api/resolution-book/resolutions/{resolution_id}",
        json={"vote_mode": "secret"},
        headers=admin,
    )

    assert response.status_code == 200, response.text
    assert response.json()["resolution"]["vote_mode"] == "secret"
    assert not response.json()["resolution"].get("open_choices")


# ---------------------------------------------------------------------------
# Recordings
# ---------------------------------------------------------------------------


async def _upload(client, headers, meeting_id, name, content):
    return await client.post(
        f"/api/resolution-book/meetings/{meeting_id}/recordings",
        files={"file": (name, content, "application/octet-stream")},
        headers=headers,
    )


@pytest.mark.parametrize(
    ("name", "content", "expected_type"),
    [
        ("clip.mp4", MP4_BYTES, "video"),
        ("voice.mp3", MP3_BYTES, "audio"),
        ("voice.wav", WAV_BYTES, "audio"),
        ("shot.png", PNG_BYTES, "screenshot"),
        ("shot.jpg", JPEG_BYTES, "screenshot"),
        ("pic.webp", WEBP_BYTES, "video"),
        ("chat.txt", CHAT_BYTES, "chat_log"),
    ],
)
async def test_recording_type_is_sniffed_from_content(
    client, admin_user, upload_root, name, content, expected_type
):
    admin = await _admin_headers(client)
    meeting = await _create(client, admin, [])

    response = await _upload(client, admin, meeting["id"], name, content)

    assert response.status_code == 201, response.text
    assert response.json()["file_type"] == expected_type
    assert response.json()["file_size"] == len(content)
    assert response.json()["uploaded_by"] == "Admin"


async def test_recording_rejects_unsupported_binary(client, admin_user, upload_root):
    admin = await _admin_headers(client)
    meeting = await _create(client, admin, [])

    response = await _upload(
        client, admin, meeting["id"], "x.bin", b"\x00\x01\x02\xff\xfe"
    )

    assert response.status_code == 422
    assert "Unsupported file" in response.json()["detail"]


async def test_recording_over_size_limit_is_rejected(
    client, admin_user, upload_root, monkeypatch
):
    monkeypatch.setattr(rb_routes, "_MAX_RECORDING_BYTES", 8)
    admin = await _admin_headers(client)
    meeting = await _create(client, admin, [])

    response = await _upload(client, admin, meeting["id"], "chat.txt", b"x" * 64)

    assert response.status_code == 413
    assert "100 MB" in response.json()["detail"]


async def test_recording_unknown_meeting_returns_404(client, admin_user, upload_root):
    admin = await _admin_headers(client)

    response = await _upload(client, admin, 9999, "chat.txt", CHAT_BYTES)

    assert response.status_code == 404


async def test_recording_upload_then_download_round_trip(
    client, admin_user, upload_root
):
    admin = await _admin_headers(client)
    meeting = await _create(client, admin, [])
    uploaded = await _upload(client, admin, meeting["id"], "clip.mp4", MP4_BYTES)

    detail = await client.get(
        f"/api/resolution-book/meetings/{meeting['id']}", headers=admin
    )
    download = await client.get(
        f"/api/resolution-book/recordings/{uploaded.json()['id']}/download",
        headers=admin,
    )

    assert detail.json()["recordings"][0]["original_name"] == "clip.mp4"
    assert download.status_code == 200
    assert download.content == MP4_BYTES


async def test_recording_download_unknown_id_returns_404(client, admin_user):
    admin = await _admin_headers(client)

    response = await client.get(
        "/api/resolution-book/recordings/9999/download", headers=admin
    )

    assert response.status_code == 404
    assert response.json()["detail"] == "Recording not found."


async def test_recording_download_reports_file_missing_on_disk(
    client, db_session, admin_user, upload_root
):
    admin = await _admin_headers(client)
    meeting = await _create(client, admin, [])
    uploaded = await _upload(client, admin, meeting["id"], "clip.mp4", MP4_BYTES)
    recording = await db_session.get(MeetingRecording, uploaded.json()["id"])
    recording.file_path = "resolution-book/ghost.mp4"
    await db_session.commit()

    response = await client.get(
        f"/api/resolution-book/recordings/{recording.id}/download", headers=admin
    )

    assert response.status_code == 404
    assert response.json()["detail"] == "File missing on disk."


# ---------------------------------------------------------------------------
# Publish notice / complete
# ---------------------------------------------------------------------------


async def _scheduled(client, admin, start, **overrides) -> dict:
    return await _create(
        client,
        admin,
        [],
        status="scheduled",
        scheduled_start_at=start.isoformat() if start else None,
        **overrides,
    )


async def test_publish_notice_unknown_meeting_returns_404(client, admin_user):
    admin = await _admin_headers(client)

    response = await client.post(
        "/api/resolution-book/meetings/9999/publish-notice", json={}, headers=admin
    )

    assert response.status_code == 404


async def test_publish_notice_requires_scheduled_start(client, admin_user):
    admin = await _admin_headers(client)
    meeting = await _scheduled(client, admin, None)

    response = await client.post(
        f"/api/resolution-book/meetings/{meeting['id']}/publish-notice",
        json={},
        headers=admin,
    )

    assert response.status_code == 422
    assert "scheduled_start_at" in response.json()["detail"]


async def test_publish_notice_for_executive_council_has_no_minimum_period(
    client, db_session, admin_user
):
    admin = await _admin_headers(client)
    start = datetime.now(UTC) + timedelta(hours=2)
    meeting = await _scheduled(client, admin, start, council_type="executive")

    response = await client.post(
        f"/api/resolution-book/meetings/{meeting['id']}/publish-notice",
        json={},
        headers=admin,
    )

    assert response.status_code == 200, response.text
    assert "meeting.notice_published" in await _audit_actions(db_session)


async def test_publish_emergency_notice_too_late_needs_override(
    client, db_session, admin_user
):
    admin = await _admin_headers(client)
    start = datetime.now(UTC) + timedelta(hours=2)
    meeting = await _scheduled(client, admin, start, council_type="emergency")
    url = f"/api/resolution-book/meetings/{meeting['id']}/publish-notice"

    rejected = await client.post(url, json={}, headers=admin)
    forced = await client.post(url, json={"override": True}, headers=admin)

    assert rejected.status_code == 409
    assert "Notice period too short" in rejected.json()["detail"]
    assert forced.status_code == 200, forced.text
    assert "meeting.notice_published_override" in await _audit_actions(db_session)


async def test_complete_unknown_meeting_returns_404(client, admin_user):
    admin = await _admin_headers(client)

    response = await client.post(
        "/api/resolution-book/meetings/9999/complete", json={}, headers=admin
    )

    assert response.status_code == 404


async def test_complete_scheduled_meeting_records_quorum_and_audits(
    client, db_session, admin_user
):
    admin = await _admin_headers(client)
    members = await _make_members(db_session, 6)
    meeting = await _create(client, admin, members, present=6, status="scheduled")

    response = await client.post(
        f"/api/resolution-book/meetings/{meeting['id']}/complete",
        json={},
        headers=admin,
    )

    assert response.status_code == 200, response.text
    body = response.json()
    assert body["status"] == "completed"
    assert body["quorum_present"] == 6 and body["quorum_required"] == 6
    assert "meeting.completed" in await _audit_actions(db_session)


async def test_complete_is_idempotent_for_completed_meeting(client, admin_user):
    admin = await _admin_headers(client)
    meeting = await _create(client, admin, [])

    response = await client.post(
        f"/api/resolution-book/meetings/{meeting['id']}/complete",
        json={},
        headers=admin,
    )

    assert response.status_code == 200
    assert response.json()["status"] == "completed"


async def test_complete_below_quorum_rejected_until_acknowledged(
    client, db_session, admin_user
):
    admin = await _admin_headers(client)
    members = await _make_members(db_session, 6)
    meeting = await _create(client, admin, members, present=2, status="scheduled")
    url = f"/api/resolution-book/meetings/{meeting['id']}/complete"

    rejected = await client.post(url, json={}, headers=admin)
    acknowledged = await client.post(
        url, json={"acknowledge_no_quorum": True}, headers=admin
    )

    assert rejected.status_code == 409
    assert acknowledged.status_code == 200, acknowledged.text
    assert acknowledged.json()["quorum_acknowledged"] is True


# ---------------------------------------------------------------------------
# Open-vote choices
# ---------------------------------------------------------------------------


async def test_choices_unknown_resolution_returns_404(client, admin_user):
    admin = await _admin_headers(client)

    response = await client.post(
        "/api/resolution-book/resolutions/9999/choices",
        json={"entries": [{"member_id": 1, "choice": "for"}]},
        headers=admin,
    )

    assert response.status_code == 404
    assert response.json()["detail"] == "Resolution not found."


async def test_choices_refused_for_secret_ballot(client, db_session, admin_user):
    admin, meeting, members = await _meeting_with_resolution(
        client, db_session, vote_mode="secret"
    )

    response = await client.post(
        f"/api/resolution-book/resolutions/{meeting['resolutions'][0]['id']}/choices",
        json={"entries": [{"member_id": members[0].id, "choice": "for"}]},
        headers=admin,
    )

    assert response.status_code == 409
    assert "Secret ballots" in response.json()["detail"]


async def test_choices_reject_unknown_member(client, db_session, admin_user):
    admin, meeting, _ = await _meeting_with_resolution(
        client, db_session, vote_mode="open"
    )

    response = await client.post(
        f"/api/resolution-book/resolutions/{meeting['resolutions'][0]['id']}/choices",
        json={"entries": [{"member_id": 8080, "choice": "for"}]},
        headers=admin,
    )

    assert response.status_code == 400
    assert response.json()["detail"] == "Unknown member id(s): 8080"


async def test_choices_replace_previous_entries(client, db_session, admin_user):
    admin, meeting, members = await _meeting_with_resolution(
        client, db_session, vote_mode="open"
    )
    url = f"/api/resolution-book/resolutions/{meeting['resolutions'][0]['id']}/choices"
    await client.post(
        url,
        json={"entries": [{"member_id": members[0].id, "choice": "for"}]},
        headers=admin,
    )

    response = await client.post(
        url,
        json={"entries": [{"member_id": members[1].id, "choice": "against"}]},
        headers=admin,
    )

    assert response.status_code == 200, response.text
    choices = response.json()["resolutions"][0]["open_choices"]
    assert [(c["member"]["id"], c["choice"]) for c in choices] == [
        (members[1].id, "against")
    ]
    assert "resolution.open_choices" in await _audit_actions(db_session)


async def test_acknowledged_shortfall_still_applies_when_attendance_is_unchanged(
    client, db_session, admin_user
):
    admin = await _admin_headers(client)
    members = await _make_members(db_session, 6)
    meeting = await _create(
        client, admin, members, present=2, acknowledge_no_quorum=True
    )

    response = await client.post(
        f"/api/resolution-book/meetings/{meeting['id']}/attendance",
        json={
            "entries": [
                {"member_id": m.id, "status": "present" if i < 2 else "absent"}
                for i, m in enumerate(members)
            ]
        },
        headers=admin,
    )

    assert response.status_code == 200, response.text
    assert response.json()["quorum_acknowledged"] is True
