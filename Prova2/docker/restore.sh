#!/bin/bash

set -euo pipefail

echo "=========================================="
echo " CSI803 - Dataset Minas Gerais"
echo " Restore automático"
echo "=========================================="

PSQL_BASE=(
    psql
    -h "${PGHOST:-db}"
    -p "${PGPORT:-5432}"
    -U "${PGUSER:-postgres}"
)

echo ""
echo "[1/7] Aguardando PostgreSQL..."

until "${PSQL_BASE[@]}" \
    -d postgres \
    -tAc "SELECT 1;" > /dev/null 2>&1
do
    sleep 2
done

echo "PostgreSQL disponível."

echo ""
echo "[2/7] Verificando dataset..."

if [ ! -f /dataset/restore.sql ]; then
    echo "ERRO: /dataset/restore.sql não encontrado."
    exit 1
fi

DAT_COUNT=$(
    find /dataset \
        -maxdepth 1 \
        -type f \
        -name "*.dat" |
    wc -l |
    tr -d ' '
)

if [ "$DAT_COUNT" -eq 0 ]; then
    echo "ERRO: nenhum arquivo .dat encontrado."
    exit 1
fi

echo "restore.sql: OK"
echo "Arquivos .dat encontrados: $DAT_COUNT"

echo ""
echo "[3/7] Verificando banco existente..."

DB_EXISTS=$(
    "${PSQL_BASE[@]}" \
        -d postgres \
        -tAc "
            SELECT 1
            FROM pg_database
            WHERE datname = 'geosql_minasgerais';
        " || true
)

if [ "$DB_EXISTS" = "1" ]; then

    MUNICIPIOS=$(
        "${PSQL_BASE[@]}" \
            -d geosql_minasgerais \
            -tAc "
                SELECT
                    CASE
                        WHEN to_regclass(
                            'geodata.municipio_mg'
                        ) IS NULL
                        THEN -1

                        ELSE (
                            SELECT COUNT(*)
                            FROM geodata.municipio_mg
                        )
                    END;
            " 2>/dev/null || echo "-1"
    )

    MUNICIPIOS=$(echo "$MUNICIPIOS" | tr -d '[:space:]')

    if [ "$MUNICIPIOS" = "853" ]; then
        echo "Banco já restaurado e validado."
        echo "Municípios: 853"
        echo "Restore não será executado novamente."
        exit 0
    fi

    echo "Banco existente está incompleto."
    echo "Será recriado."
fi

echo ""
echo "[4/7] Criando roles necessárias..."

"${PSQL_BASE[@]}" -d postgres <<'SQL'

DO $$

BEGIN

    IF NOT EXISTS (
        SELECT 1
        FROM pg_roles
        WHERE rolname = 'geosql'
    ) THEN
        CREATE ROLE geosql
            LOGIN
            PASSWORD 'geosql';
    END IF;

    IF NOT EXISTS (
        SELECT 1
        FROM pg_roles
        WHERE rolname = 'matheus'
    ) THEN
        CREATE ROLE matheus
            LOGIN
            PASSWORD 'matheus';
    END IF;

END

$$;

SQL

echo ""
echo "[5/7] Preparando restore.sql..."

cp \
    /dataset/restore.sql \
    /tmp/restore_base.sql

# Substitui $$PATH$$ pelo caminho
# dos arquivos dentro do container.

sed \
    's#\$\$PATH\$\$#/dataset#g' \
    /tmp/restore_base.sql \
    > /tmp/restore_path.sql

# O dump original usa DROP DATABASE sem IF EXISTS.
# Assim funciona inclusive em uma instalação limpa.

sed \
    's/^DROP DATABASE geosql_minasgerais;$/DROP DATABASE IF EXISTS geosql_minasgerais;/' \
    /tmp/restore_path.sql \
    > /tmp/restore_drop.sql

# O dump utiliza public.geometry.
# Portanto PostGIS deve existir antes da
# criação das tabelas espaciais.

awk '
{
    print $0

    if ($0 ~ /^\\connect geosql_minasgerais/) {

        print ""
        print "CREATE EXTENSION IF NOT EXISTS postgis;"
        print ""

    }
}
' \
/tmp/restore_drop.sql \
> /tmp/restore_final.sql

echo ""
echo "[6/7] Restaurando banco..."
echo "Isso pode levar alguns minutos."

"${PSQL_BASE[@]}" \
    -v ON_ERROR_STOP=1 \
    -d postgres \
    -f /tmp/restore_final.sql

echo ""
echo "[7/7] Configurando banco..."

"${PSQL_BASE[@]}" \
    -v ON_ERROR_STOP=1 \
    -d geosql_minasgerais \
    -c "
        ALTER DATABASE geosql_minasgerais
        SET search_path TO geodata, public;
    "

echo ""
echo "Validando..."

POSTGIS_VERSION=$(
    "${PSQL_BASE[@]}" \
        -d geosql_minasgerais \
        -tAc "
            SELECT PostGIS_Version();
        " |
    xargs
)

MUNICIPIOS=$(
    "${PSQL_BASE[@]}" \
        -d geosql_minasgerais \
        -tAc "
            SELECT COUNT(*)
            FROM geodata.municipio_mg;
        " |
    xargs
)

TABELAS=$(
    "${PSQL_BASE[@]}" \
        -d geosql_minasgerais \
        -tAc "
            SELECT COUNT(*)
            FROM information_schema.tables
            WHERE table_schema = 'geodata';
        " |
    xargs
)

if [ "$MUNICIPIOS" != "853" ]; then

    echo "ERRO: quantidade inesperada de municípios."
    echo "Esperado: 853"
    echo "Encontrado: $MUNICIPIOS"

    exit 1
fi

echo ""
echo "=========================================="
echo " RESTORE CONCLUÍDO COM SUCESSO"
echo "=========================================="
echo ""
echo "Banco:       geosql_minasgerais"
echo "Schema:      geodata"
echo "Municípios:  $MUNICIPIOS"
echo "Tabelas:     $TABELAS"
echo "PostGIS:     $POSTGIS_VERSION"
echo "Search path: geodata, public"
echo ""
echo "=========================================="