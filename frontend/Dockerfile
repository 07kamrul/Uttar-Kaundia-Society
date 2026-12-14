# syntax=docker/dockerfile:1.7
FROM node:22-alpine AS build

WORKDIR /app

# Angular builds run on the VPS itself (Dokploy builds on the host). Cap the
# Node heap so ng build cannot starve the whole server.
ENV NODE_OPTIONS=--max-old-space-size=1536

# The VPS link to the npm registry is flaky (ECONNRESET mid-download). Retry
# harder, wait longer, and open fewer parallel sockets. Override the registry
# with a mirror via build arg NPM_REGISTRY if npmjs.org is unreachable.
ARG NPM_REGISTRY=https://registry.npmjs.org/
ENV NPM_CONFIG_REGISTRY=${NPM_REGISTRY} \
    NPM_CONFIG_FETCH_RETRIES=5 \
    NPM_CONFIG_FETCH_RETRY_MINTIMEOUT=20000 \
    NPM_CONFIG_FETCH_RETRY_MAXTIMEOUT=120000 \
    NPM_CONFIG_FETCH_TIMEOUT=600000 \
    NPM_CONFIG_MAXSOCKETS=4 \
    NPM_CONFIG_AUDIT=false \
    NPM_CONFIG_FUND=false \
    NPM_CONFIG_UPDATE_NOTIFIER=false

COPY package.json package-lock.json ./

# BuildKit cache mount keeps downloaded tarballs between builds. On failure,
# print the tail of npm's debug log so the real cause shows in the deploy log.
RUN --mount=type=cache,target=/root/.npm \
    for attempt in 1 2 3 4 5; do \
      npm ci --prefer-offline && exit 0; \
      echo "npm ci failed (attempt $attempt/5). Last npm log lines:"; \
      tail -n 30 "$(ls -t /root/.npm/_logs/*.log 2>/dev/null | head -n1)" 2>/dev/null || true; \
      sleep $((attempt * 15)); \
    done; \
    echo "npm ci failed after 5 attempts - registry unreachable? Set build arg NPM_REGISTRY to a mirror."; \
    exit 1

COPY . .
RUN npm run build -- --configuration production

# ---- Runtime stage ----
# Plain nginx: nothing is downloaded from npm here, so the registry can't
# break this stage (the old `npm install -g serve` step is gone).
FROM nginx:1.27-alpine AS runtime

RUN rm -f /etc/nginx/conf.d/default.conf
COPY nginx.conf /etc/nginx/conf.d/app.conf
COPY --from=build /app/dist/frontend/browser /usr/share/nginx/html

EXPOSE 2001

HEALTHCHECK --interval=30s --timeout=5s --start-period=10s --retries=3 \
  CMD wget -qO- http://127.0.0.1:2001/ >/dev/null || exit 1

CMD ["nginx", "-g", "daemon off;"]
