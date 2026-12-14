# Production deploy from published images

The pipeline is: `git push` → CI builds and publishes Docker images → the
server pulls them and recreates the stack.

## One-time server setup

On the production host, in the deploy directory (the one containing
`docker-compose.yml`):

1. Put the published image names in `.env`:

   ```
   BACKEND_IMAGE=docker.io/<you>/kaundia-backend:latest
   FRONTEND_IMAGE=docker.io/<you>/kaundia-frontend:latest
   ```

   The backend also needs these, or it refuses to start / the browser blocks
   every API call:

   | Variable | Value |
   |---|---|
   | `APP_ENV` | `production` |
   | `SECRET_KEY` | long random string (≥32 chars) |
   | `FIELD_ENCRYPTION_KEY` | Fernet key: `python -c "from cryptography.fernet import Fernet; print(Fernet.generate_key().decode())"`. **Back it up** — losing it makes encrypted member data unrecoverable. Never replace an existing key; rotate via `FIELD_ENCRYPTION_OLD_KEYS`. |
   | `CORS_ORIGINS` | the UI origin(s), comma-separated, e.g. `https://kaundiaui.anshintech.dpdns.org` |

   Symptom of a missing value: the browser reports "No 'Access-Control-Allow-Origin'
   header" on every request — the API crashed at boot and the proxy answered
   instead. Check the backend container log; on a healthy boot it prints
   `[cors] allowed origins: [...]`.

   Only variables listed under `backend.environment` in `docker-compose.yml`
   reach the container; `.env` alone only fills the `${...}` placeholders.

   ### Existing deploy that ran without `APP_ENV` / `FIELD_ENCRYPTION_KEY`

   Such a deploy ran in development mode, so member data is encrypted with a
   key **derived from `JWT_SECRET_KEY`**. Never set `APP_ENV=production` or
   change `JWT_SECRET_KEY` before pinning that key, or the data (and its
   lookup indexes) becomes unreadable. In this order:

   1. Print the key the running deploy uses (still in development mode):

      ```sh
      docker compose -f docker-compose.yml -f docker-compose.prod.yml run --rm --no-deps \
        --entrypoint python backend -c \
        "from app.core.crypto import _primary_key_text; print(_primary_key_text())"
      ```

   2. Put it in `.env` as `FIELD_ENCRYPTION_KEY=<value>` and back it up off
      the server.
   3. Only now set `APP_ENV=production`, a new long random `JWT_SECRET_KEY`
      (logs everyone out once) and `CORS_ORIGINS`, then run
      `./scripts/server-deploy.sh`.

   ### Backend task exits with code 1 (Swarm "rollback paused")

   Read the log first: `docker service logs --tail 100 <backend-service>`
   (Dokploy: app → Logs). Match the first error line:

   | Log line | Fix |
   |---|---|
   | `[secrets] ERROR: ... /app/secrets is not a mounted volume` | Outside dev mode the key must persist. A Dokploy **Application** (plain Swarm service) ignores the `backend_secrets` volume in `docker-compose.yml` — add a volume at `/app/secrets` (Advanced → Volumes), or set `FIELD_ENCRYPTION_KEY` and `SECRET_KEY` in Environment. |
   | `ValueError: JWT secret is using the insecure default` / `FIELD_ENCRYPTION_KEY is not set` | Same as above: set real values, or mount `/app/secrets`. |
   | `[preflight] FATAL: ... Fix: ...` | Startup check (`backend/scripts/preflight.sh`, run automatically by the entrypoint). Do what the `Fix:` line says — e.g. invalid Fernet key, `DATABASE_URL` missing or using `postgres://` instead of `postgresql+asyncpg://`. |
   | `[run] ERROR: host '...' does not resolve` | The backend service is not on the same Docker network as Postgres; attach it, or use the database's internal host name in `DATABASE_URL`. |
   | asyncpg / alembic traceback | `DATABASE_URL` wrong or Postgres unreachable from the service network. |

   ### Frontend build fails at `npm ci`

   The runtime image is now plain nginx (no `npm install -g serve`), so only
   the build stage touches npm. On failure the build log prints the tail of
   npm's own log. If the registry is unreachable from the VPS, set the build
   arg `NPM_REGISTRY` to a mirror (Dokploy: Build → Build Args, e.g.
   `NPM_REGISTRY=https://registry.npmmirror.com/`), or build in CI and deploy
   the published image (`docker-compose.prod.yml`).

   If data already exists, reuse the **existing** encryption key (see the
   section above) — never generate a new one. After fixing, redeploy; if the
   service stays paused, run `docker service update --force <backend-service>`.

2. Get the scripts (they live in the repo, so a checkout of `main` works):
   `scripts/server-deploy.sh` and `scripts/auto-deploy-check.sh`.

## Manual deploy (after a push)

```sh
./scripts/server-deploy.sh
```

Pulls the latest images, rescues/uploads-safety-checks, recreates the stack,
waits for `/health`, and prints deployed image + status.

## Fully automatic deploys

Run the checker every 5 minutes; it only redeploys when the pulled images
actually changed:

```sh
(crontab -l 2>/dev/null; echo '*/5 * * * * /bin/sh /path/to/kaundia/scripts/auto-deploy-check.sh /path/to/kaundia >> /var/log/kaundia-auto-deploy.log 2>&1') | crontab -
```

## Roll back to a known tag

```sh
BACKEND_IMAGE=docker.io/<you>/kaundia-backend:<old-tag> ./scripts/server-deploy.sh
```

`docker-compose.prod.yml` overrides the `build:` sections, so nothing is
compiled on the server.
