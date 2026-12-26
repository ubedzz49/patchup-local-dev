# Patch Up local dev stack

Runs the whole Patch Up platform on one machine with Docker: five Fastify services, the Go gateway, Postgres, Redis, an S3-compatible store (SeaweedFS), LiveKit with track egress for recordings, and the Next.js web app, all behind one Caddy entry point on **http://localhost:8089**. It shares nothing with the Unblur stack (different project name, network, volumes, ports and database).

## Layout

The compose file builds each service from a sibling folder, so clone the repos next to this one:

```
patchup-services/
  local-dev/          (this repo)
  gateway/
  identity-service/   case-service/   payment-service/
  meeting-service/    notify-service/
  web/                api-tests/      ui-tests/
```

## Setup

1. Put your secrets in `~/.patchup/secrets.env` (`scripts/make-env.sh` lists the keys it reads).
2. Run `scripts/make-env.sh` to write `.env` and `s3.json`. Both are gitignored.
3. `docker compose up -d --build`
4. Seed demo experts and families: `../api-tests/seed.sh`
5. Open http://localhost:8089. Sign in with any seeded phone; the OTP is shown on screen in this build.

## Routing

| Path | Goes to |
|---|---|
| `/api/*` | gateway, `/api` stripped (`/api/internal/*` answers 404) |
| `/livekit/*` | LiveKit signalling (WebRTC media on UDP 50100-50120) |
| `/patchup-uploads/*` | SeaweedFS, for presigned voice-note and document URLs (Host rewritten) |
| everything else | web app |

## Databases

One Postgres, one schema and one login role per service (`patchup_identity` -> `identity`, and so on). A service can only see its own schema. Migrations run on start, tracked in `schema_migrations` under a per-service advisory lock.

## Development switches

- `OTP_IN_RESPONSE=true`: OTP codes come back in the API response.
- `SMS_PROVIDER=outbox` + `DEV_SMS_INBOX=true`: SMS go to an outbox table, readable at `/dev/sms?phone=...` (a test phone in the browser).
- Payments use the sandbox provider. Razorpay Route / Cashfree come later behind the same interface.

Never expose this stack as production with these switches on.

## Reset

`docker compose down -v && docker compose up -d` wipes all data. Run the seed again afterwards.
