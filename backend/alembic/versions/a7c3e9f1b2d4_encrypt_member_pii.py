"""encrypt member personal data at rest + NID blind index

Member identity/address fields become Fernet ciphertext (``enc1:...``,
app/core/crypto.py) stored as TEXT. The NID can no longer be compared in SQL,
so it gains ``nid_hash`` (keyed HMAC), and the partial unique index that stops
two active applications sharing an NID moves from ``nid`` to ``nid_hash``.

BEFORE RUNNING:
  * FIELD_ENCRYPTION_KEY must be set in the environment alembic runs in, and
    it must be the same key the app uses. Back the key up first: without it the
    encrypted data cannot be recovered.
  * Take a database backup.

The data step is idempotent (already-encrypted values are skipped) and the
app reads legacy plaintext rows correctly, so deploying the code first is safe.

Revision ID: a7c3e9f1b2d4
Revises: c1d2e3f4a5b6
Create Date: 2026-12-09 12:00:00.000000

"""
from typing import Sequence, Union

from alembic import op
import sqlalchemy as sa

from app.core.crypto import CIPHERTEXT_PREFIX, blind_index, decrypt_str, encrypt_str


revision: str = 'a7c3e9f1b2d4'
down_revision: Union[str, None] = 'c1d2e3f4a5b6'
branch_labels: Union[str, Sequence[str], None] = None
depends_on: Union[str, Sequence[str], None] = None

# Encrypted column -> original type, restored on downgrade.
_ENCRYPTED_COLUMNS: dict[str, sa.types.TypeEngine] = {
    "father_or_husband": sa.String(255),
    "mother": sa.String(255),
    "dob": sa.String(32),
    "nid": sa.String(64),
    **{
        f"{kind}_{field}": sa.String(255)
        for kind in ("permanent", "current")
        for field in ("house", "road", "post_office", "upazila", "district", "division")
    },
    "urgent_contact_name": sa.String(255),
    "urgent_contact_relation": sa.String(128),
    "urgent_contact_mobile": sa.String(32),
    "urgent_contact_mobile_raw": sa.String(64),
    "urgent_contact_address": sa.Text(),
    "current_address_text": sa.String(500),
}
_NOT_NULL = {"father_or_husband", "mother", "dob", "nid"}

_OLD_NID_INDEX = "ix_members_nid_active"
_NEW_NID_INDEX = "ix_members_nid_hash_active"
_NID_HASH_INDEX = "ix_members_nid_hash"
_NOT_REJECTED_PG = "status <> 'REJECTED'::member_status"
_BATCH = 500


def _is_sqlite() -> bool:
    return op.get_bind().dialect.name == "sqlite"


def _rewrite_rows(transform, *, with_hash: bool) -> None:
    """Apply ``transform`` to every non-null encrypted value, in id batches."""
    conn = op.get_bind()
    columns = list(_ENCRYPTED_COLUMNS)
    last_id = 0
    while True:
        rows = conn.execute(
            sa.text(
                f"SELECT id, {', '.join(columns)} FROM members "
                "WHERE id > :last ORDER BY id LIMIT :n"
            ),
            {"last": last_id, "n": _BATCH},
        ).mappings().all()
        if not rows:
            return
        for row in rows:
            values = {c: transform(row[c]) for c in columns if row[c] is not None}
            if with_hash:
                nid = decrypt_str(row["nid"]) if row["nid"] else None
                values["nid_hash"] = blind_index(nid) if nid else None
            if values:
                assignments = ", ".join(f"{c} = :{c}" for c in values)
                conn.execute(
                    sa.text(f"UPDATE members SET {assignments} WHERE id = :id"),
                    {**values, "id": row["id"]},
                )
        last_id = rows[-1]["id"]


def _encrypt(value: str) -> str:
    return value if value.startswith(CIPHERTEXT_PREFIX) else encrypt_str(value)


def upgrade() -> None:
    with op.batch_alter_table("members") as batch:
        batch.add_column(sa.Column("nid_hash", sa.String(64), nullable=True))
        for column in _ENCRYPTED_COLUMNS:
            batch.alter_column(column, type_=sa.Text(), existing_nullable=column not in _NOT_NULL)
    op.create_index(_NID_HASH_INDEX, "members", ["nid_hash"])

    _rewrite_rows(_encrypt, with_hash=True)

    if not _is_sqlite():
        # Ciphertext is randomized, so a unique index on `nid` no longer
        # detects duplicates; enforce the same rule on the blind index.
        op.drop_index(_OLD_NID_INDEX, table_name="members", if_exists=True)
        op.create_index(
            _NEW_NID_INDEX, "members", ["nid_hash"], unique=True,
            postgresql_where=sa.text(_NOT_REJECTED_PG),
        )


def downgrade() -> None:
    if not _is_sqlite():
        op.drop_index(_NEW_NID_INDEX, table_name="members", if_exists=True)

    _rewrite_rows(decrypt_str, with_hash=False)

    op.drop_index(_NID_HASH_INDEX, table_name="members")
    with op.batch_alter_table("members") as batch:
        for column, original in _ENCRYPTED_COLUMNS.items():
            batch.alter_column(column, type_=original, existing_nullable=column not in _NOT_NULL)
        batch.drop_column("nid_hash")

    if not _is_sqlite():
        op.create_index(
            _OLD_NID_INDEX, "members", ["nid"], unique=True,
            postgresql_where=sa.text(_NOT_REJECTED_PG),
        )
