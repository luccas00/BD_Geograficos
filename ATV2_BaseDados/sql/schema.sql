-- CSI803 - Banco de Dados Geograficos
-- Base sintetica de acessibilidade a servicos de saude
-- SRID: EPSG:31983 (SIRGAS 2000 / UTM zone 23S)

CREATE EXTENSION IF NOT EXISTS postgis;
SET client_encoding = 'UTF8';

DROP TABLE IF EXISTS via_acesso CASCADE;
DROP TABLE IF EXISTS unidade_saude CASCADE;
DROP TABLE IF EXISTS bairro CASCADE;

CREATE TABLE bairro (
    id_bairro              INTEGER PRIMARY KEY,
    nome                    VARCHAR(80)  NOT NULL UNIQUE,
    zona                    VARCHAR(20)  NOT NULL CHECK (zona IN ('norte','sul','leste','oeste','central')),
    populacao               INTEGER      NOT NULL CHECK (populacao >= 0),
    renda_media             NUMERIC(10,2) NOT NULL CHECK (renda_media >= 0),
    area_km2                NUMERIC(10,3) NOT NULL CHECK (area_km2 > 0),
    densidade_hab_km2       NUMERIC(12,2) NOT NULL CHECK (densidade_hab_km2 >= 0),
    geom                    geometry(Polygon, 31983) NOT NULL,
    CONSTRAINT ck_bairro_geom_valida CHECK (ST_IsValid(geom) AND NOT ST_IsEmpty(geom))
);

CREATE TABLE unidade_saude (
    id_unidade              INTEGER PRIMARY KEY,
    bairro_id               INTEGER NOT NULL REFERENCES bairro(id_bairro) ON UPDATE CASCADE ON DELETE RESTRICT,
    nome                    VARCHAR(120) NOT NULL UNIQUE,
    tipo                    VARCHAR(30) NOT NULL CHECK (tipo IN ('ubs','upa','hospital','clinica_publica')),
    capacidade_diaria       INTEGER NOT NULL CHECK (capacidade_diaria > 0),
    atendimento_24h         BOOLEAN NOT NULL,
    data_implantacao        DATE NOT NULL,
    geom                    geometry(Point, 31983) NOT NULL,
    CONSTRAINT ck_unidade_geom_valida CHECK (ST_IsValid(geom) AND NOT ST_IsEmpty(geom))
);

CREATE TABLE via_acesso (
    id_via                  INTEGER PRIMARY KEY,
    bairro_id               INTEGER NOT NULL REFERENCES bairro(id_bairro) ON UPDATE CASCADE ON DELETE RESTRICT,
    nome                    VARCHAR(120) NOT NULL UNIQUE,
    categoria               VARCHAR(20) NOT NULL CHECK (categoria IN ('local','coletora','arterial')),
    pavimentada             BOOLEAN NOT NULL,
    velocidade_max_kmh      INTEGER NOT NULL CHECK (velocidade_max_kmh BETWEEN 20 AND 90),
    sentido                 VARCHAR(10) NOT NULL CHECK (sentido IN ('unico','duplo')),
    comprimento_m           NUMERIC(10,3) NOT NULL CHECK (comprimento_m > 0),
    geom                    geometry(LineString, 31983) NOT NULL,
    CONSTRAINT ck_via_geom_valida CHECK (ST_IsValid(geom) AND NOT ST_IsEmpty(geom))
);

-- Spatial integrity: the point/line must be covered by the neighborhood referenced by bairro_id.
CREATE OR REPLACE FUNCTION fn_validar_unidade_bairro()
RETURNS trigger LANGUAGE plpgsql AS $$
DECLARE g geometry;
BEGIN
    SELECT geom INTO g FROM bairro WHERE id_bairro = NEW.bairro_id;
    IF g IS NULL THEN
        RAISE EXCEPTION 'Bairro % inexistente', NEW.bairro_id;
    END IF;
    IF NOT ST_CoveredBy(NEW.geom, g) THEN
        RAISE EXCEPTION 'Unidade % deve estar dentro do bairro %', NEW.id_unidade, NEW.bairro_id;
    END IF;
    RETURN NEW;
END;
$$;

CREATE OR REPLACE FUNCTION fn_validar_via_bairro()
RETURNS trigger LANGUAGE plpgsql AS $$
DECLARE g geometry;
BEGIN
    SELECT geom INTO g FROM bairro WHERE id_bairro = NEW.bairro_id;
    IF g IS NULL THEN
        RAISE EXCEPTION 'Bairro % inexistente', NEW.bairro_id;
    END IF;
    IF NOT ST_CoveredBy(NEW.geom, g) THEN
        RAISE EXCEPTION 'Via % deve estar contida no bairro %', NEW.id_via, NEW.bairro_id;
    END IF;
    RETURN NEW;
END;
$$;

CREATE TRIGGER trg_unidade_bairro
BEFORE INSERT OR UPDATE OF bairro_id, geom ON unidade_saude
FOR EACH ROW EXECUTE FUNCTION fn_validar_unidade_bairro();

CREATE TRIGGER trg_via_bairro
BEFORE INSERT OR UPDATE OF bairro_id, geom ON via_acesso
FOR EACH ROW EXECUTE FUNCTION fn_validar_via_bairro();

-- Spatial and relational indexes.
CREATE INDEX idx_bairro_geom       ON bairro       USING GIST (geom);
CREATE INDEX idx_unidade_geom      ON unidade_saude USING GIST (geom);
CREATE INDEX idx_via_geom          ON via_acesso   USING GIST (geom);
CREATE INDEX idx_unidade_bairro_id ON unidade_saude (bairro_id);
CREATE INDEX idx_via_bairro_id     ON via_acesso (bairro_id);
