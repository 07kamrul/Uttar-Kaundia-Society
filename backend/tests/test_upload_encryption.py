"""Uploaded documents (NID scans, photos, deeds) are encrypted at rest on disk."""

import io

import pytest
from fastapi import UploadFile
from httpx import AsyncClient

from app.core import crypto
from app.core.security import create_media_token
from app.models.admin import AdminUser
from app.services import storage

PNG = b"\x89PNG\r\n\x1a\n" + b"png-body-with-private-data"
PDF = b"%PDF-1.4\n" + b"pdf-body"


@pytest.fixture(autouse=True)
def _upload_dir(tmp_path, monkeypatch: pytest.MonkeyPatch) -> None:
    monkeypatch.setattr(storage.settings, "upload_dir", str(tmp_path))


@pytest.mark.unit
def test_bytes_round_trip_and_header() -> None:
    sealed = crypto.encrypt_bytes(PNG)

    assert sealed.startswith(crypto.FILE_HEADER)
    assert b"private-data" not in sealed
    assert crypto.decrypt_bytes(sealed) == PNG


@pytest.mark.unit
def test_decrypt_bytes_passes_legacy_files_through() -> None:
    assert crypto.decrypt_bytes(PDF) == PDF


@pytest.mark.unit
async def test_saved_upload_is_encrypted_on_disk() -> None:
    saved = await storage.save_upload_file(UploadFile(filename="nid.png", file=io.BytesIO(PNG)), "enc")

    on_disk = (storage.settings.upload_root / saved).read_bytes()
    assert on_disk.startswith(crypto.FILE_HEADER)
    assert b"private-data" not in on_disk
    assert await storage.read_upload_bytes(saved) == PNG


@pytest.mark.integration
async def test_uploads_mount_serves_decrypted_content(
    client: AsyncClient, admin_user: AdminUser
) -> None:
    saved = await storage.save_upload_file(UploadFile(filename="nid.png", file=io.BytesIO(PNG)), "enc")
    token = create_media_token(str(admin_user.id), admin_user.role.value)

    response = await client.get(f"/uploads/{saved}", params={"t": token})

    assert response.status_code == 200
    assert response.content == PNG
    assert response.headers["content-type"] == "image/png"
    assert response.headers["x-content-type-options"] == "nosniff"


@pytest.mark.integration
async def test_uploads_mount_serves_legacy_plaintext_file(
    client: AsyncClient, admin_user: AdminUser
) -> None:
    legacy = storage.settings.upload_root / "legacy" / "old.pdf"
    legacy.parent.mkdir(parents=True)
    legacy.write_bytes(PDF)
    token = create_media_token(str(admin_user.id), admin_user.role.value)

    response = await client.get("/uploads/legacy/old.pdf", params={"t": token})

    assert response.status_code == 200
    assert response.content == PDF


@pytest.mark.integration
async def test_uploads_mount_still_requires_token(client: AsyncClient) -> None:
    saved = await storage.save_upload_file(UploadFile(filename="nid.png", file=io.BytesIO(PNG)), "enc")

    response = await client.get(f"/uploads/{saved}")

    assert response.status_code == 401


@pytest.mark.unit
async def test_upload_file_response_decrypts_with_attachment_name() -> None:
    saved = await storage.save_upload_file(UploadFile(filename="deed.pdf", file=io.BytesIO(PDF)), "enc")

    response = await storage.upload_file_response(saved, "দলিল.pdf")

    assert response.body == PDF
    assert response.media_type == "application/pdf"
    assert response.headers["content-disposition"].startswith("attachment;")
    assert "filename*=UTF-8''" in response.headers["content-disposition"]


@pytest.mark.unit
async def test_upload_file_response_404_when_missing() -> None:
    from fastapi import HTTPException

    with pytest.raises(HTTPException) as exc:
        await storage.upload_file_response("nope/missing.pdf", "x.pdf")

    assert exc.value.status_code == 404


@pytest.mark.unit
def test_encrypt_existing_uploads_script_is_idempotent(monkeypatch: pytest.MonkeyPatch) -> None:
    from scripts import encrypt_existing_uploads as script

    root = storage.settings.upload_root
    (root / "docs").mkdir(parents=True)
    (root / "docs" / "nid.png").write_bytes(PNG)
    (root / "docs" / "meeting.mp3").write_bytes(b"ID3-audio")

    monkeypatch.setattr("sys.argv", ["encrypt_existing_uploads", "--apply"])
    assert script.main() == 0
    sealed_once = (root / "docs" / "nid.png").read_bytes()
    assert script.main() == 0  # second run skips already-encrypted files

    assert sealed_once.startswith(crypto.FILE_HEADER)
    assert (root / "docs" / "nid.png").read_bytes() == sealed_once
    assert crypto.decrypt_bytes(sealed_once) == PNG
    assert (root / "docs" / "meeting.mp3").read_bytes() == b"ID3-audio"


@pytest.mark.integration
async def test_decrypted_upload_is_never_cached(client: AsyncClient, admin_user: AdminUser) -> None:
    saved = await storage.save_upload_file(UploadFile(filename="nid.png", file=io.BytesIO(PNG)), "enc")
    token = create_media_token(str(admin_user.id), admin_user.role.value)

    response = await client.get(f"/uploads/{saved}", params={"t": token})

    assert response.headers["cache-control"] == "private, no-store"
