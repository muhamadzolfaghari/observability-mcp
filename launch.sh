#!/bin/sh
set -eu

root=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
# The file is local shell configuration. Export only the token for this server.
. "$root/.env.local"

require_https() {
  case "$1" in
    https://?*) ;;
    *) printf '%s\n' 'Set an HTTPS endpoint in .env.local.' >&2; exit 1 ;;
  esac
}

case "$1" in
  sentry)
    require_https "${SENTRY_URL:-}"
    unset JAEGER_ACCESS_TOKEN
    export SENTRY_URL SENTRY_AUTH_TOKEN
    exec "$2" mcp --skills inspect
    ;;
  jaeger)
    require_https "${JAEGER_MCP_URL:-}"
    unset SENTRY_AUTH_TOKEN
    export PATH="$(dirname -- "$3"):$PATH"
    if [ -n "${JAEGER_ACCESS_TOKEN:-}" ]; then
      export JAEGER_ACCESS_TOKEN
      exec "$2" --yes mcp-remote@0.19.1 "$JAEGER_MCP_URL" --transport http-only \
        --header 'Authorization: Bearer ${JAEGER_ACCESS_TOKEN}'
    fi
    exec "$2" --yes mcp-remote@0.19.1 "$JAEGER_MCP_URL" --transport http-only
    ;;
  *)
    printf '%s\n' 'Unknown MCP server.' >&2
    exit 2
    ;;
esac
