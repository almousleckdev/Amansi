#!/usr/bin/env sh
set -eu

: "${DATABASE_URL:?DATABASE_URL must point at the Railway Postgres service as its superuser}"
: "${AMANSI_APP_DB_PASSWORD:?AMANSI_APP_DB_PASSWORD is required}"
: "${AMANSI_ADMIN_DB_PASSWORD:?AMANSI_ADMIN_DB_PASSWORD is required}"

psql "$DATABASE_URL" \
  --set ON_ERROR_STOP=1 \
  --set app_password="$AMANSI_APP_DB_PASSWORD" \
  --set admin_password="$AMANSI_ADMIN_DB_PASSWORD" \
  --file "$(dirname "$0")/create-roles.sql"
