"""Preparação offline: python importer/prepare_data.py CAMINHO_CNES.csv.
Requer shapely somente para esta etapa. A aplicação usa os arquivos gerados.
"""
import argparse
import collections
import csv
import json
import math
import re
import unicodedata
from pathlib import Path

from shapely.geometry import Point, shape
from shapely.strtree import STRtree

from enrich_data import enrich

DATA = Path(__file__).resolve().parents[1] / 'data'
# Tipos sem ponto fixo de atendimento presencial (recorte do portal).
NON_FIXED_TYPES = {'40', '42', '60', '68', '75', '76', '77', '81', '82', '84'}
FIELDS = ['cnes', 'nome_fantasia', 'razao_social', 'tipo', 'categoria', 'logradouro', 'numero', 'bairro', 'telefone', 'municipio_cd', 'municipio_nome', 'latitude', 'longitude']


def category(tipo):
    text = unicodedata.normalize('NFKD', tipo).encode('ascii', 'ignore').decode().upper()
    if any(x in text for x in ('CENTRO DE SAUDE', 'UNIDADE BASICA', 'POSTO DE SAUDE', 'SAUDE DA FAMILIA')):
        return 'Atenção básica'
    if any(x in text for x in ('PRONTO ATENDIMENTO', 'PRONTO SOCORRO', 'URGENCIA', 'EMERGENCIA')):
        return 'Urgência e emergência'
    if 'HOSPITAL' in text:
        return 'Hospital'
    if tipo.startswith('22 -'):
        return 'Consultório isolado'
    if any(x in text for x in ('CLINICA', 'POLICLINICA', 'CONSULTORIO')):
        return 'Clínica / Policlínica'
    if any(x in text for x in ('LABORATORIO', 'DIAGNOSE', 'DIAGNOSTICO', 'SADT', 'IMAGEM')):
        return 'Diagnóstico'
    if any(x in text for x in ('PSICOSSOCIAL', 'SAUDE MENTAL')):
        return 'Saúde mental'
    if 'FARMAC' in text:
        return 'Assistência farmacêutica'
    return 'Outros'


def normalize(value):
    text = unicodedata.normalize('NFKD', value.upper()).encode('ascii', 'ignore').decode()
    return ' '.join(re.sub(r'[^A-Z0-9 ]', ' ', text).split())


def clean_name(value):
    # O arquivo público inclui números de 11 dígitos em alguns nomes.
    return re.sub(r'(?<!\d)(?:\d{11}|\d{3}\.\d{3}\.\d{3}-\d{2})(?!\d)', '', value).strip(' -.,')


def main(source):
    geo = json.loads((DATA / 'municipios_mg.geojson').read_text(encoding='utf-8'))
    features = geo['features']
    codes = [str(f['properties']['codarea']) for f in features]
    assert len(codes) == len(set(codes)) == 853
    code_map = {c[:6]: c for c in codes}
    geoms = [shape(f['geometry']) for f in features]
    assert all(g.is_valid and not g.is_empty for g in geoms)
    tree = STRtree(geoms)
    names, records = {}, {}
    code_index = {c: i for i, c in enumerate(codes)}
    natural_person = {}
    excluded_types = collections.Counter()
    counts = collections.Counter()
    with source.open(encoding='utf-8-sig', newline='') as file:
        for row in csv.DictReader(file, delimiter=';'):
            if row['UF'] != 'MG':
                continue
            counts['mg_total'] += 1
            code = code_map.get(row['IBGE'][:6])
            if code:
                names[code] = row['MUNICIPIO'].strip()
            if row['STATUS'] != 'ATIVO':
                counts['inativos'] += 1
                continue
            counts['ativos'] += 1
            if not code or not re.fullmatch(r'\d{7}', row['CNES']):
                counts['codigo_invalido'] += 1
                continue
            try:
                lat, lon = float(row['LATITUDE']), float(row['LONGITUDE'])
                if not (math.isfinite(lat) and math.isfinite(lon) and -90 <= lat <= 90 and -180 <= lon <= 180):
                    raise ValueError()
            except (ValueError, TypeError):
                counts['coordenadas_invalidas'] += 1
                continue
            matches = tree.query(Point(lon, lat), predicate='intersects')
            if len(matches) == 0:
                counts['fora_malha_mg'] += 1
                continue
            cnes = row['CNES']
            if cnes in records:
                counts['duplicados'] += 1
                continue
            if code not in {codes[int(i)] for i in matches}:
                counts['municipio_divergente'] += 1
                # Tolerância angular conservadora para a malha disponível.
                if geoms[code_index[code]].distance(Point(lon, lat)) > 0.01:
                    counts['excluidos_divergencia_geografica'] += 1
                    continue
                counts['divergencia_geografica_tolerada'] += 1
            if row['TIPO_UNIDADE'].split(' -', 1)[0] in NON_FIXED_TYPES:
                counts['excluidos_sem_atendimento_fixo'] += 1
                excluded_types[row['TIPO_UNIDADE']] += 1
                continue
            natural_person[cnes] = row['NATUREZA_JURIDICA'].startswith('4000 -')
            fantasia, empresarial = clean_name(row['NOME_FANTASIA']), clean_name(row['NOME_EMPRESARIAL'])
            if fantasia != row['NOME_FANTASIA'].strip() or empresarial != row['NOME_EMPRESARIAL'].strip():
                counts['nomes_normalizados'] += 1
            records[cnes] = dict(cnes=cnes, nome_fantasia=fantasia or empresarial or f'CNES {cnes}', razao_social=empresarial, tipo=row['TIPO_UNIDADE'].strip(), categoria=category(row['TIPO_UNIDADE']), logradouro=row['LOGRADOURO'].strip(), numero=row['NUMERO'].strip(), bairro='', telefone=row['TELEFONE'].strip(), municipio_cd=code, municipio_nome=row['MUNICIPIO'].strip(), latitude=lat, longitude=lon)
    # CNES distintos só são consolidados com identidade, endereço, tipo e posição iguais.
    seen = set()
    for cnes in sorted(records):
        r = records[cnes]
        key = tuple(normalize(r[k]) for k in ('nome_fantasia', 'razao_social', 'municipio_cd', 'logradouro', 'numero', 'tipo'))
        full_key = key + (r['latitude'], r['longitude'])
        if all(key) and key[4] not in {'SN', 'S N', '0', 'SEM NUMERO'}:
            if full_key in seen:
                counts['duplicados_identidade_endereco_coordenada'] += 1
                del records[cnes]
                continue
            seen.add(full_key)
    counts['pessoas_fisicas_mantidas'] = sum(natural_person[k] for k in records)
    counts['consultorios_isolados_mantidos'] = sum(r['categoria'] == 'Consultório isolado' for r in records.values())
    counts['coordenadas_compartilhadas_excedentes'] = len(records) - len({(r['latitude'], r['longitude']) for r in records.values()})
    assert set(names) == set(codes)
    for f, code in zip(features, codes):
        f['properties']['nome'] = names[code]
    (DATA / 'municipios_mg.geojson').write_text(json.dumps(geo, ensure_ascii=False, separators=(',', ':')), encoding='utf-8')
    with (DATA / 'estabelecimentos_mg.csv').open('w', encoding='utf-8', newline='') as file:
        writer = csv.DictWriter(file, fieldnames=FIELDS)
        writer.writeheader()
        writer.writerows(records[k] for k in sorted(records))
    counts['incluidos'] = len(records)
    counts['municipios'] = len(codes)
    counts['municipios_com_estabelecimentos'] = len({r['municipio_cd'] for r in records.values()})
    report = dict(competencia='202601', arquivo_original=source.name, contagens=dict(counts), categorias=dict(collections.Counter(r['categoria'] for r in records.values())), tipos_excluidos=dict(excluded_types))
    report_path = DATA / 'validacao.json'
    if report_path.exists():
        previous = json.loads(report_path.read_text(encoding='utf-8'))
        if 'populacao' in previous:
            report['populacao'] = previous['populacao']
    report_path.write_text(json.dumps(report, ensure_ascii=False, indent=2)+'\n', encoding='utf-8')
    enrich(source)
    print(json.dumps(report, ensure_ascii=False, indent=2))


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('source', type=Path)
    main(parser.parse_args().source)
