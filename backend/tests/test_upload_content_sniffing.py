"""Uploads are validated by content (magic bytes), not just by file extension:
an HTML/SVG/EXE payload renamed to .png or .pdf must be rejected."""

import io

import pytest
from fastapi import HTTPException, UploadFile

from app.services import storage

pytestmark = [pytest.mark.asyncio, pytest.mark.unit]

JPEG = b"\xff\xd8\xff\xe0" + b"jfif-body"
PNG = b"\x89PNG\r\n\x1a\n" + b"png-body"
PDF = b"%PDF-1.4\n" + b"pdf-body"


def _upload(name: str, content: bytes) -> UploadFile:
    return UploadFile(filename=name, file=io.BytesIO(content))


@pytest.fixture(autouse=True)
def _upload_dir(tmp_path, monkeypatch: pytest.MonkeyPatch) -> None:
    monkeypatch.setattr(storage.settings, "upload_dir", str(tmp_path))


@pytest.mark.parametrize(
    ("name", "content"),
    [
        ("photo.jpg", JPEG),
        ("photo.jpeg", JPEG),
        ("scan.png", PNG),
        ("deed.pdf", PDF),
        ("UPPER.PNG", PNG),
    ],
)
async def test_valid_content_matching_extension_is_saved(
    name: str, content: bytes
) -> None:
    saved = await storage.save_upload_file(_upload(name, content), "sniff")

    assert saved.startswith("sniff/")
    # Encrypted at rest; the decrypted content is what was uploaded.
    assert (storage.settings.upload_root / saved).read_bytes() != content
    assert await storage.read_upload_bytes(saved) == content


@pytest.mark.parametrize(
    ("name", "content"),
    [
        ("evil.png", b"<html><script>alert(1)</script></html>"),
        ("evil.pdf", b"<svg xmlns='http://www.w3.org/2000/svg' onload='alert(1)'/>"),
        ("evil.jpg", b"MZ\x90\x00 windows executable"),
        ("empty.png", b""),
    ],
)
async def test_content_not_matching_extension_is_rejected_with_422(
    name: str, content: bytes
) -> None:
    with pytest.raises(HTTPException) as exc:
        await storage.save_upload_file(_upload(name, content), "sniff")

    assert exc.value.status_code == 422
    assert "content" in exc.value.detail.lower()


async def test_png_content_renamed_to_pdf_is_rejected() -> None:
    with pytest.raises(HTTPException) as exc:
        await storage.save_upload_file(_upload("sneaky.pdf", PNG), "sniff")

    assert exc.value.status_code == 422


async def test_rejected_upload_writes_nothing_to_disk() -> None:
    with pytest.raises(HTTPException):
        await storage.save_upload_file(_upload("evil.png", b"<html>"), "sniff")

    written = [p for p in storage.settings.upload_root.rglob("*") if p.is_file()]
    assert written == []


async def test_jpeg_content_renamed_to_png_is_rejected() -> None:
    with pytest.raises(HTTPException) as exc:
        await storage.save_upload_file(_upload("sneaky.png", JPEG), "sniff")

    assert exc.value.status_code == 422


@pytest.mark.parametrize("name", ["anim.gif", "vector.svg", "page.html", "noext"])
async def test_extensions_outside_the_allow_list_are_rejected(name: str) -> None:
    with pytest.raises(HTTPException) as exc:
        await storage.save_upload_file(_upload(name, PNG), "sniff")

    assert exc.value.status_code == 422
    assert "Unsupported file type" in exc.value.detail
