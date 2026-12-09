import asyncio
import hashlib
import logging
import mimetypes
import os
import re
import unicodedata
import uuid
from pathlib import Path, PurePosixPath
from urllib.parse import parse_qs, quote

from fastapi import HTTPException, UploadFile, status
from starlette.responses import PlainTextResponse, Response
from starlette.staticfiles import StaticFiles
from starlette.types import Scope

from app.core.config import get_settings
from app.core.crypto import FILE_HEADER, decrypt_bytes, encrypt_bytes
from app.core.security import decode_media_token
from app.services.upload_access import can_access_upload

settings = get_settings()
logger = logging.getLogger(__name__)

_ALLOWED_UPLOAD_EXTENSIONS = {".jpg", ".jpeg", ".png", ".pdf"}

# Leading bytes each allowed extension must carry. The extension alone is
# attacker-controlled on the public submission endpoint, so the content is
# checked too (an HTML/SVG/EXE payload renamed to .png must not be stored).
_JPEG_SIGNATURE = b"\xff\xd8\xff"
_CONTENT_SIGNATURES: dict[str, bytes] = {
    ".jpg": _JPEG_SIGNATURE,
    ".jpeg": _JPEG_SIGNATURE,
    ".png": b"\x89PNG\r\n\x1a\n",
    ".pdf": b"%PDF-",
}
_MAX_UPLOAD_BYTES = 10 * 1024 * 1024  # 10 MB
_READ_CHUNK_BYTES = 1024 * 1024

_UNSAFE_PATH_CHARS_RE = re.compile(r'[\\/:*?"<>|]')

# Display labels of the registration form's document checklist mapped to stable
# ASCII folder names. `doc_type` is stored (and shown) as the Bengali label the
# applicant picked, but the filesystem only ever sees the slug: raw Bengali
# labels as folder names depend on OS/filesystem encoding and URL handling, and
# a label containing '/' silently merged into a single folder.
_DOC_TYPE_SLUGS = {
    "খতিয়ান/পর্চা": "khatian_porcha",
    "নামজারি/মিউটেশন": "namjari_mutation",
    "খাজনা/কর রশিদ": "khajna_kar_rashid",
    "উত্তরাধিকার সনদ": "uttoradhikar_sonod",
}


def sanitize_path_segment(value: str) -> str:
    """Make a string safe to use as a single filesystem path segment.

    Replaces characters that are unsafe on Windows/Linux filesystems (or that
    would otherwise be interpreted as a path separator, silently merging
    words like "খাজনা/কর রশিদ" into "খাজনাকর রশিদ") with '-', preserves
    Unicode (e.g. Bengali) text, normalizes to NFC so the same label always
    maps to the same bytes on disk regardless of OS/input normalization, and
    collapses empty results to 'misc' so a folder is never created with an
    empty or '.'/'..' name.
    """
    normalized = unicodedata.normalize("NFC", value)
    cleaned = _UNSAFE_PATH_CHARS_RE.sub("-", normalized).strip().strip(".")
    return cleaned or "misc"


def slugify_path_segment(value: str) -> str:
    """ASCII folder name for a human-readable (often Bengali) label.

    Known document labels map to a fixed slug; anything else is transliterated
    to `[a-z0-9-]`, falling back to a short content hash when the label has no
    ASCII characters at all. The result is always a single, non-empty ASCII
    segment so the path is stable across OS/filesystem encodings.
    """
    normalized = unicodedata.normalize("NFC", value).strip()
    known = _DOC_TYPE_SLUGS.get(normalized)
    if known:
        return known

    ascii_slug = re.sub(r"[^a-z0-9]+", "-", normalized.lower()).strip("-")
    if ascii_slug:
        return ascii_slug[:64]
    digest = hashlib.sha1(normalized.encode("utf-8")).hexdigest()[:10]
    return f"doc-{digest}"


def check_upload_root() -> bool:
    """Log where uploads live and whether that directory is writable.

    Run at startup so a misconfigured STORAGE_BASE_DIR shows up in the first
    log lines instead of as "upload succeeded, file 404s after redeploy". A
    relative value resolves inside the container's working directory - which
    is not a mounted volume, so everything written there is lost on restart.
    """
    root = settings.upload_root
    try:
        root.mkdir(parents=True, exist_ok=True)
        probe = root / f".write-probe-{uuid.uuid4().hex}"
        probe.write_bytes(b"")
        probe.unlink()
        is_writable = True
    except OSError as exc:
        logger.error("[uploads] upload root %s is not writable: %s", root, exc)
        is_writable = False

    logger.info("[uploads] UPLOAD_ROOT=%s writable=%s", root, is_writable)
    if not Path(settings.upload_dir).expanduser().is_absolute():
        logger.warning(
            "[uploads] STORAGE_BASE_DIR=%r is relative (resolved to %s); in a "
            "container this is usually NOT a persistent volume and uploads will "
            "be lost on redeploy. Set it to the mounted path, e.g. /app/uploads.",
            settings.upload_dir,
            root,
        )
    return is_writable


class UploadStaticFiles(StaticFiles):
    """Serves ``settings.upload_root`` - the directory ``save_upload_file``
    writes to.

    The root is re-resolved on every lookup instead of being captured once at
    import, so the mount can never drift from the save path (relative
    ``upload_dir`` values, env reloads, tests), and a miss is logged with the
    absolute path that was searched.
    """

    def __init__(self, **kwargs: object) -> None:
        root = settings.upload_root
        root.mkdir(parents=True, exist_ok=True)
        super().__init__(directory=str(root), **kwargs)  # type: ignore[arg-type]

    def lookup_path(self, path: str) -> tuple[str, os.stat_result | None]:
        root = settings.upload_root
        if not root.is_dir():
            root.mkdir(parents=True, exist_ok=True)
        self.directory = str(root)
        self.all_directories = [root]
        full_path, stat_result = super().lookup_path(path)
        if stat_result is None:
            logger.warning(
                "[uploads] 404 miss: requested=%r searched=%s", path, root / path
            )
        return full_path, stat_result

    async def get_response(self, path: str, scope: Scope) -> Response:
        """Every file is private: require a media token (``?t=``) and check the
        owner rules in ``upload_access`` before serving anything. Encrypted
        files are decrypted in memory; legacy plaintext files (and recordings,
        which need Range requests) are served by StaticFiles unchanged."""
        token = parse_qs(scope.get("query_string", b"").decode("latin-1")).get(
            "t", [""]
        )[0]
        payload = decode_media_token(token) if token else None
        if payload is None:
            return PlainTextResponse("Not authenticated", status_code=401)
        if not can_access_upload(path.replace(os.sep, "/"), payload):
            return PlainTextResponse("Forbidden", status_code=403)
        response = await self._decrypted_response(path) or await super().get_response(path, scope)
        response.headers["X-Content-Type-Options"] = "nosniff"
        # NID scans, deeds and photos: never kept in any cache (shared
        # computers, back-button after logout).
        response.headers["Cache-Control"] = "private, no-store"
        return response


    async def _decrypted_response(self, path: str) -> Response | None:
        full_path, stat_result = await asyncio.to_thread(self.lookup_path, path)
        if stat_result is None or not os.path.isfile(full_path):
            return None
        target = Path(full_path)
        if not await asyncio.to_thread(_has_encrypted_header, target):
            return None
        content = await asyncio.to_thread(_read_decrypted, target)
        return Response(content, media_type=_media_type(target.name))


def _has_encrypted_header(path: Path) -> bool:
    with path.open("rb") as handle:
        return handle.read(len(FILE_HEADER)) == FILE_HEADER


def _read_decrypted(path: Path) -> bytes:
    return decrypt_bytes(path.read_bytes())


def _media_type(filename: str) -> str:
    return mimetypes.guess_type(filename)[0] or "application/octet-stream"


def _resolve_upload(relative_path: str) -> Path:
    """Absolute path of a stored upload, refusing anything outside the root."""
    root = settings.upload_root.resolve()
    target = (root / relative_path).resolve()
    if not target.is_relative_to(root) or not target.is_file():
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="File missing on disk")
    return target


async def read_upload_bytes(relative_path: str) -> bytes:
    """Plaintext content of a stored upload (decrypting it when encrypted)."""
    return await asyncio.to_thread(_read_decrypted, _resolve_upload(relative_path))


async def upload_file_response(relative_path: str, filename: str) -> Response:
    """Download response for a stored upload; replaces FileResponse, which
    would send the encrypted bytes from disk."""
    content = await read_upload_bytes(relative_path)
    return Response(
        content,
        media_type=_media_type(filename),
        headers={
            "Content-Disposition": f"attachment; filename*=UTF-8''{quote(filename)}",
            "X-Content-Type-Options": "nosniff",
            "Cache-Control": "private, no-store",
        },
    )


async def _read_capped(upload_file: UploadFile) -> bytes:
    """Read the upload in 1 MB chunks, aborting as soon as the cap is passed.

    The old single `read()` materialised the whole (up to 10 MB) body in memory
    before the size check could reject it.
    """
    chunks: list[bytes] = []
    total = 0
    while True:
        chunk = await upload_file.read(_READ_CHUNK_BYTES)
        if not chunk:
            break
        total += len(chunk)
        if total > _MAX_UPLOAD_BYTES:
            raise HTTPException(
                status_code=status.HTTP_413_REQUEST_ENTITY_TOO_LARGE,
                detail="File exceeds the 10 MB upload limit.",
            )
        chunks.append(chunk)
    return b"".join(chunks)


async def save_upload_file(upload_file: UploadFile, subdir: str) -> str:
    """Save a multipart UploadFile to disk and return its relative path.

    Rejects files outside the image/PDF allow-list or over the size cap,
    since this is reachable from an unauthenticated public endpoint.
    """
    suffix = Path(upload_file.filename or "").suffix.lower()
    if suffix not in _ALLOWED_UPLOAD_EXTENSIONS:
        raise HTTPException(
            status_code=status.HTTP_422_UNPROCESSABLE_ENTITY,
            detail=f"Unsupported file type '{suffix or 'unknown'}'. Allowed: jpg, jpeg, png, pdf.",
        )

    contents = await _read_capped(upload_file)
    if not contents.startswith(_CONTENT_SIGNATURES[suffix]):
        raise HTTPException(
            status_code=status.HTTP_422_UNPROCESSABLE_ENTITY,
            detail=f"File content does not match its '{suffix}' extension.",
        )

    subdir = unicodedata.normalize("NFC", subdir)
    filename = f"{uuid.uuid4().hex}{suffix}"
    # Same root the /uploads static mount serves (Settings.upload_root), so the
    # absolute path logged here can be compared 1:1 with serve-side logs.
    target_path = settings.upload_root / subdir / filename

    # File writes are blocking; running them on the loop would stall every
    # other in-flight request for the duration of the write.
    # Encrypted at rest: NID scans, photos and deeds are personal data, and a
    # leaked disk or backup must not expose them.
    await asyncio.to_thread(_write_file, target_path, encrypt_bytes(contents))
    logger.info("[uploads] saved: %s", target_path)

    # Stored paths become URLs (/uploads/<path>): always use forward slashes,
    # never the host OS separator.
    return (PurePosixPath(subdir) / filename).as_posix()


def _write_file(target_path: Path, contents: bytes) -> None:
    target_path.parent.mkdir(parents=True, exist_ok=True)
    target_path.write_bytes(contents)
