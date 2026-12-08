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
  (echo > /dev/tcp/127.0.0.1/"$port") >/dev/null 2>&1
}

free_port() {
  local port="$1"
  while port_in_use "$port"; do
    port=$((port + 1))
    if [ "$port" -gt 65535 ]; then echo "ERRO: nenhuma porta livre." >&2; return 1; fi
  done
  echo "$port"
}

# Confere Docker antes de alterar o ambiente.
if ! command -v docker >/dev/null 2>&1 || ! docker compose version >/dev/null 2>&1 || ! docker info >/dev/null 2>&1; then
  echo "ERRO: inicie o Docker e verifique o Docker Compose v2." >&2
  exit 1
fi

# Libera as portas do próprio projeto antes de recalculá-las (preserva volumes).
docker compose --profile admin down --remove-orphans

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

if [ -z "$IMPORTER_ID" ]; then
  echo "ERRO: container do importador não encontrado." >&2
  exit 1
fi
docker logs -f "$IMPORTER_ID"
IMPORT_EXIT=$(docker wait "$IMPORTER_ID")

if [ "$IMPORT_EXIT" != "0" ]; then
  echo ""
  echo "ERRO: a importação terminou com código $IMPORT_EXIT."
  echo "Consulte: docker compose logs importer"
  exit "$IMPORT_EXIT"
fi

echo "[4/4] Iniciando aplicação..."
docker compose up -d --no-deps app

URL="http://localhost:$APP_PORT"
APP_ID=$(docker compose ps -q app)
if [ -z "$APP_ID" ]; then
  echo "ERRO: container da aplicação não encontrado." >&2
  exit 1
fi
READY=0
for _ in $(seq 1 60); do
  STATUS=$(docker inspect --format '{{.State.Health.Status}}' "$APP_ID")
  if [ "$STATUS" = "healthy" ]; then READY=1; break; fi
  if [ "$STATUS" = "unhealthy" ]; then break; fi
  sleep 2
done
if [ "$READY" != "1" ]; then
  echo "ERRO: aplicação não ficou saudável. Consulte: docker compose logs app" >&2
  exit 1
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
  MINGW*|MSYS*|CYGWIN*) cmd.exe //c start "" "$URL" >/dev/null 2>&1 || true ;;
  Darwin) open "$URL" >/dev/null 2>&1 || true ;;
  Linux)
    if command -v xdg-open >/dev/null 2>&1; then
      xdg-open "$URL" >/dev/null 2>&1 || true
    fi
    ;;
esac
