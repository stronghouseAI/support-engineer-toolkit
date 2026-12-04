#!/usr/bin/env bash
# Loads (or reloads) the practice database inside the Docker container.
# Safe to re-run: the schema drops and recreates every table.
set -euo pipefail

# On first start the postgres image runs a temporary server (socket only) to initialise
# the database, shuts it down, then starts the real one. Checking over TCP (-h 127.0.0.1)
# only succeeds once the real server is up, so we don't connect mid-restart.
echo "Waiting for Postgres..."
for i in $(seq 60); do
  if docker exec dialer-db pg_isready -h 127.0.0.1 -U support -d dialer >/dev/null 2>&1; then
    break
  fi
  if [ "$i" -eq 60 ]; then
    echo "Postgres didn't come up after 60s. Check: docker logs dialer-db" >&2
    exit 1
  fi
  sleep 1
done

docker exec -e PGPASSWORD=support dialer-db psql -h 127.0.0.1 -U support -d dialer -q -v ON_ERROR_STOP=1 -f /db/schema.sql
docker exec -e PGPASSWORD=support dialer-db psql -h 127.0.0.1 -U support -d dialer -q -v ON_ERROR_STOP=1 -f /db/seed.sql

echo "Done. Connect with: docker exec -it dialer-db psql -U support -d dialer"
