#!/usr/bin/env bash

set -e

docker compose down -v --remove-orphans

rm -f .env

echo "Ambiente removido."
echo "Executando instalação limpa..."

./start.sh