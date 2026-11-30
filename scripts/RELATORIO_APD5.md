# Relatório Técnico — APD5

## 1. Contexto

A issue [APD5 #10](https://github.com/1N-i/Banco-de-Dados-2/issues/10) solicita análise de planos EXPLAIN, índices e documentação de ganho. O repositório usa PostgreSQL com as tabelas `Usuario`, `HabitoDesejado`, `AppMonitorado`, `RegistroUso` e `ProgressoHabito`. O README define RNF5: otimizar histórico e relatórios com meta de resposta inferior a 2 segundos.

## 2. Consultas analisadas

| ID | Consulta original | Operação crítica | Índices sugeridos |
|---|---|---|---|
| Q1 | Simples 1 | `data_cadastro BETWEEN` + ordenação | `idx_apd5_usuario_data_cadastro` |
| Q2 | Simples 3 | filtro `categoria` + ordenação `nome_app` | `idx_apd5_app_categoria_nome` |
| Q3 | Simples 4 | `tempo_uso_minutos > 120` | `idx_apd5_registro_tempo_alto` (parcial) |
| Q4 | JOIN 1 | ligação app/usuario/registro e agregação | `idx_apd5_registro_app`, `idx_apd5_registro_usuario_data` (uso indireto conforme seletividade) |
| Q5 | JOIN 2 | ligação de aplicativo a registros | `idx_apd5_registro_app` |
| Q6 | JOIN 3 | ligação usuario/habito/progresso | `idx_apd5_habito_usuario`, `idx_apd5_progresso_habito_data` |
| Q7 | EXISTS | progresso por habito concluido | `idx_apd5_progresso_habito_concluido` |

Índice adicional `idx_apd5_habito_meta_diaria` atende à Consulta Simples 2; `idx_apd5_registro_usuario_data` atende consultas de histórico por usuário e intervalo, relevantes para RNF5.

## 3. Estratégia experimental

1. Executar as sete SELECTs com `EXPLAIN (ANALYZE, BUFFERS, VERBOSE, FORMAT TEXT)` **antes** da indexação.
2. Criar os índices do `01_indices.sql` e atualizar estatísticas com `ANALYZE`.
3. Executar **as mesmas** sete SELECTs **depois**, na mesma base, volume de registros e configuração.
4. Comparar `Execution Time`, nós de plano (Seq Scan/Index Scan/Bitmap Scan, Hash Join/Nested Loop), e buffers `shared hit/read`.
5. Repetir as execuções quando possível (ex.: 5 a 10 medições) e comparar medianas; uma execução isolada é apenas indicativa.

**Importante:** nesta entrega não foi executado um servidor PostgreSQL com a base do usuário. Portanto, não há números de desempenho, capturas de execução ou alegações de ganho fabricadas. O script de medição gera evidências reais no ambiente do projeto.

## 4. Resultados: tabela para preencher após execução

| Consulta | Antes (ms) | Depois (ms) | Redução (%) | Plano antes/depois |
|---|---:|---:|---:|---|
| Q1 | a medir | a medir | a calcular | a verificar |
| Q2 | a medir | a medir | a calcular | a verificar |
| Q3 | a medir | a medir | a calcular | a verificar |
| Q4 | a medir | a medir | a calcular | a verificar |
| Q5 | a medir | a medir | a calcular | a verificar |
| Q6 | a medir | a medir | a calcular | a verificar |
| Q7 | a medir | a medir | a calcular | a verificar |

Formula: `Redução (%) = (tempo_antes - tempo_depois) / tempo_antes × 100`. Resultado positivo equivale a redução do tempo. `RESULTADOS_MEDIDOS.md` é gerado por `comparar_explain.py --comparar`.

## 5. Discussão técnica

A indexação B-tree pode diminuir leitura/ordenação em buscas seletivas; índices compostos permitem aproveitar o prefixo da chave `(categoria, nome_app)` e `(id_usuario, data_registro)`. Índice parcial de uso >120 minutos indexa apenas linhas elegíveis ao predicado. JOINs costumam depender também de estatísticas, cardinalidade e escolha do algoritmo do otimizador. Índices adicionais em tabelas muito pequenas podem não ser escolhidos: um Seq Scan de 50 linhas é frequentemente barato.

A subconsulta com `ILIKE '%Estudo%'` tem wildcard inicial e não se beneficia diretamente de B-tree; pg_trgm/GIN seria alternativa condicionada a permissão de extensão, volume e testes. Pré-agregação do JOIN 1 pode ajudar com muitos registros por par `(id_usuario,id_app)`; precisa validar equivalência e desempenho antes de adotá-la.

## 6. Critério de conclusão

A APD5 **entrega os scripts, os índices propostos, os EXPLAINs e o método de documentação**. Para marcar a terceira tarefa como concluída empiricamente, executar a bateria no banco do projeto, preservar planos e preencher a tabela com medições. A meta `< 2 s` do RNF5 deve ser confirmada por resultados reais.

## 7. Referências do próprio projeto

- `scripts/01_schema.sql` — tabelas, PKs e FKs.
- `scripts/02_seeds.sql` — carga de 50 linhas por tabela.
- `scripts/03_queries.sql` — consultas de origem reproduzidas na avaliação.
- `README.md` — RNF5.
- Issue [#10](https://github.com/1N-i/Banco-de-Dados-2/issues/10).
