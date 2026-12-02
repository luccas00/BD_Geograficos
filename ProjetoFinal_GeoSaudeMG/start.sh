#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")"

port_in_use() {
  local port="$1"
  if command -v lsof >/dev/null 2>&1; then
    lsof -iTCP:"$port" -sTCP:LISTEN >/dev/null 2>&1
    return $?
  fi
  if command -v nc >/dev/null 2>&1; then
    nc -z localhost "$port" >/dev/null 2>&1
    return $?
  fi
  return 1
}

free_port() {
  local port="$1"
  while port_in_use "$port"; do port=$((port + 1)); done
  echo "$port"
}

# Libera as portas do próprio projeto antes de recalculá-las.
docker compose --profile admin down --remove-orphans >/dev/null 2>&1 || true

APP_PORT=$(free_port 8080)
DB_PORT=$(free_port 55433)
PGADMIN_PORT=$(free_port 5051)

cat > .env <<ENVEOF
APP_PORT=$APP_PORT
DB_PORT=$DB_PORT
PGADMIN_PORT=$PGADMIN_PORT
ENVEOF

export APP_PORT DB_PORT PGADMIN_PORT

echo "=============================================="
echo " GeoSaúde MG"
echo "=============================================="
echo "Aplicação: http://localhost:$APP_PORT"
echo "PostgreSQL: localhost:$DB_PORT"
echo ""

echo "[1/4] Construindo imagens Docker..."
docker compose build

echo "[2/4] Iniciando PostGIS..."
docker compose up -d db

echo "[3/4] Carregando dados públicos IBGE + CNES..."
docker compose up -d importer
IMPORTER_ID=$(docker compose ps -a -q importer)

docker compose logs -f importer &
LOG_PID=$!
IMPORT_EXIT=$(docker wait "$IMPORTER_ID")
kill "$LOG_PID" >/dev/null 2>&1 || true
wait "$LOG_PID" 2>/dev/null || true

if [ "$IMPORT_EXIT" != "0" ]; then
  echo ""
  echo "ERRO: a importação terminou com código $IMPORT_EXIT."
  echo "Consulte: docker compose logs importer"
  exit "$IMPORT_EXIT"
fi

echo "[4/4] Iniciando aplicação..."
docker compose up -d app

URL="http://localhost:$APP_PORT"
if command -v curl >/dev/null 2>&1; then
  for _ in $(seq 1 30); do
    if curl -fsS "$URL/api/health" >/dev/null 2>&1; then break; fi
    sleep 1
  done
fi
echo ""
echo "=============================================="
echo " AMBIENTE PRONTO"
echo "=============================================="
echo "Portal: $URL"
echo ""
echo "QGIS/PostgreSQL (opcional):"
echo "Host: localhost"
echo "Porta: $DB_PORT"
echo "Banco: geosaude"
echo "Usuário: postgres"
echo "Senha: postgres"
echo ""
echo "Para abrir pgAdmin opcionalmente: ./admin.sh"
echo "=============================================="

case "$(uname -s)" in
  Darwin) open "$URL" >/dev/null 2>&1 || true ;;
  Linux)
    if command -v xdg-open >/dev/null 2>&1; then
      xdg-open "$URL" >/dev/null 2>&1 || true
    fi
    ;;
esac
