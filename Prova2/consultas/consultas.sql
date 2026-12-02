/*
=========================================================
PROVA 2 - BANCO DE DADOS GEOGRÁFICOS
Consultas selecionadas: 1, 2, 4, 6, 7, 9 e 10
Banco: geosql_minasgerais
Schema: geodata
=========================================================
*/

SET search_path TO geodata, public;


/*
=========================================================
QUESTÃO 1

Listar os nomes de municípios que se iniciam com
"Santo" ou "Santa".
=========================================================
*/

SELECT
    nm_mun AS municipio
FROM geodata.municipio_mg
WHERE nm_mun ILIKE 'Santo%'
   OR nm_mun ILIKE 'Santa%'
ORDER BY nm_mun;


/*
=========================================================
QUESTÃO 2

Listar a sigla e o comprimento em km de todos os
trechos de rodovias com mais de 100 km.
=========================================================
*/

SELECT
    sigla,
    ROUND(
        (
            ST_Length(geom::geography)
            / 1000.0
        )::numeric,
        2
    ) AS comprimento_km
FROM geodata.rodovia_br
WHERE ST_Length(geom::geography) > 100000
ORDER BY comprimento_km DESC;


/*
=========================================================
QUESTÃO 4

Listar os municípios que possuem pista de pouso.

municipio_mg:   SRID 4674
pista_pouso_mg: SRID 4326
=========================================================
*/

SELECT DISTINCT
    m.nm_mun AS municipio
FROM geodata.municipio_mg m

JOIN geodata.pista_pouso_mg p
    ON ST_Contains(
        m.geom,
        ST_Transform(
            p.geom,
            4674
        )
    )

ORDER BY m.nm_mun;


/*
=========================================================
QUESTÃO 6

Listar os municípios ao longo da rodovia MG-010.
=========================================================
*/

SELECT DISTINCT
    m.nm_mun AS municipio
FROM geodata.municipio_mg m

JOIN geodata.rodovia_br r
    ON ST_Intersects(
        m.geom,
        r.geom
    )

WHERE r.sigla = 'MG-010'

ORDER BY m.nm_mun;


/*
=========================================================
QUESTÃO 7

Listar os municípios que fazem parte da
microrregião Curvelo.

Foi utilizado um ponto garantidamente localizado no
interior de cada município. Isso evita selecionar
municípios que apenas encostam na borda da microrregião.
=========================================================
*/

SELECT DISTINCT
    m.nm_mun AS municipio
FROM geodata.municipio_mg m

JOIN geodata.microrregiao_mg micro
    ON ST_Contains(
        micro.geom,
        ST_PointOnSurface(m.geom)
    )

WHERE micro.nm_micro ILIKE 'Curvelo'

ORDER BY m.nm_mun;


/*
=========================================================
QUESTÃO 9

Listar as sedes municipais localizadas a menos de
200 km da sede de Belo Horizonte.

sede_munbrasil: SRID 4326
=========================================================
*/

WITH belo_horizonte AS (

    SELECT geom
    FROM geodata.sede_munbrasil

    WHERE nome_munic ILIKE 'Belo Horizonte'
      AND uf ILIKE 'MG'

    LIMIT 1
)

SELECT
    s.nome_munic AS municipio,

    ROUND(
        (
            ST_Distance(
                s.geom::geography,
                bh.geom::geography
            )
            / 1000.0
        )::numeric,
        2
    ) AS distancia_km

FROM geodata.sede_munbrasil s

CROSS JOIN belo_horizonte bh

WHERE s.uf ILIKE 'MG'

  AND s.nome_munic NOT ILIKE 'Belo Horizonte'

  AND ST_DWithin(
        s.geom::geography,
        bh.geom::geography,
        200000
      )

ORDER BY distancia_km;


/*
=========================================================
QUESTÃO 10

Calcular a área total dos municípios cuja população
é superior a 100.000 habitantes.
=========================================================
*/

SELECT
    COUNT(*) AS quantidade_municipios,

    ROUND(
        (
            SUM(
                ST_Area(
                    geom::geography
                )
            )
            / 1000000.0
        )::numeric,
        2
    ) AS area_total_km2

FROM geodata.saude_mun_mg

WHERE popibgetcu2019 > 100000;