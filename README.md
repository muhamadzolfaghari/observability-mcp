# Sentry and Jaeger MCP for Codex

Register Sentry and Jaeger as separate MCP servers. Sentry supplies the event
and trace ID. Jaeger supplies the spans when it has a matching trace.

## Setup

1. Install the [Sentry CLI](https://cli.sentry.dev/) and Codex CLI. Sign in to
   your Sentry instance through the Sentry CLI:

   ```sh
   sentry auth login --url https://sentry.example.com
   ```

2. Get the full Streamable HTTP MCP URL from your Jaeger administrator or
   your existing Workgra connection. A Jaeger dashboard URL alone does not
   confirm MCP access. For Jaeger's native server, see its
   [MCP configuration](https://www.jaegertracing.io/docs/2.23/ai/mcp-server/).

3. Run this from the checkout, substituting both URLs:

   ```sh
   sh setup.sh https://sentry.example.com https://jaeger.example.com/api/ai/mcp/
   ```

4. If the Jaeger endpoint advertises OAuth, run
   `codex mcp login observability-jaeger`. If it instead requires a bearer
   token, configure the Jaeger entry's `bearer_token_env_var` setting and
   supply the value through your local secret manager before launching Codex.
   Keep credentials out of the endpoint URL and repository.

5. Start a new Codex session. Ask it to look up a Sentry event, extract its
   trace ID, and fetch the corresponding trace from Jaeger. If Jaeger does not
   return a match, check its retention window and whether the same trace ID
   was propagated and sampled.

Sentry uses the official CLI MCP server with inspection tools enabled.
This setup registers local Codex entries. A deployed Workgra instance can
reuse its existing Jaeger connector, but needs a reachable Streamable HTTP
endpoint for Sentry before it can connect independently.
