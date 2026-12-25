# Sentry and Jaeger MCP for Codex

Use Sentry to find an event and its trace ID, then look up that trace in Jaeger.

## Setup

Install Codex, Node.js with npm, and the [Sentry CLI](https://cli.sentry.dev/).

1. Create your local configuration:

   ```sh
   cp -n .env.example .env.local
   chmod 600 .env.local
   ```

2. Edit `.env.local` using shell assignments. Keep values single-quoted and
   fill in these settings:

   | Setting | Value |
   | --- | --- |
   | `SENTRY_URL` | HTTPS base URL of your Sentry instance |
   | `SENTRY_AUTH_TOKEN` | Read-only Sentry API token. Leave empty to use an existing Sentry CLI login. |
   | `JAEGER_MCP_URL` | Complete HTTPS Streamable HTTP MCP endpoint, such as the endpoint configured in Workgra. A dashboard URL alone is insufficient. |
   | `JAEGER_ACCESS_TOKEN` | Bearer token for the Jaeger MCP endpoint, if it requires one. Leave empty for OAuth or an endpoint that does not require credentials. |

   For Jaeger's native endpoint, see the
   [Jaeger MCP configuration](https://www.jaegertracing.io/docs/2.23/ai/mcp-server/).
   Only source a `.env.local` you created or reviewed. Git ignores it.

3. Register or update both entries, then start a new Codex session:

   ```sh
   sh setup.sh
   codex mcp list
   ```

   Setup stores launcher paths in Codex. The launchers reread `.env.local`
   each time, so URL or token changes only need a session restart. If you move
   the checkout, rerun setup.

## Investigate an event

Ask Codex to fetch a Sentry event, extract its trace ID, and look up the trace
in Jaeger. If there is no match, check trace propagation, sampling, and
retention. Sentry exposes its inspection tools, and Jaeger uses its configured
remote MCP server via a local transport bridge.

These entries are for Codex. The same Jaeger MCP endpoint can be shared with
Workgra. A deployed Workgra instance needs its own reachable Sentry MCP endpoint.
