"""Teste integrado após ./start.sh: python3 tests/test_api.py http://localhost:8080"""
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
print('OK: saúde, contagens e mapa municipal')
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
check_error('/api/nearest', 400, lat=100, lng=0)
check_error(path, 400, lat='nan', lng=0)
print('OK: proximidade, distância em linha reta, cobertura, busca, filtros e perfil municipal')
