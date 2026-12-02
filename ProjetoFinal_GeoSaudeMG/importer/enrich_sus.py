"""Offline: extrai somente CNES, município, competência e vínculo SUS de STMG2601.dbc.
Decodificação PKWARE DCL (literais não codificados), conforme formato descrito
em https://github.com/madler/zlib/tree/develop/contrib/blast.
Não é um conversor DBC genérico. Não utilizado no container.
"""
import struct,csv,collections
from pathlib import Path

def table(runs):
    lengths=[n&15 for n in runs for _ in range((n>>4)+1)]
    out={}; code=0
    for size in range(1,14):
        for symbol,n in enumerate(lengths):
            if n==size:
                out[size,code]=symbol; code+=1
        code <<= 1
    return out

def decompress(data, expected):
    pos=0; buf=0; avail=0
    def bits(n):
        nonlocal pos,buf,avail
        while avail<n:
            buf|=data[pos]<<avail; pos+=1; avail+=8
        val=buf&((1<<n)-1); buf>>=n; avail-=n
        return val
    def decode(t):
        code=0
        for n in range(1,14):
            code=(code<<1)|(bits(1)^1)
            if (n,code) in t: return t[n,code]
        raise ValueError('bad code')
    assert bits(8)==0
    d=bits(8); assert 4<=d<=6
    lt=table([2,35,36,53,38,23]); dt=table([2,20,53,230,247,151,248]); base=[3,2,4,5,6,7,8,9,10,12,16,24,40,72,136,264]; extra=[0,0,0,0,0,0,0,0,1,2,3,4,5,6,7,8]
    out=bytearray()
    while True:
        if bits(1):
            s=decode(lt); n=base[s]+bits(extra[s]);
            if n==519: break
            k=2 if n==2 else d
            dist=(decode(dt)<<k)+bits(k)+1
            assert dist<=len(out)
            block=out[-dist:]; out.extend((block*((n+dist-1)//dist))[:n])
        else: out.append(bits(8))
        if len(out)>expected+1: raise ValueError('output too long')
    return out

def extract(path):
    data=Path(path).read_bytes(); n,hl,rl=struct.unpack_from('<IHH',data,4)
    fields={}; pos=1
    for i in range(32,hl-1,32):
        name=data[i:i+11].split(b'\0')[0].decode(); size=data[i+16]; fields[name]=(pos,pos+size); pos+=size
    assert pos==rl
    raw=decompress(data[hl+4:],n*rl)
    print('decoded',len(raw),'expected',n*rl,'trailer',raw[-1:]); assert len(raw) in (n*rl,n*rl+1)
    def get(r,k):
        a,b=fields[k]; return r[a:b].decode('ascii').strip()
    result=[]
    for i in range(n):
        r=raw[i*rl:(i+1)*rl]; assert r[0] in (32,42)
        if r[0]==32: result.append({k:get(r,k) for k in ('CNES','CODUFMUN','VINC_SUS','COMPETEN')})
    return result

def enrich(source):
    rows = extract(source)
    assert all(r['COMPETEN']=='202601' and r['CODUFMUN'].startswith('31') and r['VINC_SUS'] in ('0','1') for r in rows)
    by_id = {r['CNES']:r for r in rows}
    assert len(by_id)==len(rows)
    folder = Path(__file__).resolve().parents[1] / 'data'
    path = folder / 'estabelecimentos_mg.csv'
    with path.open(encoding='utf-8', newline='') as f:
        reader = csv.DictReader(f); fields = list(reader.fieldnames); records = list(reader)
    counts = collections.Counter()
    for r in records:
        st = by_id.get(r['cnes'])
        if st and st['CODUFMUN'] != r['municipio_cd'][:6]:
            raise ValueError('Município divergente: ' + r['cnes'])
        r['vinc_sus'] = st['VINC_SUS'] if st else ''
        counts[r['vinc_sus']] += 1
    if 'vinc_sus' not in fields: fields.append('vinc_sus')
    tmp = path.with_suffix('.tmp')
    with tmp.open('w', encoding='utf-8', newline='') as f:
        writer = csv.DictWriter(f, fieldnames=fields); writer.writeheader(); writer.writerows(records)
    tmp.replace(path)
    report_path = folder / 'validacao.json'
    import json
    report = json.loads(report_path.read_text(encoding='utf-8'))
    report['vinculo_sus'] = {'arquivo':'STMG2601.dbc','competencia':'202601','registros_origem':len(rows),'correspondencias_cnes':len(records)-counts[''],'sim':counts['1'],'nao':counts['0'],'nao_informado':counts[''],'divergencias_municipais':0}
    report_path.write_text(json.dumps(report,ensure_ascii=False,indent=2)+'\n',encoding='utf-8')
    print(report['vinculo_sus'])

if __name__ == '__main__':
    import argparse
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('source', type=Path)
    enrich(parser.parse_args().source)
