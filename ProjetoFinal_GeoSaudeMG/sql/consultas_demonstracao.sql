-- GeoSaúde MG - consultas espaciais para demonstração

-- 1. Quantidade de estabelecimentos por município
SELECT
    m.nome,
    COUNT(e.id) AS estabelecimentos
FROM geosaude.municipio m
LEFT JOIN geosaude.estabelecimento e
    ON e.municipio_cd = m.cd_mun
GROUP BY m.cd_mun, m.nome
ORDER BY estabelecimentos DESC;

-- 2. Estabelecimentos em até 10 km de um ponto de exemplo em Belo Horizonte
WITH residencia AS (
    SELECT ST_SetSRID(ST_MakePoint(-43.94, -19.92), 4326)::geography AS geom
)
SELECT
    e.nome_fantasia,
    e.categoria,
    e.municipio_nome,
    ROUND((ST_Distance(e.geom::geography, r.geom) / 1000.0)::numeric, 2) AS distancia_km
FROM geosaude.estabelecimento e
CROSS JOIN residencia r
WHERE ST_DWithin(e.geom::geography, r.geom, 10000)
ORDER BY distancia_km
LIMIT 20;

-- 3. Associação espacial ponto -> município
SELECT
    e.nome_fantasia,
    m.nome AS municipio
FROM geosaude.estabelecimento e
JOIN geosaude.municipio m
    ON ST_Covers(m.geom, ST_Transform(e.geom, 4674))
LIMIT 20;

-- 4. Buffer de cobertura de 5 km de um estabelecimento
SELECT
    e.id,
    e.nome_fantasia,
    ST_Buffer(e.geom::geography, 5000)::geometry AS cobertura_5km
FROM geosaude.estabelecimento e
LIMIT 1;

-- 5. Verificação dos índices espaciais
SELECT indexname, indexdef
FROM pg_indexes
WHERE schemaname = 'geosaude'
  AND indexdef ILIKE '%gist%';
