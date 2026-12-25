#!/bin/sh
set -eu

root=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
if [ ! -f "$root/.env.local" ]; then
  printf '%s\n' 'Copy .env.example to .env.local and fill in the connection values.' >&2
  exit 1
fi

sentry_command=$(command -v sentry)
npx_command=$(command -v npx)
node_command=$(command -v node)

codex mcp add observability-sentry -- /bin/sh "$root/launch.sh" sentry "$sentry_command"
codex mcp add observability-jaeger -- /bin/sh "$root/launch.sh" jaeger "$npx_command" "$node_command"
