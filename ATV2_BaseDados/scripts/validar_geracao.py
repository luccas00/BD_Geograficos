#!/usr/bin/env python3
from pathlib import Path
import json
R=Path(__file__).resolve().parents[1]
files={'bairro':30,'unidade_saude':300,'via_acesso':300}
total=0
for n,expected in files.items():
    obj=json.loads((R/'dados/tratados'/f'{n}.geojson').read_text(encoding='utf-8'))
    got=len(obj['features']); total+=got
    assert got==expected, f'{n}: esperado {expected}, obtido {got}'
    assert all(f.get('geometry') for f in obj['features'])
    print(f'OK {n}: {got} feições')
assert total>=500
print(f'OK total: {total} feições (mínimo exigido: 500)')
print('Validação estrutural local concluída. A validação espacial definitiva está em sql/verificacao.sql para PostGIS.')
