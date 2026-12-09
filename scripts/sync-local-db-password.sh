#!/bin/sh
set -eu

COMPOSE="${COMPOSE:-docker compose}"

# Start PostgreSQL first so the password can be updated over its local socket.
# The database volume remains intact; POSTGRES_PASSWORD alone does not update
# an already initialized PostgreSQL data directory.
$COMPOSE up -d db

$COMPOSE exec -T db sh -c '
  until pg_isready -U "$POSTGRES_USER" -d "$POSTGRES_DB" >/dev/null 2>&1; do
    sleep 1
  done
  psql -v ON_ERROR_STOP=1 -U "$POSTGRES_USER" -d "$POSTGRES_DB" -f -
' <<'SQL'
\getenv configured_user POSTGRES_USER
\getenv configured_password POSTGRES_PASSWORD
ALTER ROLE :"configured_user" PASSWORD :'configured_password';
SQL
