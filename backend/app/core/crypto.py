"""Field-level encryption for personal data at rest.

Values are encrypted with Fernet (AES-128-CBC + HMAC-SHA256, random IV per
value) and stored as ``enc1:<token>``. ``MultiFernet`` lets the key rotate:
new writes use the primary key, reads try the primary then the old keys.

Encrypted columns cannot be compared in SQL (every ciphertext differs), so a
value that needs an exact-match lookup gets a companion *blind index*: a keyed
HMAC-SHA256 of the normalized value. The HMAC key is derived from the primary
encryption key with HKDF under a separate label, so one secret serves both.

Losing FIELD_ENCRYPTION_KEY makes the encrypted data unrecoverable - back it up.
"""

import base64
import hashlib
import hmac
import logging

from cryptography.fernet import Fernet, InvalidToken, MultiFernet
from cryptography.hazmat.primitives import hashes
from cryptography.hazmat.primitives.kdf.hkdf import HKDF
from sqlalchemy import Text
from sqlalchemy.engine import Dialect
from sqlalchemy.types import TypeDecorator

from app.core.config import get_settings

logger = logging.getLogger(__name__)

CIPHERTEXT_PREFIX = "enc1:"
_DEV_KEY_LABEL = b"krmf-dev-field-encryption"
_BLIND_INDEX_LABEL = b"krmf-blind-index-v1"
_KEY_BYTES = 32


def _hkdf(material: bytes, label: bytes) -> bytes:
    return HKDF(algorithm=hashes.SHA256(), length=_KEY_BYTES, salt=None, info=label).derive(material)


def _primary_key_text() -> str:
    """The configured key; dev/test without one derive a stable key from the JWT secret."""
    settings = get_settings()
    if settings.field_encryption_key:
        return settings.field_encryption_key
    derived = _hkdf(settings.jwt_secret_key.encode("utf-8"), _DEV_KEY_LABEL)
    return base64.urlsafe_b64encode(derived).decode("ascii")


def build_fernet(primary_key: str, *old_keys: str) -> MultiFernet:
    try:
        keys = [Fernet(key.strip().encode("ascii")) for key in (primary_key, *old_keys) if key.strip()]
    except (ValueError, TypeError) as exc:
        raise ValueError("FIELD_ENCRYPTION_KEY must be a urlsafe-base64 32-byte Fernet key") from exc
    if not keys:
        raise ValueError("FIELD_ENCRYPTION_KEY is empty")
    return MultiFernet(keys)


def _old_keys() -> list[str]:
    return [k for k in get_settings().field_encryption_old_keys.split(",") if k.strip()]


_fernet = build_fernet(_primary_key_text(), *_old_keys())
_blind_index_key = _hkdf(_primary_key_text().encode("ascii"), _BLIND_INDEX_LABEL)


def encrypt_str(value: str) -> str:
    return CIPHERTEXT_PREFIX + _fernet.encrypt(value.encode("utf-8")).decode("ascii")


def decrypt_str(value: str) -> str:
    """Plaintext for ``enc1:`` values; legacy plaintext rows pass through unchanged."""
    if not value.startswith(CIPHERTEXT_PREFIX):
        return value
    try:
        return _fernet.decrypt(value[len(CIPHERTEXT_PREFIX):].encode("ascii")).decode("utf-8")
    except InvalidToken as exc:
        # Never log the value itself. A wrong/missing key must fail loudly,
        # not silently show ciphertext to users.
        logger.error("Field decryption failed: key mismatch or corrupted ciphertext")
        raise ValueError("Unable to decrypt stored field") from exc


def blind_index(value: str) -> str:
    """Deterministic keyed hash for exact-match lookups of an encrypted value."""
    normalized = value.strip().lower().encode("utf-8")
    return hmac.new(_blind_index_key, normalized, hashlib.sha256).hexdigest()


class EncryptedString(TypeDecorator[str]):
    """A text column transparently encrypted on write and decrypted on read.

    Stored as TEXT: ciphertext is ~3x the plaintext length, so the original
    VARCHAR limits are enforced by the Pydantic schemas instead.
    """

    impl = Text
    cache_ok = True

    def process_bind_param(self, value: str | None, dialect: Dialect) -> str | None:
        # Always encrypt, even input that looks like ciphertext: ORM values are
        # plaintext, and a user-supplied "enc1:..." must not bypass encryption.
        return None if value is None else encrypt_str(value)

    def process_result_value(self, value: str | None, dialect: Dialect) -> str | None:
        return None if value is None else decrypt_str(value)


# --- Files ------------------------------------------------------------------
# Uploaded documents are sealed with the same keys. The header marks encrypted
# files so legacy plaintext uploads (and unencrypted media such as recordings)
# are still served as-is.
FILE_HEADER = b"KRMFENC1\n"


def encrypt_bytes(data: bytes) -> bytes:
    return FILE_HEADER + _fernet.encrypt(data)


def is_encrypted_file_prefix(prefix: bytes) -> bool:
    return prefix.startswith(FILE_HEADER)


def decrypt_bytes(data: bytes) -> bytes:
    if not data.startswith(FILE_HEADER):
        return data
    try:
        return _fernet.decrypt(data[len(FILE_HEADER):])
    except InvalidToken as exc:
        logger.error("File decryption failed: key mismatch or corrupted file")
        raise ValueError("Unable to decrypt stored file") from exc
