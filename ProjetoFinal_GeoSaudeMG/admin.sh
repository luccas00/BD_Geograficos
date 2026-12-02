#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
if [ ! -f .env ]; then
  echo "Execute ./start.sh primeiro."
  exit 1
fi
set -a
source .env
set +a
docker compose --profile admin up -d pgadmin
URL="http://localhost:${PGADMIN_PORT:-5051}"
echo "pgAdmin: $URL"
echo "Login: admin@admin.com"
echo "Senha: admin"
echo "Servidor: GeoSaúde MG"
echo "Senha PostgreSQL na primeira conexão: postgres"
case "$(uname -s)" in
  Darwin) open "$URL" >/dev/null 2>&1 || true ;;
  Linux) command -v xdg-open >/dev/null 2>&1 && xdg-open "$URL" >/dev/null 2>&1 || true ;;
esac
