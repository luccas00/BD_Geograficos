"""Enriquece o recorte CNES existente por CNES, sem alterar os registros ou coordenadas."""
import argparse
import collections
import csv
import json
import re
from pathlib import Path

DATA = Path(__file__).resolve().parents[1] / 'data'
FIELDS = ('complemento', 'cep', 'natureza_juridica', 'grupo_natureza_juridica')
GROUPS = {'PUBLICO': 'Público', 'PRIVADO': 'Privado', 'SEM FINS LUCRATIVOS': 'Sem fins lucrativos'}


def enrich(source):
    path = DATA / 'estabelecimentos_mg.csv'
    with path.open(encoding='utf-8', newline='') as f:
        reader = csv.DictReader(f)
        fields = list(reader.fieldnames)
        records = list(reader)
    ids = {r['cnes'] for r in records}
    assert len(ids) == len(records)
    found = {}
    with source.open(encoding='utf-8-sig', newline='') as f:
        for r in csv.DictReader(f, delimiter=';'):
            if r['UF'] != 'MG' or r['STATUS'] != 'ATIVO' or r['CNES'] not in ids:
                continue
            if r['CNES'] in found:
                raise ValueError('CNES ambíguo na origem: ' + r['CNES'])
            cep = re.sub(r'\D', '', r['CEP'])
            found[r['CNES']] = dict(complemento=r['COMPLEMENTO'].strip(), cep=cep if len(cep)==8 and cep != '00000000' else '', natureza_juridica=r['NATUREZA_JURIDICA'].strip(), grupo_natureza_juridica=GROUPS.get(r['GRUPO_NAT_JUR'].strip(), 'Não informado'))
    if set(found) != ids:
        raise ValueError(f'CNES sem correspondência: {len(ids - set(found))}')
    for r in records:
        r.update(found[r['cnes']])
    fields += [k for k in FIELDS if k not in fields]
    tmp = path.with_suffix('.tmp')
    with tmp.open('w', encoding='utf-8', newline='') as f:
        writer = csv.DictWriter(f, fieldnames=fields)
        writer.writeheader()
        writer.writerows(records)
    tmp.replace(path)
    positions = collections.Counter((r['latitude'], r['longitude']) for r in records)
    stats = {'correspondencias_cnes': len(found), 'campos_preenchidos': {k: sum(bool(r[k]) for r in records) for k in FIELDS}, 'grupos_juridicos': dict(collections.Counter(r['grupo_natureza_juridica'] for r in records)), 'coordenadas_compartilhadas': sum(n>1 for n in positions.values()), 'registros_em_coordenadas_compartilhadas': sum(n for n in positions.values() if n>1), 'maior_grupo': max(positions.values())}
    report_path = DATA / 'validacao.json'
    report = json.loads(report_path.read_text(encoding='utf-8'))
    report['enriquecimento'] = stats
    report_path.write_text(json.dumps(report, ensure_ascii=False, indent=2)+'\n', encoding='utf-8')
    print(json.dumps(stats, ensure_ascii=False, indent=2))


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('source', type=Path)
    enrich(parser.parse_args().source)
