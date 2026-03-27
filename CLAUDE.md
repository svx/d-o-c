# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What this repo is

A small-team internal operations hub — a Docker Compose stack that runs four services behind a static landing page. There is no Node.js build tooling, no monorepo, no framework. Everything runs as Docker containers.

## Task commands

```bash
task up            # Start all services (docker compose up -d)
task down          # Stop all services
task restart       # Restart all services
task logs          # Follow all logs; filter with: task logs -- affine
task status        # Print service URLs + docker compose ps
task pull          # Pull latest images (for updates)
task clean         # Destroy all containers, networks, and volumes — prompts first
task setup:macos   # Install macOS LaunchAgent for auto-start on login
```

All task commands are thin wrappers around `docker compose`. You can always use `docker compose` directly.

## Architecture

### Services (`docker-compose.yml`)

| Container | Image | Port | Purpose |
|---|---|---|---|
| `caddy` | `caddy:2-alpine` | 80 | Serves the static landing page from `./web/` |
| `affine` | `ghcr.io/toeverything/affine:stable` | 3010 | Collaborative workspace/wiki |
| `affine-migration` | same as affine | — | One-shot DB migration; `restart: "no"` |
| `redis` | `redis:7-alpine` | internal | Required by Affine |
| `postgres` | `pgvector/pgvector:pg16` | internal | Shared DB: `affine` + `linkwarden` databases |
| `linkwarden` | `ghcr.io/linkwarden/linkwarden:latest` | 3002 | Bookmark manager |
| `uptime-kuma` | `louislam/uptime-kuma:1` | 3001 | Service monitoring |

### Key relationships
- `affine` depends on `postgres` (healthy), `redis` (healthy), and `affine-migration` (completed)
- `linkwarden` depends on `postgres` (healthy)
- `postgres` runs `docker/init.sql` on first start to create the `linkwarden` database; the `affine` database is created via `POSTGRES_DB` env var
- `caddy` volume-mounts `./web` as read-only — no build step needed

### Configuration
- Secrets live in `.env` (copied from `.env.example`). Required vars: `POSTGRES_PASSWORD`, `NEXTAUTH_SECRET`. The postgres password must not change after first start.
- `Caddyfile` at repo root configures the landing page server
- `macos/com.doc.docker-compose.plist` is a LaunchAgent pointing to this repo's directory

### Landing page (`web/`)
Plain HTML + Tailwind CDN. No build step — edit `web/index.html` directly. `web/favicon.svg` is an inline SVG mark. Caddy serves the directory as-is.

## Adding a new service
1. Add the service to `docker-compose.yml` under `services:`
2. Add a named volume under `volumes:` if it needs persistent storage
3. If it needs a database, add a `CREATE DATABASE` statement to `docker/init.sql` (only runs on first postgres init — for existing deployments, run it manually)
4. Update `web/index.html` to link to the new service
