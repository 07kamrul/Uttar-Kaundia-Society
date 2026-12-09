"""Field-level encryption of member personal data at rest."""

import pytest
from cryptography.fernet import Fernet
from sqlalchemy import text
from sqlalchemy.ext.asyncio import AsyncSession

from app.core import crypto
from app.models.member import Member, MemberStatus

PLAIN_NID = "1990123456789"


def _member(**overrides: str) -> Member:
    fields = dict(
        member_id=None, status=MemberStatus.PENDING, full_name="Test Member",
        father_or_husband="Father Name", mother="Mother Name", dob="1990-01-01",
        nationality="Bangladeshi", occupation="Farmer", nid=PLAIN_NID,
        mobile="+8801700000000", gender="পুরুষ", email="m@example.com",
        admission_fee="1000", subscription="500", receipt_no="R-1",
        payment_method="cash", submission_date="2026-01-01",
        permanent_house="House 7", urgent_contact_mobile="+8801800000000",
    )
    fields.update(overrides)
    return Member(**fields)


@pytest.mark.unit
def test_encrypt_round_trips_and_is_randomized() -> None:
    first = crypto.encrypt_str(PLAIN_NID)
    second = crypto.encrypt_str(PLAIN_NID)

    assert first != second
    assert first.startswith(crypto.CIPHERTEXT_PREFIX)
    assert PLAIN_NID not in first
    assert crypto.decrypt_str(first) == PLAIN_NID


@pytest.mark.unit
def test_decrypt_passes_legacy_plaintext_through() -> None:
    # Rows written before the data migration ran are still plaintext.
    assert crypto.decrypt_str("legacy value") == "legacy value"


@pytest.mark.unit
def test_decrypt_with_rotated_out_key(monkeypatch: pytest.MonkeyPatch) -> None:
    old_key = Fernet.generate_key().decode()
    old_token = crypto.CIPHERTEXT_PREFIX + Fernet(old_key.encode()).encrypt(b"secret").decode()
    monkeypatch.setattr(crypto, "_fernet", crypto.build_fernet(Fernet.generate_key().decode(), old_key))

    assert crypto.decrypt_str(old_token) == "secret"


@pytest.mark.unit
def test_blind_index_is_deterministic_and_keyed() -> None:
    assert crypto.blind_index(PLAIN_NID) == crypto.blind_index(PLAIN_NID)
    assert crypto.blind_index(PLAIN_NID) != crypto.blind_index("1990123456780")
    assert PLAIN_NID not in crypto.blind_index(PLAIN_NID)


@pytest.mark.unit
def test_build_fernet_rejects_malformed_key() -> None:
    with pytest.raises(ValueError):
        crypto.build_fernet("not-a-fernet-key")


@pytest.mark.integration
async def test_member_pii_is_stored_encrypted(db_session: AsyncSession) -> None:
    member = _member()
    db_session.add(member)
    await db_session.commit()

    raw = (
        await db_session.execute(
            text("SELECT nid, dob, father_or_husband, permanent_house, urgent_contact_mobile, nid_hash "
                 "FROM members WHERE id = :id"),
            {"id": member.id},
        )
    ).one()

    for value in raw[:5]:
        assert value.startswith(crypto.CIPHERTEXT_PREFIX)
    assert PLAIN_NID not in raw.nid
    assert raw.nid_hash == crypto.blind_index(PLAIN_NID)


@pytest.mark.integration
async def test_member_pii_reads_back_as_plaintext(db_session: AsyncSession) -> None:
    member = _member()
    db_session.add(member)
    await db_session.commit()
    member_id = member.id
    db_session.expire_all()

    loaded = await db_session.get(Member, member_id, populate_existing=True)

    assert loaded is not None
    assert loaded.nid == PLAIN_NID
    assert loaded.permanent_house == "House 7"
    assert loaded.permanent_road is None


@pytest.mark.integration
async def test_nid_hash_follows_nid_updates(db_session: AsyncSession) -> None:
    member = _member()
    db_session.add(member)
    await db_session.commit()

    member.nid = "1111222233334"
    await db_session.commit()

    assert member.nid_hash == crypto.blind_index("1111222233334")


@pytest.mark.integration
def test_migration_encrypts_existing_rows_and_downgrade_restores_them() -> None:
    import importlib.util
    from pathlib import Path

    import sqlalchemy as sa
    from alembic.migration import MigrationContext
    from alembic.operations import Operations

    path = next((Path(__file__).resolve().parent.parent / "alembic" / "versions").glob("a7c3e9f1b2d4_*.py"))
    spec = importlib.util.spec_from_file_location("mig_encrypt_pii", path)
    migration = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(migration)

    engine = sa.create_engine("sqlite://")
    columns = ", ".join(f"{c} TEXT" for c in migration._ENCRYPTED_COLUMNS)
    with engine.begin() as conn:
        conn.execute(sa.text(f"CREATE TABLE members (id INTEGER PRIMARY KEY, {columns})"))
        conn.execute(sa.text(
            "INSERT INTO members (id, nid, dob, father_or_husband, mother, permanent_house) "
            "VALUES (1, :nid, '1990-01-01', 'F', 'M', NULL)"
        ), {"nid": PLAIN_NID})

    def run(fn) -> None:
        with engine.begin() as conn, Operations.context(MigrationContext.configure(conn)):
            fn()

    run(migration.upgrade)
    with engine.connect() as conn:
        row = conn.execute(sa.text("SELECT nid, dob, permanent_house, nid_hash FROM members")).one()
    assert row.nid.startswith(crypto.CIPHERTEXT_PREFIX)
    assert crypto.decrypt_str(row.dob) == "1990-01-01"
    assert row.permanent_house is None
    assert row.nid_hash == crypto.blind_index(PLAIN_NID)

    run(migration.downgrade)
    with engine.connect() as conn:
        restored = conn.execute(sa.text("SELECT nid, dob FROM members")).one()
        names = [c["name"] for c in sa.inspect(conn).get_columns("members")]
    assert restored.nid == PLAIN_NID
    assert restored.dob == "1990-01-01"
    assert "nid_hash" not in names


@pytest.mark.integration
async def test_duplicate_check_matches_legacy_plaintext_row_before_migration(
    db_session: AsyncSession,
) -> None:
    """Between deploying the code and running the migration, existing rows hold a
    plaintext NID and no nid_hash; the duplicate check must still catch them."""
    from fastapi import HTTPException

    from app.services.application_form import _reject_duplicate_submission

    member = _member(status=MemberStatus.PENDING)
    db_session.add(member)
    await db_session.commit()
    await db_session.execute(
        text("UPDATE members SET nid = :nid, nid_hash = NULL WHERE id = :id"),
        {"nid": PLAIN_NID, "id": member.id},
    )
    await db_session.commit()

    with pytest.raises(HTTPException) as exc:
        await _reject_duplicate_submission(db_session, PLAIN_NID, "+8801999999999", "other@example.com")

    assert exc.value.status_code == 409
