# syntax=docker/dockerfile:1
#
# SearXNG metasearch engine, configured as a private JSON search backend (e.g. for websearch-mcp).
#
# The build context is the repository root (this file lives in src/), matching the other
# seminolehardrock services; the release workflow builds it with dockerFilePath: src/Dockerfile.
#
# Build:  docker build -f src/Dockerfile -t searxng:1.0.0 .
# Run:    docker run -d --name searxng --env-file src/.env -p 127.0.0.1:8888:8080 searxng:1.0.0
#
# No secrets are baked in: settings.yml carries only static settings, and everything that varies
# per deployment comes from the environment (see src/.env.example). The container refuses to start
# without SEARXNG_SECRET. Changing src/.env needs only a container restart; changing settings.yml
# needs a rebuild.

ARG SEARXNG_VERSION=2026.11.30-ac80ddb03

FROM searxng/searxng:${SEARXNG_VERSION}
ARG SEARXNG_VERSION
ARG VERSION=1.0.0
LABEL org.opencontainers.image.title="searxng" \
      org.opencontainers.image.version="${VERSION}" \
      org.opencontainers.image.description="Private SearXNG instance with the JSON API enabled (upstream ${SEARXNG_VERSION})"

COPY --chown=searxng:searxng src/settings.yml /etc/searxng/settings.yml
COPY --chmod=0755 src/entrypoint.sh /usr/local/bin/searxng-entrypoint.sh

# The upstream image runs as root; the searxng user already owns /etc/searxng and /var/cache/searxng.
USER searxng
ENV SERVER_PORT=8080
EXPOSE 8080

HEALTHCHECK --interval=10s --timeout=3s --start-period=20s --retries=6 \
    CMD wget -qO- "http://127.0.0.1:${SERVER_PORT:-8080}/healthz" >/dev/null || exit 1

ENTRYPOINT ["/usr/local/bin/searxng-entrypoint.sh"]
