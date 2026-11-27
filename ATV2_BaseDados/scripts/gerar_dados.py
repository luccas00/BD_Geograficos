#!/usr/bin/env python3
"""Regenera sql/dados.sql e os GeoJSONs da base sintética.
Sem dependências externas. Semente fixa para reprodutibilidade.
"""
from pathlib import Path
import random, json, math

SEED=8032026
SRID=31983
BASE_X=688770.0
BASE_Y=7805289.0
CELL=1000.0
COLS=5
ROWS=6
random.seed(SEED)
ROOT=Path(__file__).resolve().parents[1]

zonas=['norte','sul','leste','oeste','central']
tipos_unidade=['ubs','upa','hospital','clinica_publica']
cat_vias=['local','coletora','arterial']
sentidos=['duplo','unico']
bairros=[]; unidades=[]; vias=[]

for r in range(ROWS):
    for c in range(COLS):
        bid=r*COLS+c+1; x0=BASE_X+c*CELL; y0=BASE_Y+r*CELL; x1=x0+CELL; y1=y0+CELL
        pop=random.randint(3500,15000); renda=round(random.uniform(1600,6200),2); area=1.0
        bairros.append(dict(id_bairro=bid,nome=f'Bairro Sintetico {bid:02d}',zona=zonas[(r+c)%5],populacao=pop,renda_media=renda,area_km2=area,densidade_hab_km2=round(pop/area,2),bbox=(x0,y0,x1,y1),wkt=f'POLYGON(({x0:.3f} {y0:.3f},{x1:.3f} {y0:.3f},{x1:.3f} {y1:.3f},{x0:.3f} {y1:.3f},{x0:.3f} {y0:.3f}))'))
        for j in range(10):
            uid=(bid-1)*10+j+1; x=random.uniform(x0+80,x1-80); y=random.uniform(y0+80,y1-80)
            tipo=tipos_unidade[(uid+bid)%4]; cap={'ubs':120,'upa':320,'hospital':550,'clinica_publica':90}[tipo]+random.randint(-20,60)
            year=random.randint(2000,2026); month=random.randint(1,12); day=random.randint(1,28)
            unidades.append(dict(id_unidade=uid,bairro_id=bid,nome=f'Unidade de Saude {uid:03d}',tipo=tipo,capacidade_diaria=max(20,cap),atendimento_24h=tipo in ('upa','hospital'),data_implantacao=f'{year:04d}-{month:02d}-{day:02d}',xy=(x,y),wkt=f'POINT({x:.3f} {y:.3f})'))
        for j in range(10):
            vid=(bid-1)*10+j+1; categoria=cat_vias[(j+bid)%3]; pav=not (categoria=='local' and vid%5==0); vel={'local':30,'coletora':50,'arterial':60}[categoria]; sentido=sentidos[vid%2]
            if j<5:
                y=random.uniform(y0+70,y1-70); coords=[(x0+60,y),(x1-60,y)]
            else:
                x=random.uniform(x0+70,x1-70); coords=[(x,y0+60),(x,y1-60)]
            comp=math.dist(coords[0],coords[1]); wkt='LINESTRING('+','.join(f'{a:.3f} {b:.3f}' for a,b in coords)+')'
            vias.append(dict(id_via=vid,bairro_id=bid,nome=f'Via de Acesso {vid:03d}',categoria=categoria,pavimentada=pav,velocidade_max_kmh=vel,sentido=sentido,comprimento_m=round(comp,3),coords=coords,wkt=wkt))

def q(s): return "'"+str(s).replace("'","''")+"'"
def qb(x): return 'TRUE' if x else 'FALSE'
L=['-- Dados sinteticos gerados por scripts/gerar_dados.py',f'-- Semente: {SEED}',"SET client_encoding = 'UTF8';",'BEGIN;']
for b in bairros:
    L.append(f"INSERT INTO bairro (id_bairro,nome,zona,populacao,renda_media,area_km2,densidade_hab_km2,geom) VALUES ({b['id_bairro']},{q(b['nome'])},{q(b['zona'])},{b['populacao']},{b['renda_media']:.2f},{b['area_km2']:.3f},{b['densidade_hab_km2']:.2f},ST_GeomFromText({q(b['wkt'])},{SRID}));")
for u in unidades:
    L.append(f"INSERT INTO unidade_saude (id_unidade,bairro_id,nome,tipo,capacidade_diaria,atendimento_24h,data_implantacao,geom) VALUES ({u['id_unidade']},{u['bairro_id']},{q(u['nome'])},{q(u['tipo'])},{u['capacidade_diaria']},{qb(u['atendimento_24h'])},{q(u['data_implantacao'])}::date,ST_GeomFromText({q(u['wkt'])},{SRID}));")
for v in vias:
    L.append(f"INSERT INTO via_acesso (id_via,bairro_id,nome,categoria,pavimentada,velocidade_max_kmh,sentido,comprimento_m,geom) VALUES ({v['id_via']},{v['bairro_id']},{q(v['nome'])},{q(v['categoria'])},{qb(v['pavimentada'])},{v['velocidade_max_kmh']},{q(v['sentido'])},{v['comprimento_m']:.3f},ST_GeomFromText({q(v['wkt'])},{SRID}));")
L += ['COMMIT;','','ANALYZE bairro;','ANALYZE unidade_saude;','ANALYZE via_acesso;']
(ROOT/'sql/dados.sql').write_text('\n'.join(L)+'\n',encoding='utf-8')

def fc(fs): return {'type':'FeatureCollection','name':'synthetic','crs':{'type':'name','properties':{'name':'urn:ogc:def:crs:EPSG::31983'}},'features':fs}
fb=[]
for b in bairros:
    x0,y0,x1,y1=b['bbox']; props={k:v for k,v in b.items() if k not in ('wkt','bbox')}
    fb.append({'type':'Feature','properties':props,'geometry':{'type':'Polygon','coordinates':[[[x0,y0],[x1,y0],[x1,y1],[x0,y1],[x0,y0]]]}})
fu=[{'type':'Feature','properties':{k:v for k,v in u.items() if k not in ('wkt','xy')},'geometry':{'type':'Point','coordinates':[round(u['xy'][0],3),round(u['xy'][1],3)]}} for u in unidades]
fv=[{'type':'Feature','properties':{k:v for k,v in v.items() if k not in ('wkt','coords')},'geometry':{'type':'LineString','coordinates':[[round(a,3),round(b,3)] for a,b in v['coords']]}} for v in vias]
for name,obj in [('bairro.geojson',fc(fb)),('unidade_saude.geojson',fc(fu)),('via_acesso.geojson',fc(fv))]:
    (ROOT/'dados/tratados'/name).write_text(json.dumps(obj,ensure_ascii=False,indent=2),encoding='utf-8')
print(f'Gerados {len(bairros)} bairros, {len(unidades)} unidades e {len(vias)} vias. Total: {len(bairros)+len(unidades)+len(vias)} feições.')
