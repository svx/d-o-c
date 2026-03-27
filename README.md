# d-o-c

A self-hosted operations hub for small teams. Runs a collaborative workspace, bookmark manager, and service monitor behind a clean landing page — all via Docker Compose, no build tooling required.

## Services

| Service | Port | Description |
|---|---|---|
| Landing page | 80 | Static dashboard linking to all services |
| [Affine](https://affine.pro) | 3010 | Collaborative wiki, notes, and diagrams |
| [Linkwarden](https://linkwarden.app) | 3002 | Bookmark and link archive manager |
| [Uptime Kuma](https://github.com/louislam/uptime-kuma) | 3001 | Service health monitoring |

## Prerequisites

- [Docker](https://www.docker.com/) with Compose v2
- [Task](https://taskfile.dev/) (optional but recommended)

## Installation

**1. Clone the repository**

```bash
git clone https://github.com/svx/d-o-c.git
cd d-o-c
```

**2. Configure secrets**

```bash
cp .env.example .env
```

Edit `.env` and fill in the two required secrets — **postgres will refuse to start if `POSTGRES_PASSWORD` is empty**:

| Variable | Required | Description |
|---|---|---|
| `POSTGRES_PASSWORD` | Yes | Shared database password — do not change after first start |
| `NEXTAUTH_SECRET` | Yes | Random secret for Linkwarden sessions (32+ chars) |
| `NEXTAUTH_URL` | No | Linkwarden's public URL (default: `http://localhost:3002`) |
| `AFFINE_SERVER_HOST` | No | Hostname for Affine (default: `localhost`) |

To generate both secrets in one go:

```bash
sed -i '' \
  "s/changeme-use-a-strong-password/$(openssl rand -hex 20)/" \
  .env
sed -i '' \
  "s/changeme-use-a-random-32-char-string/$(openssl rand -hex 32)/" \
  .env
```

**3. Start all services**

```bash
task up
# or: docker compose up -d
```

On first start, Affine runs a one-shot migration container (`affine-migration`) to initialise its database schema — this is normal and exits automatically.

**4. Open the landing page**

```
http://localhost
```

## Usage

```bash
task up          # Start all services
task down        # Stop all services
task restart     # Restart all services
task pull        # Pull latest images (to update)
task logs        # Follow all logs
task logs -- affine    # Follow logs for a specific service
task status      # Show URLs and container status
task clean       # Remove all containers and volumes (destructive)
```

## macOS auto-startup

To start all services automatically on login:

```bash
task setup:macos
```

To uninstall:

```bash
launchctl unload ~/Library/LaunchAgents/com.doc.docker-compose.plist
rm ~/Library/LaunchAgents/com.doc.docker-compose.plist
```

## Data

All service data is stored in named Docker volumes and persists across restarts and image updates. A shared PostgreSQL instance (with the `pgvector` extension) backs both Affine and Linkwarden under separate databases.

To back up Linkwarden's data:

```bash
docker exec doc-postgres pg_dump -U doc linkwarden > linkwarden-backup.sql
```

To back up Affine's data:

```bash
docker exec doc-postgres pg_dump -U doc affine > affine-backup.sql
```

## Adding a service

1. Add a service block to `docker-compose.yml`
2. Add a named volume if needed
3. If it needs a PostgreSQL database, add `CREATE DATABASE yourdb;` to `docker/init.sql` (only runs on first postgres initialisation — for existing deployments run it manually via `docker exec doc-postgres psql -U doc`)
4. Link to it from `web/index.html`

## Landing page

The landing page is a self-contained `web/index.html` with no build step. Edit it directly — Caddy serves the `web/` directory as static files.
