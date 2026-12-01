--
-- NOTE:
--
-- File paths need to be edited. Search for $$PATH$$ and
-- replace it with the path to the directory containing
-- the extracted data files.
--
--
-- PostgreSQL database dump
--

-- Dumped from database version 12.3 (Debian 12.3-1.pgdg100+1)
-- Dumped by pg_dump version 13.3

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

DROP DATABASE geosql_minasgerais;
--
-- Name: geosql_minasgerais; Type: DATABASE; Schema: -; Owner: geosql
--

CREATE DATABASE geosql_minasgerais WITH TEMPLATE = template0 ENCODING = 'UTF8' LOCALE = 'en_US.utf8';


ALTER DATABASE geosql_minasgerais OWNER TO geosql;

\connect geosql_minasgerais

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

--
-- Name: geodata; Type: SCHEMA; Schema: -; Owner: postgres
--

CREATE SCHEMA geodata;


ALTER SCHEMA geodata OWNER TO postgres;

SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: area_protecao_especial_mg; Type: TABLE; Schema: geodata; Owner: geosql
--

CREATE TABLE geodata.area_protecao_especial_mg (
    id integer NOT NULL,
    geom public.geometry(MultiPolygon,4674),
    nome character varying(100),
    tipo character varying(50),
    sigla character varying(6),
    anocriacao character varying(10),
    atolegal character varying(100),
    administra character varying(12),
    areaoficia double precision,
    areacalcul double precision,
    bioma character varying(25),
    ief_escrit character varying(30),
    ief_diuc character varying(20),
    ief_uc character varying(20)
);


ALTER TABLE geodata.area_protecao_especial_mg OWNER TO geosql;

--
-- Name: area_protecao_especial_id_seq; Type: SEQUENCE; Schema: geodata; Owner: geosql
--

CREATE SEQUENCE geodata.area_protecao_especial_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE geodata.area_protecao_especial_id_seq OWNER TO geosql;

--
-- Name: area_protecao_especial_id_seq; Type: SEQUENCE OWNED BY; Schema: geodata; Owner: geosql
--

ALTER SEQUENCE geodata.area_protecao_especial_id_seq OWNED BY geodata.area_protecao_especial_mg.id;


--
-- Name: bacia_hidrografica_mg; Type: TABLE; Schema: geodata; Owner: geosql
--

CREATE TABLE geodata.bacia_hidrografica_mg (
    id integer NOT NULL,
    geom public.geometry(MultiPolygon,4326),
    nome character varying(80),
    codogootto bigint,
    nivelotto character varying(2),
    nomeabrev character varying(50)
);


ALTER TABLE geodata.bacia_hidrografica_mg OWNER TO geosql;

--
-- Name: bacia_hidrografica_mg_id_seq; Type: SEQUENCE; Schema: geodata; Owner: geosql
--

CREATE SEQUENCE geodata.bacia_hidrografica_mg_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE geodata.bacia_hidrografica_mg_id_seq OWNER TO geosql;

--
-- Name: bacia_hidrografica_mg_id_seq; Type: SEQUENCE OWNED BY; Schema: geodata; Owner: geosql
--

ALTER SEQUENCE geodata.bacia_hidrografica_mg_id_seq OWNED BY geodata.bacia_hidrografica_mg.id;


--
-- Name: barragem_rejeito; Type: TABLE; Schema: geodata; Owner: geosql
--

CREATE TABLE geodata.barragem_rejeito (
    id integer NOT NULL,
    geom public.geometry(Point,4326),
    nome_barra character varying(254),
    nome_empre character varying(254),
    cnpj character varying(254),
    latdms character varying(254),
    londms character varying(254),
    uf character varying(254),
    nome_munic character varying(254),
    minerio_pr character varying(254),
    altura character varying(254),
    volume bigint,
    metodo_con character varying(254),
    risco character varying(254),
    dano_poten character varying(254),
    classe character varying(254),
    pnsb character varying(254)
);


ALTER TABLE geodata.barragem_rejeito OWNER TO geosql;

--
-- Name: barragem_rejeito_id_seq; Type: SEQUENCE; Schema: geodata; Owner: geosql
--

CREATE SEQUENCE geodata.barragem_rejeito_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE geodata.barragem_rejeito_id_seq OWNER TO geosql;

--
-- Name: barragem_rejeito_id_seq; Type: SEQUENCE OWNED BY; Schema: geodata; Owner: geosql
--

ALTER SEQUENCE geodata.barragem_rejeito_id_seq OWNED BY geodata.barragem_rejeito.id;


--
-- Name: comarca_tjmg; Type: TABLE; Schema: geodata; Owner: geosql
--

CREATE TABLE geodata.comarca_tjmg (
    tid integer NOT NULL,
    geom public.geometry(MultiSurface,4674),
    comarca character varying(100)
);


ALTER TABLE geodata.comarca_tjmg OWNER TO geosql;

--
-- Name: comarca_tjmg_tid_seq; Type: SEQUENCE; Schema: geodata; Owner: geosql
--

CREATE SEQUENCE geodata.comarca_tjmg_tid_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE geodata.comarca_tjmg_tid_seq OWNER TO geosql;

--
-- Name: comarca_tjmg_tid_seq; Type: SEQUENCE OWNED BY; Schema: geodata; Owner: geosql
--

ALTER SEQUENCE geodata.comarca_tjmg_tid_seq OWNED BY geodata.comarca_tjmg.tid;


--
-- Name: curso_dagua_mg; Type: TABLE; Schema: geodata; Owner: geosql
--

CREATE TABLE geodata.curso_dagua_mg (
    num integer NOT NULL,
    geom public.geometry(MultiLineString,4674),
    id integer,
    nome character varying(80),
    nuordemcda integer,
    nunivotcda integer
);


ALTER TABLE geodata.curso_dagua_mg OWNER TO geosql;

--
-- Name: ddd_munic; Type: TABLE; Schema: geodata; Owner: geosql
--

CREATE TABLE geodata.ddd_munic (
    codibge numeric NOT NULL,
    ddd numeric
);


ALTER TABLE geodata.ddd_munic OWNER TO geosql;

--
-- Name: distrito_mg; Type: TABLE; Schema: geodata; Owner: geosql
--

CREATE TABLE geodata.distrito_mg (
    id integer NOT NULL,
    geom public.geometry(Polygon,4326),
    nome character varying(254),
    geocodigo character varying(254),
    anoderefer character varying(254),
    geometriaa character varying(254),
    nomeabrev character varying(254),
    igamunicip character varying(254),
    igageododi character varying(254)
);


ALTER TABLE geodata.distrito_mg OWNER TO geosql;

--
-- Name: distrito_mg_id_seq; Type: SEQUENCE; Schema: geodata; Owner: geosql
--

CREATE SEQUENCE geodata.distrito_mg_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE geodata.distrito_mg_id_seq OWNER TO geosql;

--
-- Name: distrito_mg_id_seq; Type: SEQUENCE OWNED BY; Schema: geodata; Owner: geosql
--

ALTER SEQUENCE geodata.distrito_mg_id_seq OWNED BY geodata.distrito_mg.id;


--
-- Name: estado; Type: TABLE; Schema: geodata; Owner: geosql
--

CREATE TABLE geodata.estado (
    uf integer NOT NULL,
    sigla character varying(254),
    geom public.geometry,
    pop2000 bigint,
    homens2010 bigint,
    mulheres2010 bigint,
    poprural2010 bigint,
    popurb2010 bigint,
    pop2010 bigint,
    regiao character varying(10)
);


ALTER TABLE geodata.estado OWNER TO geosql;

--
-- Name: ferrovia_br; Type: TABLE; Schema: geodata; Owner: geosql
--

CREATE TABLE geodata.ferrovia_br (
    gid integer NOT NULL,
    ferrovia character varying(50),
    operacao date,
    observacao character varying(89),
    extensaokm character varying(5),
    bitolatipo character varying(20),
    produtos character varying(150),
    ferrosigla character varying(20),
    pnvcoin character varying(10),
    operadora character varying(50),
    codpnvsimp character varying(25),
    modal character varying(25),
    bitola_ext character varying(15),
    situacao character varying(80),
    cod_pnv character varying(12),
    geom public.geometry(MultiLineString,4674)
);


ALTER TABLE geodata.ferrovia_br OWNER TO geosql;

--
-- Name: ferrovia_gid_seq1; Type: SEQUENCE; Schema: geodata; Owner: geosql
--

CREATE SEQUENCE geodata.ferrovia_gid_seq1
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE geodata.ferrovia_gid_seq1 OWNER TO geosql;

--
-- Name: ferrovia_gid_seq1; Type: SEQUENCE OWNED BY; Schema: geodata; Owner: geosql
--

ALTER SEQUENCE geodata.ferrovia_gid_seq1 OWNED BY geodata.ferrovia_br.gid;


--
-- Name: limite_mg; Type: TABLE; Schema: geodata; Owner: geosql
--

CREATE TABLE geodata.limite_mg (
    geom public.geometry,
    id integer,
    nome character varying(12),
    geocodigo character varying(2),
    sigla character varying(2)
);


ALTER TABLE geodata.limite_mg OWNER TO geosql;

--
-- Name: limite_mg_2017; Type: TABLE; Schema: geodata; Owner: geosql
--

CREATE TABLE geodata.limite_mg_2017 (
    id integer NOT NULL,
    geom public.geometry(MultiPolygon,4674),
    nome character varying(12),
    geocodigo character varying(2),
    sigla character varying(2),
    mesanorefe character varying(15)
);


ALTER TABLE geodata.limite_mg_2017 OWNER TO geosql;

--
-- Name: localidade_ibge; Type: TABLE; Schema: geodata; Owner: geosql
--

CREATE TABLE geodata.localidade_ibge (
    id bigint NOT NULL,
    geom public.geometry(Point,4326),
    cd_geocodi character varying(20),
    tipo character varying(10),
    cd_geocodb character varying(20),
    nm_bairro character varying(60),
    cd_geocods character varying(20),
    nm_subdist character varying(60),
    cd_geocodd character varying(20),
    nm_distrit character varying(60),
    cd_geocodm character varying(20),
    nm_municip character varying(60),
    nm_micro character varying(100),
    nm_meso character varying(100),
    nm_uf character varying(60),
    cd_nivel character varying(1),
    cd_categor character varying(5),
    nm_categor character varying(50),
    nm_localid character varying(60),
    long numeric,
    lat numeric,
    alt numeric,
    gmrotation numeric
);


ALTER TABLE geodata.localidade_ibge OWNER TO geosql;

--
-- Name: macrorregiao_mg; Type: TABLE; Schema: geodata; Owner: geosql
--

CREATE TABLE geodata.macrorregiao_mg (
    geom public.geometry,
    tid integer,
    macroreg character varying(50)
);


ALTER TABLE geodata.macrorregiao_mg OWNER TO geosql;

--
-- Name: massa_dagua; Type: TABLE; Schema: geodata; Owner: geosql
--

CREATE TABLE geodata.massa_dagua (
    id integer NOT NULL,
    geom public.geometry(MultiPolygon,4326),
    nome character varying(80),
    geometriaa character varying(4),
    tipomassad character varying(18),
    regime character varying(30),
    salinidade character varying(16),
    igageocodi character varying(7),
    igami character varying(4)
);


ALTER TABLE geodata.massa_dagua OWNER TO geosql;

--
-- Name: massa_dagua_id_seq; Type: SEQUENCE; Schema: geodata; Owner: geosql
--

CREATE SEQUENCE geodata.massa_dagua_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE geodata.massa_dagua_id_seq OWNER TO geosql;

--
-- Name: massa_dagua_id_seq; Type: SEQUENCE OWNED BY; Schema: geodata; Owner: geosql
--

ALTER SEQUENCE geodata.massa_dagua_id_seq OWNED BY geodata.massa_dagua.id;


--
-- Name: mesorregiao_mg; Type: TABLE; Schema: geodata; Owner: geosql
--

CREATE TABLE geodata.mesorregiao_mg (
    geom public.geometry,
    id integer,
    nm_meso character varying(100),
    geocme character varying(4)
);


ALTER TABLE geodata.mesorregiao_mg OWNER TO geosql;

--
-- Name: mg_mg_id_seq; Type: SEQUENCE; Schema: geodata; Owner: geosql
--

CREATE SEQUENCE geodata.mg_mg_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE geodata.mg_mg_id_seq OWNER TO geosql;

--
-- Name: mg_mg_id_seq; Type: SEQUENCE OWNED BY; Schema: geodata; Owner: geosql
--

ALTER SEQUENCE geodata.mg_mg_id_seq OWNED BY geodata.limite_mg_2017.id;


--
-- Name: microrregiao_mg; Type: TABLE; Schema: geodata; Owner: geosql
--

CREATE TABLE geodata.microrregiao_mg (
    geom public.geometry,
    id integer,
    nm_micro character varying(100),
    geocmi character varying(5)
);


ALTER TABLE geodata.microrregiao_mg OWNER TO geosql;

--
-- Name: munbrasilpib; Type: TABLE; Schema: geodata; Owner: geosql
--

CREATE TABLE geodata.munbrasilpib (
    nommuni character varying(50),
    sigla character(2),
    pib2006 numeric(12,3),
    pib2007 numeric(12,3),
    pib2008 numeric(12,2),
    pib2009 numeric(12,3),
    pib2010 numeric(12,3),
    percapita2010 numeric(12,3),
    cod integer NOT NULL
);


ALTER TABLE geodata.munbrasilpib OWNER TO geosql;

--
-- Name: municipio_mg; Type: TABLE; Schema: geodata; Owner: geosql
--

CREATE TABLE geodata.municipio_mg (
    cd_mun character varying NOT NULL,
    geom public.geometry(MultiPolygon,4674),
    nm_mun character varying(60),
    sigla_uf character varying(2),
    area_km2 double precision
);


ALTER TABLE geodata.municipio_mg OWNER TO geosql;

--
-- Name: pico; Type: TABLE; Schema: geodata; Owner: geosql
--

CREATE TABLE geodata.pico (
    id integer NOT NULL,
    geom public.geometry(Point,4326),
    nome character varying(80),
    geometriaa character varying(4),
    nomeabrev character varying(50),
    cota bigint,
    igalong double precision,
    igalat double precision,
    igageocodi character varying(7),
    igageoco0 character varying(9)
);


ALTER TABLE geodata.pico OWNER TO geosql;

--
-- Name: pico_id_seq; Type: SEQUENCE; Schema: geodata; Owner: geosql
--

CREATE SEQUENCE geodata.pico_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE geodata.pico_id_seq OWNER TO geosql;

--
-- Name: pico_id_seq; Type: SEQUENCE OWNED BY; Schema: geodata; Owner: geosql
--

ALTER SEQUENCE geodata.pico_id_seq OWNED BY geodata.pico.id;


--
-- Name: pista_pouso_mg; Type: TABLE; Schema: geodata; Owner: geosql
--

CREATE TABLE geodata.pista_pouso_mg (
    id integer NOT NULL,
    geom public.geometry(Point,4326),
    iganome character varying(80),
    tipopista character varying(14),
    usopista character varying(15),
    revestimen character varying(15),
    homologaca character varying(14),
    operaciona character varying(12),
    situacaofi character varying(13),
    largura double precision,
    extensao integer,
    nomeabrev character varying(50)
);


ALTER TABLE geodata.pista_pouso_mg OWNER TO geosql;

--
-- Name: pista_ponto_pouso_mg_id_seq; Type: SEQUENCE; Schema: geodata; Owner: geosql
--

CREATE SEQUENCE geodata.pista_ponto_pouso_mg_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE geodata.pista_ponto_pouso_mg_id_seq OWNER TO geosql;

--
-- Name: pista_ponto_pouso_mg_id_seq; Type: SEQUENCE OWNED BY; Schema: geodata; Owner: geosql
--

ALTER SEQUENCE geodata.pista_ponto_pouso_mg_id_seq OWNED BY geodata.pista_pouso_mg.id;


--
-- Name: reg_geo_imediata_mg; Type: TABLE; Schema: geodata; Owner: geosql
--

CREATE TABLE geodata.reg_geo_imediata_mg (
    geom public.geometry,
    id integer,
    nm_rgi character varying(100),
    cd_rgi character varying(6),
    sigla_uf character varying(2)
);


ALTER TABLE geodata.reg_geo_imediata_mg OWNER TO geosql;

--
-- Name: reg_geo_intermediaria_mg; Type: TABLE; Schema: geodata; Owner: geosql
--

CREATE TABLE geodata.reg_geo_intermediaria_mg (
    geom public.geometry,
    id integer,
    nm_rgint character varying(100),
    cd_rgint character varying(4),
    sigla_uf character varying(2)
);


ALTER TABLE geodata.reg_geo_intermediaria_mg OWNER TO geosql;

--
-- Name: rodovia_br; Type: TABLE; Schema: geodata; Owner: geosql
--

CREATE TABLE geodata.rodovia_br (
    id integer NOT NULL,
    geom public.geometry(LineString,4674),
    objectid integer,
    descseg character varying(254),
    tipopnv character varying(254),
    codigo character varying(254),
    sigla character varying(10)
);


ALTER TABLE geodata.rodovia_br OWNER TO geosql;

--
-- Name: saude_macro_mg; Type: TABLE; Schema: geodata; Owner: geosql
--

CREATE TABLE geodata.saude_macro_mg (
    tid integer NOT NULL,
    geom public.geometry(MultiSurface,4674),
    macro double precision,
    nomemacro character varying(300)
);


ALTER TABLE geodata.saude_macro_mg OWNER TO geosql;

--
-- Name: saude_macro_mg_tid_seq; Type: SEQUENCE; Schema: geodata; Owner: geosql
--

CREATE SEQUENCE geodata.saude_macro_mg_tid_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE geodata.saude_macro_mg_tid_seq OWNER TO geosql;

--
-- Name: saude_macro_mg_tid_seq; Type: SEQUENCE OWNED BY; Schema: geodata; Owner: geosql
--

ALTER SEQUENCE geodata.saude_macro_mg_tid_seq OWNED BY geodata.saude_macro_mg.tid;


--
-- Name: saude_mun_mg; Type: TABLE; Schema: geodata; Owner: geosql
--

CREATE TABLE geodata.saude_mun_mg (
    tid integer NOT NULL,
    geom public.geometry(MultiPolygon,4674),
    cd_mun character varying,
    nm_mun character varying(60),
    cod6 double precision,
    nomemunic character varying(100),
    area double precision,
    popibgetcu2019 double precision,
    polo double precision,
    nomepolo character varying(300),
    macro double precision,
    nomemacro character varying(300)
);


ALTER TABLE geodata.saude_mun_mg OWNER TO geosql;

--
-- Name: saude_mun_mg_tid_seq; Type: SEQUENCE; Schema: geodata; Owner: geosql
--

CREATE SEQUENCE geodata.saude_mun_mg_tid_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE geodata.saude_mun_mg_tid_seq OWNER TO geosql;

--
-- Name: saude_mun_mg_tid_seq; Type: SEQUENCE OWNED BY; Schema: geodata; Owner: geosql
--

ALTER SEQUENCE geodata.saude_mun_mg_tid_seq OWNED BY geodata.saude_mun_mg.tid;


--
-- Name: saude_polo_mg; Type: TABLE; Schema: geodata; Owner: postgres
--

CREATE TABLE geodata.saude_polo_mg (
    id integer NOT NULL,
    geom public.geometry(MultiPolygon,4674),
    tid bigint,
    polo numeric,
    nomepolo character varying(254)
);


ALTER TABLE geodata.saude_polo_mg OWNER TO postgres;

--
-- Name: saude_polo_mg_id_seq; Type: SEQUENCE; Schema: geodata; Owner: postgres
--

CREATE SEQUENCE geodata.saude_polo_mg_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE geodata.saude_polo_mg_id_seq OWNER TO postgres;

--
-- Name: saude_polo_mg_id_seq; Type: SEQUENCE OWNED BY; Schema: geodata; Owner: postgres
--

ALTER SEQUENCE geodata.saude_polo_mg_id_seq OWNED BY geodata.saude_polo_mg.id;


--
-- Name: sede_munbrasil; Type: TABLE; Schema: geodata; Owner: geosql
--

CREATE TABLE geodata.sede_munbrasil (
    id integer NOT NULL,
    geom public.geometry(Point,4326),
    name character varying(33),
    geocodigo_ integer,
    nome_munic character varying(33),
    uf character varying(2)
);


ALTER TABLE geodata.sede_munbrasil OWNER TO geosql;

--
-- Name: sede_munbrasil_id_seq; Type: SEQUENCE; Schema: geodata; Owner: geosql
--

CREATE SEQUENCE geodata.sede_munbrasil_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE geodata.sede_munbrasil_id_seq OWNER TO geosql;

--
-- Name: sede_munbrasil_id_seq; Type: SEQUENCE OWNED BY; Schema: geodata; Owner: geosql
--

ALTER SEQUENCE geodata.sede_munbrasil_id_seq OWNED BY geodata.sede_munbrasil.id;


--
-- Name: set_censo_2010_mg; Type: TABLE; Schema: geodata; Owner: geosql
--

CREATE TABLE geodata.set_censo_2010_mg (
    id numeric NOT NULL,
    geom public.geometry(Polygon,4674),
    gid bigint,
    cd_geocodi character varying(15),
    situacao_s numeric,
    n_dom_part numeric,
    n_dom_pa_1 numeric,
    n_dom_pa_2 numeric,
    n_dom_pa_3 numeric,
    n_dom_pa_4 numeric,
    n_dom_pa_5 numeric,
    n_dom_pa_6 numeric,
    n_dom_pa_7 numeric,
    n_dom_pa_8 numeric,
    n_dom_pa_9 numeric,
    n_dom_cole numeric,
    n_dom_co_1 numeric,
    n_dom_co_2 numeric,
    n_habitant numeric,
    n_homens numeric,
    n_mulheres numeric
);


ALTER TABLE geodata.set_censo_2010_mg OWNER TO geosql;

--
-- Name: trecho_massa_dagua; Type: TABLE; Schema: geodata; Owner: geosql
--

CREATE TABLE geodata.trecho_massa_dagua (
    id integer NOT NULL,
    geom public.geometry(MultiPolygon,4326),
    nome character varying(80),
    geometriaa character varying(4),
    tipotrecho character varying(14),
    regime character varying(30),
    salinidade character varying(16)
);


ALTER TABLE geodata.trecho_massa_dagua OWNER TO geosql;

--
-- Name: trecho_massa_dagua_id_seq; Type: SEQUENCE; Schema: geodata; Owner: geosql
--

CREATE SEQUENCE geodata.trecho_massa_dagua_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE geodata.trecho_massa_dagua_id_seq OWNER TO geosql;

--
-- Name: trecho_massa_dagua_id_seq; Type: SEQUENCE OWNED BY; Schema: geodata; Owner: geosql
--

ALTER SEQUENCE geodata.trecho_massa_dagua_id_seq OWNED BY geodata.trecho_massa_dagua.id;


--
-- Name: area_protecao_especial_mg id; Type: DEFAULT; Schema: geodata; Owner: geosql
--

ALTER TABLE ONLY geodata.area_protecao_especial_mg ALTER COLUMN id SET DEFAULT nextval('geodata.area_protecao_especial_id_seq'::regclass);


--
-- Name: bacia_hidrografica_mg id; Type: DEFAULT; Schema: geodata; Owner: geosql
--

ALTER TABLE ONLY geodata.bacia_hidrografica_mg ALTER COLUMN id SET DEFAULT nextval('geodata.bacia_hidrografica_mg_id_seq'::regclass);


--
-- Name: barragem_rejeito id; Type: DEFAULT; Schema: geodata; Owner: geosql
--

ALTER TABLE ONLY geodata.barragem_rejeito ALTER COLUMN id SET DEFAULT nextval('geodata.barragem_rejeito_id_seq'::regclass);


--
-- Name: comarca_tjmg tid; Type: DEFAULT; Schema: geodata; Owner: geosql
--

ALTER TABLE ONLY geodata.comarca_tjmg ALTER COLUMN tid SET DEFAULT nextval('geodata.comarca_tjmg_tid_seq'::regclass);


--
-- Name: distrito_mg id; Type: DEFAULT; Schema: geodata; Owner: geosql
--

ALTER TABLE ONLY geodata.distrito_mg ALTER COLUMN id SET DEFAULT nextval('geodata.distrito_mg_id_seq'::regclass);


--
-- Name: ferrovia_br gid; Type: DEFAULT; Schema: geodata; Owner: geosql
--

ALTER TABLE ONLY geodata.ferrovia_br ALTER COLUMN gid SET DEFAULT nextval('geodata.ferrovia_gid_seq1'::regclass);


--
-- Name: limite_mg_2017 id; Type: DEFAULT; Schema: geodata; Owner: geosql
--

ALTER TABLE ONLY geodata.limite_mg_2017 ALTER COLUMN id SET DEFAULT nextval('geodata.mg_mg_id_seq'::regclass);


--
-- Name: massa_dagua id; Type: DEFAULT; Schema: geodata; Owner: geosql
--

ALTER TABLE ONLY geodata.massa_dagua ALTER COLUMN id SET DEFAULT nextval('geodata.massa_dagua_id_seq'::regclass);


--
-- Name: pico id; Type: DEFAULT; Schema: geodata; Owner: geosql
--

ALTER TABLE ONLY geodata.pico ALTER COLUMN id SET DEFAULT nextval('geodata.pico_id_seq'::regclass);


--
-- Name: pista_pouso_mg id; Type: DEFAULT; Schema: geodata; Owner: geosql
--

ALTER TABLE ONLY geodata.pista_pouso_mg ALTER COLUMN id SET DEFAULT nextval('geodata.pista_ponto_pouso_mg_id_seq'::regclass);


--
-- Name: saude_macro_mg tid; Type: DEFAULT; Schema: geodata; Owner: geosql
--

ALTER TABLE ONLY geodata.saude_macro_mg ALTER COLUMN tid SET DEFAULT nextval('geodata.saude_macro_mg_tid_seq'::regclass);


--
-- Name: saude_mun_mg tid; Type: DEFAULT; Schema: geodata; Owner: geosql
--

ALTER TABLE ONLY geodata.saude_mun_mg ALTER COLUMN tid SET DEFAULT nextval('geodata.saude_mun_mg_tid_seq'::regclass);


--
-- Name: saude_polo_mg id; Type: DEFAULT; Schema: geodata; Owner: postgres
--

ALTER TABLE ONLY geodata.saude_polo_mg ALTER COLUMN id SET DEFAULT nextval('geodata.saude_polo_mg_id_seq'::regclass);


--
-- Name: sede_munbrasil id; Type: DEFAULT; Schema: geodata; Owner: geosql
--

ALTER TABLE ONLY geodata.sede_munbrasil ALTER COLUMN id SET DEFAULT nextval('geodata.sede_munbrasil_id_seq'::regclass);


--
-- Name: trecho_massa_dagua id; Type: DEFAULT; Schema: geodata; Owner: geosql
--

ALTER TABLE ONLY geodata.trecho_massa_dagua ALTER COLUMN id SET DEFAULT nextval('geodata.trecho_massa_dagua_id_seq'::regclass);


--
-- Data for Name: area_protecao_especial_mg; Type: TABLE DATA; Schema: geodata; Owner: geosql
--

COPY geodata.area_protecao_especial_mg (id, geom, nome, tipo, sigla, anocriacao, atolegal, administra, areaoficia, areacalcul, bioma, ief_escrit, ief_diuc, ief_uc) FROM stdin;
\.
COPY geodata.area_protecao_especial_mg (id, geom, nome, tipo, sigla, anocriacao, atolegal, administra, areaoficia, areacalcul, bioma, ief_escrit, ief_diuc, ief_uc) FROM '$$PATH$$/4752.dat';

--
-- Data for Name: bacia_hidrografica_mg; Type: TABLE DATA; Schema: geodata; Owner: geosql
--

COPY geodata.bacia_hidrografica_mg (id, geom, nome, codogootto, nivelotto, nomeabrev) FROM stdin;
\.
COPY geodata.bacia_hidrografica_mg (id, geom, nome, codogootto, nivelotto, nomeabrev) FROM '$$PATH$$/4754.dat';

--
-- Data for Name: barragem_rejeito; Type: TABLE DATA; Schema: geodata; Owner: geosql
--

COPY geodata.barragem_rejeito (id, geom, nome_barra, nome_empre, cnpj, latdms, londms, uf, nome_munic, minerio_pr, altura, volume, metodo_con, risco, dano_poten, classe, pnsb) FROM stdin;
\.
COPY geodata.barragem_rejeito (id, geom, nome_barra, nome_empre, cnpj, latdms, londms, uf, nome_munic, minerio_pr, altura, volume, metodo_con, risco, dano_poten, classe, pnsb) FROM '$$PATH$$/4777.dat';

--
-- Data for Name: comarca_tjmg; Type: TABLE DATA; Schema: geodata; Owner: geosql
--

COPY geodata.comarca_tjmg (tid, geom, comarca) FROM stdin;
\.
COPY geodata.comarca_tjmg (tid, geom, comarca) FROM '$$PATH$$/4787.dat';

--
-- Data for Name: curso_dagua_mg; Type: TABLE DATA; Schema: geodata; Owner: geosql
--

COPY geodata.curso_dagua_mg (num, geom, id, nome, nuordemcda, nunivotcda) FROM stdin;
\.
COPY geodata.curso_dagua_mg (num, geom, id, nome, nuordemcda, nunivotcda) FROM '$$PATH$$/4779.dat';

--
-- Data for Name: ddd_munic; Type: TABLE DATA; Schema: geodata; Owner: geosql
--

COPY geodata.ddd_munic (codibge, ddd) FROM stdin;
\.
COPY geodata.ddd_munic (codibge, ddd) FROM '$$PATH$$/4756.dat';

--
-- Data for Name: distrito_mg; Type: TABLE DATA; Schema: geodata; Owner: geosql
--

COPY geodata.distrito_mg (id, geom, nome, geocodigo, anoderefer, geometriaa, nomeabrev, igamunicip, igageododi) FROM stdin;
\.
COPY geodata.distrito_mg (id, geom, nome, geocodigo, anoderefer, geometriaa, nomeabrev, igamunicip, igageododi) FROM '$$PATH$$/4757.dat';

--
-- Data for Name: estado; Type: TABLE DATA; Schema: geodata; Owner: geosql
--

COPY geodata.estado (uf, sigla, geom, pop2000, homens2010, mulheres2010, poprural2010, popurb2010, pop2010, regiao) FROM stdin;
\.
COPY geodata.estado (uf, sigla, geom, pop2000, homens2010, mulheres2010, poprural2010, popurb2010, pop2010, regiao) FROM '$$PATH$$/4759.dat';

--
-- Data for Name: ferrovia_br; Type: TABLE DATA; Schema: geodata; Owner: geosql
--

COPY geodata.ferrovia_br (gid, ferrovia, operacao, observacao, extensaokm, bitolatipo, produtos, ferrosigla, pnvcoin, operadora, codpnvsimp, modal, bitola_ext, situacao, cod_pnv, geom) FROM stdin;
\.
COPY geodata.ferrovia_br (gid, ferrovia, operacao, observacao, extensaokm, bitolatipo, produtos, ferrosigla, pnvcoin, operadora, codpnvsimp, modal, bitola_ext, situacao, cod_pnv, geom) FROM '$$PATH$$/4760.dat';

--
-- Data for Name: limite_mg; Type: TABLE DATA; Schema: geodata; Owner: geosql
--

COPY geodata.limite_mg (geom, id, nome, geocodigo, sigla) FROM stdin;
\.
COPY geodata.limite_mg (geom, id, nome, geocodigo, sigla) FROM '$$PATH$$/4795.dat';

--
-- Data for Name: limite_mg_2017; Type: TABLE DATA; Schema: geodata; Owner: geosql
--

COPY geodata.limite_mg_2017 (id, geom, nome, geocodigo, sigla, mesanorefe) FROM stdin;
\.
COPY geodata.limite_mg_2017 (id, geom, nome, geocodigo, sigla, mesanorefe) FROM '$$PATH$$/4762.dat';

--
-- Data for Name: localidade_ibge; Type: TABLE DATA; Schema: geodata; Owner: geosql
--

COPY geodata.localidade_ibge (id, geom, cd_geocodi, tipo, cd_geocodb, nm_bairro, cd_geocods, nm_subdist, cd_geocodd, nm_distrit, cd_geocodm, nm_municip, nm_micro, nm_meso, nm_uf, cd_nivel, cd_categor, nm_categor, nm_localid, long, lat, alt, gmrotation) FROM stdin;
\.
COPY geodata.localidade_ibge (id, geom, cd_geocodi, tipo, cd_geocodb, nm_bairro, cd_geocods, nm_subdist, cd_geocodd, nm_distrit, cd_geocodm, nm_municip, nm_micro, nm_meso, nm_uf, cd_nivel, cd_categor, nm_categor, nm_localid, long, lat, alt, gmrotation) FROM '$$PATH$$/4763.dat';

--
-- Data for Name: macrorregiao_mg; Type: TABLE DATA; Schema: geodata; Owner: geosql
--

COPY geodata.macrorregiao_mg (geom, tid, macroreg) FROM stdin;
\.
COPY geodata.macrorregiao_mg (geom, tid, macroreg) FROM '$$PATH$$/4791.dat';

--
-- Data for Name: massa_dagua; Type: TABLE DATA; Schema: geodata; Owner: geosql
--

COPY geodata.massa_dagua (id, geom, nome, geometriaa, tipomassad, regime, salinidade, igageocodi, igami) FROM stdin;
\.
COPY geodata.massa_dagua (id, geom, nome, geometriaa, tipomassad, regime, salinidade, igageocodi, igami) FROM '$$PATH$$/4764.dat';

--
-- Data for Name: mesorregiao_mg; Type: TABLE DATA; Schema: geodata; Owner: geosql
--

COPY geodata.mesorregiao_mg (geom, id, nm_meso, geocme) FROM stdin;
\.
COPY geodata.mesorregiao_mg (geom, id, nm_meso, geocme) FROM '$$PATH$$/4792.dat';

--
-- Data for Name: microrregiao_mg; Type: TABLE DATA; Schema: geodata; Owner: geosql
--

COPY geodata.microrregiao_mg (geom, id, nm_micro, geocmi) FROM stdin;
\.
COPY geodata.microrregiao_mg (geom, id, nm_micro, geocmi) FROM '$$PATH$$/4790.dat';

--
-- Data for Name: munbrasilpib; Type: TABLE DATA; Schema: geodata; Owner: geosql
--

COPY geodata.munbrasilpib (nommuni, sigla, pib2006, pib2007, pib2008, pib2009, pib2010, percapita2010, cod) FROM stdin;
\.
COPY geodata.munbrasilpib (nommuni, sigla, pib2006, pib2007, pib2008, pib2009, pib2010, percapita2010, cod) FROM '$$PATH$$/4767.dat';

--
-- Data for Name: municipio_mg; Type: TABLE DATA; Schema: geodata; Owner: geosql
--

COPY geodata.municipio_mg (cd_mun, geom, nm_mun, sigla_uf, area_km2) FROM stdin;
\.
COPY geodata.municipio_mg (cd_mun, geom, nm_mun, sigla_uf, area_km2) FROM '$$PATH$$/4775.dat';

--
-- Data for Name: pico; Type: TABLE DATA; Schema: geodata; Owner: geosql
--

COPY geodata.pico (id, geom, nome, geometriaa, nomeabrev, cota, igalong, igalat, igageocodi, igageoco0) FROM stdin;
\.
COPY geodata.pico (id, geom, nome, geometriaa, nomeabrev, cota, igalong, igalat, igageocodi, igageoco0) FROM '$$PATH$$/4768.dat';

--
-- Data for Name: pista_pouso_mg; Type: TABLE DATA; Schema: geodata; Owner: geosql
--

COPY geodata.pista_pouso_mg (id, geom, iganome, tipopista, usopista, revestimen, homologaca, operaciona, situacaofi, largura, extensao, nomeabrev) FROM stdin;
\.
COPY geodata.pista_pouso_mg (id, geom, iganome, tipopista, usopista, revestimen, homologaca, operaciona, situacaofi, largura, extensao, nomeabrev) FROM '$$PATH$$/4770.dat';

--
-- Data for Name: reg_geo_imediata_mg; Type: TABLE DATA; Schema: geodata; Owner: geosql
--

COPY geodata.reg_geo_imediata_mg (geom, id, nm_rgi, cd_rgi, sigla_uf) FROM stdin;
\.
COPY geodata.reg_geo_imediata_mg (geom, id, nm_rgi, cd_rgi, sigla_uf) FROM '$$PATH$$/4793.dat';

--
-- Data for Name: reg_geo_intermediaria_mg; Type: TABLE DATA; Schema: geodata; Owner: geosql
--

COPY geodata.reg_geo_intermediaria_mg (geom, id, nm_rgint, cd_rgint, sigla_uf) FROM stdin;
\.
COPY geodata.reg_geo_intermediaria_mg (geom, id, nm_rgint, cd_rgint, sigla_uf) FROM '$$PATH$$/4794.dat';

--
-- Data for Name: rodovia_br; Type: TABLE DATA; Schema: geodata; Owner: geosql
--

COPY geodata.rodovia_br (id, geom, objectid, descseg, tipopnv, codigo, sigla) FROM stdin;
\.
COPY geodata.rodovia_br (id, geom, objectid, descseg, tipopnv, codigo, sigla) FROM '$$PATH$$/4778.dat';

--
-- Data for Name: saude_macro_mg; Type: TABLE DATA; Schema: geodata; Owner: geosql
--

COPY geodata.saude_macro_mg (tid, geom, macro, nomemacro) FROM stdin;
\.
COPY geodata.saude_macro_mg (tid, geom, macro, nomemacro) FROM '$$PATH$$/4785.dat';

--
-- Data for Name: saude_mun_mg; Type: TABLE DATA; Schema: geodata; Owner: geosql
--

COPY geodata.saude_mun_mg (tid, geom, cd_mun, nm_mun, cod6, nomemunic, area, popibgetcu2019, polo, nomepolo, macro, nomemacro) FROM stdin;
\.
COPY geodata.saude_mun_mg (tid, geom, cd_mun, nm_mun, cod6, nomemunic, area, popibgetcu2019, polo, nomepolo, macro, nomemacro) FROM '$$PATH$$/4783.dat';

--
-- Data for Name: saude_polo_mg; Type: TABLE DATA; Schema: geodata; Owner: postgres
--

COPY geodata.saude_polo_mg (id, geom, tid, polo, nomepolo) FROM stdin;
\.
COPY geodata.saude_polo_mg (id, geom, tid, polo, nomepolo) FROM '$$PATH$$/4789.dat';

--
-- Data for Name: sede_munbrasil; Type: TABLE DATA; Schema: geodata; Owner: geosql
--

COPY geodata.sede_munbrasil (id, geom, name, geocodigo_, nome_munic, uf) FROM stdin;
\.
COPY geodata.sede_munbrasil (id, geom, name, geocodigo_, nome_munic, uf) FROM '$$PATH$$/4781.dat';

--
-- Data for Name: set_censo_2010_mg; Type: TABLE DATA; Schema: geodata; Owner: geosql
--

COPY geodata.set_censo_2010_mg (id, geom, gid, cd_geocodi, situacao_s, n_dom_part, n_dom_pa_1, n_dom_pa_2, n_dom_pa_3, n_dom_pa_4, n_dom_pa_5, n_dom_pa_6, n_dom_pa_7, n_dom_pa_8, n_dom_pa_9, n_dom_cole, n_dom_co_1, n_dom_co_2, n_habitant, n_homens, n_mulheres) FROM stdin;
\.
COPY geodata.set_censo_2010_mg (id, geom, gid, cd_geocodi, situacao_s, n_dom_part, n_dom_pa_1, n_dom_pa_2, n_dom_pa_3, n_dom_pa_4, n_dom_pa_5, n_dom_pa_6, n_dom_pa_7, n_dom_pa_8, n_dom_pa_9, n_dom_cole, n_dom_co_1, n_dom_co_2, n_habitant, n_homens, n_mulheres) FROM '$$PATH$$/4772.dat';

--
-- Data for Name: trecho_massa_dagua; Type: TABLE DATA; Schema: geodata; Owner: geosql
--

COPY geodata.trecho_massa_dagua (id, geom, nome, geometriaa, tipotrecho, regime, salinidade) FROM stdin;
\.
COPY geodata.trecho_massa_dagua (id, geom, nome, geometriaa, tipotrecho, regime, salinidade) FROM '$$PATH$$/4773.dat';

--
-- Name: area_protecao_especial_id_seq; Type: SEQUENCE SET; Schema: geodata; Owner: geosql
--

SELECT pg_catalog.setval('geodata.area_protecao_especial_id_seq', 24, true);


--
-- Name: bacia_hidrografica_mg_id_seq; Type: SEQUENCE SET; Schema: geodata; Owner: geosql
--

SELECT pg_catalog.setval('geodata.bacia_hidrografica_mg_id_seq', 17, true);


--
-- Name: barragem_rejeito_id_seq; Type: SEQUENCE SET; Schema: geodata; Owner: geosql
--

SELECT pg_catalog.setval('geodata.barragem_rejeito_id_seq', 769, true);


--
-- Name: comarca_tjmg_tid_seq; Type: SEQUENCE SET; Schema: geodata; Owner: geosql
--

SELECT pg_catalog.setval('geodata.comarca_tjmg_tid_seq', 296, true);


--
-- Name: distrito_mg_id_seq; Type: SEQUENCE SET; Schema: geodata; Owner: geosql
--

SELECT pg_catalog.setval('geodata.distrito_mg_id_seq', 1688, true);


--
-- Name: ferrovia_gid_seq1; Type: SEQUENCE SET; Schema: geodata; Owner: geosql
--

SELECT pg_catalog.setval('geodata.ferrovia_gid_seq1', 1965, true);


--
-- Name: massa_dagua_id_seq; Type: SEQUENCE SET; Schema: geodata; Owner: geosql
--

SELECT pg_catalog.setval('geodata.massa_dagua_id_seq', 5084, true);


--
-- Name: mg_mg_id_seq; Type: SEQUENCE SET; Schema: geodata; Owner: geosql
--

SELECT pg_catalog.setval('geodata.mg_mg_id_seq', 1, true);


--
-- Name: pico_id_seq; Type: SEQUENCE SET; Schema: geodata; Owner: geosql
--

SELECT pg_catalog.setval('geodata.pico_id_seq', 15, true);


--
-- Name: pista_ponto_pouso_mg_id_seq; Type: SEQUENCE SET; Schema: geodata; Owner: geosql
--

SELECT pg_catalog.setval('geodata.pista_ponto_pouso_mg_id_seq', 144, true);


--
-- Name: saude_macro_mg_tid_seq; Type: SEQUENCE SET; Schema: geodata; Owner: geosql
--

SELECT pg_catalog.setval('geodata.saude_macro_mg_tid_seq', 14, true);


--
-- Name: saude_mun_mg_tid_seq; Type: SEQUENCE SET; Schema: geodata; Owner: geosql
--

SELECT pg_catalog.setval('geodata.saude_mun_mg_tid_seq', 853, true);


--
-- Name: saude_polo_mg_id_seq; Type: SEQUENCE SET; Schema: geodata; Owner: postgres
--

SELECT pg_catalog.setval('geodata.saude_polo_mg_id_seq', 88, true);


--
-- Name: sede_munbrasil_id_seq; Type: SEQUENCE SET; Schema: geodata; Owner: geosql
--

SELECT pg_catalog.setval('geodata.sede_munbrasil_id_seq', 5570, true);


--
-- Name: trecho_massa_dagua_id_seq; Type: SEQUENCE SET; Schema: geodata; Owner: geosql
--

SELECT pg_catalog.setval('geodata.trecho_massa_dagua_id_seq', 1056, true);


--
-- Name: curso_dagua_mg MG_Curso_Dagua_pkey; Type: CONSTRAINT; Schema: geodata; Owner: geosql
--

ALTER TABLE ONLY geodata.curso_dagua_mg
    ADD CONSTRAINT "MG_Curso_Dagua_pkey" PRIMARY KEY (num);


--
-- Name: area_protecao_especial_mg area_protecao_especial_pkey; Type: CONSTRAINT; Schema: geodata; Owner: geosql
--

ALTER TABLE ONLY geodata.area_protecao_especial_mg
    ADD CONSTRAINT area_protecao_especial_pkey PRIMARY KEY (id);


--
-- Name: bacia_hidrografica_mg bacia_hidrografica_mg_pkey; Type: CONSTRAINT; Schema: geodata; Owner: geosql
--

ALTER TABLE ONLY geodata.bacia_hidrografica_mg
    ADD CONSTRAINT bacia_hidrografica_mg_pkey PRIMARY KEY (id);


--
-- Name: barragem_rejeito barragem_rejeito_pkey; Type: CONSTRAINT; Schema: geodata; Owner: geosql
--

ALTER TABLE ONLY geodata.barragem_rejeito
    ADD CONSTRAINT barragem_rejeito_pkey PRIMARY KEY (id);


--
-- Name: comarca_tjmg comarca_tjmg_pkey; Type: CONSTRAINT; Schema: geodata; Owner: geosql
--

ALTER TABLE ONLY geodata.comarca_tjmg
    ADD CONSTRAINT comarca_tjmg_pkey PRIMARY KEY (tid);


--
-- Name: municipio_mg mg_municipio_pkey; Type: CONSTRAINT; Schema: geodata; Owner: geosql
--

ALTER TABLE ONLY geodata.municipio_mg
    ADD CONSTRAINT mg_municipio_pkey PRIMARY KEY (cd_mun);


--
-- Name: rodovia_br rodovia_br_pkey; Type: CONSTRAINT; Schema: geodata; Owner: geosql
--

ALTER TABLE ONLY geodata.rodovia_br
    ADD CONSTRAINT rodovia_br_pkey PRIMARY KEY (id);


--
-- Name: saude_macro_mg saude_macro_mg_pkey; Type: CONSTRAINT; Schema: geodata; Owner: geosql
--

ALTER TABLE ONLY geodata.saude_macro_mg
    ADD CONSTRAINT saude_macro_mg_pkey PRIMARY KEY (tid);


--
-- Name: saude_mun_mg saude_mun_mg_pkey; Type: CONSTRAINT; Schema: geodata; Owner: geosql
--

ALTER TABLE ONLY geodata.saude_mun_mg
    ADD CONSTRAINT saude_mun_mg_pkey PRIMARY KEY (tid);


--
-- Name: saude_polo_mg saude_polo_mg_pkey; Type: CONSTRAINT; Schema: geodata; Owner: postgres
--

ALTER TABLE ONLY geodata.saude_polo_mg
    ADD CONSTRAINT saude_polo_mg_pkey PRIMARY KEY (id);


--
-- Name: sede_munbrasil sede_munbrasil_pkey; Type: CONSTRAINT; Schema: geodata; Owner: geosql
--

ALTER TABLE ONLY geodata.sede_munbrasil
    ADD CONSTRAINT sede_munbrasil_pkey PRIMARY KEY (id);


--
-- Name: sidx_MG_Curso_Dagua_geom; Type: INDEX; Schema: geodata; Owner: geosql
--

CREATE INDEX "sidx_MG_Curso_Dagua_geom" ON geodata.curso_dagua_mg USING gist (geom);


--
-- Name: sidx_area_protecao_especial_mg_geom; Type: INDEX; Schema: geodata; Owner: geosql
--

CREATE INDEX sidx_area_protecao_especial_mg_geom ON geodata.area_protecao_especial_mg USING gist (geom);


--
-- Name: sidx_bacia_hidrografica_mg_geom; Type: INDEX; Schema: geodata; Owner: geosql
--

CREATE INDEX sidx_bacia_hidrografica_mg_geom ON geodata.bacia_hidrografica_mg USING gist (geom);


--
-- Name: sidx_barragem_rejeito_geom; Type: INDEX; Schema: geodata; Owner: geosql
--

CREATE INDEX sidx_barragem_rejeito_geom ON geodata.barragem_rejeito USING gist (geom);


--
-- Name: sidx_comarca_tjmg_geom; Type: INDEX; Schema: geodata; Owner: geosql
--

CREATE INDEX sidx_comarca_tjmg_geom ON geodata.comarca_tjmg USING gist (geom);


--
-- Name: sidx_distrito_mg_geom; Type: INDEX; Schema: geodata; Owner: geosql
--

CREATE INDEX sidx_distrito_mg_geom ON geodata.distrito_mg USING gist (geom);


--
-- Name: sidx_estado_geom; Type: INDEX; Schema: geodata; Owner: geosql
--

CREATE INDEX sidx_estado_geom ON geodata.estado USING gist (geom);


--
-- Name: sidx_ferrovia_geom; Type: INDEX; Schema: geodata; Owner: geosql
--

CREATE INDEX sidx_ferrovia_geom ON geodata.ferrovia_br USING gist (geom);


--
-- Name: sidx_limite_mg_geom; Type: INDEX; Schema: geodata; Owner: geosql
--

CREATE INDEX sidx_limite_mg_geom ON geodata.limite_mg_2017 USING gist (geom);


--
-- Name: sidx_localidade_ibge_geom; Type: INDEX; Schema: geodata; Owner: geosql
--

CREATE INDEX sidx_localidade_ibge_geom ON geodata.localidade_ibge USING gist (geom);


--
-- Name: sidx_massa_dagua_geom; Type: INDEX; Schema: geodata; Owner: geosql
--

CREATE INDEX sidx_massa_dagua_geom ON geodata.massa_dagua USING gist (geom);


--
-- Name: sidx_mg_municipio_geom; Type: INDEX; Schema: geodata; Owner: geosql
--

CREATE INDEX sidx_mg_municipio_geom ON geodata.municipio_mg USING gist (geom);


--
-- Name: sidx_pico_geom; Type: INDEX; Schema: geodata; Owner: geosql
--

CREATE INDEX sidx_pico_geom ON geodata.pico USING gist (geom);


--
-- Name: sidx_pista_ponto_pouso_mg_geom; Type: INDEX; Schema: geodata; Owner: geosql
--

CREATE INDEX sidx_pista_ponto_pouso_mg_geom ON geodata.pista_pouso_mg USING gist (geom);


--
-- Name: sidx_rodovia_br_geom; Type: INDEX; Schema: geodata; Owner: geosql
--

CREATE INDEX sidx_rodovia_br_geom ON geodata.rodovia_br USING gist (geom);


--
-- Name: sidx_saude_macro_mg_geom; Type: INDEX; Schema: geodata; Owner: geosql
--

CREATE INDEX sidx_saude_macro_mg_geom ON geodata.saude_macro_mg USING gist (geom);


--
-- Name: sidx_saude_mun_mg_geom; Type: INDEX; Schema: geodata; Owner: geosql
--

CREATE INDEX sidx_saude_mun_mg_geom ON geodata.saude_mun_mg USING gist (geom);


--
-- Name: sidx_saude_polo_mg_geom; Type: INDEX; Schema: geodata; Owner: postgres
--

CREATE INDEX sidx_saude_polo_mg_geom ON geodata.saude_polo_mg USING gist (geom);


--
-- Name: sidx_sede_munbrasil_geom; Type: INDEX; Schema: geodata; Owner: geosql
--

CREATE INDEX sidx_sede_munbrasil_geom ON geodata.sede_munbrasil USING gist (geom);


--
-- Name: sidx_set_censo_2010_dados_geom; Type: INDEX; Schema: geodata; Owner: geosql
--

CREATE INDEX sidx_set_censo_2010_dados_geom ON geodata.set_censo_2010_mg USING gist (geom);


--
-- Name: sidx_trecho_massa_dagua_geom; Type: INDEX; Schema: geodata; Owner: geosql
--

CREATE INDEX sidx_trecho_massa_dagua_geom ON geodata.trecho_massa_dagua USING gist (geom);


--
-- Name: DATABASE geosql_minasgerais; Type: ACL; Schema: -; Owner: geosql
--

GRANT TEMPORARY ON DATABASE geosql_minasgerais TO matheus;


--
-- Name: SCHEMA geodata; Type: ACL; Schema: -; Owner: postgres
--

GRANT USAGE ON SCHEMA geodata TO geosql;
GRANT USAGE ON SCHEMA geodata TO matheus;


--
-- PostgreSQL database dump complete
--

