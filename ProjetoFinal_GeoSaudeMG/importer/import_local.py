"""Carrega exclusivamente os dados locais preparados para o GeoSaúde MG."""
import csv
import json
import os
from pathlib import Path

import psycopg2
from psycopg2.extras import execute_values

DATA_DIR = Path('/data')
GEOJSON_PATH = DATA_DIR / 'municipios_mg.geojson'
CNES_MG_PATH = DATA_DIR / 'estabelecimentos_mg.csv'
POPULACAO_PATH = DATA_DIR / 'populacao_mg_2026.csv'


def main():
    features = json.loads(GEOJSON_PATH.read_text(encoding='utf-8'))['features']
    municipios = [(f['properties']['codarea'], f['properties']['nome'], json.dumps(f['geometry'])) for f in features]
    with CNES_MG_PATH.open(encoding='utf-8', newline='') as file:
        records = list(csv.DictReader(file))
    codes = {m[0] for m in municipios}
    if len(municipios) != 853 or len(codes) != 853 or not records:
        raise RuntimeError('Base local de municípios ou estabelecimentos incompleta.')
    if len({r['cnes'] for r in records}) != len(records) or any(r['municipio_cd'] not in codes for r in records):
        raise RuntimeError('CNES duplicado ou código municipal inválido.')
    with POPULACAO_PATH.open(encoding='utf-8', newline='') as file:
        population_records = list(csv.DictReader(file))
    population = {r['cd_mun']: (int(r['populacao']), int(r['ano_populacao'])) for r in population_records}
    if len(population_records) != 853 or set(population) != codes or any(n <= 0 or y != 2026 for n, y in population.values()):
        raise RuntimeError('Base populacional incompleta ou inválida.')
    municipios = [(code, name, *population[code], geom) for code, name, geom in municipios]
    fields = ('cnes', 'nome_fantasia', 'razao_social', 'tipo', 'categoria', 'logradouro', 'numero', 'bairro', 'telefone', 'municipio_cd', 'municipio_nome', 'complemento', 'cep', 'natureza_juridica', 'grupo_natureza_juridica')
    if any(r.get('vinc_sus') not in ('0', '1', '') for r in records):
        raise RuntimeError('Vínculo SUS inválido ou ausente no CSV local.')
    rows = [tuple(r[k] or None for k in fields) + ({'1': True, '0': False, '': None}[r['vinc_sus']], float(r['latitude']), float(r['longitude']), float(r['longitude']), float(r['latitude'])) for r in records]
    conn = psycopg2.connect(host=os.getenv('PGHOST', 'db'), port=os.getenv('PGPORT', '5432'), user=os.getenv('PGUSER', 'postgres'), password=os.getenv('PGPASSWORD', 'postgres'), dbname=os.getenv('PGDATABASE', 'geosaude'))
    try:
        # Transação única: uma falha não deixa uma carga parcial no banco.
        with conn:
            with conn.cursor() as cur:
                cur.execute('TRUNCATE geosaude.estabelecimento, geosaude.municipio RESTART IDENTITY')
                execute_values(cur, '''INSERT INTO geosaude.municipio (cd_mun, nome, populacao, ano_populacao, geom) VALUES %s''', municipios, template='(%s,%s,%s,%s,ST_Multi(ST_Transform(ST_SetSRID(ST_GeomFromGeoJSON(%s),4326),4674)))', page_size=100)
                cur.execute('UPDATE geosaude.municipio SET area_km2 = ST_Area(geom::geography) / 1000000.0')
                execute_values(cur, '''INSERT INTO geosaude.estabelecimento (cnes,nome_fantasia,razao_social,tipo,categoria,logradouro,numero,bairro,telefone,municipio_cd,municipio_nome,complemento,cep,natureza_juridica,grupo_natureza_juridica,vinc_sus,latitude,longitude,geom) VALUES %s''', rows, template='(%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,ST_SetSRID(ST_MakePoint(%s,%s),4326))', page_size=1000)
                cur.execute('''INSERT INTO geosaude.carga_dados (fonte, referencia, url, registros) VALUES (%s,%s,%s,%s), (%s,%s,%s,%s) ON CONFLICT (fonte) DO UPDATE SET referencia=EXCLUDED.referencia,url=EXCLUDED.url,registros=EXCLUDED.registros,carregado_em=NOW()''', ('IBGE', 'Malha municipal local (853 municípios)', 'https://www.ibge.gov.br/geociencias/organizacao-do-territorio/malhas-territoriais.html', len(municipios), 'CNES', 'Janeiro/2026 - recorte local revisado para atendimento presencial', 'https://dadosabertos.saude.gov.br/dataset/cnes_estabelecimentos_cadastrados', len(records)))
                cur.execute("""INSERT INTO geosaude.carga_dados (fonte, referencia, url, registros) VALUES (%s,%s,%s,%s) ON CONFLICT (fonte) DO UPDATE SET referencia=EXCLUDED.referencia,url=EXCLUDED.url,registros=EXCLUDED.registros,carregado_em=NOW()""", ('IBGE População', 'Estimativa em 01/07/2026', 'https://ftp.ibge.gov.br/Estimativas_de_Populacao/Estimativas_2026/POP2026_20261029.xlsx', len(population)))
                cur.execute("""INSERT INTO geosaude.carga_dados (fonte, referencia, url, registros) VALUES (%s,%s,%s,%s) ON CONFLICT (fonte) DO UPDATE SET referencia=EXCLUDED.referencia,url=EXCLUDED.url,registros=EXCLUDED.registros,carregado_em=NOW()""", ('DATASUS ST', 'STMG2601.dbc - janeiro/2026 - vínculo SUS', 'https://datasus.saude.gov.br/transferencia-de-arquivos/', sum(bool(r['vinc_sus']) for r in records)))
                cur.execute('SELECT COUNT(populacao), SUM(populacao) FROM geosaude.municipio')
                if cur.fetchone() != (len(population), sum(n for n, y in population.values())):
                    raise RuntimeError('Contagem populacional divergente.')
                cur.execute('SELECT (SELECT count(*) FROM geosaude.municipio), (SELECT count(*) FROM geosaude.estabelecimento)')
                if cur.fetchone() != (len(municipios), len(records)):
                    raise RuntimeError('Contagem de carga divergente.')
                cur.execute('ANALYZE geosaude.municipio')
                cur.execute('ANALYZE geosaude.estabelecimento')
        print(f'Carga concluída: {len(municipios)} municípios e {len(records)} estabelecimentos.')
    finally:
        conn.close()


if __name__ == '__main__':
    main()
