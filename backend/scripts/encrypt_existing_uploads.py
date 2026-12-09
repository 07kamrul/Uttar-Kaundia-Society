"""Encrypt document uploads written before encryption at rest was introduced.

New uploads are encrypted by ``save_upload_file``; files already on disk stay
plaintext (and are still served correctly) until this script seals them.
Only the document types the upload endpoint accepts are touched (jpg, jpeg,
png, pdf) - meeting recordings stay plaintext because they are streamed with
HTTP Range requests. Already-encrypted files are skipped, so re-running is safe.

Each file is written to a temporary sibling and atomically renamed over the
original, so an interrupted run never leaves a half-written document.

FIELD_ENCRYPTION_KEY must be the key the app runs with. Back up the upload
directory and the key first.

Usage:
    python -m scripts.encrypt_existing_uploads           # dry run, prints a report
    python -m scripts.encrypt_existing_uploads --apply   # encrypts the files
"""

import argparse
import os
from pathlib import Path

from app.core.config import get_settings
from app.core.crypto import FILE_HEADER, decrypt_bytes, encrypt_bytes

DOCUMENT_SUFFIXES = {".jpg", ".jpeg", ".png", ".pdf"}


def _candidates(root: Path) -> list[Path]:
    return sorted(
        path for path in root.rglob("*")
        if path.is_file() and path.suffix.lower() in DOCUMENT_SUFFIXES
    )


def _is_encrypted(path: Path) -> bool:
    with path.open("rb") as handle:
        return handle.read(len(FILE_HEADER)) == FILE_HEADER


def _encrypt_in_place(path: Path) -> None:
    plaintext = path.read_bytes()
    sealed = encrypt_bytes(plaintext)
    if decrypt_bytes(sealed) != plaintext:  # verify before replacing the original
        raise RuntimeError(f"round-trip check failed for {path}")
    temp = path.with_name(path.name + ".enc-tmp")
    temp.write_bytes(sealed)
    os.replace(temp, path)


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--apply", action="store_true", help="encrypt files (default: dry run)")
    args = parser.parse_args()

    root = get_settings().upload_root
    if not root.is_dir():
        print(f"Upload directory not found: {root}")
        return 1

    pending = [path for path in _candidates(root) if not _is_encrypted(path)]
    print(f"Upload root: {root}")
    print(f"Plaintext documents to encrypt: {len(pending)}")
    if not args.apply:
        print("Dry run - re-run with --apply to encrypt.")
        return 0

    failures = 0
    for path in pending:
        try:
            _encrypt_in_place(path)
        except (OSError, RuntimeError, ValueError) as exc:
            failures += 1
            print(f"FAILED {path.relative_to(root)}: {exc}")
    print(f"Encrypted {len(pending) - failures} file(s); {failures} failure(s).")
    return 1 if failures else 0


if __name__ == "__main__":
    raise SystemExit(main())
