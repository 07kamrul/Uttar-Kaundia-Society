"""Tests for scripts/preflight.sh, the deploy-time config check run by entrypoint.sh."""

import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

import pytest

pytestmark = pytest.mark.unit

BACKEND_DIR = Path(__file__).resolve().parents[1]
SCRIPT = BACKEND_DIR / "scripts" / "preflight.sh"
SH = shutil.which("sh")

# Test-only values, not secrets.
VALID_FERNET_KEY = "dGVzdC1vbmx5LWZpZWxkLWVuY3J5cHRpb24ta2V5LTA="
STRONG_SECRET = "s" * 64
ASYNC_DB_URL = "postgresql+asyncpg://user:pass@db:5432/app"

_CONTROLLED_KEYS = (
    "APP_ENV",
    "DATABASE_URL",
    "SECRET_KEY",
    "JWT_SECRET_KEY",
    "FIELD_ENCRYPTION_KEY",
)

skip_without_sh = pytest.mark.skipif(SH is None, reason="POSIX sh not available")


def run_preflight(**env_overrides: str) -> subprocess.CompletedProcess[str]:
    """Run preflight.sh with a controlled env; `python` resolves to this interpreter."""
    base_env = {k: v for k, v in os.environ.items() if k not in _CONTROLLED_KEYS}
    # Some interpreters (e.g. python.org 3.14 on macOS) ship `python3` but no
    # `python` alias; preflight.sh invokes plain `python`, so shim it.
    python_dir = Path(tempfile.mkdtemp(prefix="pf-python-"))
    # A wrapper (not a symlink): a symlinked venv interpreter outside the venv
    # can't find pyvenv.cfg and loses the venv's site-packages.
    shim = python_dir / "python"
    shim.write_text(f'#!/bin/sh\nexec "{sys.executable}" "$@"\n')
    shim.chmod(0o755)
    env = {
        **base_env,
        "PATH": str(python_dir) + os.pathsep + str(Path(sys.executable).parent) + os.pathsep + base_env.get("PATH", ""),
        # Explicit empties override any developer .env file.
        "SECRET_KEY": "",
        "JWT_SECRET_KEY": "",
        "FIELD_ENCRYPTION_KEY": "",
        **env_overrides,
    }
    return subprocess.run(
        [SH, str(SCRIPT)],
        cwd=BACKEND_DIR,
        env=env,
        capture_output=True,
        text=True,
        timeout=60,
        check=False,  # tests assert on the exit code themselves
    )


def output_of(result: subprocess.CompletedProcess[str]) -> str:
    return result.stdout + result.stderr


@skip_without_sh
def test_passes_for_valid_production_config():
    result = run_preflight(
        APP_ENV="production",
        DATABASE_URL=ASYNC_DB_URL,
        SECRET_KEY=STRONG_SECRET,
        FIELD_ENCRYPTION_KEY=VALID_FERNET_KEY,
    )

    assert result.returncode == 0, output_of(result)
    assert "[preflight] OK" in result.stdout


@skip_without_sh
def test_passes_in_dev_without_database_url_and_warns():
    result = run_preflight(APP_ENV="development", DATABASE_URL="")

    assert result.returncode == 0, output_of(result)
    assert "WARNING: DATABASE_URL not set" in result.stdout


@skip_without_sh
def test_fails_in_production_when_encryption_key_missing():
    result = run_preflight(
        APP_ENV="production",
        DATABASE_URL=ASYNC_DB_URL,
        SECRET_KEY=STRONG_SECRET,
    )

    assert result.returncode == 1
    assert "FATAL: app settings rejected" in result.stderr
    assert "FIELD_ENCRYPTION_KEY is not set" in result.stderr


@skip_without_sh
def test_fails_in_production_when_database_url_missing():
    result = run_preflight(
        APP_ENV="production",
        DATABASE_URL="",
        SECRET_KEY=STRONG_SECRET,
        FIELD_ENCRYPTION_KEY=VALID_FERNET_KEY,
    )

    assert result.returncode == 1
    assert "FATAL: DATABASE_URL is not set." in result.stderr


@skip_without_sh
@pytest.mark.parametrize("scheme", ["postgres", "postgresql"])
def test_fails_for_sync_postgres_scheme(scheme: str):
    result = run_preflight(
        APP_ENV="production",
        DATABASE_URL=f"{scheme}://user:pass@db:5432/app",
        SECRET_KEY=STRONG_SECRET,
        FIELD_ENCRYPTION_KEY=VALID_FERNET_KEY,
    )

    assert result.returncode == 1
    assert "uses a sync driver scheme" in result.stderr
    assert "postgresql+asyncpg://" in result.stderr


@skip_without_sh
def test_fails_for_invalid_fernet_key():
    result = run_preflight(
        APP_ENV="production",
        DATABASE_URL=ASYNC_DB_URL,
        SECRET_KEY=STRONG_SECRET,
        FIELD_ENCRYPTION_KEY="not-a-fernet-key",
    )

    assert result.returncode == 1
    assert "not a valid Fernet key" in result.stderr


@skip_without_sh
def test_never_prints_secret_values():
    secret = "very-distinctive-secret-value-" + "x" * 40
    result = run_preflight(
        APP_ENV="production",
        DATABASE_URL=ASYNC_DB_URL,
        SECRET_KEY=secret,
        FIELD_ENCRYPTION_KEY="",  # forces the settings-rejected path
    )

    assert result.returncode == 1
    assert secret not in output_of(result)
    assert "pass@db" not in output_of(result)
