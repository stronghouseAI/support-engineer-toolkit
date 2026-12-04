#!/usr/bin/env bash
# Loads (or reloads) the practice database inside the Docker container.
# Safe to re-run: the schema drops and recreates every table.
set -euo pipefail

echo "Waiting for Postgres..."
until docker exec dialer-db pg_isready -U support -d dialer >/dev/null 2>&1; do sleep 1; done

docker exec dialer-db psql -U support -d dialer -q -f /db/schema.sql
docker exec dialer-db psql -U support -d dialer -q -f /db/seed.sql

echo "Done. Connect with: psql -h localhost -U support -d dialer   (password: support)"
