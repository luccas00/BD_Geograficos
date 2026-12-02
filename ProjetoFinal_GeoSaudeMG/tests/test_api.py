"""Teste integrado após ./start.sh: python3 tests/test_api.py http://localhost:8080"""
import csv
from collections import Counter, defaultdict
import json
import sys
from pathlib import Path
from urllib.parse import urlencode
from urllib.request import urlopen
from urllib.error import HTTPError

BASE = (sys.argv[1] if len(sys.argv) > 1 else 'http://localhost:8080').rstrip('/')
EXPECTED = json.loads((Path(__file__).resolve().parents[1] / 'data/validacao.json').read_text())['contagens']


def get(path, **params):
    url = BASE + path + ('?' + urlencode(params) if params else '')
    with urlopen(url, timeout=60) as response:
        return json.load(response)


def check_error(path, status, **params):
    try:
        get(path, **params)
    except HTTPError as error:
        assert error.code == status, error.code
    else:
        raise AssertionError(f'{path}: esperado HTTP {status}')

assert get('/api/health')['database']
summary = get('/api/summary')
assert summary['municipios'] == EXPECTED['municipios']
assert summary['estabelecimentos'] == EXPECTED['incluidos']
assert sum(x['quantidade'] for x in summary['categorias']) == EXPECTED['incluidos']
municipalities = get('/api/municipios')
assert len(municipalities['features']) == EXPECTED['municipios']
assert all(f['properties']['nome'] and f['geometry']['type'] in ('Polygon', 'MultiPolygon') for f in municipalities['features'])
population = {f['properties']['cd_mun']: f['properties']['populacao'] for f in municipalities['features']}
assert len(population) == 853 and all(n > 0 for n in population.values())
assert sum(population.values()) == 21460311
assert all(f['properties']['ano_populacao'] == 2026 and f['properties']['densidade_demografica'] > 0 for f in municipalities['features'])
print('OK: saúde, contagens, população e mapa municipal')
items = get('/api/nearest', lat=-19.92, lng=-43.94, radius_km=5, limit=12)['items']
assert items
values = [float(x['distancia_km']) for x in items]
assert values == sorted(values) and max(values) <= 5
item = items[0]
path = f"/api/estabelecimentos/{item['id']}"
assert get(path)['distancia_km'] is None
assert float(get(path, lat=-19.92, lng=-43.94)['distancia_km']) == values[0]
assert float(get(path, lat=item['latitude'], lng=item['longitude'])['distancia_km']) == 0
assert get(path + '/coverage', radius_km=2)['geometry']['type'] in ('Polygon', 'MultiPolygon')
assert any(x['cnes'] == item['cnes'] for x in get('/api/search', q=item['cnes']))
assert get('/api/estabelecimentos', municipio=item['municipio_cd'], categoria=item['categoria'], lat=item['latitude'], lng=item['longitude'], radius_km=2)['total'] >= 1
profile = get(f"/api/municipios/{item['municipio_cd']}/stats")
assert profile['estabelecimentos'] == sum(x['quantidade'] for x in profile['categorias'])
assert profile['populacao'] == population[item['municipio_cd']]
assert abs(profile['estabelecimentos_por_10_mil'] - profile['estabelecimentos'] * 10000 / profile['populacao']) < 0.00001
check_error('/api/nearest', 400, lat=100, lng=0)
check_error(path, 400, lat='nan', lng=0)
print('OK: proximidade, distância em linha reta, cobertura, busca, filtros e perfil municipal')

# Novos campos, contagens por grupo e seleção de coordenadas sobrepostas.
with (Path(__file__).resolve().parents[1] / 'data/estabelecimentos_mg.csv').open(encoding='utf-8', newline='') as f:
    records = list(csv.DictReader(f))
groups = Counter(r['grupo_natureza_juridica'] for r in records)
for group, expected in groups.items():
    result = get('/api/estabelecimentos', grupo_natureza_juridica=group, limit=5)
    assert result['total'] == expected
    assert all(r['grupo_natureza_juridica'] == group for r in result['items'])
    row = result['items'][0]
    detail = get(f"/api/estabelecimentos/{row['id']}")
    assert detail['natureza_juridica'] and len(detail['cep']) == 8
    nearby = get('/api/nearest', lat=row['latitude'], lng=row['longitude'], radius_km=2, grupo_natureza_juridica=group)['items']
    assert nearby and all(r['grupo_natureza_juridica'] == group for r in nearby)
positions = defaultdict(list)
for r in records:
    positions[(r['latitude'], r['longitude'])].append(r)
(lat, lng), shared = max(positions.items(), key=lambda pair: len(pair[1]))
assert len(shared) > 1
origin = next(r for r in get('/api/search', q=shared[0]['cnes']) if r['cnes'] == shared[0]['cnes'])
path = f"/api/estabelecimentos/{origin['id']}/local"
assert {r['cnes'] for r in get(path)} == {r['cnes'] for r in shared}
for group in {r['grupo_natureza_juridica'] for r in shared}:
    assert {r['cnes'] for r in get(path, grupo_natureza_juridica=group)} == {r['cnes'] for r in shared if r['grupo_natureza_juridica'] == group}
# Contagem do marcador não pode ser cortada pelo limite da resposta.
lat, lng = float(lat), float(lng)
result = get('/api/estabelecimentos', bbox=f'{lng-0.0000001},{lat-0.0000001},{lng+0.0000001},{lat+0.0000001}', limit=1)
assert result['items']
for r in result['items']:
    same = get(f"/api/estabelecimentos/{r['id']}/local")
    assert r['quantidade_local'] == len(same)
print('OK: endereço, CEP, natureza jurídica, filtros e localizações compartilhadas')

# V10: vínculo SUS, busca, proximidade, detalhes, filtro combinado e agrupamento.
sus_counts = Counter(r['vinc_sus'] for r in records)
for value, flag in [('1', True), ('0', False), ('unknown', None)]:
    key = '' if flag is None else value
    result = get('/api/estabelecimentos', vinc_sus=value, limit=5)
    assert result['total'] == sus_counts[key]
    assert all(r['vinc_sus'] is flag for r in result['items'])
    if not result['items']: continue
    row = result['items'][0]
    assert get(f"/api/estabelecimentos/{row['id']}")['vinc_sus'] is flag
    assert any(r['cnes'] == row['cnes'] for r in get('/api/search', q=row['cnes'], vinc_sus=value))
    assert not any(r['cnes'] == row['cnes'] for r in get('/api/search', q=row['cnes'], vinc_sus='0' if flag else '1'))
    near = get('/api/nearest', lat=row['latitude'], lng=row['longitude'], radius_km=2, vinc_sus=value)['items']
    assert near and all(r['vinc_sus'] is flag for r in near)
    for group in groups:
        expected = sum(r['vinc_sus']==key and r['grupo_natureza_juridica']==group for r in records)
        assert get('/api/estabelecimentos', vinc_sus=value, grupo_natureza_juridica=group, limit=1)['total'] == expected
    assert {r['cnes'] for r in get(path, vinc_sus=value)} == {r['cnes'] for r in shared if r['vinc_sus']==key}
check_error('/api/estabelecimentos', 400, vinc_sus='invalid')
print('OK: vínculo SUS, filtros combinados, busca e pontos sobrepostos')
