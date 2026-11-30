-- APD5 | Alternativas para estudo. NAO substituir cegamente consultas originais.
-- Reescrita do JOIN 1 com agregacao antecipada: reduz linhas dos JOINs
-- em bases com muitos registros por (id_usuario,id_app).
-- Mantem a semantica de agrupamento original (por nome e categoria).
WITH uso_por_app AS (
    SELECT id_usuario, id_app, SUM(tempo_uso_minutos) AS minutos
    FROM RegistroUso
    GROUP BY id_usuario, id_app
)
SELECT u.nome AS usuario, a.nome_app, a.categoria,
       SUM(r.minutos) AS tempo_total_minutos
FROM uso_por_app r
JOIN Usuario u ON u.id_usuario = r.id_usuario
JOIN AppMonitorado a ON a.id_app = r.id_app AND a.id_usuario = r.id_usuario
GROUP BY u.nome, a.nome_app, a.categoria
ORDER BY tempo_total_minutos DESC;

-- Consultas dirigidas a um usuario e intervalo: aproveitam
-- idx_apd5_registro_usuario_data para o historico.
-- Substitua 1 e as datas pelo filtro desejado.
SELECT id_registro, id_app, data_registro, tempo_uso_minutos
FROM RegistroUso
WHERE id_usuario = 1
  AND data_registro >= DATE '2026-09-01'
  AND data_registro < DATE '2026-10-01'
ORDER BY data_registro;

-- Confirme equivalencia usando EXCEPT nos dois sentidos e dados de teste.
