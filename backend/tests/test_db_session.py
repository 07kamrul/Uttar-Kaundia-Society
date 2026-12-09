"""Tests for app.db.session without touching the configured database.

The module is loaded a second time under another name with settings pointing
at a throwaway SQLite file in pytest's tmp_path, so the SQLite connect pragmas
run against a temporary file only.
"""

import importlib.util
from collections.abc import AsyncGenerator
from pathlib import Path
from types import ModuleType, SimpleNamespace

import pytest
from sqlalchemy import text
from sqlalchemy.ext.asyncio import AsyncSession

import app.db.session as real_session

pytestmark = pytest.mark.asyncio


def _load_fresh(monkeypatch: pytest.MonkeyPatch, url: str) -> ModuleType:
    from app.core import config

    monkeypatch.setattr(
        config, "get_settings", lambda: SimpleNamespace(database_url=url)
    )
    spec = importlib.util.spec_from_file_location(
        "app_db_session_isolated", real_session.__file__
    )
    assert spec is not None and spec.loader is not None
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


async def test_get_db_yields_an_async_session() -> None:
    generator: AsyncGenerator[AsyncSession, None] = real_session.get_db()

    session = await generator.__anext__()
    try:
        assert isinstance(session, AsyncSession)
    finally:
        await generator.aclose()


async def test_sqlite_connect_applies_performance_pragmas(
    monkeypatch: pytest.MonkeyPatch, tmp_path: Path
) -> None:
    module = _load_fresh(monkeypatch, f"sqlite+aiosqlite:///{tmp_path / 'tmp.db'}")

    try:
        async with module.engine.connect() as conn:
            journal = (await conn.execute(text("PRAGMA journal_mode"))).scalar()
            synchronous = (await conn.execute(text("PRAGMA synchronous"))).scalar()
            temp_store = (await conn.execute(text("PRAGMA temp_store"))).scalar()
            cache_size = (await conn.execute(text("PRAGMA cache_size"))).scalar()
    finally:
        await module.engine.dispose()

    assert journal == "wal"
    assert synchronous == 1  # NORMAL
    assert temp_store == 2  # MEMORY
    assert cache_size == -16000


async def test_non_sqlite_url_does_not_register_pragma_listener(
    monkeypatch: pytest.MonkeyPatch,
) -> None:
    module = _load_fresh(
        monkeypatch, "postgresql+asyncpg://user:pw@localhost:5432/unused"
    )

    try:
        assert not hasattr(module, "_set_sqlite_pragmas")
        assert module.engine.pool.size() == 5
    finally:
        await module.engine.dispose()
