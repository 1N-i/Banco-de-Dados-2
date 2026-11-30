# APD5 — Otimização de Consultas e Análise de EXPLAIN

**Projeto:** [Banco-de-Dados-2](https://github.com/1N-i/Banco-de-Dados-2)  
**Issue:** [#10](https://github.com/1N-i/Banco-de-Dados-2/issues/10)  
**SGBD:** PostgreSQL  
**Objetivo:** analisar planos de execução, criar índices estratégicos e documentar o desempenho.

## Estrutura de arquivos

- `01_indices.sql` — nove índices idempotentes para filtros e JOINs.
- `02_explain_antes.sql` — sete consultas de referência instrumentadas.
- `03_explain_depois.sql` — orientação para repetir a mesma bateria depois dos índices.
- `04_consultas_otimizadas.sql` — reescrita experimental e consulta de histórico.
- `05_verificacao_indices.sql` — índices criados, estatísticas e contagens.
- `06_remover_indices.sql` — reversão opcional.
- `comparar_explain.py` — execução e comparação com dados reais.
- `RELATORIO_APD5.md` — análise, justificativa técnica e interpretação.

## Execução (recomendada)

1. Prepare a base conforme `scripts/01_schema.sql` e `scripts/02_seeds.sql` do repositório, **sem duplicar cargas**. Utilize o mesmo schema e a mesma base em toda a avaliação.
2. Antes dos índices, execute `02_explain_antes.sql` com `psql -d NOME_DO_BANCO -f 02_explain_antes.sql > planos_antes.txt` e preserve a saída.
3. Execute `psql -d NOME_DO_BANCO -v ON_ERROR_STOP=1 -f 01_indices.sql`.
4. Repita as sete consultas **idênticas**, de `02_explain_antes.sql`, após a criação dos índices, salvando em `planos_depois.txt`. `03_explain_depois.sql` é um lembrete e não duplica o conteúdo intencionalmente.
5. Confira `05_verificacao_indices.sql`. Compare tempos de execução, custos, buffers, leituras e operações.

### Medição automatizada (preferencial)

```bash
pip install 'psycopg[binary]'
export PG_DSN='postgresql://USUARIO:SENHA@localhost:5432/NOME_DO_BANCO'
python comparar_explain.py --fase antes
psql "$PG_DSN" -v ON_ERROR_STOP=1 -f 01_indices.sql
python comparar_explain.py --fase depois
python comparar_explain.py --comparar
```

No Windows PowerShell, configure `$env:PG_DSN = 'postgresql://...'` em vez de `export`.
O script salva `medidas_antes.csv`, `medidas_depois.csv`, os 14 arquivos de planos e `RESULTADOS_MEDIDOS.md`.

## Observações metodológicas

- O projeto contém aproximadamente 50 registros em cada tabela de seed. Com tão poucos dados, **Seq Scan** pode ser mais barato do que **Index Scan** e um índice pode não reduzir o tempo.
- `EXPLAIN ANALYZE` **executa** a consulta. Aqui são apenas SELECTs; não usar indiscriminadamente para INSERT/UPDATE/DELETE.
- Índices aumentam consumo de disco e o custo de INSERT/UPDATE/DELETE. Avaliar sua utilidade após testes reais; nem todos precisam permanecer.
- `ANALYZE` atualiza as estatísticas que auxiliam o planejador do PostgreSQL.
- Não se deve alegar ganho de desempenho nem cumprimento do RNF5 (< 2 s) sem medição real.
- O resultado com cache aquecido pode diferir do primeiro teste. Execute múltiplas amostras em ambiente semelhante para comparação confiável.
- O filtro `ILIKE '%Estudo%'` da consulta 5 **não é atendido eficientemente por índices B-tree comuns**. Uma otimização futura pode utilizar extensão `pg_trgm` e índices GIN, após medir custo/benefício.

## Como anexar ao repositório

Copie os arquivos desta pasta para `apd5/`, faça commit e vincule à issue #10. O ZIP entregue não modifica automaticamente o repositório.
