CREATE EXTENSION IF NOT EXISTS postgis;

CREATE SCHEMA IF NOT EXISTS geosaude;

CREATE TABLE IF NOT EXISTS geosaude.municipio (
    cd_mun VARCHAR(7) PRIMARY KEY,
    nome VARCHAR(120) NOT NULL,
    area_km2 NUMERIC,
    geom geometry(MultiPolygon, 4674) NOT NULL
);

CREATE INDEX IF NOT EXISTS idx_municipio_geom
    ON geosaude.municipio USING GIST (geom);

CREATE TABLE IF NOT EXISTS geosaude.estabelecimento (
    id BIGSERIAL PRIMARY KEY,
    cnes VARCHAR(20) NOT NULL UNIQUE,
    nome_fantasia VARCHAR(220),
    razao_social VARCHAR(220),
    tipo VARCHAR(180),
    categoria VARCHAR(80) NOT NULL DEFAULT 'Outros',
    logradouro VARCHAR(220),
    numero VARCHAR(80),
    bairro VARCHAR(160),
    telefone VARCHAR(120),
    municipio_cd VARCHAR(7) REFERENCES geosaude.municipio(cd_mun),
    municipio_nome VARCHAR(120),
    latitude DOUBLE PRECISION NOT NULL,
    longitude DOUBLE PRECISION NOT NULL,
    geom geometry(Point, 4326) NOT NULL
);

CREATE INDEX IF NOT EXISTS idx_estabelecimento_geom
    ON geosaude.estabelecimento USING GIST (geom);
CREATE INDEX IF NOT EXISTS idx_estabelecimento_municipio
    ON geosaude.estabelecimento (municipio_cd);
CREATE INDEX IF NOT EXISTS idx_estabelecimento_categoria
    ON geosaude.estabelecimento (categoria);
CREATE INDEX IF NOT EXISTS idx_estabelecimento_nome
    ON geosaude.estabelecimento (nome_fantasia);

CREATE TABLE IF NOT EXISTS geosaude.carga_dados (
    fonte VARCHAR(80) PRIMARY KEY,
    referencia VARCHAR(255),
    url TEXT,
    carregado_em TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    registros INTEGER NOT NULL DEFAULT 0
);

-- Índice para ST_DWithin sobre geography (distância em metros).
CREATE INDEX IF NOT EXISTS idx_estabelecimento_geography
    ON geosaude.estabelecimento USING GIST ((geom::geography));
