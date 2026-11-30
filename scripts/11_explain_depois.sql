-- APD5 | Comparativo: executar DEPOIS de 01_indices.sql.
-- Capturar resultados EXPLAIN com o mesmo servidor/configuracao/volume do ANTES.
-- BUFFERS mostra acessos a blocos; ANALYZE executa as SELECTs.
ANALYZE Usuario; ANALYZE HabitoDesejado; ANALYZE AppMonitorado;
ANALYZE RegistroUso; ANALYZE ProgressoHabito;

-- Q1 - Simples: cadastro no periodo
EXPLAIN (ANALYZE, BUFFERS, VERBOSE, FORMAT TEXT)
SELECT id_usuario, nome, email, data_cadastro FROM Usuario
WHERE data_cadastro BETWEEN '2026-08-01' AND '2026-08-15'
ORDER BY data_cadastro ASC;

-- Q2 - Simples: categoria e nome
EXPLAIN (ANALYZE, BUFFERS, VERBOSE, FORMAT TEXT)
SELECT id_app, id_usuario, nome_app, categoria FROM AppMonitorado
WHERE categoria = 'Redes Sociais' ORDER BY nome_app ASC;

-- Q3 - Simples: uso acima de 120 minutos
EXPLAIN (ANALYZE, BUFFERS, VERBOSE, FORMAT TEXT)
SELECT id_registro, id_usuario, id_app, data_registro, tempo_uso_minutos
FROM RegistroUso WHERE tempo_uso_minutos > 120 ORDER BY tempo_uso_minutos DESC;

-- Q4 - JOIN 1 original: tempo total por app e usuario
EXPLAIN (ANALYZE, BUFFERS, VERBOSE, FORMAT TEXT)
SELECT u.nome AS usuario, a.nome_app, a.categoria,
       SUM(r.tempo_uso_minutos) AS tempo_total_minutos
FROM Usuario u
JOIN AppMonitorado a ON u.id_usuario = a.id_usuario
JOIN RegistroUso r ON u.id_usuario = r.id_usuario AND a.id_app = r.id_app
GROUP BY u.nome, a.nome_app, a.categoria
ORDER BY tempo_total_minutos DESC;

-- Q5 - JOIN 2 original: total/medias por categoria
EXPLAIN (ANALYZE, BUFFERS, VERBOSE, FORMAT TEXT)
SELECT a.categoria, COUNT(r.id_registro) AS qtd_sessoes,
       SUM(r.tempo_uso_minutos) AS total_minutos,
       ROUND(AVG(r.tempo_uso_minutos),2) AS media_minutos_por_sessao
FROM AppMonitorado a JOIN RegistroUso r ON a.id_app = r.id_app
GROUP BY a.categoria HAVING SUM(r.tempo_uso_minutos) > 300
ORDER BY total_minutos DESC;

-- Q6 - JOIN 3 original: conclusao de habitos
EXPLAIN (ANALYZE, BUFFERS, VERBOSE, FORMAT TEXT)
SELECT u.nome AS usuario, h.titulo AS habito,
       COUNT(p.id_progresso) AS total_registros,
       COUNT(*) FILTER (WHERE p.concluido = TRUE) AS dias_concluidos,
       COUNT(*) FILTER (WHERE p.concluido = FALSE) AS dias_nao_concluidos
FROM Usuario u JOIN HabitoDesejado h ON u.id_usuario = h.id_usuario
JOIN ProgressoHabito p ON h.id_habito = p.id_habito
GROUP BY u.nome, h.titulo ORDER BY dias_concluidos DESC, u.nome ASC;

-- Q7 - EXISTS: habitos com algum progresso concluido
EXPLAIN (ANALYZE, BUFFERS, VERBOSE, FORMAT TEXT)
SELECT h.id_habito, h.titulo, h.meta_diaria_minutos
FROM HabitoDesejado h
WHERE EXISTS (SELECT 1 FROM ProgressoHabito p
              WHERE p.id_habito = h.id_habito AND p.concluido = TRUE)
ORDER BY h.id_habito ASC;
