#!/bin/sh
set -eu

if [ "$#" -ne 2 ]; then
  printf '%s\n' 'Usage: sh setup.sh <https-sentry-base-url> <https-jaeger-mcp-url>' >&2
  exit 2
fi

for endpoint in "$@"; do
  case "$endpoint" in
    https://?*) ;;
    *) printf '%s\n' 'Both endpoints must use HTTPS.' >&2; exit 2 ;;
  esac
done

command -v codex >/dev/null
command -v sentry >/dev/null
sentry_command=$(command -v sentry)

for name in observability-sentry observability-jaeger; do
  if codex mcp get "$name" >/dev/null 2>&1; then
    printf 'MCP entry already exists: %s\n' "$name" >&2
    exit 1
  fi
done

codex mcp add observability-sentry --env "SENTRY_URL=$1" -- "$sentry_command" mcp --skills inspect
if ! codex mcp add observability-jaeger --url "$2"; then
  codex mcp remove observability-sentry
  exit 1
fi
