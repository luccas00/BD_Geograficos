#!/usr/bin/env bash
set -euo pipefail

export PGHOST="${DB_HOST:-${POSTGRES_HOST:-${PGHOST:-db}}}"
export PGPORT="${DB_PORT:-${POSTGRES_PORT:-${PGPORT:-5432}}}"
export PGUSER="${DB_USER:-${POSTGRES_USER:-${PGUSER:-postgres}}}"
export PGPASSWORD="${DB_PASSWORD:-${POSTGRES_PASSWORD:-${PGPASSWORD:-postgres}}}"
export PGDATABASE="${DB_NAME:-${POSTGRES_DB:-${PGDATABASE:-geosaude}}}"

echo "=============================================="
echo " GeoSaúde MG - Importação local"
echo "=============================================="

echo "[1/4] Aguardando PostgreSQL..."

until pg_isready \
    -h "$PGHOST" \
    -p "$PGPORT" \
    -U "$PGUSER" \
    -d "$PGDATABASE" >/dev/null 2>&1
do
    sleep 2
done

echo "[2/4] Inicializando schema PostGIS..."

psql \
    -v ON_ERROR_STOP=1 \
    -h "$PGHOST" \
    -p "$PGPORT" \
    -U "$PGUSER" \
    -d "$PGDATABASE" \
    -f /sql/001_schema.sql

echo "[3/4] Importando dados locais..."

python3 /app/import_local.py

echo "[4/4] Importação concluída."
