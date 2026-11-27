#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."

docker compose down -v >/dev/null 2>&1 || true
docker compose up -d

for i in $(seq 1 60); do
  if docker compose exec -T db pg_isready -U postgres -d bd_geografica >/dev/null 2>&1; then
    break
  fi
  if [ "$i" -eq 60 ]; then
    echo "ERRO: PostGIS não ficou pronto após 60 segundos." >&2
    exit 1
  fi
  sleep 1
done

docker compose exec -T db psql -v ON_ERROR_STOP=1 -U postgres -d bd_geografica -f /sql/schema.sql
docker compose exec -T db psql -v ON_ERROR_STOP=1 -U postgres -d bd_geografica -f /sql/dados.sql
docker compose exec -T db psql -v ON_ERROR_STOP=1 -U postgres -d bd_geografica -f /sql/verificacao.sql

echo "Validação PostGIS concluída sem erros."
