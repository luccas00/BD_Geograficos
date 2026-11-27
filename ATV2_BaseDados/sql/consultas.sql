-- Consultas espaciais de exemplo

-- 1. Quantidade de unidades e capacidade por bairro.
SELECT b.id_bairro, b.nome,
       COUNT(u.id_unidade) AS unidades,
       SUM(u.capacidade_diaria) AS capacidade_diaria
FROM bairro b
LEFT JOIN unidade_saude u ON u.bairro_id = b.id_bairro
GROUP BY b.id_bairro, b.nome
ORDER BY b.id_bairro;

-- 2. Validacao espacial das unidades em relacao ao bairro associado.
SELECT u.id_unidade, u.nome, b.nome AS bairro
FROM unidade_saude u
JOIN bairro b ON b.id_bairro = u.bairro_id
WHERE NOT ST_CoveredBy(u.geom, b.geom);
-- Esperado: 0 linhas.

-- 3. Unidades a ate 150 m de alguma via de acesso.
SELECT DISTINCT u.id_unidade, u.nome, u.tipo
FROM unidade_saude u
JOIN via_acesso v ON ST_DWithin(u.geom, v.geom, 150)
ORDER BY u.id_unidade;

-- 4. Via mais proxima de cada unidade dentro do mesmo bairro (KNN).
SELECT u.id_unidade, u.nome AS unidade,
       v.id_via, v.nome AS via,
       ROUND(ST_Distance(u.geom, v.geom)::numeric, 2) AS distancia_m
FROM unidade_saude u
CROSS JOIN LATERAL (
    SELECT v1.*
    FROM via_acesso v1
    WHERE v1.bairro_id = u.bairro_id
    ORDER BY u.geom <-> v1.geom
    LIMIT 1
) v
ORDER BY u.id_unidade;

-- 5. Indicador simples de oferta: habitantes por unidade de saude.
SELECT b.id_bairro, b.nome, b.populacao,
       COUNT(u.id_unidade) AS unidades,
       ROUND(b.populacao::numeric / NULLIF(COUNT(u.id_unidade),0), 2) AS habitantes_por_unidade
FROM bairro b
LEFT JOIN unidade_saude u ON u.bairro_id = b.id_bairro
GROUP BY b.id_bairro, b.nome, b.populacao
ORDER BY habitantes_por_unidade DESC;

-- 6. Extensao total de vias por bairro usando a geometria.
SELECT b.id_bairro, b.nome,
       ROUND(SUM(ST_Length(v.geom))::numeric, 2) AS extensao_total_m
FROM bairro b
JOIN via_acesso v ON v.bairro_id = b.id_bairro
GROUP BY b.id_bairro, b.nome
ORDER BY b.id_bairro;
