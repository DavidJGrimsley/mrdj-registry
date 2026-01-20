# mrdj-registry

Lightweight registry service that returns a static list of servers for the portfolio website.

## Endpoints

- `GET /secret/registry.json` — registry payload
- `GET /health` — health check

## Run locally

```bash
npm install
npm start
```

Default port: `4010` (binds to `127.0.0.1`). Override with `PORT`.

## Registry format

`registry.json` contains:

```json
{
  "version": "1.0.0",
  "updatedAt": "2026-01-20T00:00:00.000Z",
  "servers": [
    { "id": "mrdj-app-mcp", "type": "mcp", "portfolioUrl": "https://.../portfolio.json" }
  ]
}
```

## Deploy notes

Use nginx to expose `/secret/registry.json` to this service (localhost port `4010`).
Restart the service after editing `registry.json`.
