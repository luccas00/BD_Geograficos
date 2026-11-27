-- Verificação automática dos requisitos mínimos da atividade.
\pset pager off

SELECT 'bairro' AS tabela, COUNT(*) AS registros FROM bairro
UNION ALL SELECT 'unidade_saude', COUNT(*) FROM unidade_saude
UNION ALL SELECT 'via_acesso', COUNT(*) FROM via_acesso;

SELECT (SELECT COUNT(*) FROM bairro) +
       (SELECT COUNT(*) FROM unidade_saude) +
       (SELECT COUNT(*) FROM via_acesso) AS total_feicoes;

SELECT 'bairro' tabela, GeometryType(geom) tipo, ST_SRID(geom) srid, COUNT(*) qtd
FROM bairro GROUP BY 1,2,3
UNION ALL
SELECT 'unidade_saude', GeometryType(geom), ST_SRID(geom), COUNT(*) FROM unidade_saude GROUP BY 1,2,3
UNION ALL
SELECT 'via_acesso', GeometryType(geom), ST_SRID(geom), COUNT(*) FROM via_acesso GROUP BY 1,2,3;

SELECT 'bairro' tabela, COUNT(*) AS problemas_geometricos
FROM bairro WHERE geom IS NULL OR ST_IsEmpty(geom) OR NOT ST_IsValid(geom)
UNION ALL
SELECT 'unidade_saude', COUNT(*) FROM unidade_saude WHERE geom IS NULL OR ST_IsEmpty(geom) OR NOT ST_IsValid(geom)
UNION ALL
SELECT 'via_acesso', COUNT(*) FROM via_acesso WHERE geom IS NULL OR ST_IsEmpty(geom) OR NOT ST_IsValid(geom);

SELECT COUNT(*) AS unidades_fora_do_bairro
FROM unidade_saude u
JOIN bairro b ON b.id_bairro = u.bairro_id
WHERE NOT ST_CoveredBy(u.geom, b.geom);

SELECT COUNT(*) AS vias_fora_do_bairro
FROM via_acesso v
JOIN bairro b ON b.id_bairro = v.bairro_id
WHERE NOT ST_CoveredBy(v.geom, b.geom);

SELECT table_name,
       COUNT(*) FILTER (WHERE column_name <> 'geom') AS colunas_nao_geometricas
FROM information_schema.columns
WHERE table_schema = 'public'
  AND table_name IN ('bairro','unidade_saude','via_acesso')
GROUP BY table_name
ORDER BY table_name;

SELECT tablename, indexname, indexdef
FROM pg_indexes
WHERE schemaname='public'
  AND tablename IN ('bairro','unidade_saude','via_acesso')
ORDER BY tablename,indexname;

DO $$
DECLARE
    total INTEGER;
    tipos INTEGER;
    tabela_sem_4_atributos INTEGER;
    gist_count INTEGER;
BEGIN
    SELECT (SELECT COUNT(*) FROM bairro) +
           (SELECT COUNT(*) FROM unidade_saude) +
           (SELECT COUNT(*) FROM via_acesso)
    INTO total;

    IF total < 500 THEN
        RAISE EXCEPTION 'Requisito de volume não atendido: % feições', total;
    END IF;

    SELECT COUNT(DISTINCT tipo)
    INTO tipos
    FROM (
        SELECT GeometryType(geom) tipo FROM bairro
        UNION ALL
        SELECT GeometryType(geom) FROM unidade_saude
        UNION ALL
        SELECT GeometryType(geom) FROM via_acesso
    ) q;

    IF tipos < 2 THEN
        RAISE EXCEPTION 'Requisito de tipos geométricos não atendido: % tipos', tipos;
    END IF;

    IF EXISTS (
        SELECT 1 FROM bairro
        WHERE geom IS NULL OR ST_IsEmpty(geom) OR NOT ST_IsValid(geom) OR ST_SRID(geom) <> 31983
    ) OR EXISTS (
        SELECT 1 FROM unidade_saude
        WHERE geom IS NULL OR ST_IsEmpty(geom) OR NOT ST_IsValid(geom) OR ST_SRID(geom) <> 31983
    ) OR EXISTS (
        SELECT 1 FROM via_acesso
        WHERE geom IS NULL OR ST_IsEmpty(geom) OR NOT ST_IsValid(geom) OR ST_SRID(geom) <> 31983
    ) THEN
        RAISE EXCEPTION 'Há geometrias inválidas, vazias, nulas ou com SRID incorreto';
    END IF;

    IF EXISTS (
        SELECT 1
        FROM unidade_saude u
        JOIN bairro b ON b.id_bairro = u.bairro_id
        WHERE NOT ST_CoveredBy(u.geom, b.geom)
    ) THEN
        RAISE EXCEPTION 'Há unidade de saúde fora do bairro referenciado';
    END IF;

    IF EXISTS (
        SELECT 1
        FROM via_acesso v
        JOIN bairro b ON b.id_bairro = v.bairro_id
        WHERE NOT ST_CoveredBy(v.geom, b.geom)
    ) THEN
        RAISE EXCEPTION 'Há via fora do bairro referenciado';
    END IF;

    SELECT COUNT(*)
    INTO tabela_sem_4_atributos
    FROM (
        SELECT table_name,
               COUNT(*) FILTER (WHERE column_name <> 'geom') AS qtd
        FROM information_schema.columns
        WHERE table_schema = 'public'
          AND table_name IN ('bairro','unidade_saude','via_acesso')
        GROUP BY table_name
    ) c
    WHERE qtd < 4;

    IF tabela_sem_4_atributos > 0 THEN
        RAISE EXCEPTION 'Há tabela espacial com menos de 4 colunas não geométricas';
    END IF;

    SELECT COUNT(*)
    INTO gist_count
    FROM pg_indexes
    WHERE schemaname = 'public'
      AND tablename IN ('bairro','unidade_saude','via_acesso')
      AND indexdef ILIKE '%USING gist%';

    IF gist_count < 3 THEN
        RAISE EXCEPTION 'Índices GiST insuficientes: encontrados %', gist_count;
    END IF;

    RAISE NOTICE 'OK: requisitos mínimos validados no PostGIS.';
END $$;
