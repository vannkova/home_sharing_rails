#!/bin/bash
set -e

echo "Waiting for DATABASE_URL..."
until [ -n "$DATABASE_URL" ]; do
  sleep 1
done

PG_HOST=$(ruby -ruri -e 'puts URI(ENV["DATABASE_URL"]).host')
PG_PORT=$(ruby -ruri -e 'puts URI(ENV["DATABASE_URL"]).port || 5432')

echo "Diagnostics:"
echo "  PG_HOST=$PG_HOST PG_PORT=$PG_PORT"
echo "  getent ahosts:"
getent ahosts "$PG_HOST" || echo "  (DNS lookup failed)"
echo "  /etc/resolv.conf:"
cat /etc/resolv.conf || true

echo "Waiting for Postgres to accept connections..."
ATTEMPTS=0
until pg_isready -d "$DATABASE_URL" -t 3; do
  ATTEMPTS=$((ATTEMPTS + 1))
  if [ "$ATTEMPTS" -ge 30 ]; then
    echo "Postgres not reachable after 30 attempts."
    exit 1
  fi
  echo "  attempt $ATTEMPTS — waiting 2s..."
  sleep 2
done

echo "Postgres is ready. Running db:prepare..."
bundle exec rails db:prepare

echo "Running db:seed..."
bundle exec rails db:seed

echo "Starting server..."
exec bundle exec rails server -b 0.0.0.0 -p "${PORT:-3000}"