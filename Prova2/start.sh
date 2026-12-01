#!/usr/bin/env bash

set -e

URL="http://localhost:5050"

echo "=========================================="
echo " Prova2 - Banco de Dados Geográficos"
echo "=========================================="
echo ""

echo "Iniciando PostgreSQL/PostGIS..."
docker compose up -d db

echo ""
echo "Executando restauração do dataset..."
docker compose up -d restore

echo ""
echo "Log da restauração:"
echo "------------------------------------------"

docker compose logs -f restore &
LOG_PID=$!

RESTORE_EXIT=$(docker wait prova2-restore)

kill "$LOG_PID" >/dev/null 2>&1 || true
wait "$LOG_PID" 2>/dev/null || true

echo ""
echo "------------------------------------------"

if [ "$RESTORE_EXIT" != "0" ]; then
    echo "ERRO: restore terminou com código $RESTORE_EXIT."
    echo "Execute: docker compose logs restore"
    exit "$RESTORE_EXIT"
fi

echo ""
echo "Restore concluído."
echo "Iniciando pgAdmin..."

docker compose up -d pgadmin

echo ""
echo "=========================================="
echo " AMBIENTE PRONTO"
echo "=========================================="
echo ""
echo "pgAdmin:"
echo "$URL"
echo ""
echo "Login:"
echo "admin@admin.com"
echo "admin"
echo ""
echo "Servidor:"
echo "Prova2 - Minas Gerais"
echo ""
echo "Senha PostgreSQL na primeira conexão:"
echo "postgres"
echo ""
echo "Marque Save Password."
echo ""
echo "QGIS:"
echo "Host: localhost"
echo "Porta: 5433"
echo "Database: geosql_minasgerais"
echo "Usuário: postgres"
echo "Senha: postgres"
echo "=========================================="

case "$(uname -s)" in
    Darwin)
        open "$URL" >/dev/null 2>&1 || true
        ;;
    Linux)
        if command -v xdg-open >/dev/null 2>&1; then
            xdg-open "$URL" >/dev/null 2>&1 || true
        fi
        ;;
    *)
        echo "Abra manualmente no navegador: $URL"
        ;;
esac