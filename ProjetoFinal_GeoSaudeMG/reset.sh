#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
docker compose --profile admin down -v --remove-orphans
rm -f .env
echo "Banco e volumes removidos. Execute ./start.sh para uma carga limpa."
