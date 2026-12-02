import json
import math
import os
from contextlib import contextmanager

from flask import Flask, abort, jsonify, request, send_from_directory
from psycopg2 import pool
from psycopg2.extras import RealDictCursor

app = Flask(__name__, static_folder="static", static_url_path="")

DB_POOL = pool.ThreadedConnectionPool(
    1,
    10,
    host=os.getenv("PGHOST", "db"),
    port=int(os.getenv("PGPORT", "5432")),
    dbname=os.getenv("PGDATABASE", "geosaude"),
    user=os.getenv("PGUSER", "postgres"),
    password=os.getenv("PGPASSWORD", "postgres"),
)


@contextmanager
def db_cursor():
    conn = DB_POOL.getconn()
    try:
        with conn.cursor(cursor_factory=RealDictCursor) as cur:
            yield cur
    finally:
        DB_POOL.putconn(conn)


def as_float(name, default=None):
    value = request.args.get(name)
    if value is None or value == "":
        return default
    try:
        result = float(value)
        return result if math.isfinite(result) else default
    except ValueError:
        return default


def as_int(name, default=None):
    value = request.args.get(name)
    if value is None or value == "":
        return default
    try:
        return int(value)
    except ValueError:
        return default


@app.get("/")
def index():
    return send_from_directory(app.static_folder, "index.html")


@app.get("/api/health")
def health():
    with db_cursor() as cur:
        cur.execute("SELECT 1 AS ok")
        row = cur.fetchone()
    return jsonify({"status": "ok", "database": row["ok"] == 1})


@app.get("/api/summary")
def summary():
    with db_cursor() as cur:
        cur.execute("""
            SELECT
                (SELECT COUNT(*) FROM geosaude.municipio) AS municipios,
                (SELECT COUNT(*) FROM geosaude.estabelecimento) AS estabelecimentos
        """)
        totals = cur.fetchone()

        cur.execute("""
            SELECT categoria, COUNT(*) AS quantidade
            FROM geosaude.estabelecimento
            GROUP BY categoria
            ORDER BY quantidade DESC, categoria
        """)
        categories = cur.fetchall()

        cur.execute("""
            SELECT fonte, referencia, url, carregado_em, registros
            FROM geosaude.carga_dados
            ORDER BY fonte
        """)
        sources = cur.fetchall()

    return jsonify({
        "municipios": totals["municipios"],
        "estabelecimentos": totals["estabelecimentos"],
        "categorias": categories,
        "fontes": sources,
    })


@app.get("/api/municipios/list")
def municipality_list():
    with db_cursor() as cur:
        cur.execute("""
            SELECT m.cd_mun, m.nome, COUNT(e.id) AS estabelecimentos
            FROM geosaude.municipio m
            LEFT JOIN geosaude.estabelecimento e ON e.municipio_cd = m.cd_mun
            GROUP BY m.cd_mun, m.nome
            ORDER BY m.nome
        """)
        rows = cur.fetchall()
    return jsonify(rows)


@app.get("/api/municipios")
def municipalities():
    # Envia a geometria da base local sem simplificação adicional para o hover.
    with db_cursor() as cur:
        cur.execute("""
            SELECT
                m.cd_mun,
                m.nome,
                m.area_km2,
                m.populacao,
                m.ano_populacao,
                m.populacao::numeric / NULLIF(m.area_km2, 0) AS densidade_demografica,
                COUNT(e.id) * 10000.0 / NULLIF(m.populacao, 0) AS estabelecimentos_por_10_mil,
                COUNT(e.id) AS estabelecimentos,
                ST_AsGeoJSON(ST_Transform(m.geom, 4326)) AS geometry
            FROM geosaude.municipio m
            LEFT JOIN geosaude.estabelecimento e ON e.municipio_cd = m.cd_mun
            GROUP BY m.cd_mun, m.nome, m.area_km2, m.geom, m.populacao, m.ano_populacao
            ORDER BY m.nome
        """)
        rows = cur.fetchall()

    features = []
    for row in rows:
        features.append({
            "type": "Feature",
            "geometry": json.loads(row["geometry"]),
            "properties": {
                "cd_mun": row["cd_mun"],
                "nome": row["nome"],
                "area_km2": float(row["area_km2"] or 0),
                "estabelecimentos": row["estabelecimentos"],
                "populacao": row["populacao"],
                "ano_populacao": row["ano_populacao"],
                "densidade_demografica": float(row["densidade_demografica"]) if row["densidade_demografica"] is not None else None,
                "estabelecimentos_por_10_mil": float(row["estabelecimentos_por_10_mil"]) if row["estabelecimentos_por_10_mil"] is not None else None,
            },
        })
    return jsonify({"type": "FeatureCollection", "features": features})


@app.get("/api/municipios/<cd_mun>/stats")
def municipality_stats(cd_mun):
    with db_cursor() as cur:
        cur.execute("""
            SELECT cd_mun, nome, area_km2, populacao, ano_populacao,
                   populacao::numeric / NULLIF(area_km2, 0) AS densidade_demografica
            FROM geosaude.municipio
            WHERE cd_mun = %s
        """, (cd_mun,))
        municipality = cur.fetchone()
        if not municipality:
            return jsonify({"error": "Município não encontrado"}), 404

        cur.execute("""
            SELECT categoria, COUNT(*) AS quantidade
            FROM geosaude.estabelecimento
            WHERE municipio_cd = %s
            GROUP BY categoria
            ORDER BY quantidade DESC, categoria
        """, (cd_mun,))
        categories = cur.fetchall()

        cur.execute("""
            SELECT COUNT(*) AS total,
                   COUNT(*) * 10000.0 / NULLIF(%s::numeric, 0) AS estabelecimentos_por_10_mil,
                   %s::numeric / NULLIF(COUNT(*), 0) AS habitantes_por_estabelecimento
            FROM geosaude.estabelecimento
            WHERE municipio_cd = %s
        """, (municipality["populacao"], municipality["populacao"], cd_mun))
        indicators = cur.fetchone()
        total = indicators["total"]

    return jsonify({
        "cd_mun": municipality["cd_mun"],
        "nome": municipality["nome"],
        "area_km2": float(municipality["area_km2"] or 0),
        "estabelecimentos": total,
        "populacao": municipality["populacao"],
        "ano_populacao": municipality["ano_populacao"],
        "densidade_demografica": float(municipality["densidade_demografica"]) if municipality["densidade_demografica"] is not None else None,
        "estabelecimentos_por_10_mil": float(indicators["estabelecimentos_por_10_mil"]) if indicators["estabelecimentos_por_10_mil"] is not None else None,
        "habitantes_por_estabelecimento": float(indicators["habitantes_por_estabelecimento"]) if indicators["habitantes_por_estabelecimento"] is not None else None,
        "categorias": categories,
    })


def sus_filter():
    value = request.args.get("vinc_sus", "")
    predicates = {"": "", "1": "e.vinc_sus IS TRUE", "0": "e.vinc_sus IS FALSE", "unknown": "e.vinc_sus IS NULL"}
    if value not in predicates:
        abort(400, description="Filtro de vínculo SUS inválido")
    return predicates[value]


def build_facility_filters():
    clauses = []
    params = []
    if sus_filter():
        clauses.append(sus_filter())

    municipio = request.args.get("municipio")
    categoria = request.args.get("categoria")
    q = (request.args.get("q") or "").strip()
    grupo = request.args.get("grupo_natureza_juridica")
    if grupo:
        clauses.append("e.grupo_natureza_juridica = %s")
        params.append(grupo)

    if municipio:
        clauses.append("e.municipio_cd = %s")
        params.append(municipio)
    if categoria and categoria != "Todos":
        clauses.append("e.categoria = %s")
        params.append(categoria)
    if q:
        clauses.append("""
            (
                e.nome_fantasia ILIKE %s OR
                e.razao_social ILIKE %s OR
                e.tipo ILIKE %s OR
                e.municipio_nome ILIKE %s OR
                e.cnes ILIKE %s
            )
        """)
        term = f"%{q}%"
        params.extend([term] * 5)

    bbox = request.args.get("bbox")
    if bbox:
        try:
            west, south, east, north = [float(x) for x in bbox.split(",")]
            clauses.append("e.geom && ST_MakeEnvelope(%s, %s, %s, %s, 4326)")
            params.extend([west, south, east, north])
        except (ValueError, TypeError):
            pass

    if "lat" in request.args and "lng" in request.args:
        lat, lng = as_float("lat"), as_float("lng")
        if lat is not None and lng is not None and -90 <= lat <= 90 and -180 <= lng <= 180:
            radius = max(1, min(as_float("radius_km", 25), 250))
            clauses.append("ST_DWithin(e.geom::geography, ST_SetSRID(ST_MakePoint(%s,%s),4326)::geography, %s)")
            params.extend([lng, lat, radius * 1000])
    return clauses, params


@app.get("/api/estabelecimentos")
def facilities():
    clauses, params = build_facility_filters()
    where = "WHERE " + " AND ".join(clauses) if clauses else ""
    limit = max(1, min(as_int("limit", 2000), 4000))

    with db_cursor() as cur:
        cur.execute(f"""
            SELECT COUNT(*) AS total
            FROM geosaude.estabelecimento e
            {where}
        """, tuple(params))
        total = cur.fetchone()["total"]

        cur.execute(f"""
            SELECT
                e.id, e.cnes, e.nome_fantasia, e.razao_social,
                e.tipo, e.categoria, e.logradouro, e.numero,
                e.bairro, e.telefone, e.municipio_cd, e.municipio_nome,
                e.latitude, e.longitude, e.complemento, e.cep,
                e.natureza_juridica, e.grupo_natureza_juridica, e.vinc_sus,
                COUNT(*) OVER (PARTITION BY e.latitude, e.longitude) AS quantidade_local
            FROM geosaude.estabelecimento e
            {where}
            ORDER BY e.nome_fantasia NULLS LAST, e.id
            LIMIT %s
        """, tuple(params + [limit]))
        rows = cur.fetchall()

    return jsonify({
        "total": total,
        "limit": limit,
        "truncated": total > limit,
        "items": rows,
    })


@app.get("/api/estabelecimentos/<int:facility_id>/local")
def facilities_at_location(facility_id):
    clauses, params = build_facility_filters()
    clauses.append("e.latitude = origin.latitude AND e.longitude = origin.longitude")
    where = " AND ".join(clauses)
    with db_cursor() as cur:
        cur.execute(f"""
            SELECT e.id, e.cnes, e.nome_fantasia, e.categoria, e.tipo,
                   e.municipio_nome, e.latitude, e.longitude, e.logradouro,
                   e.numero, e.complemento, e.cep, e.grupo_natureza_juridica, e.vinc_sus
            FROM geosaude.estabelecimento e
            JOIN geosaude.estabelecimento origin ON origin.id = %s
            WHERE {where}
            ORDER BY e.nome_fantasia NULLS LAST, e.id
        """, (facility_id, *params))
        return jsonify(cur.fetchall())


@app.get("/api/search")
def search():
    q = (request.args.get("q") or "").strip()
    if len(q) < 2:
        return jsonify([])
    with db_cursor() as cur:
        term = f"%{q}%"
        sus = sus_filter()
        cur.execute(f"""
            SELECT
                id, cnes, nome_fantasia, tipo, categoria,
                municipio_nome, bairro, latitude, longitude, vinc_sus
            FROM geosaude.estabelecimento e
            WHERE (nome_fantasia ILIKE %s
               OR razao_social ILIKE %s
               OR cnes ILIKE %s
               OR municipio_nome ILIKE %s
               OR tipo ILIKE %s
               OR categoria ILIKE %s)
            {"AND " + sus if sus else ""}
            ORDER BY
                CASE WHEN nome_fantasia ILIKE %s THEN 0 ELSE 1 END,
                nome_fantasia NULLS LAST
            LIMIT 20
        """, (term, term, term, term, term, term, f"{q}%"))
        return jsonify(cur.fetchall())


@app.get("/api/nearest")
def nearest():
    lat = as_float("lat")
    lng = as_float("lng")
    if lat is None or lng is None or not (-90 <= lat <= 90 and -180 <= lng <= 180):
        return jsonify({"error": "Informe latitude e longitude válidas"}), 400

    radius_km = max(1, min(as_float("radius_km", 25), 250))
    limit = max(1, min(as_int("limit", 10), 30))
    categoria = request.args.get("categoria")
    municipio = request.args.get("municipio")
    grupo = request.args.get("grupo_natureza_juridica")

    clauses = ["ST_DWithin(e.geom::geography, p.g, %s)"]
    params = [lng, lat, radius_km * 1000]

    if categoria and categoria != "Todos":
        clauses.append("e.categoria = %s")
        params.append(categoria)
    if municipio:
        clauses.append("e.municipio_cd = %s")
        params.append(municipio)

    if grupo:
        clauses.append("e.grupo_natureza_juridica = %s")
        params.append(grupo)

    if sus_filter():
        clauses.append(sus_filter())

    params.append(limit)
    where = " AND ".join(clauses)

    with db_cursor() as cur:
        cur.execute(f"""
            WITH p AS (
                SELECT ST_SetSRID(ST_MakePoint(%s, %s), 4326)::geography AS g
            )
            SELECT
                e.id, e.cnes, e.nome_fantasia, e.razao_social,
                e.tipo, e.categoria, e.logradouro, e.numero,
                e.bairro, e.telefone, e.municipio_cd, e.municipio_nome,
                e.latitude, e.longitude, e.complemento, e.cep,
                e.natureza_juridica, e.grupo_natureza_juridica, e.vinc_sus,
                ROUND((ST_Distance(e.geom::geography, p.g) / 1000.0)::numeric, 2) AS distancia_km
            FROM geosaude.estabelecimento e
            CROSS JOIN p
            WHERE {where}
            ORDER BY ST_Distance(e.geom::geography, p.g)
            LIMIT %s
        """, tuple(params))
        rows = cur.fetchall()

    return jsonify({
        "residencia": {"lat": lat, "lng": lng},
        "raio_km": radius_km,
        "items": rows,
    })


@app.get("/api/estabelecimentos/<int:facility_id>")
def facility_detail(facility_id):
    lat, lng = as_float("lat"), as_float("lng")
    distance = "NULL::numeric"
    params = []
    if "lat" in request.args or "lng" in request.args:
        if lat is None or lng is None or not (-90 <= lat <= 90 and -180 <= lng <= 180):
            return jsonify({"error": "Informe latitude e longitude válidas"}), 400
        distance = "ROUND((ST_Distance(geom::geography, ST_SetSRID(ST_MakePoint(%s, %s),4326)::geography) / 1000.0)::numeric, 2)"
        params.extend([lng, lat])
    with db_cursor() as cur:
        cur.execute(f"""
            SELECT
                id, cnes, nome_fantasia, razao_social, tipo, categoria,
                logradouro, numero, bairro, telefone, complemento, cep,
                natureza_juridica, grupo_natureza_juridica, vinc_sus,
                municipio_cd, municipio_nome, latitude, longitude,
                {distance} AS distancia_km
            FROM geosaude.estabelecimento
            WHERE id = %s
        """, (*params, facility_id))
        row = cur.fetchone()
    if not row:
        return jsonify({"error": "Estabelecimento não encontrado"}), 404
    return jsonify(row)


@app.get("/api/estabelecimentos/<int:facility_id>/coverage")
def facility_coverage(facility_id):
    radius_km = max(0.5, min(as_float("radius_km", 5), 100))
    with db_cursor() as cur:
        cur.execute("""
            SELECT
                ST_AsGeoJSON(
                    ST_Buffer(geom::geography, %s)::geometry
                ) AS geometry
            FROM geosaude.estabelecimento
            WHERE id = %s
        """, (radius_km * 1000, facility_id))
        row = cur.fetchone()
    if not row:
        return jsonify({"error": "Estabelecimento não encontrado"}), 404
    return jsonify({
        "type": "Feature",
        "properties": {"id": facility_id, "radius_km": radius_km},
        "geometry": json.loads(row["geometry"]),
    })


if __name__ == "__main__":
    app.run(host="0.0.0.0", port=8000, debug=False)
