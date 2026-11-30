#!/usr/bin/env python3
"""Executa as 7 consultas EXPLAIN no PostgreSQL e gera CSV/relatorio.
Uso: pip install 'psycopg[binary]'
     python comparar_explain.py --dsn 'postgresql://usuario:senha@localhost:5432/banco' --fase antes
     psql -d banco -f 01_indices.sql
     python comparar_explain.py --dsn 'postgresql://usuario:senha@localhost:5432/banco' --fase depois
     python comparar_explain.py --comparar
Seguranca: nao imprima a DSN; prefira a variavel PG_DSN.
"""
import argparse
import csv
import json
import os
import re
from pathlib import Path

ROOT=Path(__file__).resolve().parent
SQL=(ROOT/'02_explain_antes.sql').read_text(encoding='utf-8')
# Cada bloco comeca com EXPLAIN; os comentários não alteram as consultas.
QUERIES=re.findall(r'EXPLAIN \(ANALYZE, BUFFERS, VERBOSE, FORMAT TEXT\)\s*(.*?);', SQL, re.S|re.I)
if len(QUERIES)!=7:
    raise RuntimeError(f'Esperadas 7 consultas EXPLAIN, encontradas: {len(QUERIES)}')

def medir(dsn, fase):
    try:
        import psycopg
    except ImportError as exc:
        raise SystemExit("Instale: pip install 'psycopg[binary]'") from exc
    data=[]
    with psycopg.connect(dsn) as con:
        with con.cursor() as cur:
            for n, consulta in enumerate(QUERIES,1):
                cur.execute('EXPLAIN (ANALYZE, BUFFERS, VERBOSE, FORMAT TEXT) '+consulta)
                plano='\n'.join(row[0] for row in cur.fetchall())
                (ROOT/f'plano_{fase}_q{n}.txt').write_text(plano+'\n',encoding='utf-8')
                match=re.search(r'Execution Time: ([\d.]+) ms',plano)
                if not match: raise RuntimeError(f'Tempo de execucao nao encontrado na consulta {n}')
                data.append({'consulta':f'Q{n}', 'tempo_ms':float(match.group(1))})
    with (ROOT/f'medidas_{fase}.csv').open('w',newline='',encoding='utf-8') as f:
        w=csv.DictWriter(f,fieldnames=['consulta','tempo_ms']);w.writeheader();w.writerows(data)
    print(json.dumps(data,ensure_ascii=False,indent=2))

def comparar():
    dados={}
    for fase in ('antes','depois'):
        arquivo=ROOT/f'medidas_{fase}.csv'
        if not arquivo.exists():raise SystemExit(f'Arquivo ausente: {arquivo.name}')
        with arquivo.open(encoding='utf-8',newline='') as f:
            dados[fase]={r['consulta']:float(r['tempo_ms']) for r in csv.DictReader(f)}
    linhas=['# Resultados medidos - APD5','',
            '| Consulta | Antes (ms) | Depois (ms) | Variacao (%) |',
            '|---|---:|---:|---:|']
    for n in range(1,8):
        k=f'Q{n}';a=dados['antes'][k];b=dados['depois'][k]
        pct=(a-b)/a*100 if a else None
        linhas.append(f'| {k} | {a:.3f} | {b:.3f} | {pct:+.2f}%'+' |' if pct is not None else f'| {k} | {a:.3f} | {b:.3f} | N/A |')
    linhas+=['','Variacao positiva indica reducao do tempo; negativa indica regressao.',
             'Consulte os planos txt para verificar Seq Scan, Index Scan, Hash Join e buffers.',
             'Medicao isolada pode oscilar devido a cache, cargas simultaneas e plano escolhido.']
    arquivo=ROOT/'RESULTADOS_MEDIDOS.md'
    arquivo.write_text('\n'.join(linhas)+'\n',encoding='utf-8')
    print(f'Relatorio gerado: {arquivo}')

if __name__=='__main__':
    parser=argparse.ArgumentParser()
    parser.add_argument('--dsn',default=os.getenv('PG_DSN'))
    parser.add_argument('--fase',choices=('antes','depois'))
    parser.add_argument('--comparar',action='store_true')
    a=parser.parse_args()
    if a.comparar:comparar()
    elif a.fase and a.dsn:medir(a.dsn,a.fase)
    else:parser.error('Informe --comparar ou --fase e --dsn (ou PG_DSN).')
