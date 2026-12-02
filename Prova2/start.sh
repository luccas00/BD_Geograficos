#!/usr/bin/env bash

set -e

find_free_port() {

    PORT="$1"

    while lsof -iTCP:"$PORT" -sTCP:LISTEN \
        >/dev/null 2>&1
    do
        PORT=$((PORT + 1))
    done

    echo "$PORT"
}

echo "=========================================="
echo " Prova2 - Banco de Dados Geográficos"
echo "=========================================="

if [ -f .env ]; then

    source .env

else

    POSTGRES_HOST_PORT=$(find_free_port 55432)
    PGADMIN_HOST_PORT=$(find_free_port 5051)

    cat > .env <<EOF
POSTGRES_HOST_PORT=$POSTGRES_HOST_PORT
PGADMIN_HOST_PORT=$PGADMIN_HOST_PORT
EOF

fi

export POSTGRES_HOST_PORT
export PGADMIN_HOST_PORT

echo ""
echo "PostgreSQL: localhost:$POSTGRES_HOST_PORT"
echo "pgAdmin:    http://localhost:$PGADMIN_HOST_PORT"
echo ""

docker compose down --remove-orphans \
    >/dev/null 2>&1 || true

echo "Iniciando PostgreSQL/PostGIS..."

docker compose up -d db restore

echo ""
echo "Acompanhando restauração..."
echo "------------------------------------------"

docker compose logs -f restore &
LOG_PID=$!

RESTORE_ID=$(docker compose ps -q restore)

RESTORE_EXIT=$(docker wait "$RESTORE_ID")

kill "$LOG_PID" >/dev/null 2>&1 || true
wait "$LOG_PID" 2>/dev/null || true

echo "------------------------------------------"

if [ "$RESTORE_EXIT" != "0" ]; then

    echo ""
    echo "ERRO: restore terminou com código $RESTORE_EXIT."
    echo ""
    echo "Execute:"
    echo "docker compose logs restore"

    exit "$RESTORE_EXIT"
fi

echo ""
echo "Restore concluído."
echo "Iniciando pgAdmin..."

docker compose up -d pgadmin

URL="http://localhost:$PGADMIN_HOST_PORT"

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
echo "Senha: admin"
echo ""
echo "Servidor cadastrado:"
echo "Prova2 - Minas Gerais"
echo ""
echo "Na primeira conexão:"
echo "Senha PostgreSQL: postgres"
echo "Marque Save Password."
echo ""
echo "QGIS:"
echo "Host: localhost"
echo "Porta: $POSTGRES_HOST_PORT"
echo "Banco: geosql_minasgerais"
echo "Usuário: postgres"
echo "Senha: postgres"
echo ""
echo "=========================================="

case "$(uname -s)" in

    Darwin)
        open "$URL" >/dev/null 2>&1 || true
        ;;

    Linux)

        if command -v xdg-open >/dev/null 2>&1
        then
            xdg-open "$URL" >/dev/null 2>&1 || true
        fi

        ;;

esac