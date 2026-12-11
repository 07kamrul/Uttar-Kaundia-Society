#!/bin/sh
# Deploy-time secret bootstrap. Sourced by entrypoint.sh (not executed) so the
# exported values reach migrations, seeding and uvicorn.
#
# The app refuses to start outside dev without FIELD_ENCRYPTION_KEY and a real
# SECRET_KEY (app/core/config.py). For each secret, in order:
#   1. a value set in the deploy env (Dokploy -> Environment) always wins;
#   2. otherwise it is loaded from $SECRETS_DIR/<name>, persisted on a volume;
#   3. otherwise (first deploy) it is generated once and saved there.
#
# Generated secrets MUST outlive the container: a new FIELD_ENCRYPTION_KEY on
# every redeploy would make all encrypted member data unreadable. So step 3
# only runs when $SECRETS_DIR is a mounted volume; otherwise startup aborts
# with instructions instead of silently creating a throwaway key.
#
# $SECRETS_DIR is deliberately NOT inside the uploads volume: /uploads is
# served over HTTP, and keys must not sit next to the files they encrypt.

SECRETS_DIR="${SECRETS_DIR:-/app/secrets}"
INSECURE_JWT_DEFAULT="insecure-dev-secret-change-me"

secrets_log() { echo "[secrets] $*"; }

secrets_is_dev_env() {
    case "$(echo "${APP_ENV:-development}" | tr '[:upper:]' '[:lower:]' | tr -d ' ')" in
        development|dev|local|test|testing) return 0 ;;
        *) return 1 ;;
    esac
}

secrets_dir_is_volume() {
    grep -qs " ${SECRETS_DIR} " /proc/mounts
}

secrets_generate() {
    case "$1" in
        fernet) python -c "from cryptography.fernet import Fernet; print(Fernet.generate_key().decode())" ;;
        token) python -c "import secrets; print(secrets.token_urlsafe(64))" ;;
    esac
}

# ensure_secret ENV_NAME FILE_NAME KIND [ALT_ENV_NAME]
ensure_secret() {
    env_name="$1"; file_name="$2"; kind="$3"; alt_env_name="${4:-}"
    current="$(printenv "$env_name" || true)"
    if [ -z "$current" ] && [ -n "$alt_env_name" ]; then
        current="$(printenv "$alt_env_name" || true)"
    fi
    if [ -n "$current" ] && [ "$current" != "$INSECURE_JWT_DEFAULT" ]; then
        secrets_log "${env_name}: using value from deploy environment"
        return 0
    fi

    secret_file="${SECRETS_DIR}/${file_name}"
    if [ -s "$secret_file" ]; then
        export "$env_name=$(cat "$secret_file")"
        secrets_log "${env_name}: loaded from ${secret_file}"
        return 0
    fi

    if ! secrets_dir_is_volume; then
        secrets_log "ERROR: ${env_name} is not set and ${SECRETS_DIR} is not a mounted volume." >&2
        secrets_log "ERROR: Either set ${env_name} in the deploy environment, or mount a persistent" >&2
        secrets_log "ERROR: volume at ${SECRETS_DIR} (Dokploy: Advanced -> Volumes) so it can be generated once." >&2
        exit 1
    fi

    value="$(secrets_generate "$kind")"
    (umask 077 && printf '%s' "$value" > "$secret_file")
    export "$env_name=$value"
    secrets_log "${env_name}: generated and saved to ${secret_file}"
    secrets_log "IMPORTANT: back up ${secret_file} off the server - it cannot be regenerated."
}

if secrets_is_dev_env; then
    secrets_log "APP_ENV=${APP_ENV:-development} is a dev environment; skipping secret bootstrap"
else
    mkdir -p "$SECRETS_DIR"
    chmod 700 "$SECRETS_DIR"
    ensure_secret FIELD_ENCRYPTION_KEY field_encryption_key fernet
    ensure_secret SECRET_KEY secret_key token JWT_SECRET_KEY
fi
