# searxng

A private [SearXNG](https://docs.searxng.org) instance with the JSON API enabled, packaged as its own
image. It is the default search backend for `websearch-mcp`.

| File | Purpose |
|---|---|
| `src/Dockerfile` | Extends the pinned upstream image, bakes in `settings.yml`, runs as the `searxng` user, adds a healthcheck. |
| `src/settings.yml` | Static settings (JSON format on, safe search, limiter off). Change it, then rebuild. |
| `src/entrypoint.sh` | Refuses to start without a `SEARXNG_SECRET` of 32+ characters or with a non-numeric `SERVER_PORT`, which it passes to SearXNG as `SEARXNG_PORT`. |
| `src/.env.example` | Every runtime setting, documented. Copy to `src/.env` (git-ignored). |

## Run

```sh
cp src/.env.example src/.env
sed -i '' "s/^SEARXNG_SECRET=$/SEARXNG_SECRET=$(openssl rand -hex 32)/" src/.env   # GNU sed: drop ''

docker build -f src/Dockerfile -t searxng:1.0.0 .
docker run -d --name searxng --env-file src/.env -p 127.0.0.1:8888:8080 searxng:1.0.0

curl -s http://127.0.0.1:8888/healthz                              # OK
curl -s "http://127.0.0.1:8888/search?q=golang&format=json" | head -c 300
```

## Change settings

- **Runtime settings** (`src/.env`): edit, then recreate the container. No rebuild needed.
  `docker rm -f searxng && docker run -d --name searxng --env-file src/.env -p 127.0.0.1:8888:8080 searxng:1.0.0`
- **Static settings** (`src/settings.yml`): edit, rebuild the image, recreate the container.
- **Upgrade SearXNG**: `docker build --build-arg SEARXNG_VERSION=<tag> -f src/Dockerfile -t searxng:<version> .`

`SEARXNG_*` variables override `settings.yml`. Do not quote values in `src/.env`, and comment out
optional settings rather than leaving them empty: an empty line still sets the variable.

## Use from websearch-mcp

Point the MCP server at this instance with `SEARXNG_URL`, e.g. `http://127.0.0.1:8888` when both run
on the host, or `http://searxng:8080` when they share a Docker network.
