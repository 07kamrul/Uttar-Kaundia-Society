#!/bin/sh
# Deploy-time preflight. Run by entrypoint.sh AFTER ensure_secrets.sh and
# BEFORE migrations, so a misconfigured deploy fails fast with one clear
# "FATAL: ... Fix: ..." line in the Dokploy log instead of a deep traceback
# (or a Swarm task that just reports "exit code 1").
#
# Reads environment variables only; never prints secret values.
set -eu

cd "$(dirname "$0")/.."

fatal=0
pf_log() { echo "[preflight] $*"; }
pf_fatal() { echo "[preflight] FATAL: $1" >&2; echo "[preflight]   Fix: $2" >&2; fatal=1; }

is_dev_env() {
    case "$(echo "${APP_ENV:-development}" | tr '[:upper:]' '[:lower:]' | tr -d ' ')" in
        development|dev|local|test|testing) return 0 ;;
        *) return 1 ;;
    esac
}

pf_log "APP_ENV=${APP_ENV:-development}"

# --- Database -----------------------------------------------------------
db_url="${DATABASE_URL:-}"
if [ -z "$db_url" ]; then
    if is_dev_env; then
        pf_log "WARNING: DATABASE_URL not set; using local SQLite (data is lost on redeploy)."
    else
        pf_fatal "DATABASE_URL is not set." \
                 "Set DATABASE_URL=postgresql+asyncpg://USER:PASS@HOST:5432/DB in the deploy environment."
    fi
else
    case "$db_url" in
        sqlite*)
            is_dev_env || pf_log "WARNING: DATABASE_URL is SQLite outside dev; data is lost on redeploy unless it is on a volume." ;;
        postgresql+asyncpg://*) ;;
        postgres://*|postgresql://*)
            pf_fatal "DATABASE_URL uses a sync driver scheme ('${db_url%%://*}://')." \
                     "Change the prefix to postgresql+asyncpg:// (the app uses async SQLAlchemy)." ;;
        *)
            pf_log "WARNING: unrecognised DATABASE_URL scheme '${db_url%%://*}'." ;;
    esac
fi

# --- Settings + secrets (same validation the app runs at import) ---------
# Prints only the error message, never the values.
if ! settings_err="$(python - <<'PY' 2>&1
import sys
try:
    from app.core.config import get_settings
    settings = get_settings()
except Exception as exc:  # pydantic ValidationError or ValueError
    # Only the messages: str(ValidationError) embeds input values (secrets).
    errors = getattr(exc, "errors", None)
    if callable(errors):
        print(" | ".join(str(e.get("msg", "")) for e in errors())[:600])
    else:
        print(f"{type(exc).__name__}: {exc}"[:600])
    sys.exit(1)
key = settings.field_encryption_key
if key:
    try:
        from cryptography.fernet import Fernet
        Fernet(key.encode())
    except Exception:
        print("FIELD_ENCRYPTION_KEY is not a valid Fernet key (must be 32 url-safe base64 bytes).")
        sys.exit(1)
PY
)"; then
    pf_fatal "app settings rejected: ${settings_err}" \
             "Set the variable named above in the deploy environment (see docs/production-deploy.md)."
fi

if [ "$fatal" -ne 0 ]; then
    pf_log "Aborting startup - fix the FATAL item(s) above and redeploy." >&2
    exit 1
fi
pf_log "OK"
