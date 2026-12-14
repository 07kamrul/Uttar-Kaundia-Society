# syntax=docker/dockerfile:1.7
FROM node:22-alpine AS build

WORKDIR /app

# Angular builds run on the VPS itself (Dokploy builds on the host). An
# uncapped Node heap can spike to multiple GB during ng build and was the
# likely OOM-killer trigger; cap the heap so the build degrades on its own
# instead of starving the whole server.
ENV NODE_OPTIONS=--max-old-space-size=1536

# The VPS link to the npm registry is flaky (ECONNRESET mid-download). Retry
# harder, wait longer, and open fewer parallel sockets so a blip doesn't
# abort the whole build.
ENV NPM_CONFIG_FETCH_RETRIES=5 \
    NPM_CONFIG_FETCH_RETRY_MINTIMEOUT=20000 \
    NPM_CONFIG_FETCH_RETRY_MAXTIMEOUT=120000 \
    NPM_CONFIG_FETCH_TIMEOUT=600000 \
    NPM_CONFIG_MAXSOCKETS=4 \
    NPM_CONFIG_AUDIT=false \
    NPM_CONFIG_FUND=false \
    NPM_CONFIG_UPDATE_NOTIFIER=false

COPY package.json package-lock.json ./

# BuildKit cache mount keeps downloaded tarballs between builds; the loop
# retries the full install up to 3 times with backoff.
RUN --mount=type=cache,target=/root/.npm \
    for attempt in 1 2 3; do \
      npm ci --prefer-offline && exit 0; \
      echo "npm ci failed (attempt $attempt), retrying..."; \
      sleep $((attempt * 10)); \
    done; \
    exit 1

COPY . .
RUN npm run build -- --configuration production

# ---- Runtime stage ----
FROM node:22-alpine AS runtime

WORKDIR /app

ENV NPM_CONFIG_FETCH_RETRIES=5 \
    NPM_CONFIG_FETCH_RETRY_MINTIMEOUT=20000 \
    NPM_CONFIG_FETCH_RETRY_MAXTIMEOUT=120000 \
    NPM_CONFIG_FETCH_TIMEOUT=600000 \
    NPM_CONFIG_UPDATE_NOTIFIER=false

RUN --mount=type=cache,target=/root/.npm \
    for attempt in 1 2 3; do \
      npm install -g serve@14 && exit 0; \
      echo "serve install failed (attempt $attempt), retrying..."; \
      sleep $((attempt * 10)); \
    done; \
    exit 1

COPY --from=build /app/dist/frontend/browser ./browser

EXPOSE 2001

HEALTHCHECK --interval=30s --timeout=5s --start-period=10s --retries=3 \
  CMD wget -qO- http://localhost:2001/ || exit 1

CMD ["serve", "-s", "browser", "-l", "2001"]
