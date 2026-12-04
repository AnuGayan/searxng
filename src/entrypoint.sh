#!/bin/sh
# Validates the environment, then hands over to the stock SearXNG entrypoint.
#
# SearXNG itself only rejects the literal placeholder secret, so an empty SEARXNG_SECRET= line in
# an env file would otherwise start the instance with a blank secret.
#
# The listen port is configured as SERVER_PORT, like the other services; it is passed on as
# SEARXNG_PORT, which the upstream entrypoint hands to the Granian web server. Any SEARXNG_PORT set
# directly is overridden, so the healthcheck and the server always agree on the port.
set -eu

secret="${SEARXNG_SECRET:-}"
if [ "${#secret}" -lt 32 ]; then
    echo "searxng: SEARXNG_SECRET must be at least 32 characters; generate one with: openssl rand -hex 32" >&2
    exit 1
fi

port="${SERVER_PORT:-8080}"
case "$port" in
    *[!0-9]*)
        echo "searxng: SERVER_PORT must be a port number, got '${port}'" >&2
        exit 1
        ;;
esac
export SEARXNG_PORT="$port"

exec /usr/local/searxng/entrypoint.sh "$@"
